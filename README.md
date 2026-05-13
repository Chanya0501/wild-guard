# Wild Guard - Complete Wildlife Protection System 🦁🛡️

A comprehensive, **monorepo** solution for wildlife protection, monitoring, and incident management. This single repository contains all components of the Wild Guard ecosystem: mobile app, ML model, IoT sensors, and admin dashboard.

## 🌍 What is Wild Guard?

Wild Guard is an integrated system designed to protect wildlife by enabling:
- **Real-time incident reporting** by field officers
- **Automated threat detection** using machine learning
- **Environmental monitoring** via IoT sensor networks
- **System-wide management** through an admin dashboard

All components work together seamlessly with a shared Supabase backend.

---

## 📦 Monorepo Structure

All projects are in **one repository** with the following organization:

```
wild-guard/
├── mobile/                    📱 Flutter Mobile App
│   ├── lib/                  Source code
│   ├── android/              Android native
│   ├── ios/                  iOS native
│   ├── pubspec.yaml          Dependencies
│   └── README.md             Documentation
│
├── ml/                        🤖 TensorFlow ML Model
│   ├── training/             Training scripts
│   ├── inference/            Inference code
│   ├── requirements.txt       Python packages
│   └── README.md             Documentation
│
├── iot/                       🔌 Arduino IoT System
│   ├── GSDS01/               Arduino sketch
│   ├── circuit_diagrams/     Hardware schematics
│   ├── sensors/              Sensor drivers
│   └── README.md             Documentation
│
├── admin/                     💼 React Admin Dashboard
│   ├── src/                  React source
│   ├── package.json          Dependencies
│   ├── vite.config.ts        Build config
│   └── README.md             Documentation
│
├── README.md                  This file
├── QUICK_REFERENCE.md         Quick lookup
├── .gitignore                 Global ignore rules
└── .github/                   CI/CD workflows (optional)
```

---

## 🎯 Projects Overview

## 🎯 Projects Overview

### 1. 📱 **Mobile App** (`/mobile`)
**Flutter cross-platform application for field officers**

Enables officers in the field to:
- Report incidents with photos/videos
- Receive real-time alerts
- View interactive maps
- Track operations
- Manage offline data with automatic sync

**Tech**: Flutter, Dart, Supabase, Maps API, Notifications  
**Platforms**: iOS, Android, macOS, Windows, Linux, Web  
**→ [Mobile App README](./mobile/README.md)**

---

### 2. 🤖 **ML Model** (`/ml`)
**TensorFlow CNN for gunshot detection**

Machine learning model that:
- Analyzes audio streams in real-time
- Detects gunshots vs background noise
- Runs on edge devices (IoT, mobile)
- Provides fast inference with high accuracy
- Integrates with mobile and admin apps

**Tech**: Python, TensorFlow, Keras, Librosa  
**Input**: 16 kHz mono audio  
**Output**: Binary classification (gunshot/background)  
**→ [ML Model README](./ml/README.md)**

---

### 3. 🔌 **IoT Sensors** (`/iot`)
**Arduino/ESP32 sensor system**

Autonomous sensor deployment for:
- Environmental monitoring (temperature, humidity)
- Motion and vibration detection
- Real-time audio analysis
- Wireless data transmission
- Battery-optimized operation

**Tech**: Arduino, C++, ESP32, MQTT, WiFi/LoRaWAN  
**Sensors**: PIR Motion, Audio, DHT22, GPS, SD Card  
**Backend**: MQTT → Supabase  
**→ [IoT System README](./iot/README.md)**

---

### 4. 💼 **Admin Dashboard** (`/admin`)
**React TypeScript web application**

System management and monitoring interface:
- Real-time incident dashboard
- Officer and device management
- Analytics and reporting
- User role management
- Data visualization

**Tech**: React, TypeScript, Vite, Tailwind CSS, shadcn UI  
**Framework**: Supabase for backend  
**Deployment**: Vercel, Netlify, or custom server  
**→ [Admin Dashboard README](./admin/README.md)**

---

## 🏗️ System Architecture

