USE healthcare_management;

/* ---------------------------------------------------------------------------
   4. CRUD DEMONSTRATIONS
   The UPDATE below reproduces the completed status update for appointment 5.
--------------------------------------------------------------------------- */

/* CREATE / INSERT demonstration: temporary appointment. */
INSERT INTO Appointments (patient_id, doctor_id, appointment_date, appointment_time, appointment_status, reason, created_at) VALUES (5, 5, '2025-04-20', '10:00:00', 'Scheduled', 'Temporary test appointment for DELETE operation', NOW());

/* READ / SELECT demonstration: inspect the temporary appointment. */
SELECT * FROM Appointments WHERE reason = 'Temporary test appointment for DELETE operation';

/* DELETE demonstration: remove the temporary appointment. */
DELETE FROM Appointments WHERE reason = 'Temporary test appointment for DELETE operation';

/* UPDATE demonstration: appointment 5 was changed from Scheduled to Completed. */
UPDATE Appointments SET appointment_status = 'Completed' WHERE appointment_id = 5;

/* READ demonstration: verify the updated appointment. */
SELECT appointment_id, appointment_status FROM Appointments WHERE appointment_id = 5;


/* ---------------------------------------------------------------------------
   VIEW QUERIES
--------------------------------------------------------------------------- */
SELECT * FROM Healthcare_Appointment_Report;
SELECT * FROM Healthcare_Prescription_Report;
SELECT appointment_status, COUNT(*) AS total_appointments FROM Healthcare_Appointment_Report GROUP BY appointment_status;
SELECT department_name, COUNT(*) AS total_appointments FROM Healthcare_Appointment_Report GROUP BY department_name ORDER BY total_appointments DESC;
SELECT medication_name, SUM(quantity) AS total_quantity, AVG(quantity) AS average_quantity FROM Healthcare_Prescription_Report GROUP BY medication_name;

/* ---------------------------------------------------------------------------
   6. TRANSACTION DEMONSTRATIONS
--------------------------------------------------------------------------- */

/* ROLLBACK demonstration: the temporary record should not remain after rollback. */
START TRANSACTION;
INSERT INTO Appointments (patient_id, doctor_id, appointment_date, appointment_time, appointment_status, reason, created_at) VALUES (1, 1, '2025-04-25', '10:00:00', 'Scheduled', 'Transaction testing', NOW());
SELECT * FROM Appointments WHERE reason = 'Transaction testing';
ROLLBACK;
SELECT * FROM Appointments WHERE reason = 'Transaction testing';

/* COMMIT demonstration: this update is retained. */
START TRANSACTION;
UPDATE Appointments SET reason = 'Routine cardiac checkup - reviewed' WHERE appointment_id = 1;
COMMIT;
SELECT appointment_id, reason FROM Appointments WHERE appointment_id = 1;


/* ---------------------------------------------------------------------------
   7. BASIC AND INTERMEDIATE SQL QUERIES
   Run individually as needed for testing / screenshots.
--------------------------------------------------------------------------- */

/* 7.1 Retrieve all patients. */
SELECT * FROM Patients;

/* 7.2 Retrieve selected patient columns. */
SELECT patient_id, first_name, last_name, gender FROM Patients;

/* 7.3 Filter female patients. */
SELECT * FROM Patients WHERE gender = 'Female';

/* 7.4 Combine filter conditions with AND. */
SELECT * FROM Patients WHERE gender = 'Female' AND address = 'Mumbai';

/* 7.5 Combine alternatives with OR and pattern matching with LIKE. */
SELECT * FROM Patients WHERE address = 'Delhi' OR first_name LIKE 'E%';

/* 7.6 Filter appointments within a date range. */
SELECT * FROM Appointments WHERE appointment_date BETWEEN '2025-04-10' AND '2025-04-15';

/* 7.7 Sort appointments by date, ascending. */
SELECT * FROM Appointments ORDER BY appointment_date ASC;

/* 7.8 Sort appointments by date, descending. */
SELECT * FROM Appointments ORDER BY appointment_date DESC;

/* 7.9 Return distinct patient genders. */
SELECT DISTINCT gender FROM Patients;

