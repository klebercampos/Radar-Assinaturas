import 'package:flutter/material.dart';

import '../services/app_controller.dart';
import '../theme/app_theme.dart';
import 'premium_paywall_dialog.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.controller,
    required this.selectedIndex,
    required this.onSelect,
  });

  final AppController controller;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  static const _items = [
    (Icons.grid_view_rounded, 'Dashboard'),
    (Icons.credit_card_outlined, 'Assinaturas'),
    (Icons.filter_alt_outlined, 'Antes da Cobrança'),
    (Icons.notifications_outlined, 'Alertas'),
    (Icons.savings_outlined, 'Economia'),
    (Icons.settings_outlined, 'Ajustes'),
  ];

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.radar, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Radar',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: _items.length,
                itemBuilder: (context, index) {
                  final item = _items[index];
                  final selected = index == selectedIndex;
                  final isPremiumItem = index == 2;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    child: ListTile(
                      selected: selected,
                      selectedTileColor: AppColors.kpiMonthlyBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      leading: Icon(
                        item.$1,
                        color: selected
                            ? AppColors.primaryGreen
                            : AppColors.textMuted,
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.$2,
                              style: TextStyle(
                                fontWeight:
                                    selected ? FontWeight.w700 : FontWeight.w500,
                                color: selected
                                    ? AppColors.primaryGreen
                                    : AppColors.textDark,
                              ),
                            ),
                          ),
                          if (isPremiumItem && !controller.isPremium)
                            const Icon(
                              Icons.lock_outline,
                              size: 16,
                              color: AppColors.textMuted,
                            ),
                        ],
                      ),
                      onTap: () {
                        Navigator.of(context).pop();
                        onSelect(index);
                      },
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              child: _PlanFooterCard(controller: controller),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanFooterCard extends StatelessWidget {
  const _PlanFooterCard({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final premium = controller.isPremium;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: premium ? AppColors.kpiMonthlyBg : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                premium ? Icons.workspace_premium : Icons.person_outline,
                color: premium ? AppColors.primaryGreen : AppColors.textMuted,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  premium
                      ? 'Radar Premium Ativo'
                      : 'Plano Gratuito — Até 5 assinaturas',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: premium ? AppColors.primaryGreen : AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
          if (!premium) ...[
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => showPremiumPaywall(context, controller),
              child: const Text('Fazer Upgrade'),
            ),
          ],
        ],
      ),
    );
  }
}
