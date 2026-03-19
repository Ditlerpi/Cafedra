--Проверка связей - кто что ведет
SELECT 
    t.full_name as "Преподаватель",
    s.name as "Предмет", 
    lt.name as "Тип занятия",
    h.hours_count as "Часы",
    w.status as "Статус"
FROM workload w
JOIN teacher t ON w.teacher_id = t.id
JOIN hours h ON w.hours_id = h.id
JOIN subject s ON h.subject_id = s.id
JOIN lesson_type lt ON h.lesson_type_id = lt.id;
DROP TABLE IF EXISTS specialty CASCADE;