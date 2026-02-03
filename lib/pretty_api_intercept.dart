import 'dart:async';

import 'package:flutter/foundation.dart';

/// Lightweight request model used by unified interceptors.
class PrettyApiRequest {
  PrettyApiRequest({
    required this.method,
    required this.uri,
    Map<String, String>? headers,
    this.body,
  }) : headers =
           headers ??
           <String, String>{
             'Content-Type': 'application/json',
             'accept': 'text/plain',
           };

  final String method;
  Uri uri;
  Map<String, String> headers;
  dynamic body;
}

/// Lightweight response model used by unified interceptors.
class PrettyApiResponse {
  PrettyApiResponse({
    required this.statusCode,
    this.data,
    Map<String, dynamic>? headers,
    this.request,
  }) : headers = headers ?? <String, dynamic>{};

  final int? statusCode;
  final Map<String, dynamic> headers;
  final PrettyApiRequest? request;
  dynamic data;
}

/// Lightweight error model used by unified interceptors.
class PrettyApiError {
  PrettyApiError({
    required this.error,
    this.stackTrace,
    this.request,
    this.response,
  });

  final Object error;
  final StackTrace? stackTrace;
  final PrettyApiRequest? request;
  final PrettyApiResponse? response;
}

/// Base contract that mirrors the Dio interceptor shape, usable for both http and dio.
abstract class PrettyApiInterceptor {
  FutureOr<PrettyApiRequest> onRequest(PrettyApiRequest request) => request;

  FutureOr<PrettyApiResponse> onResponse(PrettyApiResponse response) =>
      response;

  FutureOr<PrettyApiError> onError(PrettyApiError error) => error;
}

/// Default API interceptor with optional logging and override hooks.
class ApiInterceptor extends PrettyApiInterceptor {
  ApiInterceptor({
    this.showLogs = false,
    this.onRequestOverride,
    this.onResponseOverride,
    this.onErrorOverride,
  });

  final bool showLogs;
  final FutureOr<PrettyApiRequest> Function(PrettyApiRequest)?
  onRequestOverride;
  final FutureOr<PrettyApiResponse> Function(PrettyApiResponse)?
  onResponseOverride;
  final FutureOr<PrettyApiError> Function(PrettyApiError)? onErrorOverride;

  @override
  FutureOr<PrettyApiRequest> onRequest(PrettyApiRequest request) async {
    if (showLogs) {
      debugPrint('[PrettyApiClient] → ${request.method} ${request.uri}');
      if (request.headers.isNotEmpty) {
        debugPrint('[PrettyApiClient] headers: ${request.headers}');
      }
      if (request.body != null) {
        debugPrint('[PrettyApiClient] body: ${request.body}');
      }
    }
    return onRequestOverride?.call(request) ?? request;
  }

  @override
  FutureOr<PrettyApiResponse> onResponse(PrettyApiResponse response) async {
    if (showLogs) {
      debugPrint('[PrettyApiClient] ← status ${response.statusCode}');
      if (response.data != null) {
        debugPrint('[PrettyApiClient] response: ${response.data}');
      }
    }
    return onResponseOverride?.call(response) ?? response;
  }

  @override
  FutureOr<PrettyApiError> onError(PrettyApiError error) async {
    if (showLogs) {
      debugPrint('[PrettyApiClient] ✕ error: ${error.error}');
      if (error.response != null) {
        debugPrint('[PrettyApiClient] error response: ${error.response?.data}');
      }
    }
    return onErrorOverride?.call(error) ?? error;
  }
}

/// Runs interceptor chains sequentially.
class PrettyApiInterceptorRunner {
  static Future<PrettyApiRequest> runOnRequest(
    PrettyApiRequest request,
    List<PrettyApiInterceptor> interceptors,
  ) async {
    var current = request;
    for (final interceptor in interceptors) {
      current = await interceptor.onRequest(current);
    }
    return current;
  }

  static Future<PrettyApiResponse> runOnResponse(
    PrettyApiResponse response,
    List<PrettyApiInterceptor> interceptors,
  ) async {
    var current = response;
    for (final interceptor in interceptors) {
      current = await interceptor.onResponse(current);
    }
    return current;
  }

  static Future<PrettyApiError> runOnError(
    PrettyApiError error,
    List<PrettyApiInterceptor> interceptors,
  ) async {
    var current = error;
    for (final interceptor in interceptors) {
      current = await interceptor.onError(current);
    }
    return current;
  }
}
