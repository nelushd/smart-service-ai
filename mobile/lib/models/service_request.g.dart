// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ServiceRequest _$ServiceRequestFromJson(Map<String, dynamic> json) =>
    ServiceRequest(
      id: (json['id'] as num?)?.toInt(),
      title: json['title'] as String,
      description: json['description'] as String,
      summary: json['summary'] as String,
      category: json['category'] as String,
      priority: json['priority'] as String,
      location: json['location'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      status: json['status'] as String,
      assignedTo: json['assignedTo'] as String?,
      aiConfidence: json['aiConfidence'] as String?,
    );

Map<String, dynamic> _$ServiceRequestToJson(ServiceRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'summary': instance.summary,
      'category': instance.category,
      'priority': instance.priority,
      'location': instance.location,
      'timestamp': instance.timestamp.toIso8601String(),
      'status': instance.status,
      'assignedTo': instance.assignedTo,
      'aiConfidence': instance.aiConfidence,
    };

AIAnalyzeResponse _$AIAnalyzeResponseFromJson(Map<String, dynamic> json) =>
    AIAnalyzeResponse(
      predictedCategory: json['predictedCategory'] as String,
      predictedPriority: json['predictedPriority'] as String,
      confidence: json['confidence'] as String,
      summary: json['summary'] as String,
      suggestedResolution: json['suggestedResolution'] as String,
      actions:
          (json['actions'] as List<dynamic>).map((e) => e as String).toList(),
    );

Map<String, dynamic> _$AIAnalyzeResponseToJson(AIAnalyzeResponse instance) =>
    <String, dynamic>{
      'predictedCategory': instance.predictedCategory,
      'predictedPriority': instance.predictedPriority,
      'confidence': instance.confidence,
      'summary': instance.summary,
      'suggestedResolution': instance.suggestedResolution,
      'actions': instance.actions,
    };

DashboardData _$DashboardDataFromJson(Map<String, dynamic> json) =>
    DashboardData(
      totalRequests: (json['totalRequests'] as num).toInt(),
      byStatus: Map<String, int>.from(json['byStatus'] as Map),
      byPriority: Map<String, int>.from(json['byPriority'] as Map),
      openSlaBreaches: (json['openSlaBreaches'] as num).toInt(),
      recentAlerts: (json['recentAlerts'] as List<dynamic>)
          .map((e) => Alert.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$DashboardDataToJson(DashboardData instance) =>
    <String, dynamic>{
      'totalRequests': instance.totalRequests,
      'byStatus': instance.byStatus,
      'byPriority': instance.byPriority,
      'openSlaBreaches': instance.openSlaBreaches,
      'recentAlerts': instance.recentAlerts,
    };

Alert _$AlertFromJson(Map<String, dynamic> json) => Alert(
      id: (json['id'] as num).toInt(),
      requestId: (json['requestId'] as num?)?.toInt(),
      type: json['type'] as String,
      message: json['message'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );

Map<String, dynamic> _$AlertToJson(Alert instance) => <String, dynamic>{
      'id': instance.id,
      'requestId': instance.requestId,
      'type': instance.type,
      'message': instance.message,
      'timestamp': instance.timestamp.toIso8601String(),
    };
