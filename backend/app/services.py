import os
from datetime import datetime, timedelta

from .models import Alert, ServiceRequest

SLA_BREACH_MINUTES = int(os.getenv("SLA_BREACH_MINUTES", "240"))


class AlertService:
    @staticmethod
    def create_alert(db, request_id: int | None, alert_type: str, message: str):
        alert = Alert(request_id=request_id,
                      alert_type=alert_type, message=message)
        db.add(alert)
        db.commit()
        db.refresh(alert)
        return alert

    @staticmethod
    def trigger_critical_if_needed(db, request: ServiceRequest):
        if request.priority == "CRITICAL":
            AlertService.create_alert(
                db,
                request.id,
                "CRITICAL_REQUEST",
                f"Critical request created: #{request.id} {request.title}",
            )


class SLAService:
    @staticmethod
    def breached(request: ServiceRequest) -> bool:
        if request.status == "COMPLETED":
            return False
        deadline = request.timestamp + timedelta(minutes=SLA_BREACH_MINUTES)
        return datetime.utcnow() > deadline

    @staticmethod
    def check_and_alert(db, requests: list[ServiceRequest]):
        for req in requests:
            if SLAService.breached(req):
                existing = (
                    db.query(Alert)
                    .filter(Alert.request_id == req.id, Alert.alert_type == "SLA_BREACH")
                    .first()
                )
                if not existing:
                    AlertService.create_alert(
                        db,
                        req.id,
                        "SLA_BREACH",
                        f"SLA breached for request #{req.id} ({req.title})",
                    )