```
┌─────────────────────────────────────────────────────┐
│                 Wild Guard System                   │
├─────────────────────────────────────────────────────┤
│                                                     │
│  ┌──────────────────┐  ┌──────────────────┐       │
│  │ Mobile App       │  │ Admin Dashboard  │       │
│  │ (Flutter)        │  │ (React)          │       │
│  └────────┬─────────┘  └────────┬─────────┘       │
│           │                     │                  │
│           └──────────┬──────────┘                  │
│                      │                             │
│              ┌───────▼────────┐                    │
│              │    Supabase    │                    │
│              │ (PostgreSQL)   │                    │
│              └───────┬────────┘                    │
│                      │                             │
│        ┌─────────────┼─────────────┐              │
│        │             │             │              │
│  ┌──────────┐  ┌───────────┐  ┌──────────┐      │
│  │GSDS Sensor│ │GModel ML  │  │ Analytics│      │
│  │(Arduino)  │ │(TensorFlow)│  │ & Reports│      │
│  └──────────┘  └───────────┘  └──────────┘      │
│                                                     │
└─────────────────────────────────────────────────────┘
```

### Data Flow

1. **Mobile App** → Reports incidents, receives alerts, tracks officers
2. **IoT Sensors (GSDS)** → Collects environmental and audio data
3. **GModel** → Processes audio, detects gunshots in real-time
4. **Supabase** → Central database and real-time sync
5. **Admin Dashboard** → Monitors all systems, manages operations

---

## 📊 Project Comparison

| Aspect | Mobile App | GModel | GSDS | Admin Dashboard |
|--------|-----------|--------|------|-----------------|
| **Type** | Frontend | ML Model | Hardware/Firmware | Frontend |
| **Language** | Dart/Flutter | Python | C++/Arduino | TypeScript/React |
| **Purpose** | Field operations | Audio analysis | Data collection | System management |
| **Users** | Officers | Data Scientists | Engineers | Admins/Supervisors |
| **Deployment** | App Store/Play Store | TensorFlow Serving | IoT Edge Devices | Web Server |

---

## 🚀 Quick Start Guide

### Getting Started with Each Project

#### Mobile App
```bash
cd "chanya app"
flutter pub get
flutter run
```

#### GModel (ML Training)
```bash
cd GModel/GModel
python -m venv .venv312
source .venv312/bin/activate
pip install -r requirements.txt
python -m training.train --epochs 80 --batch-size 32
```

#### GSDS (IoT)
```bash
cd GSDS_NEW
# Upload GSDS01/GSDS01.ino to ESP32 via Arduino IDE
# Configure GSDS01/config.h with WiFi credentials
```

#### Admin Dashboard
```bash
cd "Wild Guard AI - ADMIN"
npm install
cp .env.example .env
npm run dev
```

---

## 📁 Repository Structure Overview

```
.
├── chanya app/                    # Flutter Mobile Application
│   ├── lib/                      # Source code
│   ├── android/                  # Android native code
│   ├── ios/                      # iOS native code
│   ├── pubspec.yaml              # Flutter dependencies
│   └── README.md                 # Mobile app documentation
│
├── GModel/                        # ML Model
│   ├── GModel/
│   │   ├── training/             # Training scripts
│   │   ├── inference/            # Inference code
│   │   ├── requirements.txt       # Python dependencies
│   │   └── README.md             # ML documentation
│   └── exports/                  # Trained model exports
│
├── GSDS_NEW/                      # IoT Sensor System
│   ├── GSDS01/                   # Arduino sketch
│   ├── circuit_diagrams/         # Hardware schematics
│   └── README.md                 # IoT documentation
│
├── Wild Guard AI - ADMIN/         # Admin Dashboard
│   ├── Wild Guard AI - ADMIN/
│   │   ├── src/                  # React source code
│   │   ├── package.json          # NPM dependencies
│   │   ├── vite.config.ts        # Vite configuration
│   │   └── README.md             # Admin dashboard documentation
│
└── README.md                      # This file
```

---

## 🔐 Backend Integration (Supabase)

All projects integrate with a shared Supabase instance:

**Database Tables**:
- `users` - Officer/admin accounts with roles
- `incidents` - Reported incidents with location, photos, status
- `devices` - IoT sensor device registry and status
- `locations` - GPS tracking history
- `notifications` - Alert system queue
- `analytics` - Aggregated statistics

**Authentication**: PKCE-based OAuth flow with row-level security (RLS)

**Real-Time Subscriptions**: WebSocket updates for live dashboards

---

## 🛠️ Development Workflow

### Setting Up Your Development Environment

1. **Prerequisites**
   - Flutter SDK 3.10.4+
   - Python 3.8+
   - Node.js 18+
   - Arduino IDE or VS Code with Arduino extension
   - Git and GitHub account

