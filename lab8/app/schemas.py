from datetime import datetime
from typing import Optional

from pydantic import BaseModel, ConfigDict, Field


class ParticipantBase(BaseModel):
    name: str = Field(..., min_length=1, max_length=200)
    email: str = Field(..., min_length=3, max_length=200)
    event_id: int


class ParticipantCreate(ParticipantBase):
    pass


class ParticipantRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    name: str
    email: str
    event_id: int
    created_at: Optional[datetime] = None


class EventBase(BaseModel):
    title: str = Field(..., min_length=1, max_length=200)
    location: str = Field(..., min_length=1, max_length=200)
    capacity: int = Field(..., ge=0, le=100000)
    description: Optional[str] = None


class EventCreate(EventBase):
    pass


class EventRead(EventBase):
    model_config = ConfigDict(from_attributes=True)

    id: int
    created_at: Optional[datetime] = None
