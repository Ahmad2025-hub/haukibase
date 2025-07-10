SELECT q.*
FROM question q
WHERE q.cuid2 NOT IN (
    SELECT a.question_cuid2
    FROM answer a
    JOIN rating r ON r.answer_cuid2 = a.cuid2
    WHERE r.user_cuid2 = '<USER_CUID2>'
);