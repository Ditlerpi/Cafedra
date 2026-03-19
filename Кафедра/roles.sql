-- 1. СОЗДАНИЕ РОЛЕЙ (ПОЛЬЗОВАТЕЛЕЙ)
CREATE ROLE teacher_role WITH LOGIN PASSWORD 'temp_password_teacher' NOSUPERUSER NOCREATEDB NOCREATEROLE;
CREATE ROLE head_of_department_role WITH LOGIN PASSWORD 'temp_password_hod' NOSUPERUSER NOCREATEDB NOCREATEROLE;
CREATE ROLE admin_role WITH LOGIN PASSWORD 'temp_password_admin' NOSUPERUSER NOCREATEDB NOCREATEROLE;

-- 2. БАЗОВЫЕ ПРАВА ДОСТУПА
GRANT CONNECT ON DATABASE postgres TO teacher_role, head_of_department_role, admin_role;
GRANT USAGE ON SCHEMA public TO teacher_role, head_of_department_role, admin_role;

-- 3. ПРАВА ДЛЯ TEACHER_ROLE (ПРЕПОДАВАТЕЛЬ)
GRANT SELECT ON 
    department,
    speciality,
    student_stream,
    student_group,
    lesson_type,
    curriculum,
    subject,
    teacher,
    hours,
    workload
TO teacher_role;

-- 4. ПРАВА ДЛЯ HEAD_OF_DEPARTMENT_ROLE (ЗАВЕДУЮЩИЙ КАФЕДРОЙ)
GRANT SELECT ON ALL TABLES IN SCHEMA public TO head_of_department_role;
GRANT INSERT, UPDATE, DELETE ON 
    subject,           -- Управление предметами
    workload,          -- Распределение нагрузки  
    hours,             -- Управление часами
    curriculum,        -- Учебные планы
    teacher            -- Данные преподавателей
TO head_of_department_role;

-- 5. ПРАВА ДЛЯ ADMIN_ROLE (АДМИНИСТРАТОР)
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO admin_role;

-- 6. ПРАВА НА ПОСЛЕДОВАТЕЛЬНОСТИ
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO teacher_role, head_of_department_role, admin_role;

-- 7. ТОНКАЯ НАСТРОЙКА БЕЗОПАСНОСТИ
REVOKE CREATE ON SCHEMA public FROM PUBLIC;

-- Запрещаем изменение структурных справочников преподавателям и завкафедрой
REVOKE INSERT, UPDATE, DELETE ON 
    department,
    speciality, 
    student_stream,
    student_group,
    lesson_type
FROM teacher_role, head_of_department_role;

-- 8. ПРАВА НА ФУНКЦИИ
GRANT EXECUTE ON FUNCTION get_teacher_workload(integer) TO teacher_role, head_of_department_role, admin_role;
GRANT EXECUTE ON FUNCTION get_teacher_curriculum_info(integer) TO teacher_role, head_of_department_role, admin_role;
GRANT EXECUTE ON FUNCTION get_department_workload_report(integer) TO head_of_department_role, admin_role;

-- 9. ОБНОВЛЕНИЕ КОММЕНТАРИЕВ
COMMENT ON ROLE teacher_role IS 'Роль преподавателя. Может просматривать данные о нагрузке, планах и предметах.';
COMMENT ON ROLE head_of_department_role IS 'Роль заведующего кафедрой. Может управлять предметами, распределять нагрузку, учебные планы и часы.';
COMMENT ON ROLE admin_role IS 'Администратор БД. Полный доступ ко всем данным для поддержки и аудита.';