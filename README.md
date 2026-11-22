# RigMaster: Guitar Tone Dialer

[![Flutter](https://img.shields.io/badge/Flutter-3.47.5-02569B?logo=flutter)](https://flutter.dev)
[![Platforms](https://img.shields.io/badge/Platforms-iOS%20%7C%20Android-green.svg)](https://antonijevic.rs)
[![MATE AI](https://img.shields.io/badge/AI-Powered%20by%20MATE-6366F1?logo=openai)](https://ai.antonijevic.rs)
[![Offline Ready](https://img.shields.io/badge/Offline-100%25%20Ready-blue.svg)](#-hybrid-tone-engine--ai-cascade)
[![License: MIT](https://img.shields.io/badge/License-MIT-amber.svg)](LICENSE)

Stop guessing knob positions. **RigMaster** is your personal guitar rig engineer — dialing the exact control positions on your physical amplifier, guitar, and effect pedals for any song, band, or genre.

Available for **iOS** (App Store & TestFlight) and **Android** (Google Play).  
Official website: [https://antonijevic.rs](https://antonijevic.rs)

---

## 🎸 Key Features

### 1. Dual AI & Algorithmic Tone Engine
RigMaster uses a 3-tier cascade to calculate dial positions in seconds:
1. **Tier 1 — MATE AI Agent Platform (`openrouter/~google/gemini-flash-latest`)**:
   - Advanced agentic tone assistant connected to the MATE AI platform.
   - Evaluates artist-specific nuances, specific live eras (e.g. *Pink Floyd Pulse 1994* vs. *Pompeii 1971*), pickup DC resistance, and pedal staging interactions.
2. **Tier 2 — Direct Gemini API Fallback (`gemini-flash-latest`)**:
   - Automatic fallback if the primary MATE agent is unreachable.
3. **Tier 3 — Deterministic Algorithmic Modeler (100% Offline)**:
   - Works fully offline without an internet connection or API keys.
   - Mathematically models amplifier tone stacks (Fender / Marshall / Vox / High-Gain), pickup inductance, and gain staging (e.g. Tight Clean Boost with TS9 in front of High-Gain preamp).

### 2. Physical-Style Interactive Rotary Knobs
- Custom high-precision rotary knobs matching the look and feel of real guitar equipment.
- Direct numerical value readouts (0.0–10.0 or hardware-specific scales), notch indicators, active switches, and channel selectors.
- Dial your physical gear exactly as displayed on the screen.

### 3. Gear Garage (Personal Rig Inventory)
- Starts with a clean, empty garage so you build your own rig.
- Built-in catalog of over **70+ legendary instruments and hardware**:
  - **Guitars**: Fender Stratocaster & Telecaster, Gibson Les Paul, SG & ES-335, Ibanez RG, PRS Custom, Single-Coil, Humbucker, P90, and Coil-Split configurations.
  - **Amps**: Boss Katana, Marshall Plexi / JCM800 / DSL, Fender Twin Reverb / Deluxe Reverb / Blues Junior, Vox AC30, Mesa Boogie Dual Rectifier, Peavey 5150 / 6505, Orange Rockerverb, Roland JC-120.
  - **Pedals**: Ibanez Tube Screamer TS9, Klon Centaur, Boss DS-1 / BD-2 / SD-1, Electro-Harmonix Big Muff / Small Clone, ProCo Rat, Dunlop CryBaby Wah, Boss DD-3 / RE-20 Space Echo, MXR Carbon Copy / Phase 90, Compressor, and 10-band EQ.
- **Custom Equipment**: Add custom boutique amps, modded pedals, or custom-wired guitars with user-defined control layouts.

### 4. Playing Environment Compensation
A tone dialed for bedroom practice will sound harsh and piercing at gig volume due to Fletcher-Munson loudness curves. RigMaster auto-compensates for:
- 🛏️ **Bedroom**: Low master volume, tight presence, adjusted preamp saturation.
- 🥁 **Rehearsal**: Mid-frequency punch to cut through acoustic drums and cymbals.
- 🏟️ **Live Gig**: Reduced preamp gain, higher master headroom, optimized power amp saturation.
- 🎙️ **Studio Recording**: Neutral microphone placement simulation and balanced frequency spectrum.

### 5. Multi-Section Song Rigs
Songs aren't played with just one static sound. Presets provide distinct, tailored settings across:
- **Intro / Verse**: Clean or edge-of-breakup voicing, neck/middle pickups.
- **Chorus / Main Riff**: Saturated rhythm tone, bridge humbucker, tight low end.
- **Solo / Lead**: Boost pedal engaged, delay mix raised, mid-boost for vocal-like sustain.

### 6. Private & Offline Ready
- No mandatory accounts, logins, or telemetry.
- Your gear inventory and saved presets are stored locally on your device (`SharedPreferences`).

---

## 🏛️ Project Architecture

```
rig_master/
├── android/                         # Android native project & deployment configs
│   ├── app/build.gradle.kts         # SDK 35, keystore configuration
│   └── deploy.env.example           # Google Play credentials example
├── ios/                             # iOS native project & export configs
│   ├── Runner/                      # Swift runner, app icons, bundle identifiers
│   └── deploy.env.example           # App Store Connect API credentials example
├── mate_agent/
│   ├── rig_master_agent.json        # Legacy v1 MATE AI Agent config (kept for older builds)
│   └── rig_master_agent_v2.json     # Token-optimized v2 MATE AI Agent config (Gemini Flash Latest)
├── marketing/
│   ├── store-listing.json           # Localized ASO texts across 5 languages
│   └── screenshots/out/             # iPhone 6.9", iPad 13", and Play Store screenshots
├── tool/                            # Automation & deployment scripts
│   ├── asc_listing.py               # App Store Connect API metadata & screenshot uploader
│   ├── asc_submit.py                # TestFlight promotion & review submitter
│   ├── play_listing.py              # Google Play Developer API v3 listing uploader
│   ├── play_promote.py              # Play Console track promotion utility
│   ├── promote.sh                   # Unified promotion orchestrator
│   └── upload_listings.sh           # Master store asset deployment script
├── lib/
│   ├── constants/
│   │   └── gear_catalog.dart        # 70+ built-in guitars, amps, pedals catalog
│   ├── models/
│   │   ├── gear_item.dart           # GearItem, ControlDefinition, ControlType
│   │   └── rig_preset.dart          # SongRigPreset, RigSection, KnobSetting
│   ├── services/
│   │   ├── i18n_service.dart        # Multi-language engine (SR, EN, DE, FR, ES)
│   │   ├── storage_service.dart     # Local gear & preset persistence
│   │   └── tone_engine_service.dart # MATE AI, Gemini & Algorithmic tone engine
│   ├── widgets/
│   │   ├── about_help_sheet.dart    # About modal ("Powered by MATE") & Help Guide
│   │   ├── gear_setup_card.dart     # Expandable gear section cards
│   │   └── rotary_knob.dart         # Interactive physical-style rotary knob widget
│   ├── screens/
│   │   ├── home_screen.dart         # Tone Finder, Environment selector, Preset generation
│   │   ├── gear_garage_screen.dart  # My Gear Garage & catalog browser
│   │   └── preset_detail_screen.dart# Full section view & rotary controls display
│   ├── theme.dart                   # RigColors dark amplifier aesthetic theme
│   └── main.dart                    # Application entry point
└── test/
    ├── widget_test.dart             # Unit tests for models, tone engine & i18n
    └── integration_test/
        ├── mate_live_test.dart      # Live round-trip MATE AI integration test
        └── store_screenshots_test.dart # Automated screenshot capture suite
```

---

## 🤖 MATE AI Agent Integration

RigMaster integrates with the **MATE platform** via an autonomous agent (`rig_master_agent_v2`):
- **Model**: `openrouter/~google/gemini-flash-latest`
- **Agent Config**: [mate_agent/rig_master_agent_v2.json](file:///Users/ivanantonijevic/development/rig_master/mate_agent/rig_master_agent_v2.json) (legacy v1: [rig_master_agent.json](file:///Users/ivanantonijevic/development/rig_master/mate_agent/rig_master_agent.json))
- **Endpoint**: `https://ai.antonijevic.rs/v1/chat/completions`

The agent returns structured JSON obeying the complete physical constraints of the guitarist's specific gear:
```json
{
  "songTitle": "Comfortably Numb",
  "artist": "Pink Floyd",
  "environment": "bedroom",
  "gainStagingStrategy": "Overdrive acts as clean transparent boost into Hiwatt-style clean headroom...",
  "signalChain": ["Stratocaster", "Tube Screamer TS9", "Boss DD-3 Delay", "Boss Katana 50"],
  "sections": [...]
}
```

---

## 🛠️ Development & Local Setup

### Prerequisites
- [Flutter SDK](https://flutter.dev) (Dart `^3.7.0`) via `fvm` or system Flutter.
- Xcode 16+ (for iOS builds) / Android Studio & SDK 35 (for Android builds).

### Environment Configuration
1. Clone the repository:
   ```bash
   git clone https://github.com/antiv/rig_master.git
   cd rig_master
   ```

2. Create your `.env` file from the template:
   ```bash
   cat << 'EOF' > .env
   # MATE AI Platform
   MATE_BASE_URL="https://ai.antonijevic.rs"
   MATE_AGENT_NAME="rig_master_agent_v2"
   MATE_TOKEN="your_mate_personal_access_token"

   # Gemini API Fallback (Optional)
   GEMINI_API_KEY="your_gemini_api_key"
   EOF
   ```

3. Install dependencies:
   ```bash
   fvm flutter pub get
   ```

4. Run the app:
   ```bash
   fvm flutter run --dart-define-from-file=.env
   ```

---

## 🧪 Testing & Quality Assurance

### Unit Tests
Verify model serialization, ToneEngine algorithms, environment gain-staging, and multi-language translations:
```bash
fvm flutter test
```

### Static Analysis
```bash
fvm flutter analyze
```

### Live MATE AI Integration Test
Run a live round-trip test against the MATE agent:
```bash
fvm flutter test integration_test/mate_live_test.dart --dart-define-from-file=.env
```

---

## 📦 Build & Store Deployment

Automated shell scripts handle version bumping, release compilation, obfuscation, signing, and direct store uploads.

### Android (Google Play)
```bash
./deploy.sh                          # Build release AAB (bumps patch version)
./deploy.sh --upload --track internal# Build & upload directly to Google Play Internal track
./deploy.sh --upload --track production # Upload directly for Production review
./deploy.sh apk                      # Build universal APK for manual sideloading
```

### iOS (App Store & TestFlight)
```bash
./deploy_ios.sh                      # Archive, export IPA, and upload to TestFlight via altool
./deploy_ios.sh --no-bump            # Upload without bumping version
```

### Store Listings & Localized Screenshots
Upload localized titles, descriptions, promotional texts, keywords, 7 phone screenshots, 7 iPad screenshots, and 1024×500 feature graphics via API:
```bash
# Dry run (verify character limits and screenshot paths without uploading)
./tool/upload_listings.sh --dry-run

# Live upload to both stores
./tool/upload_listings.sh

# Single store uploads
./tool/upload_listings.sh --android
./tool/upload_listings.sh --ios
```

### Production Promotion
Promote tested builds from internal testing to production:
```bash
./tool/promote.sh --dry-run          # Inspect plan
./tool/promote.sh                    # Promote on Google Play & App Store
```

---

## 🌐 Supported Languages (ASO)

RigMaster is fully localized into 5 languages:
- 🇬🇧 **English** (`en-US`)
- 🇷🇸 **Serbian** (`sr` / `hr` on App Store)
- 🇩🇪 **German** (`de-DE`)
- 🇫🇷 **French** (`fr-FR`)
- 🇪🇸 **Spanish** (`es-ES`)

---

## 📄 License & Credits

- **Developer**: Ivan Antonijević ([antonijevic.rs](https://antonijevic.rs))
- **AI Core**: Powered by **MATE AI Platform** ([ai.antonijevic.rs](https://ai.antonijevic.rs))
- **License**: MIT License. See [LICENSE](LICENSE) for details.
