# Integrated Maternal and Child Health Monitoring System

A system that brings maternal and child health records into one database so health workers can monitor mothers and children, track visits and immunizations, and catch risks early.

---

## Problem It Addresses

In many developing regions, maternal and child healthcare relies heavily on fragmented, paper-based health cards. This manual approach leads to critical data gaps going unnoticed by both busy health workers and mothers—resulting in missed checkups, delayed monitoring, and missed vaccines.

---

## Main Objectives

- Register mothers, children, and health workers
- Record antenatal and postnatal visits
- Track child immunizations and growth (weight, height)
- Send reminders for upcoming and missed appointments
- Flag high-risk cases (e.g., high blood pressure, underweight child)
- Generate reports for health facilities

---

## Project Overview

The **Integrated Maternal and Child Health Monitoring System** bridges clinic staff and mothers through a centralized database, a role-based REST API, and a cross-platform mobile interface:

- **Role-Based Access Control:** Separate workflows and permissions for **Administrators** (staff account management and summarized clinic analytics), **Health Workers** (patient registration, antenatal visits, child growth logging, vaccinations, and overdue alerts), and **Mothers** (personal profile, child records, vaccination status, and upcoming appointment reminders).
- **Antenatal & Child Growth Tracking:** Records maternal vitals (weight, blood pressure, due dates) alongside child birth weight, periodic weight/height measurements, and clinical notes.
- **Immunization & Appointment Management:** Tracks due and given vaccines alongside upcoming clinic appointments, flagging overdue vaccinations and missed visits for health worker follow-up.
- **Automated Reminders:** Supports scheduled SMS and in-app reminders to reduce missed antenatal and immunization visits.

---

## Group Members

| Name | Role |
| :--- | :--- |
| **Lubega Shawuthabu** | Backend / Repository Maintainer |
| **Ayugi Faith** | Frontend / UI Development |
| **Najjingo Faizah** | Systems Analysis & Documentation |

---

## System Architecture & Tech Stack

- **Mobile Frontend:** Flutter (Dart)
- **Backend API:** FastAPI (Python), SQLModel / SQLAlchemy, JWT Authentication (`PyJWT` + `bcrypt`)
- **Database:** SQLite (`maternal.db`) / Relational Schema (`users`, `mothers`, `children`, `visits`, `vaccinations`, `appointments`, `reminders`)
- **UI/UX Prototyping:** Adobe XD

---

## Screenshots

> *Ensure your exported screen images are saved inside the `screenshots/` folder and match the filenames below.*

### 1. Onboarding & Role-Based Sign-In
| Get Started | Sign-In Screen |
| :---: | :---: |
| ![Get Started Screen](screenshots/get_started.png) | ![Login Screen](screenshots/login.png) |

### 2. Dashboards & Patient Records
| Health Worker Dashboard | Mother Profile & Child Records |
| :---: | :---: |
| ![Health Worker Dashboard](screenshots/health_worker_dashboard.png) | ![Mother & Child Records](screenshots/mother_child_records.png) |

### 3. Vaccinations, Appointments & Admin Reports
| Immunization & Growth Tracking | Admin Summary Report |
| :---: | :---: |
| ![Vaccinations & Visits](screenshots/vaccinations_visits.png) | ![Admin Summary](screenshots/admin_summary.png) |

---

## Project Structure

```text
maternal_child_health_app/
├── backend/                 # FastAPI application, models, auth & endpoints
│   ├── main.py
│   └── requirements.txt
├── frontend/                # Flutter mobile application source code
│   └── lib/
├── docs/                    # ERD, data dictionary, API docs & UI wireframes
│   └── ERD.png
├── screenshots/             # App screenshots referenced in this README
└── README.md

## Run the backend API(FastAPI)
cd backend
pip install fastapi uvicorn sqlmodel pyjwt bcrypt python-multipart
uvicorn main:app --host 0.0.0.0 --port 8000 --reload

## Run the MobileApp(Flutter) 
cd backend
pip install fastapi uvicorn sqlmodel pyjwt bcrypt python-multipart
uvicorn main:app --host 0.0.0.0 --port 8000 --reload

## Build a Shareable Android APK for Device Testing
flutter build apk --release