/* 7.10 Limit the number of returned patients. */
SELECT * FROM Patients LIMIT 3;

/* 7.11 CONCAT, aliases, LIKE, ORDER BY and LIMIT. */
SELECT CONCAT(first_name, ' ', last_name) AS patient_name, address AS patient_city FROM Patients WHERE last_name LIKE 'T%' ORDER BY patient_name LIMIT 5;


/* ---------------------------------------------------------------------------
   8. JOINS, AGGREGATES, SUBQUERIES, CTEs AND WINDOW FUNCTIONS
--------------------------------------------------------------------------- */

/* 8.1 INNER JOIN across appointments, patients, doctors and departments. */
SELECT a.appointment_id, a.appointment_date, a.appointment_time, a.appointment_status, CONCAT(p.first_name, ' ', p.last_name) AS patient_name, CONCAT(d.first_name, ' ', d.last_name) AS doctor_name, dep.department_name FROM Appointments a INNER JOIN Patients p ON a.patient_id = p.patient_id INNER JOIN Doctors d ON a.doctor_id = d.doctor_id INNER JOIN Departments dep ON d.department_id = dep.department_id ORDER BY a.appointment_date;

/* 8.2 LEFT JOIN: include patients without an appointment. */
SELECT p.patient_id, p.first_name, p.last_name, a.appointment_id, a.appointment_date FROM Patients p LEFT JOIN Appointments a ON p.patient_id = a.patient_id ORDER BY p.patient_id;

/* 8.3 Join medical records to patients and appointments. */
SELECT mr.record_id, mr.diagnosis, a.appointment_date, p.first_name, p.last_name FROM Medical_Records mr INNER JOIN Appointments a ON mr.appointment_id = a.appointment_id INNER JOIN Patients p ON a.patient_id = p.patient_id;

/* 8.4 Six-table prescription / medical-data join. */
SELECT pr.prescription_id, p.first_name, p.last_name, mr.diagnosis, m.medication_name, pi.dosage, pi.frequency, pi.quantity FROM Prescriptions pr INNER JOIN Medical_Records mr ON pr.record_id = mr.record_id INNER JOIN Appointments a ON mr.appointment_id = a.appointment_id INNER JOIN Patients p ON a.patient_id = p.patient_id INNER JOIN Prescription_Items pi ON pr.prescription_id = pi.prescription_id INNER JOIN Medications m ON pi.medication_id = m.medication_id ORDER BY pr.prescription_id;

/* 8.5 COUNT and GROUP BY: prescription items per medication. */
SELECT m.medication_name, COUNT(pi.prescription_item_id) AS item_count FROM Medications m LEFT JOIN Prescription_Items pi ON m.medication_id = pi.medication_id GROUP BY m.medication_id, m.medication_name ORDER BY item_count DESC;

/* 8.6 SUM and GROUP BY: total prescribed quantity per medication. */
SELECT m.medication_name, SUM(pi.quantity) AS total_quantity FROM Medications m INNER JOIN Prescription_Items pi ON m.medication_id = pi.medication_id GROUP BY m.medication_id, m.medication_name;

/* 8.7 HAVING: medications appearing in more than one prescription item. */
SELECT m.medication_name, COUNT(pi.prescription_item_id) AS item_count FROM Medications m INNER JOIN Prescription_Items pi ON m.medication_id = pi.medication_id GROUP BY m.medication_id, m.medication_name HAVING COUNT(pi.prescription_item_id) > 1;

/* 8.8 Department doctor / appointment counts. */
SELECT dep.department_name, COUNT(DISTINCT d.doctor_id) AS total_doctors, COUNT(DISTINCT a.appointment_id) AS total_appointments FROM Departments dep LEFT JOIN Doctors d ON dep.department_id = d.department_id LEFT JOIN Appointments a ON d.doctor_id = a.doctor_id GROUP BY dep.department_id, dep.department_name ORDER BY dep.department_id;

