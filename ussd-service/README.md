# USSD Service for AnimalGuardian

A Flask-based USSD and SMS service that integrates with Africa's Talking API to provide USSD menu access to AnimalGuardian features.

## Features

- **USSD Menu System**: Interactive menu for farmers to access AnimalGuardian services
- **SMS Handler**: Process incoming SMS messages
- **Backend Integration**: Connects to AnimalGuardian Django backend API
- **Authentication**: User login via USSD
- **Case Reporting**: Report animal health cases (coming soon)
- **Case Status**: Check case status (coming soon)
- **Livestock Management**: View livestock information (coming soon)

## Setup

### Prerequisites

- Python 3.11+
- Flask
- Africa's Talking account (for production)

### Installation

1. **Create virtual environment:**
   ```bash
   python -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   ```

2. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

3. **Configure environment:**
   ```bash
   cp .env.example .env
   # Edit .env with your configuration
   ```

4. **Set environment variables:**
   - `BACKEND_API_URL`: Backend API URL (default: http://localhost:8000/api)
   - `AFRICASTALKING_USERNAME`: Africa's Talking username
   - `AFRICASTALKING_API_KEY`: Africa's Talking API key
   - `FLASK_DEBUG`: Enable debug mode (True/False)
   - `PORT`: Port to run service on (default: 5000)

### Running Locally

```bash
python app.py
```

Or with environment variables:

```bash
BACKEND_API_URL=http://localhost:8000/api python app.py
```

The service will start on `http://localhost:5000`

## Endpoints

### Health Check

```
GET /health
```

Returns service health status.

### USSD Handler

```
POST /ussd
```

Handles USSD requests from Africa's Talking. Expected format:

```json
{
  "sessionId": "string",
  "phoneNumber": "string",
  "serviceCode": "string",
  "text": "string"
}
```

### SMS Handler

```
POST /sms
```

Handles incoming SMS messages. Expected format:

```json
{
  "from": "string",
  "text": "string",
  "date": "string"
}
```

## USSD Menu

Dial `*384*123#` to access the USSD menu:

1. **Report Case** - Report an animal health issue
2. **Check Case Status** - Check the status of reported cases
3. **My Livestock** - View livestock information
4. **Register** - Register a new account
5. **Login** - Login to your account
6. **Help** - Get help information
0. **Exit** - Exit the menu

## Docker Deployment

Build and run with Docker:

```bash
docker build -t ussd-service .
docker run -p 5000:5000 \
  -e BACKEND_API_URL=http://backend:8000/api \
  -e AFRICASTALKING_USERNAME=your-username \
  -e AFRICASTALKING_API_KEY=your-api-key \
  ussd-service
```

Or use docker-compose from the project root:

```bash
docker-compose up ussd
```

## Integration with Africa's Talking

1. Create an account on [Africa's Talking](https://africastalking.com/)
2. Create a USSD service
3. Configure the callback URL: `https://your-domain.com/ussd`
4. Configure SMS callback URL: `https://your-domain.com/sms`
5. Set the service code (e.g., `*384*123#`)

## Development

### Testing

Test the health endpoint:

```bash
curl http://localhost:5000/health
```

Test USSD handler locally:

```bash
curl -X POST http://localhost:5000/ussd \
  -H "Content-Type: application/json" \
  -d '{
    "sessionId": "test123",
    "phoneNumber": "+250780000001",
    "serviceCode": "*384*123#",
    "text": ""
  }'
```

## Production Deployment

1. Deploy to a cloud platform (Railway, Heroku, AWS, etc.)
2. Set environment variables
3. Configure Africa's Talking callbacks
4. Ensure HTTPS is enabled (required by Africa's Talking)
5. Test the service

## Notes

- The USSD service currently provides basic menu navigation
- Full case reporting and livestock management features are in development
- For full features, users should use the mobile app or web dashboard
- Authentication tokens are not persisted between USSD sessions (stateless)

## Support

For issues or questions, contact the development team.

