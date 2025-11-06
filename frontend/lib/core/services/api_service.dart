import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';
import '../models/user_model.dart';
import '../models/case_model.dart';
import '../models/livestock_model.dart';
import '../models/community_model.dart';
import '../models/marketplace_model.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late final Dio _dio;
  static const _storage = FlutterSecureStorage();

  void initialize() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Add interceptors
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add auth token to requests
          final token = await _storage.read(key: AppConstants.accessTokenKey);
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          // Handle token refresh on 401
          if (error.response?.statusCode == 401) {
            final refreshed = await _refreshToken();
            if (refreshed) {
              // Retry the request
              final options = error.requestOptions;
              final token = await _storage.read(key: AppConstants.accessTokenKey);
              options.headers['Authorization'] = 'Bearer $token';
              
              try {
                final response = await _dio.fetch(options);
                handler.resolve(response);
                return;
              } catch (e) {
                // If retry fails, continue with original error
              }
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  // Authentication Methods
  Future<AuthResponse> login(String phoneNumber, String password) async {
    try {
      final response = await _dio.post(
        '/auth/login/',
        data: {
          'phone_number': phoneNumber,
          'password': password,
        },
      );

      final authResponse = AuthResponse.fromJson(response.data);
      
      // Store tokens securely
      await _storage.write(key: AppConstants.accessTokenKey, value: authResponse.accessToken);
      await _storage.write(key: AppConstants.refreshTokenKey, value: authResponse.refreshToken);
      await _storage.write(key: AppConstants.userDataKey, value: jsonEncode(authResponse.user.toMap()));

      return authResponse;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<RegisterResponse> register({
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String email,
    required String password,
    String? role,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/register/',
        data: {
          'first_name': firstName,
          'last_name': lastName,
          'phone_number': phoneNumber,
          'email': email,
          'password': password,
          'role': role ?? 'farmer',
        },
      );

      return RegisterResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<OtpResponse> verifyOTP(String phoneNumber, String otpCode) async {
    try {
      final response = await _dio.post(
        '/auth/verify-otp/',
        data: {
          'phone_number': phoneNumber,
          'otp_code': otpCode,
        },
      );

      return OtpResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await _storage.read(key: AppConstants.refreshTokenKey);
      if (refreshToken == null) return false;

      final response = await _dio.post(
        '/auth/refresh/',
        data: {'refresh': refreshToken},
      );

      final newAccessToken = response.data['access'];
      await _storage.write(key: AppConstants.accessTokenKey, value: newAccessToken);
      return true;
    } catch (e) {
      // Clear invalid tokens
      await _storage.delete(key: AppConstants.accessTokenKey);
      await _storage.delete(key: AppConstants.refreshTokenKey);
      return false;
    }
  }

  // Livestock Methods
  Future<List<Livestock>> getLivestock({int page = 1}) async {
    try {
      final response = await _dio.get(
        '/livestock/',
        queryParameters: {'page': page},
      );
      final results = response.data['results'] ?? response.data;
      if (results is List) {
        return results.map((item) => Livestock.fromMap(item)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Livestock> createLivestock(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/livestock/', data: data);
      return Livestock.fromMap(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Livestock> getLivestockById(int id) async {
    try {
      final response = await _dio.get('/livestock/$id/');
      return Livestock.fromMap(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Livestock> updateLivestock(int id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('/livestock/$id/', data: data);
      return Livestock.fromMap(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> deleteLivestock(int id) async {
    try {
      await _dio.delete('/livestock/$id/');
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<LivestockType>> getLivestockTypes() async {
    try {
      final response = await _dio.get('/livestock/types/');
      final results = response.data['results'] ?? response.data;
      if (results is List) {
        return results.map((item) => LivestockType.fromMap(item)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<Breed>> getBreeds({int? livestockTypeId}) async {
    try {
      final response = await _dio.get(
        '/livestock/breeds/',
        queryParameters: livestockTypeId != null ? {'livestock_type': livestockTypeId} : null,
      );
      final results = response.data['results'] ?? response.data;
      if (results is List) {
        return results.map((item) => Breed.fromMap(item)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  // Cases Methods
  Future<List<CaseReport>> getCases({int page = 1}) async {
    try {
      final response = await _dio.get(
        '/cases/reports/',
        queryParameters: {'page': page},
      );
      final results = response.data['results'] ?? response.data;
      if (results is List) {
        return results.map((item) => CaseReport.fromMap(item)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<CaseReport> createCase(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/cases/reports/', data: data);
      return CaseReport.fromMap(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<CaseReport> getCaseById(int id) async {
    try {
      final response = await _dio.get('/cases/reports/$id/');
      return CaseReport.fromMap(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<CaseReport> updateCase(int id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('/cases/reports/$id/', data: data);
      return CaseReport.fromMap(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  // Notifications Methods
  Future<List<dynamic>> getNotifications({int page = 1}) async {
    try {
      final response = await _dio.get(
        '/notifications/',
        queryParameters: {'page': page},
      );
      return response.data['results'] ?? [];
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  // Profile Methods
  Future<User> getUserProfile() async {
    try {
      final response = await _dio.get('/users/profile/');
      return User.fromMap(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: AppConstants.accessTokenKey);
    await _storage.delete(key: AppConstants.refreshTokenKey);
    await _storage.delete(key: AppConstants.userDataKey);
  }

  // Dashboard Methods
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final response = await _dio.get('/dashboard/stats/');
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  // Weather Methods
  Future<Map<String, dynamic>> getWeather({String? location}) async {
    try {
      final response = await _dio.get(
        '/weather/',
        queryParameters: location != null ? {'location': location} : null,
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  // Community Methods
  Future<List<Post>> getPosts({String? type, String? search, int? author, int page = 1}) async {
    try {
      final queryParams = <String, dynamic>{'page': page};
      if (type != null) queryParams['type'] = type;
      if (search != null) queryParams['search'] = search;
      if (author != null) queryParams['author'] = author;

      final response = await _dio.get(
        '/community/posts/',
        queryParameters: queryParams,
      );
      final results = response.data['results'] ?? response.data;
      return (results as List).map((p) => Post.fromMap(p)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Post> createPost(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/community/posts/', data: data);
      return Post.fromMap(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Post> getPost(int id) async {
    try {
      final response = await _dio.get('/community/posts/$id/');
      return Post.fromMap(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> likePost(int postId) async {
    try {
      final response = await _dio.post('/community/posts/$postId/like/');
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<Comment>> getComments(int postId) async {
    try {
      final response = await _dio.get(
        '/community/comments/',
        queryParameters: {'post': postId},
      );
      final results = response.data['results'] ?? response.data;
      return (results as List).map((c) => Comment.fromMap(c)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Comment> createComment(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/community/comments/', data: data);
      return Comment.fromMap(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> likeComment(int commentId) async {
    try {
      final response = await _dio.post('/community/comments/$commentId/like/');
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  // Marketplace Methods
  Future<List<ProductCategory>> getProductCategories() async {
    try {
      final response = await _dio.get('/marketplace/categories/');
      final results = response.data['results'] ?? response.data;
      return (results as List).map((c) => ProductCategory.fromMap(c)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<Product>> getProducts({
    String? status,
    int? category,
    String? search,
    int? seller,
    String? district,
    double? minPrice,
    double? maxPrice,
    int page = 1,
  }) async {
    try {
      final queryParams = <String, dynamic>{'page': page};
      if (status != null) queryParams['status'] = status;
      if (category != null) queryParams['category'] = category;
      if (search != null) queryParams['search'] = search;
      if (seller != null) queryParams['seller'] = seller;
      if (district != null) queryParams['district'] = district;
      if (minPrice != null) queryParams['min_price'] = minPrice;
      if (maxPrice != null) queryParams['max_price'] = maxPrice;

      final response = await _dio.get(
        '/marketplace/products/',
        queryParameters: queryParams,
      );
      final results = response.data['results'] ?? response.data;
      return (results as List).map((p) => Product.fromMap(p)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Product> createProduct(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/marketplace/products/', data: data);
      return Product.fromMap(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Product> getProduct(int id) async {
    try {
      final response = await _dio.get('/marketplace/products/$id/');
      return Product.fromMap(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Map<String, dynamic>> viewProduct(int productId) async {
    try {
      final response = await _dio.post('/marketplace/products/$productId/view/');
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}

// Response Models
class AuthResponse {
  final String accessToken;
  final String refreshToken;
  final User user;

  AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['access'],
      refreshToken: json['refresh'],
      user: User.fromMap(json['user']),
    );
  }
}

class RegisterResponse {
  final String message;
  final String userId;

  RegisterResponse({
    required this.message,
    required this.userId,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
      message: json['message'],
      userId: json['user_id'].toString(),
    );
  }
}

class OtpResponse {
  final String message;

  OtpResponse({required this.message});

  factory OtpResponse.fromJson(Map<String, dynamic> json) {
    return OtpResponse(message: json['message']);
  }
}

// Exception Handling
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, [this.statusCode]);

  factory ApiException.fromDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException('Connection timeout. Please check your internet connection.');
      
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        
        if (data is Map<String, dynamic>) {
          final errorMessage = data['error'] ?? data['detail'] ?? 'Unknown error occurred';
          return ApiException(errorMessage, statusCode);
        }
        
        return ApiException('Server error occurred', statusCode);
      
      case DioExceptionType.cancel:
        return ApiException('Request was cancelled');
      
      case DioExceptionType.connectionError:
        return ApiException('Connection error. Please check your internet connection.');
      
      default:
        return ApiException('An unexpected error occurred');
    }
  }

  @override
  String toString() => message;
}
