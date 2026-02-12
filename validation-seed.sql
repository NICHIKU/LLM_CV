-- Validation Seed for Job Application Factory (small, deterministic)
PRAGMA foreign_keys = ON;

-- Clean tables (works for SQLite, ignore errors if empty)
DELETE FROM achievements;
DELETE FROM links;
DELETE FROM skill_usages;
DELETE FROM resume_rules;
DELETE FROM resumes;
DELETE FROM certifications;
DELETE FROM educations;
DELETE FROM contributions;
DELETE FROM hobbies;
DELETE FROM person_skills;
DELETE FROM experiences;
DELETE FROM companies;
DELETE FROM skills;
DELETE FROM categories;
DELETE FROM schools;
DELETE FROM person;

-- Persons
INSERT INTO person (id, photo_url, first_name, last_name, phone, email, city) VALUES
(1, NULL, 'Alice', 'Martin', '+33 600000001', 'alice@example.com', 'Lille'),
(2, NULL, 'Bob',   'Durand', '+33 600000002', 'bob@example.com',   'Paris'),
(3, NULL, 'Carol', 'Petit',  '+33 600000003', 'carol@example.com', 'Lyon');

-- Categories
INSERT INTO categories (id, name, sort_order) VALUES
(1, 'Backend / DevOps', 1),
(2, 'Frontend / Mobile', 2),
(3, 'Data / Methods', 3);

-- Skills
INSERT INTO skills (id, name, category_id) VALUES
(1, 'Node.js', 1),
(2, 'Kubernetes', 1),
(3, 'React', 2),
(4, 'SQL', 3),
(5, 'Python', 3),
(6, 'Scrum', 3);

-- Person skills
INSERT INTO person_skills (id, person_id, skill_id, level) VALUES
(1, 1, 1, 5), -- Alice Node
(2, 1, 3, 4), -- Alice React
(3, 1, 4, 3), -- Alice SQL
(4, 2, 1, 3), -- Bob Node
(5, 2, 2, 4), -- Bob K8s
(6, 2, 5, 4), -- Bob Python
(7, 3, 3, 4), -- Carol React
(8, 3, 6, 5); -- Carol Scrum

-- Companies
INSERT INTO companies (id, name, city) VALUES
(1, 'Acme', 'Lille'),
(2, 'BetaCorp', 'Paris'),
(3, 'Cypher', 'Lyon');

-- Experiences (ensure Acme employs 3 distinct persons; ensure a 90+ day gap for Alice between exp1 end and exp2 start)
INSERT INTO experiences (id, job_title, description, start_date, end_date, parent_experience_id, company_id, person_id) VALUES
(1, 'Software Engineer', 'APIs backend', '2019-01-01', '2020-06-30', NULL, 1, 1), -- Alice @ Acme
(2, 'Senior Engineer',   'Frontend work', '2020-10-01', '2022-12-31', NULL, 2, 1), -- Alice @ BetaCorp (gap from 2020-06-30 to 2020-10-01)
(3, 'Software Engineer', 'Data pipelines', '2018-01-01', '2019-12-31', NULL, 1, 2), -- Bob @ Acme
(4, 'Tech Lead',         'Leadership', '2021-02-01', NULL, NULL, 1, 3), -- Carol @ Acme (current)
(5, 'Backend Dev',       'Microservices', '2020-02-01', '2021-01-31', NULL, 3, 2), -- Bob @ Cypher
(6, 'Staff Engineer',    'Platform', '2023-01-01', NULL, NULL, 1, 1); -- Alice @ Acme (current)

-- Schools & Educations
INSERT INTO schools (id, name, city) VALUES (1, 'IUT A Lille 1', 'Lille');

INSERT INTO educations (id, title, level, start_date, end_date, person_id, school_id) VALUES
(1, 'DUT GEII', 'DUT', '2001-09-01', '2003-06-30', 1, 1),
(2, 'Licence Info', 'Licence', '2004-09-01', '2007-06-30', 2, 1);

-- Certifications
INSERT INTO certifications (id, title, type, level, date, organization, person_id) VALUES
(1, 'AWS Certified', 'vendor', 'associate', '2020-05-10', 'Amazon', 2);

-- Resumes
INSERT INTO resumes (id, job_title, about, person_id) VALUES
(1, 'CTO / Tech Lead', 'Full‑stack & product oriented', 1),
(2, 'DevOps Engineer', 'Cloud & Platform', 2),
(3, 'Frontend Lead', 'UX & Delivery', 3);

-- Contributions (some without links)
INSERT INTO contributions (id, title, type, date, description, person_id) VALUES
(1, 'Conference talk', 'conference', '2021-05-01', 'Talk about React patterns', 1), -- no link (to test #3)
(2, 'Open-source contribution', 'open_source', '2022-03-01', 'Node.js lib fix', 1), -- will have a link
(3, 'Meetup speaker', 'meetup', '2019-04-15', 'Kubernetes intro', 2); -- no link

-- Links (people + only contribution #2)
INSERT INTO links (id, name, link_type, url, person_id, contribution_id) VALUES
(1, 'LinkedIn Alice', 'linkedin', 'https://linkedin.com/in/alice', 1, NULL),
(2, 'LinkedIn Bob',   'linkedin', 'https://linkedin.com/in/bob',   2, NULL),
(3, 'LinkedIn Carol', 'linkedin', 'https://linkedin.com/in/carol', 3, NULL),
(4, 'GitHub Alice',   'github',   'https://github.com/alice', 1, NULL),
(5, 'Talk URL',       'url',      'https://example.com/oss/2', NULL, 2); -- link for contribution #2 only

-- Achievements (one valid, one orphan to test integrity)
INSERT INTO achievements (id, description, source_type, source_id) VALUES
(1, 'Delivery excellence', 'experience', 1),   -- valid
(2, 'Community award',     'contribution', 2), -- valid
(3, 'Orphan record',       'experience', 999); -- invalid (to be detected in #9)

-- Skill usages
-- Alice: exp1 uses Node & SQL; exp2 uses React; exp6 uses Node
INSERT INTO skill_usages (id, person_skill_id, context_type, context_id) VALUES
(1, 1, 'experience', 1),
(2, 3, 'experience', 1),
(3, 2, 'experience', 2),
(4, 1, 'experience', 6),
(5, 2, 'contribution', 2),

-- Bob: exp3 Node + K8s; cert1 Python
(6, 4, 'experience', 3),
(7, 5, 'experience', 3),
(8, 6, 'certification', 1),

-- Carol: exp4 React + Scrum
(9, 7, 'experience', 4),
(10, 8, 'experience', 4);