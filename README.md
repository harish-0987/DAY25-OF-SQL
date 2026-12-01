# 📘 Day 25 of SQL: Advanced ER & Enhanced ER (EER) Modeling

Welcome to **Day 25 of SQL**! 🚀

Building directly on **Day 24 (Basics of ER Diagrams)**, today's module continues Entity-Relationship (ER) modeling into **real-world architectural patterns** and the **Enhanced Entity-Relationship (EER) Model**, including weak entities, participation constraints, recursive/ternary relationships, and supertype-subtype inheritance.

---

## 📑 Table of Contents
1. [Weak Entities & Identifying Relationships](#1-weak-entities--identifying-relationships)
2. [Participation Constraints (Total vs Partial)](#2-participation-constraints-total-vs-partial)
3. [Degree of Relationships (Unary, Binary & Ternary)](#3-degree-of-relationships-unary-binary--ternary)
4. [Enhanced ER (EER) Model: Specialization & Generalization](#4-enhanced-er-eer-model-specialization--generalization)
5. [Mapping Supertype-Subtype Inheritance to SQL](#5-mapping-supertype-subtype-inheritance-to-sql)
6. [Hands-on Practice Queries (A Few Concise Lines)](#6-hands-on-practice-queries-a-few-concise-lines)
7. [Summary Cheat Sheet](#7-summary-cheat-sheet)

---

## 1. Weak Entities & Identifying Relationships

A **Weak Entity** is an entity that **cannot exist independently** and has **no sufficient primary key of its own**. It depends on a **Strong (Owner) Entity** for its identity and existence.

- **Partial Key (Discriminator)**: An attribute (like `dependent_name`) that distinguishes weak entities belonging to the *same* owner.
- **SQL Implementation**:
  - Uses a **Composite Primary Key**: `(owner_pk, partial_key)`.
  - Enforces existence dependency via `ON DELETE CASCADE`.

```
[ EMPLOYEES ] ═══(has)═══► [[ EMPLOYEE_DEPENDENTS ]]
 (Strong)    (Identifying)        (Weak Entity)
```

```sql
CREATE TABLE employee_dependents (
    emp_id INT NOT NULL,
    dependent_name VARCHAR(50) NOT NULL, -- Partial Key
    relationship VARCHAR(30) NOT NULL,
    PRIMARY KEY (emp_id, dependent_name),
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id) ON DELETE CASCADE
);
```

---

## 2. Participation Constraints (Total vs Partial)

Participation specifies whether an entity's existence **depends** on being related to another entity via a relationship:

| Constraint | ER Notation | Meaning | SQL Translation |
| :--- | :--- | :--- | :--- |
| **Total Participation (Mandatory)** | Double line (`===`) | Every instance of Entity A **must** participate in the relationship. | Foreign Key with **`NOT NULL`** |
| **Partial Participation (Optional)** | Single line (`---`) | An instance of Entity A **may or may not** participate in the relationship. | Foreign Key allowing **`NULL`** |

```sql
CREATE TABLE employees (
    emp_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_name VARCHAR(50) NOT NULL,
    dept_id INT NOT NULL,   -- Total Participation: Every employee MUST have a dept
    manager_id INT NULL     -- Partial Participation: Top executives may have no manager
);
```

---

## 3. Degree of Relationships (Unary, Binary & Ternary)

The **degree** of a relationship is the number of entity types participating in it:

### 1. Unary (Recursive) Relationship — Degree 1
An entity relates to **itself**.
- *Example*: An `Employee` manages other `Employees`.
- *SQL Translation*: Self-referencing Foreign Key (`manager_id` $\to$ `emp_id`).

### 2. Binary Relationship — Degree 2
Two distinct entities relate to each other (the most common form, e.g., `Customers` $\leftrightarrow$ `Orders`).

### 3. Ternary Relationship — Degree 3
Three entities participate simultaneously in a single relationship.
- *Example*: A `Doctor` examines a `Patient` in a specific `Appointment / Room`.
- *SQL Translation*: A central associative table holding Foreign Keys to all participating entities (`doctor_id`, `patient_id`, `room_no`, `appointment_date`).

```
   [ DOCTORS ] ──────┐
                     ▼
              ( APPOINTMENTS ) ◄───── [ ROOM / TIME ]
                     ▲
   [ PATIENTS ] ─────┘
```

---

## 4. Enhanced ER (EER) Model: Specialization & Generalization

The **Enhanced ER (EER)** model extends classic ER diagrams with object-oriented concepts like **inheritance**:

- **Generalization (Bottom-Up)**: Combining shared attributes from similar entities (`Students`, `Instructors`) into a single **Supertype** (`Users`).
- **Specialization (Top-Down)**: Dividing a **Supertype** (`Users`) into distinct **Subtypes** (`Students`, `Instructors`) that carry specialized attributes.

```
                   [ USERS ] (Supertype: user_id, full_name, email)
                       │
                   ( d / o )  <-- Disjoint (d) or Overlapping (o)
               ┌───────┴───────┐
               ▼               ▼
         [ STUDENTS ]   [ INSTRUCTORS ]
        (enrollment_no) (specialization,
           (major)       hourly_rate)
```

### Subtype Constraints:
- **Disjoint (`d`)**: An instance can belong to **at most one** subtype (e.g., either Student OR Instructor).
- **Overlapping (`o`)**: An instance can belong to **multiple** subtypes simultaneously (e.g., a graduate student who is also an instructor).

---

## 5. Mapping Supertype-Subtype Inheritance to SQL

There are three standard ways to map EER hierarchies to relational tables; the cleanest normalized approach is **Class Table Inheritance (Table per Subtype)**:

1. Create one **Supertype table** (`users`) holding the Primary Key (`user_id`) and all shared attributes (`full_name`, `email`).
2. Create one **Subtype table** per subclass (`students`, `instructors`) where `user_id` serves as **BOTH the Primary Key and the Foreign Key** referencing `users(user_id)`.

This guarantees:
- Zero `NULL` wasted columns.
- Strict type-specific constraints and foreign keys.

---

## 6. Hands-on Practice Queries (A Few Concise Lines)

The companion file [day25_advanced_er_models.sql](day25_advanced_er_models.sql) provides complete SQL implementations for:
1. Total vs. Partial Participation (`NOT NULL` vs. `NULL` FKs)
2. Weak Entities (`employee_dependents` with Composite PK + `ON DELETE CASCADE`)
3. Unary Self-Join (`employees` $\leftrightarrow$ `manager_id`)
4. EER Supertype-Subtype hierarchy (`users` $\rightarrow$ `students` & `instructors`)
5. Ternary Relationships (`appointments` linking `doctors` and `patients`)

```sql
-- Querying EER Supertype + Subtypes together:
SELECT 
    u.user_id,
    u.full_name,
    u.user_role,
    s.enrollment_no,
    s.major,
    i.specialization,
    i.hourly_rate
FROM users u
LEFT JOIN students s ON u.user_id = s.user_id
LEFT JOIN instructors i ON u.user_id = i.user_id;
```

---

## 7. Summary Cheat Sheet

```
+------------------------------------------------------------------------------+
| Advanced ER & EER to SQL Translation Matrix                                  |
+------------------------------------------------------------------------------+
| ER / EER Concept          | SQL Implementation Pattern                       |
+------------------------------------------------------------------------------+
| Weak Entity               | Composite PK (owner_id, partial_key) + CASCADE   |
| Total Participation       | FOREIGN KEY column marked NOT NULL               |
| Partial Participation     | FOREIGN KEY column allows NULL                   |
| Unary (Recursive)         | Self-referencing FK (e.g., manager_id -> emp_id) |
| Ternary Relationship      | Associative table referencing all 3 entity PKs   |
| Supertype / Subtypes      | Supertype table + Subtype tables with PK=FK      |
+------------------------------------------------------------------------------+
```

---

⭐ **Stay tuned for Day 26!** Keep practicing and designing clean relational schemas.
