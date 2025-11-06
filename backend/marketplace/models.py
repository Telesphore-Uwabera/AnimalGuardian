"""
Marketplace models for products and listings.
"""

from django.db import models
from django.core.validators import MinValueValidator
from accounts.models import User


class ProductCategory(models.Model):
    """Product categories."""
    
    name = models.CharField(max_length=100, unique=True)
    name_kinyarwanda = models.CharField(max_length=100, blank=True)
    description = models.TextField(blank=True)
    icon = models.CharField(max_length=50, blank=True)  # Icon name or emoji
    
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        app_label = 'marketplace'
        db_table = 'product_categories'
        verbose_name = 'Product Category'
        verbose_name_plural = 'Product Categories'
        ordering = ['name']
    
    def __str__(self):
        return self.name


class Product(models.Model):
    """Products for sale in the marketplace."""
    
    STATUS_CHOICES = [
        ('available', 'Available'),
        ('sold', 'Sold'),
        ('pending', 'Pending'),
        ('expired', 'Expired'),
    ]
    
    # Basic information
    seller = models.ForeignKey(User, on_delete=models.CASCADE, related_name='products')
    category = models.ForeignKey(ProductCategory, on_delete=models.SET_NULL, null=True, blank=True)
    title = models.CharField(max_length=200)
    description = models.TextField()
    
    # Pricing
    price = models.DecimalField(max_digits=10, decimal_places=2, validators=[MinValueValidator(0)])
    currency = models.CharField(max_length=3, default='RWF')
    is_negotiable = models.BooleanField(default=False)
    
    # Product details
    quantity = models.PositiveIntegerField(default=1)
    unit = models.CharField(max_length=20, default='piece')  # piece, kg, liter, etc.
    
    # Media
    images = models.JSONField(default=list, blank=True)  # List of image URLs
    
    # Location
    location = models.CharField(max_length=200, blank=True)
    district = models.CharField(max_length=100, blank=True)
    sector = models.CharField(max_length=100, blank=True)
    
    # Contact
    contact_phone = models.CharField(max_length=17, blank=True)
    contact_email = models.EmailField(blank=True)
    
    # Status
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='available')
    is_featured = models.BooleanField(default=False)
    
    # Engagement
    views_count = models.PositiveIntegerField(default=0)
    
    # Timestamps
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    expires_at = models.DateTimeField(null=True, blank=True)
    
    class Meta:
        app_label = 'marketplace'
        db_table = 'marketplace_products'
        verbose_name = 'Product'
        verbose_name_plural = 'Products'
        ordering = ['-is_featured', '-created_at']
    
    def __str__(self):
        return f"{self.title} - {self.price} {self.currency}"


class ProductInquiry(models.Model):
    """Inquiries about products."""
    
    product = models.ForeignKey(Product, on_delete=models.CASCADE, related_name='inquiries')
    inquirer = models.ForeignKey(User, on_delete=models.CASCADE, related_name='product_inquiries')
    message = models.TextField()
    
    # Status
    is_read = models.BooleanField(default=False)
    
    # Timestamps
    created_at = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        app_label = 'marketplace'
        db_table = 'product_inquiries'
        verbose_name = 'Product Inquiry'
        verbose_name_plural = 'Product Inquiries'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"Inquiry about {self.product.title} from {self.inquirer.full_name}"
