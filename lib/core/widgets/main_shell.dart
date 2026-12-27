import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: ImageIcon(AssetImage('assets/icons/choreo.png')),
            label: 'Choreo',
          ),
          NavigationDestination(
            icon: ImageIcon(AssetImage('assets/icons/steps.png')),
            label: 'Kroki',
          ),
          NavigationDestination(
            icon: ImageIcon(AssetImage('assets/icons/multisport.png')),
            label: 'KTT',
          ),
        ],
      ),
    );
  }
}
