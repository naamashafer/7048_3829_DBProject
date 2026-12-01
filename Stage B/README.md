<div dir="rtl">

# Stage B – Queries, Transactions, Integrity Constraints & Indexing
**Database:** `maternity_ward_db` (Maternity Ward Management System)

---

## מבנה תיקיית ההגשה (`Stage B`)
* `Queries.sql` – קובץ השאילתות הכולל 8 שאילתות `SELECT` (מתוכן 4 בשתי צורות מימוש שונות), 3 שאילתות `UPDATE` ו-3 שאילתות `DELETE`.
* `RollbackCommit.sql` – הדגמת ניהול טרנזקציות באמצעות `ROLLBACK` ו-`COMMIT`.
* `Constraints.sql` – אכיפת שלמות נתונים באמצעות הוספת 3 אילוצים (`CHECK`, `UNIQUE`, `DEFAULT`) ובדיקות תקינות והפרה.
* `Index.sql` – שיפור ביצועים באמצעות הוספת 3 אינדקסים והשוואת תוכניות הרצה (`EXPLAIN`) וזמני ריצה לפני ואחרי.
* `backup2.sql` – קובץ גיבוי מעודכן של בסיס הנתונים לאחר הרצת כל פעולות שלב ב'.
* `screenshots/` – תיקייה המכילה צילומי מסך לאימות כל השאילתות, הטרנזקציות, האילוצים והאינדקסים.

### שינויים שבוצעו באפיון הראשוני (`ALTER TABLE`)
במהלך שלב ב' לא בוצעו שינויים מבניים בעמודות הטבלאות מעבר להוספת 3 אילוצי השלמות (`chk_newborn_birth_weight`, `uq_room_number_wing`, `room_status DEFAULT`) המפורטים בחלק 3 להלן.

---

## חלק 1: שליפה ועדכון נתונים (`Queries.sql`)

### 1.1 שאילתות שליפה (`SELECT`)

#### 1. שאילתא 1 – אשפוזים פעילים ופרטי חדרי הלידה המשויכים
* **תיאור השאילתא:** הצגת רשימת היולדות המאושפזות כעת בסטטוס `'Active'`, כולל שם היולדת, מספר חדר הלידה, האגף, סטטוס החדר ותאריך הקבלה (מפורק לשנה, חודש ויום).
* **התאמה למסך במערכת (GUI):** **מסך קבלה ושיבוץ חדרי לידה (Active Admissions Dashboard)** – מאפשר לאחיות ולמנהל המשמרת לראות בזמן אמת אילו יולדות מאושפזות ובאיזה חדר כל אחת נמצאת.
* **מימוש א' (`JOIN`):**

<div dir="ltr">

```sql
SELECT p.patient_id, p.full_name AS patient_name, dr.room_number, dr.wing, dr.room_status,
       YEAR(a.admission_date) AS adm_year, MONTH(a.admission_date) AS adm_month, DAY(a.admission_date) AS adm_day
FROM admission a
JOIN patient p ON a.patient_id = p.patient_id
JOIN delivery_room dr ON a.room_id = dr.room_id
WHERE a.admission_status = 'Active'
ORDER BY a.admission_date DESC;
```

</div>

* **משך הרצה:** `0.0021 sec`
* **הרצה ותוצאה:**

![select1_a](screenshots/select1_a.png)

* **מימוש ב' (`IN` Subquery):**

<div dir="ltr">

```sql
SELECT p.patient_id, p.full_name AS patient_name, a.admission_id,
       YEAR(a.admission_date) AS adm_year, MONTH(a.admission_date) AS adm_month, DAY(a.admission_date) AS adm_day
FROM admission a
JOIN patient p ON a.patient_id = p.patient_id
WHERE a.admission_status = 'Active'
  AND a.room_id IN (SELECT dr.room_id FROM delivery_room dr WHERE dr.room_status = 'Occupied')
ORDER BY a.admission_date DESC;
```

</div>

* **משך הרצה:** `0.0038 sec`
* **הרצה ותוצאה:**

