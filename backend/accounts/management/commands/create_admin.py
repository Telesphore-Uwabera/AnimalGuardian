"""
Django management command to create admin superuser
Run: python manage.py create_admin
Or non-interactive: python manage.py create_admin --noinput --username admin --email admin@example.com --phone +250780000000 --password yourpassword
"""
from django.core.management.base import BaseCommand
from accounts.models import User
import getpass
import os


class Command(BaseCommand):
    help = 'Creates or updates admin superuser (supports both interactive and non-interactive modes)'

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
        parser.add_argument(
            '--password',
            type=str,
            help='Password for the admin user (for non-interactive mode)',
        )
        parser.add_argument(
            '--noinput',
            action='store_true',
            help='Run in non-interactive mode',
        )

    def handle(self, *args, **options):
        noinput = options.get('noinput', False)
        
        # Get username
        username = options.get('username') or os.environ.get('ADMIN_USERNAME')
        if not username:
            if noinput:
                self.stdout.write(self.style.ERROR('Username is required (use --username or ADMIN_USERNAME env var)'))
                return
            username = input('Username: ').strip()
            if not username:
                self.stdout.write(self.style.ERROR('Username is required'))
                return

        # Get email
        email = options.get('email') or os.environ.get('ADMIN_EMAIL')
        if not email and not noinput:
            email = input('Email (optional): ').strip()
            if not email:
                email = None

        # Get phone number
        phone_number = options.get('phone') or os.environ.get('ADMIN_PHONE')
        if not phone_number:
            if noinput:
                self.stdout.write(self.style.ERROR('Phone number is required (use --phone or ADMIN_PHONE env var)'))
                return
            phone_number = input('Phone number: ').strip()
            if not phone_number:
                self.stdout.write(self.style.ERROR('Phone number is required'))
                return

        # Get password
        password = options.get('password') or os.environ.get('ADMIN_PASSWORD')
        if not password:
            if noinput:
                self.stdout.write(self.style.ERROR('Password is required (use --password or ADMIN_PASSWORD env var)'))
                return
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

