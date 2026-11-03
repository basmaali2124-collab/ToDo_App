import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:to_do_app/core/services/notification_service.dart';
import 'package:to_do_app/core/theme/app_palette.dart';
import 'package:to_do_app/core/theme/app_theme.dart';
import 'package:to_do_app/core/theme/theme_cubit.dart';
import 'package:to_do_app/features/home/logic/home_cubit.dart';
import 'package:to_do_app/features/home/presentation/home.dart';
import 'package:to_do_app/core/data/task_repository.dart';
import 'package:to_do_app/features/tasks/logic/tasks_cubit.dart';
import 'package:to_do_app/features/voice/data/ai_service.dart';
import 'package:to_do_app/features/voice/data/speech_service.dart';
import 'package:to_do_app/features/voice/logic/voice_task_extractor.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env', isOptional: true);

  final notifications = NotificationService();
  await notifications.init();

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => SpeechService()),
        RepositoryProvider(create: (_) => VoiceTaskExtractor(AiService())),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => TasksCubit(TaskRepository(), notifications)..load(),
          ),
          BlocProvider(create: (_) => HomeCubit()),
          BlocProvider(create: (_) => ThemeCubit()),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, mode) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: mode,
        builder: (context, child) {
          final surface = context.colors.surface;
          final iconBrightness =
              context.isDark ? Brightness.light : Brightness.dark;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: iconBrightness,
              systemNavigationBarColor: surface,
              systemNavigationBarIconBrightness: iconBrightness,
            ),
            child: child!,
          );
        },
        home: const Home(),
      ),
    );
  }
}