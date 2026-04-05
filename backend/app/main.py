import os
from datetime import datetime

from fastapi import Depends, FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles
from sqlalchemy.orm import Session

from .agent import ServiceAgent
from .ai_engine import AIPredictor, OptionalLLM
from .database import Base, engine, get_db
from .models import Alert, ServiceRequest
from .schemas import (
    AIAnalyzeInput,
    AIAnalyzeOutput,
    AssignRequest,
    ChatInput,
    DashboardResponse,
    RequestCreate,
    RequestResponse,
    StatusUpdate,
    VALID_CATEGORIES,
    VALID_PRIORITIES,
    VALID_STATUSES,
)
from .services import AlertService, SLAService

Base.metadata.create_all(bind=engine)

predictor = AIPredictor()
llm = OptionalLLM()
agent = ServiceAgent(predictor, llm)

app = FastAPI(title="Smart Service Request Platform")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Mount static files from frontend folder
static_path = os.path.join(os.path.dirname(__file__), "../../frontend/static")
app.mount("/static", StaticFiles(directory=static_path), name="static")


@app.get("/")
def home():
    static_path = os.path.join(os.path.dirname(
        __file__), "../../frontend/static/index.html")
    return FileResponse(static_path)


@app.post("/ai/analyze", response_model=AIAnalyzeOutput)
def analyze(payload: AIAnalyzeInput):
    decision = agent.analyze(
        title=payload.title,
        description=payload.description,
        category=(payload.category or "AUTO").upper(),
        priority=(payload.priority or "AUTO").upper(),
    )
    return AIAnalyzeOutput(
        predicted_category=decision.category,
        predicted_priority=decision.priority,
        confidence=decision.confidence,
        summary=decision.summary,
        suggested_resolution=decision.suggested_resolution,
        actions=decision.actions,
    )


@app.post("/requests", response_model=RequestResponse)
def create_request(payload: RequestCreate, db: Session = Depends(get_db)):
    category = payload.category.upper()
    priority = payload.priority.upper()

    if category not in VALID_CATEGORIES:
        raise HTTPException(status_code=400, detail="Invalid category")
    if priority not in VALID_PRIORITIES:
        raise HTTPException(status_code=400, detail="Invalid priority")

    decision = agent.analyze(
        title=payload.title,
        description=payload.description,
        category=category,
        priority=priority,
    )

    req = ServiceRequest(
        title=payload.title,
        description=payload.description,
        summary=decision.summary,
        category=decision.category,
        priority=decision.priority,
        location=payload.location,
        timestamp=payload.timestamp or datetime.utcnow(),
        status="NEW",
        ai_confidence=decision.confidence,
    )
    db.add(req)
    db.commit()
    db.refresh(req)

    AlertService.trigger_critical_if_needed(db, req)
    return req


@app.get("/requests", response_model=list[RequestResponse])
def list_requests(
    status: str | None = Query(default=None),
    category: str | None = Query(default=None),
    priority: str | None = Query(default=None),
    db: Session = Depends(get_db),
):
    query = db.query(ServiceRequest)

    if status:
        query = query.filter(ServiceRequest.status == status.upper())
    if category:
        query = query.filter(ServiceRequest.category == category.upper())
    if priority:
        query = query.filter(ServiceRequest.priority == priority.upper())

    items = query.order_by(ServiceRequest.id.desc()).all()
    SLAService.check_and_alert(db, items)
    return items


@app.put("/requests/{request_id}/status", response_model=RequestResponse)
def update_status(request_id: int, payload: StatusUpdate, db: Session = Depends(get_db)):
    status = payload.status.upper()
    if status not in VALID_STATUSES:
        raise HTTPException(status_code=400, detail="Invalid status")

    req = db.query(ServiceRequest).filter(
        ServiceRequest.id == request_id).first()
    if not req:
        raise HTTPException(status_code=404, detail="Request not found")

    req.status = status
    db.commit()
    db.refresh(req)
    return req


@app.put("/requests/{request_id}/assign", response_model=RequestResponse)
def assign_request(request_id: int, payload: AssignRequest, db: Session = Depends(get_db)):
    req = db.query(ServiceRequest).filter(
        ServiceRequest.id == request_id).first()
    if not req:
        raise HTTPException(status_code=404, detail="Request not found")

    req.assigned_to = payload.assigned_to
    if req.status == "NEW":
        req.status = "ASSIGNED"
    db.commit()
    db.refresh(req)
    return req


@app.get("/dashboard", response_model=DashboardResponse)
def dashboard(db: Session = Depends(get_db)):
    requests = db.query(ServiceRequest).all()
    SLAService.check_and_alert(db, requests)

    status_counts = {k: 0 for k in sorted(VALID_STATUSES)}
    priority_counts = {k: 0 for k in ["LOW", "MEDIUM", "HIGH", "CRITICAL"]}

    for req in requests:
        status_counts[req.status] = status_counts.get(req.status, 0) + 1
        priority_counts[req.priority] = priority_counts.get(
            req.priority, 0) + 1

    breaches = (
        db.query(Alert)
        .filter(Alert.alert_type == "SLA_BREACH")
        .count()
    )

    recent_alerts = (
        db.query(Alert)
        .order_by(Alert.id.desc())
        .limit(8)
        .all()
    )

    return DashboardResponse(
        total_requests=len(requests),
        by_status=status_counts,
        by_priority=priority_counts,
        open_sla_breaches=breaches,
        recent_alerts=[
            {
                "id": a.id,
                "request_id": a.request_id,
                "type": a.alert_type,
                "message": a.message,
                "timestamp": a.timestamp.isoformat(),
            }
            for a in recent_alerts
        ],
    )


@app.post("/ai/chat")
def ai_chat(payload: ChatInput):
    parsed = llm.parse_chat_to_request(payload.message)
    if parsed:
        return {
            "mode": "llm",
            "structured_request": parsed,
        }

    # Fallback: heuristic extraction to keep demo functional without API keys.
    fallback = {
        "title": payload.message[:50] + ("..." if len(payload.message) > 50 else ""),
        "description": payload.message,
        "category": "OTHER",
        "priority": "MEDIUM",
        "location": "Unknown",
    }
    decision = agent.analyze(
        fallback["title"], fallback["description"], "AUTO", "AUTO")
    fallback["category"] = decision.category
    fallback["priority"] = decision.priority

    return {
        "mode": "heuristic",
        "structured_request": fallback,
    }
