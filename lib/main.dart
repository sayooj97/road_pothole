import 'package:flutter/material.dart';
import 'reportPage.dart';
import 'map.dart';


void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final Color primaryColor = Color(0xFF591527); // Deep burgundy
  final Color accentColor = Color(0xFFF2C777); // Warm gold

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pothole App',
      theme: ThemeData(
        primaryColor: primaryColor,
        scaffoldBackgroundColor: Colors.white, // White background
        colorScheme: ColorScheme.fromSwatch().copyWith(
          secondary: accentColor,
        ),
        textTheme: TextTheme(
          bodyLarge: TextStyle(fontSize: 18.0),
        ),
      ),
      home: MainPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainPage extends StatefulWidget {
  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  static final List<Widget> _pages = <Widget>[
    // HomePage(),
    MapPage(), // Assuming you have a MapPage widget
    ProfilePage(),
    ReportPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  final List<BottomNavigationBarItem> _navItems = [
    // BottomNavigationBarItem(
    //   icon: Icon(Icons.home),
    //   label: 'Home',
    // ),
    BottomNavigationBarItem(
      icon: Icon(Icons.map),
      label: 'Map',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.add_location_alt),
      label: 'Report',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.person),
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Smart Pothole Reporter'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: _navItems,
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).colorScheme.secondary,
        unselectedItemColor: Colors.black,
        onTap: _onItemTapped,
      ),
    );
  }
}
// class HomePage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Center(child: Text('Welcome to Home Page'));
//   }
// }

// class ReportPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Center(child: Text('Report a Pothole Here'));
//   }
// }

class ProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Your Profile Details'));
  }
}
// class MapPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Center(child: Text('Map Page - Coming Soon!'));
//   }
// }
