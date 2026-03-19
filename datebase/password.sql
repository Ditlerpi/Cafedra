-- Создаем таблицу пользователей
CREATE TABLE app_users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(100) NOT NULL,
    role VARCHAR(20) NOT NULL,
    teacher_id INTEGER REFERENCES teacher(id)
);

INSERT INTO app_users (username, password, role, teacher_id) VALUES
('ivanov', '123', 'teacher', 1),           -- Иванов Петр Сергеевич
('smirnova', '123', 'teacher', 2),         -- Смирнова Анна Владимировна
('petrov', '123', 'head', 3),              -- Петров Алексей Иванович (завкафедрой)
('admin', '123', 'admin', NULL);           -- Администратор