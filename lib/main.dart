// ============================================================================
// File: lib/main.dart
// Purpose: Main entry point for the Pathology Module Flutter Web Application.
// Use: Sets up app theme, responsive layout, and navigation across the 3 screens.
// ============================================================================

import 'package:flutter/material.dart';                  // Flutter Material UI design package
import 'screens/test_master_screen.dart';                // Screen 1: Test Master (Create/List/Search)
import 'screens/test_order_screen.dart';                 // Screen 2: Test Order (Create/List for today)
import 'screens/result_entry_screen.dart';               // Screen 3: Result Entry & Report viewing

// Application main execution entry function
void main() {
  // Ensures Flutter widget engine bindings are properly initialized before running app
  WidgetsFlutterBinding.ensureInitialized();

  // Launches the root widget of the Pathology application
  runApp(const PathologyApp());
}

// Root widget defining application theme and home destination
class PathologyApp extends StatelessWidget {
  const PathologyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pathology Module - Lab Management', // Browser tab / window title
      debugShowCheckedModeBanner: false,          // Disables debug banner in corner

      // Custom Clean Medical Theme configuration
      theme: ThemeData(
        useMaterial3: true,                       // Modern Material Design 3 guidelines
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F4C81),      // Deep Classic Medical Blue
          primary: const Color(0xFF0F4C81),        // Primary brand color
          secondary: const Color(0xFF00897B),      // Medical Teal accent color
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F9FC), // Soft clean off-white background
        cardTheme: const CardThemeData(
          color: Colors.white,                     // Crisp white cards
          elevation: 2,                            // Subtle clean elevation shadow
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F4C81),     // Primary blue app bar
          foregroundColor: Colors.white,           // White title and icons
          elevation: 2,
        ),
      ),

      // Initial landing screen
      home: const MainNavigationScreen(),
    );
  }
}

// Navigation screen that manages switching between the 3 core screens
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  // Tracks currently active tab index (0 = Test Master, 1 = Orders, 2 = Results)
  int _currentIndex = 0;

  // List of the 3 deliverable screens matching the assignment scope
  final List<Widget> _screens = const [
    TestMasterScreen(),  // Screen 1: Test Master Setup
    TestOrderScreen(),   // Screen 2: Test Order / Lab Request
    ResultEntryScreen(), // Screen 3: Result Entry (Simple) & Reports
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Top Application Bar
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.local_hospital, color: Colors.white), // Medical lab icon
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Pathology Lab Module',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                Text(
                  'Test Master • Lab Requests • Result Entry',
                  style: TextStyle(fontSize: 11, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
      ),

      // Center container with max width constraint for optimized web layout
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000), // Keeps web UI readable and elegant
          child: IndexedStack(
            index: _currentIndex, // Preserves state of each screen while switching tabs
            children: _screens,
          ),
        ),
      ),

      // Bottom Navigation Bar for switching between the 3 screens
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _currentIndex = index; // Updates current tab index on click
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.biotech_outlined),
            selectedIcon: Icon(Icons.biotech),
            label: '1. Test Master', // Screen 1
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: '2. Test Orders', // Screen 2
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_turned_in_outlined),
            selectedIcon: Icon(Icons.assignment_turned_in),
            label: '3. Result Entry', // Screen 3
          ),
        ],
      ),
    );
  }
}
