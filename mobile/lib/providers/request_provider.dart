import 'package:flutter/foundation.dart';
import '../models/service_request.dart';
import '../services/api_service.dart';

class RequestProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<ServiceRequest> _requests = [];
  bool _isLoading = false;
  String? _error;
  AIAnalyzeResponse? _lastAnalysis;

  // Getters
  List<ServiceRequest> get requests => _requests;
  bool get isLoading => _isLoading;
  String? get error => _error;
  AIAnalyzeResponse? get lastAnalysis => _lastAnalysis;

  // Filters
  String? _selectedStatus;
  String? _selectedCategory;
  String? _selectedPriority;

  String? get selectedStatus => _selectedStatus;
  String? get selectedCategory => _selectedCategory;
  String? get selectedPriority => _selectedPriority;

  Future<void> fetchRequests({
    String? status,
    String? category,
    String? priority,
  }) async {
    _isLoading = true;
    _error = null;
    _selectedStatus = status;
    _selectedCategory = category;
    _selectedPriority = priority;
    notifyListeners();

    try {
      _requests = await _apiService.getRequests(
        status: status,
        category: category,
        priority: priority,
      );
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ServiceRequest?> createRequest({
    required String title,
    required String description,
    required String category,
    required String priority,
    required String location,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final request = await _apiService.createRequest(
        title: title,
        description: description,
        category: category,
        priority: priority,
        location: location,
      );
      _requests.insert(0, request);
      return request;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateStatus(int requestId, String status) async {
    try {
      final updated = await _apiService.updateStatus(requestId, status);
      final index = _requests.indexWhere((r) => r.id == requestId);
      if (index >= 0) {
        _requests[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<bool> assignRequest(int requestId, String assignedTo) async {
    try {
      final updated = await _apiService.assignRequest(requestId, assignedTo);
      final index = _requests.indexWhere((r) => r.id == requestId);
      if (index >= 0) {
        _requests[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<AIAnalyzeResponse?> analyzeRequest({
    required String title,
    required String description,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _lastAnalysis = await _apiService.analyzeRequest(
        title: title,
        description: description,
      );
      return _lastAnalysis;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> chatToRequest(String message) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _apiService.chatToRequest(message);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
