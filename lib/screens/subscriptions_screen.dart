import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/subscription_model.dart';
import '../services/app_controller.dart';
import '../services/plan_service.dart';
import '../theme/app_theme.dart';
import '../widgets/premium_paywall_dialog.dart';
import 'subscription_form_screen.dart';

class SubscriptionsScreen extends StatelessWidget {
  const SubscriptionsScreen({super.key, required this.controller});

  final AppController controller;

  Future<void> _add(BuildContext context) async {
    if (!controller.planService
        .canAddSubscription(controller.activeSubscriptions.length)) {
      await showPremiumPaywall(
        context,
        controller,
        reason:
            'O plano gratuito permite até ${PlanService.freeSubscriptionLimit} assinaturas.',
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SubscriptionFormScreen(controller: controller),
      ),
    );
  }

  Future<void> _edit(BuildContext context, Subscription sub) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SubscriptionFormScreen(
          controller: controller,
          existing: sub,
        ),
      ),
    );
  }

  Future<void> _changeStatus(BuildContext context, Subscription sub) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Alterar Status',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
              ),
              ...controller.statuses.map(
                (s) => ListTile(
                  leading: CircleAvatar(
                    backgroundColor: s.backgroundColor,
                    radius: 10,
                    child: CircleAvatar(backgroundColor: s.color, radius: 5),
                  ),
                  title: Text(s.name),
                  onTap: () => Navigator.pop(ctx, s.id),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (selected != null) {
      await controller.changeStatus(sub.id, selected);
    }
  }

  Future<void> _cancelText(BuildContext context, Subscription sub) async {
    if (!controller.isPremium) {
      await showPremiumPaywall(
        context,
        controller,
        reason:
            'O gerador de mensagem de cancelamento é exclusivo do Radar Premium.',
      );
      return;
    }
    final text = controller.cancellationMessage(sub);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Mensagem de Cancelamento'),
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
            child: const Text('Copiar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleLifecycle(Subscription sub) async {
    if (sub.isActive) {
      await controller.markCanceled(sub.id);
    } else {
      if (!controller.planService
          .canAddSubscription(controller.activeSubscriptions.length)) {
        return;
      }
      await controller.reactivate(sub.id);
    }
  }

  Future<void> _delete(BuildContext context, Subscription sub) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir assinatura'),
        content: Text('Remover "${sub.name}" permanentemente?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (ok == true) await controller.deleteSubscription(sub.id);
  }

  @override
  Widget build(BuildContext context) {
    final active = controller.activeSubscriptions.length;
    final canceled = controller.canceledSubscriptions.length;
    final items = [...controller.subscriptions]
      ..sort((a, b) {
        if (a.isCanceled != b.isCanceled) return a.isCanceled ? 1 : -1;
        return a.name.compareTo(b.name);
      });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Assinaturas',
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '$active ativas · $canceled canceladas',
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              Material(
                color: AppColors.primaryGreen,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: () => _add(context),
                  borderRadius: BorderRadius.circular(12),
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(Icons.add, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: items.isEmpty
              ? const Center(
                  child: Text(
                    'Nenhuma assinatura cadastrada.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final sub = items[index];
                    final cat = controller.categoryById(sub.categoryId);
                    final status = controller.statusById(sub.statusId);
                    return Opacity(
                      opacity: sub.isCanceled ? 0.55 : 1,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: (cat?.color ?? AppColors.textMuted)
                                    .withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                cat?.icon ?? Icons.apps,
                                color: cat?.color ?? AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    sub.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: cat?.color ??
                                              AppColors.textMuted,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          cat?.name ?? '—',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textMuted,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      if (status != null)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: status.backgroundColor,
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            status.name,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: status.color,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${Formatters.currency(sub.amount)} · Dia ${sub.billingDay.toString().padLeft(2, '0')}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (value) async {
                                switch (value) {
                                  case 'edit':
                                    await _edit(context, sub);
                                  case 'status':
                                    await _changeStatus(context, sub);
                                  case 'cancel_text':
                                    await _cancelText(context, sub);
                                  case 'toggle':
                                    await _toggleLifecycle(sub);
                                  case 'delete':
                                    await _delete(context, sub);
                                }
                              },
                              itemBuilder: (_) => [
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Editar'),
                                ),
                                const PopupMenuItem(
                                  value: 'status',
                                  child: Text('Alterar Status'),
                                ),
                                const PopupMenuItem(
                                  value: 'cancel_text',
                                  child: Text('Gerar Texto de Cancelamento'),
                                ),
                                PopupMenuItem(
                                  value: 'toggle',
                                  child: Text(
                                    sub.isActive
                                        ? 'Marcar como Cancelada'
                                        : 'Reativar',
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Excluir'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
