### Integrated Maternal and Child Health Monitoring System
REST API Documentation (FastAPI + SQLModel Backend)
Group Member	Registration Number
LUBEGA SHAWUTHABU	241_21301_7381
AYUGI FAITH	241_22302_7231
NAJJINGO FAIZAH	241_22302_7021

### 1. API Overview & Configuration
•	Backend Stack: Python FastAPI + SQLModel ORM + SQLite (maternal.db)
•	Local Base URL: http://127.0.0.1:8000 (Web/Desktop) | http://10.0.2.2:8000 (Android Emulator)
•	Authentication Scheme: JWT Bearer Token (Authorization: Bearer <access_token>), Algorithm HS256, 120-minute expiry
•	Authorized Roles: mother, health_worker, admin (immutable per user account)
• Session & Validation Rules: Login uses full name; health workers are restricted to one active session at a time; phone numbers are 10 digits starting with 07.
•	Date & Time Standard: ISO 8601 format (YYYY-MM-DD for dates, YYYY-MM-DDTHH:MM:SS for timestamps)


### 2. Complete API Endpoint Summary Table
Method	Endpoint Path	Purpose	Auth	Request Body / Params	Success Response

| GET	|/|	Health check confirming API is live |	No |None	|200 OK: {"message": "..."}|
| POST |	/login	| Authenticate user & issue JWT token	| No	| Form: username (full name), password | 200 OK: Token(access_token, token_type, role, user_id, name)|
| POST | /admin/health-workers | Create a new health worker account (Admin only) | Bearer (Admin) | JSON: HealthWorkerCreate | 201 Created: UserRead JSON|
| GET | /admin/reports/summary | View summarized clinic, vaccination, and appointment counts | Bearer (Admin) | None | 200 OK: Summary report JSON|
| POST | /logout | Clear active session and log out current user | Bearer | None | 200 OK: {"message": "..."}|
| GET	|/me	|Retrieve logged-in user's profile|	Bearer|	None	|200 OK: UserRead JSON|
| GET| /admin/users | List all registered users (Admin only) | Bearer (Admin) | None | 200 OK: list[UserRead]|
| GET |	/admin/users/{user_id}|	Fetch a single user by ID(Admin only)|	Bearer(Admin)|	Path: user_id (int)	|200 OK: UserRead JSON|
| PUT |	/admin/users/{user_id} |Update healthworker/user details or active status (Admin only) |	Bearer(Admin) | Path: user_id (int), JSON: HealthWorkerUpdate |	200 OK: UserRead JSON|
|DELETE | /admin/users/{user_id} | Delete a user account (Admin only) | Bearer (Admin) | Path: user_id (int) | 204 No Content|
|GET|	/mothers	|List mother records (own record for mother; all for health worker) |
200 OK: list[MotherRead] |
|POST | /health-worker/register-mother | Register a mother profile and create her login account | Bearer (Health Worker) | JSON: MotherRegistrationCreate | 201 Created: {"user": UserRead, "mother": Mother}|
|GET	|/mothers/{mother_id}|	Get details of a specific mother	|Bearer|Path: mother_id (int)	|200 OK: MotherRead JSON| 
| PUT	| /mothers / {mother_id} |	Update mother profile (Health Worker), | Bearer (Health Worker), | Path: mother_id (int), |JSON: MotherUpdate |200 OK: MotherRead JSON|
|DELETE	|/mothers/{mother_id}|	Delete mother record (Health Worker), | Bearer (Health Worker),| Path: mother_id (int) |204 No Content|
|GET|	/children	|List all registered children	|Bearer|	None	|200 OK:  list[Child]|
|POST	|/children	|Register a child linked to a mother	|Bearer(Health Worker)	|JSON: ChildCreate	|201 Created: Child JSON|
|GET|	/children/{child_id}	|Get details of a specific child	|Bearer	|Path: child_id (int)	|200 OK: Child JSON|
|PUT|	/children/{child_id}|	Update child record (Health Worker),	|Bearer(Health Worker)| Path: child_id (int),|JSON: ChildUpdate |200 OK: Child JSON|
|DELETE|	/children/{child_id}|	Delete child record (Health Worker), |Bearer (Health Worker),| Path: child_id (int) |204 No Content|
|GET|	/visits	|List all antenatal/clinical visits	|Bearer|	None|	200 OK:  list[Visit]|
|POST	/visits	Record a new clinical/ANC visit|	Bearer(Health Worker)	|JSON: VisitCreate	|201 Created: Visit JSON|
|GET|/visits/{item_id}|	Get a single visit record|	Bearer|	Path: item_id (int)|	200 OK: Visit JSON|
|PUT	|/visits/{item_id}|	Update a visit record (owner only)	|Bearer | JSON: VisitCreate|	200 OK: Visit JSON |
|DELETE|	/visits/{item_id}	|Delete a visit record (owner only)	|Bearer	|Path: item_id (int)	|204 No Content|
|GET|	/vaccinations|	List all child vaccination records	|Bearer	|None	|200 OK: list[Vaccination]|
|POST	|/vaccinations	|Record a child vaccination/schedule|	Bearer|	JSON: VaccinationCreate	|201 Created: Vaccination JSON|
|GET	|/vaccinations/{item_id}	|Get a specific vaccination record	|Bearer|	Path: item_id (int)|	200 OK: Vaccination JSON|
|PUT|	/vaccinations/{item_id}|Update vaccination status/dates|	Bearer|JSON: VaccinationCreate	|200 OK: Vaccination JSON|
|DELETE|	/vaccinations/{item_id}|	Delete vaccination record|	Bearer	|Path: item_id (int)	|204 No Content|
|GET	|/appointments|List all scheduled appointments	|Bearer|	None|	200 OK: list[Appointment]|
|POST	|/appointments|	Schedule a new appointment	|Bearer	|JSON: AppointmentCreate	|201 Created: Appointment JSON|
|GET	|/appointments/{item_id}	|Get a single appointment|	Bearer|	Path: item_id (int)|	200 OK: Appointment JSON|
|PUT|	/appointments/{item_id}	|Update appointment date/status|	Bearer|	JSON: AppointmentCreate	|200 OK: Appointment JSON|
|DELETE	/appointments/{item_id}	Cancel/delete appointment	|Bearer|	Path: item_id (int)	|204 No Content|
|GET|	/reminders	|List all SMS/app reminders|	Bearer|	None|	200 OK:  list[Reminder]|
|POST	/reminders	|Create a new reminder message	|Bearer	|JSON: ReminderCreate|	201 Created: Reminder JSON|
|GET|	/reminders/{item_id}	|Get a specific reminder|	Bearer|	Path: item_id (int)	|200 OK: Reminder JSON|
|PUT|	/reminders/{item_id}|	Update reminder content/sent flag|	Bearer|	JSON: ReminderCreate	|200 OK: Reminder JSON|
|DELETE|	/reminders/{item_id}	|Delete a reminder|	Bearer	|Path: item_id (int)	|204 No Content|

