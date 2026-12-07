import uuid
from datetime import datetime
from decimal import Decimal

from sqlalchemy import (
    BigInteger,
    CheckConstraint,
    DateTime,
    ForeignKeyConstraint,
    Numeric,
    String,
    Text,
    func,
    text,
)
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column

from app.database.connection import Base
from app.models.user import User


# ==========================================
# FREELANCER PROFILE
# ==========================================

class FreelancerProfile(Base):
    __tablename__ = "freelancer_profiles"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        primary_key=True,
        server_default=text("gen_random_uuid()"),
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        nullable=False,
        unique=True,
    )

    role: Mapped[str] = mapped_column(
        String(20),
        nullable=False,
        server_default=text("'freelancer'"),
    )

    full_name: Mapped[str] = mapped_column(
        String(150),
        nullable=False,
    )

    location: Mapped[str | None] = mapped_column(
        String(200)
    )

    bio: Mapped[str | None] = mapped_column(Text)

    experience_level: Mapped[str] = mapped_column(
        String(20),
        nullable=False,
        server_default=text("'Beginner'"),
    )

    years_of_experience: Mapped[Decimal | None] = mapped_column(
        Numeric(5, 1)
    )

    cv_file_key: Mapped[str | None] = mapped_column(Text)

    cv_original_filename: Mapped[str | None] = mapped_column(
        String(255)
    )

    cv_mime_type: Mapped[str | None] = mapped_column(
        String(150)
    )

    cv_size_bytes: Mapped[int | None] = mapped_column(
        BigInteger
    )

    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        nullable=False,
        server_default=func.now(),
    )

    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        nullable=False,
        server_default=func.now(),
        server_onupdate=func.now(),
    )

    __table_args__ = (
        ForeignKeyConstraint(
            ["user_id", "role"],
            ["users.id", "users.role"],
            ondelete="CASCADE",
        ),
        CheckConstraint("role = 'freelancer'"),
        CheckConstraint(
            "experience_level IN "
            "('Beginner', 'Intermediate', 'Advanced', 'Expert')"
        ),
        CheckConstraint("years_of_experience >= 0"),
        CheckConstraint("cv_size_bytes >= 0"),
        CheckConstraint("LENGTH(BTRIM(full_name)) > 0"),
    )


# ==========================================
# CLIENT PROFILE
# ==========================================

class ClientProfile(Base):
    __tablename__ = "client_profiles"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        primary_key=True,
        server_default=text("gen_random_uuid()"),
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        nullable=False,
        unique=True,
    )

    role: Mapped[str] = mapped_column(
        String(20),
        nullable=False,
        server_default=text("'client'"),
    )

    full_name: Mapped[str] = mapped_column(
        String(150),
        nullable=False,
    )

    company_name: Mapped[str] = mapped_column(
        String(200),
        nullable=False,
    )

    location: Mapped[str | None] = mapped_column(
        String(200)
    )

    company_description: Mapped[str | None] = mapped_column(
        Text
    )

    website: Mapped[str | None] = mapped_column(Text)

    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        nullable=False,
        server_default=func.now(),
    )

    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        nullable=False,
        server_default=func.now(),
        server_onupdate=func.now(),
    )

    __table_args__ = (
        ForeignKeyConstraint(
            ["user_id", "role"],
            ["users.id", "users.role"],
            ondelete="CASCADE",
        ),
        CheckConstraint("role = 'client'"),
        CheckConstraint("LENGTH(BTRIM(full_name)) > 0"),
        CheckConstraint("LENGTH(BTRIM(company_name)) > 0"),
    )