/* 8.9 Conditional aggregation with CASE. */
SELECT dep.department_name, SUM(CASE WHEN a.appointment_status = 'Completed' THEN 1 ELSE 0 END) AS completed_appointments, SUM(CASE WHEN a.appointment_status = 'Scheduled' THEN 1 ELSE 0 END) AS scheduled_appointments FROM Departments dep LEFT JOIN Doctors d ON dep.department_id = d.department_id LEFT JOIN Appointments a ON d.doctor_id = a.doctor_id GROUP BY dep.department_id, dep.department_name;

/* 8.10 Subquery: doctors whose appointment count is above the average doctor workload. */
SELECT d.doctor_id, d.first_name, d.last_name, COUNT(a.appointment_id) AS appointment_count FROM Doctors d LEFT JOIN Appointments a ON d.doctor_id = a.doctor_id GROUP BY d.doctor_id, d.first_name, d.last_name HAVING COUNT(a.appointment_id) > (SELECT AVG(doctor_appointment_count) FROM (SELECT COUNT(*) AS doctor_appointment_count FROM Appointments GROUP BY doctor_id) AS doctor_counts);

/* 8.11 EXISTS: patients who have a medical record. */
SELECT p.patient_id, p.first_name, p.last_name FROM Patients p WHERE EXISTS (SELECT 1 FROM Appointments a INNER JOIN Medical_Records mr ON a.appointment_id = mr.appointment_id WHERE a.patient_id = p.patient_id);

/* 8.12 NOT EXISTS: patients without a medical record. */
SELECT p.patient_id, p.first_name, p.last_name FROM Patients p WHERE NOT EXISTS (SELECT 1 FROM Appointments a INNER JOIN Medical_Records mr ON a.appointment_id = mr.appointment_id WHERE a.patient_id = p.patient_id);

/* 8.13 IN subquery: appointments with doctors in Cardiology or Neurology. */
SELECT * FROM Appointments WHERE doctor_id IN (SELECT d.doctor_id FROM Doctors d INNER JOIN Departments dep ON d.department_id = dep.department_id WHERE dep.department_name IN ('Cardiology', 'Neurology'));

/* 8.14 CASE: classify medical records by diagnosis. */
SELECT record_id, diagnosis, CASE WHEN diagnosis LIKE '%hypertension%' THEN 'Cardiovascular' WHEN diagnosis LIKE '%Migraine%' THEN 'Neurological' WHEN diagnosis LIKE '%osteoarthritis%' THEN 'Musculoskeletal' ELSE 'Other' END AS diagnosis_category FROM Medical_Records;

/* 8.15 Age calculation and age-group classification. */
SELECT patient_id, first_name, last_name, TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) AS age, CASE WHEN TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) < 18 THEN 'Child' WHEN TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) < 60 THEN 'Adult' ELSE 'Senior' END AS age_group FROM Patients;

/* 8.16 Days between appointment date and current date. */
SELECT appointment_id, appointment_date, DATEDIFF(CURDATE(), appointment_date) AS days_from_appointment FROM Appointments;

/* 8.17 Appointment completion percentage by department. */
SELECT dep.department_name, COUNT(a.appointment_id) AS total_appointments, SUM(CASE WHEN a.appointment_status = 'Completed' THEN 1 ELSE 0 END) AS completed_appointments, ROUND(100.0 * SUM(CASE WHEN a.appointment_status = 'Completed' THEN 1 ELSE 0 END) / NULLIF(COUNT(a.appointment_id), 0), 2) AS completion_percentage FROM Departments dep LEFT JOIN Doctors d ON dep.department_id = d.department_id LEFT JOIN Appointments a ON d.doctor_id = a.doctor_id GROUP BY dep.department_id, dep.department_name ORDER BY completion_percentage DESC;

/* 8.18 Doctor workload ranking by completed appointments. */
SELECT d.doctor_id, CONCAT(d.first_name, ' ', d.last_name) AS doctor_name, SUM(CASE WHEN a.appointment_status = 'Completed' THEN 1 ELSE 0 END) AS completed_appointments, RANK() OVER (ORDER BY SUM(CASE WHEN a.appointment_status = 'Completed' THEN 1 ELSE 0 END) DESC) AS workload_rank FROM Doctors d LEFT JOIN Appointments a ON d.doctor_id = a.doctor_id GROUP BY d.doctor_id, d.first_name, d.last_name ORDER BY workload_rank, doctor_name;

