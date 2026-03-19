-- УДАЛЕНИЕ ВСЕХ ТАБЛИЦ 
DROP TABLE IF EXISTS workload CASCADE;
DROP TABLE IF EXISTS hours CASCADE;
DROP TABLE IF EXISTS teacher CASCADE;
DROP TABLE IF EXISTS student_group CASCADE;
DROP TABLE IF EXISTS student_stream CASCADE;
DROP TABLE IF EXISTS subject CASCADE;
DROP TABLE IF EXISTS curriculum CASCADE;
DROP TABLE IF EXISTS lesson_type CASCADE;
DROP TABLE IF EXISTS speciality CASCADE;
DROP TABLE IF EXISTS department CASCADE;

-- УДАЛЕНИЕ СУЩЕСТВУЮЩИХ ДОМЕНОВ
DROP DOMAIN IF EXISTS rate_domain CASCADE;
DROP DOMAIN IF EXISTS year_domain CASCADE;
DROP DOMAIN IF EXISTS group_number_domain CASCADE;
DROP DOMAIN IF EXISTS positive_int_domain CASCADE;
-- УДАЛЕНИЕ СУЩЕСТВУЮЩИХ ТИПОВ (ENUM)
DROP TYPE IF EXISTS position_enum CASCADE;
DROP TYPE IF EXISTS workload_status_enum CASCADE;
DROP TYPE IF EXISTS semester_enum CASCADE;
DROP TYPE IF EXISTS lesson_type_enum CASCADE;

-- СОЗДАНИЕ ДОМЕНОВ
CREATE DOMAIN rate_domain AS DECIMAL(3,2)
CHECK (VALUE BETWEEN 0.1 AND 2.0);

CREATE DOMAIN year_domain AS INTEGER
CHECK (VALUE BETWEEN 2000 AND EXTRACT(YEAR FROM CURRENT_DATE) + 5);

CREATE DOMAIN group_number_domain AS VARCHAR(50)
CHECK (VALUE ~ '^[А-ЯA-Z]{1,5}-\d{1,3}$');

CREATE DOMAIN positive_int_domain AS INTEGER
CHECK (VALUE > 0);

CREATE TYPE position_enum AS ENUM (
    'Ассистент', 
    'Преподаватель', 
    'Старший преподаватель', 
    'Доцент', 
    'Профессор'
);

CREATE TYPE workload_status_enum AS ENUM (
    'В работе', 
    'Утверждено', 
    'Скорректировано'
);

CREATE TYPE semester_enum AS ENUM (
    'Весенний',
    'Осенний'
);

CREATE TYPE lesson_type_enum AS ENUM (
    'Практические занятия', 
    'Лекции', 
    'Лабораторные работы', 
    'Курсовые работы'
);

-- СОЗДАНИЕ ТАБЛИЦ 

-- Кафедра
CREATE TABLE department (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE
);

-- Специальность
CREATE TABLE speciality (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE
);

-- Поток
CREATE TABLE student_stream (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE
);

-- Группа
CREATE TABLE student_group (
    id SERIAL PRIMARY KEY,
    group_number group_number_domain NOT NULL UNIQUE,
    stream_id INTEGER REFERENCES student_stream(id)--группа поток
);

-- Вид занятий
CREATE TABLE lesson_type (
    id SERIAL PRIMARY KEY,
    name lesson_type_enum NOT NULL,
    hour_norm positive_int_domain NOT NULL
);

-- Учебный план
CREATE TABLE curriculum (
    id SERIAL PRIMARY KEY,
    speciality_id INTEGER REFERENCES speciality(id),
    semester semester_enum NOT NULL,
    year year_domain NOT NULL 
);

-- Предмет
CREATE TABLE subject (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    curriculum_id INTEGER REFERENCES curriculum(id),--учебный плн - предм
	department_id INTEGER REFERENCES department(id)--предмет кафедра
);

-- Преподаватель
CREATE TABLE teacher (
    id SERIAL PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    rate rate_domain DEFAULT 1.0,
    position position_enum NOT NULL
);

-- Часы
CREATE TABLE hours (
    id SERIAL PRIMARY KEY,
    student_stream_id INTEGER REFERENCES student_stream(id),--часы поток
    subject_id INTEGER REFERENCES subject(id),--часы предмет
    lesson_type_id INTEGER REFERENCES lesson_type(id),--вид занятий часы
    hours_count positive_int_domain NOT NULL 
);

-- Нагрузка
CREATE TABLE workload (
    id SERIAL PRIMARY KEY,
    department_id INTEGER REFERENCES department(id),
    hours_id INTEGER REFERENCES hours(id),
    teacher_id INTEGER REFERENCES teacher(id),
    status workload_status_enum DEFAULT 'В работе'
);

