import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pretty_api_client/either.dart';
import 'package:pretty_api_client/error_handler.dart';
import 'package:pretty_api_client/failure.dart';
import 'package:pretty_api_client/pretty_api_intercept.dart';
import 'package:pretty_api_client/pretty_dio_interceptor.dart';

class DioClient {
  DioClient._();

  static final Dio _dio = Dio();

  static final List<PrettyApiInterceptor> _interceptors =
      <PrettyApiInterceptor>[];
  static BaseOptions? baseOptions;

  static void setup() async {
    try {
      _dio.options = baseOptions ?? BaseOptions();

      _dio.interceptors.clear();
      if (_interceptors.isEmpty) {
        _dio.interceptors.add(PrettyDioInterceptor(_interceptors));
      }
    } catch (e) {
      log(
        "Something went wrong setting up DioClient: $e",
        name: "PrettyDioClient",
      );
    }
  }

  static void addInterceptors(List<PrettyApiInterceptor> interceptors) {
    _interceptors.addAll(interceptors);
  }

  static Future<Either<R, Failure>> get<R>({
    required String path,
    required R Function(dynamic data) parser,
    required Failure Function(Object error) errorParser,
    Map<String, dynamic> query = const {},
    CancelToken? cancelToken,
    Map<String, dynamic>? data,
    Options? options,
    Function(int, int)? onReceiveProgress,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: query,
        cancelToken: cancelToken,
        data: data,
        options: options,
        onReceiveProgress: onReceiveProgress,
      );

      final parsed = parser(response.data);

      return Either.result(parsed);
    } catch (e) {
      final fallback = errorParser(e);
      return Either.fallback(fallback);
    }
  }

  static Future<Either<R, Failure>> post<R>({
    required String path,
    required R Function(dynamic data) parser,
    required Failure Function(Object error) errorParser,
    Map<String, dynamic> query = const {},
    CancelToken? cancelToken,
    Map<String, dynamic>? data,
    Options? options,
    Function(int, int)? onSendProgress,
    Function(int, int)? onReceiveProgress,
  }) async {
    try {
      final response = await _dio.post(
        path,
        queryParameters: query,
        cancelToken: cancelToken,
        data: jsonEncode(data),
        options: options,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );

      final parsed = parser(response.data);

      return Either.result(parsed);
    } catch (e) {
      final fallback = errorParser(e);
      return Either.fallback(fallback);
    }
  }

  static Future<Either<R, Failure>> put<R>({
    required String path,
    required R Function(dynamic data) parser,
    required Failure Function(Object error) errorParser,
    Map<String, dynamic> query = const {},
    CancelToken? cancelToken,
    dynamic data,
    Options? options,
    Function(int, int)? onSendProgress,
    Function(int, int)? onReceiveProgress,
  }) async {
    try {
      final response = await _dio.put(
        path,
        queryParameters: query,
        cancelToken: cancelToken,
        data: jsonEncode(data),
        options:
            options ??
            Options(
              contentType: data is FormData
                  ? 'multipart/form-data'
                  : 'application/json',
            ),
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );

      final parsed = parser(response.data);

      return Either.result(parsed);
    } catch (e) {
      final fallback = errorParser(e);
      return Either.fallback(fallback);
    }
  }

  static Future<Either<R, Failure>> delete<R>({
    required String path,
    required R Function(dynamic data) parser,
    required Failure Function(Object error) errorParser,
    Map<String, dynamic> query = const {},
    CancelToken? cancelToken,
    dynamic data,
    Options? options,
  }) async {
    try {
      final response = await _dio.delete(
        path,
        queryParameters: query,
        cancelToken: cancelToken,
        data: data != null ? jsonEncode(data) : null,
        options: options,
      );

      final parsed = parser(response.data);

      return Either.result(parsed);
    } catch (e) {
      final fallback = errorParser(e);
      return Either.fallback(fallback);
    }
  }

  static Future<Either<R, Failure>> multipart<R>(
    String endpoint, {
    String? contentType,
    Map<String, dynamic> body = const {},
    Map<String, String> files = const {},
  }) async {
    try {
      final Map<String, dynamic> request = {};

      if (body.isNotEmpty) request.addAll(body);

      if (files.isNotEmpty) {
        for (final entry in files.entries) {
          request[entry.key] = await MultipartFile.fromFile(
            entry.value,
            filename: entry.value.split('/').last,
          );
        }
      }
      final form = FormData.fromMap(request);

      final response = await _dio.post(
        endpoint,
        data: form,
        options: Options(
          headers: {'Content-Type': contentType ?? 'multipart/form-data'},
        ),
      );

      final parsed = response.data as R;
      return Either.result(parsed);
    } catch (e) {
      final fallback = e as Failure;
      return Either.fallback(fallback);
    }
  }

  static Future<Either<File, Failure>> download<R>({
    required String url,
    String? savePath,
    required R Function(String filePath) parser,
    required Failure Function(Object error) errorParser,
    Map<String, dynamic> query = const {},
    CancelToken? cancelToken,
    Options? options,
    Function(int, int)? onReceiveProgress,
  }) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final path = '${dir.path}/${url.split('/').last}';

      final file = await _dio.download(
        url,
        savePath ?? path,
        queryParameters: query,
        cancelToken: cancelToken,
        options: options,
        onReceiveProgress: onReceiveProgress,
      );

      final parsed = File(file.data);

      return Either.result(parsed);
    } catch (e) {
      final fallback = errorParser(e);
      return Either.fallback(ErrorHandler.handleError(fallback));
    }
  }
}
