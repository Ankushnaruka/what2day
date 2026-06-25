import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'screens/homescreen.dart';
import 'screens/addTodo.dart';
import 'screens/profilescreen.dart';

void main() {
  runApp(const MyApp());
}

final _router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => HomeScreen()),

    GoRoute(
      path: '/addTodo',
      builder: (context, state) => const AddTodoScreen(),
    ),

    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF121212),
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
        ),
      ),
    );
  }
}
