import 'package:db_sqlf_lite/data/local/theme_manager.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'homepage.dart';
// import 'setting.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();       // these lines update the main function to use ThemeProvider

  final themeProvider = ThemeProvider();
  themeProvider.loadTheme(); // load saved theme
  runApp(
    ChangeNotifierProvider(
      create: (_) => themeProvider,
      child: MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Notes App',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: themeProvider.themeMode,        // ← saved theme applied here
      home: Homepage(),
    );
  }
}
