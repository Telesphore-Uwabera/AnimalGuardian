from rest_framework import serializers
from .models import CaseReport, Disease

class DiseaseSerializer(serializers.ModelSerializer):
    class Meta:
        model = Disease
        fields = '__all__'

class CaseReportSerializer(serializers.ModelSerializer):
    livestock_name = serializers.CharField(source='livestock.name', read_only=True, default='')
    livestock_type = serializers.CharField(source='livestock.livestock_type.name', read_only=True, default='')
    reporter_name = serializers.CharField(source='reporter.full_name', read_only=True, default='')
    
    class Meta:
        model = CaseReport
        fields = '__all__'
