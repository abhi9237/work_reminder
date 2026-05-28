import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:work_reminder/features/alarm/presentation/set_alarm_page.dart';
import 'package:work_reminder/features/calendar/data/google_calendar_repository.dart';

class ReminderPage extends StatefulWidget {
  const ReminderPage({required this.accessToken, super.key});

  final String accessToken;

  @override
  State<ReminderPage> createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage> {
  List<CalendarReminder> _reminders = <CalendarReminder>[];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  Future<void> _loadReminders() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final GoogleCalendarRepository repository = GoogleCalendarRepository(
        accessToken: widget.accessToken,
      );
      final List<CalendarReminder> reminders = await repository.getReminders();

      if (!mounted) {
        return;
      }

      setState(() {
        _reminders = reminders;
        _isLoading = false;
      });
    } on DioException catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load reminders: ${e.message}')),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to load reminders: $e')));
    }
  }

  Future<void> _openSetReminder({CalendarReminder? reminder}) async {
    final bool? reminderChanged = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) =>
            SetAlarmPage(accessToken: widget.accessToken, reminder: reminder),
      ),
    );

    if (!mounted) {
      return;
    }

    if (reminderChanged == true || reminderChanged == null) {
      await _loadReminders();
    }
  }

  Future<void> _deleteReminder(CalendarReminder reminder) async {
    final GoogleCalendarRepository repository = GoogleCalendarRepository(
      accessToken: widget.accessToken,
    );
    final bool isDeleted = await repository.deleteEvent(eventId: reminder.id);

    if (!mounted) {
      return;
    }

    if (isDeleted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Reminder deleted.')));
      await _loadReminders();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to delete reminder.')),
      );
    }
  }

  String _formatReminderDateTime(BuildContext context, DateTime dateTime) {
    final String date =
        '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year}';
    final String time = TimeOfDay.fromDateTime(dateTime).format(context);

    return '$date $time';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminder'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Create reminder',
            onPressed: _openSetReminder,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _reminders.isEmpty
            ? Center(
                child: Text(
                  'No reminders set',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              )
            : ListView.separated(
                itemCount: _reminders.length,
                separatorBuilder: (BuildContext context, int index) =>
                    const Divider(height: 1),
                itemBuilder: (BuildContext context, int index) {
                  final CalendarReminder reminder = _reminders[index];
                  final String title = reminder.title.trim().isEmpty
                      ? 'Reminder'
                      : reminder.title;

                  return ListTile(
                    title: Text(title),
                    subtitle: Text(
                      _formatReminderDateTime(context, reminder.startDateTime),
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (String value) {
                        if (value == 'edit') {
                          _openSetReminder(reminder: reminder);
                        } else if (value == 'delete') {
                          _deleteReminder(reminder);
                        }
                      },
                      itemBuilder: (BuildContext context) =>
                          <PopupMenuEntry<String>>[
                            const PopupMenuItem<String>(
                              value: 'edit',
                              child: Text('Edit'),
                            ),
                            const PopupMenuItem<String>(
                              value: 'delete',
                              child: Text('Delete'),
                            ),
                          ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
