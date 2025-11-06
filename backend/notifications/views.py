from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from django.utils import timezone
from .models import Notification
from .serializers import NotificationSerializer

class NotificationViewSet(viewsets.ModelViewSet):
    """ViewSet for Notifications."""
    queryset = Notification.objects.all()
    serializer_class = NotificationSerializer
    permission_classes = [IsAuthenticated]
    
    def get_queryset(self):
        return Notification.objects.filter(recipient=self.request.user)
    
    def update(self, request, *args, **kwargs):
        """Update notification (e.g., mark as read)."""
        partial = kwargs.pop('partial', False)
        instance = self.get_object()
        
        # Only allow updating is_read or status
        if 'is_read' in request.data:
            if request.data['is_read']:
                instance.status = 'read'
                instance.read_at = timezone.now()
            else:
                instance.status = 'sent'
                instance.read_at = None
            instance.save()
            serializer = self.get_serializer(instance)
            return Response(serializer.data)
        
        serializer = self.get_serializer(instance, data=request.data, partial=partial)
        serializer.is_valid(raise_exception=True)
        self.perform_update(serializer)
        return Response(serializer.data)
    
    @action(detail=False, methods=['post'])
    def mark_all_read(self, request):
        """Mark all notifications as read for the current user."""
        updated = Notification.objects.filter(
            recipient=request.user,
            status__in=['pending', 'sent', 'delivered']
        ).update(
            status='read',
            read_at=timezone.now()
        )
        return Response({'message': f'{updated} notifications marked as read'}, status=status.HTTP_200_OK)
