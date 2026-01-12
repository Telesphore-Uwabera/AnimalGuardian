#!/usr/bin/env bash
# Render build script for AnimalGuardian Backend
# This script runs during the build phase on Render

set -o errexit  # Exit on error

echo "========================================="
echo "Building AnimalGuardian Backend for Render"
echo "========================================="

# Upgrade pip
echo "Upgrading pip..."
pip install --upgrade pip

# Install dependencies
echo "Installing Python dependencies..."
pip install -r requirements.txt

# Collect static files
echo "Collecting static files..."
python manage.py collectstatic --noinput

# Run database migrations
echo "Running database migrations..."
python manage.py migrate --noinput

# Seed livestock types if needed (idempotent)
echo "Seeding livestock types..."
python manage.py seed_livestock_types --verbosity=0 || echo "Seed command skipped"

echo "========================================="
echo "Build completed successfully!"
echo "========================================="
