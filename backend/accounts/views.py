from rest_framework import generics, viewsets, status
from rest_framework.response import Response
from rest_framework.decorators import action, api_view
from rest_framework.permissions import IsAuthenticated
from django.contrib.auth import authenticate
from django.db.models import Count, Q
from rest_framework_simplejwt.tokens import RefreshToken
from rest_framework_simplejwt.views import TokenRefreshView
from .models import User, VeterinarianProfile, FarmerProfile
from .serializers import UserSerializer, VeterinarianProfileSerializer, FarmerProfileSerializer
from cases.models import CaseReport
from livestock.models import Livestock

class RegisterView(generics.CreateAPIView):
    """Register a new user."""
    queryset = User.objects.all()
    serializer_class = UserSerializer
    permission_classes = []  # Allow unauthenticated access
    
    def create(self, request, *args, **kwargs):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        user = serializer.save()
        return Response({
            'message': 'User created successfully. Please verify your phone number.',
            'user_id': user.id
        }, status=status.HTTP_201_CREATED)

class LoginView(generics.GenericAPIView):
    """Login user with phone number, email, or username and password."""
    permission_classes = []  # Allow unauthenticated access
    
    def post(self, request):
        phone_number = request.data.get('phone_number')
        email = request.data.get('email')
        username = request.data.get('username')
        password = request.data.get('password')
        
        if not password:
            return Response({
                'error': 'Password is required.'
            }, status=status.HTTP_400_BAD_REQUEST)
        
        # Try to authenticate with phone_number, email, or username
        user = None
        
        if phone_number:
            user = authenticate(username=phone_number, password=password)
        elif email:
            # Try to find user by email and authenticate with phone_number
            try:
                user_obj = User.objects.get(email=email)
                user = authenticate(username=user_obj.phone_number, password=password)
            except User.DoesNotExist:
                # User with this email doesn't exist
                return Response({
                    'error': 'Invalid credentials.'
                }, status=status.HTTP_401_UNAUTHORIZED)
        elif username:
            user = authenticate(username=username, password=password)
        else:
            return Response({
                'error': 'Phone number, email, or username is required.'
            }, status=status.HTTP_400_BAD_REQUEST)
        
        if user:
            refresh = RefreshToken.for_user(user)
            return Response({
                'access': str(refresh.access_token),
                'refresh': str(refresh),
                'user': UserSerializer(user).data
            })
        else:
            return Response({
                'error': 'Invalid credentials.'
            }, status=status.HTTP_401_UNAUTHORIZED)

class VerifyOTPView(generics.GenericAPIView):
    """Verify OTP for phone number."""
    permission_classes = []  # Allow unauthenticated access
    
    def post(self, request):
        phone_number = request.data.get('phone_number')
        otp_code = request.data.get('otp_code')
        
        # Simple OTP verification (in production, use proper OTP service)
        if otp_code == '123456':  # Default OTP for development
            try:
                user = User.objects.get(phone_number=phone_number)
                user.is_verified = True
                user.save()
                return Response({
                    'message': 'Phone number verified successfully.'
                })
            except User.DoesNotExist:
                return Response({
                    'error': 'User not found.'
                }, status=status.HTTP_404_NOT_FOUND)
        else:
            return Response({
                'error': 'Invalid OTP code.'
            }, status=status.HTTP_400_BAD_REQUEST)

class RefreshTokenView(TokenRefreshView):
    """Refresh JWT access token."""
    pass

class UserViewSet(viewsets.ModelViewSet):
    """ViewSet for User model."""
    queryset = User.objects.all()
    serializer_class = UserSerializer
    permission_classes = [IsAuthenticated]
    
    @action(detail=False, methods=['get'])
    def profile(self, request):
        """Get current user profile."""
        serializer = self.get_serializer(request.user)
        return Response(serializer.data)

class FarmerViewSet(viewsets.ModelViewSet):
    """ViewSet for Farmer profiles."""
    queryset = FarmerProfile.objects.all()
    serializer_class = FarmerProfileSerializer
    permission_classes = [IsAuthenticated]
    
    @action(detail=False, methods=['get'])
    def profile(self, request):
        """Get farmer profile."""
        try:
            profile = request.user.farmer_profile
            serializer = self.get_serializer(profile)
            return Response(serializer.data)
        except FarmerProfile.DoesNotExist:
            return Response({
                'error': 'Farmer profile not found.'
            }, status=status.HTTP_404_NOT_FOUND)

class VeterinarianViewSet(viewsets.ModelViewSet):
    """ViewSet for Veterinarian profiles."""
    queryset = VeterinarianProfile.objects.all()
    serializer_class = VeterinarianProfileSerializer
    permission_classes = [IsAuthenticated]
    
    @action(detail=False, methods=['get'])
    def profile(self, request):
        """Get veterinarian profile."""
        try:
            profile = request.user.vet_profile
            serializer = self.get_serializer(profile)
            return Response(serializer.data)
        except VeterinarianProfile.DoesNotExist:
            return Response({
                'error': 'Veterinarian profile not found.'
            }, status=status.HTTP_404_NOT_FOUND)

@api_view(['GET'])
def dashboard_stats(request):
    """Get dashboard statistics for the current user."""
    if not request.user.is_authenticated:
        return Response({'error': 'Authentication required'}, status=status.HTTP_401_UNAUTHORIZED)
    
    user = request.user
    
    # For admin/vet users, show all cases; for farmers, show only their cases
    if user.user_type in ['admin', 'veterinarian']:
        all_cases = CaseReport.objects.all()
        all_livestock = Livestock.objects.all()
    else:
        all_cases = CaseReport.objects.filter(reporter=user)
        all_livestock = Livestock.objects.filter(owner=user)
    
    # Get case statistics
    total_cases = all_cases.count()
    pending_cases = all_cases.filter(status='pending').count()
    resolved_cases = all_cases.filter(status='resolved').count()
    active_cases = all_cases.exclude(status__in=['resolved', 'closed']).count()
    
    # Get livestock statistics
    total_livestock = all_livestock.count()
    healthy_livestock = all_livestock.filter(status='healthy').count()
    sick_livestock = all_livestock.filter(status='sick').count()
    
    # Get user statistics
    total_farmers = User.objects.filter(user_type='farmer').count()
    total_veterinarians = User.objects.filter(user_type='veterinarian').count()
    
    # Get recent cases (last 5)
    recent_cases = all_cases.order_by('-reported_at')[:5]
    from cases.serializers import CaseReportSerializer
    recent_cases_data = CaseReportSerializer(recent_cases, many=True).data
    
    # Get statistics based on user role
    stats = {
        'total_cases': total_cases,
        'pending_cases': pending_cases,
        'resolved_cases': resolved_cases,
        'active_cases': active_cases,
        'total_livestock': total_livestock,
        'healthy_livestock': healthy_livestock,
        'sick_livestock': sick_livestock,
        'total_farmers': total_farmers,
        'total_veterinarians': total_veterinarians,
        'active_veterinarians': total_veterinarians,  # TODO: Calculate active vets
        'new_farmers_this_week': 0,  # TODO: Calculate new farmers this week
        'vaccinations_due': 0,  # TODO: Calculate vaccinations due
        'average_response_time': '0 hours',  # TODO: Calculate average response time
        'resolution_rate': f'{round((resolved_cases / total_cases * 100) if total_cases > 0 else 0)}%',
        'recent_cases': recent_cases_data,
    }
    
    return Response(stats)
