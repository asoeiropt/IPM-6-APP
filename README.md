<div align="center">

# 🧬 SmartGlycoAI 📱

**Cross-Platform Clinical Decision Support & Type 1 Diabetes Management Application**  
*Aplicação Multiplataforma de Apoio à Decisão Clínica e Gestão da Diabetes Tipo 1*

<p>
  <a href="[https://smartglycoai.web.app/](https://smartglycoai.web.app/)">
    <img src="[https://img.shields.io/badge/Firebase%20Hosting-smartglycoai.web.app-FFCA28?style=for-the-badge&logo=firebase&logoColor=black](https://img.shields.io/badge/Firebase%20Hosting-smartglycoai.web.app-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)" alt="Firebase Hosting" />
  </a>
  <a href="[https://smartglycoai.vercel.app/](https://smartglycoai.vercel.app/)">
    <img src="[https://img.shields.io/badge/Project%20Site-smartglycoai.vercel.app-0070f3?style=for-the-badge&logo=vercel&logoColor=white](https://img.shields.io/badge/Project%20Site-smartglycoai.vercel.app-0070f3?style=for-the-badge&logo=vercel&logoColor=white)" alt="Project Site" />
  </a>
  <img src="[https://img.shields.io/badge/Flutter-Android%20%7C%20iOS%20%7C%20Web-02569B?style=for-the-badge&logo=flutter&logoColor=white](https://img.shields.io/badge/Flutter-Android%20%7C%20iOS%20%7C%20Web-02569B?style=for-the-badge&logo=flutter&logoColor=white)" alt="Flutter" />
  <img src="[https://img.shields.io/badge/Dart-3.11%2B-0175C2?style=for-the-badge&logo=dart&logoColor=white](https://img.shields.io/badge/Dart-3.11%2B-0175C2?style=for-the-badge&logo=dart&logoColor=white)" alt="Dart" />
  <img src="[https://img.shields.io/badge/Firebase-Firestore%20%26%20FCM%20v1-FFCA28?style=for-the-badge&logo=firebase&logoColor=black](https://img.shields.io/badge/Firebase-Firestore%20%26%20FCM%20v1-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)" alt="Firebase" />
  <img src="[https://img.shields.io/badge/Android-API%2026%2B%20(SDK%2036)-3DDC84?style=for-the-badge&logo=android&logoColor=white](https://img.shields.io/badge/Android-API%2026%2B%20(SDK%2036)-3DDC84?style=for-the-badge&logo=android&logoColor=white)" alt="Android" />
  <img src="[https://img.shields.io/badge/iOS-Swift%20%2F%20Xcode-000000?style=for-the-badge&logo=apple&logoColor=white](https://img.shields.io/badge/iOS-Swift%20%2F%20Xcode-000000?style=for-the-badge&logo=apple&logoColor=white)" alt="iOS" />
  <img src="[https://img.shields.io/badge/Gradle-9.5.0%20KTS-02303A?style=for-the-badge&logo=gradle&logoColor=white](https://img.shields.io/badge/Gradle-9.5.0%20KTS-02303A?style=for-the-badge&logo=gradle&logoColor=white)" alt="Gradle" />
  <a href="./LICENSE.md">
    <img src="[https://img.shields.io/badge/License-Proprietary%20Academic%20Evaluation-b91c1c?style=for-the-badge](https://img.shields.io/badge/License-Proprietary%20Academic%20Evaluation-b91c1c?style=for-the-badge)" alt="License" />
  </a>
</p>

<p>
  <b>🌐 Language / Idioma:</b><br/>
  <a href="#english"><b>🇬🇧 English Version</b></a> &nbsp;|&nbsp; <a href="#portugues"><b>🇵🇹 Versão em Português</b></a>
</p>

</div>

---

<a id="english"></a>
## 🇬🇧 English Documentation

