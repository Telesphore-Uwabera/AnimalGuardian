# AnimalGuardian - Testing Guide

## ✅ All Features Implemented!

This guide will help you test all the fully functional features in the AnimalGuardian mobile app.

---

## 🚀 Quick Start

### 1. Start Backend Server
```powershell
cd backend
python manage.py runserver
```
Server will run on: `http://localhost:8000`

### 2. Start Mobile App
```powershell
cd frontend
flutter run
```

---

## 📱 Testing Features

### ✅ **Authentication** (Fully Functional)
- **Login**: Phone number + Password
- **Signup**: Full registration form
- **OTP Verification**: 6-digit code (default: `123456`)

**Test Credentials:**
- Phone: `+250788123456`
- Password: `password123`

---

### ✅ **Cases Management** (Fully Functional)
1. **View Cases**: Navigate to Cases tab
   - See all your reported cases
   - Filter by status
   - View case details

2. **Report Case**: Tap the + button
   - Select livestock
   - Enter symptoms
   - Add photos
   - Set urgency level
   - Submit case

3. **Case Details**: Tap any case
   - View full case information
   - See photos
   - Check status and urgency

**API Endpoints:**
- `GET /api/cases/reports/` - List cases
- `POST /api/cases/reports/` - Create case
- `GET /api/cases/reports/{id}/` - Case details

---

### ✅ **Livestock Management** (Fully Functional)
1. **View Livestock**: Navigate to Livestock tab
   - See all your animals
   - Filter by status
   - View livestock details

2. **Add Livestock**: Tap the + button
   - Select livestock type
   - Enter details (name, tag, weight, etc.)
   - Set status
   - Submit

3. **Livestock Details**: Tap any animal
   - View full information
   - See health records
   - Check reproduction info

**API Endpoints:**
- `GET /api/livestock/` - List livestock
- `POST /api/livestock/` - Create livestock
- `GET /api/livestock/{id}/` - Livestock details

---

### ✅ **Dashboard/Home** (Fully Functional)
- **Statistics Cards**:
  - Total Cases
  - Pending Cases
  - Total Livestock
  - Healthy Livestock
  - (For vets) Active Veterinarians, Registered Farmers

- **Recent Cases**: Last 3 cases with quick access

**API Endpoint:**
- `GET /api/dashboard/stats/` - Dashboard statistics

---

### ✅ **Weather** (Fully Functional)
- Current weather information
- 7-day forecast
- Health alerts based on weather
- Location-based weather

**API Endpoint:**
- `GET /api/weather/` - Weather information

---

### ✅ **Community** (Fully Functional)
1. **View Posts**: Navigate to Community tab
   - See all community posts
   - Filter by type (Question, Tip, Experience, etc.)
   - Like posts
   - View comments

2. **Create Post**: Tap the + button
   - Enter title and content
   - Select post type
   - Add tags
   - Upload photos
   - Submit

3. **Interact**: 
   - Like posts
   - Comment on posts
   - View engagement metrics

**API Endpoints:**
- `GET /api/community/posts/` - List posts
- `POST /api/community/posts/` - Create post
- `POST /api/community/posts/{id}/like/` - Like/unlike post
- `GET /api/community/comments/` - List comments
- `POST /api/community/comments/` - Create comment

---

### ✅ **Marketplace** (Fully Functional)
1. **View Products**: Navigate to Market tab
   - Browse available products
   - Filter by category
   - Search products
   - View product details

2. **Create Listing**: Tap the + button
   - Enter product details
   - Set price
   - Add photos
   - Set location
   - Submit

**API Endpoints:**
- `GET /api/marketplace/products/` - List products
- `POST /api/marketplace/products/` - Create product
- `GET /api/marketplace/categories/` - List categories

---

## 🧪 Testing Checklist

### Authentication
- [ ] Login with valid credentials
- [ ] Signup new user
- [ ] OTP verification
- [ ] Logout

### Cases
- [ ] View cases list
- [ ] Report new case
- [ ] View case details
- [ ] Filter cases by status

### Livestock
- [ ] View livestock list
- [ ] Add new livestock
- [ ] View livestock details
- [ ] Filter livestock by status

### Dashboard
- [ ] View statistics
- [ ] See recent cases
- [ ] Refresh data

### Weather
- [ ] View current weather
- [ ] See 7-day forecast
- [ ] View health alerts

### Community
- [ ] View posts
- [ ] Create post
- [ ] Like post
- [ ] Comment on post

### Marketplace
- [ ] View products
- [ ] Create product listing
- [ ] Filter by category
- [ ] Search products

---

## 🔧 Troubleshooting

### Backend Issues
1. **Migrations not applied**: 
   ```powershell
   python manage.py migrate
   ```

2. **Server not starting**: Check if port 8000 is available

3. **API errors**: Check CORS settings in `settings.py`

### Frontend Issues
1. **Build errors**: Run `flutter pub get`
2. **API connection**: Verify backend is running on `http://localhost:8000`
3. **Authentication errors**: Check token storage

---

## 📊 API Testing

You can test APIs using:
- **Postman**: Import the API endpoints
- **Browser**: Visit `http://localhost:8000/api/`
- **curl**: Command line testing

### Example API Calls

**Login:**
```bash
curl -X POST http://localhost:8000/api/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{"phone_number": "+250788123456", "password": "password123"}'
```

**Get Cases:**
```bash
curl -X GET http://localhost:8000/api/cases/reports/ \
  -H "Authorization: Bearer YOUR_TOKEN"
```

**Get Dashboard Stats:**
```bash
curl -X GET http://localhost:8000/api/dashboard/stats/ \
  -H "Authorization: Bearer YOUR_TOKEN"
```

---

## 🎉 All Features Are Ready!

Every feature is fully implemented and integrated with the backend. You can now test the complete application!

**Next Steps:**
1. Test all features using the checklist above
2. Report any issues you find
3. Add more test data through the admin panel or API

---

**Happy Testing! 🚀**

