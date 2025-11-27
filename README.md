# 🐄 AnimalGuardian - Digital Livestock Support System

A comprehensive digital platform designed to enhance veterinary service delivery, disease surveillance, and farmer knowledge for smallholder farmers in Nyagatare District, Rwanda.

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Architecture](#architecture)
- [Technology Stack](#technology-stack)
- [Project Structure](#project-structure)
- [Installation & Setup](#installation--setup)
- [Running the Application](#running-the-application)
- [User Types & Access](#user-types--access)
- [Deployment](#deployment)
- [API Documentation](#api-documentation)
- [Security Features](#security-features)
- [Testing](#testing)
- [Contributing](#contributing)
- [License](#license)

---

## 🌟 Overview

AnimalGuardian is a multi-platform digital livestock health management system that addresses critical challenges faced by smallholder farmers in Rwanda. The system provides:

- **Real-time disease reporting** with multimedia support (photos/videos)
- **Expert veterinary consultation** via mobile and web platforms
- **Livestock management** with health records and vaccination tracking
- **Case assignment system** connecting farmers with local veterinarians
- **Multi-language support** (English, Kinyarwanda, French)

### 🎯 Target Users

- **Smallholder Farmers** - Primary beneficiaries using the mobile app
- **Sector Veterinarians** - Manage cases and assign to local vets via web dashboard
- **Local Veterinarians** - Respond to assigned cases via mobile app
- **Administrators** - System management and oversight

---

## ✨ Features

### 📱 Mobile Application (Flutter)

**For Farmers:**
- **Case Reporting**: Report animal health issues with photos/videos
- **Livestock Management**: Add and manage livestock inventory with health records
- **Case Tracking**: View case status and history
- **Profile Management**: Edit profile and change password
- **Password Reset**: Forgot password functionality with email OTP

**For Local Veterinarians:**
- **Assigned Cases**: View and manage cases assigned by sector vets
- **Case Details**: View complete case information and update status
- **Availability Toggle**: Set online/offline status
- **Profile Management**: View veterinarian profile

**Technical Features:**
- Cross-platform (iOS and Android)
- JWT-based authentication
- Real-time data synchronization
- Image upload for case reports
- Responsive UI with Material Design 3

### 💻 Web Dashboard (React.js)

**For Sector Veterinarians:**
- **Dashboard Overview**: Real-time statistics and metrics
- **Case Management**: View all cases, assign to local vets, track status
- **Location-Based Assignment**: See farmer location (sector/district) for efficient assignment
- **Veterinarian Management**: View and approve local veterinarians
- **Farmer Management**: View all registered farmers
- **Livestock Overview**: View all livestock records
- **Analytics**: Disease trends and statistics
- **Auto-Refresh**: Dashboard updates every 30 seconds

**Authentication:**
- Sector vet registration (auto-approved)
- Login with email/phone and password
- Password reset functionality
- Session management

### 🔧 Backend Services (Django REST Framework)

**Core Features:**
- **RESTful API**: Secure data management with JWT authentication
- **User Management**: Registration, authentication, password reset
- **Case Management**: Create, update, assign, and track cases
- **Livestock Management**: CRUD operations for livestock records
- **File Upload**: Secure media upload and storage
- **Notifications**: Email notifications for password reset and case updates
- **Database**: PostgreSQL with optimized queries and indexing
- **CORS**: Configured for cross-origin requests

**API Endpoints:**
- `/api/auth/` - Authentication (register, login, password reset)
- `/api/cases/` - Case reporting and management
- `/api/livestock/` - Livestock management
- `/api/dashboard/` - Dashboard statistics
- `/api/accounts/` - User management
- `/api/files/upload/` - File upload

### 📞 USSD Service (Flask)

**Features:**
- **USSD Menu System**: Interactive menu for farmers to access AnimalGuardian services
- **SMS Handler**: Process incoming SMS messages
- **Backend Integration**: Connects to AnimalGuardian Django backend API
- **Authentication**: User login via USSD
- **Case Reporting**: Report animal health cases via USSD

**USSD Menu:** Dial `*384*123#` to access

---

## 🏗️ Architecture

```
┌─────────────────┐    ┌─────────────────┐
│   Mobile App    │    │  Web Dashboard  │
│    (Flutter)    │    │   (React.js)    │
└─────────┬───────┘    └─────────┬───────┘
          │                      │
          └──────────┬───────────┘
                     │
          ┌──────────▼──────────┐
          │   Django REST API   │
          │   (Backend Server)  │
          └──────────┬──────────┘
                     │
          ┌──────────▼──────────┐
          │   PostgreSQL        │
          │   Database          │
          └─────────────────────┘
```

---

## 🛠️ Technology Stack

### Frontend
- **Flutter** 3.10+ - Mobile application framework
- **Dart** 3.0+ - Programming language
- **Riverpod** - State management
- **GoRouter** - Navigation
- **HTTP** - API communication

### Web Dashboard
- **React.js** 18+ - Frontend framework
- **Tailwind CSS** - Styling
- **Axios** - HTTP client
- **React Router** - Routing

### Backend
- **Django** 4.2+ - Web framework
- **Django REST Framework** 3.14+ - API framework
- **PostgreSQL** 13+ - Database (Production)
- **SQLite** - Database (Local Development)
- **Gunicorn** - WSGI server (Production)
- **JWT** - Authentication

### Deployment
- **Railway** - Backend and database hosting
- **Netlify** - Web dashboard hosting
- **PostgreSQL** - Managed database on Railway

---

## 📁 Project Structure

```
AnimalGuardian/
├── frontend/                  # Flutter Mobile App
│   ├── lib/                   # App source code
│   ├── android/               # Android configuration
│   ├── ios/                    # iOS configuration
│   └── pubspec.yaml           # Flutter dependencies
│
├── backend/                   # Django REST API
│   ├── animalguardian/        # Django project settings
│   ├── accounts/              # User management
│   ├── cases/                 # Case reporting system
│   ├── livestock/             # Livestock models & views
│   ├── dashboard/             # Dashboard statistics
│   ├── notifications/         # Notification system
│   ├── files/                 # File upload handling
│   ├── manage.py              # Django management
│   └── requirements.txt       # Python dependencies
│
├── web-dashboard/             # React.js Admin Panel
│   ├── src/                   # Source code
│   └── package.json           # Node dependencies
│
├── ussd-service/              # USSD Service (Flask)
│   ├── app.py                 # Flask application
│   └── requirements.txt       # Python dependencies
│
├── tests/                     # Test Suite
│   ├── backend/               # Backend unit tests
│   ├── integration/           # Integration tests
│   └── e2e/                   # End-to-end tests
│
├── railway.json               # Railway deployment configuration
├── netlify.toml               # Netlify deployment configuration
└── README.md                  # This file
```

---

## 🚀 Installation & Setup

### Prerequisites

- **Python** 3.11+ ([Download](https://www.python.org/downloads/))
- **Node.js** 18+ ([Download](https://nodejs.org/))
- **Flutter** 3.10+ ([Download](https://flutter.dev/docs/get-started/install))
- **PostgreSQL** 13+ (for production) or SQLite (for local development)
- **Git** ([Download](https://git-scm.com/downloads))

### Backend Setup

1. **Navigate to backend directory:**
   ```bash
   cd backend
   ```

2. **Create virtual environment:**
   ```bash
   python -m venv venv
   ```

3. **Activate virtual environment:**
   ```bash
   # Windows PowerShell:
   .\venv\Scripts\Activate.ps1
   
   # Windows CMD:
   venv\Scripts\activate
   
   # macOS/Linux:
   source venv/bin/activate
   ```

4. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

5. **Set up environment variables:**
   Create a `.env` file in the `backend` directory:
   ```env
   SECRET_KEY=your-secret-key-here
   DEBUG=True
   DATABASE_URL=  # Leave empty for SQLite (local development)
   CORS_ALLOW_ALL_ORIGINS=True
   EMAIL_HOST=smtp.gmail.com
   EMAIL_PORT=587
   EMAIL_USE_TLS=True
   EMAIL_HOST_USER=your-email@gmail.com
   EMAIL_HOST_PASSWORD=your-app-password
   DEFAULT_FROM_EMAIL=your-email@gmail.com
   ```

6. **Run migrations:**
   ```bash
   python manage.py migrate
   ```

7. **Seed livestock types (optional):**
   ```bash
   python manage.py seed_livestock_types
   ```

8. **Create superuser (optional):**
   ```bash
   python manage.py createsuperuser
   ```

### Mobile App Setup

1. **Navigate to frontend directory:**
   ```bash
   cd frontend
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure API URL:**
   Create a `.env` file in the `frontend` directory:
   ```env
   API_BASE_URL=http://localhost:8000/api
   ```
   Or for production:
   ```env
   API_BASE_URL=https://your-service.railway.app/api
   ```

4. **Run the app:**
   ```bash
   flutter run
   ```

### Web Dashboard Setup

1. **Navigate to web-dashboard directory:**
   ```bash
   cd web-dashboard
   ```

2. **Install dependencies:**
   ```bash
   npm install
   ```

3. **Configure API URL:**
   Create a `.env` file in the `web-dashboard` directory:
   ```env
   REACT_APP_API_URL=http://localhost:8000/api
   ```
   Or for production:
   ```env
   REACT_APP_API_URL=https://your-service.railway.app/api
   ```

4. **Run the development server:**
   ```bash
   npm start
   ```

---

## 🏃 Running the Application

### Backend (Local Development)

#### Option 1: Using SQLite (Recommended for Local Development)

```bash
cd backend
.\venv\Scripts\Activate.ps1  # Windows PowerShell
# or: source venv/bin/activate  # macOS/Linux

# Unset DATABASE_URL to use SQLite
$env:DATABASE_URL = $null  # Windows PowerShell
# or: unset DATABASE_URL  # macOS/Linux

# Run migrations
python manage.py migrate

# Start the server
python manage.py runserver
```

The backend will be available at: **http://localhost:8000**

- **API Base URL:** http://localhost:8000/api
- **Admin Panel:** http://localhost:8000/admin
- **Health Check:** http://localhost:8000/health/

#### Option 2: Using PostgreSQL (Production-like)

```bash
cd backend
.\venv\Scripts\Activate.ps1

# Ensure DATABASE_URL is set (Railway sets this automatically)
python manage.py migrate
python manage.py runserver
```

**For Production (using Gunicorn):**
```bash
gunicorn animalguardian.wsgi:application --bind 0.0.0.0:8000
```

### Mobile App

```bash
cd frontend
flutter run
```

### Web Dashboard

```bash
cd web-dashboard
npm start
```

The dashboard will be available at: **http://localhost:3000**

### Troubleshooting

#### Issue: "Error loading psycopg2 or psycopg module"

**Solution:** This means Django is trying to use PostgreSQL but the driver isn't installed. For local development:

1. Unset DATABASE_URL:
   ```bash
   $env:DATABASE_URL = $null  # Windows PowerShell
   # or: unset DATABASE_URL  # macOS/Linux
   ```

2. Django will automatically use SQLite (no additional setup needed)

#### Issue: Migration Errors

**Solution:** Make sure all migrations are applied:
```bash
python manage.py migrate
```

#### Issue: Port Already in Use

**Solution:** Use a different port:
```bash
python manage.py runserver 8001
```

---

## 👥 User Types & Access

### 1. Farmers
- **Platform:** Mobile App (Flutter)
- **Registration:** Via mobile app
- **Features:**
  - Report animal health cases
  - Manage livestock inventory
  - Track case status
  - View case history
  - Edit profile and change password
- **Auto-Approved:** Yes (can login immediately after registration)

### 2. Local Veterinarians
- **Platform:** Mobile App (Flutter)
- **Registration:** Via mobile app
- **Features:**
  - View assigned cases
  - Update case status
  - Toggle availability
  - View profile
- **Approval Required:** Yes (must be approved by sector vet before login)

### 3. Sector Veterinarians
- **Platform:** Web Dashboard (React.js)
- **Registration:** Via web dashboard
- **Features:**
  - View all cases
  - Assign cases to local vets
  - View all farmers and veterinarians
  - Approve/reject local veterinarians
  - View dashboard statistics
  - Manage livestock records
- **Auto-Approved:** Yes (can login immediately after registration)

### 4. Administrators
- **Platform:** Web Dashboard (React.js)
- **Creation:** Via Django admin or management command
- **Features:**
  - Full system access
  - User management
  - System configuration

---

## 🚢 Deployment

### Backend Deployment (Railway)

Railway is an excellent platform for hosting both your backend and PostgreSQL database. It allows multiple databases on the free tier!

#### Quick Start

1. **Create Railway Account:**
   - Go to [railway.app](https://railway.app)
   - Sign up with GitHub (recommended)
   - Verify your email

2. **Create New Project:**
   - Click **"New Project"**
   - Select **"Deploy from GitHub repo"**
   - Choose your `AnimalGuardian` repository
   - Railway will auto-detect it's a Django project

3. **Add PostgreSQL Database:**
   - In your Railway project dashboard
   - Click **"+ New"** → **"Database"** → **"Add PostgreSQL"**
   - Railway will automatically:
     - Create the database
     - Set `DATABASE_URL` environment variable
     - Link it to your service

4. **Configure Environment Variables:**
   Go to your service → **"Variables"** tab and add:
   ```
   PYTHON_VERSION=3.11.0
   DJANGO_SETTINGS_MODULE=animalguardian.settings
   DEBUG=false
   SECRET_KEY=<generate-a-secure-secret-key>
   CORS_ALLOW_ALL_ORIGINS=true
   ALLOWED_HOSTS=*.railway.app,localhost,127.0.0.1
   EMAIL_HOST=smtp.gmail.com
   EMAIL_PORT=587
   EMAIL_USE_TLS=true
   EMAIL_HOST_USER=telesphore91073@gmail.com
   EMAIL_HOST_PASSWORD=jvdo hqbh osfe iyqm
   DEFAULT_FROM_EMAIL=telesphore91073@gmail.com
   ```
   
   **Note:** `DATABASE_URL` is automatically set when you link the PostgreSQL database.

5. **Deploy:**
   - Railway will automatically deploy when you push to your connected branch
   - Or click **"Deploy"** manually
   - Monitor the build logs

6. **Get Your Service URL:**
   - Go to your service → **"Settings"**
   - Click **"Generate Domain"** to get a public URL
   - Your API will be available at: `https://your-service.railway.app`

#### Post-Deployment Checklist

- [ ] Service is running (check Railway dashboard)
- [ ] Database is linked (check environment variables for `DATABASE_URL`)
- [ ] Migrations ran successfully (check logs)
- [ ] Can access API: `https://your-service.railway.app/api/`
- [ ] Health check works: `https://your-service.railway.app/health/`
- [ ] Email notifications work (test password reset)
- [ ] CORS is configured correctly
- [ ] Update frontend/web-dashboard `.env` files with Railway URL

#### Troubleshooting

**Database Connection Issues:**
- Ensure `DATABASE_URL` is set correctly (check Variables tab)
- Verify database is linked to your service
- Check database is running (Railway dashboard)

**Migration Errors:**
- Check logs for specific error
- Ensure database is accessible
- Try running migrations manually via Railway shell: `cd backend && python manage.py migrate`

**Service Crashes on Startup:**
- Check logs for error messages
- Verify all environment variables are set
- Ensure `SECRET_KEY` is set (not empty)
- Check Python version matches (3.11.0)

**CORS Errors:**
- Verify `CORS_ALLOW_ALL_ORIGINS=true` is set
- Check `ALLOWED_HOSTS` includes `*.railway.app`
- Ensure frontend is using HTTPS

**Email Not Sending:**
- Verify email environment variables are set
- Check Gmail App Password is correct (not regular password)
- Ensure 2-Step Verification is enabled on Gmail
- Check spam folder

For detailed Railway deployment instructions, see [RAILWAY_DEPLOYMENT.md](RAILWAY_DEPLOYMENT.md)

### Web Dashboard Deployment (Netlify)

1. **Create a Netlify account** and connect your GitHub repository

2. **Configure build settings:**
   - **Base directory:** `web-dashboard`
   - **Build command:** `CI=false npm install && npm run build`
   - **Publish directory:** `web-dashboard/build`
   - **Environment variable:** `REACT_APP_API_URL=https://your-service.railway.app/api`

3. **Deploy**

### Mobile App Build

**Build APK (Android):**
```bash
cd frontend
flutter build apk --release
```

The APK will be located at: `frontend/build/app/outputs/flutter-apk/app-release.apk`

---

## 📚 API Documentation

### Authentication Endpoints

- `POST /api/auth/register/` - Register a new user
- `POST /api/auth/login/` - Login user
- `POST /api/auth/password-reset/request/` - Request password reset OTP
- `POST /api/auth/password-reset/verify-otp/` - Verify OTP code
- `POST /api/auth/password-reset/reset/` - Reset password

### Case Endpoints

- `GET /api/cases/reports/` - List all cases (filtered by user role)
- `POST /api/cases/reports/` - Create a new case report
- `GET /api/cases/reports/{id}/` - Get case details
- `PUT /api/cases/reports/{id}/` - Update case (farmer can edit own cases)
- `DELETE /api/cases/reports/{id}/` - Delete case (farmer can delete own cases)
- `POST /api/cases/reports/{id}/assign/` - Assign case to veterinarian (sector vet only)

### Livestock Endpoints

- `GET /api/livestock/livestock/` - List livestock (filtered by user role)
- `POST /api/livestock/livestock/` - Create livestock record (farmer only)
- `GET /api/livestock/livestock/{id}/` - Get livestock details
- `PUT /api/livestock/livestock/{id}/` - Update livestock
- `DELETE /api/livestock/livestock/{id}/` - Delete livestock
- `GET /api/livestock/types/` - List livestock types (public)
- `GET /api/livestock/breeds/` - List breeds (public)

### Dashboard Endpoints

- `GET /api/dashboard/stats/` - Get dashboard statistics (sector vet/admin only)

### User Management Endpoints

- `GET /api/accounts/users/` - List users (filtered by role)
- `GET /api/accounts/users/{id}/` - Get user details
- `PUT /api/accounts/users/{id}/approve/` - Approve user (sector vet/admin only)

### File Upload

- `POST /api/files/upload/` - Upload file (image/video)

---

## 🔐 Security Features

- **JWT Authentication:** Secure token-based authentication
- **Password Hashing:** PBKDF2 algorithm for password storage
- **CORS Configuration:** Configured for secure cross-origin requests
- **Role-Based Access Control:** Different permissions for different user types
- **Input Validation:** Comprehensive validation on both frontend and backend
- **SQL Injection Protection:** Django ORM prevents SQL injection
- **HTTPS:** All production deployments use HTTPS

---

## 🧪 Testing

### Backend Testing

```bash
# Run Django tests
cd backend
python manage.py test

# Or run pytest tests
pytest tests/backend/
```

### Integration Testing

```bash
# Run all integration tests
pytest tests/integration/

# Run specific integration tests
pytest tests/integration/test_api_endpoints.py
pytest tests/integration/test_ussd_service.py
```

### All Tests

```bash
# Run all tests
pytest tests/

# With coverage
pytest tests/ --cov=backend --cov-report=html
```

### Mobile App Testing

```bash
cd frontend
flutter test
```

---

## 📝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

---

## 🙏 Acknowledgments

- Built for the farmers of Nyagatare District, Rwanda
- Designed with accessibility and inclusivity in mind
- Optimized for low-resource environments

---

## 📞 Support

For issues, questions, or contributions, please open an issue on the GitHub repository.

---

**AnimalGuardian** - Transforming livestock health management through digital innovation 🐄💻

*Built with ❤️ for the farmers of Rwanda*
