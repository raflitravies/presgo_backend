
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../navigation/app_navigator.dart';
import '../../screens/login_screen.dart';
class ApiClient {
  static final ApiClient _instance = ApiClient._internal();

  factory ApiClient() => _instance;

  ApiClient._internal();

  bool _handlingExpiry = false;

  Future<void> _onSessionExpired() async {
    if (_handlingExpiry) return;

    _handlingExpiry = true;

    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.remove(AppConstants.tokenKey);
      await prefs.remove(AppConstants.refreshTokenKey);
      await prefs.remove(AppConstants.userKey);

      appNavigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
            (_) => false,
      );
    } finally {
      _handlingExpiry = false;
    }
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.tokenKey);
  }

  Map<String, String> _headers({
    bool withAuth = true,
    String? token,
  }) {
    final headers = {
      'Content-Type': 'application/json',
    };

    if (withAuth && token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  Future<Map<String, dynamic>> get(String endpoint) async {
    final token = await _getToken();

    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}$endpoint'),
      headers: _headers(token: token),
    );

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> post(
      String endpoint,
      Map<String, dynamic> body, {
        bool withAuth = true,
      }) async {
    final token = withAuth ? await _getToken() : null;

    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}$endpoint'),
      headers: _headers(
        withAuth: withAuth,
        token: token,
      ),
      body: jsonEncode(body),
    );

    return _handleResponse(
      response,
      authed: withAuth,
    );
  }

  Future<Map<String, dynamic>> put(
      String endpoint,
      Map<String, dynamic> body,
      ) async {
    final token = await _getToken();

    final response = await http.put(
      Uri.parse('${AppConstants.baseUrl}$endpoint'),
      headers: _headers(token: token),
      body: jsonEncode(body),
    );

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> delete(String endpoint) async {
    final token = await _getToken();

    final response = await http.delete(
      Uri.parse('${AppConstants.baseUrl}$endpoint'),
      headers: _headers(token: token),
    );

    return _handleResponse(response);
  }

  Map<String, dynamic> _handleResponse(
      http.Response response, {
        bool authed = true,
      }) {
    dynamic decodedBody;

    try {
      decodedBody = response.body.isNotEmpty
          ? jsonDecode(response.body)
          : <String, dynamic>{};
    } catch (_) {
      decodedBody = <String, dynamic>{};
    }

    final body = decodedBody is Map<String, dynamic>
        ? decodedBody
        : <String, dynamic>{};

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return body;
    }

    if (response.statusCode == 401 && authed) {
      _onSessionExpired();
    }

    throw ApiException(
      message: body['message']?.toString() ??
          'Something went wrong',
      statusCode: response.statusCode,
    );
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException({
    required this.message,
    required this.statusCode,
  });

  @override
  String toString() => message;
}
