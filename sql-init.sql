IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Course')
BEGIN
    CREATE TABLE Course (
        id INT,
        name VARCHAR(1000)
    );
END;

IF NOT EXISTS (SELECT * FROM Course WHERE id = 1)
INSERT INTO Course (id, name) VALUES (1, 'AZ-104');

IF NOT EXISTS (SELECT * FROM Course WHERE id = 2)
INSERT INTO Course (id, name) VALUES (2, 'AZ-204');

IF NOT EXISTS (SELECT * FROM Course WHERE id = 3)
INSERT INTO Course (id, name) VALUES (3, 'AZ-304');
