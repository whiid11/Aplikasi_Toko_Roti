import 'package:flutter/material.dart';
import 'package:project/screens/cart_screen.dart';
import 'package:project/screens/catalog_screen.dart';
import 'package:project/screens/orders_screen.dart';
import 'package:project/screens/profil_screen.dart';
import 'package:project/state/app_state.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  void _switchTab(int index) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final cartCount = state.cartItemCount;
    final activeOrders = state.activeOrderCount;

    final pages = [
      CatalogScreen(onOpenCart: () => _switchTab(1)),
      CartScreen(
        onBrowseMenu: () => _switchTab(0),
        onOrderCreated: () => _switchTab(2),
      ),
      OrdersScreen(
        onBrowseMenu: () => _switchTab(0),
        onOpenCart: () => _switchTab(1),
      ),
      ProfilScreen(onOpenOrders: () => _switchTab(2)),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _switchTab,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront_rounded),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_bag_rounded),
            ),
            label: 'Keranjang',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: activeOrders > 0,
              label: Text('$activeOrders'),
              child: const Icon(Icons.receipt_long_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: activeOrders > 0,
              label: Text('$activeOrders'),
              child: const Icon(Icons.receipt_long_rounded),
            ),
            label: 'Pesanan',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
