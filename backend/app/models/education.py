import uuid
from datetime import datetime

from sqlalchemy import (
    CheckConstraint,
    DateTime,
    ForeignKey,
    Index,
    SmallInteger,
    String,
    Text,
    func,
    text,
)
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column

from app.database.connection import Base
from app.models.profile import FreelancerProfile


class Education(Base):
    __tablename__ = "education"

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
    )

    institution: Mapped[str] = mapped_column(
        String(250),
        nullable=False,
    )

    degree: Mapped[str] = mapped_column(
        String(200),
        nullable=False,
    )

    field_of_study: Mapped[str | None] = mapped_column(
        String(200)
    )

    education_level: Mapped[str] = mapped_column(
        String(30),
        nullable=False,
        server_default=text("'High School'"),
    )

    start_year: Mapped[int | None] = mapped_column(
        SmallInteger
    )

    graduation_year: Mapped[int | None] = mapped_column(
        SmallInteger
    )

    description: Mapped[str | None] = mapped_column(Text)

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
            "education_level IN "
            "('High School', 'Diploma', 'Bachelor''s', "
            "'Master''s', 'Doctorate', 'Other')"
        ),
        CheckConstraint(
            "start_year BETWEEN 1950 AND 2100"
        ),
        CheckConstraint(
            "graduation_year BETWEEN 1950 AND 2100"
        ),
        CheckConstraint(
            "graduation_year IS NULL OR "
            "start_year IS NULL OR "
            "graduation_year >= start_year"
        ),
        CheckConstraint(
            "LENGTH(BTRIM(institution)) > 0"
        ),
        CheckConstraint(
            "LENGTH(BTRIM(degree)) > 0"
        ),
        Index(
            "idx_education_profile",
            "freelancer_profile_id",
        ),
    )