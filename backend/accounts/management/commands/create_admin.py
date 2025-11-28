"""
Django management command to create admin superuser interactively
Run: python manage.py create_admin
"""
from django.core.management.base import BaseCommand
from accounts.models import User
import getpass


class Command(BaseCommand):
    help = 'Creates or updates admin superuser interactively (no hardcoded credentials)'

    def add_arguments(self, parser):
        parser.add_argument(
            '--username',
            type=str,
            help='Username for the admin user',
        )
        parser.add_argument(
            '--email',
            type=str,
            help='Email for the admin user',
        )
        parser.add_argument(
            '--phone',
            type=str,
            help='Phone number for the admin user',
        )

    def handle(self, *args, **options):
        # Get username
        username = options.get('username')
        if not username:
            username = input('Username: ').strip()
            if not username:
                self.stdout.write(self.style.ERROR('Username is required'))
                return

        # Get email
        email = options.get('email')
        if not email:
            email = input('Email (optional): ').strip()
            if not email:
                email = None

        # Get phone number
        phone_number = options.get('phone')
        if not phone_number:
            phone_number = input('Phone number: ').strip()
            if not phone_number:
                self.stdout.write(self.style.ERROR('Phone number is required'))
                return

        # Get password
        password = getpass.getpass('Password: ')
        if not password:
            self.stdout.write(self.style.ERROR('Password is required'))
            return

        password_confirm = getpass.getpass('Password (again): ')
        if password != password_confirm:
            self.stdout.write(self.style.ERROR('Passwords do not match'))
            return

        # Check if user exists
        user = None
        if User.objects.filter(username=username).exists():
            user = User.objects.get(username=username)
            self.stdout.write(f'User {username} already exists. Updating to superuser...')
        elif phone_number and User.objects.filter(phone_number=phone_number).exists():
            user = User.objects.get(phone_number=phone_number)
            self.stdout.write(f'User with phone {phone_number} already exists. Updating to superuser...')
        elif email and User.objects.filter(email=email).exists():
            user = User.objects.get(email=email)
            self.stdout.write(f'User with email {email} already exists. Updating to superuser...')

        if user:
            # Update existing user
            user.username = username
            if email:
                user.email = email
            if phone_number:
                user.phone_number = phone_number
            user.is_superuser = True
            user.is_staff = True
            user.is_active = True
            user.user_type = 'admin'
            user.is_verified = True
            user.is_approved_by_admin = True
            user.set_password(password)
            user.save()
            self.stdout.write(
                self.style.SUCCESS(f'Successfully updated user {username} to superuser')
            )
        else:
            # Create new superuser
            try:
                user = User.objects.create_superuser(
                    username=username,
                    phone_number=phone_number,
                    email=email,
                    password=password,
                    user_type='admin',
                    is_verified=True,
                )
                user.is_approved_by_admin = True
                user.save()
                self.stdout.write(
                    self.style.SUCCESS(f'Successfully created superuser: {username}')
                )
            except Exception as e:
                self.stdout.write(
                    self.style.ERROR(f'Error creating superuser: {e}')
                )
                return

        # Display created user info
        self.stdout.write('\n' + '='*50)
        self.stdout.write(self.style.SUCCESS('Admin user created successfully!'))
        self.stdout.write('='*50)
        self.stdout.write(f'   Username: {user.username}')
        if user.email:
            self.stdout.write(f'   Email: {user.email}')
        if user.phone_number:
            self.stdout.write(f'   Phone: {user.phone_number}')
        self.stdout.write(f'   Is Superuser: {user.is_superuser}')
        self.stdout.write(f'   Is Staff: {user.is_staff}')
        self.stdout.write(self.style.WARNING('\nIMPORTANT: Keep these credentials secure!'))

