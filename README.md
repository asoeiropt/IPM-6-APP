<div align="center">

# 🧬 SmartGlycoAI 📱

**Cross-Platform Clinical Decision Support & Type 1 Diabetes Management Application**  
*Aplicação Multiplataforma de Apoio à Decisão Clínica e Gestão da Diabetes Tipo 1*

<p>
  <a href="https://smartglycoai.web.app/">
    <img src="https://img.shields.io/badge/Firebase%20Hosting-smartglycoai.web.app-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" alt="Firebase Hosting" />
  </a>
  <a href="https://smartglycoai.vercel.app/">
    <img src="https://img.shields.io/badge/Web%20Portal-smartglycoai.vercel.app-0070f3?style=for-the-badge&logo=vercel&logoColor=white" alt="Web Portal" />
  </a>
  <img src="https://img.shields.io/badge/Flutter-Cross--Platform-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Firebase-Firestore%20%26%20FCM-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" alt="Firebase" />
  <img src="https://img.shields.io/badge/Android-API%2026%2B%20(SDK%2036)-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android" />
  <img src="https://img.shields.io/badge/iOS-Swift%20%2F%20Xcode-000000?style=for-the-badge&logo=apple&logoColor=white" alt="iOS" />
  <img src="https://img.shields.io/badge/Gradle-9.5.0%20KTS-02303A?style=for-the-badge&logo=gradle&logoColor=white" alt="Gradle" />
  <a href="./LICENSE.md">
    <img src="https://img.shields.io/badge/License-Proprietary%20Academic%20Evaluation-b91c1c?style=for-the-badge" alt="License" />
  </a>
</p>

<p>
  <b>🌐 Language / Idioma:</b><br/>
  <a href="#english"><b> English Version</b></a> &nbsp;|&nbsp; <a href="#portugues"><b>🇵🇹 Versão em Português</b></a>
</p>

</div>

---

<a id="english"></a>
##  English Documentation

