import 'package:dio/dio.dart';
import 'package:pretty_api_client/failure.dart';

class ErrorHandler {
  ErrorHandler._();

  static Failure handleError(dynamic e) {
    if (e is DioException) {
      var response = e.response?.data;

      if (e.type == DioExceptionType.connectionError) {
        return Failure(
          message: "Looks like you are not connected to internet.",
          statusCode: e.response?.statusCode,
          customMessage: "Custom msg: ${e.message}",
        );
      }
      if (e.type == DioExceptionType.connectionTimeout) {
        return Failure(
          message:
              "Server not reachable at this moment. Please try after sometime.",
          statusCode: e.response?.statusCode,
          customMessage: "Custom msg: ${e.message}",
        );
      }

      // Safely extract error messages from response
      String? getMessage() {
        if (response == null) return null;
        if (response is Map<String, dynamic>) {
          return response['message']?.toString();
        }
        return null;
      }

      String? getError() {
        if (response == null) return null;
        if (response is Map<String, dynamic>) {
          if (response['error'] != null) {
            return response['error']?.toString();
          }

          if (response['message'] != null) {
            return response['message']?.toString();
          }
        }
        return null;
      }

      switch (e.response?.statusCode) {
        case 301:
          return Failure(
            message:
                getMessage() ??
                "Moved Permanently: The resource has been permanently moved to a new location.",
            statusCode: e.response?.statusCode,
            customMessage: "Custom msg: ${e.message}",
          );
        case 400:
          return Failure(
            message:
                getError() ??
                "Bad Request: The request contains bad syntax or cannot be fulfilled.",
            statusCode: e.response?.statusCode,
            customMessage: "Custom msg: ${e.message}",
          );
        case 401:
          return Failure(
            message:
                getError() ??
                "Unauthorized: Authentication is required and has failed or has not yet been provided.",
            statusCode: e.response?.statusCode,
            customMessage: "Custom msg: ${e.message}",
          );
        case 403:
          return Failure(
            message:
                getError() ??
                "Forbidden: You don't have permission to access this resource.",
            statusCode: e.response?.statusCode,
            customMessage: "Custom msg: ${e.message}",
          );
        case 404:
          return Failure(
            message:
                getError() ??
                "Not Found: The requested resource could not be found.",
            statusCode: e.response?.statusCode,
            customMessage: "Custom msg: ${e.message}",
          );
        case 500:
          return Failure(
            message:
                getMessage() ??
                "Internal Server Error: The server has encountered an unexpected condition. Please try again later.",
            statusCode: e.response?.statusCode,
            customMessage: "Custom msg: ${e.message}",
          );
        case 502:
          return Failure(
            message:
                getMessage() ??
                "Bad Gateway: The server received an invalid response from an upstream server.",
            statusCode: e.response?.statusCode,
            customMessage: "Custom msg: ${e.message}",
          );
        case 503:
          return Failure(
            message:
                getMessage() ??
                "Service Unavailable: The server is not ready to handle the request. Please try again after some time.",
            statusCode: e.response?.statusCode,
            customMessage: "Custom msg: ${e.message}",
          );
        case 504:
          return Failure(
            message:
                getMessage() ??
                "Gateway Timeout: The server, while acting as a gateway, did not get a response in time from the upstream server.",
            statusCode: e.response?.statusCode,
            customMessage: "Custom msg: ${e.message}",
          );
        default:
          return Failure(
            message: getMessage() ?? 'Something went wrong. Please Try Again',
            statusCode: e.response?.statusCode,
            customMessage: "Custom msg: ${e.message}",
          );
      }
    } else {
      return Failure(
        message: 'Something went wrong. Please Try Again',
        statusCode: e.response?.statusCode,
        customMessage: "Custom msg: ${e.message}",
      );
    }
  }
}