/* 8.19 Compare ROW_NUMBER, RANK and DENSE_RANK. */
SELECT d.doctor_id, CONCAT(d.first_name, ' ', d.last_name) AS doctor_name, COUNT(a.appointment_id) AS appointment_count, ROW_NUMBER() OVER (ORDER BY COUNT(a.appointment_id) DESC, d.doctor_id) AS row_num, RANK() OVER (ORDER BY COUNT(a.appointment_id) DESC) AS rank_value, DENSE_RANK() OVER (ORDER BY COUNT(a.appointment_id) DESC) AS dense_rank_value FROM Doctors d LEFT JOIN Appointments a ON d.doctor_id = a.doctor_id GROUP BY d.doctor_id, d.first_name, d.last_name;

/* 8.20 CTE: doctor workload. */
WITH DoctorWorkload AS (SELECT d.doctor_id, CONCAT(d.first_name, ' ', d.last_name) AS doctor_name, COUNT(a.appointment_id) AS appointment_count FROM Doctors d LEFT JOIN Appointments a ON d.doctor_id = a.doctor_id GROUP BY d.doctor_id, d.first_name, d.last_name) SELECT * FROM DoctorWorkload ORDER BY appointment_count DESC;

/* 8.21 Multiple CTEs: patient appointments and medical records. */
WITH PatientAppointments AS (SELECT patient_id, COUNT(*) AS appointment_count FROM Appointments GROUP BY patient_id), PatientRecords AS (SELECT a.patient_id, COUNT(mr.record_id) AS record_count FROM Appointments a LEFT JOIN Medical_Records mr ON a.appointment_id = mr.appointment_id GROUP BY a.patient_id) SELECT p.patient_id, p.first_name, p.last_name, COALESCE(pa.appointment_count, 0) AS appointment_count, COALESCE(pr.record_count, 0) AS record_count FROM Patients p LEFT JOIN PatientAppointments pa ON p.patient_id = pa.patient_id LEFT JOIN PatientRecords pr ON p.patient_id = pr.patient_id ORDER BY p.patient_id;

/* 8.22 ROW_NUMBER partitioned by doctor. */
SELECT appointment_id, doctor_id, appointment_date, ROW_NUMBER() OVER (PARTITION BY doctor_id ORDER BY appointment_date) AS appointment_sequence FROM Appointments;

/* 8.23 Running appointment count. */
SELECT appointment_id, appointment_date, COUNT(*) OVER (ORDER BY appointment_date, appointment_id) AS running_appointment_count FROM Appointments;

/* 8.24 Patient appointment frequency and dense ranking. */
SELECT p.patient_id, p.first_name, p.last_name, COUNT(a.appointment_id) AS appointment_count, DENSE_RANK() OVER (ORDER BY COUNT(a.appointment_id) DESC) AS frequency_rank FROM Patients p LEFT JOIN Appointments a ON p.patient_id = a.patient_id GROUP BY p.patient_id, p.first_name, p.last_name ORDER BY frequency_rank, p.patient_id;

/* 8.25 Patients with no completed appointments. */
SELECT p.patient_id, p.first_name, p.last_name FROM Patients p LEFT JOIN Appointments a ON p.patient_id = a.patient_id AND a.appointment_status = 'Completed' GROUP BY p.patient_id, p.first_name, p.last_name HAVING COUNT(a.appointment_id) = 0;

/* 8.26 Doctors with no scheduled appointments. */
SELECT d.doctor_id, d.first_name, d.last_name FROM Doctors d LEFT JOIN Appointments a ON d.doctor_id = a.doctor_id AND a.appointment_status = 'Scheduled' GROUP BY d.doctor_id, d.first_name, d.last_name HAVING COUNT(a.appointment_id) = 0;

