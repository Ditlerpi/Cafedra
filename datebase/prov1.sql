--проверка сколько существует записей
SELECT 'department' as table_name, COUNT(*) as count FROM department
UNION ALL SELECT 'speciality', COUNT(*) FROM speciality
UNION ALL SELECT 'student_stream', COUNT(*) FROM student_stream
UNION ALL SELECT 'student_group', COUNT(*) FROM student_group
UNION ALL SELECT 'lesson_type', COUNT(*) FROM lesson_type
UNION ALL SELECT 'curriculum', COUNT(*) FROM curriculum
UNION ALL SELECT 'subject', COUNT(*) FROM subject
UNION ALL SELECT 'teacher', COUNT(*) FROM teacher
UNION ALL SELECT 'hours', COUNT(*) FROM hours
UNION ALL SELECT 'workload', COUNT(*) FROM workload;