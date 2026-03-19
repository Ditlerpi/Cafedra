-- Удаляем все триггеры
DROP TRIGGER IF EXISTS enforce_teacher_hours_limit ON workload CASCADE;
DROP TRIGGER IF EXISTS prevent_duplicate_workload ON workload CASCADE;
DROP FUNCTION IF EXISTS check_teacher_hours_limit() CASCADE;
DROP FUNCTION IF EXISTS check_duplicate_workload() CASCADE;

-- Удаляем все функции
DROP FUNCTION IF EXISTS get_teacher_workload(integer) CASCADE;
DROP FUNCTION IF EXISTS get_teacher_curriculum_info(integer) CASCADE;
DROP FUNCTION IF EXISTS get_department_workload_report(integer) CASCADE;

-- 1. Просмотр учебной нагрузки для преподавателя
CREATE OR REPLACE FUNCTION get_teacher_workload(p_teacher_id INTEGER)
RETURNS TABLE(
    subject_name VARCHAR,
    lesson_type VARCHAR,
    stream_name VARCHAR,
    hours_count INTEGER,
    status VARCHAR,
    department_name VARCHAR
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        s.name::VARCHAR as subject_name,
        lt.name::VARCHAR as lesson_type,
        ss.name::VARCHAR as stream_name,
        h.hours_count::INTEGER as hours_count,
        w.status::VARCHAR as status,
        d.name::VARCHAR as department_name
    FROM workload w
    JOIN hours h ON w.hours_id = h.id
    JOIN subject s ON h.subject_id = s.id
    JOIN lesson_type lt ON h.lesson_type_id = lt.id
    JOIN student_stream ss ON h.student_stream_id = ss.id
    JOIN department d ON w.department_id = d.id
    WHERE w.teacher_id = p_teacher_id
    ORDER BY w.status, s.name;
END;
$$ LANGUAGE plpgsql;

-- 2. Получение информации об учебных планах для преподавателя
CREATE OR REPLACE FUNCTION get_teacher_curriculum_info(p_teacher_id INTEGER)
RETURNS TABLE(
    subject_name VARCHAR,
    speciality_name VARCHAR,
    semester VARCHAR,
    curriculum_year INTEGER,
    stream_name VARCHAR,
    total_hours INTEGER
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        s.name::VARCHAR as subject_name,
        sp.name::VARCHAR as speciality_name,
        c.semester::VARCHAR as semester,
        c.year::INTEGER as curriculum_year,
        ss.name::VARCHAR as stream_name,
        SUM(h.hours_count)::INTEGER as total_hours
    FROM workload w
    JOIN hours h ON w.hours_id = h.id
    JOIN subject s ON h.subject_id = s.id
    JOIN curriculum c ON s.curriculum_id = c.id
    JOIN speciality sp ON c.speciality_id = sp.id
    JOIN student_stream ss ON h.student_stream_id = ss.id
    WHERE w.teacher_id = p_teacher_id
    GROUP BY s.name, sp.name, c.semester, c.year, ss.name
    ORDER BY c.year, c.semester, sp.name;
END;
$$ LANGUAGE plpgsql;

-- 3. Получение всех отчетов по выполнению учебной работы для кафедры
CREATE OR REPLACE FUNCTION get_department_workload_report(p_department_id INTEGER)
RETURNS TABLE(
    teacher_name VARCHAR,
    position_teacher VARCHAR,
    subject_name VARCHAR,
    lesson_type VARCHAR,
    hours_assigned INTEGER,
    hours_completed INTEGER,
    status VARCHAR
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        t.full_name::VARCHAR as teacher_name,
        t.position::VARCHAR as position_teacher,
        s.name::VARCHAR as subject_name,
        lt.name::VARCHAR as lesson_type,
        h.hours_count::INTEGER as hours_assigned,
        CASE 
            WHEN w.status = 'Утверждено' THEN h.hours_count::INTEGER
            ELSE 0
        END as hours_completed,
        w.status::VARCHAR as status
    FROM workload w
    JOIN teacher t ON w.teacher_id = t.id
    JOIN hours h ON w.hours_id = h.id
    JOIN subject s ON h.subject_id = s.id
    JOIN lesson_type lt ON h.lesson_type_id = lt.id
    WHERE w.department_id = p_department_id
    ORDER BY t.full_name, s.name, w.status;
END;
$$ LANGUAGE plpgsql;
-- ТРИГГЕРЫ
CREATE OR REPLACE FUNCTION check_duplicate_workload()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM workload 
        WHERE hours_id = NEW.hours_id 
        AND teacher_id != NEW.teacher_id
        AND status != 'Скорректировано'
    ) THEN
        RAISE EXCEPTION 'Нагрузка уже назначена другому преподавателю';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION check_teacher_hours_limit()
RETURNS TRIGGER AS $$
DECLARE
    current_total INTEGER;
    max_hours INTEGER := 900;
    new_hours_count INTEGER;
BEGIN
    -- Получаем количество часов из новой записи (используем правильное имя столбца)
    -- Если в таблице hours первичный ключ называется 'id'
    SELECT hours_count INTO new_hours_count 
    FROM hours WHERE id = NEW.hours_id;
    
    -- Суммируем текущую нагрузку преподавателя
    SELECT COALESCE(SUM(h.hours_count), 0)
    INTO current_total
    FROM workload w
    JOIN hours h ON w.hours_id = h.id 
    WHERE w.teacher_id = NEW.teacher_id
    AND w.status != 'Скорректировано';
    
    IF current_total + new_hours_count > max_hours THEN
        RAISE EXCEPTION 'Превышен лимит часов для преподавателя. Текущая нагрузка: %, добавляется: %, максимум: %',
                        current_total, new_hours_count, max_hours;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER enforce_teacher_hours_limit
    BEFORE INSERT OR UPDATE ON workload
    FOR EACH ROW
    EXECUTE FUNCTION check_teacher_hours_limit();

CREATE TRIGGER prevent_duplicate_workload
    BEFORE INSERT OR UPDATE ON workload
    FOR EACH ROW
    EXECUTE FUNCTION check_duplicate_workload();