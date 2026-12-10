# SahyogCare – Age Care Home Platform (PERN stack)

**P**ostgreSQL · **E**xpress · **R**eact · **N**ode.js

Three kinds of users: **Admin**, **Nurse**, **Patient**.

| Role    | What they can do |
|---------|------------------|
| Admin   | Dashboard, add residents, add nurse shifts, dispatch home-service requests to nurses, view payments |
| Nurse   | Own shifts, assigned home visits, clinical notes, video call with a patient |
| Patient | Request a home service, pay (eSewa / Khalti / Fonepay – demo), video call |

## How it is connected
One Express server does everything:
- it shows the React website, and
- it talks to PostgreSQL.

There is no separate API server, no CORS, no socket.io. The browser and the server
speak plain HTTP (or HTTPS). The video call also uses plain HTTP requests.

## What is new
- **New look:** sidebar navigation with icons, cards, colour-coded status badges,
  responsive layout (the menu moves to the top on phones), and dark mode.
- **English and नेपाली:** switch with the EN / नेपाली buttons (remembered on this device).
  Nav, login, dashboards and the new screens are translated; older screens are still English.
- **SOS button (patient):** one press shows a confirm button, then alerts the care team.
  Admin and nurses see live alerts (refresh every 8 seconds) and can mark them
  "I am handling it" and "Resolved". A patient cannot send a second alert while one is open.
- **Daily wellbeing check-in (nurse):** score mood, appetite, sleep and mobility from 1 to 5
  for each resident, with a 7-day chart. Admin sees everyone's latest check-in and who needs attention.
  The patient sees their own 14-day chart.
- **Birthdays:** residents with a birthday in the next 30 days, on admin and nurse home pages.
- **Patient sign-up:** anyone can create a patient account at /register (or the link on the login page).
- **Accounts created by staff:** an admin can create admin, nurse or patient accounts (Users page).
  A nurse can create **patient** accounts (and the health record, linked to the login) from the
  "New patient" page. A temporary password is shown once, and the patient must change it at first login.
- **My account:** everyone can change their password and their mobile number. Changing the mobile
  number asks for the current password, so nobody can change it from someone else's open screen.
- **Visitor log (front desk):** sign visitors in and out, see who is in the home right now.
- **Incident reports:** nurses report falls, medication problems and injuries. The admin marks them
  reviewed or closed. The admin dashboard shows how many are waiting.
- **On duty today:** the admin dashboard lists who is on shift today, with ward and phone number.
- **Medication round (nurse):** each day lists every dose time for every active medicine.
  Nurses mark a dose Given, Missed, or Refused, and overdue doses turn red. Doses marked
  "Given" show who gave them and when. Medicine orders can be added and stopped.
- **Allergy safety check:** adding a medicine that matches a listed allergy (for example
  Amoxicillin for a Penicillin allergy) is blocked until a nurse confirms "Save anyway
  (doctor approved)". The check is based on a short list of common drug families. It is not
  complete, so nurses must still read the allergy list.
- **Vital signs (nurse):** blood pressure, pulse, temperature, oxygen (SpO2), blood sugar, and
  weight, with a 20-reading history. Out-of-range values are flagged for review (for example
  Fever, High BP, Low SpO2). The flags are reminders, not a diagnosis.
- **Health passport (nurse and admin):** a one-page summary with blood group, allergies, current
  medicines, latest readings, recent notes, and wellbeing check-ins. It can be printed (🖨️ button).

> Clinical note: the flags and allergy check are simple screening aids. They do not replace a
> doctor's orders, pharmacy checks, or local clinical protocols.


## Doctor, telemedicine and medicine records
- **Doctor role:** an admin creates a doctor account (Users page, role "Doctor"). The doctor adds their
  medical licence number on the Doctor dashboard. Without a licence number a doctor cannot prescribe or book.
- **Prescribing is for doctors only.** Nurses record doses; they can no longer add or stop medicine orders.
  Admins and nurses can view orders.
- **Medicine records (doctor):** create, view (active and stopped), edit, stop, and delete. A medicine with
  dose records can be stopped but not deleted, so the history is kept. Every order stores the prescribing
  doctor and licence number. The allergy check applies to new orders and to renamed ones.
- **Consultations (doctor):** book a video or in-person consultation, then start it. Starting needs the
  date of birth typed in, which must match the record. A video consultation also needs consent on file.
  Notes (reason, assessment, plan) are written while the consultation is open. Completing it needs an
  assessment, and the record is then locked. Prescriptions made during a consultation are linked to it.
- **Consent (admin and nurse):** record who gave consent for video consultations (the resident or a legal
  representative). Consent can be withdrawn; the record stays.
- **Doctor access:** residents, health passport, vital signs, clinical notes and incidents (read).

> Telemedicine note: these rules are built in as safeguards. Check them against the current telemedicine
> and medical-practice rules that apply in your country before going live.

