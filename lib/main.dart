import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab1/di/service_locator.dart';
import 'package:lab1/domain/repositories/i_auth_repository.dart';
import 'package:lab1/logic/auth/auth_cubit.dart';
import 'package:lab1/logic/plants/plants_cubit.dart';
import 'package:lab1/ui/screens/dashboard_screen.dart';
import 'package:lab1/ui/screens/login_screen.dart';
import 'package:lab1/ui/screens/profile_screen.dart';
import 'package:lab1/ui/screens/registration_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupLocator();
  final savedEmail = await sl<IAuthRepository>().getCurrentEmail();
  runApp(SmartPlantApp(isLoggedIn: savedEmail != null));
}

class SmartPlantApp extends StatelessWidget {
  final bool isLoggedIn;

  const SmartPlantApp({required this.isLoggedIn, super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (_) {
            final cubit = sl<AuthCubit>();
            if (isLoggedIn) cubit.loadProfile();
            return cubit;
          },
        ),
        BlocProvider<PlantsCubit>(create: (_) => sl<PlantsCubit>()..init()),
      ],
      child: MaterialApp(
        title: 'Smart Plant Care',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
          useMaterial3: true,
        ),
        initialRoute: isLoggedIn ? '/dashboard' : '/login',
        routes: {
          '/login': (_) => const LoginScreen(),
          '/register': (_) => const RegistrationScreen(),
          '/dashboard': (_) => const DashboardScreen(),
          '/profile': (_) => const ProfileScreen(),
        },
      ),
    );
  }
}
