"""
Backend authentication tests
"""
import os
import sys
import django

# Setup Django
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'backend'))
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'animalguardian.settings')
django.setup()

from django.test import TestCase
from django.contrib.auth import get_user_model
from accounts.models import User, FarmerProfile

User = get_user_model()


class AuthenticationTestCase(TestCase):
    """Test authentication functionality"""
    
    def setUp(self):
        """Set up test data"""
        self.user = User.objects.create_user(
            username='testfarmer',
            phone_number='+250789999999',
            password='Test@123456',
            user_type='farmer',
            is_verified=True,
            is_approved_by_admin=True
        )
    
    def test_user_creation(self):
        """Test user can be created"""
        self.assertIsNotNone(self.user)
        self.assertEqual(self.user.user_type, 'farmer')
        self.assertTrue(self.user.is_verified)
    
    def test_user_password(self):
        """Test password is hashed"""
        self.assertNotEqual(self.user.password, 'Test@123456')
        self.assertTrue(self.user.check_password('Test@123456'))
    
    def test_user_login(self):
        """Test user can login"""
        from django.contrib.auth import authenticate
        user = authenticate(username='testfarmer', password='Test@123456')
        self.assertIsNotNone(user)
        self.assertEqual(user, self.user)
    
    def tearDown(self):
        """Clean up"""
        self.user.delete()

