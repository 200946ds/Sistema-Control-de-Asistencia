import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sistema_control_de_asistencia/core/di/injection.dart';
import 'package:sistema_control_de_asistencia/core/theme/app_theme.dart';
import 'package:sistema_control_de_asistencia/features/auth/presentation/pages/login_page.dart';
import 'package:sistema_control_de_asistencia/features/auth/presentation/providers/auth_provider.dart';
import 'package:sistema_control_de_asistencia/features/home/presentation/pages/home_page.dart';
import 'package:sistema_control_de_asistencia/shared/widgets/loading_widget.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const UnsaacAttendanceApp(),
    ),
  );
}

class UnsaacAttendanceApp extends ConsumerWidget {
  const UnsaacAttendanceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return MaterialApp(
      title: 'Control de Asistencia UNSAAC',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: !authState.isInitialized
          ? const Scaffold(
              body: LoadingWidget(message: 'Inicializando aplicación...'),
            )
          : authState.user != null
              ? const HomePage()
              : const LoginPage(),
    );
  }
}
