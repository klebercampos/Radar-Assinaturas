import 'package:flutter/material.dart';

import '../services/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import 'alerts_screen.dart';
import 'before_billing_screen.dart';
import 'dashboard_screen.dart';
import 'economy_screen.dart';
import 'settings_screen.dart';
import 'subscriptions_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final AppController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final index = controller.currentNavIndex;
        return Scaffold(
          key: _scaffoldKey,
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
            title: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryGreen,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.radar, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Radar',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          drawer: AppDrawer(
            controller: controller,
            selectedIndex: index,
            onSelect: controller.setNavIndex,
          ),
          body: IndexedStack(
            index: index,
            children: [
              DashboardScreen(controller: controller),
              SubscriptionsScreen(controller: controller),
              BeforeBillingScreen(controller: controller),
              AlertsScreen(controller: controller),
              EconomyScreen(controller: controller),
              SettingsScreen(controller: controller),
            ],
          ),
        );
      },
    );
  }
}
