SELECT 
  a.*, 
  q.*, 
  lr.*, 
  e.*
FROM answer a
LEFT JOIN question q ON a.question_cuid2 = q.cuid2
LEFT JOIN lab_run lr ON a.lab_run_cuid2 = lr.cuid2
LEFT JOIN experiment e ON lr.experiment_cuid2 = e.cuid2
WHERE a.cuid2 = 'ANSWER_ID';
