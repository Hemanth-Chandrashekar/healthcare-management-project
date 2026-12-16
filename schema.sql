/* ---------------------------------------------------------------------------
   1. DATABASE
--------------------------------------------------------------------------- */
CREATE DATABASE IF NOT EXISTS healthcare_management;
USE healthcare_management;


/* ---------------------------------------------------------------------------
   2. TABLE CREATION
   Eight core relational tables and their primary / foreign keys.
--------------------------------------------------------------------------- */

CREATE TABLE Patients (patient_id INT AUTO_INCREMENT PRIMARY KEY, first_name VARCHAR(50) NOT NULL, last_name VARCHAR(50) NOT NULL, date_of_birth DATE NOT NULL, gender VARCHAR(20) NOT NULL, phone VARCHAR(20) UNIQUE, email VARCHAR(100) UNIQUE, address VARCHAR(255), registration_date DATE NOT NULL);

CREATE TABLE Departments (department_id INT AUTO_INCREMENT PRIMARY KEY, department_name VARCHAR(100) NOT NULL UNIQUE, location VARCHAR(100), description VARCHAR(255));

CREATE TABLE Doctors (doctor_id INT AUTO_INCREMENT PRIMARY KEY, department_id INT NOT NULL, first_name VARCHAR(50) NOT NULL, last_name VARCHAR(50) NOT NULL, specialisation VARCHAR(100) NOT NULL, phone VARCHAR(20) UNIQUE, email VARCHAR(100) UNIQUE, employment_date DATE, CONSTRAINT fk_doctors_department FOREIGN KEY (department_id) REFERENCES Departments(department_id));

CREATE TABLE Appointments (appointment_id INT AUTO_INCREMENT PRIMARY KEY, patient_id INT NOT NULL, doctor_id INT NOT NULL, appointment_date DATE NOT NULL, appointment_time TIME NOT NULL, appointment_status VARCHAR(20) NOT NULL, reason VARCHAR(255), created_at DATETIME NOT NULL, CONSTRAINT fk_appointments_patient FOREIGN KEY (patient_id) REFERENCES Patients(patient_id), CONSTRAINT fk_appointments_doctor FOREIGN KEY (doctor_id) REFERENCES Doctors(doctor_id));

CREATE TABLE Medical_Records (record_id INT AUTO_INCREMENT PRIMARY KEY, appointment_id INT NOT NULL UNIQUE, diagnosis VARCHAR(255) NOT NULL, treatment_notes TEXT, recorded_at DATETIME NOT NULL, follow_up_date DATE, CONSTRAINT fk_medical_records_appointment FOREIGN KEY (appointment_id) REFERENCES Appointments(appointment_id));

CREATE TABLE Prescriptions (prescription_id INT AUTO_INCREMENT PRIMARY KEY, record_id INT NOT NULL, prescribed_date DATE NOT NULL, general_instructions TEXT, CONSTRAINT fk_prescriptions_record FOREIGN KEY (record_id) REFERENCES Medical_Records(record_id));

CREATE TABLE Medications (medication_id INT AUTO_INCREMENT PRIMARY KEY, medication_name VARCHAR(100) NOT NULL, medication_type VARCHAR(50), manufacturer VARCHAR(100), description VARCHAR(255));

CREATE TABLE Prescription_Items (prescription_item_id INT AUTO_INCREMENT PRIMARY KEY, prescription_id INT NOT NULL, medication_id INT NOT NULL, dosage VARCHAR(50) NOT NULL, frequency VARCHAR(100) NOT NULL, duration VARCHAR(50) NOT NULL, quantity INT NOT NULL, instructions VARCHAR(255), CONSTRAINT fk_prescription_items_prescription FOREIGN KEY (prescription_id) REFERENCES Prescriptions(prescription_id), CONSTRAINT fk_prescription_items_medication FOREIGN KEY (medication_id) REFERENCES Medications(medication_id));


/* ---------------------------------------------------------------------------
   DATABASE VIEWS
--------------------------------------------------------------------------- */
CREATE VIEW Healthcare_Appointment_Report AS SELECT a.appointment_id, a.appointment_date, a.appointment_time, a.appointment_status, p.patient_id, p.first_name AS patient_first_name, p.last_name AS patient_last_name, d.doctor_id, d.first_name AS doctor_first_name, d.last_name AS doctor_last_name, dep.department_name FROM Appointments a INNER JOIN Patients p ON a.patient_id = p.patient_id INNER JOIN Doctors d ON a.doctor_id = d.doctor_id INNER JOIN Departments dep ON d.department_id = dep.department_id;

CREATE VIEW Healthcare_Prescription_Report AS SELECT pr.prescription_id, pr.prescribed_date, mr.record_id, mr.diagnosis, a.appointment_id, p.patient_id, p.first_name AS patient_first_name, p.last_name AS patient_last_name, pi.prescription_item_id, m.medication_name, pi.dosage, pi.frequency, pi.duration, pi.quantity FROM Prescriptions pr INNER JOIN Medical_Records mr ON pr.record_id = mr.record_id INNER JOIN Appointments a ON mr.appointment_id = a.appointment_id INNER JOIN Patients p ON a.patient_id = p.patient_id INNER JOIN Prescription_Items pi ON pr.prescription_id = pi.prescription_id INNER JOIN Medications m ON pi.medication_id = m.medication_id;

/* ---------------------------------------------------------------------------
   9. DATA-INTEGRITY CHECK CONSTRAINTS
   These were added after the initial table creation during development.
--------------------------------------------------------------------------- */

ALTER TABLE Appointments ADD CONSTRAINT chk_appointment_status CHECK (appointment_status IN ('Scheduled', 'Completed', 'Cancelled', 'No-Show'));
ALTER TABLE Prescription_Items ADD CONSTRAINT chk_prescription_quantity CHECK (quantity > 0);
ALTER TABLE Patients ADD CONSTRAINT chk_patient_gender CHECK (gender IN ('Male', 'Female', 'Other'));


/* ---------------------------------------------------------------------------
   INDEX CREATION
--------------------------------------------------------------------------- */
CREATE INDEX idx_appointments_date ON Appointments(appointment_date);

/* ---------------------------------------------------------------------------
   STORED PROCEDURE, USER-DEFINED FUNCTION AND TRIGGER
--------------------------------------------------------------------------- */
DELIMITER //
CREATE PROCEDURE GetPatientAppointments(IN p_patient_id INT)
BEGIN
    SELECT a.appointment_id, a.appointment_date, a.appointment_time,
           a.appointment_status, d.first_name AS doctor_first_name,
           d.last_name AS doctor_last_name, dep.department_name
    FROM Appointments a
    INNER JOIN Doctors d ON a.doctor_id = d.doctor_id
    INNER JOIN Departments dep ON d.department_id = dep.department_id
    WHERE a.patient_id = p_patient_id
    ORDER BY a.appointment_date;
END //
DELIMITER ;

CREATE FUNCTION CountPatientAppointments(p_patient_id INT)
RETURNS INT
DETERMINISTIC
READS SQL DATA
RETURN (SELECT COUNT(*) FROM Appointments WHERE patient_id = p_patient_id);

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
