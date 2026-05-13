# 🚀 Git & GitHub Setup Guide - Monorepo Edition

This guide provides step-by-step instructions to create ONE GitHub repository and upload all 4 Wild Guard projects as a monorepo.

## 📋 Overview

You have **4 projects** that will be combined into **1 public GitHub repository**:

1. **wild-guard-mobile** - Flutter mobile application (folder: `mobile/`)
2. **wild-guard-ml** - GModel machine learning (folder: `ml/`)
3. **wild-guard-iot** - GSDS IoT sensor system (folder: `iot/`)
4. **wild-guard-admin** - Admin dashboard React app (folder: `admin/`)

---

## 🔧 Prerequisites

Before starting, ensure you have:

1. **Git installed** on your system
   ```bash
   git --version
   ```
   If not installed, download from [git-scm.com](https://git-scm.com)

2. **GitHub account** with push access
   - Create account at [github.com](https://github.com)
   - Configure SSH keys or use personal access tokens

3. **Configure Git** (if not already done)
   ```bash
   git config --global user.name "Your Name"
   git config --global user.email "your.email@github.com"
   ```

---

## 📝 Step-by-Step Setup for Monorepo

### **Step 1: Reorganize Project Folders** (Optional but Recommended)

To have a cleaner monorepo structure, rename your folders:

```bash
cd "c:\Users\ASUS\Desktop\project source codes"

# Rename folders to shorter names
ren "chanya app" mobile
ren "GModel" ml
ren "GSDS_NEW" iot
ren "Wild Guard AI - ADMIN" admin
```

**New structure**:
```
project source codes/
├── mobile/                (Flutter mobile app)
├── ml/                    (GModel ML)
├── iot/                   (GSDS IoT)
├── admin/                 (React admin dashboard)
├── README.md
├── .gitignore
└── .github/               (optional - CI/CD configs)
```

### **Step 2: Initialize Git at Root Level**

```bash
cd "c:\Users\ASUS\Desktop\project source codes"
git init
```

### **Step 3: Create Root-Level .gitignore**

```bash
# Create a comprehensive .gitignore for the entire monorepo
```

The `.gitignore` file should already exist in the root. Verify it includes all necessary ignores.

### **Step 4: Add All Projects**

```bash
git add .
```

### **Step 5: Create Initial Commit**

```bash
git commit -m "Initial commit: Wild Guard Monorepo - Complete Wildlife Protection System

Projects included:
- Mobile App (Flutter) - Cross-platform field operations app
- GModel (TensorFlow) - Gunshot detection ML model
- GSDS (Arduino) - IoT sensor system
- Admin Dashboard (React) - System management panel

All integrated with Supabase backend for real-time sync and data management."
```

### **Step 6: Create GitHub Repository**

1. Go to [github.com/new](https://github.com/new)
2. Fill in:
   - **Repository name**: `wild-guard` (or `wild-guard-ecosystem`)
   - **Description**: "Wild Guard - Complete wildlife protection system with mobile app, ML model, IoT sensors, and admin dashboard"
   - **Visibility**: ✅ **Public**
   - **Initialize with**: Uncheck (we'll push existing code)
3. Click **Create repository**

### **Step 7: Add Remote and Push**

```bash
git branch -M main
git remote add origin https://github.com/YOUR_GITHUB_USERNAME/wild-guard.git
git push -u origin main
```

Replace `YOUR_GITHUB_USERNAME` with your actual GitHub username.

---

## ✅ Verification

After pushing, your GitHub repository will look like this:

```
wild-guard/
├── README.md              ← Main project guide
├── .gitignore             ← Global ignore rules
├── QUICK_REFERENCE.md     ← Quick lookup
│
├── mobile/                📱 Flutter Mobile App
│   ├── lib/
│   ├── android/
│   ├── ios/
│   ├── pubspec.yaml
│   └── README.md
│
├── ml/                    🤖 ML Model (GModel)
│   ├── training/
│   ├── inference/
│   ├── requirements.txt
│   └── README.md
│
├── iot/                   🔌 IoT System (GSDS)
│   ├── GSDS01/
│   ├── circuit_diagrams/
│   └── README.md
│
└── admin/                 💼 Admin Dashboard
    ├── src/
    ├── package.json
    ├── vite.config.ts
    └── README.md
```

Visit: `https://github.com/YOUR_USERNAME/wild-guard`

---

## 🔄 Future Git Workflow

### Making Changes

For any of the 4 projects in the monorepo:

```bash
# Navigate to project root
cd "c:\Users\ASUS\Desktop\project source codes"

# Create feature branch
git checkout -b feature/your-feature-name

# Make changes in mobile/, ml/, iot/, or admin/
# Then commit:
git add .
git commit -m "[PROJECT] Type: Description

- Change 1
- Change 2"

# Example:
git commit -m "[Mobile] Feature: Add offline incident sync

- Implement local SQLite storage
- Add background sync task
- Update incident model"

# Push to GitHub
git push origin feature/your-feature-name
```

Then create a **Pull Request** on GitHub for code review.

### Organizing Commits by Project

Use project prefixes in commit messages:

```bash
[Mobile] Feature: Add map markers
[ML] Fix: Improve mel-spectrogram preprocessing
[IoT] Feature: Add MQTT error handling
[Admin] UI: Redesign dashboard cards
```

### Common Commands

```bash
# View commit history
git log --oneline

# Check current status
git status

# View remote URLs
git remote -v

# Pull latest changes
git pull origin main

# Update local branch
git fetch origin

# View commits for specific project
git log mobile/ --oneline
git log ml/ --oneline
```

### Monorepo Advantages

✅ **Single source of truth** - All projects in one place  
✅ **Easier collaboration** - Team can see all projects  
✅ **Shared documentation** - One main README  
✅ **Unified CI/CD** - Single GitHub Actions workflow  
✅ **Atomic commits** - Changes across projects stay synchronized  
✅ **Easier dependency management** - Can track cross-project dependencies

---

## 🔐 GitHub Repository Settings (Recommended)

For your monorepo repository, configure these security and collaboration settings:

### Branch Protection

1. Go to **Settings** → **Branches**
2. Click **Add rule** for `main` branch
3. Enable:
   - ✅ Require pull request reviews
   - ✅ Dismiss stale pull request approvals
   - ✅ Include administrators

### Topics (for discoverability)

Add relevant topics to repository:

- `wild-guard`, `wildlife-protection`, `monorepo`
- `flutter`, `react`, `tensorflow`, `arduino`
- `mobile-app`, `admin-panel`, `iot`, `machine-learning`
- `supabase`, `ecosystem`, `opensource`

### Collaborators

1. Go to **Settings** → **Collaborators**
2. Add team members with appropriate permissions:
   - **Maintain**: Can manage branches and CI/CD
   - **Push**: Can commit and push
   - **Pull**: Read-only access

### Directory Structure Documentation

In main `README.md`, include:

```markdown
## 📁 Repository Structure

### /mobile
Flutter cross-platform mobile app for field operations

### /ml
TensorFlow machine learning model for gunshot detection

### /iot
Arduino/ESP32 IoT sensor system for environmental monitoring

### /admin
React TypeScript admin dashboard for system management

See individual README.md files in each directory for details.
```

---

## 📚 Adding Documentation

For better GitHub visibility, create additional files:

### `.github/` Directory Structure

```
.github/
├── ISSUE_TEMPLATE/
│   ├── bug_report.md
│   └── feature_request.md
├── PULL_REQUEST_TEMPLATE.md
├── CONTRIBUTING.md
├── SECURITY.md
└── workflows/  # For GitHub Actions CI/CD (optional)
```

### Example CONTRIBUTING.md

```markdown
# Contributing to [Project Name]

## Getting Started
1. Fork the repository
2. Clone your fork: `git clone https://github.com/YOUR_USERNAME/[project].git`
3. Create a branch: `git checkout -b feature/your-feature`
4. Make changes and test
5. Push: `git push origin feature/your-feature`
6. Create a Pull Request

## Code Style
- Follow project conventions
- Include tests for new features
- Update documentation

## Reporting Issues
Please use GitHub Issues with:
- Clear title
- Detailed description
- Steps to reproduce
- Expected vs actual behavior
```

---

## 🚀 Continuous Integration (Optional)

### GitHub Actions - Multi-Project Testing

Create `.github/workflows/test.yml`:

```yaml
name: Tests

on: [push, pull_request]

jobs:
  test-mobile:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: subosito/flutter-action@v2
      - run: cd mobile && flutter pub get && flutter analyze
  
  test-ml:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: actions/setup-python@v2
      - run: cd ml && pip install -r requirements.txt && python -m pytest
  
  test-admin:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: actions/setup-node@v2
        with:
          node-version: '18'
      - run: cd admin && npm install && npm test
```

### Monorepo Benefits

- **One place** to track all projects
- **Unified CI/CD** - Test all projects on every push
- **Shared documentation** - Main README.md covers everything
- **Atomic changes** - Keep related changes together
- **Better collaboration** - Team sees all projects together

---

## ⚠️ Security Best Practices

### Before Pushing to GitHub

1. **Remove Sensitive Data**
   ```bash
   # Check for secrets before pushing
   grep -r "password\|api_key\|secret" . --include="*.json" --include="*.dart" --include="*.ts"
   ```

2. **Verify .gitignore**
   - `.env` files (not committed)
   - `node_modules/`, `build/`, `dist/`
   - API keys and credentials

3. **Remove Secrets from History** (if accidentally pushed)
   ```bash
   git filter-branch --tree-filter 'rm -f secrets.txt' HEAD
   git push -f origin main
   ```

### Repository Secrets

For CI/CD or automated deployments, use GitHub Secrets:
1. Go to **Settings** → **Secrets and variables** → **Actions**
2. Add secrets (not visible in public code):
   - `SUPABASE_URL`
   - `SUPABASE_KEY`
   - `DEPLOYMENT_KEY`

---

## 📞 Support

If you encounter issues:

1. **Git authentication fails**
   - Use [Personal Access Token](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/creating-a-personal-access-token)
   - Or configure SSH key

2. **Push rejected**
   - Ensure `.gitignore` is in place
   - Check file size limits (>100MB requires Git LFS)
   - Run `git fetch origin main && git rebase origin/main`

3. **Need to change remote URL**
   ```bash
   git remote set-url origin https://github.com/YOUR_USERNAME/new-repo.git
   ```

---

## 🎉 Completion Checklist

- ✅ Created 1 public GitHub repository (`wild-guard`)
- ✅ Organized all 4 projects in monorepo structure
- ✅ Pushed all code to single GitHub repository
- ✅ Added comprehensive README files for each project
- ✅ Configured .gitignore files
- ✅ Made repository public
- ✅ Added meaningful commit messages
- ✅ Configured branch protection (optional)
- ✅ Added collaborators (optional)
- ✅ Set up GitHub Actions CI/CD for all projects (optional)

---

## 📊 Repository URL

Share this single link with your team:

```
https://github.com/YOUR_USERNAME/wild-guard
```

Access all 4 projects in one place!

---

## 📁 Monorepo Structure on GitHub

```
wild-guard/
├── README.md                  ← Main guide (read first)
├── .gitignore                 ← Global ignore rules
├── QUICK_REFERENCE.md
│
├── mobile/                    📱 Flutter Mobile App
│   ├── lib/
│   ├── android/, ios/, web/
│   ├── pubspec.yaml
│   └── README.md
│
├── ml/                        🤖 TensorFlow ML Model
│   ├── training/
│   ├── inference/
│   ├── requirements.txt
│   └── README.md
│
├── iot/                       🔌 Arduino IoT System
│   ├── GSDS01/
│   ├── circuit_diagrams/
│   └── README.md
│
├── admin/                     💼 React Admin Dashboard
│   ├── src/
│   ├── package.json
│   ├── vite.config.ts
│   └── README.md
│
└── .github/
    └── workflows/             (CI/CD - optional)
```

---

**Last Updated**: May 2025
**Document Version**: 1.0
