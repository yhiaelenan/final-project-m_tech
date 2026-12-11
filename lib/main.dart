import 'package:flutter/material.dart';
import 'package:flutter_application_1/features/auth/data/inventory_repository.dart';
import 'package:flutter_application_1/features/auth/logic/inventory_cubit.dart';
import 'package:flutter_application_1/features/auth/precentation/inventory_screen.dart';
import 'package:flutter_application_1/features/auth/precentation/login_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'firebase_options.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/logic/auth_cubit.dart';
import 'features/auth/logic/auth_state.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await Hive.initFlutter();
  await Hive.openBox('products_box');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => AuthCubit(AuthRepository())..checkAuthStatus(),
        ),
        BlocProvider(
          create: (context) => InventoryCubit(InventoryRepository()),
        ),
      ],
      child: MaterialApp(
        
        home: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            if (state is AuthAuthenticated) {
              return const InventoryScreen();
            }
            return const LoginScreen();
          },
        ),
      ),
    );
  }
}