import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final double fontSize;

  const StatusBadge({super.key, required this.status, this.fontSize = 12});

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (status) {
      'active' || 'success' || 'enabled' || 'approved' => (
          AppTheme.successColor,
          _label
        ),
      'pending' || 'pending_review' || 'candidate' || 'needs_confirmation' => (
          AppTheme.warningColor,
          _label
        ),
      'error' || 'failed' || 'rejected' || 'disabled' || 'archived' => (
          AppTheme.errorColor,
          _label
        ),
      'medium' => (AppTheme.secondaryColor, _label),
      'high' => (AppTheme.warningColor, _label),
      'critical' => (AppTheme.errorColor, _label),
      _ => (AppTheme.textSecondary, status),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 0.5),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  String get _label {
    final labels = {
      'active': '活跃',
      'success': '成功',
      'enabled': '启用',
      'approved': '已批准',
      'pending': '待处理',
      'pending_review': '待审核',
      'candidate': '候选',
      'needs_confirmation': '需确认',
      'error': '错误',
      'failed': '失败',
      'rejected': '已拒绝',
      'disabled': '禁用',
      'archived': '已归档',
      'medium': '中风险',
      'high': '高风险',
      'critical': '严重',
    };
    return labels[status] ?? status;
  }
}
