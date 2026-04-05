from datetime import datetime
from sqlalchemy import Column, DateTime, Integer, String, Text

from .database import Base


class ServiceRequest(Base):
    __tablename__ = "service_requests"

    id = Column(Integer, primary_key=True, index=True)
    title = Column(String(200), nullable=False)
    description = Column(Text, nullable=False)
    summary = Column(String(400), nullable=False, default="")
    category = Column(String(50), nullable=False)
    priority = Column(String(30), nullable=False)
    location = Column(String(120), nullable=False)
    timestamp = Column(DateTime, nullable=False, default=datetime.utcnow)
    status = Column(String(30), nullable=False, default="NEW")
    assigned_to = Column(String(120), nullable=True)
    ai_confidence = Column(String(30), nullable=True)


class Alert(Base):
    __tablename__ = "alerts"

    id = Column(Integer, primary_key=True, index=True)
    request_id = Column(Integer, nullable=True)
    alert_type = Column(String(50), nullable=False)
    message = Column(String(400), nullable=False)
    timestamp = Column(DateTime, nullable=False, default=datetime.utcnow)
