BEGIN;

SELECT plan(40);

SELECT has_extension('pgtap', 'pgTAP extension should be available');

SELECT has_table('public', 'evaluation_user', 'evaluation_user table should exist');

SELECT has_column('public', 'evaluation_user', 'cuid2', 'evaluation_user should have cuid2 column');
SELECT has_column('public', 'evaluation_user', 'user_name', 'evaluation_user should have user_name column');
SELECT has_column('public', 'evaluation_user', 'created_at', 'evaluation_user should have created_at column');

SELECT has_table('public', 'rating', 'rating table should exist');

SELECT has_column('public', 'rating', 'cuid2', 'rating should have cuid2 column');
SELECT has_column('public', 'rating', 'score', 'rating should have score column');
SELECT has_column('public', 'rating', 'created_at', 'rating should have created_at column');

SELECT has_table('public', 'answer', 'answer table should exist');

SELECT has_column('public', 'answer', 'cuid2', 'answer should have cuid2 column');
SELECT has_column('public', 'answer', 'content', 'answer should have content column');
SELECT has_column('public', 'answer', 'created_at', 'answer should have created_at column');

SELECT has_table('public', 'question', 'question table should exist');

SELECT has_column('public', 'question', 'cuid2', 'question should have cuid2 column');
SELECT has_column('public', 'question', 'content', 'question should have content column');
SELECT has_column('public', 'question', 'gold_standard', 'question should have gold_standard column');
SELECT has_column('public', 'question', 'created_at', 'question should have created_at column');

SELECT has_table('public', 'lab_run', 'lab_run table should exist');

SELECT has_column('public', 'lab_run', 'cuid2', 'lab_run should have cuid2 column');
SELECT has_column('public', 'lab_run', 'model', 'lab_run should have model column');
SELECT has_column('public', 'lab_run', 'temperature', 'lab_run should have temperature column');
SELECT has_column('public', 'lab_run', 'max_tokens', 'lab_run should have max_tokens column');
SELECT has_column('public', 'lab_run', 'created_at', 'lab_run should have created_at column');

SELECT has_table('public', 'experiment', 'experiment table should exist');

SELECT has_column('public', 'experiment', 'cuid2', 'experiment should have cuid2 column');
SELECT has_column('public', 'experiment', 'commit_id', 'experiment should have commit_id column');
SELECT has_column('public', 'experiment', 'filename', 'experiment should have filename column');
SELECT has_column('public', 'experiment', 'data_version', 'experiment should have data_version column');

SELECT has_column('public', 'rating', 'user_cuid2', 'rating should have user_cuid2 column');
SELECT has_column('public', 'rating', 'answer_cuid2', 'rating should have answer_cuid2 column');
SELECT has_column('public', 'answer', 'lab_run_cuid2', 'answer should have lab_run_cuid2 column');
SELECT has_column('public', 'answer', 'question_cuid2', 'answer should have question_cuid2 column');
SELECT has_column('public', 'experiment', 'lab_run_cuid2', 'experiment should have lab_run_cuid2 column');

SELECT col_is_pk('public', 'evaluation_user', 'cuid2', 'cuid2 should be primary key');
SELECT col_is_pk('public', 'rating', 'cuid2', 'cuid2 should be primary key');
SELECT col_is_pk('public', 'answer', 'cuid2', 'cuid2 should be primary key');
SELECT col_is_pk('public', 'experiment', 'cuid2', 'cuid2 should be primary key');
SELECT col_is_pk('public', 'lab_run', 'cuid2', 'cuid2 should be primary key');

SELECT * FROM finish();

ROLLBACK;
