from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated, IsAuthenticatedOrReadOnly
from django.db.models import Q
from .models import ProductCategory, Product, ProductInquiry
from .serializers import ProductCategorySerializer, ProductSerializer, ProductInquirySerializer


class ProductCategoryViewSet(viewsets.ReadOnlyModelViewSet):
    """ViewSet for product categories."""
    queryset = ProductCategory.objects.all()
    serializer_class = ProductCategorySerializer
    permission_classes = []


class ProductViewSet(viewsets.ModelViewSet):
    """ViewSet for marketplace products."""
    queryset = Product.objects.filter(status='available')
    serializer_class = ProductSerializer
    permission_classes = [IsAuthenticatedOrReadOnly]
    
    def get_queryset(self):
        queryset = Product.objects.all()
        
        # Filter by status
        status_filter = self.request.query_params.get('status', 'available')
        if status_filter:
            queryset = queryset.filter(status=status_filter)
        
        # Filter by category
        category = self.request.query_params.get('category', None)
        if category:
            queryset = queryset.filter(category_id=category)
        
        # Search
        search = self.request.query_params.get('search', None)
        if search:
            queryset = queryset.filter(
                Q(title__icontains=search) | Q(description__icontains=search)
            )
        
        # Filter by seller
        seller = self.request.query_params.get('seller', None)
        if seller:
            queryset = queryset.filter(seller_id=seller)
        
        # Filter by location
        district = self.request.query_params.get('district', None)
        if district:
            queryset = queryset.filter(district__icontains=district)
        
        # Price range
        min_price = self.request.query_params.get('min_price', None)
        max_price = self.request.query_params.get('max_price', None)
        if min_price:
            queryset = queryset.filter(price__gte=min_price)
        if max_price:
            queryset = queryset.filter(price__lte=max_price)
        
        return queryset.order_by('-is_featured', '-created_at')
    
    def perform_create(self, serializer):
        serializer.save(seller=self.request.user)
    
    @action(detail=True, methods=['post'])
    def view(self, request, pk=None):
        """Increment view count."""
        product = self.get_object()
        product.views_count += 1
        product.save()
        return Response({'views_count': product.views_count})


class ProductInquiryViewSet(viewsets.ModelViewSet):
    """ViewSet for product inquiries."""
    queryset = ProductInquiry.objects.all()
    serializer_class = ProductInquirySerializer
    permission_classes = [IsAuthenticated]
    
    def get_queryset(self):
        queryset = ProductInquiry.objects.all()
        
        # Filter by product
        product_id = self.request.query_params.get('product', None)
        if product_id:
            queryset = queryset.filter(product_id=product_id)
        
        # Filter by inquirer (for user's own inquiries)
        # Filter by product owner (for seller's inquiries)
        user = self.request.user
        if self.request.query_params.get('my_inquiries', None):
            queryset = queryset.filter(inquirer=user)
        elif self.request.query_params.get('my_products', None):
            queryset = queryset.filter(product__seller=user)
        
        return queryset.order_by('-created_at')
    
    def perform_create(self, serializer):
        serializer.save(inquirer=self.request.user)