## Residents: record numbers and date of birth
- Every resident gets a permanent **record number** (for example SC-00007) when they are registered.
- **Date of birth is required** when a resident is registered. It is shown on the Residents page, the admin
  dashboard and the health passport, and it can be corrected later by the admin or a nurse.
- Date of birth is also what the doctor checks before a consultation starts. The doctor asks the resident or
  carer for it; the consultation screen shows only the age, so the check actually confirms identity.
- Residents can be searched by name, room, category, allergy, or record number.

## What you need
- Node.js 18 or newer
- PostgreSQL 13 or newer (installed on your computer, no Docker needed)

## Windows (easiest way)
1. Install PostgreSQL 13+ from https://www.postgresql.org/download/windows/ and
   remember the password you set for the `postgres` user.
2. Install Node.js 18+ from https://nodejs.org
3. Double-click **`sahyogcare.bat`** in the project folder (the folder with `server`,
   `client` and `database`).
4. Choose **1 – First-time setup** and type the PostgreSQL password when asked.
   The launcher writes `server\.env`, installs packages, creates the `sahyogcare`
   database with demo data, and builds the website.
5. Choose **2 – Start SahyogCare**. The server opens in its own window and the
   browser opens http://localhost:4000

Menu options:
- **3** rebuilds the website after React changes.
- **4** erases all data and loads the demo data again (asks you to type YES).

Setup can be repeated safely: existing data is kept and only new tables are added.

If setup says the password is wrong, choose 1 again and type the correct one.
If it says PostgreSQL is not running, start the `postgresql-x64-…` service
(press Win+R, type `services.msc`) and try again.

## Setup by hand (macOS / Linux / advanced)

1. Settings file:

       cd server
       cp .env.example .env

   Edit `server/.env` and set `PGPASSWORD` to your Postgres password. Use the
   separate `PG…` fields, not a URL, so passwords with `@` or `#` need no escaping.
   The database is created for you by step 3.

2. Install packages (from the main folder):

       npm run install-all

3. Create the database, tables and demo data. If the database already exists, this keeps
   all data and only adds new tables:

       npm run setup-db

   To erase everything and load the demo data again: `node server/setupDb.js --reset`

## Run (every time)

    npm run build     # builds the website (only when the React code changes)
    npm start         # starts the server

Open **http://localhost:4000**

### While editing React code (live reload)
Use two terminals:

    npm run dev:server     # Express on :4000
    npm run dev:client     # website on http://localhost:5173

## HTTPS (optional)
Browsers only allow the camera on `https://` or `http://localhost`.
If other computers/phones will open the video call, use HTTPS:

    openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
      -keyout server/key.pem -out server/cert.pem -subj "/CN=localhost"

Then in `server/.env`:

    SSL_KEY_FILE=./key.pem
    SSL_CERT_FILE=./cert.pem

Restart with `npm start` and open **https://localhost:4000**
(the browser will warn about a self-made certificate – continue anyway for testing).
For a real website, use a proper certificate (for example from Let's Encrypt).

## Demo logins

| Role    | Email                       | Password   |
|---------|-----------------------------|------------|
| Admin   | admin@sahyogcare.np         | admin123   |
| Nurse   | nurse.ramesh@sahyogcare.np  | nurse123   |
| Nurse   | nurse.anita@sahyogcare.np   | nurse123   |
| Patient | patient.bishnu@example.np   | patient123 |
| Patient | patient.kamala@example.np   | patient123 |

## Try the video call
Open two browsers (or one normal + one private window).
1. Login as `nurse.ramesh` → **Video Call** → choose Bishnu → **Create room** → **Join**.
2. Login as `patient.bishnu` → **Video Call** → **Join** the same room.
Allow camera and microphone when asked. The picture connects after a second or two.

## Folder map

    sahyogcare.bat  Windows menu: setup, start, rebuild, reset
    database/        schema.sql (tables) + seed.sql (demo data) + upgrade.sql (new tables)
    server/clinical.js  vital-sign flags and allergy check (screening rules)
    server/validate.js  shared checks for email, mobile number and password
    server/          Express + Node
      index.js         one server: website + data, http or https
      dbConfig.js      PostgreSQL settings (from server/.env)
      db.js            PostgreSQL connection pool
      setupDb.js       creates database, tables and demo data
      routes/          one file per feature (auth, residents, shifts, ...)
      middleware/      login check (JWT) and role check
    client/src/      React
      pages/           admin/, nurse/, patient/ screens
      components/      NavBar, Table, VideoCall
      AuthContext.jsx  who is logged in
      http.js          sends requests to the server

## Notes
- Video call messages are kept in the server's memory, so they are lost if the server restarts (just rejoin).
- Video uses a free Google STUN server to find the best route between two people.
  On very strict networks a TURN server may be needed; that is outside this project.
- Payments are a demo: the chosen wallet is saved, no money moves.
