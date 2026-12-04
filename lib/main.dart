import 'package:material_ui/material_ui.dart';
import 'core/api_client.dart';
import 'core/theme.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiClient().init();

  final auth = AuthService();
  final currentUser = await auth.getSession();

  runApp(WorkTrackerApp(initialUserLoggedIn: currentUser != null));
}

class WorkTrackerApp extends StatelessWidget {
  final bool initialUserLoggedIn;

  const WorkTrackerApp({super.key, required this.initialUserLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WorkTracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: initialUserLoggedIn ? const HomeShell() : const LoginScreen(),
    );
  }
}
