import random
from datetime import date, timedelta
import mysql.connector

conn = mysql.connector.connect(
    host="127.0.0.1",
    port=3307,
    user="root",
    password="",
    database="maternity_ward_db"
)
cursor = conn.cursor()

def batch_insert(sql, data, chunk_size=2000):
    for i in range(0, len(data), chunk_size):
        cursor.executemany(sql, data[i:i + chunk_size])

# ניקוי טבלאות לפני הרצה מחדש (משאירים את 500 המטופלות מ-GenerateData ואת 15 החדרים מה-CSV)
for tbl in ["newborn", "birth_event", "assigned_to", "admission", "midwife", "physician", "staff_member"]:
    cursor.execute(f"DELETE FROM {tbl}")
cursor.execute("DELETE FROM delivery_room WHERE room_id > 15")
conn.commit()

# 1. השלמת DELIVERY_ROOM ל-500 רשומות (שורות 16 עד 500)
room_types = ["Standard", "Natural", "Operating", "Triage"]
room_statuses = ["Available", "Occupied", "Maintenance"]
rooms_data = [
    (r_id, f"R-{1000 + r_id}", f"Floor {(r_id % 5) + 1} - Wing {random.choice(['A', 'B', 'C'])}",
     random.choice(room_types), random.choice(room_statuses))
    for r_id in range(16, 501)
]
batch_insert("""
    INSERT INTO delivery_room (room_id, room_number, floor_wing, room_type, room_status)
    VALUES (%s, %s, %s, %s, %s)
""", rooms_data)

cursor.execute("SELECT patient_id FROM patient")
patient_ids = [row[0] for row in cursor.fetchall()]
cursor.execute("SELECT room_id FROM delivery_room")
room_ids = [row[0] for row in cursor.fetchall()]
print(f"Base tables ready: {len(patient_ids)} patients, {len(room_ids)} delivery rooms.")

# 2. אכלוס STAFF_MEMBER (1,100) -> PHYSICIAN (550) + MIDWIFE (550)
first_names = ["Dana", "Noa", "Yael", "Tamar", "Michal", "Roni", "Gal", "Maya", "Shira", "Lior",
               "Avi", "Daniel", "Omer", "Itay", "Roy", "Ido", "Yoav", "Eran", "Alon", "Tal"]
last_names = ["Cohen", "Levi", "Mizrahi", "Peretz", "Biton", "Dahan", "Avraham", "Friedman",
              "Katz", "Yosef", "Amar", "Azulay", "Gabay", "Malka", "Hadad", "Ben-David"]
specialties = ["Obstetrics & Gynecology", "Maternal-Fetal Medicine", "Neonatology", "Anesthesiology"]
ranks = ["Resident", "Attending", "Senior Specialist", "Department Head"]
cert_levels = ["Registered Midwife", "Senior Midwife", "Clinical Specialist"]
shifts = ["Morning", "Evening", "Night"]

staff_data, physician_data, midwife_data = [], [], []
physician_ids, midwife_ids = [], []

for staff_id in range(1, 1101):
    staff_data.append((
        staff_id,
        f"{random.choice(first_names)} {random.choice(last_names)}",
        f"LIC-{10000 + staff_id}",
        f"05{random.randint(0, 8)}-{random.randint(1000000, 9999999)}",
        date(2015, 1, 1) + timedelta(days=random.randint(0, 3800))
    ))
    if staff_id <= 550:
        physician_data.append((staff_id, random.choice(specialties), random.choice(ranks)))
        physician_ids.append(staff_id)
    else:
        midwife_data.append((staff_id, random.choice(cert_levels), random.choice(shifts)))
        midwife_ids.append(staff_id)