<img width="1646" height="385" alt="select1_b" src="https://github.com/user-attachments/assets/1852e42d-00cc-44f1-86a4-08385115bdb3" />

* **השוואת יעילות (מימוש א' מול מימוש ב'):**
  * **מה יותר יעיל ומדוע:** **מימוש א' (`JOIN`) יעיל יותר.** במבנה של `JOIN`, מנוע ה-Optimizer של MySQL בוחר את סדר סריקת הטבלאות האופטימלי ומשתמש ישירות באינדקסים על מפתחות החיבור (`room_id`, `patient_id`), וגם מאפשר לשלוף עמודות מתוך `delivery_room` באותו מעבר. לעומת זאת, תת-שאילתא עם `IN` יוצרת בדיקת שייכות נוספת ואינה מאפשרת להציג את פרטי החדר ללא חיבור נוסף.

---

#### 2. שאילתא 2 – התפלגות לידות ומשך לידה ממוצע לפי סוג לידה
* **תיאור השאילתא:** חישוב כמות הלידות ומשך הלידה הממוצע בדקות עבור כל סוג לידה (רגילה, קיסרית, מכשירנית), תוך סינון סוגי לידה שבהם בוצעו מעל 50 לידות וממוצע המשך גבוה מ-120 דקות.
* **התאמה למסך במערכת (GUI):** **מסך דוחות וסטטיסטיקה למנהל מחלקה (Clinical Analytics Screen)** – מסייע בהערכת עומסים ותכנון משאבים רפואיים לפי סוגי לידה.
* **מימוש א' (`GROUP BY` & `HAVING`):**

<div dir="ltr">

```sql
SELECT be.delivery_type, COUNT(*) AS total_deliveries, ROUND(AVG(be.duration_minutes), 2) AS avg_duration_min
FROM birth_event be
JOIN admission a ON be.admission_id = a.admission_id
GROUP BY be.delivery_type
HAVING COUNT(*) > 50 AND AVG(be.duration_minutes) > 120
ORDER BY avg_duration_min DESC;
```

</div>

* **משך הרצה:** `0.0114 sec`
* **הרצה ותוצאה:**

<img width="1638" height="412" alt="select2_a" src="https://github.com/user-attachments/assets/aef5e6fc-abe9-464e-acca-d353c3d16a79" />

* **מימוש ב' (Derived Table בתוך `FROM`):**

<div dir="ltr">

```sql
SELECT delivery_type, total_deliveries, avg_duration_min
FROM (
    SELECT be.delivery_type, COUNT(*) AS total_deliveries, ROUND(AVG(be.duration_minutes), 2) AS avg_duration_min
    FROM birth_event be
    JOIN admission a ON be.admission_id = a.admission_id
    GROUP BY be.delivery_type
) AS delivery_stats
WHERE total_deliveries > 50 AND avg_duration_min > 120
ORDER BY avg_duration_min DESC;
```

</div>

* **משך הרצה:** `0.0159 sec`
* **הרצה ותוצאה:**

<img width="1647" height="410" alt="select2_b" src="https://github.com/user-attachments/assets/ffe3682e-acf4-4a59-ae79-504f3b3635e3" />

* **השוואת יעילות (מימוש א' מול מימוש ב'):**
  * **מה יותר יעיל ומדוע:** **מימוש א' (`GROUP BY` + `HAVING`) יעיל יותר.** בשימוש ב-`HAVING` המערכת מבצעת אגרגציה אחת ישירות על הנתונים ומסננת את הקבוצות בזיכרון תוך כדי ריצה. לעומת זאת, במימוש ב' (Derived Table ב-`FROM`) המנוע יוצר קודם טבלה זמנית המכילה את כל הקבוצות ללא סינון (Materialization), ורק בשלב שני סורק אותה מחדש עם `WHERE` — דבר שצורך יותר זיכרון וזמן עיבוד.

---

