SELECT DISTINCT q.*
FROM answer a
JOIN question q ON a.question_cuid2 = q.cuid2
WHERE NOT EXISTS (
    SELECT 1
    FROM rating r
    JOIN evaluation_user eu ON r.user_cuid2 = eu.cuid2
    WHERE r.answer_cuid2 = a.cuid2
      AND eu.user_name = '<USER_CUID2>'
);