2. **Clone All Projects**
   ```bash
   git clone https://github.com/yourusername/wild-guard-mobile.git
   git clone https://github.com/yourusername/wild-guard-ml.git
   git clone https://github.com/yourusername/wild-guard-iot.git
   git clone https://github.com/yourusername/wild-guard-admin.git
   ```

3. **Configure Supabase**
   - Create Supabase project
   - Get URL and API keys
   - Update `.env` files in each project

4. **Run All Services**
   ```bash
   # Terminal 1: Mobile App
   cd "chanya app" && flutter run
   
   # Terminal 2: Admin Dashboard
   cd "Wild Guard AI - ADMIN" && npm run dev
   
   # Terminal 3: ML Server (if needed)
   cd GModel/GModel && python inference/realtime.py
   ```

---

## 🤝 Contributing

### Branch Naming Convention
- `feature/description` - New features
- `fix/description` - Bug fixes
- `docs/description` - Documentation updates

### Commit Message Format
```
[PROJECT] Type: Brief description

- Detailed change 1
- Detailed change 2
```

Example:
```
[Mobile] Feature: Add offline incident sync

- Implement local SQLite storage
- Add background sync task
- Update incident model
```

### Pull Request Process
1. Create feature branch from `main`
2. Make changes and test locally
3. Run linters and tests
4. Create PR with detailed description
5. Request code review from team
6. Merge after approval

---

## 📚 Documentation

Each project has a detailed README:
- [Mobile App Documentation](./chanya%20app/README.md)
- [ML Model Documentation](./GModel/GModel/README.md)
- [IoT System Documentation](./GSDS_NEW/README.md)
- [Admin Dashboard Documentation](./Wild%20Guard%20AI%20-%20ADMIN/Wild%20Guard%20AI%20-%20ADMIN/README.md)

---

## 🔒 Security Best Practices

1. **Environment Variables**: Store sensitive data in `.env` files (gitignored)
2. **API Keys**: Use Supabase Row-Level Security (RLS) for database access
3. **Authentication**: Implement PKCE flow for OAuth
4. **Encryption**: Use HTTPS for all communications
5. **Data Privacy**: Minimize data collection, delete old records

---

## 📊 System Monitoring

### Dashboard Health Checks
- Admin Dashboard: [http://localhost:5173](http://localhost:5173)
- API Health: Check Supabase dashboard
- Device Status: Real-time metrics in admin panel
- Model Performance: Inference accuracy metrics

---

## 🆘 Support & Troubleshooting

### Common Issues

**Mobile App Won't Connect**
- Verify Supabase URL and API key in `supabase_config.dart`
- Check internet connectivity
- Ensure firewall allows Supabase connections

**ML Model Inference Fails**
- Verify audio is 16 kHz mono
- Check TensorFlow installation: `python -c "import tensorflow; print(tensorflow.__version__)"`
- Ensure model files exist in `exports/`

**IoT Device Not Sending Data**
- Verify WiFi credentials in `config.h`
- Check MQTT broker connection: `mosquitto_sub -h broker.mqtt -t wild_guard/#`
- Monitor device via Serial Monitor

**Admin Dashboard Won't Load**
- Clear browser cache and cookies
- Verify Supabase credentials in `.env`
- Check browser console for errors (F12)

---

## 📝 License

[Add your license here - e.g., MIT, Apache 2.0, GPL]

---

## 👥 Team

- **Mobile Development**: [Your Name]
- **Machine Learning**: [Your Name]
- **IoT/Hardware**: [Your Name]
- **Frontend/Dashboard**: [Your Name]
- **DevOps/Backend**: [Your Name]

---

## 📞 Contact & Support

- 📧 Email: [your-email@example.com]
- 💬 Issues: [GitHub Issues]
- 📱 Slack: [Slack Channel]
- 🐛 Bug Reports: [Bug Tracker]

---

## 🎯 Roadmap

### Q2 2025
- [ ] Real-time incident heatmaps
- [ ] Multi-language support
- [ ] Dark mode for all apps
- [ ] Advanced analytics

### Q3 2025
- [ ] Mobile offline-first improvements
- [ ] ML model optimization for edge devices
- [ ] Integration with external wildlife databases
- [ ] Mobile app for supervisors

### Q4 2025
- [ ] AI-powered incident recommendations
- [ ] Advanced geofencing
- [ ] Custom alert rules builder
- [ ] Third-party API integrations

---

**Last Updated**: May 2025
**Version**: 1.0.0
