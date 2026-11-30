# Stage A – Database Design, Implementation, Data Population & Backup

## 1. System Data & Core Functionality Overview
The Maternity Ward database stores comprehensive information regarding admitted patients, medical personnel, ward rooms, delivery procedures, and newborns. Core system functionalities include:
* Tracking patient admission and discharge timelines (`DATE` attributes).
* Managing an inheritance hierarchy for medical staff (`Staff` generalized into `Doctor` and `Midwife`).
* Associating weak entities (`Newborn`) with their parent `Delivery` records to accurately model single and multiple births.
* Managing many-to-many (`M:N`) relationships between deliveries and participating medical staff members.

---

## 2. Database Diagrams (ERD & DSD)

### Entity-Relationship Diagram (ERD)
<img width="1190" height="538" alt="image - 2026-11-30T220450 954" src="https://github.com/user-attachments/assets/15b8f7d3-84af-4f4e-b7e6-154873f18493" />

### Data Structure Diagram (DSD / Relational Schema)
*(Insert DSD screenshot here)*

---

## 3. Design Decisions & Normalization (3NF)
* **Normalization to 3NF:** All tables were designed and verified to satisfy Third Normal Form (3NF). Non-key attributes depend solely on the primary key, eliminating partial and transitive dependencies (e.g., room capacity and type are stored in the `Room` table rather than duplicated in `Admission`).
* **Inheritance (Specialization):** Used a disjoint/overlapping hierarchy for `Staff` (`Doctor` and `Midwife`) to avoid sparse tables with `NULL` values for role-specific attributes such as `specialty` vs. `certification_level`.
* **Weak Entity Modeling:** `Newborn` is modeled as a weak entity dependent on `Delivery`, identified by a composite key (`delivery_id`, `newborn_seq_num`), naturally supporting twins or triplets.
* **Lookup / ENUM Tables:** Static categorical values (such as `Room_Type` and `Delivery_Type`) were separated into dedicated key-value lookup tables to maintain referential integrity and easy extensibility.
* **Data Integrity Constraints:** Applied `NOT NULL`, `UNIQUE` (e.g., medical license numbers), `FOREIGN KEY` constraints, and `CHECK` constraints (e.g., positive birth weight, `discharge_date >= admission_date`).

---

## 4. Data Dictionary

*(Duplicate and fill in the table below for each entity in your final ERD)*

### Table: `Patient`
**Purpose:** Stores personal and medical demographic details of admitted maternity patients.
**Relationships:** One-to-Many (`1:N`) with `Admission`.

| Column Name | Data Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `patient_id` | `INT` | `PRIMARY KEY` | Unique identifier for each patient |
| `first_name` | `VARCHAR(50)` | `NOT NULL` | Patient's first name |
| `last_name` | `VARCHAR(50)` | `NOT NULL` | Patient's last name |
| `birth_date` | `DATE` | `NOT NULL` | Patient's date of birth |
| `phone` | `VARCHAR(15)` | `NOT NULL` | Contact phone number |
| `blood_type` | `VARCHAR(5)` | `NOT NULL` | Blood group (e.g., A+, O-) |

---

## 5. Data Population Methods (500+ Rows per Table, 20,000+ in 2 Tables)

1. **Method 1 – GenerateData Web Tool (`generatedataFiles/`):**
   * Used `generatedata.com` to generate 500 realistic records for `Patient` and `Staff` tables in SQL `INSERT` format.
   * *(Insert screenshot of GenerateData export / execution in phpMyAdmin)*

2. **Method 2 – Python Script (`Programing/`):**
   * Developed a Python script (`generate_data.py`) to generate 20,000+ records for large transactional tables (`Admission` and `Delivery_Staff`) while preserving valid foreign key references.
   * *(Insert screenshot of Python script execution / row counts in phpMyAdmin)*

3. **Method 3 – CSV Import via phpMyAdmin (`DataImportFiles/`):**
   * Created structured CSV files for `Room` and lookup/ENUM tables and imported them directly using the phpMyAdmin Import tool.
   * *(Insert screenshot of CSV import success in phpMyAdmin)*

---

## 6. Backup & Restoration Verification

1. **Backup Method 1 – phpMyAdmin UI Export:**
   * Exported the complete database structure and data via phpMyAdmin into `backup_DD_MM_YYYY.sql`.
   * *(Insert screenshot of UI Export)*

2. **Backup Method 2 – Command Line (`mysqldump`):**
   * Executed `mysqldump` via terminal to generate a secondary backup file.
   * *(Insert screenshot of Command Line execution)*

3. **Restoration on a Secondary Machine:**
   * Transferred the backup file to the partner's machine and successfully restored the entire database and records into a fresh schema.
   * *(Insert screenshot of successful restoration on partner's computer)*