### 📖 Table of Contents
1. [Project Overview & Vision](#en-overview)
2. [Core Features & Modules](#en-features)
3. [Post-Evaluation Usability Improvements (IPM Stage 6)](#en-stage6)
4. [Test Accounts & Evaluation Walkthrough](#en-test-accounts)
5. [System Architecture & Data Flow](#en-architecture)
6. [Firebase Cloud Firestore Schema](#en-database)
7. [Tech Stack & Build Compatibility Matrix](#en-tech-stack)
8. [Repository Structure](#en-structure)
9. [Prerequisites & Environment Setup](#en-prerequisites)
10. [Build, Run, Web Hosting & Physical Device Deployment](#en-build-run)
11. [Troubleshooting Guide](#en-troubleshooting)
12. [Roadmap & Future Work](#en-roadmap)
13. [Academic Context, License & Medical Disclaimer](#en-disclaimer)

---

<a id="en-overview"></a>
### 🎯 1. Project Overview & Vision

**SmartGlycoAI** is a cross-platform mobile and web application built with **Flutter** and **Firebase**, designed to modernize **Type 1 Diabetes** self-management and real-time doctor–patient collaboration. Managing Type 1 Diabetes requires continuous monitoring of glycemic trends, accurate carbohydrate counting, context-aware insulin bolus calculation, proactive hypoglycemia prevention, and seamless clinical follow-up.

SmartGlycoAI bridges these needs through two synchronized role-based workspaces:
- **Patient Workspace (`SmartGlycoAI`):** Streamlines daily CGM tracking with AI-driven Insulin on Board (IOB) drop forecasts, context-aware bolus logging with strict clinical validation, meal photo analysis, OpenFoodFacts barcode scanning, medication tracking, Activity & Sleep sync, PDF report export, SOS emergency alerts, and real-time clinical chat.
- **Clinical Portal (`SmartGlyco Pro`):** Gives endocrinologists a real-time triage dashboard (responsive 2-column desktop Web & mobile layouts) for SOS emergencies, Rate-of-Change (ROC) predictive risk flags, patient search, full AGP/CGM clinical records, therapy parameter adjustments, consultation notes, and synchronized appointment management.

🌐 **Live Web App (Firebase Hosting):** [https://smartglycoai.web.app/](https://smartglycoai.web.app/)  
🌐 **Project Site (IPM Stages 1–6):** [https://smartglycoai.vercel.app/](https://smartglycoai.vercel.app/)

---

<a id="en-features"></a>
### ✨ 2. Core Features & Modules

#### 🔐 Role-Based Access Control (RBAC), Smart Routing & Portal Switcher
- **Smart `SplashScreen` Router:** Checks persisted session state (`isLoggedIn`, `currentUserId`), demo account seeding in Cloud Firestore (`seedDemoUsersIfMissing`), and biometric lock preferences before routing to **LockScreen**, **DoctorDashboard**, **MainNavigator**, **LoginScreen**, or **OnboardingScreen**.
- **Web Clinical Portal Toggle:** On Web, `LoginScreen` provides an explicit **Doctor Portal / Patient Area** switcher (and supports direct `/doctor` or `#/medico` routes), plus full **Sign Up** persistence in Cloud Firestore and Google Sign-In UI flow.

#### 🩺 Clinical Module — SmartGlyco Pro (Doctor View)
- **Real-Time Triage Dashboard (`DoctorDashboard`):**
  - Live Cloud Firestore streams for **Urgent SOS Alerts** (`sos_alerts` with **Call**, **SOS Chat**, and **Resolve** actions) and **Patients & Appointments** (`appointments`).
  - **Web Clinical KPI Header:** Displays live counts of **Active SOS**, **Predictive Hypo Risk (ROC)** via `GlycemicRocTrend`, and **Appointments**.
  - **Patient Search & Non-Destructive Management:** Real-time filtering by name, date, or visit type; clinical summary pills (`Glucose + ROC arrow`, `TIR%`, `Hypos`, `Bolus ≥15U`, `Context`); separate confirmation-guarded flows for **Cancelling an Appointment** vs. **Deleting a Patient**.
- **Full Clinical Patient Record (`DoctorPatientDetailScreen`):**
  - **AGP / CGM Line Chart:** 70–180 mg/dL shaded target band, color-coded readings (`<70` red, `70–180` teal, `>180` amber), time-window toggles (`3h`, `6h`, `12h`, `24h`, `7d`, `30d`), and interactive pinch-to-zoom / pan with one-tap reset.
  - **Clinical Metrics & 24h Pattern:** Automatically computes **Mean Glucose**, **GMI / Est. HbA1c**, **Glycemic Variability (CV%)**, **TIR Distribution Bar**, and an **Hourly Pattern (24h)** bar chart.
  - **Therapeutic Parameters & Consultation Notes:** Stepper dialog to adjust **I:C Ratio**, **ISF**, **Target Glucose**, and **Daily Basal Insulin** (persisted to Firestore and broadcast to patient chat), plus persisted **Clinical Consultation Notes** and **Recent Boluses & Meals**.
  - **Synchronized Appointment Management:** Reschedule or cancel visits directly from the record while keeping cancelled patients visible with a `Cancelled` badge and notifying them via chat and push.
- **Doctor Profile (`DoctorProfileScreen`):** Accessible from both `DoctorDashboard` and `DoctorPatientDetailScreen` AppBars; displays credentials (`OM-54892`), Firestore-synced **Priority SOS Alerts** and **Telehealth Availability** toggles, **PT/EN** switcher, **High-Contrast Mode**, legal docs, and confirmation-protected **Log Out**.

#### 📊 Patient Workspace, Bolus Safety & Analytics
- **Home Dashboard (`HomeTab`):** Real-time glucose readout, 1-hour delta, CGM curve with dashed **AI Forecast** projected from **Insulin on Board** ($\Delta G = \text{IOB} \times \text{ISF}$), responsive 2-column desktop layout with vibrant accent gradients on Web, quick-access metric cards, and Next Medication reminder.
- **Draggable Floating Action Button (`MainNavigator`):** Users can drag the `+` Speed Dial anywhere on screen; menu direction and label alignment adapt automatically to the screen quadrant.
- **Smart Manual Entry (`ManualEntryScreen`):**
  - Dual modes (**Meal** vs. **Correction**) with contextual guidance banners and real-time clinical input validators (`Carbs: 1–500g`, `Insulin: 0–100U`, `Glucose: 20–600 mg/dL`, `ICR: 1–150`, `ISF: 5–400`).
  - **Context-Aware Bolus Adjustment:** Automatic insulin recalculation with tags — **🤒 Sick / 😤 Stress (`+20%`)** and **🏋️ Post-Workout / 🏃 Active (`-20%`)**.
  - **High-Dose Safety Guard:** Double heavy haptic warning and confirmation alert for doses **≥ 15.0 U**.
- **Diary & Nutrition (`DiaryTab` & `DiaryDetailScreen`):** Live search by meal or tag, macro breakdown donut chart (**Calories**, **Protein**, **Carbs**, **Fats**), Hero-animated edit/detail screen, and barcode lookup.
- **Trends, Medication, Activity & PDF Reports:**
  - `TrendsScreen`: Pinch-to-zoom & pan CGM chart (`3h/6h/12h/24h/7d/30d`), summary stats, and 24h bar chart.
  - `MedicationScreen`: Today / Week / Month grouping, tap-to-log synced with `globalDiary`, past-day immutability protection, and dynamic Next Dose banner.
  - `ActivityScreen`: Syncs **Steps** and **Sleep** via Apple Health / Google Health Connect (`health`), with hourly pace chart, sleep cycle bars, Rest Goal, and ISF sensitivity impact.
  - `ReportScreen`: Swipe-to-delete entries with a 5-second **UNDO** snackbar and full **PDF Clinical Report** export (`pdf` + `printing`) including patient demographics, ICR/ISF, summary metrics, and logbook table.
- **Care Hub & Bidirectional Chat (`CareTab`, `ChatScreen`, `DoctorChatScreen`):**
  - Confirmation-guarded **SOS Emergency** button logging to `sos_alerts`, posting to chat, and dispatching a high-priority FCM push.
  - Unified **Next Visit** card for booking, rescheduling, and cancelling visits in real time with the doctor, plus **Health Trend Summary** sheet and **Daily Protocol** card.
  - Real-time chat supporting **Camera / Gallery photo sharing** (with full-screen zoomable viewer), **Quick Clinical Note** templates (doctor), and long-press multi-select batch message deletion.
- **Predictive Hypoglycemia Alerts:** Periodic background CGM task (`workmanager`, every 15 min) with actionable notifications (**"🧃 Log 15g Juice"**), plus in-app alert simulation (AppBar bell icon or long-press on glucose value).

#### 📷 Computer Vision & Barcode Scanning
- **AI Meal Analysis (`CameraScreen` & `AnalysisResultScreen`):** Native CameraX capture with automatic fallback (**Use Sample Meal (Demo)**) when camera permission is denied or unavailable (e.g., desktop browsers without webcam), followed by editable meal name/carbs and live insulin suggestion.
- **Barcode Scanner (`mobile_scanner`):** Direct **OpenFoodFacts API** lookup auto-filling product name, carbs per 100g, and bolus dose.

#### ♿ Accessibility, Localization & Platform Polish
- **Instant Bilingual Support (`PT / EN`):** Global `tr(pt, en)` localization across all screens, dialogs, notifications, and exported PDFs.
- **Global High-Contrast Mode:** Pure black (`#000000`) background, thick borders, and high-visibility yellow (`#FFD600`) / white typography for diabetic retinopathy and low-vision accessibility.
- **Platform-Adaptive Styling:** Translucent iOS Liquid Glass (`AdaptiveGlassContainer`) on iPhone, crisp dark surfaces on Android/Web, custom branded Web favicon & PWA icons (`flutter_launcher_icons`), and native iOS/Android home screen widget (`GlycoWidget`).

---

<a id="en-stage6"></a>
### 🧪 3. Post-Evaluation Usability Improvements (IPM Stage 6)

Following the Stage 5 Heuristic Evaluation and cross-platform QA, the following improvements were implemented in separate incremental commits:

| Area | Issue Identified | Heuristic Addressed | Resolution Implemented |
| :--- | :--- | :--- | :--- |
| **`CareTab`** | Redundant appointment booking trigger (*Book Visit* inside the doctor card duplicated the *Next Visit* card). | Aesthetic & Minimalist Design / Consistency | Removed the duplicate button (expanded *Send Message* full-width) and centralized visit scheduling/management on the *Next Visit* card. |
| **Web Responsive UI (`HomeTab`, `CareTab`, `DoctorPatientDetailScreen`)** | Mobile vertical layouts stretched cards disproportionately and flattened the CGM chart on desktop screens. | Aesthetic & Minimalist Design / Flexibility & Efficiency | Added dedicated 2-column desktop layouts (`kIsWeb && maxWidth >= 700px` with `ConstrainedBox`) preserving vibrant app accents while leaving mobile layouts untouched. |
| **Firestore Sync & Cancellation (`DoctorDashboard`, `DoctorPatientDetailScreen`, `CareTab`)** | Document ID mismatch caused appointment desync and risked conflating appointment cancellation with patient deletion. | Visibility of System Status / Error Prevention | Standardized all appointment reads/writes on unique `patientId` documents with explicit `status` and `isCancelled` flags; cancellation notifies via chat/push while keeping the patient listed with a `Cancelled` badge. |
| **`DoctorProfileScreen`** | Tapping *Log Out* exited immediately without confirmation. | Error Prevention / User Control | Added a confirmation `AlertDialog` before clearing session state and navigating to `LoginScreen`. |
| **`DoctorPatientDetailScreen`** | No quick access to doctor profile settings from inside a patient's clinical record. | Consistency & Standards | Added the doctor avatar shortcut to `DoctorProfileScreen` in the AppBar, matching `DoctorDashboard`. |
| **Web Branding (`web/`)** | Browser tab showed the default Flutter icon instead of the SmartGlycoAI logo. | Match Between System & Real World | Configured `flutter_launcher_icons` for Web (`web/favicon.png` & PWA icons) from `assets/icon.png`. |

---

<a id="en-test-accounts"></a>
### 🔑 4. Test Accounts & Evaluation Walkthrough

All pre-seeded demo accounts share password `1234` (new patient accounts can also be created via **Sign Up**):

| Role | Full Name | Email | Quick Login Alias | Password | Routed Interface |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Doctor** | Dra. Joana Sílvia | `joana@smartglyco.pt` | `medica` | `1234` | Clinical Dashboard (`DoctorDashboard`) |
| **Patient** | João Antunes | `joao@smartglyco.pt` | `joao` | `1234` | Patient Workspace (`MainNavigator`) |
| **Patient** | Maria Silva | `maria@smartglyco.pt` | `maria` | `1234` | Patient Workspace (`MainNavigator`) |

#### 🧪 Recommended Demo & QA Scenarios
1. **Patient Daily Routine & Accessibility (`joao` / `1234`):**
   - Inspect **Home** (2-column layout on Web, vertical on Mobile), tap the **bell icon** (or long-press glucose) to trigger a **Predictive Alert**, and log a 15g correction.
   - Drag the **`+`** button, test **Manual Entry** with **Sick/Stress (`+20%`)** or doses **≥ 15 U** (Safety Alert), or open **Analyze Meal** (with camera or demo fallback).
   - Open **Profile** to toggle **PT / EN** and **High-Contrast Mode**, and export a clinical **PDF Report** from **Weekly Report**.
2. **Patient Care Hub & SOS (`joao` / `1234`):**
   - Open **Care**, tap **Next Visit** to schedule/reschedule/cancel with Dra. Joana, and test the confirmation-guarded **SOS** button.
3. **Doctor Triage & Clinical Record (`medica` / `1234`):**
   - Review the live **SOS Alert** and KPI chips in **DoctorDashboard**, search for **João Antunes**, and open his **Clinical Record**.
   - Zoom/pan the **AGP/CGM** chart, adjust **Therapeutic Parameters**, save **Clinical Notes**, and **Reschedule / Cancel** the visit (confirming real-time sync in João's **Care Hub** and **Chat**).
   - Open the **Doctor Profile** from the AppBar avatar and test the **Log Out** confirmation dialog.

> **Note:** Demo credentials are documented exclusively for academic evaluation, heuristic inspection, and QA.

---

<a id="en-architecture"></a>
### 🏗️ 5. System Architecture & Data Flow

```mermaid
flowchart TB
    subgraph Client["📱 SmartGlycoAI Mobile & Web App (Flutter / Dart)"]
        Splash["🚀 Smart Splash / Biometric & Portal Router"]
        DocUI["🩺 Doctor Dashboard, Patient Record, Chat & Profile"]
        PatUI["📊 Patient Home, Diary, Care, Trends, Meds & Activity"]
        Cam["📷 CameraX, Demo Fallback & OpenFoodFacts Scanner"]
        PDF["📄 Clinical PDF Report Generator"]
        BG["⏱️ Workmanager CGM Alerts & Local Notifications"]
        Native["⚙️ Native Layer (Kotlin / Swift / GlycoWidget)"]
    end

    subgraph Cloud["☁️ Cloud & External APIs"]
        Firestore[("🔥 Cloud Firestore\n(users, appointments, sos_alerts, chat_*)")]
        Hosting["🌐 Firebase Hosting\n(smartglycoai.web.app)"]
        FCM["🔔 Firebase Cloud Messaging v1\n(Bidirectional Push Notifications)"]
        OFF["🥗 OpenFoodFacts API\n(Nutritional Data)"]
    end

    subgraph Device["📲 Device OS Services"]
        Health["❤️ Health Connect / Apple Health"]
        Bio["🔒 Biometrics & SharedPreferences"]
    end

    Splash -->|Doctor Role| DocUI
    Splash -->|Patient Role| PatUI
    DocUI <-->|Real-Time Streams & CRUD| Firestore
    PatUI <-->|Real-Time Sync, SOS & Chat| Firestore
    DocUI <-->|Push Dispatch / Receive| FCM
    PatUI <-->|Push Dispatch / Receive| FCM
    PatUI --> Cam
    PatUI --> PDF
    Cam -->|Barcode Lookup| OFF
    Client --> BG
    Client --> Native
    Client -.->|Static Web Bundle| Hosting
    Native <--> Health
    Native <--> Bio
```

---

<a id="en-database"></a>
### 🔥 6. Firebase Cloud Firestore Schema

#### Collection: `appointments/{patientId}`
Document IDs match `patientId` (e.g., `paciente_joao`, `paciente_maria`) to guarantee single-source-of-truth synchronization across Doctor and Patient views.

```json
{
  "patientId": "paciente_joao",
  "patientName": "João Antunes",
  "initials": "JA",
  "date": "04/12/2026",
  "time": "9:30 AM",
  "type": "Seguimento Trimestral",
  "status": "scheduled",
  "isCancelled": false,
  "isCompleted": false,
  "doctorNotes": "Manter rácio I:C e vigiar pós-almoço.",
  "clinicalSummary": {
    "icRatio": 12,
    "isf": 50,
    "targetGlucose": 110,
    "basalUnits": 18,
    "tirPercent": 82,
    "recentHypos": 1,
    "highBolusCount": 0,
    "lastGlucose": 112,
    "trendArrow": "→",
    "contextNote": "Estável após almoço",
    "doctorNotes": "Manter rácio I:C e vigiar pós-almoço."
  },
  "updatedBy": "Dra. Joana Sílvia",
  "updatedAt": "FieldValue.serverTimestamp()"
}
```

#### Collection: `sos_alerts/{patientId}`
Stores active emergency SOS alerts displayed in real time on `DoctorDashboard`.
- Fields: `patientId`, `patientName`, `initials`, `glucose`, `message`, `active` (`boolean`), `timestamp`.

#### Collection: `users/{userId}`
Stores profile data, clinical preferences, and device push tokens (`medica_joana`, `paciente_joao`, `paciente_maria`, or newly registered `paciente_*`).
- Fields: `name`, `email`, `password`, `phone`, `dob`, `diabetesType`, `diagnosisYear`, `role` (`"doctor"` | `"patient"`), `initials`, `icr`, `isf`, `fcmToken`, `sosPushEnabled`, `teleconsultAvailable`, `updatedAt`.

#### Collections: `chat_{patientId}` (e.g., `chat_paciente_joao`)
Stores bidirectional real-time messages (ordered by `timestamp` descending) including optional Base64-encoded image attachments.
- Fields: `text` (`string`), `imageBase64` (`string`, optional), `senderId` (`string`), `timestamp` (`FieldValue.serverTimestamp()`).

---

<a id="en-tech-stack"></a>
### 🛠️ 7. Tech Stack & Build Compatibility Matrix

| Layer | Technology / Specification | Version / Target |
| :--- | :--- | :--- |
| **UI Framework** | Flutter (Material 3) | Latest Stable |
| **Primary Language** | Dart | `^3.11.1` |
| **Web Hosting** | Firebase Hosting (`smartglycoai`) | `build/web` SPA Rewrite |
| **Android Native** | Kotlin + Kotlin DSL (`.kts`) | Kotlin `2.4.x` |
| **iOS Native** | Swift + CocoaPods / Xcode | iOS 13+ |
| **Cloud Backend** | Firebase Core (`^5.1.0`), Cloud Firestore (`^7.1.0`), FCM (`^17.1.0`) | Real-Time NoSQL & Push v1 |
| **Charts, PDF & Media** | `fl_chart`, `pdf`, `printing`, `camera`, `mobile_scanner`, `image_picker`, `lottie` | Cross-Platform |
| **Java Runtime (Build)** | OpenJDK / Oracle JDK | **JDK 21** (`jvmToolchain(21)`) |
| **Gradle Wrapper** | Gradle | **9.5.0** |
| **Android Gradle Plugin** | AGP | **9.1.1+** (recommended `9.3.1`) |
| **Android SDK Targets** | `compileSdk` / `targetSdk` / `minSdk` | **36** / **36** / **26** |
| **Desugaring** | `com.android.tools:desugar_jdk_libs` | **2.1.5** |
| **Android Package ID** | `applicationId` / `namespace` | `com.example.smart_glyco_ai` |
| **iOS Bundle ID** | `PRODUCT_BUNDLE_IDENTIFIER` | `com.example.smartGlycoAi` |

> **Why `minSdk = 26` and `compileSdk = 36`?**  
> The `health` plugin strictly requires Android API 26 (Android 8.0) as the minimum SDK, while modern Flutter plugins (`camera_android_camerax`, `mobile_scanner`, `local_auth_android`, `share_plus`, etc.) require compiling against Android SDK 36.

---

<a id="en-structure"></a>
### 📂 8. Repository Structure

```text
IPM-6-APP/
├── lib/                                    # Core Flutter / Dart source code
│   ├── main.dart                           # App entry point, Firebase & Workmanager init
│   ├── firebase_options.dart               # Multi-platform Firebase configuration
│   ├── app_data.dart                       # Global state, validators, IOB, PT/EN & demo seed
│   ├── constants.dart                      # Shared dark UI color tokens
│   ├── adaptive_glass.dart                 # iOS Liquid Glass vs solid Android/Web container
│   ├── fcm_notification_service.dart       # FCM v1 push dispatch & token registration
│   ├── startup_screens.dart                # Splash, Biometric Lock, Onboarding, Login & SignUp
│   ├── main_navigator.dart                 # Bottom nav bar, draggable '+' SpeedDial & alerts
│   └── screens/                            # Role-based UI screens
│       ├── home_screen.dart                # Patient CGM + AI IOB forecast (Mobile & Web 2-col)
│       ├── diary_screen.dart               # Nutrition summary, search, barcode & DiaryDetailScreen
│       ├── care_screen.dart                # SOS, doctor card, visit calendar & protocol (Mobile/Web)
│       ├── profile_screen.dart             # Patient profile, PT/EN, High-Contrast & Logout confirm
│       ├── camera_screen.dart              # CameraX meal capture, demo fallback & AI AnalysisResult
│       ├── manual_entry_screen.dart        # Meal/Correction logging, context tags & >=15U guard
│       ├── trends_screen.dart              # Pinch-to-zoom CGM trends & 24h bar chart
│       ├── medication_screen.dart          # Daily/Weekly/Monthly medication adherence tracker
│       ├── activity_screen.dart            # Steps & Sleep sync (Apple Health / Health Connect)
│       ├── report_screen.dart              # Swipe-to-delete (Undo) logbook & PDF export
│       ├── chat_screen.dart                # Patient real-time chat with image upload & batch delete
│       ├── personal_info_screen.dart       # Firestore-synced personal & diabetes profile editor
│       ├── health_settings_screen.dart     # Validated glucose targets, ICR, ISF & basal settings
│       ├── data_privacy_screen.dart        # Biometrics, password, PDF export & account deletion
│       ├── privacy_policy_screen.dart      # Bilingual GDPR Privacy Policy
│       ├── terms_of_service_screen.dart    # Bilingual Terms of Service & Medical Disclaimer
│       ├── doctor_dashboard.dart           # SmartGlyco Pro triage, SOS, ROC risk & patient search
│       ├── doctor_patient_detail_screen.dart # Full AGP/CGM record, therapy adjust & notes (Mobile/Web)
│       ├── doctor_chat_screen.dart         # Doctor real-time chat, photos & quick clinical notes
│       └── doctor_profile_screen.dart      # Doctor credentials, prefs, PT/EN & logout confirmation
├── web/                                    # Flutter Web entry point, branded favicon & PWA icons
├── android/                                # Android Native Module (Kotlin DSL, SDK 36, Gradle 9.5.0)
├── ios/                                    # iOS Native Module (Xcode / Swift + GlycoWidget)
├── assets/                                 # App icons, splash logo (service_account.json gitignored)
├── firebase.json                           # Firebase Hosting config (build/web + SPA rewrite)
├── pubspec.yaml                            # Dependencies, assets, launcher icons & native splash
├── LICENSE.md                              # Proprietary Academic Evaluation License
└── README.md                               # Project documentation
```

---

<a id="en-prerequisites"></a>
### ⚙️ 9. Prerequisites & Environment Setup

1. **Flutter SDK:** Installed and verified via `flutter doctor` with no critical errors.
2. **Java Development Kit (JDK 21):** Required to match `jvmToolchain(21)` and Gradle 9.5.0:
   ```bash
   flutter config --jdk-dir="C:\Program Files\Java\jdk-21.0.12"
   ```
3. **Android Studio & SDKs:** Install **Android SDK Platform 36** and Build-Tools; test on Android 8.0 (API 26) or higher.
4. **Firebase CLI (for Web Hosting deploys):** Installed on Windows via `winget install --id Google.FirebaseCLI -e`.
5. **Xcode (macOS only):** Required for iOS compilation, CocoaPods (`pod install`), and device signing.
6. **Firebase Config Files:** Ensure `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist` (registered under target `Runner`), and `lib/firebase_options.dart` are present.
   - *(Security Note)* `assets/service_account.json` is excluded via `.gitignore`. All core app features work without it; it is only needed locally to test direct client-side FCM v1 push dispatch.

---

<a id="en-build-run"></a>
### 🚀 10. Build, Run, Web Hosting & Physical Device Deployment

Run these commands from the **project root**:

```bash
# 1. Clean previous build artifacts (recommended after config changes)
flutter clean

# 2. Fetch all Flutter & Dart dependencies
flutter pub get

# 3. Regenerate app icons & Web favicon (if assets/icon.png changes)
dart run flutter_launcher_icons

# 4. Run in debug mode on a connected emulator or physical device
flutter run

# 5. Build Flutter Web release bundle (no stale PWA service worker cache)
flutter build web --release --pwa-strategy=none

# 6. Deploy build/web to Firebase Hosting (project: smartglycoai)
firebase use smartglycoai
firebase deploy --only hosting

# 7. Build Debug or Release APK for Android
flutter build apk --debug
flutter build apk --release

# 8. Build Release IPA for iOS (macOS only)
flutter build ipa --release
```

🌐 **Published Web URL:** `[https://smartglycoai.web.app](https://smartglycoai.web.app)` *(Tip: press `Ctrl + Shift + R` after a deploy to bypass browser favicon/JS cache).*  
📦 **Output APK Path:** `build/app/outputs/flutter-apk/app-release.apk` (or `app-debug.apk`).

#### 📱 Deploying to a Physical Android Device (e.g., Xiaomi / MIUI / HyperOS)
1. Enable **Developer Options** (*Settings → About Phone → Tap OS/MIUI Version 7 times*).
2. Enable **USB Debugging** and **Install via USB** (*On Xiaomi devices, disable "Verify apps over USB" or enable "USB Debugging (Security settings)" to avoid `INSTALL_FAILED_USER_RESTRICTED`*).
3. Connect via USB, verify with `flutter devices`, and run `flutter run` (or sideload the generated `.apk`).

#### 🍏 Deploying to a Physical iPhone (macOS + Xcode)
1. Open **`ios/Runner.xcworkspace`** in Xcode (do not open `.xcodeproj`).
2. Select target **Runner** → **Signing & Capabilities** → select your **Apple ID Team**.
3. Ensure **`GoogleService-Info.plist`** is inside **Runner** with **Target Membership → Runner** checked.
4. Enable **Developer Mode** on iPhone (*Settings → Privacy & Security → Developer Mode*).
5. Run `flutter run` and trust the certificate in *Settings → General → VPN & Device Management*.

---

<a id="en-troubleshooting"></a>
### 🩹 11. Troubleshooting Guide

| Issue / Error Message | Root Cause | Solution |
| :--- | :--- | :--- |
| `[core/no-app] No Firebase App '[DEFAULT]' has been created` (iOS) | `GoogleService-Info.plist` missing from Xcode `Runner` target or `BUNDLE_ID` mismatch. | Open `ios/Runner.xcworkspace` → right-click **Runner** → **Add Files to "Runner"...** → add `GoogleService-Info.plist` with target **Runner** checked → `flutter clean && flutter pub get && flutter run`. |
| Old UI or old favicon still visible after `firebase deploy` | Browser cached previous `main.dart.js` or `favicon.png`. | Build with `--pwa-strategy=none` and perform a hard refresh (`Ctrl + Shift + R`) or open an incognito window. |
| `firebase` command not recognized right after `winget` install | Current PowerShell session hasn't reloaded `PATH`. | Open a new terminal window or invoke `firebase.exe` directly from WinGet Links. |
| Black screen on Android Emulator (`sdk gphone16k x86_64`) | Impeller OpenGLES backend incompatibility on some x86_64 emulators. | Run with Skia fallback: `flutter run --no-enable-impeller`. |
| `Java version 25.x is incompatible with Gradle` / `languageVersion=21` error | System `JAVA_HOME` points to an unsupported JDK. | Set JDK 21 explicitly: `flutter config --jdk-dir="<path-to-jdk-21>"` and run `flutter clean`. |
| `Timeout waiting to lock build logic queue (buildLogic.lock)` | Stuck Gradle daemon holding lock file. | Run `cd android && ./gradlew --stop && cd ..` then re-run. |
| `Manifest merger failed: minSdkVersion cannot be smaller than 26` | `minSdk` in `android/app/build.gradle.kts` is below 26. | Set `minSdk = 26` inside `defaultConfig` in `android/app/build.gradle.kts`. |
| Camera unavailable on Web / Emulator | Browser lacks webcam or denied permission. | Use the built-in **"Use Sample Meal (Demo)"** fallback button inside `CameraScreen`. |

---

<a id="en-roadmap"></a>
### 🗺️ 12. Roadmap & Future Work

- [x] Role-Based Access Control (Doctor & Patient flows), Web Portal Switcher & Smart Startup Router
- [x] Patient Home with CGM + AI IOB Forecast & Responsive 2-Column Desktop Web Layouts (`HomeTab`, `CareTab`, `DoctorDashboard`, `DoctorPatientDetailScreen`)
- [x] Full Clinical Record (`DoctorPatientDetailScreen`) with AGP/CGM target band, GMI, CV%, TIR bar, Therapy Adjustment & Persisted Clinical Notes
- [x] CameraX Meal Capture (with Demo Fallback) & OpenFoodFacts Barcode Scanner
- [x] Context-Aware Bolus Adjustment Tags, Clinical Validators & High-Dose (`>= 15 U`) Haptic Safety Guard
- [x] Predictive Hypoglycemia CGM Alerts (`workmanager` + actionable local notifications) & SOS Emergency Workflow
- [x] Bidirectional Real-Time Firestore Chat (with Camera/Gallery Photos & Multi-Select Delete) & FCM v1 Push Notifications
- [x] Medication Adherence Tracker, Health Connect / Apple Health Sync & Clinical PDF Report Export
- [x] Bilingual Interface (`PT / EN`), Global High-Contrast Accessibility Mode & Stage 6 Heuristic Evaluation Fixes
- [x] Firebase Hosting Web Deployment (`smartglycoai.web.app`), Custom Branded Web Favicon & Android SDK 36 / Gradle 9.5.0 / JDK 21 Modernization
- [ ] Bluetooth Low Energy (BLE) Live Hardware CGM Sensor Streaming (Dexcom / FreeStyle Libre)
- [ ] Production On-Device Computer Vision ML Model for Volumetric Carbohydrate Estimation
- [ ] Production Firebase Authentication & Granular Firestore Security Rules

---

<a id="en-disclaimer"></a>
### 🎓 13. Academic Context, License & Medical Disclaimer

Developed by **Group 6** as part of the **Human-Computer Interaction (IPM 2026/2027)** course at **NOVA School of Science and Technology (NOVA FCT)**.

- **License:** Distributed exclusively under the **Proprietary Academic Evaluation License** — see [`LICENSE.md`](./LICENSE.md) for full terms, restrictions, and evaluation rights.

> ⚠️ **Medical Disclaimer:** SmartGlycoAI is an academic research and software engineering prototype. It is **not a certified medical device** and must **not** be used for real-world clinical diagnosis, insulin dosing, or medical treatment decisions.

---
---

<a id="portugues"></a>
## 🇵🇹 Documentação em Português

### 📖 Índice
1. [Visão Geral do Projeto](#pt-overview)
2. [Funcionalidades e Módulos Principais](#pt-features)
3. [Melhorias Pós-Avaliação Heurística (Etapa 6 de IPM)](#pt-stage6)
4. [Contas de Teste e Guião de Avaliação (QA)](#pt-test-accounts)
5. [Arquitetura do Sistema e Fluxo de Dados](#pt-architecture)
6. [Esquema da Base de Dados (Cloud Firestore)](#pt-database)
7. [Stack Tecnológica e Matriz de Compatibilidade](#pt-tech-stack)
8. [Estrutura do Repositório](#pt-structure)
9. [Pré-requisitos e Configuração do Ambiente](#pt-prerequisites)
10. [Compilação, Execução, Web Hosting e Instalação em Dispositivos](#pt-build-run)
11. [Guia de Resolução de Problemas (Troubleshooting)](#pt-troubleshooting)
12. [Roadmap e Trabalho Futuro](#pt-roadmap)
13. [Contexto Académico, Licença e Aviso Médico](#pt-disclaimer)

---

<a id="pt-overview"></a>
### 🎯 1. Visão Geral do Projeto

A **SmartGlycoAI** é uma aplicação móvel e web multiplataforma desenvolvida em **Flutter** e **Firebase**, concebida para modernizar a autogestão da **Diabetes Tipo 1** e a colaboração em tempo real entre pacientes e profissionais de saúde. A gestão da Diabetes Tipo 1 exige monitorização contínua da glicemia, contagem rigorosa de hidratos de carbono, cálculo de bólus sensível ao contexto, prevenção proativa de hipoglicemias e acompanhamento médico constante.

O sistema organiza-se em dois ambientes sincronizados na nuvem por perfil:
- **Área do Paciente (`SmartGlycoAI`):** Simplifica a monitorização diária CGM com previsão IA baseada na Insulina Ativa (IOB), registo de bólus sensível ao contexto com validação clínica estrita, análise fotográfica de refeições, leitura de códigos de barras (OpenFoodFacts), controlo de medicação, sincronização de Atividade & Sono, exportação de relatórios PDF, botão de emergência SOS e chat médico em tempo real.
- **Portal Clínico (`SmartGlyco Pro`):** Disponibiliza aos endocrinologistas um painel de triagem em tempo real (com layouts responsivos de 2 colunas na Web e vista otimizada em mobile) para alertas SOS, deteção preditiva de risco (ROC), pesquisa de doentes, ficha clínica completa AGP/CGM, ajuste de parâmetros terapêuticos, notas de consulta e gestão sincronizada de marcações.

🌐 **Aplicação Web (Firebase Hosting):** [https://smartglycoai.web.app/](https://smartglycoai.web.app/)  
🌐 **Site do Projeto (Etapas 1–6 de IPM):** [https://smartglycoai.vercel.app/](https://smartglycoai.vercel.app/)

---

<a id="pt-features"></a>
### ✨ 2. Funcionalidades e Módulos Principais

#### 🔐 Controlo de Acesso Baseado em Funções (RBAC), Arranque Inteligente e Portal Web
- **Router Inteligente (`SplashScreen`):** Verifica a sessão guardada (`isLoggedIn`, `currentUserId`), garante o *seed* automático das contas de demonstração no Firestore (`seedDemoUsersIfMissing`) e valida a proteção biométrica antes de encaminhar para **LockScreen**, **DoctorDashboard**, **MainNavigator**, **LoginScreen** ou **OnboardingScreen**.
- **Alternância de Portal na Web:** Na Web, o `LoginScreen` oferece um seletor explícito **Portal Médico / Área Paciente** (e suporta rotas `/doctor` ou `#/medico`), além de registo completo de novas contas no Firestore (**Criar Conta**) e fluxo Google Sign-In.

#### 🩺 Módulo Clínico — SmartGlyco Pro (Vista da Médica)
- **Painel de Triagem em Tempo Real (`DoctorDashboard`):**
  - *Streams* em tempo real no Cloud Firestore para **Alertas SOS Urgentes** (`sos_alerts` com ações **Ligar**, **Chat SOS** e **Resolver**) e **Pacientes & Consultas** (`appointments`).
  - **Indicadores Clínicos Web:** Contadores em tempo real de **SOS Ativos**, **Risco Hipo (ROC)** calculado por `GlycemicRocTrend` e **Consultas**.
  - **Pesquisa e Gestão Não-Destrutiva:** Filtro instantâneo por nome, data ou tipo de consulta; etiquetas de resumo pré-consulta (`Glicemia + seta ROC`, `TIR%`, `Hipos`, `Bólus ≥15U`, `Contexto`); separação explícita com confirmação entre **Cancelar Consulta** e **Eliminar Doente**.
- **Ficha Clínica Completa (`DoctorPatientDetailScreen`):**
  - **Gráfico AGP / CGM:** Faixa alvo clínica sombreada (70–180 mg/dL), pontos codificados por cor (`<70` vermelho, `70–180` turquesa, `>180` âmbar), seletores temporais (`3h`, `6h`, `12h`, `24h`, `7d`, `30d`) e *pinch-to-zoom* / *pan* com reposição rápida.
  - **Métricas Clínicas e Padrão 24h:** Cálculo automático de **Glicemia Média**, **GMI / HbA1c Estimada**, **Variabilidade (CV%)**, barra de distribuição **TIR** e gráfico de barras de **Padrão Horário (24h)**.
  - **Parâmetros Terapêuticos e Notas Clínicas:** Diálogo interativo para ajustar **Rácio I:C**, **ISF**, **Alvo Glicémico** e **Insulina Basal Diária** (gravado no Firestore e notificado automaticamente no chat), além de **Notas Clínicas da Consulta** persistidas e histórico de **Últimos Bólus & Refeições**.
  - **Gestão Sincronizada de Consultas:** Remarcação e cancelamento diretos na ficha clínica, mantendo o doente visível na lista com etiqueta `Cancelada` e notificando-o via chat e push.
- **Perfil Médico (`DoctorProfileScreen`):** Acessível na `AppBar` tanto do `DoctorDashboard` como do `DoctorPatientDetailScreen`; inclui cédula profissional (`OM-54892`), preferências no Firestore (**Alertas SOS Prioritários** e **Disponível para Teleconsulta**), alternância **PT/EN**, **Modo Alto Contraste**, documentos legais e **Terminar Sessão** com diálogo de confirmação.

#### 📊 Área do Paciente, Segurança de Bólus e Análise Glicémica
- **Ecrã Principal (`HomeTab`):** Leitura em destaque da glicemia atual, variação na última hora, curva CGM com **Previsão IA** tracejada baseada na Insulina Ativa ($\Delta G = \text{IOB} \times \text{ISF}$), layout Web em 2 colunas com gradientes de cor consistentes, grelha de indicadores e lembrete de Próxima Medicação.
- **Botão Flutuante (`+`) Arrastável (`MainNavigator`):** Pode ser arrastado para qualquer zona do ecrã, adaptando automaticamente a direção de abertura do menu (`SpeedDial`) e o lado das etiquetas.
- **Registo Manual Inteligente (`ManualEntryScreen`):**
  - Dois modos (**Refeição** e **Correção**) com cartões explicativos e validação clínica em tempo real (`Hidratos: 1–500g`, `Insulina: 0–100U`, `Glicemia: 20–600 mg/dL`, `ICR: 1–150`, `ISF: 5–400`).
  - **Ajuste Automático por Contexto:** Recálculo imediato do bólus com etiquetas — **🤒 Doente / 😤 Stress (`+20%`)** e **🏋️ Pós-Treino / 🏃 Ativo (`-20%`)**.
  - **Alerta de Segurança (≥ 15.0 U):** Vibração háptica dupla e diálogo de confirmação para prevenir sobredosagens acidentais.
- **Diário e Nutrição (`DiaryTab` & `DiaryDetailScreen`):** Pesquisa por alimento ou etiqueta, gráfico circular de macronutrientes (**Calorias**, **Proteína**, **Hidratos**, **Gorduras**), edição com animação *Hero* e leitura de código de barras.
- **Tendências, Medicação, Atividade e Relatório PDF:**
  - `TrendsScreen`: Gráfico CGM com *pinch-to-zoom* e *pan* (`3h/6h/12h/24h/7d/30d`), cartões estatísticos e padrão diário 24h.
  - `MedicationScreen`: Vistas Hoje / Semana / Mês, registo por toque sincronizado com o diário, bloqueio de edição de dias passados e banner dinâmico de Próxima Dose.
  - `ActivityScreen`: Sincronização de **Passos** e **Sono** via Apple Health / Google Health Connect (`health`), gráficos de ritmo horário e ciclos de sono, Meta de Descanso e impacto na sensibilidade ISF.
  - `ReportScreen`: Eliminação por deslize (*swipe-to-delete*) com botão **ANULAR (Undo)** durante 5 segundos e exportação completa de **Relatório Clínico em PDF** (`pdf` + `printing`).
- **Centro de Saúde e Chat Bidirecional (`CareTab`, `ChatScreen`, `DoctorChatScreen`):**
  - Botão de emergência **SOS** com confirmação prévia, registo em `sos_alerts`, envio para o chat e push prioritário FCM.
  - Cartão único **Próxima Consulta** para marcar, remarcar e cancelar em tempo real com a Dra. Joana, resumo de **Tendência Glicémica** e **Protocolo Diário**.
  - Chat em tempo real com envio de **fotografias (Câmara / Galeria)** visualizáveis em ecrã inteiro, modelo de **Orientação Clínica Rápida** (médica) e seleção múltipla por pressão longa para apagar mensagens.
- **Alertas Preditivos de Hipoglicemia:** Tarefa periódica em segundo plano (`workmanager`, a cada 15 min) com notificação local acionável (**"🧃 Registar 15g Sumo"**) e simulação imediata na app (sino na `AppBar` ou pressão longa no valor de glicemia).

#### 📷 Visão Computacional e Leitura de Códigos de Barras
- **Análise de Refeições IA (`CameraScreen` & `AnalysisResultScreen`):** Captura nativa CameraX com modo alternativo (**Usar Refeição Exemplo (Demo)**) quando a câmara está indisponível ou sem permissão (ex.: browsers desktop), permitindo editar o nome e os hidratos detetados com recálculo imediato da insulina sugerida.
- **Leitor de Códigos de Barras (`mobile_scanner`):** Consulta direta à API **OpenFoodFacts**, preenchendo automaticamente nome do produto, hidratos por 100g e dose de insulina.

#### ♿ Acessibilidade, Idioma e Polimento Multiplataforma
- **Bilinguismo Instantâneo (`PT / EN`):** Tradução global (`tr(pt, en)`) em todos os ecrãs, diálogos, notificações e relatórios PDF.
- **Modo de Alto Contraste Global:** Fundo preto puro (`#000000`), contornos espessos e texto a amarelo (`#FFD600`) / branco, concebido para utilizadores com baixa visão ou retinopatia diabética.
- **Adaptação Nativa por Plataforma:** Efeito *Liquid Glass* exclusivo para iOS (`AdaptiveGlassContainer`), superfícies escuras de elevada legibilidade no Android/Web, favicon e ícones PWA personalizados (`flutter_launcher_icons`) e widget nativo (`GlycoWidget`).

---

<a id="pt-stage6"></a>
### 🧪 3. Melhorias Pós-Avaliação Heurística (Etapa 6 de IPM)

Na sequência da Avaliação Heurística da Etapa 5 e dos testes multiplataforma, foram aplicadas as seguintes correções em commits incrementais separados:

| Área | Problema Identificado | Heurística Aplicada | Solução Implementada |
| :--- | :--- | :--- | :--- |
| **`CareTab`** | Redundância na marcação de consultas (*Book Visit* no cartão da médica duplicava o cartão *Next Visit*). | Estética e Design Minimalista / Consistência | Removido o botão duplicado (*Enviar Mensagem* expandido a largura total) e centralizada a marcação/gestão no cartão *Próxima Consulta*. |
| **Layouts Web (`HomeTab`, `CareTab`, `DoctorPatientDetailScreen`)** | Os layouts verticais mobile esticavam os cartões em quadrados gigantes e achatavam o gráfico CGM no desktop. | Estética e Design Minimalista / Flexibilidade e Eficiência | Implementados layouts responsivos de 2 colunas na Web (`kIsWeb && maxWidth >= 700px` com `ConstrainedBox`) mantendo os gradientes da app sem alterar o mobile. |
| **Sincronização Firestore e Cancelamento (`DoctorDashboard`, `DoctorPatientDetailScreen`, `CareTab`)** | IDs de documentos inconsistentes desincronizavam consultas e podiam confundir cancelamento com eliminação do paciente. | Visibilidade do Estado do Sistema / Prevenção de Erros | Unificada toda a escrita/leitura pelo `patientId` único com flags `status` e `isCancelled`; cancelar notifica via chat/push e mantém o doente listado com etiqueta `Cancelada`. |
| **`DoctorProfileScreen`** | Tocar em *Terminar Sessão* saía imediatamente sem pedir confirmação. | Prevenção de Erros / Controlo do Utilizador | Adicionado diálogo de confirmação (`AlertDialog`) antes de limpar a sessão e regressar ao login. |
| **`DoctorPatientDetailScreen`** | Sem acesso rápido ao perfil médico dentro da ficha clínica do paciente. | Consistência e Padrões | Adicionado o avatar de atalho para `DoctorProfileScreen` na `AppBar`, alinhado com o `DoctorDashboard`. |
| **Identidade Web (`web/`)** | O separador do browser mostrava o ícone padrão do Flutter em vez do logótipo da SmartGlycoAI. | Correspondência com o Mundo Real | Configurado `flutter_launcher_icons` para gerar permanentemente `web/favicon.png` e ícones PWA a partir de `assets/icon.png`. |

---

<a id="pt-test-accounts"></a>
### 🔑 4. Contas de Teste e Guião de Avaliação (QA)

Todas as contas de demonstração pré-carregadas partilham a palavra-passe `1234` (também é possível criar novas contas de paciente em **Criar Conta**):

| Perfil | Nome Completo | Email | Atalho de Login | Password | Interface de Destino |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Médica** | Dra. Joana Sílvia | `joana@smartglyco.pt` | `medica` | `1234` | Dashboard Clínico (`DoctorDashboard`) |
| **Paciente** | João Antunes | `joao@smartglyco.pt` | `joao` | `1234` | Área do Paciente (`MainNavigator`) |
| **Paciente** | Maria Silva | `maria@smartglyco.pt` | `maria` | `1234` | Área do Paciente (`MainNavigator`) |

#### 🧪 Cenários Recomendados para Demonstração e QA
1. **Rotina Diária do Paciente e Acessibilidade (`joao` / `1234`):**
   - Explorar o **Início** (2 colunas na Web, vertical em Mobile), tocar no **sino** (ou pressão longa no valor de glicemia) para disparar o **Alerta Preditivo** e registar 15g de correção.
   - Arrastar o botão **`+`**, testar o **Registo Manual** com **Doente/Stress (`+20%`)** ou doses **≥ 15 U** (Alerta de Segurança) e testar **Analisar Refeição** (câmara ou modo exemplo).
   - No **Perfil**, alternar **PT / EN** e ativar o **Modo Alto Contraste**; gerar e exportar o **Relatório PDF** em **Relatório Semanal**.
2. **Centro de Saúde e SOS (`joao` / `1234`):**
   - Em **Saúde**, tocar em **Próxima Consulta** para marcar/remarcar/cancelar com a Dra. Joana e testar o botão **SOS** com diálogo de confirmação.
3. **Triagem Médica e Ficha Clínica (`medica` / `1234`):**
   - Verificar o **Alerta SOS** ativo e os indicadores no **DoctorDashboard**, pesquisar por **João Antunes** e abrir a sua **Ficha Clínica**.
   - Fazer zoom/pan no gráfico **AGP/CGM**, ajustar **Parâmetros Terapêuticos**, guardar **Notas Clínicas** e **Remarcar / Cancelar** a consulta (validando a sincronização imediata no ecrã do João e no **Chat**).
   - Abrir o **Perfil Médico** pelo avatar da `AppBar` e validar o diálogo de confirmação no **Terminar Sessão**.

> **Nota:** Estas credenciais são documentadas exclusivamente para fins de avaliação académica, inspeção heurística e testes de qualidade (QA).

---

<a id="pt-architecture"></a>
### 🏗️ 5. Arquitetura do Sistema e Fluxo de Dados

```mermaid
flowchart TB
    subgraph Client["📱 Aplicação Móvel e Web SmartGlycoAI (Flutter / Dart)"]
        Splash["🚀 Router de Arranque, Biometria e Portal"]
        DocUI["🩺 Dashboard Médico, Ficha Clínica, Chat e Perfil"]
        PatUI["📊 Início, Diário, Saúde, Tendências, Medicação e Atividade"]
        Cam["📷 CameraX, Fallback Demo e Leitor OpenFoodFacts"]
        PDF["📄 Gerador de Relatório Clínico PDF"]
        BG["⏱️ Workmanager CGM e Notificações Locais"]
        Native["⚙️ Camada Nativa (Kotlin / Swift / GlycoWidget)"]
    end

    subgraph Cloud["☁️ Cloud e APIs Externas"]
        Firestore[("🔥 Cloud Firestore\n(users, appointments, sos_alerts, chat_*)")]
        Hosting["🌐 Firebase Hosting\n(smartglycoai.web.app)"]
        FCM["🔔 Firebase Cloud Messaging v1\n(Notificações Push Bidirecionais)"]
        OFF["🥗 API OpenFoodFacts\n(Informação Nutricional)"]
    end

    subgraph Device["📲 Serviços Nativos do Dispositivo"]
        Health["❤️ Health Connect / Apple Health"]
        Bio["🔒 Biometria e SharedPreferences"]
    end

    Splash -->|Perfil Médica| DocUI
    Splash -->|Perfil Paciente| PatUI
    DocUI <-->|Streams em Tempo Real e CRUD| Firestore
    PatUI <-->|Sincronização, SOS e Chat| Firestore
    DocUI <-->|Envio / Receção Push| FCM
    PatUI <-->|Envio / Receção Push| FCM
    PatUI --> Cam
    PatUI --> PDF
    Cam -->|Consulta Nutricional| OFF
    Client --> BG
    Client --> Native
    Client -.->|Build Web Estático| Hosting
    Native <--> Health
    Native <--> Bio
```

---

<a id="pt-database"></a>
### 🔥 6. Esquema da Base de Dados (Cloud Firestore)

#### Coleção: `appointments/{patientId}`
Os IDs de documento correspondem ao `patientId` (ex.: `paciente_joao`, `paciente_maria`), garantindo uma única fonte de verdade sincronizada entre as vistas da médica e do paciente.

```json
{
  "patientId": "paciente_joao",
  "patientName": "João Antunes",
  "initials": "JA",
  "date": "04/12/2026",
  "time": "9:30 AM",
  "type": "Seguimento Trimestral",
  "status": "scheduled",
  "isCancelled": false,
  "isCompleted": false,
  "doctorNotes": "Manter rácio I:C e vigiar pós-almoço.",
  "clinicalSummary": {
    "icRatio": 12,
    "isf": 50,
    "targetGlucose": 110,
    "basalUnits": 18,
    "tirPercent": 82,
    "recentHypos": 1,
    "highBolusCount": 0,
    "lastGlucose": 112,
    "trendArrow": "→",
    "contextNote": "Estável após almoço",
    "doctorNotes": "Manter rácio I:C e vigiar pós-almoço."
  },
  "updatedBy": "Dra. Joana Sílvia",
  "updatedAt": "FieldValue.serverTimestamp()"
}
```

#### Coleção: `sos_alerts/{patientId}`
Armazena alertas de emergência SOS ativos apresentados em tempo real no `DoctorDashboard`.
- Campos: `patientId`, `patientName`, `initials`, `glucose`, `message`, `active` (`boolean`), `timestamp`.

#### Coleção: `users/{userId}`
Armazena dados de perfil, preferências clínicas e tokens push dos dispositivos (`medica_joana`, `paciente_joao`, `paciente_maria` ou novas contas `paciente_*`).
- Campos: `name`, `email`, `password`, `phone`, `dob`, `diabetesType`, `diagnosisYear`, `role` (`"doctor"` | `"patient"`), `initials`, `icr`, `isf`, `fcmToken`, `sosPushEnabled`, `teleconsultAvailable`, `updatedAt`.

#### Coleções: `chat_{patientId}` (ex.: `chat_paciente_joao`)
Armazena mensagens bidirecionais em tempo real (ordenadas por `timestamp` descendente), incluindo imagens opcionais codificadas em Base64.
- Campos: `text` (`string`), `imageBase64` (`string`, opcional), `senderId` (`string`), `timestamp` (`FieldValue.serverTimestamp()`).

---

<a id="pt-tech-stack"></a>
### 🛠️ 7. Stack Tecnológica e Matriz de Compatibilidade

| Camada | Tecnologia / Especificação | Versão / Alvo |
| :--- | :--- | :--- |
| **Framework UI** | Flutter (Material 3) | Última Estável |
| **Linguagem Principal** | Dart | `^3.11.1` |
| **Alojamento Web** | Firebase Hosting (`smartglycoai`) | `build/web` SPA Rewrite |
| **Nativo Android** | Kotlin + Kotlin DSL (`.kts`) | Kotlin `2.4.x` |
| **Nativo iOS** | Swift + CocoaPods / Xcode | iOS 13+ |
| **Backend Cloud** | Firebase Core (`^5.1.0`), Cloud Firestore (`^7.1.0`), FCM (`^17.1.0`) | NoSQL Tempo Real e Push v1 |
| **Gráficos, PDF e Média** | `fl_chart`, `pdf`, `printing`, `camera`, `mobile_scanner`, `image_picker`, `lottie` | Multiplataforma |
| **Java Runtime (Build)** | OpenJDK / Oracle JDK | **JDK 21** (`jvmToolchain(21)`) |
| **Gradle Wrapper** | Gradle | **9.5.0** |
| **Android Gradle Plugin** | AGP | **9.1.1+** (recomendado `9.3.1`) |
| **Android SDKs** | `compileSdk` / `targetSdk` / `minSdk` | **36** / **36** / **26** |
| **Desugaring** | `com.android.tools:desugar_jdk_libs` | **2.1.5** |
| **Pacote Android** | `applicationId` / `namespace` | `com.example.smart_glyco_ai` |
| **Bundle ID iOS** | `PRODUCT_BUNDLE_IDENTIFIER` | `com.example.smartGlycoAi` |

> **Porquê `minSdk = 26` e `compileSdk = 36`?**  
> O plugin `health` exige obrigatoriamente a API Android 26 (Android 8.0) como versão mínima, enquanto os plugins mais recentes do ecossistema Flutter (`camera_android_camerax`, `mobile_scanner`, `local_auth_android`, `share_plus`, entre outros) requerem compilação com o Android SDK 36.

---

<a id="pt-structure"></a>
### 📂 8. Estrutura do Repositório

```text
IPM-6-APP/
├── lib/                                    # Código-fonte principal Flutter / Dart
│   ├── main.dart                           # Ponto de entrada, Firebase e Workmanager
│   ├── firebase_options.dart               # Configuração Firebase multiplataforma
│   ├── app_data.dart                       # Estado global, validadores, IOB, PT/EN e seed demo
│   ├── constants.dart                      # Constantes de cor do tema escuro
│   ├── adaptive_glass.dart                 # Vidro translúcido iOS vs sólido Android/Web
│   ├── fcm_notification_service.dart       # Envio Push FCM v1 e registo de tokens
│   ├── startup_screens.dart                # Splash, Biometria, Onboarding, Login e Registo
│   ├── main_navigator.dart                 # Barra inferior, botão '+' arrastável e alertas
│   └── screens/                            # Ecrãs da aplicação por perfil
│       ├── home_screen.dart                # CGM + Previsão IA (Mobile e Web 2 colunas)
│       ├── diary_screen.dart               # Nutrição, pesquisa, código de barras e detalhe
│       ├── care_screen.dart                # SOS, médica, calendário e protocolo (Mobile/Web)
│       ├── profile_screen.dart             # Perfil, PT/EN, Alto Contraste e confirmação Logout
│       ├── camera_screen.dart              # Câmara CameraX, fallback demo e Análise IA
│       ├── manual_entry_screen.dart        # Refeição/Correção, etiquetas e alerta >=15U
│       ├── trends_screen.dart              # Gráfico CGM com pinch-to-zoom e padrão 24h
│       ├── medication_screen.dart          # Controlo de medicação (Hoje / Semana / Mês)
│       ├── activity_screen.dart            # Passos e Sono (Apple Health / Health Connect)
│       ├── report_screen.dart              # Histórico com deslize (Anular) e exportação PDF
│       ├── chat_screen.dart                # Chat do paciente com fotos e seleção múltipla
│       ├── personal_info_screen.dart       # Edição de perfil sincronizada com o Firestore
│       ├── health_settings_screen.dart     # Alvos de glicemia, ICR, ISF e basal validados
│       ├── data_privacy_screen.dart        # Biometria, password, PDF e eliminação de conta
│       ├── privacy_policy_screen.dart      # Política de Privacidade RGPD (PT/EN)
│       ├── terms_of_service_screen.dart    # Termos de Serviço e Aviso Médico (PT/EN)
│       ├── doctor_dashboard.dart           # SmartGlyco Pro: triagem, SOS, ROC e pesquisa
│       ├── doctor_patient_detail_screen.dart # Ficha AGP/CGM, terapia e notas (Mobile/Web)
│       ├── doctor_chat_screen.dart         # Chat médico com fotos e orientações rápidas
│       └── doctor_profile_screen.dart      # Perfil médico, preferências e confirmação Logout
├── web/                                    # Entrada Web, favicon e ícones PWA personalizados
├── android/                                # Módulo Nativo Android (Kotlin DSL, SDK 36, Gradle 9.5.0)
├── ios/                                    # Módulo Nativo iOS (Xcode / Swift + GlycoWidget)
├── assets/                                 # Ícones e splash logo (service_account.json no .gitignore)
├── firebase.json                           # Configuração Firebase Hosting (build/web + rewrite SPA)
├── pubspec.yaml                            # Dependências, assets, launcher icons e native splash
├── LICENSE.md                              # Licença Proprietária de Avaliação Académica
└── README.md                               # Documentação do projeto
```

---

<a id="pt-prerequisites"></a>
### ⚙️ 9. Pré-requisitos e Configuração do Ambiente

1. **Flutter SDK:** Instalado e validado com `flutter doctor` sem erros críticos.
2. **Java Development Kit (JDK 21):** Obrigatório para compatibilidade com `jvmToolchain(21)` e Gradle 9.5.0:
   ```bash
   flutter config --jdk-dir="C:\Program Files\Java\jdk-21.0.12"
   ```
3. **Android Studio e SDKs:** Instalar **Android SDK Platform 36** e Build-Tools; testar em Android 8.0 (API 26) ou superior.
4. **Firebase CLI (para deploy Web):** Instalada no Windows via `winget install --id Google.FirebaseCLI -e`.
5. **Xcode (apenas macOS):** Necessário para compilação iOS, CocoaPods (`pod install`) e assinatura digital.
6. **Ficheiros Firebase:** Garantir `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist` (registado no target `Runner`) e `lib/firebase_options.dart`.
   - *(Nota de Segurança)* `assets/service_account.json` está excluído do Git via `.gitignore`. Todas as funcionalidades correm sem ele; só é necessário localmente caso se teste o envio direto de notificações push FCM v1 a partir do cliente.

---

<a id="pt-build-run"></a>
### 🚀 10. Compilação, Execução, Web Hosting e Instalação em Dispositivos

Execute os comandos na **pasta raiz** do projeto:

```bash
# 1. Limpar ficheiros temporários de builds anteriores (recomendado após alterações)
flutter clean

# 2. Descarregar todas as dependências Flutter / Dart
flutter pub get

# 3. Regenerar ícones da app e favicon Web (caso assets/icon.png seja alterado)
dart run flutter_launcher_icons

# 4. Correr em modo debug no emulador ou telemóvel ligado por USB
flutter run

# 5. Compilar a versão Web para produção (sem cache antiga de service worker)
flutter build web --release --pwa-strategy=none

# 6. Publicar build/web no Firebase Hosting (projeto: smartglycoai)
firebase use smartglycoai
firebase deploy --only hosting

# 7. Gerar APK de Debug ou Release para Android
flutter build apk --debug
flutter build apk --release

# 8. Gerar IPA de Release para iOS (apenas macOS)
flutter build ipa --release
```

🌐 **URL Web Publicado:** `[https://smartglycoai.web.app](https://smartglycoai.web.app)` *(Dica: após um deploy, pressionar `Ctrl + Shift + R` no browser para limpar a cache do favicon e do bundle JS).*  
📦 **Localização do APK gerado:** `build/app/outputs/flutter-apk/app-release.apk` (ou `app-debug.apk`).

#### 📱 Instalação num Telemóvel Android Físico (ex.: Xiaomi / MIUI / HyperOS)
1. Ativar as **Opções de Programador** (*Definições → Acerca do telefone → Tocar 7 vezes na versão do SO/MIUI*).
2. Ativar **Depuração USB** e **Instalar via USB** (*Em dispositivos Xiaomi, desativar "Verificar apps via USB" ou ativar "Depuração USB (Definições de segurança)" para evitar `INSTALL_FAILED_USER_RESTRICTED`*).
3. Ligar por cabo USB, confirmar com `flutter devices` e executar `flutter run` (ou instalar o `.apk` manualmente).

#### 🍏 Instalação num iPhone Físico (macOS + Xcode)
1. Abrir **`ios/Runner.xcworkspace`** no Xcode (não abrir o `.xcodeproj`).
2. Selecionar o target **Runner** → **Signing & Capabilities** → associar a **Apple ID Team**.
3. Confirmar que **`GoogleService-Info.plist`** está dentro da pasta **Runner** com **Target Membership → Runner** marcado.
4. No iPhone, ativar o **Modo de Programador** (*Definições → Privacidade e Segurança → Modo de Programador*).
5. Executar `flutter run` e confiar no certificado em *Definições → Geral → VPN e Gestão de Dispositivos*.

---

<a id="pt-troubleshooting"></a>
### 🩹 11. Guia de Resolução de Problemas (Troubleshooting)

| Erro / Mensagem | Causa Raiz | Solução |
| :--- | :--- | :--- |
| `[core/no-app] No Firebase App '[DEFAULT]' has been created` (iOS) | `GoogleService-Info.plist` não registado no target `Runner` ou `BUNDLE_ID` incompatível. | Abrir `ios/Runner.xcworkspace` → botão direito em **Runner** → **Add Files to "Runner"...** → adicionar `GoogleService-Info.plist` com target **Runner** marcado → `flutter clean && flutter pub get && flutter run`. |
| Interface antiga ou favicon antigo após `firebase deploy` | Cache agressiva do browser em `main.dart.js` ou `favicon.png`. | Compilar com `--pwa-strategy=none` e fazer *hard refresh* (`Ctrl + Shift + R`) ou abrir em janela anónima. |
| Comando `firebase` não reconhecido após instalar via `winget` | A sessão atual do PowerShell ainda não recarregou o `PATH`. | Abrir uma nova janela de terminal ou invocar diretamente `firebase.exe` na pasta de links do WinGet. |
| Ecrã preto no emulador Android (`sdk gphone16k x86_64`) | Incompatibilidade do motor gráfico Impeller (OpenGLES) em alguns emuladores x86_64. | Correr com fallback Skia: `flutter run --no-enable-impeller`. |
| `Java version 25.x is incompatible with Gradle` / erro `languageVersion=21` | `JAVA_HOME` aponta para uma versão incompatível do JDK. | Configurar explicitamente o JDK 21: `flutter config --jdk-dir="<caminho-para-jdk-21>"` e correr `flutter clean`. |
| `Timeout waiting to lock build logic queue (buildLogic.lock)` | Um daemon do Gradle encravou e manteve o ficheiro bloqueado. | Executar `cd android && ./gradlew --stop && cd ..` e voltar a compilar. |
| `Manifest merger failed: minSdkVersion cannot be smaller than 26` | `minSdk` em `android/app/build.gradle.kts` está abaixo de 26. | Definir `minSdk = 26` dentro de `defaultConfig` em `android/app/build.gradle.kts`. |
| Câmara indisponível na Web / Emulador | Navegador sem webcam ou permissão recusada. | Utilizar o botão integrado **"Usar Refeição Exemplo (Demo)"** na `CameraScreen`. |

---

<a id="pt-roadmap"></a>
### 🗺️ 12. Roadmap e Trabalho Futuro

- [x] Controlo de Acesso Baseado em Funções (Médica e Paciente), Seletor de Portal Web e Router de Arranque
- [x] Ecrã Principal com CGM + Previsão IA (IOB) e Layouts Web Responsivos em 2 Colunas (`HomeTab`, `CareTab`, `DoctorDashboard`, `DoctorPatientDetailScreen`)
- [x] Ficha Clínica Completa (`DoctorPatientDetailScreen`) com faixa alvo AGP/CGM, GMI, CV%, barra TIR, Ajuste Terapêutico e Notas Clínicas
- [x] Captura de Refeições CameraX (com Fallback Demo) e Leitor de Códigos de Barras (OpenFoodFacts)
- [x] Etiquetas de Ajuste de Bólus, Validadores Clínicos e Alerta Háptico de Segurança (`>= 15 U`)
- [x] Alertas Preditivos CGM (`workmanager` + notificações locais acionáveis) e Fluxo de Emergência SOS
- [x] Chat Bidirecional no Firestore (com Fotos Câmara/Galeria e Eliminação em Lote) e Notificações Push FCM v1
- [x] Controlo de Medicação, Sincronização Health Connect / Apple Health e Exportação de Relatório Clínico em PDF
- [x] Interface Bilingue (`PT / EN`), Modo de Alto Contraste Global e Correções da Avaliação Heurística (Etapa 6)
- [x] Deploy Web no Firebase Hosting (`smartglycoai.web.app`), Favicon Personalizado e Modernização Android (SDK 36 / Gradle 9.5.0 / JDK 21)
- [ ] Integração Bluetooth Low Energy (BLE) em Tempo Real com Sensores CGM (Dexcom / FreeStyle Libre)
- [ ] Modelo de Visão Computacional *On-Device* para Estimativa Volumétrica Automática de Hidratos
- [ ] Firebase Authentication em Produção e Regras de Segurança Granulares no Firestore

---

<a id="pt-disclaimer"></a>
### 🎓 13. Contexto Académico, Licença e Aviso Médico

Desenvolvido pelo **Grupo 6** no âmbito da unidade curricular de **Interação Pessoa-Máquina (IPM 2026/2027)** na **NOVA School of Science and Technology (NOVA FCT)**.

- **Licença:** Distribuído exclusivamente sob a **Licença Proprietária de Avaliação Académica** — consultar [`LICENSE.md`](./LICENSE.md) para os termos completos, restrições e condições de avaliação.

> ⚠️ **Aviso Médico:** A SmartGlycoAI é um protótipo académico de engenharia de software e investigação. **Não constitui um dispositivo médico certificado** e **não deve** ser utilizada para diagnóstico clínico real, cálculo de dosagem de insulina ou decisões terapêuticas.