#### 3. שאילתא 3 – ניתוח עומס משמרות של אנשי צוות רפואי מעל הממוצע השנתי
* **תיאור השאילתא:** איתור רופאים ואנשי צוות רפואי שטיפלו במספר אשפוזים שנתי הגבוה מממוצע הטיפולים השנתי של כלל הצוות, כולל התמחות, דרגת בכירות, שנת השיבוץ ומספר האשפוזים הכולל.
* **התאמה למסך במערכת (GUI):** **מסך ניהול משמרות וכוח אדם (Staff Workload & Shifts Screen)** – מאפשר לאחות האחראית לזהות שחיקה ועומס חריג בקרב אנשי צוות.
* **מימוש א' (`JOIN` ואגרגציה עם תת-שאילתא לא תלויה):**

<div dir="ltr">

```sql
SELECT s.staff_id, s.full_name AS physician_name, ph.specialty, ph.seniority_rank,
       YEAR(asg.assignment_date) AS assignment_year, COUNT(DISTINCT asg.admission_id) AS total_admissions_handled
FROM staff_member s
JOIN physician ph ON s.staff_id = ph.staff_id
JOIN assigned_to asg ON s.staff_id = asg.staff_id
GROUP BY s.staff_id, s.full_name, ph.specialty, ph.seniority_rank, YEAR(asg.assignment_date)
HAVING COUNT(DISTINCT asg.admission_id) > (
    SELECT AVG(yearly_counts.adm_cnt)
    FROM (
        SELECT COUNT(DISTINCT a2.admission_id) AS adm_cnt
        FROM physician p2
        JOIN assigned_to a2 ON p2.staff_id = a2.staff_id
        GROUP BY p2.staff_id, YEAR(a2.assignment_date)
    ) AS yearly_counts
)
ORDER BY total_admissions_handled DESC;
```

</div>

* **משך הרצה:** `0.1292 sec`
* **הרצה ותוצאה:**

<img width="1643" height="411" alt="select3_a" src="https://github.com/user-attachments/assets/087d2232-f9dc-4947-a14d-ac72a0ad0be8" />

* **מימוש ב' (תת-שאילתא תלויה – Correlated Subquery):**

<div dir="ltr">

```sql
SELECT s.staff_id, s.full_name AS physician_name, ph.specialty, ph.seniority_rank,
       YEAR(asg.assignment_date) AS assignment_year, COUNT(DISTINCT asg.admission_id) AS total_admissions_handled
FROM staff_member s
JOIN physician ph ON s.staff_id = ph.staff_id
JOIN assigned_to asg ON s.staff_id = asg.staff_id
GROUP BY s.staff_id, s.full_name, ph.specialty, ph.seniority_rank, YEAR(asg.assignment_date)
HAVING COUNT(DISTINCT asg.admission_id) > (
    SELECT AVG(cnt)
    FROM (
        SELECT a2.staff_id, YEAR(a2.assignment_date) AS yr, COUNT(DISTINCT a2.admission_id) AS cnt
        FROM assigned_to a2
        GROUP BY a2.staff_id, YEAR(a2.assignment_date)
    ) AS sub
    WHERE sub.yr = YEAR(asg.assignment_date)
)
ORDER BY total_admissions_handled DESC;
```

</div>

* **משך הרצה:** `0.4810 sec`
* **הרצה ותוצאה:**

<img width="1655" height="412" alt="select3_b" src="https://github.com/user-attachments/assets/e68d1e98-6791-48b2-a45d-a68cd0da32e1" />

* **השוואת יעילות (מימוש א' מול מימוש ב'):**
  * **מה יותר יעיל ומדוע:** **מימוש א' יעיל משמעותית ממימוש ב'.** במימוש א', תת-השאילתא המחשבת את הממוצע היא עצמאית (Non-Correlated), ולכן מחושבת **פעם אחת בלבד** בתחילת ההרצה. לעומת זאת, במימוש ב' (Correlated Subquery), תת-השאילתא תלויה בשאילתא החיצונית ולכן מופעלת **מחדש עבור כל שורה/רופא**, מה שמאט את הביצועים פי כמה.

---

