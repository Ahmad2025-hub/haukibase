BEGIN;

SELECT plan(40);

SELECT has_extension('pgtap', 'pgTAP extension should be available');

SELECT has_table('public', 'User', 'employees table should exist');

SELECT has_column('public', 'User', 'cuid2', 'employees should have cuid2 column');
SELECT has_column('public', 'User', 'user_name', 'employees should have user_name column');
SELECT has_column('public', 'User', 'created_at', 'employees should have created_at column');

SELECT has_table('public', 'Rating', 'employees table should exist');

SELECT has_column('public', 'Rating', 'cuid2', 'employees should have cuid2 column');
SELECT has_column('public', 'Rating', 'score', 'employees should have score column');
SELECT has_column('public', 'Rating', 'created_at', 'employees should have created_at column');

SELECT has_table('public', 'Answer', 'employees table should exist');

SELECT has_column('public', 'Answer', 'cuid2', 'employees should have cuid2 column');
SELECT has_column('public', 'Answer', 'content', 'employees should have content column');
SELECT has_column('public', 'Answer', 'created_at', 'employees should have created_at column');

SELECT has_table('public', 'Question', 'employees table should exist');

SELECT has_column('public', 'Question', 'cuid2', 'employees should have cuid2 column');
SELECT has_column('public', 'Question', 'content', 'employees should have content column');
SELECT has_column('public', 'Question', 'gold_standard', 'employees should have gold_standard column');
SELECT has_column('public', 'Question', 'created_at', 'employees should have created_at column');

SELECT has_table('public', 'Run', 'employees table should exist');

SELECT has_column('public', 'Run', 'cuid2', 'employees should have cuid2 column');
SELECT has_column('public', 'Run', 'model', 'employees should have model column');
SELECT has_column('public', 'Run', 'temperature', 'employees should have temperature column');
SELECT has_column('public', 'Run', 'max_tokens', 'employees should have max_tokens column');
SELECT has_column('public', 'Run', 'created_at', 'employees should have created_at column');

SELECT has_table('public', 'Experiment', 'employees table should exist');

SELECT has_column('public', 'Experiment', 'cuid2', 'employees should have cuid2 column');
SELECT has_column('public', 'Experiment', 'commit_id', 'employees should have commit_id column');
SELECT has_column('public', 'Experiment', 'filename', 'employees should have filename column');
SELECT has_column('public', 'Experiment', 'data_version', 'employees should have data_version column');

SELECT has_column('public', 'Rating', 'user_cuid2', 'employees should have user_cuid2 column');
SELECT has_column('public', 'Rating', 'answer_cuid2', 'employees should have answer_cuid2 column');
SELECT has_column('public', 'Answer', 'run_cuid2', 'employees should have run_cuid2 column');
SELECT has_column('public', 'Answer', 'question_cuid2', 'employees should have question_cuid2 column');
SELECT has_column('public', 'Experiment', 'run_cuid2', 'employees should have run_cuid2 column');

SELECT col_is_pk('public', 'User', 'cuid2', 'cuid2 should be primary key');
SELECT col_is_pk('public', 'Rating', 'cuid2', 'cuid2 should be primary key');
SELECT col_is_pk('public', 'Answer', 'cuid2', 'cuid2 should be primary key');
SELECT col_is_pk('public', 'Experiment', 'cuid2', 'cuid2 should be primary key');
SELECT col_is_pk('public', 'Run', 'cuid2', 'cuid2 should be primary key');

SELECT * FROM finish();

ROLLBACK;
