import uuid
from datetime import datetime

from sqlalchemy import (
    CheckConstraint,
    DateTime,
    ForeignKey,
    String,
    Text,
    func,
    text,
)
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column

from app.database.connection import Base
from app.models.profile import FreelancerProfile


class CareerGoal(Base):
    __tablename__ = "career_goals"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        primary_key=True,
        server_default=text("gen_random_uuid()"),
    )

    freelancer_profile_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey(
            "freelancer_profiles.id",
            ondelete="CASCADE",
        ),
        nullable=False,
        unique=True,
    )

    target_role: Mapped[str] = mapped_column(
        String(200),
        nullable=False,
    )

    target_industry: Mapped[str | None] = mapped_column(
        String(200)
    )

    target_level: Mapped[str] = mapped_column(
        String(30),
        nullable=False,
        server_default=text("'Entry Level'"),
    )

    description: Mapped[str | None] = mapped_column(
        Text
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
        CheckConstraint(
            "target_level IN "
            "('Entry Level', 'Junior', 'Mid-Level', "
            "'Senior', 'Lead')"
        ),
        CheckConstraint(
            "LENGTH(BTRIM(target_role)) > 0"
        ),
    )