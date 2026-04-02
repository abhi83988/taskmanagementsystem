import "package:dio/dio.dart";

String friendlyError(Object error) {
  if (error is DioException) {
    final status = error.response?.statusCode;
    if (status == 401) {
      return "Session expired. Please sign in again.";
    }
    if (status == 500) {
      return "Server error. Please try again shortly.";
    }
    final payload = error.response?.data;
    if (payload is Map<String, dynamic> && payload["message"] is String) {
      return payload["message"] as String;
    }
  }
  return "Something went wrong. Please try again.";
}
