import 'package:intl/intl.dart';

String formatDateTime(String isoString) {
  if (isoString.isEmpty) return '';
  try {
    final dt = DateTime.parse(isoString);
    return DateFormat('yyyy-MM-dd HH:mm').format(dt);
  } catch (_) {
    return isoString;
  }
}

String formatRelativeTime(String isoString) {
  if (isoString.isEmpty) return '';
  try {
    final dt = DateTime.parse(isoString);
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inSeconds < 60) return '刚刚';
    if (diff.inMinutes < 60) return '${diff.inMinutes}分钟前';
    if (diff.inHours < 24) return '${diff.inHours}小时前';
    if (diff.inDays < 7) return '${diff.inDays}天前';
    return DateFormat('MM-dd HH:mm').format(dt);
  } catch (_) {
    return isoString;
  }
}

String truncate(String text, int maxLength) {
  if (text.length <= maxLength) return text;
  return '${text.substring(0, maxLength)}...';
}
