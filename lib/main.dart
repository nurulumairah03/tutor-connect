import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:tutorconnect/noti_service.dart';
import 'package:tutorconnect/notitry.dart';
import 'package:tutorconnect/profile_view.dart';

// import 'package:tutorconnect/notitry.dart';

import 'about_page.dart';
import 'add_question.dart';
import 'home.dart';
import 'login.dart';
import 'my_questions.dart';
import 'profile.dart';
import 'signup.dart';
import 'splash.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  NotificationHelper.init();

  // Initialize Firebase
  try {
    await Firebase.initializeApp();
    print("Firebase initialized successfully!");
  } catch (e) {
    print("Firebase initialization failed: $e");
  }

  // Handling Flutter error
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    // You can log errors to an external service here if needed.
  };

  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initializationSettings =
      InitializationSettings(android: initializationSettingsAndroid);

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      print('Notification clicked with payload: ${response.payload}');
    },
  );

  // // Initialize timezone
  // tz.initializeTimeZones();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tutor Connect',
      debugShowCheckedModeBanner: false,
      initialRoute: _getInitialRoute(), // Determine the initial route
      onGenerateRoute: _generateRoute, // Route generation function
    );
  }

  // Function to determine the initial route based on authentication state
  String _getInitialRoute() {
    final user = FirebaseAuth.instance.currentUser ;
    if (user != null) {
      return '/home'; // User is logged in, navigate to home
    } else {
      return '/splash'; // User is not logged in, navigate to splash
    }
  }

  // Function to handle route generation
  Route<dynamic> _generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/splash':
        return MaterialPageRoute(builder: (_) => const Splash());
      case '/login':
        return MaterialPageRoute(builder: (_) => Login());
      case '/home':
        return MaterialPageRoute(builder: (_) => const HomePage());
      case '/profile':
        return MaterialPageRoute(builder: (_) => const ProfilePage());
      case '/myquestions':
        return MaterialPageRoute(builder: (_) => MyQuestionsPage());
      case '/addquestion':
        return MaterialPageRoute(builder: (_) => const AddQuestion());
      case '/notifications':
        return MaterialPageRoute(builder: (_) => NotificationTry());
      case '/signup':
        return MaterialPageRoute(builder: (_) => Signup());
      case '/about_page':
        return MaterialPageRoute(builder: (_) => const AboutPage());
      case '/profile_view':
        return MaterialPageRoute(builder: (_) => const ProfileViewPage(userId: '',));
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text(
                '404 - Page not found',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        );
    }
  }
}
