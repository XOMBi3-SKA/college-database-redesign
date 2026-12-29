-- Made up sample rows, only here so the schema can be tried out.
USE college_design;

INSERT INTO Departments VALUES
    (1, 'Information Technology', 'Level 2'),
    (2, 'Business', 'Level 3');

INSERT INTO Students VALUES
    (101, 'Test', 'StudentOne',   '2001-03-14', 'student1@example.com', 1),
    (102, 'Test', 'StudentTwo',   '2000-11-02', 'student2@example.com', 1),
    (103, 'Test', 'StudentThree', '1999-07-25', 'student3@example.com', 2);

INSERT INTO Instructors VALUES
    (201, 'Instructor One', 'instructor1@example.com', 1),
    (202, 'Instructor Two', 'instructor2@example.com', 2);

INSERT INTO Courses VALUES
    (301, 'Sample Course A', 15, 1),
    (302, 'Sample Course B', 30, 2);

INSERT INTO Enrollments VALUES
    (101, 301, '2026-02-16', 'A'),
    (102, 301, '2026-02-16', NULL),
    (103, 302, '2026-02-17', 'B+');

INSERT INTO Teaches VALUES
    (201, 301, 'S1', 2026),
    (202, 302, 'S1', 2026);

INSERT INTO Classrooms VALUES
    ('101', 'Main', 40),
    ('101', 'Annex', 25);

INSERT INTO Course_Schedule VALUES
    (1, 301, '101', 'Main',  'Monday',    '09:00:00', '11:00:00', 'S1', 2026),
    (2, 301, '101', 'Main',  'Wednesday', '09:00:00', '11:00:00', 'S1', 2026),
    (3, 302, '101', 'Annex', 'Monday',    '13:00:00', '15:00:00', 'S1', 2026);

INSERT INTO System_Log (log_id, user_id, action, status) VALUES
    (1, 101,  'Login', 'SUCCESS'),
    (2, NULL, 'Nightly backup', 'SUCCESS');
