from datetime import datetime
from typing import Optional

from pydantic import BaseModel, Field


VALID_STATUSES = {"NEW", "ASSIGNED", "IN_PROGRESS", "COMPLETED"}
VALID_PRIORITIES = {"LOW", "MEDIUM", "HIGH", "CRITICAL", "AUTO"}
VALID_CATEGORIES = {
    "NETWORK",
    "HARDWARE",
    "SOFTWARE",
    "FACILITIES",
    "SECURITY",
    "OTHER",
    "AUTO",
}


class RequestCreate(BaseModel):
    title: str = Field(min_length=3, max_length=200)
    description: str = Field(min_length=8, max_length=5000)
    category: str = Field(default="AUTO")
    priority: str = Field(default="AUTO")
    location: str = Field(min_length=2, max_length=120)
    timestamp: Optional[datetime] = None


class RequestResponse(BaseModel):
    id: int
    title: str
    description: str
    summary: str
    category: str
    priority: str
    location: str
    timestamp: datetime
    status: str
    assigned_to: Optional[str]
    ai_confidence: Optional[str]

    class Config:
        from_attributes = True


class StatusUpdate(BaseModel):
    status: str


class AssignRequest(BaseModel):
    assigned_to: str = Field(min_length=2, max_length=120)


class AIAnalyzeInput(BaseModel):
    title: str
    description: str
    category: Optional[str] = "AUTO"
    priority: Optional[str] = "AUTO"


class AIAnalyzeOutput(BaseModel):
    predicted_category: str
    predicted_priority: str
    confidence: str
    summary: str
    suggested_resolution: str
    actions: list[str]


class ChatInput(BaseModel):
    message: str = Field(min_length=4, max_length=4000)


class DashboardResponse(BaseModel):
    total_requests: int
    by_status: dict[str, int]
    by_priority: dict[str, int]
    open_sla_breaches: int
    recent_alerts: list[dict]
