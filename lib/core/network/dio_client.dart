import 'package:dio/dio.dart';

class DioClient {
  DioClient._();

  static Dio create({required String accessToken}) {
    return Dio(
      BaseOptions(
        baseUrl: 'https://www.googleapis.com/calendar/v3',
        headers: <String, String>{
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
      ),
    );
  }
}
