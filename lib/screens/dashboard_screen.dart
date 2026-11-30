import 'package:flutter/material.dart';

import '../models/subscription_model.dart';
import '../services/app_controller.dart';
import '../services/plan_service.dart';
import '../theme/app_theme.dart';
import '../widgets/category_donut_chart.dart';
import '../widgets/premium_paywall_dialog.dart';
import 'subscription_form_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final name = controller.profile.name;
    final monthly = controller.monthlySpend;
    final yearly = controller.yearlyProjection;
    final activeCount = controller.activeSubscriptions.length;
    final byCat = controller.spendByCategory();
    final byStatus = controller.spendByStatusKind();
    final upcoming = controller.upcomingBillings(days: 30).take(5).toList();

    final palette = [
      AppColors.primaryGreen,
      AppColors.kpiYearlyIcon,
      AppColors.kpiActiveIcon,
      AppColors.kpiImpactIcon,
      AppColors.opcional,
      const Color(0xFF06B6D4),
    ];

    var colorIndex = 0;
    final slices = byCat.entries.map((e) {
      final color = palette[colorIndex % palette.length];
      colorIndex++;
      return CategorySlice(label: e.key, value: e.value, color: color);
    }).toList();

    final totalStatus = byStatus.values.fold(0.0, (s, e) => s + e.amount);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Text(
          'Olá, $name 👋',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        const Text(
          'Aqui está o resumo das suas assinaturas',
          style: TextStyle(color: AppColors.textMuted),
        ),
        const SizedBox(height: 20),
        _KpiCard(
          label: 'TOTAL MENSAL',
          value: Formatters.currency(monthly),
          background: AppColors.kpiMonthlyBg,
          icon: Icons.credit_card,
          iconColor: AppColors.primaryGreen,
        ),
        const SizedBox(height: 10),
        _KpiCard(
          label: 'PROJEÇÃO ANUAL',
          value: Formatters.currency(yearly),
          background: AppColors.kpiYearlyBg,
          icon: Icons.trending_up,
          iconColor: AppColors.kpiYearlyIcon,
        ),
        const SizedBox(height: 10),
        _KpiCard(
          label: 'ASSINATURAS ATIVAS',
          value: '$activeCount',
          background: AppColors.kpiActiveBg,
          icon: Icons.layers_outlined,
          iconColor: AppColors.kpiActiveIcon,
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.kpiImpactBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.arrow_downward,
                  color: AppColors.kpiImpactIcon,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'IMPACTO FINANCEIRO',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Você está gastando ${Formatters.currency(monthly)}/mês. '
                      'Isso representa ${Formatters.currency(yearly)} por ano.',
                      style: const TextStyle(
                        color: AppColors.kpiImpactValue,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        const Text(
          'Gastos por Categoria',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: CategoryDonutChart(slices: slices),
        ),
        const SizedBox(height: 28),
        const Text(
          'Análise por Status',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            children: [
              _StatusBar(
                label: 'Essencial',
                count: byStatus[StatusKind.essencial]!.count,
                amount: byStatus[StatusKind.essencial]!.amount,
                total: totalStatus,
                color: AppColors.essencial,
              ),
              const SizedBox(height: 14),
              _StatusBar(
                label: 'Opcional',
                count: byStatus[StatusKind.opcional]!.count,
                amount: byStatus[StatusKind.opcional]!.amount,
                total: totalStatus,
                color: AppColors.opcional,
              ),
              const SizedBox(height: 14),
              _StatusBar(
                label: 'Desperdício',
                count: byStatus[StatusKind.desperdicio]!.count,
                amount: byStatus[StatusKind.desperdicio]!.amount,
                total: totalStatus,
                color: AppColors.desperdicio,
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        const Text(
          'Próximas Cobranças',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        if (upcoming.isEmpty)
          const Text(
            'Nenhuma cobrança nos próximos 30 dias.',
            style: TextStyle(color: AppColors.textMuted),
          )
        else
          ...upcoming.map((sub) {
            final days = sub.daysUntilBilling();
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sub.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Dia ${sub.billingDay.toString().padLeft(2, '0')} · '
                          '${Formatters.countdown(days)}',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    Formatters.currency(sub.amount),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            );
          }),
        const SizedBox(height: 28),
        const Text(
          'Ações Rápidas',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        _QuickAction(
          icon: Icons.add_circle_outline,
          title: 'Nova Assinatura',
          subtitle: 'Adicione manualmente',
          onTap: () => _openNew(context),
        ),
        const SizedBox(height: 8),
        _QuickAction(
          icon: Icons.notifications_outlined,
          title: 'Ver Alertas',
          subtitle: 'Cobranças próximas',
          onTap: () => controller.setNavIndex(3),
        ),
        const SizedBox(height: 8),
        _QuickAction(
          icon: Icons.savings_outlined,
          title: 'Ver Economia',
          subtitle: 'Quanto pode economizar',
          onTap: () => controller.setNavIndex(4),
        ),
      ],
    );
  }

  Future<void> _openNew(BuildContext context) async {
    if (!controller.planService
        .canAddSubscription(controller.activeSubscriptions.length)) {
      await showPremiumPaywall(
        context,
        controller,
        reason:
            'O plano gratuito permite até ${PlanService.freeSubscriptionLimit} assinaturas. Faça upgrade para adicionar mais.',
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SubscriptionFormScreen(controller: controller),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.background,
    required this.icon,
    required this.iconColor,
  });

  final String label;
  final String value;
  final Color background;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({
    required this.label,
    required this.count,
    required this.amount,
    required this.total,
    required this.color,
  });

  final String label;
  final int count;
  final double amount;
  final double total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ratio = total > 0 ? (amount / total).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$label ($count)',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              '${Formatters.currency(amount)}/mês',
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: const Color(0xFFF3F4F6),
            color: color,
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.kpiMonthlyBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primaryGreen),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
