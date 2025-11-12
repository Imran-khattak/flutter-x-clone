import 'package:intl/intl.dart';

/// Formats timestamp to relative time format
/// - Less than 1 minute: "10s"
/// - Less than 1 hour: "2m"
/// - Less than 24 hours: "3h"
/// - Less than 7 days: "1d"
/// - Same year: "03 Jul"
/// - Previous year: "02 Jul 24"
String formatTimeAgoDetailed(dynamic timestamp) {
  try {
    DateTime dateTime;

    if (timestamp is DateTime) {
      dateTime = timestamp;
    } else if (timestamp is String) {
      dateTime = DateTime.parse(timestamp).toLocal();
    } else {
      return '';
    }

    final DateTime now = DateTime.now();
    final Duration difference = now.difference(dateTime);

    // // 🔍 DEBUG: Print everything
    // print('==================');
    // print('Raw timestamp: $timestamp');
    // print('Parsed dateTime: $dateTime');
    // print('Current now: $now');
    // print('Difference: ${difference.inSeconds}s (${difference.inHours}h)');
    // print('==================');

    if (difference.inSeconds < 60) {
      return '${difference.inSeconds}s';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d';
    } else if (dateTime.year == now.year) {
      return DateFormat('dd MMM').format(dateTime);
    } else {
      return DateFormat('dd MMM yy').format(dateTime);
    }
  } catch (e) {
    print('Error parsing timestamp: $e');
    return '';
  }
}

String formatDateTime(dynamic dateTime) {
  // Convert to DateTime if it's a Timestamp (from Firestore)
  DateTime dt = dateTime is DateTime ? dateTime : dateTime.toDate();

  final DateFormat formatterHrs = DateFormat('HH:mm');
  final DateFormat formatterDate = DateFormat("dd MMM yy");

  return "${formatterHrs.format(dt)} · ${formatterDate.format(dt)}";
}
