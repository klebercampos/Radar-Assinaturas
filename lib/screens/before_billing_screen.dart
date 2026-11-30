import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/subscription_model.dart';
import '../services/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/premium_paywall_dialog.dart';

class BeforeBillingScreen extends StatelessWidget {
  const BeforeBillingScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    if (!controller.isPremium) {
      return _LockedView(
        onUnlock: () => showPremiumPaywall(
          context,
          controller,
          reason: 'Desbloqueie o radar de cobranças e o detector de desperdício.',
        ),
      );
    }

    final upcoming = controller.upcomingBillings(days: 7);
    final waste = controller.wasteCandidates();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        const Text(
          'Antes da Cobrança',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        const Text(
          'Radar Premium · próximos 7 dias',
          style: TextStyle(color: AppColors.textMuted),
        ),
        const SizedBox(height: 20),
        const Text(
          'Cobranças próximas',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        if (upcoming.isEmpty)
          _EmptyBox(text: 'Nenhuma cobrança nos próximos 7 dias.')
        else
          ...upcoming.map((sub) => _BillingTile(sub: sub)),
        const SizedBox(height: 24),
        const Text(
          'Detector de Desperdício',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'Assinaturas marcadas como Desperdício ou Opcional',
          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
        const SizedBox(height: 10),
        if (waste.isEmpty)
          _EmptyBox(text: 'Nenhum desperdício detectado. Bom trabalho!')
        else
          ...waste.map(
            (sub) => _WasteTile(
              sub: sub,
              kind: controller.kindForSubscription(sub),
              onGenerate: () => _showCancelMessage(context, sub),
            ),
          ),
      ],
    );
  }

  Future<void> _showCancelMessage(BuildContext context, Subscription sub) async {
    final text = controller.cancellationMessage(sub);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Cancelar ${sub.name}'),
        content: SingleChildScrollView(child: SelectableText(text)),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: text));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Mensagem copiada.')),
              );
            },
            child: const Text('Copiar mensagem'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }
}

class _LockedView extends StatelessWidget {
  const _LockedView({required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.kpiMonthlyBg,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.lock_outline,
                size: 36,
                color: AppColors.primaryGreen,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Recurso Premium',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text(
              'Esta funcionalidade está disponível apenas no plano premium.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, height: 1.4),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onUnlock,
              child: const Text('Desbloquear agora'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyBox extends StatelessWidget {
  const _EmptyBox({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Text(text, style: const TextStyle(color: AppColors.textMuted)),
    );
  }
}

class _BillingTile extends StatelessWidget {
  const _BillingTile({required this.sub});
  final Subscription sub;

  @override
  Widget build(BuildContext context) {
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
                Text(sub.name,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(
                  'Dia ${sub.billingDay.toString().padLeft(2, '0')} · ${Formatters.countdown(days)}',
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
  }
}

class _WasteTile extends StatelessWidget {
  const _WasteTile({
    required this.sub,
    required this.kind,
    required this.onGenerate,
  });

  final Subscription sub;
  final StatusKind kind;
  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    final label =
        kind == StatusKind.desperdicio ? 'Desperdício' : 'Opcional';
    final color =
        kind == StatusKind.desperdicio ? AppColors.desperdicio : AppColors.opcional;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  sub.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${Formatters.currency(sub.monthlyEquivalent)}/mês · '
            '${Formatters.currency(sub.monthlyEquivalent * 12)}/ano',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: onGenerate,
            icon: const Icon(Icons.content_copy, size: 18),
            label: const Text('Gerar mensagem de cancelamento'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primaryGreen,
              side: const BorderSide(color: AppColors.primaryGreen),
            ),
          ),
        ],
      ),
    );
  }
}
