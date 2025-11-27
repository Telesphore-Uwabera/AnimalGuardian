# 🚂 Railway Deployment Guide for AnimalGuardian

Railway is an excellent choice for hosting both your backend and database! It allows multiple PostgreSQL databases on the free tier.

## 🎯 Why Railway?

- ✅ **Multiple Databases**: Free tier allows multiple PostgreSQL databases
- ✅ **Simple Setup**: Auto-detects Django projects
- ✅ **Integrated**: Backend and database on the same platform
- ✅ **Free Tier**: $5 free credit monthly (enough for small projects)
- ✅ **Easy Scaling**: Upgrade when needed

---

## 🚀 Quick Deployment Steps

### Step 1: Create Railway Account

1. Go to [railway.app](https://railway.app)
2. Sign up with GitHub (recommended)
3. Verify your email

### Step 2: Create New Project

1. Click **"New Project"**
2. Select **"Deploy from GitHub repo"**
3. Choose your `AnimalGuardian` repository
4. Railway will auto-detect it's a Django project

### Step 3: Add PostgreSQL Database

1. In your Railway project dashboard
2. Click **"+ New"** → **"Database"** → **"Add PostgreSQL"**
3. Railway will automatically:
   - Create the database
   - Set `DATABASE_URL` environment variable
   - Link it to your service

### Step 4: Configure Backend Service

Railway should auto-detect your Django backend. Verify these settings:

1. **Service Settings:**
   - **Root Directory**: Leave empty (or set to `backend` if needed)
   - **Build Command**: `cd backend && pip install --upgrade pip setuptools wheel && pip install -r requirements.txt`
   - **Start Command**: `cd backend && python manage.py migrate --noinput && gunicorn animalguardian.wsgi:application --bind 0.0.0.0:$PORT --workers 2 --threads 2 --timeout 120`

2. **Environment Variables:**
   Railway will automatically set:
   - `DATABASE_URL` (from linked PostgreSQL)
   - `PORT` (automatically set)
   - `RAILWAY_ENVIRONMENT` (automatically set)

   You need to add:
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

### Step 5: Deploy

1. Railway will automatically deploy when you push to your connected branch
2. Or click **"Deploy"** manually
3. Monitor the build logs

### Step 6: Get Your Service URL

After deployment:
1. Go to your service → **"Settings"**
2. Click **"Generate Domain"** to get a public URL
3. Your API will be available at: `https://your-service.railway.app`

---

## 📝 Railway Configuration File

The `railway.json` file in the root directory configures Railway:

```json
{
  "build": {
    "builder": "NIXPACKS",
    "buildCommand": "cd backend && pip install --upgrade pip setuptools wheel && pip install -r requirements.txt"
  },
  "deploy": {
    "startCommand": "cd backend && python manage.py migrate --noinput && gunicorn animalguardian.wsgi:application --bind 0.0.0.0:$PORT --workers 2 --threads 2 --timeout 120"
  }
}
```

---

## 🔧 Manual Setup (Alternative)

If Railway doesn't auto-detect:

1. **Create Web Service:**
   - Click **"+ New"** → **"GitHub Repo"**
   - Select your repository
   - Railway will create a service

2. **Configure Service:**
   - **Root Directory**: `backend` (if needed)
   - **Build Command**: `pip install --upgrade pip setuptools wheel && pip install -r requirements.txt`
   - **Start Command**: `python manage.py migrate --noinput && gunicorn animalguardian.wsgi:application --bind 0.0.0.0:$PORT --workers 2 --threads 2 --timeout 120`

3. **Add PostgreSQL:**
   - Click **"+ New"** → **"Database"** → **"Add PostgreSQL"**
   - Railway automatically links it and sets `DATABASE_URL`

---

## ✅ Post-Deployment Checklist

- [ ] Service is running (check Railway dashboard)
- [ ] Database is linked (check environment variables for `DATABASE_URL`)
- [ ] Migrations ran successfully (check logs)
- [ ] Can access API: `https://your-service.railway.app/api/`
- [ ] Health check works: `https://your-service.railway.app/health/`
- [ ] Email configuration is set
- [ ] Update frontend/web-dashboard `.env` files with Railway URL

---

## 🔍 Verifying Deployment

### Check Service Status
- Go to Railway dashboard → Your service
- Status should show "Active"

### Test API Endpoints
```bash
# Health check
curl https://your-service.railway.app/health/

# API root
curl https://your-service.railway.app/api/
```

### Check Logs
- Railway dashboard → Your service → "Logs" tab
- Look for migration messages and startup confirmation

---

## 🛠️ Troubleshooting

### Database Connection Issues
- Verify `DATABASE_URL` is set in environment variables
- Check database is running (Railway dashboard)
- Ensure database is linked to your service

### Build Failures
- Check logs for specific errors
- Verify Python version matches (3.11.0)
- Ensure all dependencies are in `requirements.txt`

### Service Won't Start
- Check logs for error messages
- Verify `SECRET_KEY` is set
- Ensure `DJANGO_SETTINGS_MODULE` is correct
- Check `ALLOWED_HOSTS` includes Railway domain

---

## 💰 Railway Pricing

**Free Tier:**
- $5 free credit monthly
- Enough for small projects
- Multiple databases allowed
- Auto-sleeps after inactivity (wakes on request)

**Paid Plans:**
- Start at $5/month
- No sleep time
- More resources
- Better performance

---

## 🔄 Migrating from Render

If you're currently on Render and want to migrate:

1. **Keep Render running** (for now)
2. **Deploy to Railway** (follow steps above)
3. **Test Railway deployment** thoroughly
4. **Update frontend/web-dashboard** to point to Railway
5. **Switch DNS/domains** when ready
6. **Decommission Render** after migration confirmed

---

## 📚 Additional Resources

- [Railway Documentation](https://docs.railway.app)
- [Railway Django Guide](https://docs.railway.app/guides/django)
- [Railway PostgreSQL Guide](https://docs.railway.app/databases/postgresql)

---

**Happy Deploying on Railway! 🚂**

