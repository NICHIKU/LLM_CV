PRAGMA foreign_keys = ON; -- utile en SQLite

-- =========================================================
-- PERSON
-- =========================================================

CREATE TABLE person (
  id            INTEGER PRIMARY KEY,
  photo_url     TEXT,
  first_name    TEXT NOT NULL,
  last_name     TEXT NOT NULL,
  phone         TEXT,
  email         TEXT UNIQUE,
  city          TEXT
);

-- =========================================================
-- SKILLS & CATEGORIES
-- =========================================================

CREATE TABLE categories (
  id         INTEGER PRIMARY KEY,
  name       TEXT NOT NULL,
  sort_order INTEGER DEFAULT 0
);

CREATE TABLE skills (
  id           INTEGER PRIMARY KEY,
  name         TEXT NOT NULL,
  category_id  INTEGER,
  FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL
);

CREATE TABLE person_skills (
  id         INTEGER PRIMARY KEY,
  person_id  INTEGER NOT NULL,
  skill_id   INTEGER NOT NULL,
  level      INTEGER,
  UNIQUE (person_id, skill_id),
  FOREIGN KEY (person_id) REFERENCES person(id) ON DELETE CASCADE,
  FOREIGN KEY (skill_id)  REFERENCES skills(id) ON DELETE CASCADE
);

-- =========================================================
-- COMPANIES & EXPERIENCES
-- =========================================================

CREATE TABLE companies (
  id    INTEGER PRIMARY KEY,
  name  TEXT NOT NULL,
  city  TEXT
);

CREATE TABLE experiences (
  id                    INTEGER PRIMARY KEY,
  job_title             TEXT NOT NULL,
  description           TEXT,
  start_date            DATE,
  end_date              DATE,
  parent_experience_id  INTEGER,
  company_id            INTEGER,
  person_id             INTEGER,
  FOREIGN KEY (person_id)            REFERENCES person(id) ON DELETE CASCADE,
  FOREIGN KEY (parent_experience_id) REFERENCES experiences(id) ON DELETE SET NULL,
  FOREIGN KEY (company_id)           REFERENCES companies(id) ON DELETE SET NULL
);

-- =========================================================
-- EDUCATION
-- =========================================================

CREATE TABLE schools (
  id    INTEGER PRIMARY KEY,
  name  TEXT NOT NULL,
  city  TEXT
);

CREATE TABLE educations (
  id          INTEGER PRIMARY KEY,
  title       TEXT NOT NULL,
  level       TEXT,
  start_date  DATE,
  end_date    DATE,
  person_id   INTEGER NOT NULL,
  school_id   INTEGER,
  FOREIGN KEY (person_id) REFERENCES person(id) ON DELETE CASCADE,
  FOREIGN KEY (school_id) REFERENCES schools(id) ON DELETE SET NULL
);

-- =========================================================
-- CERTIFICATIONS
-- =========================================================

CREATE TABLE certifications (
  id           INTEGER PRIMARY KEY,
  title        TEXT NOT NULL,
  type         TEXT,
  level        TEXT,
  date         DATE,
  organization TEXT,
  person_id    INTEGER NOT NULL,
  FOREIGN KEY (person_id) REFERENCES person(id) ON DELETE CASCADE
);

-- =========================================================
-- CONTRIBUTIONS
-- =========================================================

CREATE TABLE contributions (
  id          INTEGER PRIMARY KEY,
  title       TEXT NOT NULL,
  type        TEXT CHECK (type IN ('open_source','side_project','conference','talk','meetup')),
  date        DATE,
  description TEXT,
  person_id   INTEGER NOT NULL,
  FOREIGN KEY (person_id) REFERENCES person(id) ON DELETE CASCADE
);

CREATE TABLE links (
  id               INTEGER PRIMARY KEY,
  name             TEXT NOT NULL,
  link_type        TEXT,
  url              TEXT NOT NULL,
  person_id        INTEGER,
  contribution_id  INTEGER,
  CHECK (person_id IS NOT NULL OR contribution_id IS NOT NULL),
  FOREIGN KEY (person_id)       REFERENCES person(id)        ON DELETE CASCADE,
  FOREIGN KEY (contribution_id) REFERENCES contributions(id) ON DELETE CASCADE
);

-- =========================================================
-- RESUMES + RULES
-- =========================================================

CREATE TABLE resumes (
  id         INTEGER PRIMARY KEY,
  job_title  TEXT,
  about      TEXT,
  person_id  INTEGER NOT NULL,
  FOREIGN KEY (person_id) REFERENCES person(id) ON DELETE CASCADE
);

CREATE TABLE resume_rules (
  id              INTEGER PRIMARY KEY,
  resume_id       INTEGER NOT NULL,
  applied_to_id   INTEGER,
  applied_to_type TEXT NOT NULL CHECK (
                    applied_to_type IN (
                      'experience','education','certification',
                      'contribution','skill','link','achievement'
                    )
                  ),
  hidden          INTEGER NOT NULL DEFAULT 0,
  is_featured     INTEGER NOT NULL DEFAULT 0,
  sort_order      INTEGER DEFAULT 0,
  FOREIGN KEY (resume_id) REFERENCES resumes(id) ON DELETE CASCADE
);

-- =========================================================
-- ACHIEVEMENTS (polymorphic)
-- =========================================================

CREATE TABLE achievements (
  id           INTEGER PRIMARY KEY,
  description  TEXT NOT NULL,
  source_type  TEXT NOT NULL CHECK (
                  source_type IN ('experience','contribution','education','certification')
                ),
  source_id    INTEGER NOT NULL
);

-- =========================================================
-- SKILL USAGE (NOW POINTS TO PERSON_SKILLS)
-- =========================================================

CREATE TABLE skill_usages (
  id              INTEGER PRIMARY KEY,
  person_skill_id INTEGER NOT NULL,
  context_type    TEXT NOT NULL CHECK (
                    context_type IN ('experience','contribution','education','certification')
                  ),
  context_id      INTEGER NOT NULL,
  FOREIGN KEY (person_skill_id) REFERENCES person_skills(id) ON DELETE CASCADE
);

-- =========================================================
-- HOBBIES
-- =========================================================

CREATE TABLE hobbies (
  id        INTEGER PRIMARY KEY,
  name      TEXT NOT NULL,
  person_id INTEGER NOT NULL,
  FOREIGN KEY (person_id) REFERENCES person(id) ON DELETE CASCADE
);

-- =========================================================
-- INDEXES
-- =========================================================

CREATE INDEX idx_experiences_company  ON experiences(company_id);
CREATE INDEX idx_experiences_parent   ON experiences(parent_experience_id);
CREATE INDEX idx_skills_category      ON skills(category_id);
CREATE INDEX idx_person_skills_person ON person_skills(person_id);
CREATE INDEX idx_person_skills_skill  ON person_skills(skill_id);
CREATE INDEX idx_skill_usages_ps      ON skill_usages(person_skill_id);
CREATE INDEX idx_skill_usages_context ON skill_usages(context_type, context_id);
CREATE INDEX idx_contrib_person       ON contributions(person_id);
CREATE INDEX idx_links_person         ON links(person_id);
CREATE INDEX idx_links_contrib        ON links(contribution_id);
CREATE INDEX idx_edu_person           ON educations(person_id);
CREATE INDEX idx_cert_person          ON certifications(person_id);
CREATE INDEX idx_resumes_person       ON resumes(person_id);
CREATE INDEX idx_rules_resume         ON resume_rules(resume_id);
