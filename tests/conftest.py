"""
Pytest configuration and fixtures for AnimalGuardian tests
"""
import os
import sys
import pytest
import django
from django.conf import settings

# Add backend to path
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', 'backend'))

# Setup Django
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'animalguardian.settings')
django.setup()


@pytest.fixture
def backend_url():
    """Get backend URL from environment or use default"""
    return os.environ.get('BACKEND_URL', 'http://localhost:8000/api')


@pytest.fixture
def test_users():
    """Test user credentials"""
    return {
        'farmer': {
            'phone_number': '+250780000001',
            'password': 'Test@123456',
            'username': 'farmer1'
        },
        'local_vet': {
            'phone_number': '+250780000003',
            'password': 'Test@123456',
            'username': 'localvet1'
        },
        'sector_vet': {
            'phone_number': '+250780000004',
            'password': 'Test@123456',
            'username': 'sectorvet1'
        },
        'admin': {
            'email': 'mutesijosephine324@gmail.com',
            'password': 'Admin@123456'
        },
        'field_officer': {
            'phone_number': '+250780000005',
            'password': 'Test@123456',
            'username': 'fieldofficer1'
        }
    }

