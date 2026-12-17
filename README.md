# Healthcare Management Database System

## Project overview

This project presents the design and implementation of a relational database for a healthcare management environment. The database organises information about patients, departments, doctors, appointments, medical records, prescriptions and medications. It was developed using **MySQL Community Server 8.0.46**.

The main aim of the project is to apply relational database concepts and SQL operations to create a structured system in which related healthcare information can be stored, maintained and retrieved.

## Database design

The database contains eight relational tables:

- `Patients`
- `Departments`
- `Doctors`
- `Appointments`
- `Medical_Records`
- `Prescriptions`
- `Medications`
- `Prescription_Items`

Primary keys and foreign keys define the relationships between the tables. The `Medical_Records` table uses a unique, non-null `appointment_id` to associate a maximum of one medical record with each appointment. The design also includes two reporting views, validation constraints, an appointment-date index, a stored procedure, a user-defined function and a trigger.

## Project structure

```text
healthcare_management_project/
├── README.md
├── schema.sql
├── seed_data.sql
├── queries.sql
└── erd/
    └── er_diagram.png
```

## Files

| File | Description |
|---|---|
| `README.md` | Project overview, database structure and instructions for running the SQL files. |
| `schema.sql` | Creates the database and eight tables, defines the relationships and creates the views, constraints, index, stored procedure and function. |
| `seed_data.sql` | Inserts the sample departments, doctors, patients, appointments, medical records, prescriptions, medications and prescription items. |
| `queries.sql` | Contains CRUD demonstrations, view queries, transaction examples, basic SQL queries, joins, aggregate queries, subqueries, CTEs, window functions and verification queries. It also creates the trigger, after the sample data has been inserted. |
| `erd/er_diagram.png` | Entity-relationship diagram showing the database tables, attributes and relationships. |

## Requirements

- MySQL Community Server 8.0.46 or a compatible MySQL 8.0 installation.
- MySQL Command Line Client or MySQL Workbench.

## How to run the project

Run the SQL files in this order:

1. **`schema.sql`** – creates the `healthcare_management` database, its tables and the supporting database objects.
2. **`seed_data.sql`** – inserts the sample records into the tables.
3. **`queries.sql`** – runs the CRUD demonstrations, reporting queries, transaction examples and other SQL operations.

When using the MySQL Command Line Client, change the paths to match the location of the project folder and execute:

```sql
SOURCE /path/to/healthcare_management_project/schema.sql;
SOURCE /path/to/healthcare_management_project/seed_data.sql;
SOURCE /path/to/healthcare_management_project/queries.sql;
```

The SQL files can also be opened and executed in MySQL Workbench. The statements in `queries.sql` include data modification demonstrations and transaction tests, so the comments in that file should be reviewed when running individual sections.

## Demonstration video

Video link: [Insert demonstration video URL]
