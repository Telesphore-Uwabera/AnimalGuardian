from rest_framework.decorators import api_view
from rest_framework.response import Response
from rest_framework import status
from rest_framework.permissions import IsAuthenticated
import requests
from django.conf import settings

@api_view(['GET'])
def get_weather(request):
    """Get weather information for a location."""
    # For now, return mock data
    # In production, integrate with OpenWeatherMap or similar API
    
    location = request.query_params.get('location', 'Kigali')
    
    # Mock weather data
    weather_data = {
        'location': location,
        'temperature': 28,
        'condition': 'Partly Cloudy',
        'humidity': 65,
        'wind_speed': 12,
        'pressure': 1013,
        'visibility': 10,
        'high': 30,
        'low': 15,
        'forecast': [
            {'day': 'Today', 'high': 30, 'low': 15, 'condition': 'Sunny'},
            {'day': 'Tomorrow', 'high': 29, 'low': 16, 'condition': 'Partly Cloudy'},
            {'day': 'Wed', 'high': 27, 'low': 14, 'condition': 'Cloudy'},
            {'day': 'Thu', 'high': 28, 'low': 15, 'condition': 'Sunny'},
            {'day': 'Fri', 'high': 31, 'low': 17, 'condition': 'Sunny'},
            {'day': 'Sat', 'high': 26, 'low': 13, 'condition': 'Rainy'},
            {'day': 'Sun', 'high': 25, 'low': 12, 'condition': 'Cloudy'},
        ],
        'alerts': [
            {
                'type': 'heat',
                'message': 'High temperatures expected. Ensure adequate water supply for livestock.',
                'severity': 'warning',
            }
        ],
    }
    
    return Response(weather_data)

