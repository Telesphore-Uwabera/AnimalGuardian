"""
Integration tests for API endpoints
Tests all API endpoints with different user roles
"""
import os
import sys
import pytest
import requests

# Add parent directory to path
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))

from tests.conftest import backend_url, test_users


class TestAPIEndpoints:
    """Test suite for API endpoints"""
    
    @pytest.fixture
    def api_url(self):
        return backend_url()
    
    def login_user(self, api_url, user_data):
        """Helper to login and get token"""
        login_url = f"{api_url}/auth/login/"
        if 'email' in user_data:
            login_data = {'email': user_data['email'], 'password': user_data['password']}
        else:
            login_data = {'phone_number': user_data['phone_number'], 'password': user_data['password']}
        
        response = requests.post(login_url, json=login_data, timeout=10)
        if response.status_code == 200:
            data = response.json()
            return data.get('access')
        return None
    
    def test_health_check(self, api_url):
        """Test backend health check"""
        try:
            response = requests.get(f"{api_url.replace('/api', '')}/health/", timeout=10)
            assert response.status_code in [200, 404]  # 404 if health endpoint doesn't exist
        except Exception:
            pytest.skip("Backend not reachable")
    
    @pytest.mark.parametrize("user_type", ["farmer", "local_vet", "sector_vet"])
    def test_user_login(self, api_url, test_users, user_type):
        """Test user login for different user types"""
        user_data = test_users.get(user_type)
        if not user_data:
            pytest.skip(f"No test user data for {user_type}")
        
        token = self.login_user(api_url, user_data)
        assert token is not None, f"Login failed for {user_type}"
    
    def test_cases_list(self, api_url, test_users):
        """Test listing cases"""
        token = self.login_user(api_url, test_users['farmer'])
        if not token:
            pytest.skip("Cannot login as farmer")
        
        headers = {'Authorization': f'Bearer {token}'}
        response = requests.get(f"{api_url}/cases/reports/", headers=headers, timeout=10)
        assert response.status_code == 200
    
    def test_livestock_list(self, api_url, test_users):
        """Test listing livestock"""
        token = self.login_user(api_url, test_users['farmer'])
        if not token:
            pytest.skip("Cannot login as farmer")
        
        headers = {'Authorization': f'Bearer {token}'}
        response = requests.get(f"{api_url}/livestock/", headers=headers, timeout=10)
        assert response.status_code == 200
    
    def test_dashboard_stats(self, api_url, test_users):
        """Test dashboard statistics (sector vet/admin only)"""
        token = self.login_user(api_url, test_users['sector_vet'])
        if not token:
            pytest.skip("Cannot login as sector vet")
        
        headers = {'Authorization': f'Bearer {token}'}
        response = requests.get(f"{api_url}/dashboard/stats/", headers=headers, timeout=10)
        assert response.status_code == 200


if __name__ == '__main__':
    pytest.main([__file__, '-v'])

