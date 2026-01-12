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

# Create admin users
echo "Creating admin users..."
python manage.py shell << 'EOF'
from accounts.models import User

admins = [
    {"username": "telesphore", "email": "telesphore911073@gmail.com", "phone": "+250780000001"},
    {"username": "uwabera", "email": "uwaberatelesphore@gmail.com", "phone": "+250780000002"},
    {"username": "telesphore_alu", "email": "t.uwabera@alustudent.com", "phone": "+250780000003"},
]

password = "91073@Tecy"

for admin in admins:
    try:
        user, created = User.objects.get_or_create(
            email=admin["email"],
            defaults={
                "username": admin["username"],
                "phone_number": admin["phone"],
                "user_type": "admin",
                "is_superuser": True,
                "is_staff": True,
                "is_active": True,
                "is_verified": True,
                "is_approved_by_admin": True,
            }
        )
        if created:
            user.set_password(password)
            user.save()
            print(f"Created admin: {admin['email']}")
        else:
            # Update existing user to admin
            user.is_superuser = True
            user.is_staff = True
            user.is_active = True
            user.is_verified = True
            user.is_approved_by_admin = True
            user.user_type = "admin"
            user.set_password(password)
            user.save()
            print(f"Updated admin: {admin['email']}")
    except Exception as e:
        print(f"Error with {admin['email']}: {e}")

print("Admin users setup complete!")
EOF

echo "========================================="
echo "Build completed successfully!"
echo "========================================="
