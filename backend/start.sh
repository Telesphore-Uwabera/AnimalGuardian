#!/bin/bash
# Startup script for production deployment (Heroku, etc.)

echo "========================================="
echo "Starting AnimalGuardian Backend"
echo "========================================="

# Run migrations
echo "Running database migrations..."
python manage.py migrate --noinput --verbosity=1 || {
    echo "⚠ Migration failed, retrying..."
    python manage.py migrate --noinput --verbosity=2 || {
        echo "❌ Migration failed. Check logs."
        exit 1
    }
}

# Seed livestock types if needed (idempotent)
echo "Seeding livestock types if needed..."
python manage.py seed_livestock_types --verbosity=0 || {
    echo "⚠ Seed command failed, but continuing..."
}

# Get port from environment variable, default to 8000
PORT=${PORT:-8000}

# Calculate optimal worker count based on available CPU cores
# Railway typically has 1-2 cores, so use 2 workers (reduced for better performance)
# Too many workers can cause resource contention and slow down responses
WORKERS=${WEB_CONCURRENCY:-2}
THREADS=${GUNICORN_THREADS:-2}
TIMEOUT=${GUNICORN_TIMEOUT:-120}

# Start gunicorn with optimized settings for Railway
# Workers: 2 (optimal for Railway - reduces resource contention)
# Threads: 2 per worker (allows handling multiple requests concurrently)
# Timeout: 120 seconds (Railway needs longer timeout for cold starts)
# Keep-alive: 5 seconds (reuse connections)
# Max requests: 1000 (restart workers periodically to prevent memory leaks)
# Preload: Load app before forking (faster startup, less memory per worker)
exec gunicorn animalguardian.wsgi:application \
    --bind 0.0.0.0:$PORT \
    --workers $WORKERS \
    --threads $THREADS \
    --worker-class gthread \
    --timeout $TIMEOUT \
    --keep-alive 5 \
    --max-requests 1000 \
    --max-requests-jitter 50 \
    --preload \
    --access-logfile - \
    --error-logfile - \
    --log-level info
