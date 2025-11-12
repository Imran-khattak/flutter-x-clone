import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:x_clone/data/repositories/base_api.dart';
import 'package:x_clone/data/services/api_response.dart';

class CommentsApi {
  Future<ApiResponse> getComments(String postId) async {
    try {
      final url = Uri.parse('${BaseApi.baseUrl}/post/getComments/$postId');

      final response = await http.get(url, headers: await BaseApi.authHeaders);

      final data = jsonDecode(response.body);

      return ApiResponse(
        success: response.statusCode == 200,
        message: response.statusCode == 200
            ? 'Comments retrieved successfully'
            : 'Failed to fetch comments',
        data: data,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // create commnets...

  Future<ApiResponse> createComments(String postId, String content) async {
    try {
      final url = Uri.parse('${BaseApi.baseUrl}/post/createComments/$postId');

      final response = await http.post(
        url,
        headers: await BaseApi.authHeaders,
        body: json.encode({'content': content}),
      );

      final data = jsonDecode(response.body);
      debugPrint("create comments data: $data");

      return ApiResponse(
        success: response.statusCode == 201,
        message: data['message'],
        data: data,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // delete commnets...

  Future<ApiResponse> deleteComments(String commentId) async {
    try {
      final url = Uri.parse(
        '${BaseApi.baseUrl}/post/deleteComments/$commentId',
      );

      final response = await http.delete(
        url,
        headers: await BaseApi.authHeaders,
      );

      final data = jsonDecode(response.body);
      debugPrint("create comments data: $data");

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
