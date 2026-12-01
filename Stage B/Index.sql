-- ==========================================
-- Stage B: Performance Optimization & Indexing
-- Database: maternity_ward_db
-- ==========================================

-- 1. Performance check BEFORE adding indexes (Full Table Scan: type = ALL, rows = 19,118)
EXPLAIN
SELECT a.admission_id, a.patient_id, a.admission_date, a.admission_status
FROM admission a
WHERE a.admission_status = 'Active'
  AND a.admission_date >= '2024-06-01';

SELECT a.admission_id, a.patient_id, a.admission_date, a.admission_status
FROM admission a
WHERE a.admission_status = 'Active'
  AND a.admission_date >= '2024-06-01';


-- 2. Create Composite and Single-Column Indexes
CREATE INDEX idx_admission_status_date
ON admission (admission_status, admission_date);

CREATE INDEX idx_birth_event_date
ON birth_event (birth_date);

CREATE INDEX idx_assigned_to_shift_date
ON assigned_to (shift_type, assignment_date);


-- 3. Performance check AFTER adding indexes (Index Lookup: type = ref, rows = 4,779)
EXPLAIN
SELECT a.admission_id, a.patient_id, a.admission_date, a.admission_status
FROM admission a
WHERE a.admission_status = 'Active'
  AND a.admission_date >= '2024-06-01';

SELECT a.admission_id, a.patient_id, a.admission_date, a.admission_status
FROM admission a
WHERE a.admission_status = 'Active'
  AND a.admission_date >= '2024-06-01';