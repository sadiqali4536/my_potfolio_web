# Firebase Setup, Migration & Deployment Guide

**Project Owner:** Sadiqali N.M  
**Firebase Display Name:** `portfolio`  
**Firebase Project ID:** `task-192a1`  
**Firebase Web App ID:** `1:724632114637:web:3224d679e0c529c0e7e084`  
**Repository:** `https://github.com/sadiqali4536/my_potfolio_web`

---

## 1. Architecture Overview

The public portfolio (`/` route) and Admin Panel (`/admin` route) share a clean Firebase-backed architecture while preserving the original public UI design, colors, gradients, typography, spacing, and responsive layouts.

- **Public Portfolio (`/`):** Reads dynamic portfolio data from Cloud Firestore via `PortfolioController.instance` with immediate static fallback (`DefaultPortfolioData`) so first paint is instant and resilient.
- **Contact Form:** Submits visitor inquiries directly into `inquiries` collection in Cloud Firestore (`InquiriesRepository.submitInquiry`), enforced by strict security rules.
- **Admin Panel (`/admin`):** Hidden from the public navigation bar. Protected by Firebase Authentication (Email/Password) and a verified `admin == true` custom claim (`AdminGate` -> `AuthService.isCurrentUserAdmin(forceRefresh: true)`).
- **Media Storage:** All uploaded profile images, PDF resumes, project cover images, project galleries, skill icons, service icons, and client logos are stored in **Firebase Storage**. Firestore stores only lightweight metadata (`StorageFileRef`: `downloadUrl`, `storagePath`, `fileName`, `contentType`, `fileSize`, `uploadedAt`)—never Base64 or binary blobs.

---

## 2. Migration Summary (Google Apps Script -> Firebase)

Previously, `lib/MVVM/model/mydata.dart` fetched profile data and links from a hardcoded Google Apps Script endpoint while skills, services, highlights, and works relied on hardcoded Dart files.

**Completed Migration Changes:**
- Removed Google Apps Script `apiUrl` and `http.get` calls from `lib/MVVM/model/mydata.dart`.
- Migrated verified contact info (`emailAddress`, `phoneNumber`, `resumeUrl`, social links) and existing portfolio sections (`skills`, `services`, `clients`, `highlights`, footer settings) into `DefaultPortfolioData` and Firestore repositories.
- Replaced Google Apps Script contact/profile reads with Firestore collections (`portfolio/main`, `settings/general`, `projects`, `skills`, `services`, `clients`, `highlights`, `social_links`, `inquiries`, `admins`).
- Added controlled admin-only one-time default seeding via `SeedService` (triggered manually from Dashboard or Settings—never overwrites existing Firestore documents and never runs for unauthenticated visitors).

---

## 3. Firestore Database Structure

| Collection / Document | Purpose | Public Read | Write Rule |
|---|---|---|---|
| `portfolio/main` | Profile, Hero, About biography, experience (`1.6`), email, phone, resume ref, profile photo ref | Allowed when `isVisible == true` or missing | Admin (`request.auth.token.admin == true`) |
| `settings/general` | Footer tagline, description, copyright text/year, additional links, visibility | Allowed when `isVisible == true` or missing | Admin |
| `projects/{id}` | Portfolio projects/works, tech tags, features, cover & gallery `StorageFileRef`s, URLs, `sortOrder` | `isVisible == true` | Admin |
| `skills/{id}` | Skill label, category, proficiency, icon `StorageFileRef` / asset fallback, `sortOrder` | `isVisible == true` | Admin |
| `services/{id}` | Service title, description, icon `StorageFileRef`, tags, pricing summary, `sortOrder` | `isVisible == true` | Admin |
| `clients/{id}` | Client name, URL, logo `StorageFileRef` / asset fallback, `sortOrder` | `isVisible == true` | Admin |
| `highlights/{id}` | Experience highlight title, subtitle, value, icon key, `sortOrder` | `isVisible == true` | Admin |
| `social_links/{id}` | Platform, label, URL, iconKey, assetPath, `sortOrder` | `isVisible == true` | Admin |
| `inquiries/{id}` | Public contact submissions (`name`, `email`, `project`, `isRead`, `isReplied`, `createdAt`) | Admin only | Public `create` (validated fields + `isRead == false`, `isReplied == false`, `createdAt == request.time`); Admin `read/update/delete` |
| `admins/{uid}` | Non-secret admin audit metadata (`uid`, `email`, `role`, `updatedAt`) | Admin only | Admin only |

