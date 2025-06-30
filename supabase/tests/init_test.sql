BEGIN;

SELECT plan(8);

SELECT has_extension('pgtap', 'pgTAP extension should be available');

SELECT has_table('auth', 'users', 'auth.users table should exist');

SELECT has_table('public', 'employees', 'employees table should exist');

SELECT has_column('public', 'employees', 'id', 'employees should have id column');
SELECT has_column('public', 'employees', 'name', 'employees should have name column');
SELECT has_column('public', 'employees', 'email', 'employees should have email column');
SELECT has_column('public', 'employees', 'created_at', 'employees should have created_at column');

SELECT col_is_pk('public', 'employees', 'id', 'id should be primary key');

SELECT * FROM finish();

ROLLBACK;