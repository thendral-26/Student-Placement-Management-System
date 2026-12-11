# Student Placement Management System

A SQL/MySQL database project for managing students, companies, job openings,
applications, and placement records.

## Technologies
- MySQL 8.0+
- SQL
- MySQL Workbench

## Database tables
1. Students
2. Companies
3. Jobs
4. Applications
5. Placements

## Features and SQL concepts
- Database and relational table creation
- Primary keys, foreign keys, unique constraints, and checks
- Sample data
- CRUD examples
- Filtering, sorting, grouping, and aggregate functions
- INNER JOIN and LEFT JOIN
- Subqueries
- Views and placement reports

## How to run
1. Install MySQL Server and MySQL Workbench.
2. Open `Student_Placement_Management_System.sql` in MySQL Workbench.
3. Execute the script.
4. Refresh the Schemas panel and select `PlacementDB`.
5. Run queries such as:

```sql
USE PlacementDB;
SELECT * FROM Students;
SELECT * FROM Placement_Report;
```

## Notes
- The SQL script is written for MySQL 8.0+.
- The script recreates the project tables when run, so running it again
  resets the sample data.
- GitHub stores and displays this project; use MySQL Workbench to execute it.
