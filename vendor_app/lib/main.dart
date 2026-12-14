
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/navigation/vendor_home_page.dart';
import 'features/shows/data/show_repository.dart';
import 'features/shows/logic/show_cubit.dart';
import 'features/notifications/data/notification_repository.dart';
import 'features/notifications/logic/notification_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const VendorApp());
}

class VendorApp extends StatelessWidget {
  const VendorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ShowCubit(ShowRepository())..loadShows(),
        ),
        BlocProvider(
          create: (_) => NotificationCubit(NotificationRepository()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Stadium Arena Vendor',
        theme: AppTheme.lightTheme,
        home: const VendorHomePage(),
      ),
    );
  }
}
