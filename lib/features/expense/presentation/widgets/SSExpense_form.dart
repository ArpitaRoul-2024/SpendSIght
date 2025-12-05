import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/SSConstants.dart';
import '../screens/SSTransaction_screen.dart';

class  bottomNavigationbar extends StatefulWidget {
  const  bottomNavigationbar({super.key});

  @override
  State< bottomNavigationbar> createState() => _BottomNavigationBarState();
}

class _BottomNavigationBarState extends State< bottomNavigationbar>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  late AnimationController _controller;
  late Animation<double> _animation;
  final List<Widget> _screens = [
    const TransactionScreen(),
    const StatsScreen(),
    const AccountScreen(),
    const MoreScreen(),
  ];
  final List<Map<String, String>> _imagePaths = [
    {
      'selected': 'assets/icons/transaction_1.png',
      'unselected': 'assets/icons/transaction.png',
    },
    {
      'selected': 'assets/icons/statistic_1.png',
      'unselected': 'assets/icons/statistic.png',
    },
    {
      'selected': 'assets/icons/coins_1.png',
      'unselected': 'assets/icons/coins.png',
    },
    {
      'selected': 'assets/icons/application_2.png',
      'unselected': 'assets/icons/application.png',
    },
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _controller.forward().then((_) => _controller.reverse());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: AppColors.primaryRed,
        unselectedItemColor: AppColors.grey,
        showUnselectedLabels: true,
        items: List.generate(_imagePaths.length, (index) {
          final imagePath = _selectedIndex == index
              ? _imagePaths[index]['selected']!
              : _imagePaths[index]['unselected']!;
          return BottomNavigationBarItem(
            icon: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _selectedIndex == index ? _animation.value : 1.0,
                  child: Image.asset(
                    imagePath,
                    width: 25,
                    height: 25,

                  ),
                );
              },
            ),
            label: ['Trans.', 'Stats', 'Accounts', 'More',][index],
          );
        }),
      ),
    );
  }
}

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const Text("Statistics Screen"),
    );
  }
}

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const Text("Accounts Screen"),
    );
  }
}

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const Text("More Screen"),
    );
  }
}