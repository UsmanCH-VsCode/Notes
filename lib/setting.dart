import 'package:db_sqlf_lite/data/local/theme_manager.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Setting extends StatefulWidget {
  // final bool currentTheme;
  // final Function(bool) onThemeChanged;

  // Setting({required this.currentTheme, required this.onThemeChanged});

  @override
  State<Setting> createState() => _SettingState();
}

class _SettingState extends State<Setting> {
  late bool isDarkMode;

  @override
  void initState() {
    super.initState();
    // isDarkMode = widget.currentTheme;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text("Settings"),
      ),
      body: ListView(
        children: [
          // Dark Mode toggle
          ListTile(
            leading: Icon(Icons.dark_mode),
            title: Text("Dark Mode", style: TextStyle(fontSize: 18)),
            trailing: Switch(
              value: themeProvider.themeMode == ThemeMode.dark,
              onChanged: (value) {
                themeProvider.toggleTheme(value);
              },
            ),
          ),

          // Example: Future option - Notifications
          // ListTile(
          //   leading: Icon(Icons.notifications),
          //   title: Text("Notifications", style: TextStyle(fontSize: 18)),
          //   trailing: Switch(
          //     value: false,
          //     onChanged: (value) {},
          //   ),
          // ),
        ],
      ),
    );
  }
}
