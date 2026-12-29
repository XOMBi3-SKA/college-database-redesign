# College database redesign

I took a small college database that let bad data in and rebuilt it so that it says no. The original had seven tables covering students, courses, enrolments, instructors, teaching, classrooms and a system log. My version has nine tables, with keys and constraints doing the checking.

I did this as part of my Master of Business Informatics at Yoobee.

![ER diagram of the redesigned college database in Chen notation](diagrams/college_er_chen.png)

## The question

What in the original design lets wrong or duplicate records in, and how should it be redesigned to stop them?

## What I found

| Problem in the original | What could go wrong |
|---|---|
| Enrollments and Teaches had no primary key and no foreign keys | A student who doesn't exist could be enrolled, and the same enrolment could be saved again and again |
| Department was typed as free text in three tables | Renaming a department meant three updates, and one missed row left two spellings |
| Student name was a single field | Sorting or searching by surname was unreliable |
| Classrooms had one `assigned_course` column with no foreign key | A room could hold one course only, with no day or time |
| Grades, credits and log status had no limits | Negative credits and made up grades were accepted |

## What I changed

* **Departments** is now its own table. Students, instructors and courses point to it.
* **Enrollments** has a composite key of student and course. **Teaches** has a composite key of instructor, course, semester and year.
* **Course_Schedule** replaces `assigned_course`. It links a course to a room, with a day, a start time and an end time. Its foreign key to Classrooms uses both room number and building.
* **CHECK constraints** limit credits, grades, room capacity, log status, class times, and the semester and year in Teaches.
* **UNIQUE constraints** stop duplicate department names and duplicate emails.
* **System_Log** now points to a real student, or stays empty for a system event.

## Does it work?

[`tests/constraint_checks.sql`](tests/constraint_checks.sql) throws 19 bad changes at the database, such as a duplicate enrolment, a class that ends before it starts and a room that doesn't exist. MySQL 8.0 rejected all 19. Two valid records went in as they should.

The same script also shows two gaps that are still open, listed below. The full output is in [`tests/results.txt`](tests/results.txt).

## What it still doesn't do

* Two classes can be booked in the same room at the same time. A UNIQUE rule on room, building, day, start time, semester and year would stop exact clashes. Partly overlapping times would need a trigger or a check in the application.
* Semester is checked in Teaches but not in Course_Schedule.
* The log can only point to students, so actions by instructors or administrators can't be traced to a person yet.
* The two indexes on email repeat the ones MySQL already makes for the UNIQUE rule, so they could be dropped.

## Try it

You need MySQL 8.0.16 or later. Older versions read CHECK constraints but ignore them.

```bash
mysql -u root -p < sql/schema.sql
mysql -u root -p < sql/sample_data.sql
mysql -u root -p -t < tests/constraint_checks.sql
```

The sample rows are made up.

## What's here

| File | What it is |
|---|---|
| [`sql/schema.sql`](sql/schema.sql) | The redesigned schema |
| [`sql/sample_data.sql`](sql/sample_data.sql) | A few made up rows to try it with |
| [`tests/constraint_checks.sql`](tests/constraint_checks.sql) | The checks described above |
| [`diagrams/college_er_chen.drawio`](diagrams/college_er_chen.drawio) | The ER diagram, editable in draw.io |

**Shahriar Kabir Adib**
