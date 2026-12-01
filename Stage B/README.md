# Stage B – Queries, Transactions, Integrity Constraints & Indexing
**Database:** `maternity_ward_db` (Maternity Ward Management System)

---

## Repository Structure (`Stage B`)
* `Queries.sql` – Data retrieval and manipulation scripts (8 `SELECT` queries including dual implementations for Queries 1–4, 3 `UPDATE` queries, and 3 `DELETE` queries).
* `RollbackCommit.sql` – Transaction control demonstrations using `ROLLBACK` and `COMMIT`.
* `Constraints.sql` – Schema integrity enforcement (`CHECK`, `UNIQUE`, and `DEFAULT` constraints) along with violation and validation tests.
* `Index.sql` – Performance optimization scripts including 3 composite/single-column indexes and `EXPLAIN` execution plan comparisons.
* `backup.sql` – Full database dump exported after executing all Stage B operations.
* `screenshots/` – Directory containing 41 execution screenshots verifying every query, transaction, constraint, and index benchmark.

---

## Part 1: Data Manipulation & Retrieval (`Queries.sql`)

### 1.1 Retrieval Queries (`SELECT`)
1. **Query 1 – Active Admissions and Delivery Room Details:**
   * Implementation A (`JOIN`):
     ![select1_a](screenshots/select1_a.png)
   * Implementation B (`IN` Subquery):
     <img width="1646" height="385" alt="select1_b" src="https://github.com/user-attachments/assets/38b0c329-bc54-419e-8b0f-cabdbe5f1387" />

2. **Query 2 – Delivery Distribution and Average Duration by Delivery Type:**
   * Implementation A (`GROUP BY` & `HAVING`):
<img width="1638" height="412" alt="select2_a" src="https://github.com/user-attachments/assets/aef5e6fc-abe9-464e-acca-d353c3d16a79" />
   * Implementation B (Derived Table in `FROM`):
<img width="1647" height="410" alt="select2_b" src="https://github.com/user-attachments/assets/ffe3682e-acf4-4a59-ae79-504f3b3635e3" />
3. **Query 3 – Staff Shift Workload Analysis:**
   * Implementation A (`JOIN` & Aggregation):
     ![select3_a](screenshots/select3_a.png)
   * Implementation B (Correlated Subquery):
     ![select3_b](screenshots/select3_b.png)
4. **Query 4 – Newborns Born in 2025 with Apgar Score >= 8:**
   * Implementation A (`JOIN` & Date Filtering):
     ![select4_a](screenshots/select4_a.png)
   * Implementation B (`IN` Subquery):
     ![select4_b](screenshots/select4_b.png)
5. **Query 5 – Average Newborn Birth Weight and Apgar Score by Delivery Type:**
   ![select5](screenshots/select5.png)
6. **Query 6 – Monthly Admission Trends per Floor Wing:**
   ![select6](screenshots/select6.png)
7. **Query 7 – Returning Patients (Multiple Admissions):**
   ![select7](screenshots/select7.png)
8. **Query 8 – Delivery Room Utilization Summary:**
   ![select8](screenshots/select8.png)

### 1.2 Data Modification Queries (`UPDATE`)
* **Update 1 – Mark Delivery Rooms with Active Admissions as `Occupied`:**
  * Before: ![update1_before](screenshots/update1_before.png)
  * Execution: ![update1_run](screenshots/update1_run.png)
  * After: ![update1_after](screenshots/update1_after.png)
* **Update 2 – Classify Prolonged Natural Births (> 600 Minutes):**
  * Before:<img width="1651" height="370" alt="update2_before" src="https://github.com/user-attachments/assets/ed278a9b-10d6-4aaa-b686-b32a942e8640" />
  * Execution:<img width="1661" height="170" alt="update2_run" src="https://github.com/user-attachments/assets/14d4ed8e-64dc-4056-b647-8462cea6a06a" />
  * After:<img width="1645" height="372" alt="update2_after" src="https://github.com/user-attachments/assets/d5b07b0e-7804-4cf4-be49-69a277da3e13" />
