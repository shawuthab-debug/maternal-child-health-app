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

- **Mobile Frontend:** Flutter (Dart, Material 3), local demo seeding (`seedDemoData()`), custom background/theme wrapper (`AppBackground`), starting at `WelcomeScreen`
- **Backend API:** FastAPI (Python), SQLModel / SQLAlchemy, JWT Authentication(`HS256`), `bcrypt`, `email-validator`, `CORSMiddleware`
- **Database:** SQLite (`maternal.db`)  by default, configurable via `MCH_DATABASE_URL`) with automatic column migrations for mother/parent details and session expiry / Relational Schema (`users`, `mothers`, `children`, `visits`, `vaccinations`, `appointments`, `reminders`)
- **UI/UX Prototyping:** Handdrawn wireframes and screens specifications (`docs/screens/screens.pdf`)
---

### 1. Screenshots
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
├── app/                                 # Flutter mobile application
│   └── lib/
│       ├── models/                      # Data models
│       │   ├── app_user.dart
│       │   ├── appointment.dart
│       │   ├── child.dart
│       │   ├── growth_record.dart
│       │   ├── immunization.dart
│       │   ├── mother_profile.dart
│       │   └── visit.dart
│       ├── screens/                     # Application UI screens
│       │   ├── admin_home.dart
│       │   ├── anc_visit_screen.dart
│       │   ├── child_detailed_screen.dart
│       │   ├── record_view.dart
│       │   ├── welcome_screen.dart
│       │   └── ...                      # Additional role & clinical feature screens
│       ├── services/                    # API client, formatting, seeding & local storage
│       │   ├── api_service.dart
│       │   ├── formatters.dart
│       │   ├── seed_data.dart
│       │   └── storage.dart
│       ├── widgets/                     # Reusable UI & validation widgets
│       │   ├── app_background.dart
│       │   ├── form_widgets.dart
│       │   ├── growth_chart.dart
│       │   ├── helpers.dart
│       │   ├── staff_validation.dart
│       │   ├── start_card.dart
│       │   └── user_validators.dart
│       └── main.dart                    # Application entry point
├── backend/                             # FastAPI backend & database setup
│   ├── .gitignore
│   ├── README.md
│   ├── database.sql
│   ├── main.py
│   ├── requirements.txt
│   └── seed.py
├── docs/                                # System documentation, schemas & UI screens
│   ├── databases/
│   │   ├── data_dictionary.pdf
│   │   └── tables.txt
│   ├── screens/
│   │   └── screens.pdf
│   ├── api_documentation.md
│   ├── erd.png
│   ├── final_documentation_design
│   └── group_work_project_idea.md
└── README.md                            # Top-level project overview & setup guide

## Run the backend API(FastAPI)
cd backend
pip install fastapi uvicorn sqlmodel pyjwt bcrypt python-multipart
uvicorn main:app --host 0.0.0.0 --port 8000 --reload

## Run the MobileApp(Flutter) 
cd app
flutter pub get 
flutter run

## Build a Shareable Android APK for Device Testing
cd app 
flutter build apk --release
