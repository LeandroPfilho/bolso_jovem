import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatelessWidget {
  const AppShell({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    final items = [
      ('/', 'Início', Icons.home),
      ('/wallet', 'Carteira', Icons.account_balance_wallet),
      ('/goals', 'Metas', Icons.flag),
      ('/learning', 'Aprender', Icons.school),
      ('/profile', 'Conta', Icons.person),
    ];
    final selectedIndex = items.indexWhere((item) => item.$1 == path);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
        onDestinationSelected: (index) => context.go(items[index].$1),
        destinations: [
          for (final item in items)
            NavigationDestination(icon: Icon(item.$3), label: item.$2),
        ],
      ),
    );
  }
}
