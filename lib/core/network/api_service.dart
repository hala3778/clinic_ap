import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String? Function()? getToken;

  ApiService({this.getToken});

  Map<String, String> _headers({bool withAuth = false}) {
    final headers = {'Content-Type': 'application/json'};
    if (withAuth) {
      final token = getToken?.call();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<dynamic> get(String url, {bool withAuth = false}) async {
    final response = await http.get(Uri.parse(url), headers: _headers(withAuth: withAuth));
    return _handleResponse(response);
  }

  Future<dynamic> post(String url, Map<String, dynamic> body, {bool withAuth = false}) async {
    final response = await http.post(
      Uri.parse(url),
      headers: _headers(withAuth: withAuth),
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  Future<dynamic> put(String url, Map<String, dynamic> body, {bool withAuth = false}) async {
    final response = await http.put(
      Uri.parse(url),
      headers: _headers(withAuth: withAuth),
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  dynamic _handleResponse(http.Response response) {
    final decoded = response.body.isNotEmpty ? jsonDecode(response.body) : null;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final message = decoded is Map<String, dynamic> && decoded['message'] != null
        ? decoded['message']
        : 'Request failed with status ${response.statusCode}';
    throw ApiException(message, statusCode: response.statusCode);
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, {required this.statusCode});

  @override
  String toString() => 'ApiException($statusCode): $message';
}
