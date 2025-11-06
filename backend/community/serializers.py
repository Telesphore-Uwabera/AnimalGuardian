from rest_framework import serializers
from .models import Post, Comment, Like
from accounts.serializers import UserSerializer


class PostSerializer(serializers.ModelSerializer):
    author_name = serializers.CharField(source='author.full_name', read_only=True)
    author_username = serializers.CharField(source='author.username', read_only=True)
    is_liked = serializers.SerializerMethodField()
    
    class Meta:
        model = Post
        fields = [
            'id', 'author', 'author_name', 'author_username', 'title', 'content',
            'post_type', 'images', 'likes_count', 'comments_count', 'views_count',
            'tags', 'is_pinned', 'is_approved', 'created_at', 'updated_at', 'is_liked'
        ]
        read_only_fields = ['author', 'likes_count', 'comments_count', 'views_count']
    
    def get_is_liked(self, obj):
        request = self.context.get('request')
        if request and request.user.is_authenticated:
            return Like.objects.filter(user=request.user, post=obj).exists()
        return False


class CommentSerializer(serializers.ModelSerializer):
    author_name = serializers.CharField(source='author.full_name', read_only=True)
    author_username = serializers.CharField(source='author.username', read_only=True)
    is_liked = serializers.SerializerMethodField()
    replies = serializers.SerializerMethodField()
    
    class Meta:
        model = Comment
        fields = [
            'id', 'post', 'author', 'author_name', 'author_username', 'content',
            'parent', 'likes_count', 'is_approved', 'created_at', 'updated_at',
            'is_liked', 'replies'
        ]
        read_only_fields = ['author', 'likes_count']
    
    def get_is_liked(self, obj):
        request = self.context.get('request')
        if request and request.user.is_authenticated:
            return Like.objects.filter(user=request.user, comment=obj).exists()
        return False
    
    def get_replies(self, obj):
        replies = obj.replies.filter(is_approved=True).order_by('created_at')
        return CommentSerializer(replies, many=True, context=self.context).data


class LikeSerializer(serializers.ModelSerializer):
    class Meta:
        model = Like
        fields = ['id', 'user', 'like_type', 'post', 'comment', 'created_at']
        read_only_fields = ['user']

