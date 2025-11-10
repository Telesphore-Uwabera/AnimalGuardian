import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';
import '../models/case_model.dart';
import '../models/livestock_model.dart';
import '../models/user_model.dart';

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
      final results = response.data['results'] ?? [];
      return List<Livestock>.from(
        (results as List).map((item) => Livestock.fromMap(item as Map<String, dynamic>)),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Livestock> createLivestock(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/livestock/', data: data);
      return Livestock.fromMap(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<LivestockType>> getLivestockTypes() async {
    try {
      final response = await _dio.get('/livestock/types/');
      final results = response.data as List<dynamic>;
      return List<LivestockType>.from(
        results.map((item) => LivestockType.fromMap(item as Map<String, dynamic>)),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<Breed>> getBreeds({int? livestockTypeId}) async {
    try {
      final response = await _dio.get(
        '/livestock/breeds/',
        queryParameters: {
          if (livestockTypeId != null) 'livestock_type': livestockTypeId,
        },
      );
      final results = response.data as List<dynamic>;
      return List<Breed>.from(
        results.map((item) => Breed.fromMap(item as Map<String, dynamic>)),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Livestock> getLivestockById(int id) async {
    try {
      final response = await _dio.get('/livestock/$id/');
      return Livestock.fromMap(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<Livestock> updateLivestock(int id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('/livestock/$id/', data: data);
      return Livestock.fromMap(response.data as Map<String, dynamic>);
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

  // Cases Methods
  Future<List<CaseReport>> getCases({int page = 1}) async {
    try {
      final response = await _dio.get(
        '/cases/reports/',
        queryParameters: {'page': page},
      );
      final results = response.data['results'] ?? [];
      return List<CaseReport>.from(
        (results as List).map((item) => CaseReport.fromMap(item as Map<String, dynamic>)),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<CaseReport> createCase(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/cases/reports/', data: data);
      return CaseReport.fromMap(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<CaseReport> getCaseById(int id) async {
    try {
      final response = await _dio.get('/cases/reports/$id/');
      return CaseReport.fromMap(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<CaseReport> updateCase(int id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('/cases/reports/$id/', data: data);
      return CaseReport.fromMap(response.data as Map<String, dynamic>);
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
