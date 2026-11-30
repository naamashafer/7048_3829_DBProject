import random
from datetime import date, datetime, timedelta
import mysql.connector

# 1. התחברות למסד הנתונים (שימי לב לפורט 3307 כפי שמופיע אצלך ב-phpMyAdmin)
conn = mysql.connector.connect(
    host="127.0.0.1",
    port=3307,
    user="root",
    password="",          # אם הגדרת סיסמה ל-root, כתבי אותה כאן
    database="maternity_ward_db"
)
cursor = conn.cursor()

# שליפת מזהי המטופלות והחדרים שכבר ייבאת בשתי השיטות הקודמות
cursor.execute("SELECT patient_id FROM patient")
patient_ids = [row[0] for row in cursor.fetchall()]

cursor.execute("SELECT room_id FROM delivery_room")
room_ids = [row[0] for row in cursor.fetchall()]

print(f"Found {len(patient_ids)} patients and {len(room_ids)} delivery rooms.")

# 2. אכלוס STAFF_MEMBER + ירושה לטבלאות PHYSICIAN (20) ו-MIDWIFE (30)
first_names = ["Dana", "Noa", "Yael", "Tamar", "Michal", "Roni", "Gal", "Maya", "Shira", "Lior",
               "Avi", "Daniel", "Omer", "Itay", "Roy", "Ido", "Yoav", "Eran", "Alon", "Tal"]
last_names = ["Cohen", "Levi", "Mizrahi", "Peretz", "Biton", "Dahan", "Avraham", "Friedman",
              "Katz", "Yosef", "Amar", "Azulay", "Gabay", "Malka", "Hadad", "Ben-David"]

specialties = ["Obstetrics & Gynecology", "Maternal-Fetal Medicine", "Neonatology", "Anesthesiology"]
ranks = ["Resident", "Attending", "Senior Specialist", "Department Head"]
cert_levels = ["Registered Midwife", "Senior Midwife", "Clinical Specialist"]
shifts = ["Morning", "Evening", "Night"]

physician_ids = []
midwife_ids = []

for staff_id in range(1, 51):
    full_name = f"{random.choice(first_names)} {random.choice(last_names)}"
    license_num = f"LIC-{10000 + staff_id}"
    phone = f"05{random.randint(0, 8)}-{random.randint(1000000, 9999999)}"
    hire_date = date(2015, 1, 1) + timedelta(days=random.randint(0, 3800))

    cursor.execute("""
        INSERT INTO staff_member (staff_id, full_name, license_number, phone_number, hire_date)
        VALUES (%s, %s, %s, %s, %s)
    """, (staff_id, full_name, license_num, phone, hire_date))

    if staff_id <= 20:
        cursor.execute("""
            INSERT INTO physician (staff_id, specialty, seniority_rank)
            VALUES (%s, %s, %s)
        """, (staff_id, random.choice(specialties), random.choice(ranks)))
        physician_ids.append(staff_id)
    else:
        cursor.execute("""
            INSERT INTO midwife (staff_id, certification_level, shift_preference)
            VALUES (%s, %s, %s)
        """, (staff_id, random.choice(cert_levels), random.choice(shifts)))
        midwife_ids.append(staff_id)

print("Inserted 50 staff members (20 physicians, 30 midwives).")

# 3. אכלוס ADMISSION (600 אשפוזים) + ASSIGNED_TO (שיבוצי צוות)
admission_statuses = ["Active", "Discharged", "Discharged", "Discharged"]
roles_in_care = ["Lead Physician", "Attending Midwife", "Anesthesiologist", "Support Nurse"]

admissions_info = []  # נשמור (admission_id, admission_date, actual_discharge_date)

for adm_id in range(1, 601):
    p_id = random.choice(patient_ids)
    adm_date = date(2025, 1, 1) + timedelta(days=random.randint(0, 650))
    exp_discharge = adm_date + timedelta(days=random.randint(2, 5))
    status = random.choice(admission_statuses)
    act_discharge = (adm_date + timedelta(days=random.randint(2, 6))) if status == "Discharged" else None
    ward_room = f"W-{random.randint(101, 140)}"
    bed_num = random.choice(["A", "B"])
    notes = "Routine maternity admission" if status == "Discharged" else "Currently under observation"

    cursor.execute("""
        INSERT INTO admission (
            admission_id, admission_date, expected_discharge_date, actual_discharge_date,
            ward_room_number, bed_number, admission_status, discharge_notes, patient_id
        ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
    """, (adm_id, adm_date, exp_discharge, act_discharge, ward_room, bed_num, status, notes, p_id))

    admissions_info.append((adm_id, adm_date, act_discharge))

    # שיבוץ רופא ומיילדת לכל אשפוז (2 רשומות ב-ASSIGNED_TO -> סה"כ 1,200 רשומות)
    chosen_staff = [random.choice(physician_ids), random.choice(midwife_ids)]
    for idx, s_id in enumerate(chosen_staff):
        role = "Lead Physician" if idx == 0 else "Primary Midwife"
        cursor.execute("""
            INSERT INTO assigned_to (admission_id, staff_id, assignment_date, shift_type, role_in_care)
            VALUES (%s, %s, %s, %s, %s)
        """, (adm_id, s_id, adm_date, random.choice(shifts), role))

print("Inserted 600 admissions and 1,200 staff assignments.")

# 4. אכלוס BIRTH_EVENT (520 אירועי לידה) + NEWBORN (ילודים, כולל תאומים!)
delivery_methods = ["Vaginal", "Vaginal", "Vaginal", "C-Section", "Vacuum-Assisted"]
selected_admissions = random.sample(admissions_info, 520)

birth_id = 1
newborn_count = 0

for adm_id, adm_date, act_discharge in selected_admissions:
    b_date = adm_date + timedelta(days=random.randint(0, 1))
    if act_discharge and b_date > act_discharge:
        b_date = adm_date

    b_time = f"{random.randint(0, 23):02d}:{random.randint(0, 59):02d}:00"
    method = random.choice(delivery_methods)
    gest_week = random.randint(36, 42)
    c_notes = "Normal delivery, mother and baby stable." if method == "Vaginal" else f"{method} completed without complications."
    r_id = random.choice(room_ids)

    cursor.execute("""
        INSERT INTO birth_event (
            birth_id, birth_date, birth_time, delivery_method,
            gestational_week, clinical_notes, admission_id, room_id
        ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
    """, (birth_id, b_date, b_time, method, gest_week, c_notes, adm_id, r_id))

    # כ-5% מהלידות הן תאומים (2 רשומות ב-NEWBORN עם אותו birth_id ו-newborn_seq = 1, 2)
    num_babies = 2 if random.random() < 0.05 else 1
    for seq in range(1, num_babies + 1):
        newborn_count += 1
        tag_num = f"NB-{20260000 + newborn_count}"
        gender = random.choice(["Male", "Female"])
        weight = random.randint(2100, 3200) if num_babies == 2 else random.randint(2600, 4300)
        apgar = random.choice([8, 9, 9, 10, 10])
        check_date = b_date + timedelta(days=1)

        cursor.execute("""
            INSERT INTO newborn (
                birth_id, newborn_seq, temp_tag_number, gender,
                birth_weight_grams, apgar_score, pediatric_check_date
            ) VALUES (%s, %s, %s, %s, %s, %s, %s)
        """, (birth_id, seq, tag_num, gender, weight, apgar, check_date))

    birth_id += 1

conn.commit()
cursor.close()
conn.close()
print(f"Inserted 520 birth events and {newborn_count} newborns.")
print("All 7 remaining tables populated successfully!")