Composite indexes for `(isVisible ASC, sortOrder ASC)` across `projects`, `skills`, `services`, `clients`, `highlights`, and `social_links` are defined in `firestore.indexes.json` and already deployed to `task-192a1`.

---

## 4. Firebase Storage Structure

`storage.rules` enforces admin-only uploads (`request.auth.token.admin == true`), max **5 MB** for images (`png`, `jpeg`, `jpg`, `webp`, `gif`), max **10 MB** for resumes (`application/pdf`), and deny-by-default for all other paths:

- `portfolio/profile/` — Profile photo
- `portfolio/resume/` — PDF resume
- `projects/{projectId}/cover/` — Project cover images
- `projects/{projectId}/gallery/` — Project screenshots / gallery images
- `skills/` — Skill icons
- `services/` — Service icons
- `clients/` — Client logos

---

## 5. One-Time Manual Firebase Console & Admin Claim Setup

Because some Firebase project toggles and secret credentials cannot be automated from the client repo, complete these one-time steps on Firebase project **`task-192a1`**:

### Step A: Initialize Firebase Storage (Required before uploading media)
1. Open [Firebase Console – Storage (`task-192a1`)](https://console.firebase.google.com/project/task-192a1/storage).
2. Click **Get Started** and finish creating the default Storage bucket (`task-192a1.firebasestorage.app`).
3. Deploy the security rules from the project root:
   ```bash
   firebase deploy --only storage --project task-192a1
   ```
4. If web image uploads encounter browser CORS errors in local dev/hosting, configure bucket CORS for your origins using Google Cloud Shell / `gsutil cors set`.

### Step B: Enable Email/Password Authentication
1. Open [Firebase Console – Authentication Sign-in Method (`task-192a1`)](https://console.firebase.google.com/project/task-192a1/authentication/providers).
2. Enable **Email/Password**.
3. Under **Authentication -> Users**, click **Add user** and create your admin account (e.g., `sadiqli46221@gmail.com`).

### Step C: Assign the Trusted `admin: true` Custom Claim
1. In Firebase Console, go to **Project Settings -> Service accounts -> Generate new private key**.
2. Save the downloaded JSON key locally as `scripts/serviceAccountKey.json` (already listed in `.gitignore` — **never commit this file**).
3. Run the Node.js Admin SDK script:
   ```bash
   cd scripts
   npm install
   node set_admin_claim.js <your-admin-email>
   ```
   To revoke access later:
   ```bash
   node set_admin_claim.js <email> --revoke
   ```
4. Sign in at `/admin` (or sign out and sign back in if already signed in) so the client refreshes its Firebase ID token and receives `admin == true`.

### Step D: Seed Initial Portfolio Data in Firestore
1. Open `/admin` and log in with your admin credentials.
2. On the **Dashboard** (or **Settings**), click **Seed Missing Defaults** to populate `portfolio/main`, `settings/general`, `skills`, `services`, `clients`, `highlights`, and `social_links` in Firestore without overwriting any existing documents.
3. Add your real projects under **Projects / Works**.

---

## 6. Deploying the Flutter Web App

### Build & Deploy to Firebase Hosting
```bash
flutter pub get
flutter test
flutter build web --release
firebase deploy --only firestore,storage,hosting --project task-192a1
```

`firebase.json` is preconfigured with SPA rewrites (`** -> /index.html`) so direct visits to `/admin` resolve cleanly on Firebase Hosting.

If deploying to Vercel or another static host (`vercel.json` is present), configure a rewrite fallback so all routes including `/admin` serve `/index.html`.
