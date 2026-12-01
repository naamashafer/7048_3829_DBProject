-- ==========================================
-- Stage B: Data Manipulation & Retrieval Queries
-- Database: maternity_ward_db
-- ==========================================

-- ==========================================
-- PART 1: SELECT QUERIES (8 Queries)
-- ==========================================

-- Query 1 (Version A - JOIN): Active admissions with patient and delivery room details
SELECT a.admission_id, p.first_name, p.last_name, d.room_number, d.floor_wing, a.admission_date
FROM admission a
JOIN patient p ON a.patient_id = p.patient_id
JOIN delivery_room d ON a.room_id = d.room_id
WHERE a.admission_status = 'Active'
ORDER BY a.admission_date DESC;

-- Query 1 (Version B - Subquery): Active admissions using subquery on delivery_room
SELECT a.admission_id, p.first_name, p.last_name, a.room_id, a.admission_date
FROM admission a
JOIN patient p ON a.patient_id = p.patient_id
WHERE a.admission_status = 'Active'
  AND a.room_id IN (SELECT room_id FROM delivery_room)
ORDER BY a.admission_date DESC;


-- Query 2 (Version A - GROUP BY & HAVING): Delivery count per delivery type (more than 50 births)
SELECT delivery_type, COUNT(*) AS total_births, ROUND(AVG(duration_minutes), 1) AS avg_duration_min
FROM birth_event
GROUP BY delivery_type
HAVING COUNT(*) > 50
ORDER BY total_births DESC;

-- Query 2 (Version B - Subquery in FROM): Same aggregation using derived table
SELECT dt.delivery_type, dt.total_births, dt.avg_duration_min
FROM (
    SELECT delivery_type, COUNT(*) AS total_births, ROUND(AVG(duration_minutes), 1) AS avg_duration_min
    FROM birth_event
    GROUP BY delivery_type
) dt
WHERE dt.total_births > 50
ORDER BY dt.total_births DESC;


-- Query 3 (Version A - JOIN & Aggregation): Staff workload by shift type and role
SELECT s.staff_id, s.first_name, s.last_name, s.role, at.shift_type, COUNT(at.assignment_id) AS shift_count
FROM staff s
JOIN assigned_to at ON s.staff_id = at.staff_id
GROUP BY s.staff_id, s.first_name, s.last_name, s.role, at.shift_type
ORDER BY shift_count DESC;

-- Query 3 (Version B - Correlated Subquery): Staff workload calculated via correlated subquery
SELECT s.staff_id, s.first_name, s.last_name, s.role,
       (SELECT COUNT(*) FROM assigned_to at WHERE at.staff_id = s.staff_id) AS total_shifts
FROM staff s
WHERE EXISTS (SELECT 1 FROM assigned_to at WHERE at.staff_id = s.staff_id)
ORDER BY total_shifts DESC;


-- Query 4 (Version A - JOIN & Date Filtering): Newborns born in 2025 with Apgar score >= 8
SELECT n.newborn_id, n.gender, n.birth_weight, n.apgar_score, b.birth_date, b.delivery_type
FROM newborn n
JOIN birth_event b ON n.birth_id = b.birth_id
WHERE YEAR(b.birth_date) = 2025
  AND n.apgar_score >= 8
ORDER BY b.birth_date DESC;

-- Query 4 (Version B - IN Subquery): Newborns born in 2025 using IN subquery
SELECT n.newborn_id, n.gender, n.birth_weight, n.apgar_score
FROM newborn n
WHERE n.apgar_score >= 8
  AND n.birth_id IN (
      SELECT birth_id
      FROM birth_event
      WHERE YEAR(birth_date) = 2025
  )
ORDER BY n.newborn_id DESC;


-- Query 5: Average newborn birth weight and Apgar score grouped by delivery type
SELECT b.delivery_type,
       COUNT(n.newborn_id) AS newborn_count,
       ROUND(AVG(n.birth_weight), 2) AS avg_weight_kg,
       ROUND(AVG(n.apgar_score), 2) AS avg_apgar
FROM birth_event b
JOIN newborn n ON b.birth_id = n.birth_id
GROUP BY b.delivery_type
ORDER BY avg_weight_kg DESC;


-- Query 6: Monthly admission trends per floor wing
SELECT d.floor_wing,
       MONTH(a.admission_date) AS admission_month,
       COUNT(a.admission_id) AS total_admissions
FROM admission a
JOIN delivery_room d ON a.room_id = d.room_id
GROUP BY d.floor_wing, MONTH(a.admission_date)
ORDER BY d.floor_wing, admission_month;


-- Query 7: Patients with multiple admissions (returning patients)
SELECT p.patient_id, p.first_name, p.last_name, COUNT(a.admission_id) AS admission_count
FROM patient p
JOIN admission a ON p.patient_id = a.patient_id
GROUP BY p.patient_id, p.first_name, p.last_name
HAVING COUNT(a.admission_id) > 1
ORDER BY admission_count DESC;


-- Query 8: Delivery rooms utilization summary
SELECT d.room_id, d.room_number, d.floor_wing, d.room_status, COUNT(a.admission_id) AS times_used
FROM delivery_room d
LEFT JOIN admission a ON d.room_id = a.room_id
GROUP BY d.room_id, d.room_number, d.floor_wing, d.room_status
ORDER BY times_used DESC;


-- ==========================================
-- PART 2: UPDATE QUERIES (3 Queries)
-- ==========================================

-- Update 1: Update room status to 'Occupied' for rooms with active admissions
UPDATE delivery_room
SET room_status = 'Occupied'
WHERE room_id IN (
    SELECT room_id
    FROM admission
    WHERE admission_status = 'Active'
);

-- Update 2: Mark long-duration natural births (> 600 min) in notes/status
UPDATE birth_event
SET delivery_type = 'Prolonged Natural'
WHERE delivery_type = 'Natural'
  AND duration_minutes > 600;

-- Update 3: Close old active admissions prior to 2024-01-01
UPDATE admission
SET admission_status = 'Discharged'
WHERE admission_status = 'Active'
  AND admission_date < '2024-01-01';


-- ==========================================
-- PART 3: DELETE QUERIES (3 Queries)
-- ==========================================

-- Delete 1: Remove cancelled admissions with no associated birth events
DELETE FROM admission
WHERE admission_status = 'Cancelled'
  AND admission_id NOT IN (SELECT admission_id FROM birth_event);

-- Delete 2: Remove outdated staff assignments prior to 2023-01-01
DELETE FROM assigned_to
WHERE assignment_date < '2023-01-01';

-- Delete 3: Remove unused maintenance rooms with zero admission history
DELETE FROM delivery_room
WHERE room_status = 'Maintenance'
  AND room_id NOT IN (SELECT DISTINCT room_id FROM admission);