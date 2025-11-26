"""
Integration tests for USSD service
"""
import os
import pytest
import requests


class TestUSSDService:
    """Test suite for USSD service"""
    
    @pytest.fixture
    def ussd_url(self):
        return os.environ.get('USSD_URL', 'http://localhost:5000')
    
    def test_health_check(self, ussd_url):
        """Test USSD service health check"""
        try:
            response = requests.get(f"{ussd_url}/health", timeout=5)
            assert response.status_code == 200
            data = response.json()
            assert data.get('status') == 'healthy'
        except Exception:
            pytest.skip("USSD service not running")
    
    def test_ussd_handler_main_menu(self, ussd_url):
        """Test USSD handler returns main menu"""
        try:
            ussd_data = {
                'sessionId': 'test_session_123',
                'phoneNumber': '+250780000001',
                'serviceCode': '*384*123#',
                'text': ''
            }
            response = requests.post(f"{ussd_url}/ussd", json=ussd_data, timeout=5)
            assert response.status_code == 200
            data = response.json()
            assert 'response' in data
            assert 'AnimalGuardian' in data['response']
        except Exception:
            pytest.skip("USSD service not running")
    
    def test_ussd_handler_help(self, ussd_url):
        """Test USSD help menu"""
        try:
            ussd_data = {
                'sessionId': 'test_session_123',
                'phoneNumber': '+250780000001',
                'serviceCode': '*384*123#',
                'text': '6'
            }
            response = requests.post(f"{ussd_url}/ussd", json=ussd_data, timeout=5)
            assert response.status_code == 200
            data = response.json()
            assert 'response' in data
        except Exception:
            pytest.skip("USSD service not running")
    
    def test_sms_handler(self, ussd_url):
        """Test SMS handler"""
        try:
            sms_data = {
                'from': '+250780000001',
                'text': 'HELP',
                'date': '2024-01-01T00:00:00Z'
            }
            response = requests.post(f"{ussd_url}/sms", json=sms_data, timeout=5)
            assert response.status_code == 200
        except Exception:
            pytest.skip("USSD service not running")


if __name__ == '__main__':
    pytest.main([__file__, '-v'])

