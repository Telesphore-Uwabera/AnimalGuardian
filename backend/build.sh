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

# Create admin user
echo "Creating admin user..."
python manage.py shell << 'EOF'
from accounts.models import User

# Delete other admin users if they exist
emails_to_delete = ["uwaberatelesphore@gmail.com", "t.uwabera@alustudent.com"]
for email in emails_to_delete:
    try:
        User.objects.filter(email=email).delete()
        print(f"Deleted user: {email}")
    except Exception as e:
        print(f"Could not delete {email}: {e}")

# Create or update main admin
admin_email = "telesphore91073@gmail.com"
admin_username = "telesphore"
admin_phone = "+250780000001"
password = "91073@Tecy"

try:
    user, created = User.objects.get_or_create(
        email=admin_email,
        defaults={
            "username": admin_username,
            "phone_number": admin_phone,
            "user_type": "admin",
            "is_superuser": True,
            "is_staff": True,
            "is_active": True,
            "is_verified": True,
            "is_approved_by_admin": True,
        }
    )
    user.set_password(password)
    user.is_superuser = True
    user.is_staff = True
    user.is_active = True
    user.is_verified = True
    user.is_approved_by_admin = True
    user.user_type = "admin"
    user.save()
    if created:
        print(f"Created admin: {admin_email}")
    else:
        print(f"Updated admin: {admin_email}")
except Exception as e:
    print(f"Error: {e}")

print("Admin setup complete!")
EOF

echo "========================================="
echo "Build completed successfully!"
echo "========================================="
