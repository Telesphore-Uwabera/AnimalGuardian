from rest_framework import serializers
from .models import Notification

class NotificationSerializer(serializers.ModelSerializer):
    is_read = serializers.SerializerMethodField()
    notification_type = serializers.SerializerMethodField()
    
    class Meta:
        model = Notification
        fields = '__all__'
        read_only_fields = ('created_at', 'sent_at', 'delivered_at', 'read_at')
    
    def get_is_read(self, obj):
        """Return True if notification status is 'read'."""
        return obj.status == 'read'
    
    def get_notification_type(self, obj):
        """Return notification type based on related objects."""
        if obj.related_case:
            return 'case'
        elif obj.related_livestock:
            return 'livestock'
        elif obj.related_alert:
            return 'weather'
        else:
            return 'system'
