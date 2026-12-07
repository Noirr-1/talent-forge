from datetime import datetime
from typing import Literal
from uuid import UUID

from pydantic import (
    BaseModel,
    ConfigDict,
    EmailStr,
    Field,
    field_validator,
)


# ==========================================
# REGISTRATION REQUEST
# ==========================================

class RegisterRequest(BaseModel):
    email: EmailStr

    password: str = Field(
        min_length=8,
        max_length=128,
    )

    role: Literal["freelancer", "client"]

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value):
        return value.strip().lower()


# ==========================================
# LOGIN REQUEST
# ==========================================

class LoginRequest(BaseModel):
    email: EmailStr

    password: str = Field(
        min_length=1,
        max_length=128,
    )

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value):
        return value.strip().lower()


# ==========================================
# PUBLIC USER RESPONSE
# ==========================================

class UserResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: UUID
    email: EmailStr
    role: Literal["freelancer", "client"]
    is_active: bool
    created_at: datetime


# ==========================================
# AUTHENTICATION TOKEN RESPONSE
# ==========================================

class TokenResponse(BaseModel):
    access_token: str
    token_type: Literal["bearer"] = "bearer"
    user: UserResponse