### 📖 Table of Contents
1. [Project Overview & Vision](#en-overview)
2. [Core Features & Modules](#en-features)
3. [Test Accounts & Evaluation Walkthrough](#en-test-accounts)
4. [System Architecture & Data Flow](#en-architecture)
5. [Firebase Cloud Firestore Schema](#en-database)
6. [Tech Stack & Build Compatibility Matrix](#en-tech-stack)
7. [Repository Structure](#en-structure)
8. [Prerequisites & Environment Setup](#en-prerequisites)
9. [Build, Run, Web Hosting & Physical Device Deployment](#en-build-run)
10. [Troubleshooting Guide](#en-troubleshooting)
11. [Roadmap & Future Work](#en-roadmap)
12. [Academic Context, License & Medical Disclaimer](#en-disclaimer)

---

<a id="en-overview"></a>
### 🎯 1. Project Overview & Vision

**SmartGlycoAI** is a cross-platform mobile and web application built with **Flutter** designed to modernize **Type 1 Diabetes** self-management and doctor–patient collaboration. Managing Type 1 Diabetes requires continuous synchronization between glycemic trends, carbohydrate estimation, insulin therapy adjustments, proactive safety alerts, and clinical follow-up.

SmartGlycoAI bridges this gap through a unified, role-based ecosystem:
- **For Patients:** Streamlines daily glucose tracking, multi-timeframe analytics, context-aware insulin bolus logging with safety thresholds, barcode nutritional lookup, meal photo capture, predictive hypoglycemia alerts, and direct clinical messaging.
- **For Healthcare Professionals:** Provides a real-time clinical dashboard synced with **Firebase Cloud Firestore** and **Firebase Cloud Messaging (FCM)** to monitor patients, reschedule appointments instantaneously, and send push notifications.

🌐 **Live Web Deployment (Firebase Hosting):** [https://smartglycoai.web.app/](https://smartglycoai.web.app/)  
🌐 **Companion Web Portal:** [https://smartglycoai.vercel.app/](https://smartglycoai.vercel.app/)

---

<a id="en-features"></a>
### ✨ 2. Core Features & Modules

#### 🔐 Role-Based Access Control (RBAC) & Smart Startup Routing
- Smart `SplashScreen` startup router checking persisted session state (`isLoggedIn`, `currentUserId`) and biometric lock preferences before routing to **LockScreen**, **Doctor Dashboard**, **Patient Workspace**, or **Login/Onboarding**.
- Supports simulated multi-role authentication, quick-login aliases, Sign Up flow, and Google Sign-In UI flow.

#### 🩺 Clinical Module (Doctor View)
- **Real-Time Appointment Management:** Powered by Cloud Firestore `StreamBuilder`, reflecting schedule updates instantaneously across clients.
- **Interactive Rescheduling Bottom Sheet:** Allows doctors to select new dates and time slots with immediate cloud persistence (`date` and `time` updates) and visual feedback via top snackbar notifications.
- **Patient Overview & Clinical Follow-Up:** Quick access to patient summaries, consultation status (`isCompleted`), and consultation type.
- **Real-Time Clinical Chat & Push Notifications:** Dedicated messaging channel with bidirectional **FCM push notifications** (foreground banners and background/closed-app alerts).

#### 📊 Patient Module, Bolus Safety & Analytics
- **Multi-Timeframe Glucose Charts:** Dedicated interactive chart views supporting **1-Day**, **3-Day**, and **1-Month** glycemic trend analysis with active insulin (**IOB**) tracking.
- **Smart Manual Logging (`ManualEntryScreen`):**
  - Supports **Meal** and **Correction** entries.
  - **Context-Aware Insulin Adjustment:** Automatic bolus recalculation using contextual tags — **🤒 Sick / 😤 Stress (`+20%`)** and **🏋️ Post-Workout / 🏃 Active (`-20%`)**.
  - **High-Dose Safety Guard:** Triggers double heavy haptic feedback and a high-visibility confirmation alert for doses **≥ 15.0 U** to prevent accidental severe hypoglycemia.
- **Predictive Hypoglycemia Alerts (CGM):**
  - Background periodic CGM task (`workmanager`, every 15 minutes) that triggers actionable local notifications (**"🧃 Log 15g Juice"**) when simulated glucose drops below `70 mg/dL`.
  - One-tap in-app alert simulation accessible via the top-bar bell icon.

#### 📷 Computer Vision & Nutritional Scanning
- **Meal Photo Capture:** Native Android CameraX integration (`camera_android_camerax`) with proper lifecycle management (`init`/`dispose`) for meal capture and carbohydrate estimation workflows.
- **Barcode Scanner:** Fast nutritional product scanning (`mobile_scanner`) integrated directly with the **OpenFoodFacts API**, auto-filling product name, carbohydrates per 100g, and recalculated insulin dose.

#### ♿ Accessibility, Localization & Native OS Integrations
- **Instant Bilingual Support (`PT / EN`):** Real-time language switching between Portuguese and English from the login screen or Profile tab.
- **High-Contrast Accessibility Mode:** Dedicated black-and-yellow high-contrast UI theme toggleable in *Profile* for visually impaired users.
- **Health Data Aggregation:** Integration with **Android Health Connect** and **Apple Health** via the `health` plugin.
- **Biometric Security:** Local device authentication (`local_auth`) for Fingerprint / Face ID app lock.
- **Home Screen Widgets & Background Services:** iOS/Android widgets (`GlycoWidget` / `home_widget`), local notifications (`flutter_local_notifications`), runtime permissions (`permission_handler`), and local persistence (`shared_preferences`).

---

<a id="en-test-accounts"></a>
### 🔑 3. Test Accounts & Evaluation Walkthrough

To facilitate testing, heuristic evaluation (IPM Stage 5), and RBAC demonstration, the app includes pre-configured demo accounts. All accounts share the same password (`1234`):

| Role | Full Name | Email | Quick Login Alias | Password | Routed Interface |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Doctor** | Dra. Joana Silvia | `joana@smartglyco.pt` | `medica` | `1234` | Clinical Dashboard (`doctor_dashboard.dart`) |
| **Patient** | João Antunes | `joao@smartglyco.pt` | `joao` | `1234` | Patient Workspace (`MainNavigator`) |
| **Patient** | Maria Silva | `maria@smartglyco.pt` | `maria` | `1234` | Patient Workspace (`MainNavigator`) |

#### 🧪 Suggested Evaluation & QA Test Scenarios
1. **Test Doctor Real-Time Cloud Sync & Notifications:**
  - Log in with `medica` (or `joana@smartglyco.pt`) and password `1234`.
  - Open the appointments list showing **João Antunes** and **Maria Silva** fetched live from Cloud Firestore.
  - Tap an appointment card to open the rescheduling Bottom Sheet, choose a new date and time, and tap **Confirm Appointment**.
  - Verify the confirmation banner appears and the updated `date` / `time` reflects immediately in the UI and Firebase Console.
2. **Test Patient Dashboard, Charts & Predictive Alerts:**
  - Log in with `joao` (or `maria`) and password `1234`.
  - Inspect the **Home** dashboard and tap the **bell icon** (top right) to trigger a simulated **Predictive Hypoglycemia Alert**.
  - Explore the **1-Day / 3-Day / 1-Month** glucose charts and **Diary / Care / Chat** tabs.
3. **Test Smart Manual Logging, Barcode & Safety Guard:**
  - Tap the **`+`** button (bottom right) and open **Manual Log** (or **Analyze Meal**).
  - Enter carbs (e.g., `60 g`), toggle **Sick / Stress** (`+20%`) or **Post-Workout** (`-20%`), and observe live insulin recalculation.
  - Enter a dose `>= 15 U` and tap **Save Log** to verify the haptic **Safety Alert** confirmation dialog.
  - Test the barcode scanner icon against any packaged food product (OpenFoodFacts lookup).
4. **Test Accessibility & Localization:**
  - Switch between **PT / EN** (top bar or *Profile*) and toggle **High-Contrast Mode** in *Profile* to evaluate visual accessibility across screens.

> **Note:** These demo credentials are intentionally documented in this repository exclusively for academic evaluation, heuristic inspection, and QA.

---

<a id="en-architecture"></a>
### 🏗️ 4. System Architecture & Data Flow

```mermaid
flowchart TB
    subgraph Client["📱 SmartGlycoAI Mobile & Web App (Flutter / Dart)"]
        Splash["🚀 Smart Splash / Biometric Router"]
        DocUI["🩺 Doctor Dashboard & Chat"]
        PatUI["📊 Patient Home, Diary, Care & Manual Entry"]
        Cam["📷 CameraX & OpenFoodFacts Barcode Scanner"]
        BG["⏱️ Workmanager CGM Alerts & Local Notifications"]
        Native["⚙️ Native Layer (Kotlin / Swift / GlycoWidget)"]
    end

    subgraph Cloud["☁️ Cloud & External APIs"]
        Firestore[("🔥 Firebase Cloud Firestore\n(Appointments, Users & Chat)")]
        Hosting["🌐 Firebase Hosting\n(smartglycoai.web.app)"]
        FCM["🔔 Firebase Cloud Messaging\n(Real-Time Push Notifications)"]
        OFF["🥗 OpenFoodFacts API\n(Nutritional Data)"]
    end

    subgraph Device["📲 Device OS Services"]
        Health["❤️ Health Connect / Apple Health"]
        Bio["🔒 Biometrics & SharedPreferences"]
    end

    Splash -->|Doctor Role| DocUI
    Splash -->|Patient Role| PatUI
    DocUI <-->|StreamBuilder / Real-Time CRUD| Firestore
    PatUI <-->|Sync & Messaging| Firestore
    DocUI <-->|Push Dispatch / Receive| FCM
    PatUI <-->|Push Dispatch / Receive| FCM
    PatUI --> Cam
    Cam -->|Barcode Lookup| OFF
    Client --> BG
    Client --> Native
    Client -.->|Static Web Bundle| Hosting
    Native <--> Health
    Native <--> Bio
