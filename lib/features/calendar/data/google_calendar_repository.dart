import 'package:dio/dio.dart';
import 'package:work_reminder/core/network/dio_client.dart';

class CalendarReminder {
  const CalendarReminder({
    required this.id,
    required this.title,
    required this.description,
    required this.startDateTime,
  });

  factory CalendarReminder.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> start =
        json['start'] as Map<String, dynamic>? ?? <String, dynamic>{};
    final String? dateTime = start['dateTime'] as String?;
    final String? date = start['date'] as String?;

    return CalendarReminder(
      id: json['id'] as String? ?? '',
      title: json['summary'] as String? ?? 'Reminder',
      description: json['description'] as String? ?? '',
      startDateTime: DateTime.parse(dateTime ?? date!).toLocal(),
    );
  }

  final String id;
  final String title;
  final String description;
  final DateTime startDateTime;
}

class GoogleCalendarRepository {
  GoogleCalendarRepository({required this.accessToken});

  final String accessToken;
  static const String _calendarId = 'abhishek59237@gmail.com';

  Future<List<CalendarReminder>> getReminders() async {
    final Dio dio = DioClient.create(accessToken: accessToken);

    try {
      final response = await dio.get<Map<String, dynamic>>(
        '/calendars/$_calendarId/events',
        queryParameters: <String, dynamic>{
          'singleEvents': true,
          'orderBy': 'startTime',
          'showDeleted': false,
          'timeMin': DateTime.now().toUtc().toIso8601String(),
        },
      );

      final List<dynamic> items =
          response.data?['items'] as List<dynamic>? ?? <dynamic>[];

      return items
          .whereType<Map<String, dynamic>>()
          .map(CalendarReminder.fromJson)
          .where((CalendarReminder reminder) => reminder.id.isNotEmpty)
          .toList();
    } on DioException {
      rethrow;
    }
  }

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

  Future<bool> updateEvent({
    required String eventId,
    required String summary,
    required String description,
    required DateTime startDateTime,
  }) async {
    final Dio dio = DioClient.create(accessToken: accessToken);
    final DateTime endDateTime = startDateTime.add(const Duration(minutes: 30));

    try {
      final response = await dio.put(
        '/calendars/$_calendarId/events/${Uri.encodeComponent(eventId)}',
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

      return response.statusCode == 200;
    } on DioException {
      rethrow;
    }
  }

  Future<bool> deleteEvent({required String eventId}) async {
    final Dio dio = DioClient.create(accessToken: accessToken);

    try {
      final response = await dio.delete(
        '/calendars/$_calendarId/events/$eventId',
      );

      return response.statusCode == 204;
    } on DioException {
      rethrow;
    }
  }
}
