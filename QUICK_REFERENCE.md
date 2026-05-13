# 📋 Wild Guard Projects - Quick Reference Guide

## 📱 Project Summary at a Glance

### 1. **CHANYA APP** (Wild Guard Mobile)
**Location**: `./chanya app/`

| Aspect | Details |
|--------|---------|
| **Type** | Mobile Application |
| **Language** | Dart/Flutter |
| **Platforms** | iOS, Android, macOS, Windows, Linux, Web |
| **Backend** | Supabase (PostgreSQL) |
| **Key Purpose** | Field officer incident reporting & alerts |
| **Main Features** | - Real-time incident reports<br>- Officer location tracking<br>- Push notifications<br>- Photo/video uploads<br>- Interactive maps |

**Key Files**:
```
chanya app/
├── lib/main.dart              ← App entry point
├── lib/supabase_config.dart   ← Backend config
├── lib/screens/               ← UI pages
├── lib/services/              ← Business logic
├── lib/models/                ← Data models
├── pubspec.yaml               ← Dependencies
└── README.md                  ← Full documentation
```

**GitHub Repo Name**: `wild-guard-mobile`

---

### 2. **GMODEL** (Gunshot Detection AI)
**Location**: `./GModel/GModel/`

| Aspect | Details |
|--------|---------|
| **Type** | Machine Learning Model |
| **Language** | Python |
| **Framework** | TensorFlow / Keras |
| **Audio Format** | 16 kHz mono WAV/MP3/OGG |
| **Key Purpose** | Detect gunshots in audio streams |
| **Model Type** | Binary CNN (Gunshot vs Background) |

**Key Files**:
```
GModel/
├── training/
│   ├── train.py              ← Training script
│   └── config.py             ← Hyperparameters
├── inference/
│   ├── predict.py            ← Single prediction
│   ├── batch_predict.py      ← Batch processing
│   └── realtime.py           ← Real-time inference
├── requirements.txt          ← Python packages
├── preprocessing_config.json ← Audio settings
└── README.md                 ← Full documentation
```

**GitHub Repo Name**: `wild-guard-ml`

---

### 3. **GSDS** (IoT Sensor System)
**Location**: `./GSDS_NEW/`

| Aspect | Details |
|--------|---------|
| **Type** | IoT Firmware / Hardware |
| **Language** | C++ / Arduino |
| **Boards** | ESP8266, ESP32, Arduino |
| **Sensors** | Motion, Audio, Temperature, GPS |
| **Communication** | WiFi, MQTT, LoRaWAN |
| **Key Purpose** | Environmental monitoring & detection |

**Key Files**:
```
GSDS_NEW/
├── GSDS01/
│   ├── GSDS01.ino            ← Main sketch
│   ├── config.h              ← Configuration
│   ├── sensors/              ← Sensor drivers
│   └── communications/       ← MQTT/WiFi code
├── Authentication.txt        ← Credentials (gitignored)
├── circuit_diagrams/         ← Hardware schematics
└── README.md                 ← Full documentation
```

**GitHub Repo Name**: `wild-guard-iot`

---

### 4. **WILD GUARD ADMIN** (Admin Dashboard)
**Location**: `./Wild Guard AI - ADMIN/Wild Guard AI - ADMIN/`

| Aspect | Details |
|--------|---------|
| **Type** | Web Application |
| **Language** | TypeScript / React |
| **Build Tool** | Vite |
| **Styling** | Tailwind CSS + shadcn UI |
| **Key Purpose** | System admin & operations control |
| **Main Features** | - Real-time dashboards<br>- Incident management<br>- Officer tracking<br>- Device monitoring<br>- Analytics & reports |

**Key Files**:
```
Wild Guard AI - ADMIN/Wild Guard AI - ADMIN/
├── src/
│   ├── main.tsx              ← React entry
│   ├── pages/                ← Dashboard pages
│   ├── components/           ← UI components
│   ├── services/             ← API integration
│   └── hooks/                ← Custom React hooks
├── package.json              ← Dependencies
├── vite.config.ts            ← Build config
├── tailwind.config.ts        ← Styling config
└── README.md                 ← Full documentation
```

**GitHub Repo Name**: `wild-guard-admin`

---

## 🔗 System Architecture Overview