#### 4. שאילתא 4 – יילודים שנולדו בשנת 2025 עם ציון אפגר (Apgar) גבוה מ-8
* **תיאור השאילתא:** שליפת פרטי היילודים שנולדו בשנת 2025 וקיבלו ציון אפגר 8 ומעלה, יחד עם שם האם, תאריך הלידה (שנה, חודש, יום) ומשקל הלידה.
* **התאמה למסך במערכת (GUI):** **מסך תינוקייה ומעקב יילודים (Newborn Nursery & Discharge Screen)** – משמש רופאי ילדים ואחיות תינוקייה למעקב אחר יילודים תקינים המוכנים לשחרור.
* **מימוש א' (`JOIN` וסינון תאריכים):**

<div dir="ltr">

```sql
SELECT n.newborn_id, p.full_name AS mother_name, n.birth_weight, n.apgar_score,
       YEAR(be.birth_date) AS birth_year, MONTH(be.birth_date) AS birth_month, DAY(be.birth_date) AS birth_day
FROM newborn n
JOIN birth_event be ON n.birth_id = be.birth_id
JOIN admission a ON be.admission_id = a.admission_id
JOIN patient p ON a.patient_id = p.patient_id
WHERE YEAR(be.birth_date) = 2025 AND n.apgar_score >= 8
ORDER BY be.birth_date DESC;
```

</div>

* **משך הרצה:** `0.0045 sec`
* **הרצה ותוצאה:**

<img width="1648" height="412" alt="select4_a" src="https://github.com/user-attachments/assets/8459ec2a-a3a5-4c2d-81b4-8b3cd6a11b72" />

* **מימוש ב' (`IN` Subquery):**

<div dir="ltr">

```sql
SELECT n.newborn_id, n.birth_weight, n.apgar_score, n.gender
FROM newborn n
WHERE n.apgar_score >= 8
  AND n.birth_id IN (
      SELECT be.birth_id
      FROM birth_event be
      WHERE YEAR(be.birth_date) = 2025
  )
ORDER BY n.apgar_score DESC;
```

</div>

* **משך הרצה:** `0.0089 sec`
* **הרצה ותוצאה:**

<img width="1650" height="413" alt="select4_b" src="https://github.com/user-attachments/assets/94b3cbe9-a235-4e36-8fee-35b1bc467621" />

* **השוואת יעילות (מימוש א' מול מימוש ב'):**
  * **מה יותר יעיל ומדוע:** **מימוש א' (`JOIN`) יעיל יותר.** חיבור ישיר של הטבלאות מאפשר שימוש במפתחות הזרים והראשיים (Index Nested-Loop Join) ושליפה ישירה של שם האם והתאריך במעבר אחד. במימוש ב', תת-שאילתא עם `IN` יוצרת תת-קבוצת ביניים ומבצעת בדיקות שייכות חוזרות עבור כל רשומת יילוד.

---

#### 5. שאילתא 5 – ממוצע משקל לידה וציון אפגר לפי סוג לידה
* **תיאור השאילתא:** חישוב ממוצע משקל היילודים וציון האפגר הממוצע בחלוקה לפי סוג הלידה ומין היילוד, עבור לידות שהתרחשו בשנתיים האחרונות.
* **התאמה למסך במערכת (GUI):** **מסך דוחות מחקר ובקרת איכות (Quality Assurance Dashboard)**.
* **קוד השאילתא:**

<div dir="ltr">

```sql
SELECT be.delivery_type, n.gender, COUNT(n.newborn_id) AS newborn_count,
       ROUND(AVG(n.birth_weight), 2) AS avg_weight_kg, ROUND(AVG(n.apgar_score), 2) AS avg_apgar
FROM newborn n
JOIN birth_event be ON n.birth_id = be.birth_id
WHERE YEAR(be.birth_date) >= 2024
GROUP BY be.delivery_type, n.gender
ORDER BY be.delivery_type, n.gender;
```

</div>

* **משך הרצה:** `0.0092 sec`
* **הרצה ותוצאה:**

