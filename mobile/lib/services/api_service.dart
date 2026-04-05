import 'package:dio/dio.dart';
import '../models/service_request.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  late Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );
  }

  // Create a new service request
  Future<ServiceRequest> createRequest({
    required String title,
    required String description,
    required String category,
    required String priority,
    required String location,
  }) async {
    try {
      final response = await _dio.post(
        '/requests',
        data: {
          'title': title,
          'description': description,
          'category': category,
          'priority': priority,
          'location': location,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      return ServiceRequest.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Get all requests with optional filters
  Future<List<ServiceRequest>> getRequests({
    String? status,
    String? category,
    String? priority,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (status != null) queryParams['status'] = status;
      if (category != null) queryParams['category'] = category;
      if (priority != null) queryParams['priority'] = priority;

      final response = await _dio.get(
        '/requests',
        queryParameters: queryParams,
      );

      final List<dynamic> data = response.data;
      return data.map((json) => ServiceRequest.fromJson(json)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Update request status
  Future<ServiceRequest> updateStatus(int requestId, String status) async {
    try {
      final response = await _dio.put(
        '/requests/$requestId/status',
        data: {'status': status},
      );
      return ServiceRequest.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Assign request to someone
  Future<ServiceRequest> assignRequest(int requestId, String assignedTo) async {
    try {
      final response = await _dio.put(
        '/requests/$requestId/assign',
        data: {'assigned_to': assignedTo},
      );
      return ServiceRequest.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // AI Analyze request
  Future<AIAnalyzeResponse> analyzeRequest({
    required String title,
    required String description,
    String category = 'AUTO',
    String priority = 'AUTO',
  }) async {
    try {
      final response = await _dio.post(
        '/ai/analyze',
        data: {
          'title': title,
          'description': description,
          'category': category,
          'priority': priority,
        },
      );
      return AIAnalyzeResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // AI Chat conversion
  Future<Map<String, dynamic>> chatToRequest(String message) async {
    try {
      final response = await _dio.post('/ai/chat', data: {'message': message});
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Get dashboard data
  Future<DashboardData> getDashboard() async {
    try {
      final response = await _dio.get('/dashboard');

      // Convert the response to match DashboardData structure
      final data = response.data;
      return DashboardData(
        totalRequests: data['total_requests'] ?? 0,
        byStatus: Map<String, int>.from(data['by_status'] ?? {}),
        byPriority: Map<String, int>.from(data['by_priority'] ?? {}),
        openSlaBreaches: data['open_sla_breaches'] ?? 0,
        recentAlerts: (data['recent_alerts'] as List<dynamic>?)
                ?.map(
                  (alert) => Alert(
                    id: alert['id'],
                    requestId: alert['request_id'],
                    type: alert['type'],
                    message: alert['message'],
                    timestamp: DateTime.parse(alert['timestamp']),
                  ),
                )
                .toList() ??
            [],
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException error) {
    String message = 'An error occurred';

    if (error.type == DioExceptionType.connectionTimeout) {
      message = 'Connection timeout - Check your internet';
    } else if (error.type == DioExceptionType.receiveTimeout) {
      message = 'Request timeout - Server took too long';
    } else if (error.response != null) {
      message = error.response?.data['detail'] ?? 'Server error';
    } else if (error.message != null) {
      message = error.message!;
    }

    return message;
  }
}
