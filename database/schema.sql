
-- =====================================================
-- TALENT FORGE
-- Module 1: PostgreSQL Database Schema
-- =====================================================

BEGIN;

-- =====================================================
-- TABLE 1: USERS
-- =====================================================

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    email VARCHAR(254) NOT NULL,
    password_hash TEXT NOT NULL,

    role VARCHAR(20) NOT NULL
        CHECK (role IN ('freelancer', 'client')),

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (id, role),

    CHECK (email = BTRIM(email)),
    CHECK (LENGTH(email) > 0),
    CHECK (LENGTH(password_hash) > 0)
);

CREATE UNIQUE INDEX uq_users_email
ON users (LOWER(email));


-- =====================================================
-- TABLE 2: FREELANCER PROFILES
-- =====================================================

CREATE TABLE freelancer_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL UNIQUE,

    role VARCHAR(20) NOT NULL DEFAULT 'freelancer'
        CHECK (role = 'freelancer'),

    full_name VARCHAR(150) NOT NULL,
    location VARCHAR(200),
    bio TEXT,

    experience_level VARCHAR(20)
        NOT NULL DEFAULT 'Beginner'
        CHECK (
            experience_level IN (
                'Beginner',
                'Intermediate',
                'Advanced',
                'Expert'
            )
        ),

    years_of_experience NUMERIC(5, 1)
        CHECK (years_of_experience >= 0),

    cv_file_key TEXT,
    cv_original_filename VARCHAR(255),
    cv_mime_type VARCHAR(150),
    cv_size_bytes BIGINT
        CHECK (cv_size_bytes >= 0),

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    FOREIGN KEY (user_id, role)
        REFERENCES users (id, role)
        ON DELETE CASCADE,

    CHECK (LENGTH(BTRIM(full_name)) > 0)
);


-- =====================================================
-- TABLE 3: CLIENT PROFILES
-- =====================================================

CREATE TABLE client_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL UNIQUE,

    role VARCHAR(20) NOT NULL DEFAULT 'client'
        CHECK (role = 'client'),

    full_name VARCHAR(150) NOT NULL,
    company_name VARCHAR(200) NOT NULL,
    location VARCHAR(200),
    company_description TEXT,
    website TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    FOREIGN KEY (user_id, role)
        REFERENCES users (id, role)
        ON DELETE CASCADE,

    CHECK (LENGTH(BTRIM(full_name)) > 0),
    CHECK (LENGTH(BTRIM(company_name)) > 0)
);


-- =====================================================
-- TABLE 4: EDUCATION
-- =====================================================

CREATE TABLE education (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    freelancer_profile_id UUID NOT NULL
        REFERENCES freelancer_profiles(id)
        ON DELETE CASCADE,

    institution VARCHAR(250) NOT NULL,
    degree VARCHAR(200) NOT NULL,
    field_of_study VARCHAR(200),

    education_level VARCHAR(30)
        NOT NULL DEFAULT 'High School'
        CHECK (
            education_level IN (
                'High School',
                'Diploma',
                'Bachelor''s',
                'Master''s',
                'Doctorate',
                'Other'
            )
        ),

    start_year SMALLINT
        CHECK (start_year BETWEEN 1950 AND 2100),

    graduation_year SMALLINT
        CHECK (graduation_year BETWEEN 1950 AND 2100),

    description TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (
        graduation_year IS NULL
        OR start_year IS NULL
        OR graduation_year >= start_year
    ),

    CHECK (LENGTH(BTRIM(institution)) > 0),
    CHECK (LENGTH(BTRIM(degree)) > 0)
);

CREATE INDEX idx_education_profile
ON education (freelancer_profile_id);


-- =====================================================
-- TABLE 5: SKILLS
-- =====================================================

CREATE TABLE skills (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    name VARCHAR(150) NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (name = BTRIM(name)),
    CHECK (LENGTH(name) > 0)
);

CREATE UNIQUE INDEX uq_skills_name
ON skills (LOWER(name));


-- =====================================================
-- TABLE 6: USER SKILLS
-- =====================================================

CREATE TABLE user_skills (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    freelancer_profile_id UUID NOT NULL
        REFERENCES freelancer_profiles(id)
        ON DELETE CASCADE,

    skill_id UUID NOT NULL
        REFERENCES skills(id)
        ON DELETE RESTRICT,

    self_claimed_level VARCHAR(20) NOT NULL
        CHECK (
            self_claimed_level IN (
                'Beginner',
                'Intermediate',
                'Advanced',
                'Expert'
            )
        ),

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (freelancer_profile_id, skill_id)
);

CREATE INDEX idx_user_skills_skill
ON user_skills (skill_id);


-- =====================================================
-- TABLE 7: INTERESTS
-- =====================================================

CREATE TABLE interests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    name VARCHAR(150) NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (name = BTRIM(name)),
    CHECK (LENGTH(name) > 0)
);

CREATE UNIQUE INDEX uq_interests_name
ON interests (LOWER(name));


-- =====================================================
-- TABLE 8: USER INTERESTS
-- =====================================================

CREATE TABLE user_interests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    freelancer_profile_id UUID NOT NULL
        REFERENCES freelancer_profiles(id)
        ON DELETE CASCADE,

    interest_id UUID NOT NULL
        REFERENCES interests(id)
        ON DELETE RESTRICT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (freelancer_profile_id, interest_id)
);

CREATE INDEX idx_user_interests_interest
ON user_interests (interest_id);


-- =====================================================
-- TABLE 9: CAREER GOALS
-- =====================================================

CREATE TABLE career_goals (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    freelancer_profile_id UUID NOT NULL UNIQUE
        REFERENCES freelancer_profiles(id)
        ON DELETE CASCADE,

    target_role VARCHAR(200) NOT NULL,
    target_industry VARCHAR(200),

    target_level VARCHAR(30)
        NOT NULL DEFAULT 'Entry Level'
        CHECK (
            target_level IN (
                'Entry Level',
                'Junior',
                'Mid-Level',
                'Senior',
                'Lead'
            )
        ),

    description TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (LENGTH(BTRIM(target_role)) > 0)
);


-- =====================================================
-- AUTOMATIC UPDATED_AT FUNCTION
-- =====================================================

CREATE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


-- =====================================================
-- AUTOMATIC UPDATE TRIGGERS
-- =====================================================

CREATE TRIGGER trg_users_updated_at
BEFORE UPDATE ON users
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_freelancer_profiles_updated_at
BEFORE UPDATE ON freelancer_profiles
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_client_profiles_updated_at
BEFORE UPDATE ON client_profiles
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_education_updated_at
BEFORE UPDATE ON education
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_user_skills_updated_at
BEFORE UPDATE ON user_skills
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_career_goals_updated_at
BEFORE UPDATE ON career_goals
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();


COMMIT;

-- =====================================================
-- END OF TALENT FORGE MODULE 1 SCHEMA
-- =====================================================
