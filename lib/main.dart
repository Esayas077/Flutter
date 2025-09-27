import 'package:flutter/material.dart';
import 'package:mini_delivery_tracker/components/auth_provider.dart';
import 'package:mini_delivery_tracker/pages/login_page.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(MultiProvider(providers: [ChangeNotifierProvider(create: (_) => AuthProvider())], child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, title: 'My Deliveries', home: LoginPage());
  }
}
