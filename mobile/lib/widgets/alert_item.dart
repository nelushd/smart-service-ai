import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/service_request.dart';

class AlertItem extends StatelessWidget {
  final Alert alert;

  const AlertItem({Key? key, required this.alert}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: _getAlertColor(alert.type).withOpacity(0.1),
        border: Border(
          left: BorderSide(color: _getAlertColor(alert.type), width: 4),
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _getAlertIcon(alert.type),
                color: _getAlertColor(alert.type),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  alert.type,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _getAlertColor(alert.type),
                  ),
                ),
              ),
              Text(
                DateFormat('HH:mm').format(alert.timestamp),
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            alert.message,
            style: const TextStyle(fontSize: 13),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Color _getAlertColor(String type) {
    switch (type) {
      case 'CRITICAL_REQUEST':
        return Colors.red;
      case 'SLA_BREACH':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  IconData _getAlertIcon(String type) {
    switch (type) {
      case 'CRITICAL_REQUEST':
        return Icons.warning;
      case 'SLA_BREACH':
        return Icons.schedule;
      default:
        return Icons.info;
    }
  }
}
