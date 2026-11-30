# Stage A – Database Design, Implementation, Data Population & Backup

## 1. System Data & Core Functionality Overview
The Maternity Ward database stores comprehensive information regarding admitted patients, medical personnel, delivery rooms, birth events, newborns, and staff assignments. Core system functionalities include:
- Tracking patient admission and discharge timelines (`DATE` attributes across `ADMISSION`, `BIRTH_EVENT`, `NEWBORN`, `STAFF_MEMBER`, and `ASSIGNED_TO`).
- Managing an inheritance hierarchy for medical personnel (`STAFF_MEMBER` generalized into `PHYSICIAN` and `MIDWIFE`).
- Associating weak entities (`NEWBORN`) with their parent `BIRTH_EVENT` records via a composite primary key to accurately model single and multiple births.
- Managing many-to-many (`M:N`) relationships between admissions and medical staff members through the `ASSIGNED_TO` associative entity with shift and role attributes.

---

## 2. Database Diagrams (ERD & DSD)

### Entity-Relationship Diagram (ERD)
<img width="512" height="249" alt="image" src="https://github.com/user-attachments/assets/242c2241-0b48-4c6e-82e9-47c88f2e014d" />

### Data Structure Diagram (DSD / Relational Schema)
<img width="512" height="249" alt="image" src="https://github.com/user-attachments/assets/2dc6956b-aa66-4dab-afd5-1d7f2e5a3fac" />

---

## 3. Design Decisions & Normalization (3NF)
- **Normalization to 3NF:** All 9 tables were designed and verified to satisfy Third Normal Form (3NF). Non-key attributes depend solely on the primary key, eliminating partial and transitive dependencies (e.g., delivery room wing, type, and status are stored in `DELIVERY_ROOM` rather than duplicated in `BIRTH_EVENT`).
- **Inheritance (Specialization):** Used a disjoint specialization hierarchy for `STAFF_MEMBER` (`PHYSICIAN` and `MIDWIFE`) to avoid sparse tables with `NULL` values for role-specific attributes (`specialty` and `seniority_rank` vs. `certification_level` and `shift_preference`).
- **Weak Entity Modeling:** `NEWBORN` is modeled as a weak entity dependent on `BIRTH_EVENT`, identified by a composite primary key (`newborn_seq`, `birth_id`), naturally supporting twins or triplets.
- **Many-to-Many Associative Entity:** The `M:N` relationship between `ADMISSION` and `STAFF_MEMBER` is resolved via `ASSIGNED_TO`, storing assignment-specific attributes (`assignment_date`, `shift_type`, `role_in_care`).
- **Data Integrity Constraints:** Applied `PRIMARY KEY`, `FOREIGN KEY`, `NOT NULL`, `UNIQUE` (`national_id`, `room_number`, `temp_tag_number`, `license_number`), and `CHECK` constraints (e.g., positive `birth_weight_grams`, valid `apgar_score` range `0–10`, `gestational_week` between `20` and `45`, and `expected_discharge_date >= admission_date`).

---

## 4. Data Dictionary

### Table 1: `PATIENT`
**Purpose:** Stores personal and medical demographic details of admitted maternity patients.  
**Relationships:** One-to-Many (`1:N`) with `ADMISSION`.

| Column Name | Data Type | Constraints / Key | Description |
| :--- | :--- | :--- | :--- |
| `patient_id` | `INT(20)` | `PRIMARY KEY, NOT NULL` | Unique internal identifier for each patient |
| `first_name` | `VARCHAR(50)` | `NOT NULL` | Patient's first name |
| `last_name` | `VARCHAR(50)` | `NOT NULL` | Patient's last name |
| `date_of_birth` | `DATE` | `NOT NULL` | Patient's date of birth |
| `phone_number` | `VARCHAR(20)` | `NOT NULL` | Contact phone number |
| `health_fund` | `VARCHAR(50)` | `NOT NULL` | Patient's health maintenance organization (HMO) |
| `blood_type` | `VARCHAR(5)` | `NOT NULL` | Blood group (e.g., A+, O-) |
| `national_id` | `VARCHAR(20)` | `UNIQUE, NOT NULL` | National ID / identification number |

---

### Table 2: `ADMISSION`
**Purpose:** Tracks hospital admission episodes, ward room/bed assignments, and discharge dates.  
**Relationships:** Many-to-One (`N:1`) with `PATIENT`; One-to-One (`1:1`) with `BIRTH_EVENT`; Many-to-Many (`M:N`) with `STAFF_MEMBER` via `ASSIGNED_TO`.

| Column Name | Data Type | Constraints / Key | Description |
| :--- | :--- | :--- | :--- |
| `admission_id` | `INT` | `PRIMARY KEY, NOT NULL` | Unique internal identifier for the admission |
| `admission_date` | `DATE` | `NOT NULL` | Date of hospital admission |
| `expected_discharge_date` | `DATE` | `NOT NULL` | Estimated discharge date |
| `actual_discharge_date` | `DATE` | `NULL` (Optional) | Actual discharge date |
| `ward_room_number` | `VARCHAR(20)` | `NOT NULL` | Ward room number |
| `bed_number` | `VARCHAR(20)` | `NOT NULL` | Bed number within the ward room |
| `admission_status` | `VARCHAR(30)` | `NOT NULL` | Current status of the admission |
| `discharge_notes` | `VARCHAR(500)` | `NULL` (Optional) | Clinical summary and discharge notes |
| `patient_id` | `INT(20)` | `FOREIGN KEY -> PATIENT(patient_id), NOT NULL` | Reference to the admitted patient |