### 3. Detailed Endpoint Specifications & JSON Payloads

## 3.1 POST /admin/health-workers & POST /health-worker/register-mother
* 'POST /admin/health-workers' (Admin only) creates a 'health_worker' account, requiring two full names, a staff email with no full stop ('.') and at least one special character ('_', '-', '+', '#', etc.), a 10-digit '07...' phone number, and a unique staff_id.
* 'POST /health-worker/register-mother' (Health Worker only) creates both the mother's login account ('role="mother"') and her Mother profile, validating '@gmail.com' email (or auto-generating one), 10-digit '07...' phone, mother dob (age 14–55), and 'due_date'.

// POST /admin/health-workers (HealthWorkerCreate)
{
  "name": "David Kato",
  "email": "david_kato@clinic",
  "phone": "0701112233",
  "staff_id": "HW-104",
  "facility": "Nabbingo Health Centre",
  "responsibilities": "Antenatal care and child immunization",
  "password": "password123"
}

// POST /health-worker/register-mother (MotherRegistrationCreate)
{
  "name": "Mary Namukasa",
  "email": "mary.namukasa@gmail.com",
  "phone": "0700000003",
  "password": "password123",
  "dob": "1995-03-12",
  "village": "Nabbingo, Wakiso",
  "due_date": "2027-01-20"
}

## 3.2 POST /login — Authenticate User
Accepts OAuth2 form data (application/x-www-form-urlencoded) where 'username' is the user's full name. Verifies the password against the bcrypt hash, checks is_active, enforces a single active session for health_worker accounts, and returns a JWT Bearer token.
// Form Data (application/x-www-form-urlencoded)
username=Sarah Namukasa&password=password123

// Response 200 OK (Token)
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "token_type": "bearer",
  "role": "mother",
  "user_id": 1,
  "name": "Sarah Namukasa"
}

## 3.3 GET /me — Current Authenticated User
Requires header: Authorization: Bearer <access_token>. Returns 200 OK with UserRead JSON or 401 Unauthorized.

## 3.4 Domain Request Body Schemas (/children, /visits, /vaccinations, /appointments, /reminders)
All protected endpoints require a Bearer token. POST automatically records owner_id = current_user.id, and role guards enforce access permissions (403 Forbidden if unauthorized).

// POST /children (ChildCreate)
{
  "mother_id": 1,
  "name": "Baby Joy",
  "dob": "2026-07-25",
  "sex": "Female",
  "birth_weight": 3.2
}

// POST /visits (VisitCreate)
{
  "mother_id": 1,
  "child_id": 1,
  "visit_date": "2026-11-22",
  "weight": 62.5,
  "height_cm": 164.0,
  "bp": "118/76",
  "notes": "Routine antenatal check; vitals within normal range"
}

// POST /vaccinations (VaccinationCreate)
{
  "child_id": 1,
  "vaccine": "Pentavalent (Dose 1)",
  "date_due": "2026-12-10",
  "date_given": null,
  "status": "Pending"
}

// POST /appointments (AppointmentCreate)
{
  "mother_id": 1,
  "appt_date": "2026-12-01",
  "type": "Antenatal",
  "status": "Pending",
  "send_sms_reminder": true
}

// POST /reminders (ReminderCreate)
{
  "user_id": 1,
  "message": "Reminder: Antenatal visit scheduled for 2026-12-01 at Nabbingo Clinic.",
  "send_date": "2026-11-30",
  "sent": false
}

## 4. Standard HTTP Status Codes
Status Code	Meaning	When Returned
|200 OK|	Success	Successful GET, PUT, or POST /login request|
|201 Created |	Resource Created |	Successful creation of a health worker, mother account, child, visit, vaccination, appointment, or reminder|
|204 No Content|	Deleted	Successful DELETE request|
|400 Bad Request	| Invalid Action / Validation Error | Invalid input format or attempting to deactivate/delete own admin account|
|401 Unauthorized|	Authentication Failed	Invalid credentials or missing/expired JWT Bearer token|
|403 Forbidden|	Permission Denied	Attempting to PUT/DELETE a record owned by another user|
|404 Not Found|	Missing Record	Requested item_id or user_id does not exist in maternal.db|
|409 Conflict | Duplicate / Session Conflict | Duplicate name, phone, email, staff ID, or child record; or health worker already logged in|
