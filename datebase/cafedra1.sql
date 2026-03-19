-- УДАЛЕНИЕ ВСЕХ ТАБЛИЦ (в правильном порядке из-за внешних ключей)
DROP TABLE IF EXISTS workload CASCADE;
DROP TABLE IF EXISTS hours CASCADE;
DROP TABLE IF EXISTS teacher CASCADE;
DROP TABLE IF EXISTS student_group CASCADE;
DROP TABLE IF EXISTS student_stream CASCADE;
DROP TABLE IF EXISTS subject CASCADE;
DROP TABLE IF EXISTS curriculum CASCADE;
DROP TABLE IF EXISTS lesson_type CASCADE;
DROP TABLE IF EXISTS specialty CASCADE;
DROP TABLE IF EXISTS department CASCADE;

-- СОЗДАНИЕ ТАБЛИЦ ЗАНОВО

-- Кафедра
CREATE TABLE department (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Специальность
CREATE TABLE specialty (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Поток
CREATE TABLE student_stream (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Группа
CREATE TABLE student_group (
    id SERIAL PRIMARY KEY,
    group_number VARCHAR(50) NOT NULL UNIQUE,
    stream_id INTEGER REFERENCES student_stream(id),--группа поток
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Вид занятий
CREATE TABLE lesson_type (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL CHECK (name IN (
        'Практические занятия', 
        'Лекции', 
        'Лабораторные работы', 
        'Курсовые работы'
    )),
    hour_norm INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Учебный план
CREATE TABLE curriculum (
    id SERIAL PRIMARY KEY,
    specialty_id INTEGER REFERENCES specialty(id),--специальность - учеб план
    semester VARCHAR(20) NOT NULL CHECK (semester IN ('Весенний', 'Осенний')),
    year INTEGER NOT NULL CHECK (year BETWEEN 2000 AND 2026),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Предмет
CREATE TABLE subject (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    curriculum_id INTEGER REFERENCES curriculum(id),--учебный плн - предм
	department_id INTEGER REFERENCES department(id),--предмет кафедра
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(name, specialty_id)
);

-- Преподаватель
CREATE TABLE teacher (
    id SERIAL PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    rate DECIMAL(3,2) DEFAULT 1.0 CHECK (rate BETWEEN 0.1 AND 2.0),
    position VARCHAR(150) NOT NULL CHECK (position IN (
        'Ассистент', 
        'Преподаватель', 
        'Старший преподаватель', 
        'Доцент', 
        'Профессор'
    )),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Часы
CREATE TABLE hours (
    id SERIAL PRIMARY KEY,
    student_stream_id INTEGER REFERENCES student_stream(id),--часы поток
    subject_id INTEGER REFERENCES subject(id),--часы предмет
    lesson_type_id INTEGER REFERENCES lesson_type(id),--вид занятий часы
    hours_count INTEGER NOT NULL CHECK (hours_count > 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Нагрузка
CREATE TABLE workload (
    id SERIAL PRIMARY KEY,
	department_id INTEGER REFERENCES department(id),--нагрузка кафедра
    hours_id INTEGER REFERENCES hours(id),--нагрузка часы
    teacher_id INTEGER REFERENCES teacher(id),--нагрузка преподаватель
    status VARCHAR(50) DEFAULT 'В работе' CHECK (status IN (
        'В работе', 
        'Утверждено', 
        'Скорректировано'
    )),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);