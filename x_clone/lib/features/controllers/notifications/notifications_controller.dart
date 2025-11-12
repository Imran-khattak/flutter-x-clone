import 'package:flutter/cupertino.dart';
import 'package:x_clone/data/repositories/notifications_api.dart';
import 'package:x_clone/features/models/notifications_model.dart';
import 'package:x_clone/utils/snackbars/custom_snackbar.dart';

class NotificationsController with ChangeNotifier {
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String _errorMessage = '';
  bool get isLoading => _isLoading;

  List<NotificationModel> get notifications => _notifications;

  String get errorMessage => _errorMessage;

  Future<void> getAllNotifications(BuildContext context) async {
    try {
      _isLoading = true;
      notifyListeners();

      final notApi = NotificationsApi();

      final response = await notApi.getNotifications();
      debugPrint("all notificatons response : ${response.success}");
      debugPrint("all notificatons response data : ${response.data}");

      if (response.success && response.data != null) {
        final notificationData = response.data['notification'];

        if (notificationData is List) {
          _notifications = notificationData
              .map((post) => NotificationModel.fromJson(post))
              .toList();

          debugPrint(
            "📱 user side Loaded ${_notifications.length} all notifications",
          );
          debugPrint("all notifications list: ${_notifications.length}");

          debugPrint("all notification fetched successfully");
          _isLoading = false;
          _errorMessage = '';
          notifyListeners();
        } else {
          debugPrint("Error while getting all notification in response");
          _isLoading = false;
          _errorMessage = 'Error while getting all notifications in response';
          notifyListeners();
        }
      } else {
        _isLoading = false;
        debugPrint("all notifications error: ${response.message}");
        _errorMessage = response.message;
        notifyListeners();
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'An error occurred: ${e.toString()}';
      notifyListeners();

      TLoaders.errorSnackBar(
        context: context,
        title: "Oh Snap!",
        message: _errorMessage,
      );

      debugPrint("Getting all notifications error: $e");
    }
  }

  Future<void> deleteNotifications(BuildContext context, String notId) async {
    try {
      notifyListeners();
      final notApi = NotificationsApi();

      final response = await notApi.deleteNotification(notId);

      if (response.success) {
        debugPrint("notifications deleted success");
        TLoaders.successSnackBar(
          context: context,
          title: "Success",
          message: "Notifications deleted successfully!",
        );

        await getAllNotifications(context);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Failed to delete comment: ${e.toString()}");

      TLoaders.errorSnackBar(
        context: context,
        title: "Failed",
        message: e.toString(),
      );
      notifyListeners();
    }
  }
}
