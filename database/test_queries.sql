
-- =====================================================
-- TALENT FORGE
-- Module 1: Database Integrity Tests
-- =====================================================

BEGIN;

-- TEST 1: Retrieve freelancer profiles

SELECT
    u.email,
    fp.full_name,
    fp.location,
    fp.experience_level,
    fp.years_of_experience
FROM users u
JOIN freelancer_profiles fp ON u.id = fp.user_id;


-- TEST 2: Retrieve client profiles

SELECT
    u.email,
    cp.full_name,
    cp.company_name,
    cp.location
FROM users u
JOIN client_profiles cp ON u.id = cp.user_id;


-- TEST 3: Retrieve freelancer education

SELECT
    fp.full_name,
    e.institution,
    e.degree,
    e.education_level
FROM freelancer_profiles fp
JOIN education e ON fp.id = e.freelancer_profile_id;


-- TEST 4: Retrieve freelancer skills

SELECT
    fp.full_name,
    s.name AS skill,
    us.self_claimed_level
FROM user_skills us
JOIN freelancer_profiles fp
    ON us.freelancer_profile_id = fp.id
JOIN skills s ON us.skill_id = s.id;


-- TEST 5: Retrieve freelancer interests

SELECT
    fp.full_name,
    i.name AS interest
FROM user_interests ui
JOIN freelancer_profiles fp
    ON ui.freelancer_profile_id = fp.id
JOIN interests i ON ui.interest_id = i.id;


-- TEST 6: Retrieve career goals

SELECT
    fp.full_name,
    cg.target_role,
    cg.target_industry,
    cg.target_level
FROM career_goals cg
JOIN freelancer_profiles fp
    ON cg.freelancer_profile_id = fp.id;


-- =====================================================
-- AUTOMATED INTEGRITY TESTS
-- =====================================================

DO $$
DECLARE
    test_user_id UUID;
    test_profile_id UUID;
    test_skill_id UUID;
    test_interest_id UUID;
