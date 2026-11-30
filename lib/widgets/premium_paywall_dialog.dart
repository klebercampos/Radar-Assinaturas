import 'package:flutter/material.dart';

import '../services/app_controller.dart';
import '../services/plan_service.dart';
import '../theme/app_theme.dart';

Future<bool?> showPremiumPaywall(
  BuildContext context,
  AppController controller, {
  String? reason,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => PremiumPaywallDialog(
      controller: controller,
      reason: reason,
    ),
  );
}

class PremiumPaywallDialog extends StatefulWidget {
  const PremiumPaywallDialog({
    super.key,
    required this.controller,
    this.reason,
  });

  final AppController controller;
  final String? reason;

  @override
  State<PremiumPaywallDialog> createState() => _PremiumPaywallDialogState();
}

class _PremiumPaywallDialogState extends State<PremiumPaywallDialog> {
  bool _yearly = false;
  final _codeController = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _purchase() async {
    setState(() => _busy = true);
    await widget.controller.purchasePremium(yearly: _yearly);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  Future<void> _activateCode() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final ok =
        await widget.controller.activatePremiumCode(_codeController.text);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _busy = false;
        _error = 'Código inválido. Tente novamente.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.cardBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.kpiMonthlyBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.workspace_premium,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Radar Premium',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context, false),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              if (widget.reason != null) ...[
                const SizedBox(height: 8),
                Text(
                  widget.reason!,
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ],
              const SizedBox(height: 16),
              _PlanOption(
                selected: !_yearly,
                title: 'Mensal',
                subtitle: 'R\$ ${PlanService.monthlyPrice.toStringAsFixed(0)} /mês',
                onTap: () => setState(() => _yearly = false),
              ),
              const SizedBox(height: 10),
              _PlanOption(
                selected: _yearly,
                title: 'Anual',
                subtitle:
                    'R\$ ${PlanService.yearlyPrice.toStringAsFixed(0)} /ano — melhor valor',
                onTap: () => setState(() => _yearly = true),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _busy ? null : _purchase,
                child: Text(
                  _yearly
                      ? 'Assinar Anual — R\$ ${PlanService.yearlyPrice.toStringAsFixed(0)}'
                      : 'Assinar Mensal — R\$ ${PlanService.monthlyPrice.toStringAsFixed(0)}',
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Já tem um código?',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _codeController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  hintText: 'Digite o código de ativação',
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 6),
                Text(
                  _error!,
                  style: const TextStyle(color: AppColors.desperdicio, fontSize: 13),
                ),
              ],
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: _busy ? null : _activateCode,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryGreen,
                  side: const BorderSide(color: AppColors.primaryGreen),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Ativar com código'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanOption extends StatelessWidget {
  const _PlanOption({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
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
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primaryGreen : AppColors.cardBorder,
            width: selected ? 2 : 1,
          ),
          color: selected ? AppColors.kpiMonthlyBg : Colors.white,
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? AppColors.primaryGreen : AppColors.textMuted,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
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
          ],
        ),
      ),
    );
  }
}
