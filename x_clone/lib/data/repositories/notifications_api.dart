import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:x_clone/data/repositories/base_api.dart';
import 'package:x_clone/data/services/api_response.dart';

class NotificationsApi {
  Future<ApiResponse> getNotifications() async {
    try {
      final url = Uri.parse('${BaseApi.baseUrl}/user/getNotifications');

      final response = await http.get(url, headers: await BaseApi.authHeaders);

      final data = jsonDecode(response.body);

      print("in notification api data :$data");

      return ApiResponse(
        success: data['success'] ?? false,
        message: data['message'] ?? '',
        data: {'notification': data['notification']}, // <-- Wrap it here
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // delete Notification...

  Future<ApiResponse> deleteNotification(String notificationId) async {
    try {
      final url = Uri.parse(
        '${BaseApi.baseUrl}/user/deleteNotifications/$notificationId',
      );

      final response = await http.delete(
        url,
        headers: await BaseApi.authHeaders,
      );

      final data = jsonDecode(response.body);

      return ApiResponse(
        success: response.statusCode == 200,
        message: data['message'],
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }
}
