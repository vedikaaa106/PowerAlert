# PowerAlert — Electricity Fault Reporting & Resolution Platform

PowerAlert is one integrated platform with two Flutter applications connected to a shared Node.js/Express and MySQL backend.

## Applications

### 1. Citizen App (`citizen_app/`)
Citizens can create an account, report electricity failures at home or in public areas, submit complaint details/photos, and track complaint status.

### 2. Electrician App (`electrician_app/`)
Electricians can log in, view assigned/available work, accept jobs, manage availability, and mark jobs as completed.

### 3. Shared Backend (`backend/`)
The Express REST API provides authentication, complaint handling, electrician authentication and job management, with MySQL persistence.

## High-level workflow

1. A citizen submits an electricity fault report.
2. The backend stores the complaint.
3. The electrician workflow exposes relevant jobs to electricians.
4. An electrician accepts a job.
5. The electrician completes the job and the status is updated.

## Repository structure

```text
PowerAlert/
├── backend/
│   ├── controllers/
│   ├── middleware/
│   ├── models/
│   ├── routes/
│   ├── migrations/
│   ├── .env.example
│   └── server.js
├── citizen_app/
│   ├── lib/
│   ├── android/
│   ├── ios/
│   └── pubspec.yaml
├── electrician_app/
│   ├── lib/
│   ├── android/
│   ├── ios/
│   └── pubspec.yaml
└── .gitignore
```

## Prerequisites

- Node.js and npm
- MySQL
- Flutter SDK

## Backend setup

1. Create the MySQL database and tables using `backend/models/schema.sql`.
2. In the `backend` directory, install dependencies:

   ```bash
   npm install
   ```

3. Copy `.env.example` to `.env` and fill in your MySQL credentials and a strong JWT secret.
4. Start the API:

   ```bash
   npm run dev
   ```

   The API defaults to `http://localhost:3000`.

5. Apply the electrician password migration if it has not already been applied:

   ```bash
   mysql -u root -p electricity_db < migrations/migration_add_electrician_password.sql
   ```

## Flutter app setup

Run these commands separately for each app:

```bash
cd citizen_app
flutter pub get
flutter run
```

```bash
cd electrician_app
flutter pub get
flutter run
```

Check `lib/services/api_service.dart` in each app and configure the API base URL for your environment:
- Android emulator: `http://10.0.2.2:3000`
- iOS simulator: `http://127.0.0.1:3000`
- Physical device: use your computer's LAN IP address.

## Important security note

Do not commit `.env`, database passwords, JWT secrets, or other credentials. The repository includes `.env.example` as a template. Never upload `node_modules/`, Flutter build output, or local IDE/device configuration.

## Project status

This repository groups the two client apps and their shared backend. Verify the database schema, API base URLs, and end-to-end complaint-to-job workflow in your own environment before presenting or deploying the project.
