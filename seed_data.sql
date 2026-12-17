USE healthcare_management;

/* ---------------------------------------------------------------------------
   3. SAMPLE DATA INSERTION
   The rows below reproduce the five departments, five doctors, five patients,
   five appointments, three medical records, three prescriptions, five
   medications and five prescription items used during implementation.
--------------------------------------------------------------------------- */

INSERT INTO Departments (department_id, department_name, location) VALUES (1, 'Cardiology', 'Block A'), (2, 'Neurology', 'Block B'), (3, 'Orthopaedics', 'Block C'), (4, 'General Medicine', 'Block D'), (5, 'Paediatrics', 'Block E');

INSERT INTO Doctors (doctor_id, department_id, first_name, last_name, specialisation) VALUES (1, 1, 'James', 'Wilson', 'Cardiologist'), (2, 2, 'Sarah', 'Johnson', 'Neurologist'), (3, 3, 'Robert', 'Smith', 'Orthopaedic Surgeon'), (4, 4, 'Emily', 'Brown', 'General Physician'), (5, 5, 'Michael', 'Taylor', 'Paediatrician');

INSERT INTO Patients (patient_id, first_name, last_name, date_of_birth, gender, address, registration_date) VALUES (1, 'David', 'Miller', '1985-04-12', 'Male', 'Ahmedabad', CURDATE()), (2, 'Emma', 'Davis', '1992-08-25', 'Female', 'Mumbai', CURDATE()), (3, 'Daniel', 'Wilson', '1978-11-03', 'Male', 'Delhi', CURDATE()), (4, 'Sophia', 'Taylor', '2001-06-18', 'Female', 'Jaipur', CURDATE()), (5, 'Oliver', 'Thomas', '2015-09-09', 'Male', 'Pune', CURDATE());

INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, appointment_time, appointment_status, reason, created_at) VALUES (1, 1, 1, '2025-04-10', '09:00:00', 'Completed', 'Routine cardiac checkup', NOW()), (2, 2, 2, '2025-04-11', '10:30:00', 'Completed', NULL, NOW()), (3, 3, 3, '2025-04-12', '11:00:00', 'Completed', NULL, NOW()), (4, 4, 4, '2025-04-14', '14:00:00', 'Scheduled', NULL, NOW()), (5, 5, 5, '2025-04-15', '15:30:00', 'Scheduled', NULL, NOW());

INSERT INTO Medical_Records (record_id, appointment_id, diagnosis, recorded_at) VALUES (1, 1, 'Mild hypertension', NOW()), (2, 2, 'Migraine', NOW()), (3, 3, 'Knee osteoarthritis', NOW());

INSERT INTO Prescriptions (prescription_id, record_id, prescribed_date) VALUES (1, 1, '2025-04-10'), (2, 2, '2025-04-11'), (3, 3, '2025-04-12');

INSERT INTO Medications (medication_id, medication_name) VALUES (1, 'Amlodipine'), (2, 'Sumatriptan'), (3, 'Paracetamol'), (4, 'Ibuprofen'), (5, 'Omeprazole');

INSERT INTO Prescription_Items (prescription_item_id, prescription_id, medication_id, dosage, frequency, duration, quantity) VALUES (1, 1, 1, '5mg', 'Once daily', '30 days', 30), (2, 1, 3, '500mg', 'As required', '5 days', 10), (3, 2, 2, '50mg', 'At migraine onset', 'As prescribed', 6), (4, 3, 3, '500mg', 'Twice daily', '5 days', 10), (5, 3, 4, '200mg', 'Twice daily', '7 days', 14);
