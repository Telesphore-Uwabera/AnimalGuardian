"""
USSD Service for AnimalGuardian
Handles USSD and SMS interactions via Africa's Talking API
"""

import os
import json
import requests
from flask import Flask, request, jsonify
from flask_cors import CORS

app = Flask(__name__)
CORS(app)

# Configuration from environment variables
BACKEND_API_URL = os.environ.get('BACKEND_API_URL', 'http://localhost:8000/api')
AFRICASTALKING_USERNAME = os.environ.get('AFRICASTALKING_USERNAME', '')
AFRICASTALKING_API_KEY = os.environ.get('AFRICASTALKING_API_KEY', '')

# USSD Menu States
MENU_MAIN = 'main'
MENU_CASE_REPORT = 'case_report'
MENU_CASE_STATUS = 'case_status'
MENU_LIVESTOCK = 'livestock'
MENU_HELP = 'help'
MENU_REGISTER = 'register'
MENU_LOGIN = 'login'


def format_ussd_response(message, end_session=False):
    """Format USSD response according to Africa's Talking format"""
    response_type = 'End' if end_session else 'Continue'
    return {
        'response': message,
        'responseType': response_type
    }


def call_backend_api(endpoint, method='GET', data=None, headers=None):
    """Make API call to backend"""
    url = f"{BACKEND_API_URL.rstrip('/')}/{endpoint.lstrip('/')}"
    try:
        if method == 'GET':
            response = requests.get(url, headers=headers, timeout=10)
        elif method == 'POST':
            response = requests.post(url, json=data, headers=headers, timeout=10)
        elif method == 'PUT':
            response = requests.put(url, json=data, headers=headers, timeout=10)
        
        if response.status_code in [200, 201]:
            return True, response.json()
        else:
            return False, response.text
    except Exception as e:
        return False, str(e)


def authenticate_user(phone_number, password):
    """Authenticate user with backend"""
    login_data = {
        'phone_number': phone_number,
        'password': password
    }
    success, response = call_backend_api('/auth/login/', method='POST', data=login_data)
    
    if success and isinstance(response, dict):
        return response.get('access'), response.get('user', {})
    return None, None


def get_user_cases(token, phone_number):
    """Get user's cases from backend"""
    headers = {'Authorization': f'Bearer {token}'}
    success, response = call_backend_api('/cases/reports/', method='GET', headers=headers)
    
    if success and isinstance(response, dict):
        results = response.get('results', [])
        if isinstance(results, list):
            return results
    return []


def get_case_status(token, case_id):
    """Get specific case status"""
    headers = {'Authorization': f'Bearer {token}'}
    success, response = call_backend_api(f'/cases/reports/{case_id}/', method='GET', headers=headers)
    
    if success:
        return response
    return None


def create_case_report(token, case_data):
    """Create a new case report"""
    headers = {'Authorization': f'Bearer {token}'}
    success, response = call_backend_api('/cases/reports/', method='POST', data=case_data, headers=headers)
    
    if success:
        return response
    return None


def get_user_livestock(token):
    """Get user's livestock"""
    headers = {'Authorization': f'Bearer {token}'}
    success, response = call_backend_api('/livestock/', method='GET', headers=headers)
    
    if success and isinstance(response, dict):
        results = response.get('results', [])
        if isinstance(results, list):
            return results
    return []


@app.route('/health', methods=['GET'])
def health_check():
    """Health check endpoint"""
    return jsonify({
        'status': 'healthy',
        'service': 'USSD Service',
        'backend_url': BACKEND_API_URL
    }), 200


