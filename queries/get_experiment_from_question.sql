SELECT 
  a.*, 
  lr.*, 
  e.commit_id, 
  e.filename, 
  e.data_version
FROM answer a
LEFT JOIN lab_run lr ON a.lab_run_cuid2 = lr.cuid2
LEFT JOIN experiment e ON lr.experiment_cuid2 = e.cuid2
WHERE a.cuid2 = 'ANSWER_ID';