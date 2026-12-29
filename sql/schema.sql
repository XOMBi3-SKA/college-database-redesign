-- College database redesign
-- Author: Shahriar Kabir Adib
-- Written for MySQL 8.0.16 or later (earlier versions ignore CHECK constraints)

CREATE DATABASE college_design;

USE college_design;

CREATE TABLE Departments (
    department_id   INT PRIMARY KEY,
    department_name VARCHAR(50)  NOT NULL UNIQUE,
    location        VARCHAR(100)
);

CREATE TABLE Students (
    student_id      INT PRIMARY KEY,
    first_name      VARCHAR(50)  NOT NULL,
    last_name       VARCHAR(50)  NOT NULL,
    dob             DATE         NOT NULL,
    email           VARCHAR(100) NOT NULL UNIQUE,
    department_id   INT          NOT NULL,
    CONSTRAINT fk_student_dept
        FOREIGN KEY (department_id) REFERENCES Departments(department_id)
);
CREATE INDEX idx_student_email ON Students(email);
CREATE INDEX idx_student_dept  ON Students(department_id);

CREATE TABLE Instructors (
    instructor_id   INT PRIMARY KEY,
    name            VARCHAR(100) NOT NULL,
    email           VARCHAR(100) NOT NULL UNIQUE,
    department_id   INT          NOT NULL,
    CONSTRAINT fk_instructor_dept
        FOREIGN KEY (department_id) REFERENCES Departments(department_id)
);
CREATE INDEX idx_instructor_email ON Instructors(email);

CREATE TABLE Courses (
    course_id       INT PRIMARY KEY,
    course_name     VARCHAR(100) NOT NULL,
    credits         INT          NOT NULL
                    CHECK (credits > 0 AND credits <= 30),
    department_id   INT          NOT NULL,
    CONSTRAINT fk_course_dept
        FOREIGN KEY (department_id) REFERENCES Departments(department_id)
);
CREATE INDEX idx_course_dept ON Courses(department_id);

CREATE TABLE Enrollments (
    student_id      INT          NOT NULL,
    course_id       INT          NOT NULL,
    enrollment_date DATE         NOT NULL,
    grade           VARCHAR(2)   NULL
                    CHECK (grade IN ('A+','A','A-','B+','B','B-',
                                    'C+','C','C-','D','E','WD')),
    PRIMARY KEY (student_id, course_id),
    CONSTRAINT fk_enroll_student
        FOREIGN KEY (student_id) REFERENCES Students(student_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_enroll_course
        FOREIGN KEY (course_id) REFERENCES Courses(course_id)
);
CREATE INDEX idx_enroll_date ON Enrollments(enrollment_date);

CREATE TABLE Teaches (
    instructor_id   INT          NOT NULL,
    course_id       INT          NOT NULL,
    semester        VARCHAR(10)  NOT NULL
                    CHECK (semester IN ('S1','S2','SS')),
    year            INT          NOT NULL
                    CHECK (year >= 2000 AND year <= 2100),
    PRIMARY KEY (instructor_id, course_id, semester, year),
    CONSTRAINT fk_teaches_instructor
        FOREIGN KEY (instructor_id) REFERENCES Instructors(instructor_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_teaches_course
        FOREIGN KEY (course_id) REFERENCES Courses(course_id)
);

CREATE TABLE Classrooms (
    room_no         VARCHAR(10)  NOT NULL,
    building        VARCHAR(50)  NOT NULL,
    capacity        INT          NOT NULL CHECK (capacity > 0),
    PRIMARY KEY (room_no, building)
);

-- Replaces the assigned_course column that used to sit in Classrooms
CREATE TABLE Course_Schedule (
    schedule_id     INT PRIMARY KEY,
    course_id       INT          NOT NULL,
    room_no         VARCHAR(10)  NOT NULL,
    building        VARCHAR(50)  NOT NULL,
    day_of_week     VARCHAR(10)  NOT NULL,
    start_time      TIME         NOT NULL,
    end_time        TIME         NOT NULL,
    semester        VARCHAR(10)  NOT NULL,
    year            INT          NOT NULL,
    CONSTRAINT fk_schedule_course
        FOREIGN KEY (course_id) REFERENCES Courses(course_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_schedule_room
        FOREIGN KEY (room_no, building) REFERENCES Classrooms(room_no, building),
    CONSTRAINT chk_time CHECK (end_time > start_time)
);

CREATE TABLE System_Log (
    log_id          INT PRIMARY KEY,
    event_time      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    user_id         INT          NULL,
    action          VARCHAR(100) NOT NULL,
    status          VARCHAR(20)  NOT NULL
                    CHECK (status IN ('SUCCESS','FAILURE','WARNING')),
    CONSTRAINT fk_log_user
        FOREIGN KEY (user_id) REFERENCES Students(student_id)
);
