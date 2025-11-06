"""
Management command to create test users for development.
"""
from django.core.management.base import BaseCommand
from accounts.models import User


class Command(BaseCommand):
    help = 'Create test users for development'

    def add_arguments(self, parser):
        parser.add_argument(
            '--email',
            type=str,
            default='admin@animalguardian.rw',
            help='Email for admin user'
        )
        parser.add_argument(
            '--password',
            type=str,
            default='admin123',
            help='Password for admin user'
        )

    def handle(self, *args, **options):
        email = options['email']
        password = options['password']
        
        # Create admin user
        if not User.objects.filter(email=email).exists():
            user = User.objects.create_user(
                username=f'admin_{email.split("@")[0]}',
                email=email,
                phone_number='+250788000000',  # Default phone for admin
                first_name='Admin',
                last_name='User',
                password=password,
                user_type='admin',
                is_staff=True,
                is_superuser=True,
                is_verified=True,
            )
            self.stdout.write(
                self.style.SUCCESS(f'Successfully created admin user: {email}')
            )
        else:
            user = User.objects.get(email=email)
            user.set_password(password)
            user.save()
            self.stdout.write(
                self.style.SUCCESS(f'Updated password for user: {email}')
            )
        
        # Create vet user
        vet_email = 'vet@animalguardian.rw'
        if not User.objects.filter(email=vet_email).exists():
            vet_user = User.objects.create_user(
                username='vet_user',
                email=vet_email,
                phone_number='+250788000001',
                first_name='Dr. Jane',
                last_name='Smith',
                password='vet123',
                user_type='veterinarian',
                is_staff=False,
                is_superuser=False,
                is_verified=True,
            )
            self.stdout.write(
                self.style.SUCCESS(f'Successfully created vet user: {vet_email}')
            )
        else:
            self.stdout.write(
                self.style.WARNING(f'Vet user already exists: {vet_email}')
            )
        
        self.stdout.write(
            self.style.SUCCESS('\nTest users created successfully!')
        )
        self.stdout.write(f'Admin: {email} / {password}')
        self.stdout.write('Vet: vet@animalguardian.rw / vet123')

