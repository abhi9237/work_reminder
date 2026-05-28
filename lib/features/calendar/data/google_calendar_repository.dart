import 'package:dio/dio.dart';
import 'package:work_reminder/core/network/dio_client.dart';

class GoogleCalendarRepository {
  GoogleCalendarRepository({required this.accessToken});

  final String accessToken;
  static const String _calendarId = 'abhishek59237@gmail.com';

  Future<bool> createEvent({
    required String summary,
    required String description,
    required DateTime startDateTime,
  }) async {
    final Dio dio = DioClient.create(accessToken: accessToken);
    final DateTime endDateTime = startDateTime.add(const Duration(minutes: 30));

    try {
      final response = await dio.post(
        '/calendars/$_calendarId/events',
        data: <String, dynamic>{
          'summary': summary,
          'description': description,
          'start': <String, dynamic>{
            'dateTime': startDateTime.toUtc().toIso8601String(),
            'timeZone': 'UTC',
          },
          'end': <String, dynamic>{
            'dateTime': endDateTime.toUtc().toIso8601String(),
            'timeZone': 'UTC',
          },
        },
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } on DioException {
      rethrow;
    }
  }
}
