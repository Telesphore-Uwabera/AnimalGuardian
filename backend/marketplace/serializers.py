from rest_framework import serializers
from .models import ProductCategory, Product, ProductInquiry
from accounts.serializers import UserSerializer


class ProductCategorySerializer(serializers.ModelSerializer):
    class Meta:
        model = ProductCategory
        fields = '__all__'


class ProductSerializer(serializers.ModelSerializer):
    seller_name = serializers.CharField(source='seller.full_name', read_only=True)
    seller_username = serializers.CharField(source='seller.username', read_only=True)
    category_name = serializers.CharField(source='category.name', read_only=True)
    
    class Meta:
        model = Product
        fields = [
            'id', 'seller', 'seller_name', 'seller_username', 'category', 'category_name',
            'title', 'description', 'price', 'currency', 'is_negotiable', 'quantity', 'unit',
            'images', 'location', 'district', 'sector', 'contact_phone', 'contact_email',
            'status', 'is_featured', 'views_count', 'created_at', 'updated_at', 'expires_at'
        ]
        read_only_fields = ['seller', 'views_count']


class ProductInquirySerializer(serializers.ModelSerializer):
    inquirer_name = serializers.CharField(source='inquirer.full_name', read_only=True)
    
    class Meta:
        model = ProductInquiry
        fields = ['id', 'product', 'inquirer', 'inquirer_name', 'message', 'is_read', 'created_at']
        read_only_fields = ['inquirer']