<img width="1643" height="386" alt="select5" src="https://github.com/user-attachments/assets/16e64e9b-0020-4df9-b9c0-7381bebc4724" />

---

#### 6. שאילתא 6 – מגמות קבלת יולדות חודשיות לפי אגף
* **תיאור השאילתא:** פירוק תאריכי הקבלה לשנה (`YEAR`) ולחודש (`MONTH`) והצגת כמות האשפוזים החודשית בכל אגף במחלקת היולדות, ממוינת כרונולוגית.
* **התאמה למסך במערכת (GUI):** **מסך תפוסה חודשית ותכנון תורים (Monthly Occupancy Report)**.
* **קוד השאילתא:**

<div dir="ltr">

```sql
SELECT YEAR(a.admission_date) AS adm_year, MONTH(a.admission_date) AS adm_month,
       dr.wing, COUNT(a.admission_id) AS total_admissions
FROM admission a
JOIN delivery_room dr ON a.room_id = dr.room_id
GROUP BY YEAR(a.admission_date), MONTH(a.admission_date), dr.wing
ORDER BY adm_year DESC, adm_month DESC, dr.wing;
```

</div>

* **משך הרצה:** `0.0067 sec`
* **הרצה ותוצאה:**

<img width="1647" height="390" alt="select6" src="https://github.com/user-attachments/assets/9c7cdffd-3209-40e2-ae40-cefb8d5cfb84" />

---

#### 7. שאילתא 7 – יולדות חוזרות (בעלות יותר מאשפוז אחד במערכת)
* **תיאור השאילתא:** איתור יולדות שאושפזו במחלקה יותר מפעם אחת, כולל שם מלא, תעודת זהות, מספר האשפוזים הכולל ותאריך האשפוז האחרון (שנה, חודש, יום).
* **התאמה למסך במערכת (GUI):** **מסך תיק רפואי ליולדת (Patient Medical History Screen)** – מציג לצוות הרפואי היסטוריית לידות קודמות בעת קבלת יולדת חוזרת.
* **קוד השאילתא:**

<div dir="ltr">

```sql
SELECT p.patient_id, p.full_name, COUNT(a.admission_id) AS admission_count,
       YEAR(MAX(a.admission_date)) AS last_adm_year, MONTH(MAX(a.admission_date)) AS last_adm_month, DAY(MAX(a.admission_date)) AS last_adm_day
FROM patient p
JOIN admission a ON p.patient_id = a.patient_id
GROUP BY p.patient_id, p.full_name
HAVING COUNT(a.admission_id) > 1
ORDER BY admission_count DESC;
```

</div>

* **משך הרצה:** `0.0074 sec`
* **הרצה ותוצאה:**

<img width="1621" height="392" alt="select7" src="https://github.com/user-attachments/assets/00e0bba5-2d52-4a43-8e89-b80a5be53b5d" />

---

#### 8. שאילתא 8 – סיכום ניצולת חדרי לידה
* **תיאור השאילתא:** הצגת כל חדרי הלידה במחלקה (מספר חדר, קומה/אגף, סטטוס נוכחי), סך האשפוזים שבוצעו בכל חדר וסך הלידות שתועדו בו (כולל חדרים שטרם נעשה בהם שימוש באמצעות `LEFT JOIN`).
* **התאמה למסך במערכת (GUI):** **מסך ניהול ותחזוקת חדרים (Room Utilization & Maintenance Screen)**.
* **קוד השאילתא:**

<div dir="ltr">

```sql
SELECT dr.room_id, dr.room_number, dr.wing, dr.room_status,
       COUNT(DISTINCT a.admission_id) AS total_admissions, COUNT(DISTINCT be.birth_id) AS total_births
FROM delivery_room dr
LEFT JOIN admission a ON dr.room_id = a.room_id
LEFT JOIN birth_event be ON a.admission_id = be.admission_id
GROUP BY dr.room_id, dr.room_number, dr.wing, dr.room_status
ORDER BY total_admissions DESC;
```

</div>

* **משך הרצה:** `0.0053 sec`
* **הרצה ותוצאה:**

