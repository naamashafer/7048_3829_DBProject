-- ==========================================
-- Stage B: Transaction Control (ROLLBACK & COMMIT)
-- Database: maternity_ward_db
-- ==========================================

-- 1. ROLLBACK Demonstration
-- Temporarily update delivery room status and revert the change
START TRANSACTION;

UPDATE delivery_room
SET room_status = 'Maintenance'
WHERE room_id = 101;

-- Verify temporary change inside transaction
SELECT room_id, room_number, floor_wing, room_status
FROM delivery_room
WHERE room_id = 101;

-- Revert changes
ROLLBACK;

-- Verify original state was restored
SELECT room_id, room_number, floor_wing, room_status
FROM delivery_room
WHERE room_id = 101;


-- 2. COMMIT Demonstration
-- Update delivery room status and permanently commit the transaction
START TRANSACTION;

UPDATE delivery_room
SET room_status = 'Available'
WHERE room_id = 101;

COMMIT;

-- Verify permanent change
SELECT room_id, room_number, floor_wing, room_status
FROM delivery_room
WHERE room_id = 101;