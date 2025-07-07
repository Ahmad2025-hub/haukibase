-- HaukiBase Schema --
CREATE TABLE IF NOT EXISTS "User" (
    cuid2 VARCHAR PRIMARY KEY,
    user_name VARCHAR NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS "Rating" (
    cuid2 VARCHAR PRIMARY KEY,
    score INTEGER NOT NULL,
-- HaukiBase Schema --
CREATE TABLE IF NOT EXISTS evaluation_user (
    cuid2 VARCHAR PRIMARY KEY,
    user_name VARCHAR NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS rating (
    cuid2 VARCHAR PRIMARY KEY,
    score INTEGER NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS answer (
    cuid2 VARCHAR PRIMARY KEY,
    content TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS question (
    cuid2 VARCHAR PRIMARY KEY,
    content TEXT NOT NULL,
    gold_standard TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS run (
    cuid2 VARCHAR PRIMARY KEY,
    model VARCHAR NOT NULL,
    temperature FLOAT,
    max_tokens INTEGER,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS experiment (
    cuid2 VARCHAR PRIMARY KEY,
    commit_id VARCHAR,
    filename VARCHAR NOT NULL,
    data_version TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE rating 
ADD COLUMN user_cuid2 VARCHAR REFERENCES evaluation_user(cuid2);

ALTER TABLE rating 
ADD COLUMN answer_cuid2 VARCHAR REFERENCES answer(cuid2);

ALTER TABLE answer 
ADD COLUMN run_cuid2 VARCHAR REFERENCES run(cuid2);

ALTER TABLE answer 
ADD COLUMN question_cuid2 VARCHAR REFERENCES question(cuid2);

ALTER TABLE run
ADD COLUMN experiment_cuid2 VARCHAR REFERENCES experiment(cuid2);

-- RLS aktivieren
ALTER TABLE evaluation_user ENABLE ROW LEVEL SECURITY;
ALTER TABLE question ENABLE ROW LEVEL SECURITY;
ALTER TABLE answer ENABLE ROW LEVEL SECURITY;
ALTER TABLE rating ENABLE ROW LEVEL SECURITY;
ALTER TABLE run ENABLE ROW LEVEL SECURITY;
ALTER TABLE experiment ENABLE ROW LEVEL SECURITY;

-- Policies (öffentlich lesbar + beschreibbar)
CREATE POLICY "Allow INSERT on evaluation_user" ON evaluation_user FOR INSERT TO public WITH CHECK (true);
CREATE POLICY "Allow SELECT on evaluation_user" ON evaluation_user FOR SELECT TO public USING (true);

CREATE POLICY "Allow INSERT on question" ON question FOR INSERT TO public WITH CHECK (true);
CREATE POLICY "Allow SELECT on question" ON question FOR SELECT TO public USING (true);

CREATE POLICY "Allow INSERT on answer" ON answer FOR INSERT TO public WITH CHECK (true);
CREATE POLICY "Allow SELECT on answer" ON answer FOR SELECT TO public USING (true);

CREATE POLICY "Allow INSERT on rating" ON rating FOR INSERT TO public WITH CHECK (true);
CREATE POLICY "Allow SELECT on rating" ON rating FOR SELECT TO public USING (true);

CREATE POLICY "Allow INSERT on run" ON run FOR INSERT TO public WITH CHECK (true);
CREATE POLICY "Allow SELECT on run" ON run FOR SELECT TO public USING (true);

CREATE POLICY "Allow INSERT on experiment" ON experiment FOR INSERT TO public WITH CHECK (true);
CREATE POLICY "Allow SELECT on experiment" ON experiment FOR SELECT TO public USING (true);

-- GRANT usage to anon
GRANT SELECT, INSERT ON evaluation_user TO public;
GRANT SELECT, INSERT ON question TO public;
GRANT SELECT, INSERT ON answer TO public;
GRANT SELECT, INSERT ON rating TO public;
GRANT SELECT, INSERT ON run TO public;
GRANT SELECT, INSERT ON experiment TO public;

-- Schutz vor Update/Delete
CREATE OR REPLACE FUNCTION prevent_update_delete()
RETURNS TRIGGER AS $$
BEGIN
    RAISE EXCEPTION 'This is an append-only database. UPDATE and DELETE operations are not allowed.';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER prevent_evaluation_user_update_delete
    BEFORE UPDATE OR DELETE ON evaluation_user
    FOR EACH ROW EXECUTE FUNCTION prevent_update_delete();

CREATE TRIGGER prevent_question_update_delete
    BEFORE UPDATE OR DELETE ON question
    FOR EACH ROW EXECUTE FUNCTION prevent_update_delete();

CREATE TRIGGER prevent_answer_update_delete
    BEFORE UPDATE OR DELETE ON answer
    FOR EACH ROW EXECUTE FUNCTION prevent_update_delete();

CREATE TRIGGER prevent_rating_update_delete
    BEFORE UPDATE OR DELETE ON rating
    FOR EACH ROW EXECUTE FUNCTION prevent_update_delete();

CREATE TRIGGER prevent_run_update_delete
    BEFORE UPDATE OR DELETE ON run
    FOR EACH ROW EXECUTE FUNCTION prevent_update_delete();

CREATE TRIGGER prevent_experiment_update_delete
    BEFORE UPDATE OR DELETE ON experiment
    FOR EACH ROW EXECUTE FUNCTION prevent_update_delete();