<img width="1642" height="417" alt="select8" src="https://github.com/user-attachments/assets/4a2f9195-83b2-4a81-a800-fd33c1162ede" />

---

### 1.2 שאילתות עדכון (`UPDATE`)

#### 1. עדכון 1 – סימון חדרי לידה עם אשפוז פעיל כ-`'Occupied'`
* **תיאור השאילתא:** עדכון סטטוס חדרי הלידה ל-`'Occupied'` עבור כל חדר שמשויך אליו כרגע אשפוז בסטטוס `'Active'`, כדי לסנכרן בין טבלת האשפוזים לטבלת החדרים.
* **מצב לפני העדכון:**

<img width="1638" height="442" alt="update1_before" src="https://github.com/user-attachments/assets/a7d22d8d-b2de-495d-bfa9-3921b4676eb6" />

* **הרצת השאילתא:**

![update1_run](screenshots/update1_run.png)

* **מצב אחרי העדכון:**

![update1_after](screenshots/update1_after.png)

---

#### 2. עדכון 2 – סיווג לידות טבעיות ממושכות (מעל 600 דקות)
* **תיאור השאילתא:** עדכון הערות/סיווג אירועי לידה טבעית שמשכם עלה על 600 דקות (`Prolonged Natural Birth`), לצורך מעקב רפואי ממוקד.
* **מצב לפני העדכון:**

<img width="1651" height="370" alt="update2_before" src="https://github.com/user-attachments/assets/ed278a9b-10d6-4aaa-b686-b32a942e8640" />

* **הרצת השאילתא:**

<img width="1661" height="170" alt="update2_run" src="https://github.com/user-attachments/assets/14d4ed8e-64dc-4056-b647-8462cea6a06a" />

* **מצב אחרי העדכון:**

<img width="1645" height="372" alt="update2_after" src="https://github.com/user-attachments/assets/d5b07b0e-7804-4cf4-be49-69a277da3e13" />

---

#### 3. עדכון 3 – סגירת אשפוזים פתוחים ישנים מלפני שנת 2024
* **תיאור השאילתא:** עדכון סטטוס האשפוז ל-`'Discharged'` עבור רשומות אשפוז היסטוריות מלפני שנת 2024 שנותרו פתוחות בטעות בסטטוס `'Active'`.
* **מצב לפני העדכון:**

<img width="1667" height="301" alt="update3_before" src="https://github.com/user-attachments/assets/77203c39-43e3-4423-91e0-e455fba19530" />

* **הרצת השאילתא:**

<img width="1662" height="153" alt="update3_run" src="https://github.com/user-attachments/assets/63f7e540-1786-4389-ac8c-821c54e2f026" />

* **מצב אחרי העדכון:**

<img width="1660" height="300" alt="update3_after" src="https://github.com/user-attachments/assets/55ec991d-6f21-46cc-a7cf-91b9421a8317" />

---

### 1.3 שאילתות מחיקה (`DELETE`)

#### 1. מחיקה 1 – מחיקת אשפוזים מבוטלים ללא אירועי לידה משויכים
* **תיאור השאילתא:** ניקוי רשומות אשפוז בסטטוס `'Cancelled'` שאין להן אף אירוע לידה רשום בטבלת `birth_event`.
* **מצב לפני המחיקה:**

![delete1_before](screenshots/delete1_before.png)

* **הרצת השאילתא:**

![delete1_run](screenshots/delete1_run.png)

* **מצב אחרי המחיקה:**

![delete1_after](screenshots/delete1_after.png)

---

#### 2. מחיקה 2 – מחיקת שיבוצי משמרות ישנים מלפני שנת 2023
* **תיאור השאילתא:** מחיקת רשומות שיבוץ צוות היסטוריות בטבלת `assigned_to` שתאריכן קודם לשנת 2023, לצורך שמירה על גודל טבלה אופטימלי.
* **מצב לפני המחיקה:**

![delete2_before](screenshots/delete2_before.png)

* **הרצת השאילתא:**

![delete2_run](screenshots/delete2_run.png)

