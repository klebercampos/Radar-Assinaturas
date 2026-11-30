import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/subscription_model.dart';
import '../services/app_controller.dart';

class SubscriptionFormScreen extends StatefulWidget {
  const SubscriptionFormScreen({
    super.key,
    required this.controller,
    this.existing,
  });

  final AppController controller;
  final Subscription? existing;

  @override
  State<SubscriptionFormScreen> createState() => _SubscriptionFormScreenState();
}

class _SubscriptionFormScreenState extends State<SubscriptionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _amount;
  late final TextEditingController _notes;
  late final TextEditingController _cancelLink;
  late BillingCycle _cycle;
  late int _billingDay;
  late String _categoryId;
  late String _statusId;
  late int _alertDays;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _amount = TextEditingController(
      text: e != null ? e.amount.toStringAsFixed(2).replaceAll('.', ',') : '',
    );
    _notes = TextEditingController(text: e?.notes ?? '');
    _cancelLink = TextEditingController(text: e?.cancelLink ?? '');
    _cycle = e?.cycle ?? BillingCycle.monthly;
    _billingDay = e?.billingDay ?? DateTime.now().day.clamp(1, 28);
    _categoryId = e?.categoryId ??
        (widget.controller.categories.isNotEmpty
            ? widget.controller.categories.first.id
            : 'cat_outros');
    _statusId = e?.statusId ??
        (widget.controller.statuses.isNotEmpty
            ? widget.controller.statuses.first.id
            : 'st_opcional');
    _alertDays = e?.alertDays ?? 3;
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _notes.dispose();
    _cancelLink.dispose();
    super.dispose();
  }

  double? _parseAmount(String raw) {
    final cleaned = raw.trim().replaceAll('R\$', '').replaceAll('.', '').replaceAll(',', '.');
    return double.tryParse(cleaned);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = _parseAmount(_amount.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe um valor válido.')),
      );
      return;
    }

    setState(() => _saving = true);
    final draft = Subscription(
      id: widget.existing?.id ?? widget.controller.newId(),
      name: _name.text.trim(),
      amount: amount,
      cycle: _cycle,
      billingDay: _billingDay,
      categoryId: _categoryId,
      statusId: _statusId,
      alertDays: _alertDays,
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      cancelLink:
          _cancelLink.text.trim().isEmpty ? null : _cancelLink.text.trim(),
      lifecycle: widget.existing?.lifecycle ?? SubscriptionLifecycle.active,
      canceledAt: widget.existing?.canceledAt,
    );

    if (widget.existing == null) {
      final ok = await widget.controller.addSubscription(draft);
      if (!ok && mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Limite do plano gratuito atingido.'),
          ),
        );
        return;
      }
    } else {
      await widget.controller.updateSubscription(draft);
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Editar Assinatura' : 'Nova Assinatura'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Nome do serviço'),
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Informe o nome' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amount,
              decoration: const InputDecoration(
                labelText: 'Valor (R\$)',
                hintText: '0,00',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Informe o valor';
                if (_parseAmount(v) == null) return 'Valor inválido';
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<BillingCycle>(
              value: _cycle,
              decoration: const InputDecoration(labelText: 'Ciclo'),
              items: const [
                DropdownMenuItem(
                  value: BillingCycle.monthly,
                  child: Text('Mensal'),
                ),
                DropdownMenuItem(
                  value: BillingCycle.yearly,
                  child: Text('Anual'),
                ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _cycle = v);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: _billingDay,
              decoration: const InputDecoration(labelText: 'Dia da cobrança'),
              items: List.generate(
                31,
                (i) => DropdownMenuItem(
                  value: i + 1,
                  child: Text('Dia ${i + 1}'),
                ),
              ),
              onChanged: (v) {
                if (v != null) setState(() => _billingDay = v);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _categoryId,
              decoration: const InputDecoration(labelText: 'Categoria'),
              items: widget.controller.categories
                  .map(
                    (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _categoryId = v);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _statusId,
              decoration: const InputDecoration(labelText: 'Status'),
              items: widget.controller.statuses
                  .map(
                    (s) => DropdownMenuItem(value: s.id, child: Text(s.name)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _statusId = v);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: _alertDays,
              decoration:
                  const InputDecoration(labelText: 'Antecedência do alerta'),
              items: const [
                DropdownMenuItem(value: 1, child: Text('1 dia antes')),
                DropdownMenuItem(value: 3, child: Text('3 dias antes')),
                DropdownMenuItem(value: 7, child: Text('7 dias antes')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _alertDays = v);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              decoration: const InputDecoration(
                labelText: 'Observações',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _cancelLink,
              decoration: const InputDecoration(
                labelText: 'Link / caminho de cancelamento',
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Salvando...' : 'Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