```
                    ┌─────────────────────┐
                    │   Supabase (Cloud)  │
                    │  PostgreSQL Backend │
                    └──────────┬──────────┘
                               │
        ┌──────────────────────┼──────────────────────┐
        │                      │                      │
        ▼                      ▼                      ▼
    ┌─────────┐          ┌──────────┐          ┌──────────┐
    │ Mobile  │          │  Admin   │          │ IoT Sensor
    │ App     │          │Dashboard │          │  (GSDS)
    │(Flutter)│          │(React)   │          │ (Arduino)
    └──┬──────┘          └──┬───────┘          └──┬───────┘
       │                    │                     │
       └────────────────┬───┴─────────────────────┘
                        │
                   ┌────▼──────┐
                   │  GModel   │
                   │  (ML/AI)  │
                   │TensorFlow │
                   └───────────┘
```

---

## 📊 Technologies at a Glance

| Project | Language | Framework | Key Tech |
|---------|----------|-----------|----------|
| Mobile | Dart | Flutter | Supabase, Maps, Notifications |
| ML | Python | TensorFlow | Keras, Librosa, NumPy |
| IoT | C++ | Arduino | ESP32, MQTT, WiFi |
| Admin | TypeScript | React | Vite, Tailwind, shadcn |

---

## 🚀 Quick Start Commands

### Mobile App
```bash
cd "chanya app"
flutter pub get
flutter run
```

### ML Model
```bash
cd "GModel/GModel"
python -m venv .venv312
source .venv312/bin/activate
pip install -r requirements.txt
python -m training.train --epochs 80
```

### IoT (GSDS)
```bash
cd GSDS_NEW
# Open GSDS01/GSDS01.ino in Arduino IDE
# Upload to ESP32 via USB
```

### Admin Dashboard
```bash
cd "Wild Guard AI - ADMIN/Wild Guard AI - ADMIN"
npm install
npm run dev
```

---

## 📁 File Tree Overview

```
c:\Users\ASUS\Desktop\project source codes\
│
├── README.md                          ← Main ecosystem guide
├── GIT_SETUP_GUIDE.md                 ← GitHub setup instructions
├── QUICK_REFERENCE.md                 ← This file
│
├── chanya app/                        📱 MOBILE APP
│   ├── lib/                           Main source code
│   ├── android/                       Android native
│   ├── ios/                           iOS native
│   ├── pubspec.yaml                   Dependencies
│   └── README.md                      Documentation
│
├── GModel/                            🤖 ML MODEL
│   └── GModel/
│       ├── training/                  Training scripts
│       ├── inference/                 Inference code
│       ├── requirements.txt           Python packages
│       └── README.md                  Documentation
│
├── GSDS_NEW/                          🔌 IOT SYSTEM
│   ├── GSDS01/                        Arduino sketch
│   ├── circuit_diagrams/              Hardware schematics
│   ├── Authentication.txt             Credentials
│   └── README.md                      Documentation
│
└── Wild Guard AI - ADMIN/             💼 ADMIN DASHBOARD
    └── Wild Guard AI - ADMIN/
        ├── src/                       React source
        ├── package.json               Dependencies
        ├── vite.config.ts             Build config
        └── README.md                  Documentation
```

---

## 🔐 Important Credentials Location

⚠️ **GITIGNORED FILES** (Not in Git, local only):

| Project | File | Contains |
|---------|------|----------|
| Mobile | `lib/supabase_config.dart` | Supabase URL, API key |
| Mobile | `.env` | Sensitive environment variables |
| ML | `GModel/.env` | Python environment config |
| IoT | `GSDS_NEW/Authentication.txt` | WiFi, MQTT credentials |
| Admin | `.env` | Supabase keys, API URLs |

**Always add to .gitignore before pushing!**

---

## 📚 Documentation Locations

- **Main Guide**: [README.md](./README.md)
- **Mobile App**: [chanya app/README.md](./chanya%20app/README.md)
- **ML Model**: [GModel/GModel/README.md](./GModel/GModel/README.md)
- **IoT System**: [GSDS_NEW/README.md](./GSDS_NEW/README.md)
- **Admin Dashboard**: [Wild Guard AI - ADMIN/README.md](./Wild%20Guard%20AI%20-%20ADMIN/Wild%20Guard%20AI%20-%20ADMIN/README.md)
- **Git Setup**: [GIT_SETUP_GUIDE.md](./GIT_SETUP_GUIDE.md)

---

## 🔄 Dependency Chain

