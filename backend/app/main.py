import logging

from fastapi import FastAPI, HTTPException, Request
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, EmailStr, Field, field_validator
from slowapi import Limiter, _rate_limit_exceeded_handler
from slowapi.errors import RateLimitExceeded
from slowapi.util import get_remote_address
from .config import settings
from .sheets import append_query

limiter = Limiter(key_func=get_remote_address, default_limits=[settings.rate_limit])
app = FastAPI(title='Portfolio Queries API', version='1.0.0')
app.state.limiter = limiter
app.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)
app.add_middleware(CORSMiddleware, allow_origins=settings.allowed_origins_list, allow_credentials=False, allow_methods=['POST', 'GET', 'OPTIONS'], allow_headers=['Content-Type'])

class QueryPayload(BaseModel):
    name: str = Field(..., min_length=1, max_length=80)
    email: EmailStr = Field(..., max_length=254)
    reason: str = Field(..., min_length=1, max_length=120)
    message: str = Field(..., min_length=1, max_length=2000)
    role: str = Field(..., pattern=r'^(flutter|ece|3d)$')
    website: str = Field('', max_length=200)

    @field_validator('name', 'reason', 'message', 'role')
    @classmethod
    def clean(cls, v: str) -> str:
        v = v.strip()
        if not v: raise ValueError('This field is required.')
        if v.startswith(('=', '+', '-', '@')): v = "'" + v
        return v

    @field_validator('email')
    @classmethod
    def norm_email(cls, v: str) -> str:
        return str(v).strip().lower()

@app.get('/health')
def health() -> dict[str, str]:
    return {'status': 'ok'}

@app.post('/queries')
@limiter.limit(settings.rate_limit)
def create_query(payload: QueryPayload, request: Request) -> dict[str, bool]:
    if payload.website.strip():
        return {'ok': True}
    try:
        append_query(role=payload.role, name=payload.name, email=payload.email, reason=payload.reason, message=payload.message)
    except RuntimeError as e:
        raise HTTPException(status_code=503, detail='The message service is not configured yet. Please try again later.') from e
    except Exception:
        logging.exception('Could not save query')
        raise HTTPException(status_code=500, detail='Could not save your message. Please try again.')
    return {'ok': True}