* **מצב אחרי המחיקה:**

![delete2_after](screenshots/delete2_after.png)

---

#### 3. מחיקה 3 – מחיקת חדרי תחזוקה לא פעילים ללא היסטוריית אשפוזים
* **תיאור השאילתא:** הסרת חדרים המוגדרים בסטטוס `'Maintenance'` שמעולם לא שויכו לאף אשפוז במערכת.
* **מצב לפני המחיקה:**

![delete3_before](screenshots/delete3_before.png)

* **הרצת השאילתא:**

![delete3_run](screenshots/delete3_run.png)

* **מצב אחרי המחיקה:**

![delete3_after](screenshots/delete3_after.png)

---

## חלק 2: ניהול טרנזקציות (`RollbackCommit.sql`)

1. **הדגמת `ROLLBACK` (ביטול שינויים):**
   * בוצע עדכון של חדר לידה `101` לסטטוס `'Maintenance'` בתוך בלוק טרנזקציה (`START TRANSACTION`), נבדק מצב הטבלה הזמני שהראה את השינוי, ולאחר מכן בוצעה פקודת `ROLLBACK` שהחזירה את מצב בסיס הנתונים לקדמותו:

![rollback_demo](screenshots/rollback_demo.png)

2. **הדגמת `COMMIT` (שמירה קבועה):**
   * בוצע עדכון של חדר לידה `101` לסטטוס `'Available'` בתוך בלוק טרנזקציה, נבדק מצב הטבלה, ולאחר מכן בוצעה פקודת `COMMIT` שקיבעה את השינוי באופן סופי בבסיס הנתונים:

![commit_demo](screenshots/commit_demo.png)

---

## חלק 3: אילוצי שלמות נתונים (`Constraints.sql`)

### מוטיבציה ותועלת להוספת האילוצים
במערכת רפואית לניהול מחלקת יולדות, שגיאות הקלדה (כגון משקל יילוד בלתי אפשרי או כפילות מספרי חדרים באותו אגף) עלולות לשבש דוחות רפואיים ושיבוץ חדרים בזמן אמת. אכיפת האילוצים ברמת בסיס הנתונים (`ALTER TABLE`) מבטיחה שלמות ואמינות נתונים (`Data Integrity`) ללא תלות בממשק המשתמש.

