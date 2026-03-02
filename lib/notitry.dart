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

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:tutorconnect/noti_service.dart';
import 'base_page.dart';
import 'my_questions.dart';

class NotificationTry extends StatelessWidget {
  const NotificationTry({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Disable the debug banner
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
  int _currentIndex = 1; // Default to Home tab

  @override
  Widget build(BuildContext context) {
    return BasePage(
      body: Scaffold(
        backgroundColor: const Color.fromARGB(255, 233, 224, 234),
        appBar: AppBar(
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
                child: const Text("Set Notification"),
              ),
              ElevatedButton(
                onPressed: () {
                  NotificationHelper().cancelAllNotifications();
                },
                child: const Text("Remove Notification"),
              ),
            ],
          ),
        ),
      ),
      currentIndex: _currentIndex, // Pass the current index to BasePage
    );
  }
}