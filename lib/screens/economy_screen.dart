import 'package:flutter/material.dart';

import '../models/subscription_model.dart';
import '../services/app_controller.dart';
import '../theme/app_theme.dart';

class EconomyScreen extends StatelessWidget {
  const EconomyScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final monthly = controller.monthlySpend;
    final yearly = controller.yearlyProjection;
    final daily = controller.dailySpend;
    final waste = controller.activeSubscriptions.where((s) {
      final kind = controller.kindForSubscription(s);
      return kind == StatusKind.desperdicio || kind == StatusKind.opcional;
    }).toList()
      ..sort((a, b) => b.monthlyEquivalent.compareTo(a.monthlyEquivalent));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        const Text(
          'Economia',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        const Text(
          'Descubra quanto você pode economizar',
          style: TextStyle(color: AppColors.textMuted),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.darkImpactCard,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Impacto Financeiro',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _DarkMetric(
                      label: 'Gasto Mensal',
                      value: Formatters.currency(monthly),
                    ),
                  ),
                  Expanded(
                    child: _DarkMetric(
                      label: 'Gasto Anual',
                      value: Formatters.currency(yearly),
                    ),
                  ),
                  Expanded(
                    child: _DarkMetric(
                      label: 'Por Dia',
                      value: Formatters.currency(daily),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb_outline,
                        color: Color(0xFFFBBF24), size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Custo anual total: ${Formatters.currency(yearly)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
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
          'Possíveis Desperdícios',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'Projeção de economia se cancelar',
          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
        const SizedBox(height: 12),
        if (waste.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: const Text(
              'Nenhuma assinatura marcada como Opcional ou Desperdício.',
              style: TextStyle(color: AppColors.textMuted),
            ),
          )
        else
          ...waste.map((sub) {
            final m = sub.monthlyEquivalent;
            final kind = controller.kindForSubscription(sub);
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          sub.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        kind == StatusKind.desperdicio
                            ? 'Desperdício'
                            : 'Opcional',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: kind == StatusKind.desperdicio
                              ? AppColors.desperdicio
                              : AppColors.opcional,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _SaveChip(
                          label: '1 mês',
                          value: Formatters.currency(m),
                        ),
                      ),
                      Expanded(
                        child: _SaveChip(
                          label: '1 ano',
                          value: Formatters.currency(m * 12),
                        ),
                      ),
                      Expanded(
                        child: _SaveChip(
                          label: '5 anos',
                          value: Formatters.currency(m * 12 * 5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _DarkMetric extends StatelessWidget {
  const _DarkMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.65),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SaveChip extends StatelessWidget {
  const _SaveChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.primaryGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
