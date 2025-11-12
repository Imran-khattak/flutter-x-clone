// lib/data/services/user_api_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:x_clone/data/services/api_response.dart';
import 'package:x_clone/data/repositories/base_api.dart';
import 'package:x_clone/features/models/user_model.dart';

class UserApiService {
  // Sign Up API Call
  Future<ApiResponse> signUp(UserModel user) async {
    try {
      final encoded = json.encode(user.toJson());
      final url = Uri.parse('${BaseApi.baseUrl}/user/register');

      final response = await http.post(
        url,
        headers: BaseApi.headers,
        body: encoded,
      );

      final data = jsonDecode(response.body);
      print("signup data in api : $data");

      if (response.statusCode == 201) {
        return ApiResponse.fromJson(data);
      } else {
        return ApiResponse(
          success: false,
          message: data['message'] ?? 'Sign up failed',
        );
      }
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // getting all usernames API Call
  Future<ApiResponse> getAllusernames() async {
    try {
      final url = Uri.parse('${BaseApi.baseUrl}/user/getusernames');

      final response = await http.get(url, headers: await BaseApi.authHeaders);

      debugPrint("getusernames response: ${response.body}");

      return ApiResponse.fromJson(jsonDecode(response.body));
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Set Up username API Call
  Future<ApiResponse> setUpuserName(String username) async {
    try {
      final encoded = json.encode({'username': username});
      final url = Uri.parse('${BaseApi.baseUrl}/user/setusername');

      final response = await http.post(
        url,
        headers: await BaseApi.authHeaders,
        body: encoded,
      );

      debugPrint("setusername response: ${response.body}");

      return ApiResponse.fromJson(jsonDecode(response.body));
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Login API Call
  Future<ApiResponse> login(UserModel user) async {
    try {
      final encoded = json.encode(user.toJson());
      final url = Uri.parse('${BaseApi.baseUrl}/user/login');

      final response = await http.post(
        url,
        headers: BaseApi.headers,
        body: encoded,
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse.fromJson(data);
      } else {
        return ApiResponse(
          success: false,
          message: data['message'] ?? 'Login failed',
        );
      }
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Login API Call
  Future<ApiResponse> checkAuth() async {
    try {
      final url = Uri.parse('${BaseApi.baseUrl}/user/authCheck');

      final response = await http.get(url, headers: await BaseApi.authHeaders);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse.fromJson(data);
      } else {
        return ApiResponse(
          success: false,
          message: data['message'] ?? 'AuthCheck failed',
        );
      }
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // get User API Call
  Future<ApiResponse> getUserProfile(String userId) async {
    try {
      final url = Uri.parse('${BaseApi.baseUrl}/user/getUser/$userId');

      final response = await http.get(url, headers: await BaseApi.authHeaders);

      final data = jsonDecode(response.body);

      return ApiResponse(
        success: response.statusCode == 200,
        message: response.statusCode == 200
            ? 'User profile retrieved successfully'
            : 'Failed to fetch user profile',
        data: data,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // get All User API Call
  Future<ApiResponse> getAllUserProfile() async {
    try {
      final url = Uri.parse('${BaseApi.baseUrl}/user/getAllUser');

      final response = await http.get(url, headers: await BaseApi.authHeaders);

      final data = jsonDecode(response.body);

      return ApiResponse(
        success: response.statusCode == 200,
        message: response.statusCode == 200
            ? 'All user profile retrieved successfully'
            : 'Failed to fetch all user profile',
        data: data,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Update User Profile API Call
  Future<ApiResponse> updateUserProfile({
    required BuildContext context,
    File? profileImage,
    File? bannerImage,
    required String location,
    required String name,
    required String profileBio,
    required String website,
  }) async {
    try {
      final cloudinary = CloudinaryPublic("dlyajehga", "profile_images");

      String? profilePic;
      String? bannerPic;

      // Upload profile image only if provided
      if (profileImage != null) {
        debugPrint("Uploading profile image...");
        final profileResponse = await cloudinary.uploadFile(
          CloudinaryFile.fromFile(profileImage.path, folder: "images"),
        );
        profilePic = profileResponse.secureUrl;
        debugPrint("Profile image uploaded: $profilePic");
      }

      // Upload banner image only if provided
      if (bannerImage != null) {
        debugPrint("Uploading banner image...");
        final bannerResponse = await cloudinary.uploadFile(
          CloudinaryFile.fromFile(bannerImage.path, folder: "images"),
        );
        bannerPic = bannerResponse.secureUrl;
        debugPrint("Banner image uploaded: $bannerPic");
      }

      // Create update payload - only include non-empty fields
      final Map<String, dynamic> updateData = {};

      if (name.isNotEmpty) updateData['name'] = name;
      if (profileBio.isNotEmpty) updateData['profileBio'] = profileBio;
      if (location.isNotEmpty) updateData['location'] = location;
      if (website.isNotEmpty) updateData['website'] = website;
      if (profilePic != null) updateData['profilePic'] = profilePic;
      if (bannerPic != null) updateData['bannerPic'] = bannerPic;

      debugPrint("Sending update data: $updateData");

      final response = await http.post(
        Uri.parse('${BaseApi.baseUrl}/user/updateProfile'),
        headers: await BaseApi.authHeaders,
        body: json.encode(updateData),
      );

      debugPrint("Update response: ${response.body}");

      return ApiResponse.fromJson(jsonDecode(response.body));
    } catch (e) {
      debugPrint("Update profile API error: $e");
      return ApiResponse(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // follow and unfollow User API Call
  Future<ApiResponse> followandUnfollowUser(String userId) async {
    try {
      final url = Uri.parse('${BaseApi.baseUrl}/user/follow/$userId');

      final response = await http.post(url, headers: await BaseApi.authHeaders);

      final data = jsonDecode(response.body);

      return ApiResponse(
        success: response.statusCode == 200,
        message: response.statusCode == 200
            ? 'User followed or unfollowed successfully'
            : 'Failed to follow or unfollow user',
        data: data,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }
}