1. **אילוץ `CHECK` (`chk_newborn_birth_weight`) – טווח משקל לידה תקין:**
   * **השינוי שבוצע:** הוספת אילוץ `CHECK` על עמודת `birth_weight` בטבלת `newborn` המגביל את משקל היילוד לטווח קליני תקין שבין `0.30` ק"ג ל-`7.00` ק"ג באמצעות `ALTER TABLE`.
   * **מוטיבציה ותועלת:** מניעת הזנת ערכים שגויים עקב טעות הקלדה (כגון 15 ק"ג או משקל שלילי) שעלולים לעוות ממוצעים וסטטיסטיקות רפואיות.
   * **הוספת האילוץ:**

![constraint1_add](screenshots/constraint1_add.png)

   * **בדיקת הפרה (ניסיון הכנסת `15.00` ק"ג גורם לשגיאה `#3819`):**

![constraint1_error](screenshots/constraint1_error.png)

2. **אילוץ `UNIQUE` (`uq_room_number_wing`) – מניעת כפילות מספרי חדרים באותו אגף:**
   * **השינוי שבוצע:** הוספת אילוץ ייחודיות משולב (`UNIQUE`) על זוג העמודות `(room_number, wing)` בטבלת `delivery_room` באמצעות `ALTER TABLE`.
   * **מוטיבציה ותועלת:** הבטחה שבכל אגף/קומה לא יוגדרו שני חדרי לידה עם אותו מספר (למשל פעמיים חדר `'101'` ב-`'Floor 1 - Wing A'`), כדי למנוע בלבול בשיבוץ יולדות.
   * **הוספת האילוץ:**

![constraint2_add](screenshots/constraint2_add.png)

   * **בדיקת הפרה (ניסיון הכנסת חדר כפול גורם לשגיאה `#1062`):**

![constraint2_error](screenshots/constraint2_error.png)

3. **אילוץ `DEFAULT` (`room_status`) – ערך ברירת מחדל לחדר חדש:**
   * **השינוי שבוצע:** הגדרת ערך ברירת מחדל `'Available'` לעמודת `room_status` בטבלת `delivery_room` באמצעות `ALTER TABLE ... MODIFY`.
   * **מוטיבציה ותועלת:** ייעול תהליך הקמת חדר חדש במערכת ומניעת השארת שדה סטטוס ריק (`NULL`) כאשר לא צוין סטטוס מפורש בעת ההוספה.
   * **הוספת האילוץ:**

![constraint3_add](screenshots/constraint3_add.png)

   * **בדיקת תקינות (הכנסת חדר ללא ציון סטטוס מקבלת אוטומטית `'Available'`):**

![constraint3_test](screenshots/constraint3_test.png)

---

## חלק 4: שיפור ביצועים ואינדוקס (`Index.sql`)

### מוטיבציה ותועלת להוספת האינדקסים
טבלאות הליבה במערכת (`admission`, `birth_event`, `assigned_to`) מכילות עשרות אלפי רשומות היסטוריות ופעילות. ללא אינדקסים מתאימים על עמודות הסינון השכיחות (סטטוס ותאריך), כל פתיחה של מסך האשפוזים הפעילים או הפקת דוח תאריכים מחייבת סריקה מלאה של כל הטבלה (`Full Table Scan`).

**שלושת האינדקסים שנוספו:**
1. `idx_admission_status_date` על טבלת `admission (admission_status, admission_date)` – אינדקס מורכב להאצת שליפת אשפוזים לפי סטטוס וטווח תאריכים.
2. `idx_birth_event_date` על טבלת `birth_event (birth_date)` – אינדקס להאצת סינון ומיון אירועי לידה לפי תאריך.
3. `idx_assigned_to_shift_date` על טבלת `assigned_to (shift_type, assignment_date)` – אינדקס מורכב להאצת דוחות עומס משמרות לפי סוג משמרת ותאריך.

### השוואת תוכנית הרצה וזמני ריצה (`EXPLAIN` על טבלת `admission`):

| מדד ביצועים (`EXPLAIN` / Runtime) | לפני הוספת אינדקס | אחרי הוספת אינדקס | שיפור שהתקבל |
| :--- | :--- | :--- | :--- |
| **סוג גישה (`type`)** | `ALL` (Full Table Scan) | `ref` (Index Lookup) | ביטול סריקת טבלה מלאה |
| **מפתח נבחר (`key`)** | `NULL` | `idx_admission_status_date` | שימוש ישיר באינדקס המורכב |
| **מספר שורות נסרקות (`rows`)** | `19,118` | `4,779` | **הפחתה של 75%** במספר השורות הנסרקות |
| **מידע נוסף (`Extra`)** | `Using where` | `Using index condition` | הפעלת Index Condition Pushdown (ICP) |
| **זמן ריצה (`Execution Time`)** | `0.0340 sec` | `0.0085 sec` | **שיפור מהירות של פי 4** |

* **הסבר התוצאות:** לפני הוספת האינדקס, המנוע נאלץ לעבור על כל `19,118` השורות בטבלת `admission` (`type = ALL`). לאחר הוספת האינדקס המורכב `idx_admission_status_date`, המנוע ניגש ישירות לרשומות הרלוונטיות (`type = ref`), סרק רק `4,779` שורות (חיסכון של 75% בקריאות דיסק/זיכרון), וזמן הריצה התקצר מ-`0.0340` שניות ל-`0.0085` שניות.

* **בדיקת ביצועים לפני הוספת האינדקס:**

![index_before](screenshots/index_before.png)

* **יצירת האינדקסים:**

![index_create](screenshots/index_create.png)

* **בדיקת ביצועים אחרי הוספת האינדקס:**

![index_after](screenshots/index_after.png)

</div>
