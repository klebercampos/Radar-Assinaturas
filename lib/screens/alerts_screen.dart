import 'package:flutter/material.dart';

import '../models/subscription_model.dart';
import '../services/app_controller.dart';
import '../theme/app_theme.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  bool _checking = false;
  String? _feedback;

  Future<void> _verify() async {
    setState(() {
      _checking = true;
      _feedback = null;
    });
    final upcoming = await widget.controller.verifyAlerts();
    if (!mounted) return;
    setState(() {
      _checking = false;
      _feedback = upcoming.isEmpty
          ? 'Tudo em dia! Nenhuma cobrança nos próximos 7 dias.'
          : '${upcoming.length} cobrança${upcoming.length == 1 ? '' : 's'} próxima${upcoming.length == 1 ? '' : 's'} encontrada${upcoming.length == 1 ? '' : 's'}.';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_feedback!)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final upcoming = widget.controller.upcomingBillings(days: 7);
    final subtitle = upcoming.isEmpty
        ? 'Tudo em dia'
        : '${upcoming.length} cobrança${upcoming.length == 1 ? '' : 's'} próxima${upcoming.length == 1 ? '' : 's'}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Alertas',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: _checking ? null : _verify,
              icon: _checking
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.refresh, size: 18),
              label: const Text('Verificar'),
            ),
          ],
        ),
        if (_feedback != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.kpiMonthlyBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _feedback!,
              style: const TextStyle(
                color: AppColors.primaryGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        if (upcoming.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: const Column(
              children: [
                Icon(Icons.check_circle_outline,
                    size: 48, color: AppColors.primaryGreen),
                SizedBox(height: 12),
                Text(
                  'Nenhum alerta no momento',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 4),
                Text(
                  'Toque em Verificar para varrer as próximas cobranças.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ],
            ),
          )
        else
          ...upcoming.map((sub) {
            final days = sub.daysUntilBilling();
            final urgent = days <= 1;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: urgent ? const Color(0xFFFFF7ED) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: urgent ? const Color(0xFFFDBA74) : AppColors.cardBorder,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.notifications_active_outlined,
                    color: urgent ? AppColors.opcional : AppColors.primaryGreen,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sub.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'Dia ${sub.billingDay.toString().padLeft(2, '0')} · '
                          '${Formatters.countdown(days)} · '
                          '${Formatters.currency(sub.amount)}',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
