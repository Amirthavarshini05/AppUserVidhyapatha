import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Screens
import 'screens/sign_in.dart';
import 'screens/sign_up.dart';
import 'screens/dashboard.dart';
import 'screens/suggested_courses.dart';
import 'screens/career_pathways.dart';
import 'screens/colleges.dart';
import 'screens/scholarships.dart';
import 'screens/examination.dart';
import 'screens/resources.dart';
import 'screens/timeline_tracker.dart';
import 'screens/about_us.dart';
import 'screens/aptitude_test.dart';
import 'screens/roadmap_page.dart';
import 'screens/landing_page.dart';
import 'screens/profile_setup_basic.dart';
import 'screens/aptitude_test_landing.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://vyhnpfccrwnokmakayfn.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZ5aG5wZmNjcndub2ttYWtheWZuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjU0NTkyOTUsImV4cCI6MjA4MTAzNTI5NX0.sivgHUJ1w4bU0dk6DprNVw-Pp9ewtjqz5xrG_oWT2mw',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vidhyapatha',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const App(),
    );
  }
}

// ================= APP STATE =================
class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  bool isAuthenticated = false;
  String? qualification;
  String userId = "temp_user_001";
  late Widget currentPage;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    currentPage = LandingPage(onNavigate: navigateToPage);
    loadAuthData();
  }

  Future<void> loadAuthData() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      isAuthenticated = prefs.getBool('isAuthenticated') ?? false;
      qualification = prefs.getString('qualification');
      userId = prefs.getString('userId') ?? userId;
      currentPage = LandingPage(onNavigate: navigateToPage);
      isLoading = false;
    });
  }

  Future<void> handleLogin(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isAuthenticated', true);
    await prefs.setString('name', name);
    await prefs.setString('userId', userId);

    setState(() {
      isAuthenticated = true;
      currentPage = ProfileSetupBasic(
        supabase: Supabase.instance.client,
        email: prefs.getString('email'), // optional
          onNavigate: navigateToPage, // <- pass callback

      );
    });
  }

  Future<void> handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    setState(() {
      isAuthenticated = false;
      qualification = null;
      currentPage = LandingPage(onNavigate: navigateToPage);
    });
  }

  // ================= NAVIGATION =================
  void navigateToPage(String route) async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      switch (route) {
        case '/dashboard':
          currentPage = Dashboard(
            //name: prefs.getString('name') ?? 'User',
            //onNavigate: navigateToPage,
          );
          break;

        case '/courses':
          currentPage = SuggestedCourses(
            userId: userId,
            qualification: qualification ?? '',
          );
          break;

        case '/careerPaths':
          currentPage = CareerPathwaysScreen();
          break;

        case '/colleges':
          currentPage = CollegesScreen(userId: userId);
          break;
        case '/aptitudeTestLanding':
          currentPage = AptitudeLanding();
          break;

        /*case '/scholarships':
          currentPage = Scholarships();
          break;

        case '/examination':
          currentPage = Examinations();
          break;

        case '/resources':
          currentPage = EBooks();
          break;
*/
        case '/timeline':
          currentPage = TimelineTrackerScreen();
          break;

        case '/aptitude':
          currentPage = AptitudeTest();
          break;
        case '/profileSetup':
          currentPage = ProfileSetupBasic(
            supabase: Supabase.instance.client,
            email: prefs.getString('email'),
              onNavigate: navigateToPage, // <- pass callback

          );
          break;

        case '/roadmap':
          currentPage = RoadmapScreen(courseName: 'Computer Engineering');
          break;

        case '/about':
          currentPage = AboutUs();
          break;

        case '/signin':
          currentPage = SignInPage(
            supabase: Supabase.instance.client,
          );
          break;

        case '/signup':
          currentPage = SignUpPage(
            supabase: Supabase.instance.client,
          );

          break;

        default:
          currentPage = LandingPage(onNavigate: navigateToPage);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: isAuthenticated
          ? CustomNavbar(
              onLogout: handleLogout,
              qualification: qualification,
              onNavigate: navigateToPage,
            )
          : null,
      body: currentPage,
    );
  }
}

// ================= NAVBAR =================
class CustomNavbar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onLogout;
  final String? qualification;
  final Function(String) onNavigate;

  const CustomNavbar({
    super.key,
    required this.onLogout,
    required this.qualification,
    required this.onNavigate,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('Vidhyapatha'),
      actions: [
        IconButton(
          icon: const Icon(Icons.logout),
          onPressed: onLogout,
        ),
      ],
    );
  }
}
