import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'api_endpoints.dart';
import 'failure.dart';
import 'network_info.dart';
import 'result.dart';

abstract class ApiService {
  Future<Result<Map<String, dynamic>>> get(
    String endpoint, {
    Map<String, String>? queryParams,
  });
  Future<Result<Map<String, dynamic>>> post(
    String endpoint, {
    Map<String, dynamic>? data,
  });
  Future<Result<Map<String, dynamic>>> put(
    String endpoint, {
    Map<String, dynamic>? data,
  });
  Future<Result<Map<String, dynamic>>> delete(String endpoint);
  Future<Result<Map<String, dynamic>>> postMultipart(
    String endpoint, {
    Map<String, String> fields,
    Map<String, File?> files,
    List<MapEntry<String, File>> fileEntries,
    List<MapEntry<String, String>> stringEntries,
  });
}

class HttpApiService implements ApiService {
  final http.Client client;
  final SharedPreferences sharedPreferences;
  final Duration timeout;

  static const String tokenKey = 'auth_bearer_token';

  HttpApiService({
    http.Client? client,
    required this.sharedPreferences,
    this.timeout = const Duration(seconds: 15),
  }) : client = client ?? http.Client();

  Map<String, String> _buildHeaders() {
    final headers = <String, String>{
      'x-api-key': ApiEndpoints.apiKey,
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    final token = sharedPreferences.getString(tokenKey);
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Uri _buildUri(String endpoint, [Map<String, String>? queryParams]) {
    final base = ApiEndpoints.baseUrl;
    final path = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    final urlString = '$base$path';
    final uri = Uri.parse(urlString);
    if (queryParams != null && queryParams.isNotEmpty) {
      return uri.replace(queryParameters: queryParams);
    }
    return uri;
  }

  Result<Map<String, dynamic>> _handleResponse(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      final bodyMap = decoded is Map<String, dynamic>
          ? decoded
          : <String, dynamic>{'data': decoded};

      String? extractMessage(Map<String, dynamic> map) {
        if (map['message'] is String && (map['message'] as String).trim().isNotEmpty) {
          return (map['message'] as String).trim();
        }
        if (map['error'] is String && (map['error'] as String).trim().isNotEmpty) {
          return (map['error'] as String).trim();
        }
        if (map['errors'] is Map) {
          final errs = map['errors'] as Map;
          final firstVal = errs.values.firstOrNull;
          if (firstVal is List && firstVal.isNotEmpty) {
            return firstVal.first.toString();
          } else if (firstVal != null) {
            return firstVal.toString();
          }
        }
        return null;
      }

      final successVal = bodyMap['success'];
      final statusVal = bodyMap['status'];
      final isExplicitFailure = successVal == false ||
          statusVal == false ||
          statusVal == 'error' ||
          statusVal == 'failed';

      if (isExplicitFailure) {
        final message = extractMessage(bodyMap) ?? 'Request failed.';
        return FailureResult(ValidationFailure(message));
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return Success(bodyMap);
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        final message =
            extractMessage(bodyMap) ?? 'Unauthorized. Please login again.';
        return FailureResult(AuthFailure(message));
      } else if (response.statusCode == 422 || response.statusCode == 400) {
        final message = extractMessage(bodyMap) ?? 'Validation error.';
        return FailureResult(ValidationFailure(message));
      } else {
        final message =
            extractMessage(bodyMap) ?? 'Server error (${response.statusCode})';
        return FailureResult(ServerFailure(message));
      }
    } on FormatException catch (e) {
      return FailureResult(
        ServerFailure('Invalid response format from server: ${e.message}'),
      );
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> get(
    String endpoint, {
    Map<String, String>? queryParams,
  }) async {
    try {
      final uri = _buildUri(endpoint, queryParams);
      final response = await client
          .get(uri, headers: _buildHeaders())
          .timeout(timeout);
      return _handleResponse(response);
    } on SocketException catch (_) {
      NetworkInfo.checkAndShowPopupIfNeeded();
      return const FailureResult(NetworkFailure());
    } on TimeoutException catch (_) {
      NetworkInfo.checkAndShowPopupIfNeeded();
      return const FailureResult(
        NetworkFailure('Request timed out. Please try again.'),
      );
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> post(
    String endpoint, {
    Map<String, dynamic>? data,
  }) async {
    try {
      final uri = _buildUri(endpoint);
      final response = await client
          .post(
            uri,
            headers: _buildHeaders(),
            body: data != null ? jsonEncode(data) : null,
          )
          .timeout(timeout);
      return _handleResponse(response);
    } on SocketException catch (_) {
      NetworkInfo.checkAndShowPopupIfNeeded();
      return const FailureResult(NetworkFailure());
    } on TimeoutException catch (_) {
      NetworkInfo.checkAndShowPopupIfNeeded();
      return const FailureResult(
        NetworkFailure('Request timed out. Please try again.'),
      );
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> put(
    String endpoint, {
    Map<String, dynamic>? data,
  }) async {
    try {
      final uri = _buildUri(endpoint);
      final response = await client
          .put(
            uri,
            headers: _buildHeaders(),
            body: data != null ? jsonEncode(data) : null,
          )
          .timeout(timeout);
      return _handleResponse(response);
    } on SocketException catch (_) {
      NetworkInfo.checkAndShowPopupIfNeeded();
      return const FailureResult(NetworkFailure());
    } on TimeoutException catch (_) {
      NetworkInfo.checkAndShowPopupIfNeeded();
      return const FailureResult(
        NetworkFailure('Request timed out. Please try again.'),
      );
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> delete(String endpoint) async {
    try {
      final uri = _buildUri(endpoint);
      final response = await client
          .delete(uri, headers: _buildHeaders())
          .timeout(timeout);
      return _handleResponse(response);
    } on SocketException catch (_) {
      NetworkInfo.checkAndShowPopupIfNeeded();
      return const FailureResult(NetworkFailure());
    } on TimeoutException catch (_) {
      NetworkInfo.checkAndShowPopupIfNeeded();
      return const FailureResult(
        NetworkFailure('Request timed out. Please try again.'),
      );
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> postMultipart(
    String endpoint, {
    Map<String, String> fields = const {},
    Map<String, File?> files = const {},
    List<MapEntry<String, File>> fileEntries = const [],
    List<MapEntry<String, String>> stringEntries = const [],
  }) async {
    try {
      final uri = _buildUri(endpoint);
      final request = http.MultipartRequest('POST', uri);

      final headers = _buildHeaders();
      headers.remove('Content-Type');
      request.headers.addAll(headers);

      request.fields.addAll(fields);

      for (final entry in stringEntries) {
        request.files.add(
          http.MultipartFile.fromString(
            entry.key,
            entry.value,
          ),
        );
      }

      for (final entry in files.entries) {
        final file = entry.value;
        if (file != null && file.existsSync()) {
          request.files.add(
            await http.MultipartFile.fromPath(
              entry.key,
              file.path,
            ),
          );
        }
      }

      for (final entry in fileEntries) {
        final file = entry.value;
        if (file.existsSync()) {
          request.files.add(
            await http.MultipartFile.fromPath(
              entry.key,
              file.path,
            ),
          );
        }
      }

      final streamedResponse = await client
          .send(request)
          .timeout(const Duration(seconds: 45));
      final response = await http.Response.fromStream(streamedResponse);
      return _handleResponse(response);
    } on SocketException catch (_) {
      NetworkInfo.checkAndShowPopupIfNeeded();
      return const FailureResult(NetworkFailure());
    } on TimeoutException catch (_) {
      NetworkInfo.checkAndShowPopupIfNeeded();
      return const FailureResult(
        NetworkFailure('Upload timed out. Please try again.'),
      );
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }
}
class MockApiService implements ApiService {
  final Duration simulatedDelay;

  MockApiService({this.simulatedDelay = const Duration(milliseconds: 600)});

  @override
  Future<Result<Map<String, dynamic>>> get(
    String endpoint, {
    Map<String, String>? queryParams,
  }) async {
    try {
      await Future.delayed(simulatedDelay);
      return const Success({
        'status': 'success',
        'message': 'Data retrieved successfully',
        'data': {},
      });
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> post(
    String endpoint, {
    Map<String, dynamic>? data,
  }) async {
    try {
      await Future.delayed(simulatedDelay);
      return Success({
        'status': 'success',
        'message': 'Created successfully',
        'data': data ?? {},
      });
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> put(
    String endpoint, {
    Map<String, dynamic>? data,
  }) async {
    try {
      await Future.delayed(simulatedDelay);
      return Success({
        'status': 'success',
        'message': 'Updated successfully',
        'data': data ?? {},
      });
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> delete(String endpoint) async {
    try {
      await Future.delayed(simulatedDelay);
      return const Success({
        'status': 'success',
        'message': 'Deleted successfully',
      });
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }
  @override
  Future<Result<Map<String, dynamic>>> postMultipart(
    String endpoint, {
    Map<String, String> fields = const {},
    Map<String, File?> files = const {},
    List<MapEntry<String, File>> fileEntries = const [],
    List<MapEntry<String, String>> stringEntries = const [],
  }) async {
    try {
      await Future.delayed(simulatedDelay);
      return Success({
        'status': 'success',
        'message': 'Uploaded successfully',
        'data': fields,
      });
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }
}
