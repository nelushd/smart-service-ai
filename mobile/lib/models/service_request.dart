import 'package:json_annotation/json_annotation.dart';

part 'service_request.g.dart';

@JsonSerializable()
class ServiceRequest {
  final int? id;
  final String title;
  final String description;
  final String summary;
  final String category;
  final String priority;
  final String location;
  final DateTime timestamp;
  final String status;
  final String? assignedTo;
  final String? aiConfidence;

  ServiceRequest({
    this.id,
    required this.title,
    required this.description,
    required this.summary,
    required this.category,
    required this.priority,
    required this.location,
    required this.timestamp,
    required this.status,
    this.assignedTo,
    this.aiConfidence,
  });

  factory ServiceRequest.fromJson(Map<String, dynamic> json) =>
      _$ServiceRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ServiceRequestToJson(this);
}

@JsonSerializable()
class AIAnalyzeResponse {
  final String predictedCategory;
  final String predictedPriority;
  final String confidence;
  final String summary;
  final String suggestedResolution;
  final List<String> actions;

  AIAnalyzeResponse({
    required this.predictedCategory,
    required this.predictedPriority,
    required this.confidence,
    required this.summary,
    required this.suggestedResolution,
    required this.actions,
  });

  factory AIAnalyzeResponse.fromJson(Map<String, dynamic> json) =>
      _$AIAnalyzeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AIAnalyzeResponseToJson(this);
}

@JsonSerializable()
class DashboardData {
  final int totalRequests;
  final Map<String, int> byStatus;
  final Map<String, int> byPriority;
  final int openSlaBreaches;
  final List<Alert> recentAlerts;

  DashboardData({
    required this.totalRequests,
    required this.byStatus,
    required this.byPriority,
    required this.openSlaBreaches,
    required this.recentAlerts,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) =>
      _$DashboardDataFromJson(json);

  Map<String, dynamic> toJson() => _$DashboardDataToJson(this);
}

@JsonSerializable()
class Alert {
  final int id;
  final int? requestId;
  final String type;
  final String message;
  final DateTime timestamp;

  Alert({
    required this.id,
    this.requestId,
    required this.type,
    required this.message,
    required this.timestamp,
  });

  factory Alert.fromJson(Map<String, dynamic> json) => _$AlertFromJson(json);

  Map<String, dynamic> toJson() => _$AlertToJson(this);
}