---

### Table 3: `DELIVERY_ROOM`
**Purpose:** Manages delivery rooms, their location, classification, and availability status.  
**Relationships:** One-to-Many (`1:N`) with `BIRTH_EVENT`.

| Column Name | Data Type | Constraints / Key | Description |
| :--- | :--- | :--- | :--- |
| `room_id` | `INT` | `PRIMARY KEY, NOT NULL` | Unique internal identifier for the delivery room |
| `room_number` | `VARCHAR(20)` | `UNIQUE, NOT NULL` | Physical delivery room number |
| `floor_wing` | `VARCHAR(40)` | `NOT NULL` | Floor or wing location of the room |
| `room_type` | `VARCHAR(40)` | `NOT NULL` | Classification/type of the delivery room |
| `room_status` | `VARCHAR(30)` | `NOT NULL` | Current availability status of the room |

---

### Table 4: `BIRTH_EVENT`
**Purpose:** Records clinical details of each delivery event.  
**Relationships:** One-to-One (`1:1`) with `ADMISSION`; Many-to-One (`N:1`) with `DELIVERY_ROOM`; Identifying parent (`1:N`) for weak entity `NEWBORN`.

| Column Name | Data Type | Constraints / Key | Description |
| :--- | :--- | :--- | :--- |
| `birth_id` | `INT` | `PRIMARY KEY, NOT NULL` | Unique internal identifier for the birth event |
| `birth_date` | `DATE` | `NOT NULL` | Date of delivery |
| `birth_time` | `VARCHAR(8)` | `NOT NULL` | Time of delivery |
| `delivery_method` | `VARCHAR(40)` | `NOT NULL` | Mode/method of delivery |
| `gestational_week` | `INT` | `NOT NULL` | Gestational age in weeks at delivery |
| `clinical_notes` | `VARCHAR(500)` | `NULL` (Optional) | Clinical notes regarding the birth event |
| `admission_id` | `INT` | `FOREIGN KEY -> ADMISSION(admission_id), NOT NULL` | Reference to the associated admission |
| `room_id` | `INT` | `FOREIGN KEY -> DELIVERY_ROOM(room_id), NOT NULL` | Reference to the delivery room used |

---

### Table 5: `NEWBORN` (Weak Entity)
**Purpose:** Stores birth metrics and pediatric checkup records for each newborn.  
**Relationships:** Identifying Many-to-One (`N:1`) with `BIRTH_EVENT`.

| Column Name | Data Type | Constraints / Key | Description |
| :--- | :--- | :--- | :--- |
| `newborn_seq` | `INT` | `PRIMARY KEY, NOT NULL` | Sequential number of the newborn within the birth event |
| `temp_tag_number` | `VARCHAR(20)` | `UNIQUE, NOT NULL` | Temporary identification tag number |
| `gender` | `VARCHAR(20)` | `NOT NULL` | Newborn's gender |
| `birth_weight_grams` | `INT` | `NOT NULL` | Birth weight in grams |
| `apgar_score` | `INT` | `NOT NULL` | Apgar assessment score |
| `pediatric_check_date` | `DATE` | `NOT NULL` | Date of initial pediatric examination |
| `birth_id` | `INT` | `PRIMARY KEY, FOREIGN KEY -> BIRTH_EVENT(birth_id), NOT NULL` | Reference to the parent birth event |

---

### Table 6: `STAFF_MEMBER` (Supertype)
**Purpose:** Stores shared details for all medical personnel in the maternity ward.  
**Relationships:** Supertype for `PHYSICIAN` and `MIDWIFE`; Many-to-Many (`M:N`) with `ADMISSION` via `ASSIGNED_TO`.

| Column Name | Data Type | Constraints / Key | Description |
| :--- | :--- | :--- | :--- |
| `staff_id` | `INT` | `PRIMARY KEY, NOT NULL` | Unique internal identifier for the staff member |
| `full_name` | `VARCHAR(80)` | `NOT NULL` | Full name of the staff member |
| `license_number` | `VARCHAR(20)` | `UNIQUE, NOT NULL` | Professional medical license number |
| `phone_number` | `VARCHAR(20)` | `NOT NULL` | Contact phone number |
| `hire_date` | `DATE` | `NOT NULL` | Date of employment start |

---

### Table 7: `PHYSICIAN` (Subtype of `STAFF_MEMBER`)
**Purpose:** Stores physician-specific specialization and rank attributes.  
**Relationships:** Disjoint subtype (`1:1`) of `STAFF_MEMBER`.

