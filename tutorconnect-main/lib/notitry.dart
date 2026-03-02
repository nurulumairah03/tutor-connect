// import 'package:flutter/material.dart';
// import 'package:flutter_datetime_picker/flutter_datetime_picker.dart' as picker;
// import 'package:tutorconnect/noti_service.dart';

// DateTime? scheduledTime; // Global variable to store the selected date and time

// class NotificationTry extends StatefulWidget {
//   const NotificationTry({super.key, required this.title});

//   final String title;

//   @override
//   State<NotificationTry> createState() => _NotificationTryState();
// }

// class _NotificationTryState extends State<NotificationTry> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(widget.title),
//       ),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             DatePickerTxt(),
//             const SizedBox(height: 20),
//             ScheduleBtn(),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               child: const Text('Show Notifications'),
//               onPressed: () {
//                 NotificationService()
//                     .showNotification(title: 'Sample', body: 'Please');
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class DatePickerTxt extends StatefulWidget {
//   const DatePickerTxt({
//     Key? key,
//   }) : super(key: key);

//   @override
//   State<DatePickerTxt> createState() => _DatePickerTxtState();
// }

// class _DatePickerTxtState extends State<DatePickerTxt> {
//   @override
//   Widget build(BuildContext context) {
//     return TextButton(
//       onPressed: () {
//         picker.DatePicker.showDateTimePicker(
//           context,
//           showTitleActions: true,
//           onChanged: (date) {
//             print('Changed: $date');
//           },
//           onConfirm: (date) {
//             print('Confirmed: $date');
//           },
//         );
//       },
//       child: const Text(
//         'Select date time',
//         style: TextStyle(color: Colors.amber),
//       ),
//     );
//   }
// }

// class ScheduleBtn extends StatelessWidget {
//   const ScheduleBtn({
//     Key? key,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return ElevatedButton(
//       child: const Text('Schedule Noti'),
//       onPressed: () {
//         if (scheduledTime != null) {
//           debugPrint('Notification Scheduled for $scheduledTime');
//           NotificationService().scheduleNotification(
//             title: 'Scheduled Notification',
//             body: 'Scheduled for $scheduledTime',
//             scheduleNotificationDateTime: scheduledTime!,
//           );
//         } else {
//           debugPrint('No time selected. Please pick a date and time.');
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('Please select a date and time first!'),
//             ),
//           );
//         }
//       },
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:tutorconnect/noti_service.dart';

class NotificationTry extends StatelessWidget {
  const NotificationTry({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Local Schedule Notification'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.amber,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            ElevatedButton(
                onPressed: () {
                  NotificationHelper.scheduleNotification(
                    "Notification test",
                    "my app Notification",
                    10,
                  );
                },
                child: const Text("Set Notification")),
            ElevatedButton(
                onPressed: () {
                  NotificationHelper().cancelAllNotifications();
                },
                child: const Text("Remove Notification")),
          ],
        ),
      ),
    );
  }
}
