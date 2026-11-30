import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/subscription_model.dart';
import '../services/app_controller.dart';
import '../services/plan_service.dart';
import '../theme/app_theme.dart';
import '../widgets/premium_paywall_dialog.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _code;
  bool _categoriesTab = true;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.controller.profile.name);
    _email = TextEditingController(text: widget.controller.profile.email);
    _code = TextEditingController();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    await widget.controller.updateProfile(
      UserProfile(name: _name.text.trim(), email: _email.text.trim()),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Perfil atualizado.')),
    );
  }

  Future<void> _activateCode() async {
    final ok = await widget.controller.activatePremiumCode(_code.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Radar Premium ativado!' : 'Código inválido.',
        ),
      ),
    );
    if (ok) _code.clear();
  }

  Future<void> _resetFree() async {
    await widget.controller.resetToFree();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Plano resetado para Gratuito.')),
    );
  }

  Future<void> _export() async {
    final json = await widget.controller.exportBackup();
    await Clipboard.setData(ClipboardData(text: json));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Backup JSON copiado para a área de transferência.')),
    );
  }

  Future<void> _import() async {
    final field = TextEditingController();
    final raw = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Importar backup'),
        content: TextField(
          controller: field,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'Cole o JSON do backup aqui',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, field.text),
            child: const Text('Importar'),
          ),
        ],
      ),
    );
    field.dispose();
    if (raw == null || raw.trim().isEmpty) return;
    final ok = await widget.controller.importBackup(raw);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? 'Backup importado.' : 'JSON inválido.')),
    );
  }

  Future<void> _addCategory() async {
    final nameCtrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nova categoria'),
        content: TextField(
          controller: nameCtrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nome'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, nameCtrl.text.trim()),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    if (name == null || name.isEmpty) return;
    await widget.controller.addCategory(
      CategoryItem(
        id: widget.controller.newId(),
        name: name,
        colorValue: 0xFF1F9D63,
      ),
    );
  }

  Future<void> _addStatus() async {
    final nameCtrl = TextEditingController();
    var kind = StatusKind.opcional;
    final result = await showDialog<(String, StatusKind)>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return AlertDialog(
              title: const Text('Novo status'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    autofocus: true,
                    decoration: const InputDecoration(labelText: 'Nome'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<StatusKind>(
                    value: kind,
                    decoration: const InputDecoration(labelText: 'Tipo'),
                    items: const [
                      DropdownMenuItem(
                        value: StatusKind.essencial,
                        child: Text('Essencial'),
                      ),
                      DropdownMenuItem(
                        value: StatusKind.opcional,
                        child: Text('Opcional'),
                      ),
                      DropdownMenuItem(
                        value: StatusKind.desperdicio,
                        child: Text('Desperdício'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setLocal(() => kind = v);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancelar'),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.pop(ctx, (nameCtrl.text.trim(), kind)),
                  child: const Text('Salvar'),
                ),
              ],
            );
          },
        );
      },
    );
    nameCtrl.dispose();
    if (result == null || result.$1.isEmpty) return;
    await widget.controller.addStatus(
      StatusItem(
        id: widget.controller.newId(),
        name: result.$1,
        kind: result.$2,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final premium = c.isPremium;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        const Text(
          'Ajustes',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        const Text(
          'Gerencie sua conta e personalizações',
          style: TextStyle(color: AppColors.textMuted),
        ),
        const SizedBox(height: 20),
        _SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Perfil',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Nome'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _email,
                decoration: const InputDecoration(labelText: 'E-mail'),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _saveProfile,
                child: const Text('Salvar perfil'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _PillTab(
                      label: 'Categorias',
                      selected: _categoriesTab,
                      onTap: () => setState(() => _categoriesTab = true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _PillTab(
                      label: 'Status',
                      selected: !_categoriesTab,
                      onTap: () => setState(() => _categoriesTab = false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _categoriesTab ? _addCategory : _addStatus,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(_categoriesTab ? '+ Nova' : '+ Novo'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryGreen,
                  ),
                ),
              ),
              if (_categoriesTab)
                ...c.categories.map(
                  (cat) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: cat.color.withOpacity(0.2),
                      child: Icon(cat.icon, color: cat.color, size: 18),
                    ),
                    title: Text(cat.name),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: cat.isDefault
                          ? null
                          : () => c.deleteCategory(cat.id),
                    ),
                  ),
                )
              else
                ...c.statuses.map(
                  (st) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: st.backgroundColor,
                      child: Icon(Icons.flag, color: st.color, size: 18),
                    ),
                    title: Text(st.name),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: st.isDefault
                          ? null
                          : () => c.deleteStatus(st.id),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Seu Plano',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: premium
                          ? AppColors.kpiMonthlyBg
                          : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      premium ? 'Premium' : 'Gratuito',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: premium
                            ? AppColors.primaryGreen
                            : AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Radar Premium',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                'R\$ ${PlanService.monthlyPrice.toStringAsFixed(0)} /mês  ·  '
                'R\$ ${PlanService.yearlyPrice.toStringAsFixed(0)} /ano',
                style: const TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 12),
              if (!premium)
                ElevatedButton(
                  onPressed: () => showPremiumPaywall(context, c),
                  child: const Text('Fazer Upgrade'),
                ),
              const SizedBox(height: 12),
              TextField(
                controller: _code,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Código de ativação',
                  hintText: 'RADARPRO2026',
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: _activateCode,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryGreen,
                  side: const BorderSide(color: AppColors.primaryGreen),
                ),
                child: const Text('Ativar código'),
              ),
              if (premium) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _resetFree,
                  child: const Text('Resetar para Gratuito (teste)'),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Backup',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _export,
                icon: const Icon(Icons.upload_outlined),
                label: const Text('Exportar JSON'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _import,
                icon: const Icon(Icons.download_outlined),
                label: const Text('Importar JSON'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: child,
    );
  }
}

class _PillTab extends StatelessWidget {
  const _PillTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryGreen : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(24),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textDark,
          ),
        ),
      ),
    );
  }
}
