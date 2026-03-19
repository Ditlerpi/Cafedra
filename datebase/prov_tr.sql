--ПРОВЕРКА ТРИГГЕРОВ

-- Триггер двойного назначения
INSERT INTO workload (department_id, hours_id, teacher_id, status) 
VALUES (1, 1, 1, 'В работе'); 

INSERT INTO workload (department_id, hours_id, teacher_id, status) 
VALUES (1, 1, 2, 'В работе'); -- ошибка
/*
INSERT INTO hours (student_stream_id, subject_id, lesson_type_id, hours_count) 
VALUES (1, 1, 2, 1000) RETURNING id;--выводим айди именно этих часов

INSERT INTO workload (department_id, hours_id, teacher_id, status) 
VALUES (1, 5, 1, 'В работе'); --ошибка
*/