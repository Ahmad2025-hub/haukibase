-- wählt die Antworten mit Bewertung > 10 aus und gibt weitere informationen zu ihr aus
SELECT
    r.score,
    u.user_name,
    q.content AS question_text,
    a.content AS answer_text,
    r.created_at AS rating_date
FROM
    rating AS r
JOIN
    evaluation_user AS u ON r.user_cuid2 = u.cuid2
JOIN
    answer AS a ON r.answer_cuid2 = a.cuid2
JOIN
    question AS q ON a.question_cuid2 = q.cuid2
WHERE 
    r.score > 10;
