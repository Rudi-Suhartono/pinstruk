import 'package:flutter/material.dart';
import 'package:pinstruk/screens/history_screen.dart';
import 'package:pinstruk/screens/home_screen.dart';

class MyApp extends StatelessWidget{
  const MyApp({
    super.key
  });
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PinStruk',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color.fromARGB(255, 244, 227, 203), //255, 249, 242, 240
        colorScheme: const ColorScheme.light(
          primary: Color.fromARGB(255, 0, 0, 0),
          surface: Color.fromARGB(255, 246, 240, 238),
          surfaceContainerLow: Color.fromARGB(255, 249, 242, 240), //255, 244, 233, 224
          surfaceContainer: Color.fromARGB(255, 249, 242, 240),
          surfaceContainerHigh: Color.fromARGB(255, 249, 242, 240),
        )
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF4998FF),
          surface: Color(0xFF1C1C1C),
          surfaceContainerLow: Color(0xFF222222),
          surfaceContainer: Color(0xFF2A2A2A), 
          surfaceContainerHigh: Color(0xFF333333),
        ),
      ),
      themeMode: ThemeMode.light,
      home: MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({
    super.key,
  });

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomeScreen(),
    HistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Home'),),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: cs.surfaceContainer,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home'
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Stats'
          ),
        ],
      ),
    );
  }
}