/* 8.27 Patient medical-history summary using GROUP_CONCAT. */
SELECT p.patient_id, p.first_name, p.last_name, COUNT(DISTINCT mr.record_id) AS record_count, COUNT(DISTINCT pr.prescription_id) AS prescription_count, GROUP_CONCAT(DISTINCT mr.diagnosis ORDER BY mr.record_id SEPARATOR '; ') AS medical_history FROM Patients p LEFT JOIN Appointments a ON p.patient_id = a.patient_id LEFT JOIN Medical_Records mr ON a.appointment_id = mr.appointment_id LEFT JOIN Prescriptions pr ON mr.record_id = pr.record_id GROUP BY p.patient_id, p.first_name, p.last_name ORDER BY p.patient_id;

/* 8.28 Medication analysis using COUNT, SUM, AVG, MAX and MIN. */
SELECT m.medication_name, COUNT(pi.prescription_item_id) AS item_count, SUM(pi.quantity) AS total_quantity, AVG(pi.quantity) AS average_quantity, MAX(pi.quantity) AS maximum_quantity, MIN(pi.quantity) AS minimum_quantity FROM Medications m LEFT JOIN Prescription_Items pi ON m.medication_id = pi.medication_id GROUP BY m.medication_id, m.medication_name ORDER BY m.medication_id;

/* 8.29 Patients with multiple prescriptions (may return an empty set). */
SELECT p.patient_id, p.first_name, p.last_name, COUNT(DISTINCT pr.prescription_id) AS prescription_count FROM Patients p INNER JOIN Appointments a ON p.patient_id = a.patient_id INNER JOIN Medical_Records mr ON a.appointment_id = mr.appointment_id INNER JOIN Prescriptions pr ON mr.record_id = pr.record_id GROUP BY p.patient_id, p.first_name, p.last_name HAVING COUNT(DISTINCT pr.prescription_id) > 1;


/* ---------------------------------------------------------------------------
   INDEX AND QUERY-PLAN VERIFICATION
--------------------------------------------------------------------------- */
EXPLAIN SELECT * FROM Appointments WHERE appointment_date = '2025-04-10';
SELECT TABLE_NAME, INDEX_NAME, COLUMN_NAME, NON_UNIQUE FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = 'healthcare_management' ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;

/* ---------------------------------------------------------------------------
   STORED PROCEDURE AND FUNCTION TESTS
--------------------------------------------------------------------------- */
CALL GetPatientAppointments(1);
SELECT CountPatientAppointments(1) AS total_appointments;

/* ---------------------------------------------------------------------------
   TRIGGER
   Created here, after the sample data, because it rejects past dates and the
   sample appointments are from April 2025.
--------------------------------------------------------------------------- */
DELIMITER //
CREATE TRIGGER trg_prevent_past_appointments
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN
    IF NEW.appointment_date < CURDATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Appointment date cannot be in the past';
    END IF;
END //
DELIMITER ;


/* ---------------------------------------------------------------------------
   12. FINAL VERIFICATION QUERIES
--------------------------------------------------------------------------- */

SHOW TABLES;

SELECT TABLE_NAME, CONSTRAINT_NAME, CONSTRAINT_TYPE FROM information_schema.TABLE_CONSTRAINTS WHERE TABLE_SCHEMA = 'healthcare_management' ORDER BY TABLE_NAME, CONSTRAINT_TYPE;

SELECT TABLE_NAME, INDEX_NAME, COLUMN_NAME, NON_UNIQUE FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = 'healthcare_management' ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;

SHOW PROCEDURE STATUS WHERE Db = 'healthcare_management';
SHOW FUNCTION STATUS WHERE Db = 'healthcare_management';
SHOW TRIGGERS FROM healthcare_management;


/* ---------------------------------------------------------------------------
   13. OPTIONAL TRIGGER-FAILURE TEST (INTENTIONAL ERROR)

   Uncomment and execute this INSERT separately to demonstrate that the
   trigger rejects a past appointment. An ERROR 1644 (45000) is the expected
   outcome. It is commented out so that the complete script can run without
   stopping at an intentional validation error.
--------------------------------------------------------------------------- */

-- INSERT INTO Appointments (patient_id, doctor_id, appointment_date, appointment_time, appointment_status, reason, created_at) VALUES (1, 1, '2020-01-01', '10:00:00', 'Scheduled', 'Trigger validation test', NOW());
