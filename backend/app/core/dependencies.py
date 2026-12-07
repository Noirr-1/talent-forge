import jwt

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session

from app.database.connection import get_db
from app.core.security import decode_access_token
from app.models.user import User


# Bearer token authentication
bearer_scheme = HTTPBearer(auto_error=False)


# ==========================================
# GET CURRENT AUTHENTICATED USER
# ==========================================

def get_current_user(
    credentials: HTTPAuthorizationCredentials | None = Depends(
        bearer_scheme
    ),
    db: Session = Depends(get_db),
) -> User:

    unauthorized = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Invalid or expired authentication token.",
        headers={"WWW-Authenticate": "Bearer"},
    )

    # Check whether a token was provided
    if credentials is None:
        raise unauthorized

    # Decode and validate JWT
    try:
        user_id = decode_access_token(
            credentials.credentials
        )

    except jwt.InvalidTokenError:
        raise unauthorized

    # Retrieve the authenticated user
    user = db.get(User, user_id)

    # Reject missing or inactive accounts
    if user is None or not user.is_active:
        raise unauthorized

    return user


# ==========================================
# FREELANCER AUTHORISATION
# ==========================================

def require_freelancer(
    user: User = Depends(get_current_user),
) -> User:

    if user.role != "freelancer":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Freelancer access required.",
        )

    return user


# ==========================================
# CLIENT AUTHORISATION
# ==========================================

def require_client(
    user: User = Depends(get_current_user),
) -> User:

    if user.role != "client":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Client access required.",
        )

    return user