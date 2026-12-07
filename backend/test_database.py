from uuid import uuid4

from sqlalchemy import select, func

from app.database.connection import SessionLocal
from app.models import User, FreelancerProfile


def test_database():
    db = SessionLocal()

    try:
        # TEST 1: Insert user
        user = User(
            email=f"orm-test-{uuid4().hex}@example.com",
            password_hash="DISABLED_TEST_ACCOUNT",
            role="freelancer",
            is_active=False,
        )

        db.add(user)
        db.flush()

        user_id = user.id

        assert user_id is not None
        print("PASS 1: User inserted successfully")

        # TEST 2: Insert freelancer profile
        profile = FreelancerProfile(
            user_id=user_id,
            full_name="ORM Test User",
            experience_level="Beginner",
        )

        db.add(profile)
        db.flush()

        profile_id = profile.id

        assert profile_id is not None
        print("PASS 2: Freelancer profile created")

        # TEST 3: Retrieve user
        retrieved_user = db.scalar(
            select(User).where(User.id == user_id)
        )

        assert retrieved_user is not None
        assert retrieved_user.email == user.email

        print("PASS 3: User retrieved successfully")

        # TEST 4: Update profile
        profile.experience_level = "Intermediate"

        db.flush()
        db.refresh(profile)

        assert profile.experience_level == "Intermediate"

        print("PASS 4: Profile updated successfully")

        # TEST 5: Delete user
        db.delete(user)
        db.flush()

        remaining_users = db.scalar(
            select(func.count())
            .select_from(User)
            .where(User.id == user_id)
        )

        assert remaining_users == 0

        print("PASS 5: User deleted successfully")

        # TEST 6: Verify cascade deletion
        remaining_profiles = db.scalar(
            select(func.count())
            .select_from(FreelancerProfile)
            .where(FreelancerProfile.id == profile_id)
        )

        assert remaining_profiles == 0

        print("PASS 6: Cascade deletion successful")

        print("\nALL 6 ORM TESTS PASSED")

    except Exception as error:
        print("TEST FAILED:", type(error).__name__)
        raise

    finally:
        db.rollback()
        db.close()

        print("Transaction rolled back")
        print("Original database records preserved")


if __name__ == "__main__":
    test_database()