batch_insert("""
    INSERT INTO staff_member (staff_id, full_name, license_number, phone_number, hire_date)
    VALUES (%s, %s, %s, %s, %s)
""", staff_data)
batch_insert("""
    INSERT INTO physician (staff_id, specialty, seniority_rank)
    VALUES (%s, %s, %s)
""", physician_data)
batch_insert("""
    INSERT INTO midwife (staff_id, certification_level, shift_preference)
    VALUES (%s, %s, %s)
""", midwife_data)
print("Inserted 1,100 staff members (550 physicians, 550 midwives).")

# 3. אכלוס ADMISSION (20,000) + ASSIGNED_TO (25,000)
admission_statuses = ["Active", "Discharged", "Discharged", "Discharged"]
admissions_data = []
assigned_data = []
admissions_info = []

for adm_id in range(1, 20001):
    p_id = random.choice(patient_ids)
    adm_date = date(2024, 1, 1) + timedelta(days=random.randint(0, 900))
    exp_discharge = adm_date + timedelta(days=random.randint(2, 5))
    status = random.choice(admission_statuses)
    act_discharge = (adm_date + timedelta(days=random.randint(2, 6))) if status == "Discharged" else None
    admissions_data.append((
        adm_id, adm_date, exp_discharge, act_discharge,
        f"W-{random.randint(101, 140)}", random.choice(["A", "B"]),
        status, "Routine maternity admission", p_id
    ))
    if adm_id <= 1000:
        admissions_info.append((adm_id, adm_date, act_discharge))

    assigned_data.append((adm_id, random.choice(physician_ids), adm_date, random.choice(shifts), "Lead Physician"))
    if adm_id <= 5000:
        assigned_data.append((adm_id, random.choice(midwife_ids), adm_date, random.choice(shifts), "Primary Midwife"))

batch_insert("""
    INSERT INTO admission (admission_id, admission_date, expected_discharge_date, actual_discharge_date,
                           ward_room_number, bed_number, admission_status, discharge_notes, patient_id)
    VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
""", admissions_data)
batch_insert("""
    INSERT INTO assigned_to (admission_id, staff_id, assignment_date, shift_type, role_in_care)
    VALUES (%s, %s, %s, %s, %s)
""", assigned_data)
print("Inserted 20,000 admissions and 25,000 staff assignments.")

# 4. אכלוס BIRTH_EVENT (1,000) + NEWBORN (~1,050)
delivery_methods = ["Vaginal", "Vaginal", "Vaginal", "C-Section", "Vacuum-Assisted"]
births_data = []
newborns_data = []
newborn_count = 0

for birth_id, (adm_id, adm_date, act_discharge) in enumerate(admissions_info, start=1):
    b_date = adm_date + timedelta(days=random.randint(0, 1))
    if act_discharge and b_date > act_discharge:
        b_date = adm_date
    b_time = f"{random.randint(0, 23):02d}:{random.randint(0, 59):02d}:00"
    method = random.choice(delivery_methods)
    births_data.append((
        birth_id, b_date, b_time, method, random.randint(36, 42),
        f"{method} delivery completed.", adm_id, random.choice(room_ids)
    ))

    num_babies = 2 if random.random() < 0.05 else 1
    for seq in range(1, num_babies + 1):
        newborn_count += 1
        newborns_data.append((
            birth_id, seq, f"NB-{20260000 + newborn_count}",
            random.choice(["Male", "Female"]),
            random.randint(2500, 4200), random.choice([8, 9, 9, 10]),
            b_date + timedelta(days=1)
        ))

batch_insert("""
    INSERT INTO birth_event (birth_id, birth_date, birth_time, delivery_method,
                             gestational_week, clinical_notes, admission_id, room_id)
    VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
""", births_data)
batch_insert("""
    INSERT INTO newborn (birth_id, newborn_seq, temp_tag_number, gender,
                         birth_weight_grams, apgar_score, pediatric_check_date)
    VALUES (%s, %s, %s, %s, %s, %s, %s)
""", newborns_data)

conn.commit()
cursor.close()
conn.close()
print(f"Inserted 1,000 birth events and {newborn_count} newborns.")
print("All 9 tables now meet 500+ / 20,000+ requirements!")
