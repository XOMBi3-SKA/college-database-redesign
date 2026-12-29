-- Tries to break the schema and records what MySQL does.
-- Run after schema.sql and sample_data.sql. All test rows are rolled back.
USE college_design;

DROP TEMPORARY TABLE IF EXISTS check_results;
CREATE TEMPORARY TABLE check_results (
    id        INT AUTO_INCREMENT PRIMARY KEY,
    test      VARCHAR(100),
    expected  VARCHAR(10),
    actual    VARCHAR(10),
    error_no  INT
) ENGINE = MEMORY;

DROP PROCEDURE IF EXISTS run_check;
DELIMITER //
CREATE PROCEDURE run_check(IN p_test VARCHAR(100), IN p_sql TEXT, IN p_expected VARCHAR(10))
BEGIN
    DECLARE v_err INT DEFAULT 0;
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
        GET DIAGNOSTICS CONDITION 1 v_err = MYSQL_ERRNO;
    SET @stmt = p_sql;
    START TRANSACTION;
    PREPARE s FROM @stmt;
    EXECUTE s;
    ROLLBACK;
    INSERT INTO check_results (test, expected, actual, error_no)
    VALUES (p_test, p_expected, IF(v_err = 0, 'accepted', 'rejected'), NULLIF(v_err, 0));
END//
DELIMITER ;

CALL run_check('Student in a department that does not exist',
    'INSERT INTO Students VALUES (901,''A'',''B'',''2000-01-01'',''x1@example.com'',99)', 'rejected');
CALL run_check('Two departments with the same name',
    'INSERT INTO Departments VALUES (9,''Business'',''Level 9'')', 'rejected');
CALL run_check('Two students with the same email',
    'INSERT INTO Students VALUES (902,''A'',''B'',''2000-01-01'',''student1@example.com'',1)', 'rejected');
CALL run_check('Two instructors with the same email',
    'INSERT INTO Instructors VALUES (902,''A'',''instructor1@example.com'',1)', 'rejected');
CALL run_check('Course with negative credits',
    'INSERT INTO Courses VALUES (902,''A'',-5,1)', 'rejected');
CALL run_check('Course with 31 credits',
    'INSERT INTO Courses VALUES (903,''A'',31,1)', 'rejected');
CALL run_check('Enrolment for a student that does not exist',
    'INSERT INTO Enrollments VALUES (999,301,''2026-02-16'',NULL)', 'rejected');
CALL run_check('Enrolment in a course that does not exist',
    'INSERT INTO Enrollments VALUES (101,999,''2026-02-16'',NULL)', 'rejected');
CALL run_check('Same student enrolled twice in one course',
    'INSERT INTO Enrollments VALUES (101,301,''2026-03-01'',NULL)', 'rejected');
CALL run_check('Grade outside the approved list',
    'INSERT INTO Enrollments VALUES (101,302,''2026-02-16'',''ZZ'')', 'rejected');
CALL run_check('Same teaching record entered twice',
    'INSERT INTO Teaches VALUES (201,301,''S1'',2026)', 'rejected');
CALL run_check('Teaching record with an unknown semester',
    'INSERT INTO Teaches VALUES (201,301,''S9'',2026)', 'rejected');
CALL run_check('Teaching record with the year 1999',
    'INSERT INTO Teaches VALUES (201,301,''S1'',1999)', 'rejected');
CALL run_check('Deleting an instructor who has teaching records',
    'DELETE FROM Instructors WHERE instructor_id = 201', 'rejected');
CALL run_check('Classroom with zero capacity',
    'INSERT INTO Classrooms VALUES (''102'',''Main'',0)', 'rejected');
CALL run_check('Class booked in a room that does not exist',
    'INSERT INTO Course_Schedule VALUES (91,301,''999'',''Main'',''Friday'',''09:00'',''10:00'',''S1'',2026)', 'rejected');
CALL run_check('Class that ends before it starts',
    'INSERT INTO Course_Schedule VALUES (92,301,''101'',''Main'',''Friday'',''11:00'',''09:00'',''S1'',2026)', 'rejected');
CALL run_check('Log entry with an unknown status',
    'INSERT INTO System_Log (log_id,user_id,action,status) VALUES (91,101,''Login'',''MAYBE'')', 'rejected');
CALL run_check('Log entry for a student that does not exist',
    'INSERT INTO System_Log (log_id,user_id,action,status) VALUES (92,999,''Login'',''SUCCESS'')', 'rejected');
CALL run_check('Same instructor and course in a later year',
    'INSERT INTO Teaches VALUES (201,301,''S1'',2027)', 'accepted');
CALL run_check('System event with no user',
    'INSERT INTO System_Log (log_id,user_id,action,status) VALUES (93,NULL,''Backup'',''SUCCESS'')', 'accepted');
CALL run_check('KNOWN GAP: two classes in one room at the same time',
    'INSERT INTO Course_Schedule VALUES (93,302,''101'',''Main'',''Monday'',''09:00'',''11:00'',''S1'',2026)', 'accepted');
CALL run_check('KNOWN GAP: schedule row with an unknown semester',
    'INSERT INTO Course_Schedule VALUES (94,301,''101'',''Main'',''Friday'',''09:00'',''10:00'',''S9'',2026)', 'accepted');

SELECT id, test, expected, actual, error_no,
       IF(expected = actual, 'PASS', 'FAIL') AS result
FROM check_results ORDER BY id;

-- Deleting a student removes their enrolments too (cascade)
START TRANSACTION;
DELETE FROM Students WHERE student_id = 102;
SELECT COUNT(*) AS enrolments_left_for_deleted_student FROM Enrollments WHERE student_id = 102;
ROLLBACK;

DROP PROCEDURE run_check;
