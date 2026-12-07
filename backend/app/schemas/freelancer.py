from decimal import Decimal
from typing import Literal

from pydantic import (
    BaseModel,
    ConfigDict,
    Field,
    field_validator,
    model_validator,
)


ExperienceLevel = Literal[
    "Beginner",
    "Intermediate",
    "Advanced",
    "Expert",
]

EducationLevel = Literal[
    "High School",
    "Diploma",
    "Bachelor's",
    "Master's",
    "Doctorate",
    "Other",
]

CareerLevel = Literal[
    "Entry Level",
    "Junior",
    "Mid-Level",
    "Senior",
    "Lead",
]


class ProfileSchema(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True)


class PersonalProfile(ProfileSchema):
    full_name: str = Field(min_length=1, max_length=150)
    location: str | None = Field(default=None, max_length=200)
    bio: str | None = None

    experience_level: ExperienceLevel = "Beginner"

    years_of_experience: Decimal | None = Field(
        default=None,
        ge=0,
        max_digits=5,
        decimal_places=1,
    )

    @field_validator("years_of_experience", mode="before")
    @classmethod
    def empty_years_to_none(cls, value):
        return None if value == "" else value


class EducationItem(ProfileSchema):
    institution: str = Field(min_length=1, max_length=250)
    degree: str = Field(min_length=1, max_length=200)

    field_of_study: str | None = Field(
        default=None,
        max_length=200,
    )

    education_level: EducationLevel = "High School"

    start_year: int | None = Field(
        default=None,
        ge=1950,
        le=2100,
    )

    graduation_year: int | None = Field(
        default=None,
        ge=1950,
        le=2100,
    )

    description: str | None = None

    @field_validator(
        "start_year",
        "graduation_year",
        mode="before",
    )
    @classmethod
    def empty_year_to_none(cls, value):
        return None if value == "" else value

    @model_validator(mode="after")
    def validate_years(self):
        if (
            self.start_year is not None
            and self.graduation_year is not None
            and self.graduation_year < self.start_year
        ):
            raise ValueError(
                "Graduation year cannot be before start year."
            )

        return self


class SkillItem(ProfileSchema):
    name: str = Field(min_length=1, max_length=150)
    level: ExperienceLevel = "Beginner"


class CareerGoalInput(ProfileSchema):
    target_role: str = Field(min_length=1, max_length=200)

    target_industry: str | None = Field(
        default=None,
        max_length=200,
    )

    target_level: CareerLevel = "Entry Level"
    description: str | None = None


class FreelancerProfileInput(ProfileSchema):
    personal: PersonalProfile

    education: list[EducationItem] = Field(
        default_factory=list
    )

    skills: list[SkillItem] = Field(
        default_factory=list
    )

    interests: list[str] = Field(
        default_factory=list
    )

    goals: CareerGoalInput

    @field_validator("interests")
    @classmethod
    def validate_interests(cls, values):
        cleaned = []

        for value in values:
            value = value.strip()

            if not value or len(value) > 150:
                raise ValueError("Invalid interest name.")

            if value.casefold() not in [
                item.casefold() for item in cleaned
            ]:
                cleaned.append(value)

        return cleaned

    @field_validator("skills")
    @classmethod
    def validate_skills(cls, values):
        seen = set()

        for skill in values:
            name = skill.name.casefold()

            if name in seen:
                raise ValueError(
                    f"Duplicate skill: {skill.name}"
                )

            seen.add(name)

        return values