```
┌─────────────────────────────┐
│  Mobile App (Frontend)      │ ← Uses Supabase SDK
│  GModel (Optional)          │    to communicate
│  Admin Dashboard (Frontend) │    with backend
└────────────────────┬────────┘
                     │
                     ▼
        ┌────────────────────────┐
        │  Supabase (Backend)    │
        │  - PostgreSQL Database │
        │  - Auth               │
        │  - Real-time API      │
        └────────────┬───────────┘
                     │
       ┌─────────────┼─────────────┐
       │             │             │
       ▼             ▼             ▼
    ┌──────┐   ┌─────────┐   ┌──────────┐
    │ Data │   │ GModel  │   │ Analytics│
    │Store │   │ Results │   │ & Logs   │
    └──────┘   └─────────┘   └──────────┘
```

---

## 🎯 Common Use Cases

### "I want to report an incident"
→ Use **Mobile App** (Flutter)
- Open app → Click "New Incident" → Upload photos → Submit

### "I need to train the gunshot detection model"
→ Use **GModel** (Python/TensorFlow)
- Prepare audio dataset (16kHz mono)
- Run `python -m training.train`
- Export model to SavedModel or Keras format

### "I want to deploy a sensor in the field"
→ Use **GSDS** (Arduino/ESP32)
- Upload firmware to device
- Configure WiFi in `config.h`
- Device automatically sends data to Supabase

### "I need to monitor all incidents"
→ Use **Admin Dashboard** (React)
- Login with admin credentials
- View real-time dashboards
- Manage incidents and officers

---

## ✅ Project Readiness Checklist

- ✅ **Code**: All source code present and organized
- ✅ **Documentation**: Comprehensive README files for each project
- ✅ **Dependencies**: Listed in pubspec.yaml, requirements.txt, package.json
- ✅ **.gitignore**: Created for each project type
- ✅ **Structure**: Clear file organization
- ✅ **Comments**: Key functions documented

**Ready for GitHub? YES!** ✅

---

## 🔗 GitHub Repository Template

When creating repositories, use this naming and description:

### wild-guard-mobile
- **Type**: Public Repository
- **Description**: Wild Guard - Cross-platform Flutter mobile app for wildlife protection with real-time incident reporting and officer management
- **Topics**: flutter, mobile-app, wildlife-protection, dart, supabase

### wild-guard-ml
- **Type**: Public Repository
- **Description**: GModel - TensorFlow CNN for real-time gunshot detection using mel-spectrograms
- **Topics**: machine-learning, tensorflow, audio-classification, python, cnn

### wild-guard-iot
- **Type**: Public Repository
- **Description**: GSDS - Arduino-based IoT sensor system for environmental monitoring and wildlife protection
- **Topics**: arduino, iot, esp32, mqtt, sensor-system, c++

### wild-guard-admin
- **Type**: Public Repository
- **Description**: Wild Guard Admin Dashboard - React TypeScript admin panel for monitoring incidents and managing operations
- **Topics**: react, typescript, admin-panel, dashboard, vite, tailwind-css

---

## 💡 Pro Tips

1. **Clone all repos locally** for easier development:
   ```bash
   for repo in mobile ml iot admin; do
     git clone https://github.com/YOUR_USERNAME/wild-guard-$repo.git
   done
   ```

2. **Use branch protection** on `main` branch
3. **Enable GitHub Actions** for automated testing
4. **Add collaborators** for team development
5. **Keep .env files local**, never push credentials
6. **Write meaningful commit messages** for clarity
7. **Create issues** for bugs and feature requests
8. **Use pull requests** for code review

---

## 📞 Quick Troubleshooting

| Problem | Solution |
|---------|----------|
| Git not configured | Run `git config --global user.name "Name"` |
| Push rejected | Ensure `.gitignore` is set, check file sizes |
| Can't clone | Check SSH keys or use HTTPS with token |
| Permission denied | Update GitHub SSH keys or PAT |
| File too large | Use Git LFS for files >100MB |

---

## 🎓 Learning Resources

- **Flutter**: [flutter.dev/docs](https://flutter.dev/docs)
- **TensorFlow**: [tensorflow.org](https://www.tensorflow.org)
- **Arduino**: [arduino.cc](https://www.arduino.cc)
- **React**: [react.dev](https://react.dev)
- **Supabase**: [supabase.com/docs](https://supabase.com/docs)
- **Git**: [git-scm.com/book](https://git-scm.com/book)

---

**Document Version**: 1.0
**Last Updated**: May 2025
**Status**: ✅ Ready for GitHub
