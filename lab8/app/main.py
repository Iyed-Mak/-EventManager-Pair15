import os
from typing import List

from fastapi import Depends, FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy import text
from sqlalchemy.orm import Session

from . import models, schemas
from .database import Base, engine, get_db

app = FastAPI(title='Event Manager API', version='1.0.0')

# CORS is kept permissive for local lab/dev; Nginx reverse proxy is the
# production-style path that avoids browser CORS issues (see report question 3).
app.add_middleware(
    CORSMiddleware,
    allow_origins=os.getenv('CORS_ALLOW_ORIGINS', '*').split(','),
    allow_credentials=True,
    allow_methods=['*'],
    allow_headers=['*'],
)


@app.on_event('startup')
def on_startup():
    # Lab note: SQLAlchemy creates tables automatically when FastAPI connects.
    Base.metadata.create_all(bind=engine)


@app.get('/health')
def health(db: Session = Depends(get_db)):
    db.execute(text('SELECT 1'))
    return {'status': 'ok', 'database': 'connected'}


@app.get('/events/', response_model=List[schemas.EventRead])
def list_events(db: Session = Depends(get_db)):
    return db.query(models.Event).order_by(models.Event.id.desc()).all()


@app.post('/events/', response_model=schemas.EventRead, status_code=201)
def create_event(payload: schemas.EventCreate, db: Session = Depends(get_db)):
    event = models.Event(**payload.model_dump())
    db.add(event)
    db.commit()
    db.refresh(event)
    return event


@app.get('/events/{event_id}', response_model=schemas.EventRead)
def get_event(event_id: int, db: Session = Depends(get_db)):
    event = db.query(models.Event).filter(models.Event.id == event_id).first()
    if not event:
        raise HTTPException(status_code=404, detail='Event not found')
    return event


@app.get('/events/{event_id}/participants', response_model=List[schemas.ParticipantRead])
def list_event_participants(event_id: int, db: Session = Depends(get_db)):
    event = db.query(models.Event).filter(models.Event.id == event_id).first()
    if not event:
        raise HTTPException(status_code=404, detail='Event not found')
    return (
        db.query(models.Participant)
        .filter(models.Participant.event_id == event_id)
        .order_by(models.Participant.id.desc())
        .all()
    )


@app.get('/participants/', response_model=List[schemas.ParticipantRead])
def list_participants(db: Session = Depends(get_db)):
    return db.query(models.Participant).order_by(models.Participant.id.desc()).all()


@app.post('/participants/', response_model=schemas.ParticipantRead, status_code=201)
def create_participant(payload: schemas.ParticipantCreate, db: Session = Depends(get_db)):
    event = db.query(models.Event).filter(models.Event.id == payload.event_id).first()
    if not event:
        raise HTTPException(status_code=400, detail='event_id does not reference an existing event')
    participant = models.Participant(**payload.model_dump())
    db.add(participant)
    db.commit()
    db.refresh(participant)
    return participant
