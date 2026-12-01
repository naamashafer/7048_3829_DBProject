-- ==========================================
-- Stage B: Database Integrity Constraints
-- Database: maternity_ward_db
-- ==========================================

-- 1. CHECK Constraint: Ensure newborn birth weight is within valid medical range (0.3 kg to 7.0 kg)
ALTER TABLE newborn
ADD CONSTRAINT chk_newborn_birth_weight
CHECK (birth_weight BETWEEN 0.30 AND 7.00);

-- Test CHECK violation (Expected Error #3819)
INSERT INTO newborn (newborn_id, birth_id, gender, birth_weight, apgar_score)
VALUES (99999, 1, 'Male', 15.00, 9);


-- 2. UNIQUE Constraint: Prevent duplicate room number within the same floor/wing
ALTER TABLE delivery_room
ADD CONSTRAINT uq_room_number_wing
UNIQUE (room_number, floor_wing);

-- Test UNIQUE violation (Expected Error #1062)
INSERT INTO delivery_room (room_id, room_number, floor_wing, room_status)
VALUES (99999, '101', 'Floor 1 - Wing A', 'Available');


-- 3. DEFAULT Constraint: Automatically assign 'Available' status to new delivery rooms
ALTER TABLE delivery_room
MODIFY COLUMN room_status VARCHAR(50) NOT NULL DEFAULT 'Available';

-- Test DEFAULT behavior
INSERT INTO delivery_room (room_id, room_number, floor_wing)
VALUES (88888, 'TEST-999', 'Floor 1 - Wing A');

SELECT room_id, room_number, floor_wing, room_status
FROM delivery_room
WHERE room_id = 88888;

-- Clean up test record
DELETE FROM delivery_room WHERE room_id = 88888;