@app.route('/ussd', methods=['POST'])
def ussd_handler():
    """
    Handle USSD requests from Africa's Talking
    Expected format:
    {
        "sessionId": "string",
        "phoneNumber": "string",
        "serviceCode": "string",
        "text": "string"
    }
    """
    try:
        data = request.get_json()
        if not data:
            # Try form data
            data = request.form.to_dict()
        
        session_id = data.get('sessionId', '')
        phone_number = data.get('phoneNumber', '')
        service_code = data.get('serviceCode', '')
        text = data.get('text', '').strip()
        
        # Remove + from phone number if present
        if phone_number.startswith('+'):
            phone_number = phone_number[1:]
        # Format to +250 format for Rwanda
        if phone_number.startswith('250'):
            phone_number = '+' + phone_number
        elif phone_number.startswith('0'):
            phone_number = '+250' + phone_number[1:]
        elif not phone_number.startswith('+'):
            phone_number = '+250' + phone_number
        
        # Parse user input
        text_parts = text.split('*') if text else []
        
        # Main menu
        if not text or text == '':
            menu = (
                "AnimalGuardian USSD\n"
                "1. Report Case\n"
                "2. Check Case Status\n"
                "3. My Livestock\n"
                "4. Register\n"
                "5. Login\n"
                "6. Help\n"
                "0. Exit"
            )
            return jsonify(format_ussd_response(menu))
        
        # Handle menu selection
        choice = text_parts[0] if text_parts else ''
        
        if choice == '0':
            return jsonify(format_ussd_response("Thank you for using AnimalGuardian!", end_session=True))
        
        elif choice == '1':
            # Report Case
            if len(text_parts) == 1:
                menu = (
                    "Report Animal Case\n"
                    "Enter livestock tag number:\n"
                    "(Type * to go back)"
                )
                return jsonify(format_ussd_response(menu))
            
            tag_number = text_parts[1] if len(text_parts) > 1 else ''
            if tag_number == '*':
                # Go back to main menu
                menu = (
                    "AnimalGuardian USSD\n"
                    "1. Report Case\n"
                    "2. Check Case Status\n"
                    "3. My Livestock\n"
                    "4. Register\n"
                    "5. Login\n"
                    "6. Help\n"
                    "0. Exit"
                )
                return jsonify(format_ussd_response(menu))
            
            # For now, prompt for more details (in production, would require authentication)
            menu = (
                f"Reporting case for tag: {tag_number}\n"
                "Please complete your report on the mobile app or web dashboard.\n"
                "USSD case reporting coming soon."
            )
            return jsonify(format_ussd_response(menu, end_session=True))
        
        elif choice == '2':
            # Check Case Status
            if len(text_parts) == 1:
                menu = (
                    "Check Case Status\n"
                    "You need to be logged in.\n"
                    "Select 5 from main menu to login first.\n"
                    "Or use the mobile app for full features."
                )
                return jsonify(format_ussd_response(menu, end_session=True))
        
        elif choice == '3':
            # My Livestock
            menu = (
                "My Livestock\n"
                "Please login first (option 5) or use the mobile app for full livestock management."
            )
            return jsonify(format_ussd_response(menu, end_session=True))
        
        elif choice == '4':
            # Register
            menu = (
                "Registration\n"
                "To register, please use the mobile app or contact your sector veterinarian.\n"
                "USSD registration coming soon."
            )
            return jsonify(format_ussd_response(menu, end_session=True))
        
        elif choice == '5':
            # Login
            if len(text_parts) == 1:
                menu = "Login\nEnter your phone number:\n(Format: 0781234567)"
                return jsonify(format_ussd_response(menu))
            
            # Phone number entered, ask for password
            if len(text_parts) == 2:
                menu = "Enter your password:"
                return jsonify(format_ussd_response(menu))
            
            # Both phone and password entered
            if len(text_parts) == 3:
                entered_phone = text_parts[1]
                password = text_parts[2]
                
                # Format phone number
                if not entered_phone.startswith('+'):
                    if entered_phone.startswith('0'):
                        entered_phone = '+250' + entered_phone[1:]
                    else:
                        entered_phone = '+250' + entered_phone
                
                token, user = authenticate_user(entered_phone, password)
                if token:
                    menu = (
                        f"Login Successful!\n"
                        f"Welcome {user.get('username', 'User')}\n"
                        "You can now:\n"
                        "1. Report cases\n"
                        "2. Check case status\n"
                        "3. View livestock\n"
                        "\nFor full features, use the mobile app."
                    )
                    return jsonify(format_ussd_response(menu, end_session=True))
                else:
                    menu = "Login failed. Please check your phone number and password.\nTry again from main menu."
                    return jsonify(format_ussd_response(menu, end_session=True))
        
        elif choice == '6':
            # Help
            menu = (
                "AnimalGuardian Help\n"
                "Report animal health issues via USSD or mobile app.\n"
                "Contact your local veterinarian for assistance.\n"
                "\nFull features available on mobile app."
            )
            return jsonify(format_ussd_response(menu, end_session=True))
        
        else:
            menu = "Invalid option. Please select 1-6 or 0 to exit."
            return jsonify(format_ussd_response(menu, end_session=True))
    
    except Exception as e:
        error_msg = f"An error occurred. Please try again later.\nError: {str(e)[:50]}"
        return jsonify(format_ussd_response(error_msg, end_session=True))


@app.route('/sms', methods=['POST'])
def sms_handler():
    """
    Handle incoming SMS messages
    Expected format from Africa's Talking:
    {
        "from": "string",
        "text": "string",
        "date": "string"
    }
    """
    try:
        data = request.get_json()
        if not data:
            data = request.form.to_dict()
        
        from_number = data.get('from', '')
        message_text = data.get('text', '').strip().upper()
        date = data.get('date', '')
        
        # Format phone number
        if from_number.startswith('+'):
            from_number = from_number[1:]
        if from_number.startswith('250'):
            from_number = '+' + from_number
        elif from_number.startswith('0'):
            from_number = '+250' + from_number[1:]
        
        # Handle SMS commands
        if message_text == 'HELP':
            response_text = (
                "AnimalGuardian SMS Help\n"
                "Available commands:\n"
                "HELP - Show this message\n"
                "STATUS - Check case status\n"
                "For full features, use the mobile app or dial *384*123#"
            )
        elif message_text == 'STATUS':
            response_text = (
                "To check case status, please login via USSD (*384*123#) "
                "or use the mobile app for detailed information."
            )
        else:
            response_text = (
                "Thank you for contacting AnimalGuardian.\n"
                "Send HELP for available commands.\n"
                "Dial *384*123# for USSD menu.\n"
                "Download our mobile app for full features."
            )
        
        # In production, you would send SMS response via Africa's Talking API
        # For now, just log it
        print(f"SMS Response to {from_number}: {response_text}")
        
        return jsonify({
            'status': 'success',
            'message': 'SMS received and processed'
        }), 200
    
    except Exception as e:
        return jsonify({
            'status': 'error',
            'message': str(e)
        }), 500


if __name__ == '__main__':
    port = int(os.environ.get('PORT', 5000))
    debug = os.environ.get('FLASK_DEBUG', 'False').lower() == 'true'
    app.run(host='0.0.0.0', port=port, debug=debug)

