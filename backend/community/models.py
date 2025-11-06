"""
Community models for posts, comments, and likes.
"""

from django.db import models
from accounts.models import User


class Post(models.Model):
    """Community posts by users."""
    
    POST_TYPE_CHOICES = [
        ('question', 'Question'),
        ('tip', 'Tip'),
        ('experience', 'Experience'),
        ('announcement', 'Announcement'),
        ('general', 'General'),
    ]
    
    # Post content
    author = models.ForeignKey(User, on_delete=models.CASCADE, related_name='posts')
    title = models.CharField(max_length=200)
    content = models.TextField()
    post_type = models.CharField(max_length=20, choices=POST_TYPE_CHOICES, default='general')
    
    # Media
    images = models.JSONField(default=list, blank=True)  # List of image URLs
    
    # Engagement
    likes_count = models.PositiveIntegerField(default=0)
    comments_count = models.PositiveIntegerField(default=0)
    views_count = models.PositiveIntegerField(default=0)
    
    # Tags and categories
    tags = models.JSONField(default=list, blank=True)  # List of tags
    
    # Status
    is_pinned = models.BooleanField(default=False)
    is_approved = models.BooleanField(default=True)  # For moderation
    
    # Timestamps
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        app_label = 'community'
        db_table = 'community_posts'
        verbose_name = 'Post'
        verbose_name_plural = 'Posts'
        ordering = ['-is_pinned', '-created_at']
    
    def __str__(self):
        return f"{self.title} by {self.author.full_name}"


class Comment(models.Model):
    """Comments on posts."""
    
    post = models.ForeignKey(Post, on_delete=models.CASCADE, related_name='comments')
    author = models.ForeignKey(User, on_delete=models.CASCADE, related_name='comments')
    content = models.TextField()
    
    # Parent comment for nested replies
    parent = models.ForeignKey('self', on_delete=models.CASCADE, null=True, blank=True, related_name='replies')
    
    # Engagement
    likes_count = models.PositiveIntegerField(default=0)
    
    # Status
    is_approved = models.BooleanField(default=True)
    
    # Timestamps
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        app_label = 'community'
        db_table = 'community_comments'
        verbose_name = 'Comment'
        verbose_name_plural = 'Comments'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"Comment by {self.author.full_name} on {self.post.title}"


class Like(models.Model):
    """Likes on posts and comments."""
    
    LIKE_TYPE_CHOICES = [
        ('post', 'Post'),
        ('comment', 'Comment'),
    ]
    
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='likes')
    like_type = models.CharField(max_length=10, choices=LIKE_TYPE_CHOICES)
    
    # Generic foreign key approach
    post = models.ForeignKey(Post, on_delete=models.CASCADE, null=True, blank=True, related_name='likes')
    comment = models.ForeignKey(Comment, on_delete=models.CASCADE, null=True, blank=True, related_name='likes')
    
    # Timestamps
    created_at = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        app_label = 'community'
        db_table = 'community_likes'
        verbose_name = 'Like'
        verbose_name_plural = 'Likes'
        unique_together = [
            ['user', 'post'],
            ['user', 'comment'],
        ]
    
    def __str__(self):
        if self.post:
            return f"{self.user.full_name} liked post: {self.post.title}"
        return f"{self.user.full_name} liked comment: {self.comment.id}"