| Column Name | Data Type | Constraints / Key | Description |
| :--- | :--- | :--- | :--- |
| `specialty` | `VARCHAR(30)` | `NOT NULL` | Medical specialty |
| `seniority_rank` | `VARCHAR(40)` | `NOT NULL` | Seniority rank / title |
| `staff_id` | `INT` | `PRIMARY KEY, FOREIGN KEY -> STAFF_MEMBER(staff_id), NOT NULL` | Inherited identifier from `STAFF_MEMBER` |

---

### Table 8: `MIDWIFE` (Subtype of `STAFF_MEMBER`)
**Purpose:** Stores midwife-specific certification and shift preference attributes.  
**Relationships:** Disjoint subtype (`1:1`) of `STAFF_MEMBER`.

| Column Name | Data Type | Constraints / Key | Description |
| :--- | :--- | :--- | :--- |
| `certification_level` | `VARCHAR(50)` | `NOT NULL` | Professional certification level |
| `shift_preference` | `VARCHAR(40)` | `NOT NULL` | Preferred work shift |
| `staff_id` | `INT` | `PRIMARY KEY, FOREIGN KEY -> STAFF_MEMBER(staff_id), NOT NULL` | Inherited identifier from `STAFF_MEMBER` |

---

### Table 9: `ASSIGNED_TO` (Associative Table)
**Purpose:** Resolves the `M:N` relationship between `ADMISSION` and `STAFF_MEMBER`, tracking shift assignments and clinical roles.  
**Relationships:** Many-to-One (`N:1`) with `ADMISSION` and Many-to-One (`N:1`) with `STAFF_MEMBER`.

| Column Name | Data Type | Constraints / Key | Description |
| :--- | :--- | :--- | :--- |
| `assignment_date` | `DATE` | `NOT NULL` | Date of the care assignment |
| `shift_type` | `VARCHAR(30)` | `NOT NULL` | Type of shift (e.g., Morning, Evening, Night) |
| `role_in_care` | `VARCHAR(30)` | `NOT NULL` | Role of the staff member during care |
| `admission_id` | `INT` | `PRIMARY KEY, FOREIGN KEY -> ADMISSION(admission_id), NOT NULL` | Reference to the assigned admission |
| `staff_id` | `INT` | `PRIMARY KEY, FOREIGN KEY -> STAFF_MEMBER(staff_id), NOT NULL` | Reference to the assigned staff member |

---

## 5. Data Population Methods (500+ Rows per Table, 20,000+ in 2 Tables)

1. **Method 1 – GenerateData Web Tool (`generatedataFiles/`):**
   - Used `generatedata.com` to generate 500 realistic records for `PATIENT` and `STAFF_MEMBER` tables in SQL `INSERT` format.
<img width="1403" height="742" alt="צילום מסך 2026-12-01 000223" src="https://github.com/user-attachments/assets/a60ae9f3-75cc-4a1a-9193-a723b29b850f" />

2. **Method 2 – Python Script (`Programing/`):**
   - Developed a Python script (`generate_data.py`) to generate 20,000+ records for large transactional tables (`ADMISSION` and `ASSIGNED_TO`) and 500+ records for remaining tables while preserving valid foreign key references.
<img width="426" height="41" alt="צילום מסך 2026-12-01 002536" src="https://github.com/user-attachments/assets/4248cddd-cb4f-4565-8425-d68b5cb5e566" />

3. **Method 3 – CSV Import via phpMyAdmin (`DataImportFiles/`):**
   - Created structured CSV files for `DELIVERY_ROOM`, `PHYSICIAN`, and `MIDWIFE` and imported them directly using the phpMyAdmin Import tool.
<img width="736" height="155" alt="צילום מסך 2026-12-01 005500" src="https://github.com/user-attachments/assets/8b053013-a432-4011-90a0-c49e0fb2a626" />

    ### Final Row Count Verification
   <img width="1633" height="762" alt="צילום מסך 2026-12-01 005930" src="https://github.com/user-attachments/assets/6793e43b-91c8-4f31-a4cc-e4432b4590a9" />

---

## 6. Backup & Restoration Verification

1. **Backup Method 1 – phpMyAdmin UI Export:**
   - Exported the complete database structure and data via phpMyAdmin into `backup_01_12_2026.sql`.
<img width="1402" height="523" alt="צילום מסך 2026-12-01 011228" src="https://github.com/user-attachments/assets/aa50a4fc-80e7-467b-a3e8-f7cc7b05927f" />

2. **Backup Method 2 – Command Line (`mysqldump`):**
   - Executed `mysqldump` via terminal to generate a secondary backup file.
    <img width="1452" height="267" alt="צילום מסך 2026-12-01 012107" src="https://github.com/user-attachments/assets/6b1a164d-b408-4ca1-a932-57eeb84a408e" />


3. **Restoration on a Secondary Machine:**
   - Transferred the backup file to the partner's machine and successfully restored the entire database and records into a fresh schema.
    <img width="952" height="378" alt="צילום מסך 2026-12-01 012941" src="https://github.com/user-attachments/assets/00e7c9f8-a129-4053-bdb2-44c011f88bf3" />

