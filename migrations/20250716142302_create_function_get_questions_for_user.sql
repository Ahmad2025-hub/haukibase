-- delete function if exists
DROP FUNCTION IF EXISTS get_questions_for_user(TEXT, INTEGER, INTEGER);

-- create new function
CREATE OR REPLACE FUNCTION get_questions_for_user(
  p_user_name TEXT,
  p_max_questions INTEGER,
  p_max_answers_per_question INTEGER
)
RETURNS TABLE (
  question_cuid2 TEXT,
  question_text TEXT,
  answer_cuid2 TEXT,
  answer_text TEXT
) AS $$
WITH user_data AS (
  SELECT cuid2 
  FROM evaluation_user 
  WHERE user_name = p_user_name
),
user_rated AS (
  SELECT answer_cuid2
  FROM rating
  WHERE user_cuid2 = (SELECT cuid2 FROM user_data)
),
unrated AS (
  SELECT
    q.cuid2 AS question_cuid2,
    q.content AS question_text,
    a.cuid2 AS answer_cuid2,
    a.content AS answer_text,
    ROW_NUMBER() OVER (
      PARTITION BY q.cuid2
      ORDER BY a.created_at
    ) AS answer_rank
  FROM question q
  JOIN answer a ON a.question_cuid2 = q.cuid2
  LEFT JOIN user_rated ur ON ur.answer_cuid2 = a.cuid2
  WHERE ur.answer_cuid2 IS NULL
),
limited_answers AS (
  SELECT *
  FROM unrated
  WHERE answer_rank <= p_max_answers_per_question
),
questions_ranked AS (
  SELECT
    question_cuid2,
    question_text,
    ROW_NUMBER() OVER (ORDER BY question_cuid2) AS question_rank
  FROM limited_answers
  GROUP BY question_cuid2, question_text
),
limited_questions AS (
  SELECT question_cuid2, question_text
  FROM questions_ranked
  WHERE question_rank <= p_max_questions
)
SELECT
  lq.question_cuid2,
  lq.question_text,
  la.answer_cuid2,
  la.answer_text
FROM limited_questions lq
JOIN limited_answers la ON la.question_cuid2 = lq.question_cuid2
ORDER BY lq.question_cuid2, la.answer_rank;
$$ LANGUAGE SQL;
