
-- =====================================================
-- TALENT FORGE
-- Module 1: Development Seed Data
-- FOR LOCAL TESTING ONLY
-- =====================================================

BEGIN;

-- =====================================================
-- 1. USERS
-- Sample accounts are disabled until real authentication
-- is implemented. These are not usable password hashes.
-- =====================================================

INSERT INTO users (id, email, password_hash, role, is_active)
VALUES
(
    '10000000-0000-4000-8000-000000000001',
    'alex@example.com',
    'DISABLED_TEST_ACCOUNT',
    'freelancer',
    FALSE
),
(
    '10000000-0000-4000-8000-000000000002',
    'sarah@example.com',
    'DISABLED_TEST_ACCOUNT',
    'freelancer',
    FALSE
),
(
    '10000000-0000-4000-8000-000000000003',
    'daniel@example.com',
    'DISABLED_TEST_ACCOUNT',
    'client',
    FALSE
);


-- =====================================================
-- 2. FREELANCER PROFILES
-- =====================================================

INSERT INTO freelancer_profiles (
    id,
    user_id,
    full_name,
    location,
    bio,
    experience_level,
    years_of_experience
)
VALUES
(
    '20000000-0000-4000-8000-000000000001',
    '10000000-0000-4000-8000-000000000001',
    'Alex Morgan',
    'Lahore, Pakistan',
    'Aspiring backend developer interested in Python and AI.',
    'Intermediate',
    1.5
),
(
    '20000000-0000-4000-8000-000000000002',
    '10000000-0000-4000-8000-000000000002',
    'Sarah Wilson',
    'Islamabad, Pakistan',
    'Creative designer interested in digital products.',
    'Beginner',
    0.5
);


-- =====================================================
-- 3. CLIENT PROFILES
-- =====================================================

INSERT INTO client_profiles (
    user_id,
    full_name,
    company_name,
    location,
    company_description,
    website
)
VALUES
(
    '10000000-0000-4000-8000-000000000003',
    'Daniel Smith',
    'Example Digital Solutions',
    'Lahore, Pakistan',
    'A fictional software development company.',
    'https://example.com'
);


-- =====================================================
-- 4. EDUCATION
-- =====================================================

INSERT INTO education (
    freelancer_profile_id,
    institution,
    degree,
    field_of_study,
    education_level,
    start_year,
    graduation_year,
    description
)
VALUES
(
    '20000000-0000-4000-8000-000000000001',
    'Example University',
    'BS Computer Science',
    'Computer Science',
    'Bachelor''s',
    2022,
    2026,
    'Focused on programming and software development.'
),
(
    '20000000-0000-4000-8000-000000000001',
    'Example Technical Institute',
    'Diploma in Web Development',
    'Web Development',
    'Diploma',
    2021,
    2022,
    'Studied web technologies.'
),
(
    '20000000-0000-4000-8000-000000000002',
    'Example Design Institute',
    'BS Design',
    'Graphic Design',
    'Bachelor''s',
    2022,
    2026,
    'Focused on visual communication and UI design.'
);


-- =====================================================
-- 5. SKILLS
-- =====================================================

INSERT INTO skills (name)
VALUES
    ('Python'),
    ('JavaScript'),
    ('HTML'),
    ('CSS'),
    ('PostgreSQL'),
    ('FastAPI'),
    ('Git'),
    ('Graphic Design'),
    ('Figma'),
    ('UI/UX Design')
ON CONFLICT DO NOTHING;


-- =====================================================
-- 6. USER SKILLS
-- =====================================================

INSERT INTO user_skills (
    freelancer_profile_id,
    skill_id,
    self_claimed_level
)
SELECT
    '20000000-0000-4000-8000-000000000001'::UUID,
    id,
    CASE
        WHEN name = 'Python' THEN 'Intermediate'
        WHEN name = 'JavaScript' THEN 'Intermediate'
        ELSE 'Beginner'
    END
FROM skills
WHERE name IN (
    'Python',
    'JavaScript',
    'PostgreSQL',
    'FastAPI',
    'Git'
);

INSERT INTO user_skills (
    freelancer_profile_id,
    skill_id,
    self_claimed_level
)
SELECT
    '20000000-0000-4000-8000-000000000002'::UUID,
    id,
    CASE
        WHEN name = 'Graphic Design' THEN 'Intermediate'
        ELSE 'Beginner'
    END
FROM skills
WHERE name IN (
    'Graphic Design',
    'Figma',
    'UI/UX Design'
);


-- =====================================================
-- 7. INTERESTS
-- Matches the existing frontend options
-- =====================================================

INSERT INTO interests (name)
VALUES
    ('Artificial Intelligence'),
    ('Cyber Security'),
    ('Web Development'),
    ('Data'),
    ('Design'),
    ('Marketing'),
    ('Freelancing')
ON CONFLICT DO NOTHING;


-- =====================================================
-- 8. USER INTERESTS
-- =====================================================

INSERT INTO user_interests (
    freelancer_profile_id,
    interest_id
)
SELECT
    '20000000-0000-4000-8000-000000000001'::UUID,
    id
FROM interests
WHERE name IN (
    'Artificial Intelligence',
    'Web Development',
    'Freelancing'
);

INSERT INTO user_interests (
    freelancer_profile_id,
    interest_id
)
SELECT
    '20000000-0000-4000-8000-000000000002'::UUID,
    id
FROM interests
WHERE name IN (
    'Design',
    'Marketing',
    'Freelancing'
);


-- =====================================================
-- 9. CAREER GOALS
-- =====================================================

INSERT INTO career_goals (
    freelancer_profile_id,
    target_role,
    target_industry,
    target_level,
    description
)
VALUES
(
    '20000000-0000-4000-8000-000000000001',
    'Backend Developer',
    'Technology',
    'Junior',
    'Become a professional Python backend developer.'
),
(
    '20000000-0000-4000-8000-000000000002',
    'UI/UX Designer',
    'Digital Design',
    'Entry Level',
    'Build a strong design portfolio and secure freelance projects.'
);

COMMIT;

-- END OF SEED DATA
