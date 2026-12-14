import 'package:customer_app/screens/time_slot_selection_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:stadium_shared/stadium_shared.dart';

import 'firebase_options.dart';

// Services
import 'services/auth_service.dart';

// Cubits
import 'cubits/auth/auth_cubit.dart';
import 'cubits/show/show_cubit.dart';
import 'cubits/seat/seat_cubit.dart';

// Screens
import 'screens/auth/auth_gate.dart';
import 'screens/customer_home_screen.dart';
import 'screens/show_details_screen.dart';
import 'screens/time_slot_selection_screen.dart';
import 'screens/seat_selection_screen.dart';
import 'screens/booking/booking_confirmation_screen.dart';

//theme
import '/theme/app_theme.dart';

// fonts
import 'package:google_fonts/google_fonts.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit(AuthService())),
        BlocProvider(create: (_) => ShowCubit()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Stadium Arena Booking',

        theme: AppTheme.lightTheme.copyWith(
          textTheme: GoogleFonts.poppinsTextTheme(
            AppTheme.lightTheme.textTheme,
          ),
        ),
        home: const AuthGate(authenticatedScreen: CustomerHomeScreen()),

        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/home':
              return MaterialPageRoute(
                builder: (_) =>
                    const AuthGate(authenticatedScreen: CustomerHomeScreen()),
              );

            case '/show-details':
              final show = settings.arguments as ShowModel;

              return MaterialPageRoute(
                builder: (_) => ShowDetailsScreen(show: show),
              );

            case '/time-slots':
              final args = settings.arguments as Map;

              final showId = args['showId'] as String;
              final showName = args['showName'] as String;

              return MaterialPageRoute(
                builder: (_) =>
                    TimeSlotSelectionScreen(showId: showId, showName: showName),
              );

            case '/seats':
              final args = settings.arguments as Map;

              final showId = args['showId'] as String;
              final slot = args['slot'] as TimeSlotModel;
              final showName = args['showName'] as String;

              return MaterialPageRoute(
                builder: (_) => SeatSelectionScreen(showId: showId, showName: showName, slot: slot),
              );

            case '/booking-confirmation':
              final args = settings.arguments as Map;

              final showId = args['showId'] as String;
              final slot = args['slot'] as TimeSlotModel;
              final seatCubit = args['seatCubit'] as SeatCubit;
              final showName = args['showName'] as String;

              return MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: seatCubit,
                  child: BookingConfirmationScreen(showId: showId, slot: slot, showName: showName),
                ),
              );

            default:
              return MaterialPageRoute(
                builder: (_) =>
                    const Scaffold(body: Center(child: Text('Page not found'))),
              );
          }
        },
      ),
    );
  }
}
