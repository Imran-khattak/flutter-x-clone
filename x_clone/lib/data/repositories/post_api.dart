import 'dart:convert';
import 'dart:io';

import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:x_clone/data/repositories/base_api.dart';
import 'package:x_clone/data/services/api_response.dart';
import 'package:x_clone/features/models/post_model.dart';
import 'package:x_clone/features/models/user_model.dart';

class PostApi {
  Future<void> createPost({
    required BuildContext context,
    required String content,
    required List<File> images,
  }) async {
    final cloudinary = CloudinaryPublic("dlyajehga", "post_images");
    List<String> imagesUrls = [];
    for (int i = 0; i < images.length; i++) {
      CloudinaryResponse response = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(images[i].path, folder: "post_images"),
      );
      imagesUrls.add(response.secureUrl);
    }
    PostModel post = PostModel(
      user: UserModel.empty(),
      id: '',

      content: content,
      images: imagesUrls,
      likes: [],
      reposts: [],
      comments: [],
      views: 0,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    final url = Uri.parse('${BaseApi.baseUrl}/post/createPost');
    await http.post(
      url,
      headers: await BaseApi.authHeaders,
      body: json.encode(post.toJson()),
    );
  }

  Future<ApiResponse> getuserPost(String username) async {
    try {
      final url = Uri.parse('${BaseApi.baseUrl}/post/getUserPosts/$username');

      final response = await http.get(url, headers: await BaseApi.authHeaders);
      final data = jsonDecode(response.body);

      // Wrap posts in data field for consistency
      return ApiResponse(
        success: data['success'] ?? false,
        message: data['message'] ?? '',
        data: {'posts': data['posts']}, // <-- Wrap it here
      );
    } catch (e) {
      debugPrint("get my post  API error: $e");
      return ApiResponse(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // get All post for home screen....

  Future<ApiResponse> getAllPosts() async {
    try {
      final url = Uri.parse('${BaseApi.baseUrl}/post/getPosts');

      final response = await http.get(url, headers: await BaseApi.authHeaders);
      final data = jsonDecode(response.body);

      // Wrap posts in data field for consistency
      return ApiResponse(
        success: data['success'] ?? false,
        message: data['message'] ?? '',
        data: {'posts': data['posts']}, // <-- Wrap it here
      );
    } catch (e) {
      debugPrint("get all post  API error: $e");
      return ApiResponse(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // like and disliked  post ....

  Future<ApiResponse> likeandUnlikepost(String postId) async {
    try {
      final url = Uri.parse('${BaseApi.baseUrl}/post/likePost/$postId');

      final response = await http.post(url, headers: await BaseApi.authHeaders);
      final data = jsonDecode(response.body);

      // Wrap posts in data field for consistency
      return ApiResponse(
        success: data['success'] ?? false,
        message: data['message'] ?? '',
      );
    } catch (e) {
      debugPrint("like and unliked post  API error: $e");
      return ApiResponse(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // delete post...

  Future<ApiResponse> deletePost(String postId) async {
    try {
      final url = Uri.parse('${BaseApi.baseUrl}/post/deletePost/$postId');
      debugPrint("delete post url: $url");
      final response = await http.delete(
        url,
        headers: await BaseApi.authHeaders,
      );
      final data = jsonDecode(response.body);

      debugPrint("delete post api data: $data");

      // Wrap posts in data field for consistency
      return ApiResponse(
        success: data['success'] ?? false,
        message: data['message'] ?? '',
      );
    } catch (e) {
      debugPrint("delete post  API error: $e");
      return ApiResponse(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }
}
