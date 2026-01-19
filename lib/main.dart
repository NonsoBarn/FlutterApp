import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_app/bloc/auth/auth_bloc.dart';
import 'package:my_app/screens/home_screen.dart';
import 'package:my_app/screens/login_screen.dart';
import 'package:my_app/screens/register_screen.dart';
import 'package:my_app/services/api_client.dart';
import 'package:my_app/services/auth_service.dart';
import 'package:my_app/services/user_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  // Initialize base HTTP client
  final apiClient = ApiClient();

  // Initialize separate services
  final authService = AuthService(apiClient);
  final userService = UserService(apiClient);

  runApp(
    MyApp(
      prefs: prefs,
      apiClient: apiClient,
      authService: authService,
      userService: userService,
    ),
  );
}

class MyApp extends StatelessWidget {
  final SharedPreferences prefs;
  final ApiClient apiClient;
  final AuthService authService;
  final UserService userService;

  const MyApp({
    super.key,
    required this.prefs,
    required this.apiClient,
    required this.authService,
    required this.userService,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthBloc(
        authService: authService,
        userService: userService,
        apiClient: apiClient,
        prefs: prefs,
      )..add(AppStarted()),
      child: MaterialApp(
        title: 'Notes App',
        theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
        routes: {
          '/login': (context) => LoginScreen(),
          '/register': (context) => RegisterScreen(),
          '/home': (context) => HomeScreen(),
        },
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is AuthLoading) {
              return Scaffold(body: Center(child: CircularProgressIndicator()));
            }
            if (state is AuthAuthenticated) {
              return HomeScreen();
            }
            return LoginScreen();
          },
        ),
      ),
    );
  }
}
