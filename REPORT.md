# Smart Clinic Application — Full Report

## Table of Contents
1. [Project Overview](#1-project-overview)
2. [System Architecture](#2-system-architecture)
3. [Database Design](#3-database-design)
4. [Backend API Design](#4-backend-api-design)
5. [Flutter Application Design](#5-flutter-application-design)
6. [Feature Implementation Details](#6-feature-implementation-details)
7. [Validation and Error Handling](#7-validation-and-error-handling)
8. [User Interface Design](#8-user-interface-design)
9. [Technical Decisions](#9-technical-decisions)
10. [Testing and Quality Assurance](#10-testing-and-quality-assurance)

---

## 1. Project Overview

### 1.1 Objective
The Smart Clinic application is a full-stack mobile/web application that allows patients to book appointments with doctors and allows doctors to manage their appointments and write medical prescriptions. The system is built using Flutter for the frontend and NodeJS + MySQL for the backend.

### 1.2 Technology Stack

| Layer | Technology | Purpose |
|-------|-----------|---------|
| Frontend | Flutter (Dart) | Cross-platform UI (Web, Android, iOS) |
| State Management | Provider | Reactive state management pattern |
| Backend | NodeJS + Express.js | RESTful API server |
| Database | MySQL (via XAMPP) | Relational data storage |
| Authentication | JWT (JSON Web Tokens) | Stateless session management |
| Password Security | bcryptjs | Password hashing with salt |
| Local Storage | shared_preferences | Auth session persistence |

### 1.3 Project Statistics

| Metric | Value |
|--------|-------|
| Total Lines of Code | ~4,065 (Flutter: 3,640 + Backend: 425) |
| Dart Files | 27 |
| Backend JS Files | 8 |
| Database Tables | 4 |
| API Endpoints | 9 |
| Flutter Screens | 10 |
| Git Commits | 13 |

---

## 2. System Architecture

### 2.1 High-Level Architecture

```
┌─────────────────────────────────────────────────┐
│                  Flutter Client                  │
│  ┌───────────┐  ┌──────────┐  ┌──────────────┐ │
│  │   Auth     │  │ Patient  │  │   Doctor     │ │
│  │  Screens   │  │Dashboard │  │  Dashboard   │ │
│  └─────┬─────┘  └────┬─────┘  └──────┬───────┘ │
│        │              │               │          │
│  ┌─────┴──────────────┴───────────────┴──────┐  │
│  │           ApiService (HTTP Client)         │  │
│  │           + AuthProvider (State)           │  │
│  └─────────────────────┬─────────────────────┘  │
└────────────────────────┼────────────────────────┘
                         │ HTTP/JSON
                         ▼
┌─────────────────────────────────────────────────┐
│              NodeJS Express Server              │
│  ┌──────────┐ ┌──────────┐ ┌────────────────┐  │
│  │ Auth     │ │ Doctors  │ │ Appointments   │  │
│  │ Routes   │ │ Routes   │ │ Routes         │  │
│  └────┬─────┘ └────┬─────┘ └───────┬────────┘  │
│       │             │               │            │
│  ┌────┴─────────────┴───────────────┴────────┐  │
│  │           MySQL Connection Pool            │  │
│  └─────────────────────┬─────────────────────┘  │
└────────────────────────┼────────────────────────┘
                         │ SQL
                         ▼
┌─────────────────────────────────────────────────┐
│                    MySQL Database                │
│  ┌──────────┐ ┌──────┐ ┌─────────┐ ┌────────┐  │
│  │  users   │ │doctors│ │apptmnts │ │special.│  │
│  └──────────┘ └──────┘ └─────────┘ └────────┘  │
└─────────────────────────────────────────────────┘
```

### 2.2 Data Flow

1. **Authentication Flow:**
   - User enters credentials → Flutter sends POST to `/api/auth/login`
   - Backend validates credentials against bcrypt hash in MySQL
   - Backend generates JWT token and returns it with user data
   - Flutter stores token + user in Provider state and SharedPreferences
   - All subsequent API calls include `Authorization: Bearer <token>` header

2. **Appointment Booking Flow:**
   - Patient selects doctor, date, and time slot
   - Flutter sends POST to `/api/appointments` with patient_id, doctor_id, datetime
   - Backend checks for double-booking conflicts (same doctor + same datetime)
   - If no conflict, appointment is created with `pending` status
   - Patient sees success toast; appointment appears in their list

3. **Appointment Status Flow:**
   ```
   Pending → Doctor Accepts → Confirmed → Doctor Completes → Completed
   Pending → Doctor Declines → Cancelled
   Confirmed → Doctor Cancels → Cancelled
   ```

4. **Prescription Flow:**
   - Doctor can optionally write notes during accept (confirmed stage)
   - Doctor writes/edits prescription during complete (completed stage)
   - Prescription is stored in `doctor_notes` column
   - Patient sees prescription in appointment detail after completion

---

## 3. Database Design

### 3.1 Entity-Relationship Diagram

```
┌──────────────────┐       ┌──────────────────┐
│    specialties    │       │      users        │
├──────────────────┤       ├──────────────────┤
│ id (PK, AUTO)    │◄──┐   │ id (PK, AUTO)    │◄──┐
│ name             │   │   │ full_name        │   │
│ icon_name        │   │   │ mail (UNIQUE)    │   │
└──────────────────┘   │   │ password (HASH)  │   │
                       │   │ role (ENUM)      │   │
                       │   └──────────────────┘   │
                       │                          │
                       │   ┌──────────────────┐   │
                       │   │     doctors       │   │
                       │   ├──────────────────┤   │
                       ├───│ specialty_id(FK) │   │
                       │   │ id (PK, AUTO)    │   │
                       │   │ user_id (FK) ────┼───┘
                       │   │ consultation_fee │   │
                       │   └──────────────────┘   │
                       │                          │
                       │   ┌──────────────────┐   │
                       │   │   appointments    │   │
                       │   ├──────────────────┤   │
                       │   │ id (PK, AUTO)    │   │
                       │   │ patient_id (FK) ─┼───┘
                       │   │ doctor_id (FK) ──┼──→ doctors.id
                       │   │ appointment_date │   │
                       │   │ status (ENUM)    │   │
                       │   │ doctor_notes     │   │
                       │   └──────────────────┘   │
```

### 3.2 Table Definitions

#### Table: `specialties`
Stores medical specialties with display icons.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | INT | PRIMARY KEY, AUTO_INCREMENT | Unique specialty ID |
| `name` | VARCHAR(100) | NOT NULL | Specialty name (e.g., "Cardiology") |
| `icon_name` | VARCHAR(50) | | Material icon name for Flutter display |

**Sample Data:**
| id | name | icon_name |
|----|------|-----------|
| 1 | Cardiology | favorite_rounded |
| 2 | Dermatology | face_rounded |
| 3 | General Practice | medical_services_rounded |
| 4 | Neurology | psychology_rounded |
| 5 | Orthopedics | accessibility_new_rounded |
| 6 | Pediatrics | child_care_rounded |

#### Table: `users`
Dual-purpose table storing both doctors and patients.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | INT | PRIMARY KEY, AUTO_INCREMENT | Unique user ID |
| `full_name` | VARCHAR(150) | NOT NULL | Full display name |
| `mail` | VARCHAR(150) | UNIQUE, NOT NULL | Email (login credential) |
| `password` | VARCHAR(255) | NOT NULL | bcrypt hash (60 chars) |
| `role` | ENUM('doctor','patient') | NOT NULL | Account type |

#### Table: `doctors`
Extends the `users` table for doctor-specific data.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | INT | PRIMARY KEY, AUTO_INCREMENT | Doctor profile ID |
| `user_id` | INT | UNIQUE, FK→users(id) CASCADE | Link to user account |
| `specialty_id` | INT | FK→specialties(id) CASCADE | Medical specialty |
| `consultation_fee` | DECIMAL(10,2) | NOT NULL | Fee in USD |

**Note:** The `doctors.id` (e.g., 9) is different from `users.id` (e.g., 12). The appointments table references `doctors.id`, not `users.id`.

#### Table: `appointments`
Core business table linking patients to doctors.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | INT | PRIMARY KEY, AUTO_INCREMENT | Appointment ID |
| `patient_id` | INT | FK→users(id) CASCADE | Patient user |
| `doctor_id` | INT | FK→doctors(id) CASCADE | Doctor profile |
| `appointment_date` | DATETIME | NOT NULL | Scheduled date+time (UTC) |
| `status` | ENUM | NOT NULL, DEFAULT 'pending' | Appointment status |
| `doctor_notes` | TEXT | | Medical prescription/notes |

**Status Values:** `pending`, `confirmed`, `completed`, `cancelled`

### 3.3 Seed Data
The database is seeded with:
- 6 medical specialties (with icons)
- 10 users (3 patients + 8 doctors, including 1 newly registered)
- 8 doctor profiles (linked to doctor users via `doctors.user_id`)
- 10 sample appointments across various statuses

---

## 4. Backend API Design

### 4.1 Server Configuration
- **Framework:** Express.js with JSON body parsing
- **Database:** MySQL connection pool (10 connections) via `mysql2/promise`
- **CORS:** Enabled for all origins (development)
- **Environment:** `.env` file for database credentials and JWT secret
- **Port:** 3000 (configurable via `PORT` env variable)

### 4.2 API Endpoints

#### Health Check
| Method | Path | Auth | Description |
|--------|------|------|-------------|
| GET | `/api/health` | No | Server health check |

#### Authentication
| Method | Path | Auth | Description |
|--------|------|------|-------------|
| POST | `/api/auth/register` | No | Create new user account |
| POST | `/api/auth/login` | No | Authenticate and receive JWT |
| GET | `/api/auth/users/:id` | Yes | Get user profile by ID |

**Register Request:**
```json
{
  "full_name": "John Doe",
  "mail": "john@email.com",
  "password": "123456",
  "role": "patient"
}
```

**Register Response (201):**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "user": {
    "id": 13,
    "full_name": "John Doe",
    "mail": "john@email.com",
    "role": "patient"
  }
}
```

**Login Response (200):**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "user": {
    "id": 1,
    "full_name": "Dr. Ahmed Hassan",
    "mail": "ahmed@clinic.com",
    "role": "doctor",
    "doctor_id": 1
  }
}
```

**Note:** For doctor logins, the response includes `doctor_id` (the `doctors.id` primary key, not `users.id`).

#### Specialties
| Method | Path | Auth | Description |
|--------|------|------|-------------|
| GET | `/api/specialties` | No | List all specialties |

#### Doctors
| Method | Path | Auth | Description |
|--------|------|------|-------------|
| GET | `/api/doctors` | No | List all doctors (optional `?specialty_id=X`) |
| GET | `/api/doctors/:id` | No | Get single doctor with specialty |

**Doctor Response includes:** `id`, `user_id`, `full_name`, `mail`, `specialty_name`, `specialty_icon`, `consultation_fee`

#### Appointments
| Method | Path | Auth | Description |
|--------|------|------|-------------|
| GET | `/api/appointments` | Yes | List (filter: `?patient_id=X`, `?doctor_id=Y`) |
| POST | `/api/appointments` | Yes | Create new appointment |
| PUT | `/api/appointments/:id` | Yes | Update status + optional notes |

**Create Request:**
```json
{
  "patient_id": 9,
  "doctor_id": 1,
  "appointment_date": "2026-07-15T09:00:00.000Z"
}
```

**Double-Booking Prevention:**
The POST endpoint checks for existing non-cancelled appointments at the same `doctor_id` + `appointment_date` before inserting. Returns HTTP 409 if conflict exists.

**Update Request:**
```json
{
  "status": "completed",
  "doctor_notes": "Take Amoxicillin 500mg twice daily for 7 days"
}
```

### 4.3 Authentication Middleware
JWT tokens are verified using the `auth.js` middleware. The token payload contains `{ id, role, mail }` and expires after 7 days.

### 4.4 Error Handling
All endpoints follow a consistent error response format:
```json
{
  "message": "Human-readable error description"
}
```

| Status Code | Meaning |
|-------------|---------|
| 400 | Bad request (missing/invalid fields) |
| 401 | Invalid credentials |
| 404 | Resource not found |
| 409 | Conflict (e.g., double-booking) |
| 500 | Server error |

---

## 5. Flutter Application Design

### 5.1 Architecture Pattern
The application follows a **feature-based architecture** with shared `core/` utilities:

```
lib/
├── main.dart                          # App entry + AuthGate
├── core/                              # Shared components
│   ├── constants/                     # Colors, API URLs, icon mappings
│   ├── network/                       # HTTP client (ApiService)
│   └── widgets/                       # Reusable UI components
└── features/                          # Feature modules
    ├── auth/                          # Authentication feature
    │   ├── data/models/               # UserModel
    │   ├── data/providers/            # AuthProvider (state)
    │   ├── presentation/              # Login/Register screens
    │   └── services/                  # AuthService (API calls)
    └── clinic/                        # Clinic feature
        ├── data/models/               # DoctorModel, AppointmentModel
        ├── presentation/
        │   ├── main_shell.dart         # Navigation router
        │   ├── doctor/                 # Doctor screens
        │   └── patient/                # Patient screens
        └── services/                   # DoctorService, AppointmentService
```

### 5.2 State Management
**Provider pattern** is used for global auth state:

- `AuthProvider` (ChangeNotifier) manages:
  - `_token` — JWT authentication token
  - `_user` — Current user data (UserModel)
  - `_loading` — Global loading state
  - `_error` — Last error message
  - `_initialized` — Whether session has been restored

- Created at app root: `ChangeNotifierProvider(create: (_) => AuthProvider()..restoreSession())`
- Accessed in screens: `context.read<AuthProvider>()` (write) / `context.watch<AuthProvider>()` (read)

### 5.3 Session Persistence
Auth state is persisted using `shared_preferences`:
- On login/register: token and user JSON are saved to disk
- On app startup: `AuthProvider.restoreSession()` reads from disk
- `AuthGate` widget shows loading spinner until initialization completes, then routes to either `MainShell` (if logged in) or `LoginScreen`
- On logout: stored keys are removed from disk

### 5.4 Navigation
- **Root:** `AuthGate` checks session state → routes to `LoginScreen` or `MainShell`
- **Patient:** `PatientDashboard` with `WavyBottomNavBar` (2 tabs: Doctors, Appointments) + sub-pages
- **Doctor:** `DoctorDashboard` with list view (Today's + Upcoming sections)
- **Logout:** Clears session → navigates to `LoginScreen`

### 5.5 Key Screens

| Screen | Functionality |
|--------|--------------|
| `LoginScreen` | Email/password login with real-time validation |
| `RegisterScreen` | Role toggle (Patient/Doctor), doctor wizard (specialty + fee) |
| `DoctorsListScreen` | Browse all doctors with specialty icons and fees |
| `BookAppointmentScreen` | 30-day date picker + morning/afternoon time slots |
| `MyAppointmentsScreen` | Tab view (Upcoming / Past) with status chips |
| `PatientAppointmentDetailScreen` | View details + prescription for completed appointments |
| `DoctorDashboard` | Today's + Upcoming appointments with patient names |
| `AppointmentDetailScreen` | Accept/Decline/Complete + prescription management |

---

## 6. Feature Implementation Details

### 6.1 Authentication System

**Registration:**
- Role selection via segmented toggle (Patient / Doctor)
- Patient: Name, email, password, confirm password
- Doctor: All patient fields + specialty dropdown (fetched from API) + consultation fee
- Backend creates user record → if doctor, also creates doctor profile → returns JWT

**Login:**
- Email and password fields
- Backend validates credentials → returns JWT with user data
- Backend includes `doctor_id` for doctor users (needed for appointment queries)

**Session:**
- JWT stored in SharedPreferences
- Auto-restored on app startup
- Token included in all authenticated API requests

### 6.2 Patient Features

**Browse Doctors:**
- Fetches all doctors from API with specialty names and icons
- Each doctor card shows: name, specialty, consultation fee, specialty icon
- Specialty icons are data-driven from MySQL (`icon_name` column)

**Book Appointment:**
- Horizontal 30-day scrollable date picker (or calendar dialog)
- Time slot grid: Morning (9:00 AM - 11:30 AM) and Afternoon (1:00 PM - 5:00 PM) in 30-min increments
- Summary card shows selected date, time, and fee
- Confirmation dialog before submitting
- Backend validates: doctor exists + no double-booking conflict

**View Appointments:**
- Two tabs: Upcoming and Past
- Upcoming: future appointments that are not cancelled
- Past: completed, cancelled, or past-date appointments
- Each tile shows: doctor name, date, time, status chip
- Tapping opens detail screen with full info and prescription (if completed)

### 6.3 Doctor Features

**Dashboard:**
- Header with doctor name and stat badges (Pending / Confirmed / Completed counts)
- "Today's Appointments" section filtered by current date
- "Upcoming" section for future non-today appointments
- Each tile shows: patient name (fetched via API), date, time, status

**Manage Appointments:**
- Tapping an appointment opens the detail screen
- **Pending:** Accept or Decline buttons
  - Accept dialog: optional prescription field → sets status to `confirmed`
  - Decline dialog: confirmation only → sets status to `cancelled`
- **Confirmed:** "Mark as Completed" button
  - Complete dialog: prescription/notes field (pre-filled with existing notes) → sets status to `completed`
- **Completed/Cancelled:** Done banner + prescription display with Edit button

**Prescription Management:**
- Write prescription during accept (optional)
- Write/edit prescription during complete
- Edit prescription after completion via dedicated dialog
- All prescription updates sent to API and persisted in MySQL

### 6.4 Appointment Status Workflow

```
                    ┌─────────────┐
                    │   PENDING   │
                    └──────┬──────┘
                           │
              ┌────────────┼────────────┐
              ▼                         ▼
      ┌──────────────┐         ┌──────────────┐
      │  CONFIRMED   │         │  CANCELLED   │
      │ (+ notes)    │         └──────────────┘
      └──────┬───────┘
             │
     ┌───────┼───────┐
     ▼               ▼
┌──────────┐   ┌──────────────┐
│COMPLETED │   │  CANCELLED   │
│(+ notes) │   └──────────────┘
└──────────┘
```

---

## 7. Validation and Error Handling

### 7.1 Form Validation

| Screen | Field | Rule | Trigger |
|--------|-------|------|---------|
| Login | Email | Required + regex pattern | On typing (`onUserInteraction`) |
| Login | Password | Required + min 6 chars | On typing |
| Register | Full Name | Required + min 2 chars | On typing |
| Register | Email | Required + regex pattern | On typing |
| Register | Password | Required + min 6 chars | On typing |
| Register | Confirm Password | Must match password | On typing |
| Register | Fee (doctor) | Required + positive number | On typing |
| Register | Specialty (doctor) | Required for doctor role | On submit |

### 7.2 Confirmation Dialogs

Every destructive action requires user confirmation:
- **Book Appointment:** Full summary dialog (doctor, specialty, date, time, fee)
- **Accept Appointment:** Confirmation + optional prescription input
- **Decline Appointment:** "This action cannot be undone" warning
- **Complete Examination:** Prescription input dialog
- **Edit Prescription:** Pre-filled dialog with existing notes

### 7.3 API Error Handling

- All API calls wrapped in try/catch blocks
- Backend returns structured error messages with appropriate HTTP status codes
- Frontend shows SnackBar notifications:
  - **Success:** Green background with descriptive message
  - **Error:** Red background with parsed error message
- Loading states prevent double-submission (buttons disabled during API calls)
- Infinite spinner prevention: all data fetch calls have error handlers that set `_loading = false`

### 7.4 Double-Booking Prevention

Backend validates at the database level:
```sql
SELECT id FROM appointments
WHERE doctor_id = ? AND appointment_date = ? AND status != 'cancelled'
```
If a conflict exists, returns HTTP 409: "This time slot is already booked. Please choose a different time."

---

## 8. User Interface Design

### 8.1 Design System

**Color Palette (`AppColors`):**
| Name | Usage |
|------|-------|
| `primaryBlue` (#3B82F6) | Primary buttons, headers, links |
| `accent` (#10B981) | Success states, completed badges |
| `error` (#EF4444) | Error states, cancelled badges |
| `background` (#F5F7FA) | Screen background |
| `textMain` (#1F2937) | Primary text |
| `textGrey` (#9CA3AF) | Secondary text, hints |
| `border` (#E5E7EB) | Input borders, dividers |

**Gradients:**
- Primary gradient: `Color(0xFF3B82F6)` → `Color(0xFF2563EB)` (blue)
- Used in all screen headers and doctor profile cards

### 8.2 UI Components

| Component | Description |
|-----------|-------------|
| `CustomTextField` | Themed text field with label, prefix icon, validation |
| `StatusChip` | Color-coded badge (Pending=yellow, Confirmed=blue, Completed=green, Cancelled=red) |
| `DoctorCard` | Doctor info card with specialty icon, name, fee |
| `AppointmentTile` | Appointment row with date, time, status |
| `WavyBottomNavBar` | Custom bottom nav with wave clipper effect |

### 8.3 Design Principles
- **Gradient headers** on every screen for visual consistency
- **Rounded corners** (16-32px) on all cards, buttons, and inputs
- **Box shadows** for depth and hierarchy
- **Consistent spacing** (16-24px padding, 8-12px between elements)
- **Animated transitions** on interactive elements (date/time selection)
- **Loading spinners** for all async operations

---

## 9. Technical Decisions

### 9.1 Why NodeJS + MySQL?
The assignment specifies a relational database (MySQL) with 4 interconnected tables. NodeJS with Express was chosen for:
- Simple REST API setup
- `mysql2` async driver for connection pooling
- `bcryptjs` for password hashing (pure JavaScript, no native compilation issues)
- `jsonwebtoken` for stateless JWT authentication

### 9.2 Why Provider over Riverpod/Bloc?
Provider was chosen for:
- Officially recommended by Flutter team
- Simple setup for medium-complexity apps
- Clean separation of concerns (ChangeNotifier + Consumer)
- Minimal boilerplate compared to Bloc

### 9.3 Why SharedPreferences for Session?
- Survives app restart without re-login
- Simpler than Secure Storage for a demo/academic project
- Token + serialized user JSON stored as key-value pairs

### 9.4 Timezone Handling
- Flutter sends appointment dates as UTC ISO 8601 strings
- MySQL `DATETIME` stores the raw value without timezone
- Backend connection configured with `timezone: '+00:00'` for consistency
- Flutter parses responses with `.toLocal()` to display in device local time

### 9.5 Data-Driven Specialty Icons
- Specialty icons stored in MySQL `icon_name` column (e.g., "favorite_rounded")
- API returns icon name with doctor data
- Flutter's `SpecialtyIcons` utility maps string → `Icons.*` constant
- No hardcoded icon maps in widgets — new specialties get icons via database only

---

## 10. Testing and Quality Assurance

### 10.1 Static Analysis
- `flutter analyze` passes with **0 issues**
- Consistent code style across all 27 Dart files
- No unused imports, no dead code

### 10.2 Functional Testing Checklist

| Test Case | Result |
|-----------|--------|
| Register as patient | PASS |
| Register as doctor with specialty + fee | PASS |
| Login as patient | PASS |
| Login as doctor | PASS |
| Browse doctors list | PASS |
| Book appointment (select date + time) | PASS |
| Double-booking prevention | PASS |
| View upcoming appointments (patient) | PASS |
| View past appointments (patient) | PASS |
| View appointment detail (patient) | PASS |
| View today's appointments (doctor) | PASS |
| View upcoming appointments (doctor) | PASS |
| Accept appointment with prescription | PASS |
| Decline appointment | PASS |
| Complete appointment with prescription | PASS |
| Edit prescription after completion | PASS |
| Patient sees prescription after completion | PASS |
| Cancelled appointments in patient Past tab | PASS |
| Session persistence across restart | PASS |
| Form validation on all inputs | PASS |
| Error toasts for all API failures | PASS |
| Timezone consistency (booking = display) | PASS |
| Logout clears session | PASS |

### 10.3 Performance Considerations
- MySQL connection pooling (10 connections) prevents connection exhaustion
- Patient names cached in `_patientCache` map on doctor dashboard to minimize API calls
- `Future.wait` used for parallel API calls where possible
- `mounted` check before every `setState` to prevent memory leaks

---

## Conclusion

The Smart Clinic application is a complete full-stack implementation that satisfies all assignment requirements:

1. **Login & Register** with role-based accounts (Doctor/Patient)
2. **Patient Dashboard** with doctor browsing, appointment booking, and appointment history
3. **Doctor Dashboard** with appointment management, status updates, and prescription writing
4. **4 MySQL tables** with proper foreign key relationships
5. **Modern UI** with gradient themes, validation, confirmation dialogs, and loading states
6. **Backend API** with JWT authentication, error handling, and double-booking prevention

The application demonstrates proper software engineering practices including feature-based architecture, separation of concerns, consistent error handling, and data-driven design patterns.
