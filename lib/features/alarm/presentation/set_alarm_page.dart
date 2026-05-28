import 'dart:io';

import 'package:alarm/alarm.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:work_reminder/features/calendar/data/google_calendar_repository.dart';

class SetAlarmPage extends StatefulWidget {
  const SetAlarmPage({required this.accessToken, this.reminder, super.key});

  final String accessToken;
  final CalendarReminder? reminder;

  @override
  State<SetAlarmPage> createState() => _SetAlarmPageState();
}

class _SetAlarmPageState extends State<SetAlarmPage> {
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  bool _isSubmitting = false;

  Future<void> checkAndroidScheduleExactAlarmPermission() async {
    final status = await Permission.scheduleExactAlarm.status;
    if (status.isDenied) {
      await Permission.scheduleExactAlarm.request();
    }
  }

  Future<void> checkNotificationPermission() async {
    final PermissionStatus status = await Permission.notification.status;
    if (!mounted) {
      return;
    }

    if (status.isDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notification permission is denied.')),
      );
    } else if (status.isPermanentlyDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notification permission is permanently denied.'),
        ),
      );
      openAppSettings();
    }
  }

  Future<void> _setAlarmAfterCalendarSuccess() async {
    final DateTime reminderDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    setState(() {
      _isSubmitting = true;
    });

    try {
      final GoogleCalendarRepository repository = GoogleCalendarRepository(
        accessToken: widget.accessToken,
      );

      final String title = _titleController.text.trim().isEmpty
          ? 'Reminder'
          : _titleController.text.trim();
      final String description = _descriptionController.text.trim();
      final String? eventId = widget.reminder?.id;
      final bool eventSaved = eventId == null
          ? await repository.createEvent(
              summary: title,
              description: description,
              startDateTime: reminderDateTime,
            )
          : await repository.updateEvent(
              eventId: eventId,
              summary: title,
              description: description,
              startDateTime: reminderDateTime,
            );

      if (!eventSaved) {
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save calendar event.')),
        );
        return;
      }

      final AlarmSettings alarmSettings = AlarmSettings(
        id: reminderDateTime.millisecondsSinceEpoch ~/ 1000,
        dateTime: reminderDateTime,
        assetAudioPath: 'assets/audio/mixkit-classic-alarm-995.wav',
        loopAudio: true,
        vibrate: true,
        warningNotificationOnKill: Platform.isIOS,
        androidFullScreenIntent: true,
        volumeSettings: VolumeSettings.fade(
          volume: 0.8,
          fadeDuration: const Duration(seconds: 5),
          volumeEnforced: true,
        ),
        notificationSettings: NotificationSettings(
          title: title,
          body: description,
          stopButton: 'Stop the alarm',
          icon: 'notification_icon',
          iconColor: const Color(0xff862778),
        ),
      );

      await Alarm.set(alarmSettings: alarmSettings);

      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reminder saved successfully.')),
      );
      Navigator.pop(context, true);
    } on DioException catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Calendar API error: ${e.message}')),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Something went wrong: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );

    if (pickedTime == null) {
      return;
    }

    setState(() {
      _selectedTime = pickedTime;
    });
  }

  @override
  void initState() {
    super.initState();
    final CalendarReminder? reminder = widget.reminder;
    if (reminder != null) {
      _selectedDate = reminder.startDateTime;
      _selectedTime = TimeOfDay.fromDateTime(reminder.startDateTime);
      _titleController.text = reminder.title;
      _descriptionController.text = reminder.description;
    }
    checkAndroidScheduleExactAlarmPermission();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkNotificationPermission();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Set Reminder')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Select Date',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            CalendarDatePicker(
              initialDate: _selectedDate,
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
              onDateChanged: (DateTime date) {
                setState(() {
                  _selectedDate = date;
                });
              },
            ),
            const SizedBox(height: 16),
            const Text(
              'Pick Time',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                OutlinedButton(
                  onPressed: _pickTime,
                  child: const Text('Choose Time'),
                ),
                const SizedBox(width: 12),
                Text(
                  _selectedTime.format(context),
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _isSubmitting ? null : _setAlarmAfterCalendarSuccess,
              child: Container(
                alignment: Alignment.center,
                height: 50,
                width: MediaQuery.sizeOf(context).width,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.red,
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : const Text(
                        'Set Reminder',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
