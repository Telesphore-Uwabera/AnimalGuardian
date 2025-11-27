#!/bin/bash
# Railway-specific startup script
# This script is optimized for Railway deployment

echo "========================================="
echo "Starting AnimalGuardian Backend on Railway"
echo "========================================="

# Change to backend directory if not already there
if [ -f "manage.py" ]; then
    echo "Already in backend directory"
elif [ -f "backend/manage.py" ]; then
    echo "Changing to backend directory..."
    cd backend || exit 1
else
    echo "❌ Error: Cannot find manage.py. Current directory: $(pwd)"
    exit 1
fi

# Run migrations (silent mode for faster startup)
echo "Running database migrations..."
python manage.py migrate --noinput --verbosity=0 || {
    echo "⚠ Migration failed, retrying..."
    python manage.py migrate --noinput --verbosity=1 || {
        echo "❌ Migration failed. Check logs."
        exit 1
    }
}

# Seed livestock types if database is empty (idempotent - safe to run multiple times)
echo "Checking if livestock types need to be seeded..."
python manage.py seed_livestock_types --verbosity=0 || {
    echo "⚠ Seed command failed, but continuing..."
}

# Get port from environment variable (Railway sets this automatically)
PORT=${PORT:-8000}

# Start gunicorn with optimized settings for Railway
# Workers: 2 (optimal for free tier)
# Threads: 2 per worker
# Timeout: 120 seconds
exec gunicorn animalguardian.wsgi:application \
    --bind 0.0.0.0:$PORT \
    --workers 2 \
    --threads 2 \
    --worker-class gthread \
    --timeout 120 \
    --keep-alive 5 \
    --max-requests 1000 \
    --max-requests-jitter 50 \
    --preload \
    --access-logfile - \
    --error-logfile - \
    --log-level info

