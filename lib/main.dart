import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:pizza_app/screens/home.dart';
import 'package:pizza_app/screens/login.dart';
import 'package:pizza_app/screens/cart.dart';
import 'package:pizza_app/screens/payment.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pizza App',
      theme: ThemeData(primarySwatch: Colors.red),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),

        '/cart': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map;

          return CartScreen(cartItems: args['cart']);
        },

        '/payment': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map;

          return PaymentScreen(
            cart: args['cart'],
            total: args['total'],
            onConfirm: args['onConfirm'],
          );
        },
      },
    );
  }
}