* **Update 3 – Close Legacy Active Admissions Prior to 2024:**
  * Before: <img width="1667" height="301" alt="update3_before" src="https://github.com/user-attachments/assets/77203c39-43e3-4423-91e0-e455fba19530" />
  * Execution: <img width="1662" height="153" alt="update3_run" src="https://github.com/user-attachments/assets/63f7e540-1786-4389-ac8c-821c54e2f026" />
  * After: <img width="1660" height="300" alt="update3_after" src="https://github.com/user-attachments/assets/55ec991d-6f21-46cc-a7cf-91b9421a8317" />


### 1.3 Data Deletion Queries (`DELETE`)
* **Delete 1 – Remove Cancelled Admissions with No Associated Birth Events:**
  * Before: ![delete1_before](screenshots/delete1_before.png)
  * Execution: ![delete1_run](screenshots/delete1_run.png)
  * After: ![delete1_after](screenshots/delete1_after.png)
* **Delete 2 – Purge Outdated Staff Shift Assignments Prior to 2023:**
  * Before: ![delete2_before](screenshots/delete2_before.png)
  * Execution: ![delete2_run](screenshots/delete2_run.png)
  * After: ![delete2_after](screenshots/delete2_after.png)
* **Delete 3 – Remove Unused Maintenance Rooms with Zero Admission History:**
  * Before: ![delete3_before](screenshots/delete3_before.png)
  * Execution: ![delete3_run](screenshots/delete3_run.png)
  * After: ![delete3_after](screenshots/delete3_after.png)

---

## Part 2: Transaction Control (`RollbackCommit.sql`)
1. **`ROLLBACK` Demonstration:** Updated delivery room `101` status to `'Maintenance'` inside a transaction block, verified the temporary state, and reverted the modification back to its original value using `ROLLBACK`.
   ![rollback_demo](screenshots/rollback_demo.png)
2. **`COMMIT` Demonstration:** Updated delivery room `101` status to `'Available'` inside a transaction block and persisted the change permanently using `COMMIT`.
   ![commit_demo](screenshots/commit_demo.png)

---

## Part 3: Database Integrity Constraints (`Constraints.sql`)
1. **`CHECK` Constraint (`chk_newborn_birth_weight`):** Restricts newborn birth weight to a valid clinical range (`0.30` kg to `7.00` kg). Attempting to insert `15.00` kg triggers MySQL Error `#3819`.
   * Constraint Creation: ![constraint1_add](screenshots/constraint1_add.png)
   * Violation Test: ![constraint1_error](screenshots/constraint1_error.png)
2. **`UNIQUE` Constraint (`uq_room_number_wing`):** Prevents duplicate room numbers within the same floor/wing. Attempting to insert a duplicate room `'101'` in `'Floor 1 - Wing A'` triggers MySQL Error `#1062`.
   * Constraint Creation: ![constraint2_add](screenshots/constraint2_add.png)
   * Violation Test: ![constraint2_error](screenshots/constraint2_error.png)
3. **`DEFAULT` Constraint (`room_status`):** Automatically assigns `'Available'` as the default status for newly added delivery rooms when `room_status` is omitted.
   * Constraint Creation: ![constraint3_add](screenshots/constraint3_add.png)
   * Validation Test: ![constraint3_test](screenshots/constraint3_test.png)

---

## Part 4: Performance Optimization & Indexing (`Index.sql`)
Three indexes were created to accelerate filtering and date-range lookups across core operational tables:
1. `idx_admission_status_date` on `admission (admission_status, admission_date)`
2. `idx_birth_event_date` on `birth_event (birth_date)`
3. `idx_assigned_to_shift_date` on `assigned_to (shift_type, assignment_date)`

### Execution Plan Comparison (`EXPLAIN` on `admission`):

| Metric (`EXPLAIN`) | Before Indexing | After Indexing | Improvement |
| :--- | :--- | :--- | :--- |
| **Access Type (`type`)** | `ALL` (Full Table Scan) | `ref` (Index Lookup) | Eliminated full table scan |
| **Selected Key (`key`)** | `NULL` | `idx_admission_status_date` | Direct composite index utilization |
| **Rows Examined (`rows`)** | `19,118` | `4,779` | **75% reduction** in scanned rows |
| **Extra Info (`Extra`)** | `Using where` | `Using index condition` | Index Condition Pushdown (ICP) |

* **Before Indexing:**
  ![index_before](screenshots/index_before.png)
* **Index Creation:**
  ![index_create](screenshots/index_create.png)
* **After Indexing:**
  ![index_after](screenshots/index_after.png)
