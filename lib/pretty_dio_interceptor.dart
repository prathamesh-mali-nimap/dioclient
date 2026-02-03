import 'package:dio/dio.dart';
import 'package:pretty_api_client/pretty_api_intercept.dart';

class PrettyDioInterceptor extends Interceptor {
  PrettyDioInterceptor(this.interceptors);

  final List<PrettyApiInterceptor> interceptors;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final unifiedRequest = await PrettyApiInterceptorRunner.runOnRequest(
        PrettyApiRequest(
          method: options.method,
          uri: options.uri,
          headers: options.headers.map((k, v) => MapEntry(k, v.toString())),
          body: options.data,
        ),
        interceptors,
      );

      options
        ..headers = unifiedRequest.headers
        ..data = unifiedRequest.body;

      final overrideUri = unifiedRequest.uri;
      if (overrideUri.hasScheme && overrideUri.hasAuthority) {
        options.baseUrl = '${overrideUri.scheme}://${overrideUri.authority}';
      }
      if (overrideUri.path.isNotEmpty) {
        options.path = overrideUri.path;
      }
      if (overrideUri.queryParameters.isNotEmpty) {
        options.queryParameters = overrideUri.queryParameters;
      }

      return handler.next(options);
    } catch (e, st) {
      final error = await PrettyApiInterceptorRunner.runOnError(
        PrettyApiError(error: e, stackTrace: st),
        interceptors,
      );
      return handler.reject(
        DioException(
          requestOptions: options,
          error: error.error,
          stackTrace: error.stackTrace,
        ),
      );
    }
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) async {
    try {
      final unifiedResponse = await PrettyApiInterceptorRunner.runOnResponse(
        PrettyApiResponse(
          statusCode: response.statusCode,
          data: response.data,
          headers: response.headers.map,
          request: PrettyApiRequest(
            method: response.requestOptions.method,
            uri: response.requestOptions.uri,
            headers: response.requestOptions.headers.map(
              (k, v) => MapEntry(k, v.toString()),
            ),
            body: response.requestOptions.data,
          ),
        ),
        interceptors,
      );
      response.data = unifiedResponse.data;
      return handler.next(response);
    } catch (e, st) {
      final error = await PrettyApiInterceptorRunner.runOnError(
        PrettyApiError(error: e, stackTrace: st),
        interceptors,
      );
      return handler.reject(
        DioException(
          requestOptions: response.requestOptions,
          error: error.error,
          stackTrace: error.stackTrace,
        ),
      );
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final request = PrettyApiRequest(
      method: err.requestOptions.method,
      uri: err.requestOptions.uri,
      headers: err.requestOptions.headers.map(
        (k, v) => MapEntry(k, v.toString()),
      ),
      body: err.requestOptions.data,
    );
    final response = err.response == null
        ? null
        : PrettyApiResponse(
            statusCode: err.response?.statusCode,
            data: err.response?.data,
            headers: err.response?.headers.map ?? <String, dynamic>{},
            request: request,
          );
    final processedError = await PrettyApiInterceptorRunner.runOnError(
      PrettyApiError(
        error: err.error ?? err,
        stackTrace: err.stackTrace,
        request: request,
        response: response,
      ),
      interceptors,
    );
    return handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        error: processedError.error,
        stackTrace: processedError.stackTrace,
        type: err.type,
      ),
    );
  }
}
