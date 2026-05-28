import 'package:dio/dio.dart';
import 'package:work_reminder/core/network/dio_client.dart';

class ReminderRepository {
  ReminderRepository({required this.accessToken});

  final String accessToken;
  static const String _calendarId = 'abhishek59237@gmail.com';

  Future<bool> getEvent() async {
    final Dio dio = DioClient.create(accessToken: accessToken);
    try {
      final response = await dio.get('/calendars/$_calendarId/events');

      return response.statusCode == 200 || response.statusCode == 201;
    } on DioException {
      rethrow;
    }
  }
}
