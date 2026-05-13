import 'package:flutter/material.dart';
import '../models/alert_model.dart';
import '../theme/app_theme.dart';

class AlertCard extends StatelessWidget {
  final Alert alert;
  final VoidCallback? onTap;

  const AlertCard({
    super.key,
    required this.alert,
    this.onTap,
  });

  Color get statusColor {
    switch (alert.status) {
      case AlertStatus.confirmed:
        return AppTheme.successColor;
      case AlertStatus.falseAlarm:
        return AppTheme.warningColor;
      case AlertStatus.pending:
        return Colors.green[600]!; // Green for unconfirmed alerts
    }
  }

  bool get _isHighlighted {
    // Only highlight unconfirmed (pending) alerts with colored background
    return alert.status == AlertStatus.pending;
  }

  @override
  Widget build(BuildContext context) {
    final isHighlighted = _isHighlighted;
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: isHighlighted ? AppTheme.primaryColor : AppTheme.cardBackground,
      elevation: isHighlighted ? 4 : 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isHighlighted 
                      ? Colors.white.withValues(alpha: 0.2)
                      : statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  alert.typeIcon,
                  color: isHighlighted ? Colors.white : statusColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert.typeLabel,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: isHighlighted ? Colors.white : AppTheme.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      alert.location,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isHighlighted 
                            ? Colors.white.withValues(alpha: 0.9)
                            : AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatTime(alert.timestamp),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isHighlighted 
                            ? Colors.white.withValues(alpha: 0.8)
                            : AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isHighlighted)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    alert.statusLabel,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right,
                color: isHighlighted ? Colors.white : AppTheme.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes} minutes ago';
      }
      return '${difference.inHours} hours ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    }
    return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
  }
}

