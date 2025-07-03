-- HaukiBase Schema --
CREATE TABLE IF NOT EXISTS "User" (
    cuid2 VARCHAR PRIMARY KEY,
    user_name VARCHAR NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS "Rating" (
    cuid2 VARCHAR PRIMARY KEY,
    score INTEGER NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS "Answer" (
    cuid2 VARCHAR PRIMARY KEY,
    content TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS "Question" (
    cuid2 VARCHAR PRIMARY KEY,
    content TEXT NOT NULL,
    gold_standard TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS "Run" (
    cuid2 VARCHAR PRIMARY KEY,
    model VARCHAR NOT NULL,
    temperature FLOAT,
    max_tokens INTEGER,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS "Experiment" (
    cuid2 VARCHAR PRIMARY KEY,
    commit_id VARCHAR,
    filename VARCHAR NOT NULL,
    data_version TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE "Rating" 
ADD COLUMN user_cuid2 VARCHAR REFERENCES "User"(cuid2);

ALTER TABLE "Rating" 
ADD COLUMN answer_cuid2 VARCHAR REFERENCES "Answer"(cuid2);

ALTER TABLE "Answer" 
ADD COLUMN run_cuid2 VARCHAR REFERENCES "Run"(cuid2);

ALTER TABLE "Answer" 
ADD COLUMN question_cuid2 VARCHAR REFERENCES "Question"(cuid2);

ALTER TABLE "Experiment" 
ADD COLUMN run_cuid2 VARCHAR REFERENCES "Run"(cuid2);

ALTER TABLE "User" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Question" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Answer" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Rating" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Run" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Experiment" ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Allow INSERT on User" ON "User" FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow SELECT on User" ON "User" FOR SELECT USING (true);

CREATE POLICY "Allow INSERT on Question" ON "Question" FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow SELECT on Question" ON "Question" FOR SELECT USING (true);

CREATE POLICY "Allow INSERT on Answer" ON "Answer" FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow SELECT on Answer" ON "Answer" FOR SELECT USING (true);

CREATE POLICY "Allow INSERT on Rating" ON "Rating" FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow SELECT on Rating" ON "Rating" FOR SELECT USING (true);

CREATE POLICY "Allow INSERT on Run" ON "Run" FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow SELECT on Run" ON "Run" FOR SELECT USING (true);

CREATE POLICY "Allow INSERT on Experiment" ON "Experiment" FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow SELECT on Experiment" ON "Experiment" FOR SELECT USING (true);

CREATE OR REPLACE FUNCTION prevent_update_delete()
RETURNS TRIGGER AS $$
BEGIN
    RAISE EXCEPTION 'This is an append-only database. UPDATE and DELETE operations are not allowed.';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER  prevent_user_update_delete
    BEFORE UPDATE OR DELETE ON "User"
    FOR EACH ROW EXECUTE FUNCTION prevent_update_delete();

CREATE TRIGGER prevent_question_update_delete
    BEFORE UPDATE OR DELETE ON "Question"
    FOR EACH ROW EXECUTE FUNCTION prevent_update_delete();

CREATE TRIGGER prevent_answer_update_delete
    BEFORE UPDATE OR DELETE ON "Answer"
    FOR EACH ROW EXECUTE FUNCTION prevent_update_delete();

CREATE TRIGGER prevent_rating_update_delete
    BEFORE UPDATE OR DELETE ON "Rating"
    FOR EACH ROW EXECUTE FUNCTION prevent_update_delete();

CREATE TRIGGER prevent_run_update_delete
    BEFORE UPDATE OR DELETE ON "Run"
    FOR EACH ROW EXECUTE FUNCTION prevent_update_delete();

CREATE TRIGGER prevent_experiment_update_delete
    BEFORE UPDATE OR DELETE ON "Experiment"
    FOR EACH ROW EXECUTE FUNCTION prevent_update_delete();
    