import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:tutorconnect/main.dart';

class NotificationDemo extends StatelessWidget {
  // Schedule a notification with Malaysia timezone
  Future<void> scheduleNotification() async {
    try {
      tz.initializeTimeZones();
      final tz.Location malaysia = tz.getLocation('Asia/Kuala_Lumpur');
      final tz.TZDateTime scheduledTime =
          tz.TZDateTime.now(malaysia).add(const Duration(seconds: 10));

      print('Device Time Zone: ${tz.local}');
      print('Current Malaysia Time: ${tz.TZDateTime.now(malaysia)}');
      print('Notification scheduled for: $scheduledTime');

      const AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
        'inexact_channel',
        'Inexact Notifications',
        channelDescription:
            'This channel is used for notifications with inexact timing.',
        importance: Importance.max,
        priority: Priority.high,
      );

      const NotificationDetails platformChannelSpecifics =
          NotificationDetails(android: androidPlatformChannelSpecifics);

      await flutterLocalNotificationsPlugin.zonedSchedule(
        0,
        'Reminder!',
        'This is your inexact scheduled reminder.',
        scheduledTime,
        platformChannelSpecifics,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.inexact,
      );

      print('Notification successfully scheduled');
    } catch (e) {
      print('Error scheduling notification: $e');
    }
  }

  // Simple push notification (immediate notification)
  Future<void> showImmediateNotification() async {
    try {
      const AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
        'simple_channel',
        'Simple Notifications',
        channelDescription: 'This channel is used for immediate notifications.',
        importance: Importance.max,
        priority: Priority.high,
      );

      const NotificationDetails platformChannelSpecifics =
          NotificationDetails(android: androidPlatformChannelSpecifics);

      await flutterLocalNotificationsPlugin.show(
        1, // Notification ID
        'Hello!', // Notification Title
        'This is a simple push notification.', // Notification Body
        platformChannelSpecifics,
      );

      print('Immediate notification sent');
    } catch (e) {
      print('Error showing immediate notification: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inexact Notifications')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: scheduleNotification,
              child: const Text('Schedule Notification (5 Seconds)'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: showImmediateNotification,
              child: const Text('Show Immediate Notification'),
            ),
          ],
        ),
      ),
    );
  }
}