BEGIN

    -- TEST 7: Insert a new user

    INSERT INTO users (
        email, password_hash, role, is_active
    )
    VALUES (
        'integrity-test@example.com',
        'DISABLED_TEST_ACCOUNT',
        'freelancer',
        FALSE
    )
    RETURNING id INTO test_user_id;

    RAISE NOTICE 'PASS 7: User insertion';


    -- TEST 8: Create freelancer profile

    INSERT INTO freelancer_profiles (
        user_id, full_name, experience_level
    )
    VALUES (
        test_user_id,
        'Integrity Test User',
        'Beginner'
    )
    RETURNING id INTO test_profile_id;

    RAISE NOTICE 'PASS 8: Freelancer profile creation';


    -- TEST 9: Reject duplicate email

    BEGIN
        INSERT INTO users (
            email, password_hash, role, is_active
        )
        VALUES (
            'INTEGRITY-TEST@example.com',
            'DISABLED_TEST_ACCOUNT',
            'freelancer',
            FALSE
        );

        RAISE EXCEPTION 'FAIL 9: Duplicate email accepted';

    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'PASS 9: Duplicate email rejected';
    END;


    -- TEST 10: Reject invalid foreign key

    BEGIN
        INSERT INTO education (
            freelancer_profile_id,
            institution,
            degree
        )
        VALUES (
            '00000000-0000-0000-0000-000000000000',
            'Test University',
            'Test Degree'
        );

        RAISE EXCEPTION 'FAIL 10: Invalid foreign key accepted';

    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'PASS 10: Invalid foreign key rejected';
    END;


    -- TEST 11: Reject invalid experience level

    BEGIN
        UPDATE freelancer_profiles
        SET experience_level = 'Invalid Level'
        WHERE id = test_profile_id;

        RAISE EXCEPTION 'FAIL 11: Invalid experience accepted';

    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS 11: Invalid experience rejected';
    END;


    -- TEST 12: Reject incorrect account role

    BEGIN
        INSERT INTO client_profiles (
            user_id,
            full_name,
            company_name
        )
        VALUES (
            test_user_id,
            'Test User',
            'Test Company'
        );

        RAISE EXCEPTION 'FAIL 12: Incorrect role accepted';

    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'PASS 12: Incorrect account role rejected';
    END;


    -- TEST 13: Update profile

    UPDATE freelancer_profiles
    SET experience_level = 'Intermediate',
        years_of_experience = 2.5
    WHERE id = test_profile_id;

    IF NOT EXISTS (
        SELECT 1
        FROM freelancer_profiles
        WHERE id = test_profile_id
          AND experience_level = 'Intermediate'
          AND years_of_experience = 2.5
    ) THEN
        RAISE EXCEPTION 'FAIL 13: Profile update';
    END IF;

    RAISE NOTICE 'PASS 13: Profile update';


    -- TEST 14: Reject duplicate skill assignment

    SELECT id INTO STRICT test_skill_id
    FROM skills
    WHERE name = 'Python';

    INSERT INTO user_skills (
        freelancer_profile_id,
        skill_id,
        self_claimed_level
    )
    VALUES (
        test_profile_id,
        test_skill_id,
        'Beginner'
    );

    BEGIN
        INSERT INTO user_skills (
            freelancer_profile_id,
            skill_id,
            self_claimed_level
        )
        VALUES (
            test_profile_id,
            test_skill_id,
            'Advanced'
        );

        RAISE EXCEPTION 'FAIL 14: Duplicate skill accepted';

    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'PASS 14: Duplicate skill rejected';
    END;


    -- TEST 15: Reject duplicate interest assignment

    SELECT id INTO STRICT test_interest_id
    FROM interests
    WHERE name = 'Artificial Intelligence';

    INSERT INTO user_interests (
        freelancer_profile_id,
        interest_id
    )
    VALUES (
        test_profile_id,
        test_interest_id
    );

    BEGIN
        INSERT INTO user_interests (
            freelancer_profile_id,
            interest_id
        )
        VALUES (
            test_profile_id,
            test_interest_id
        );

        RAISE EXCEPTION 'FAIL 15: Duplicate interest accepted';

    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'PASS 15: Duplicate interest rejected';
    END;


    -- TEST 16: Reject invalid education years

    BEGIN
        INSERT INTO education (
            freelancer_profile_id,
            institution,
            degree,
            start_year,
            graduation_year
        )
        VALUES (
            test_profile_id,
            'Test University',
            'Test Degree',
            2025,
            2020
        );

        RAISE EXCEPTION 'FAIL 16: Invalid education years accepted';

    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS 16: Invalid education years rejected';
    END;


    -- TEST 17: Reject duplicate career goals

    INSERT INTO career_goals (
        freelancer_profile_id,
        target_role
    )
    VALUES (
        test_profile_id,
        'Software Developer'
    );

    BEGIN
        INSERT INTO career_goals (
            freelancer_profile_id,
            target_role
        )
        VALUES (
            test_profile_id,
            'Data Scientist'
        );

        RAISE EXCEPTION 'FAIL 17: Duplicate career goals accepted';

    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'PASS 17: Duplicate career goals rejected';
    END;


    -- TEST 18: Cascade deletion

    INSERT INTO education (
        freelancer_profile_id,
        institution,
        degree
    )
    VALUES (
        test_profile_id,
        'Test University',
        'Test Degree'
    );

    DELETE FROM users
    WHERE id = test_user_id;

    IF EXISTS (
        SELECT 1 FROM freelancer_profiles
        WHERE id = test_profile_id
    ) OR EXISTS (
        SELECT 1 FROM user_skills
        WHERE freelancer_profile_id = test_profile_id
    ) OR EXISTS (
        SELECT 1 FROM user_interests
        WHERE freelancer_profile_id = test_profile_id
    ) OR EXISTS (
        SELECT 1 FROM education
        WHERE freelancer_profile_id = test_profile_id
    ) OR EXISTS (
        SELECT 1 FROM career_goals
        WHERE freelancer_profile_id = test_profile_id
    ) THEN
        RAISE EXCEPTION 'FAIL 18: Cascade deletion';
    END IF;

    RAISE NOTICE 'PASS 18: Cascade deletion';

    RAISE NOTICE 'ALL 12 AUTOMATED INTEGRITY TESTS PASSED';

END;
$$;


-- Undo all test changes

ROLLBACK;

-- END OF DATABASE TESTS
