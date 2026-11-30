import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/subscription_model.dart';
import 'notification_service.dart';
import 'plan_service.dart';
import 'storage_service.dart';

/// Estado global da aplicação: assinaturas, categorias, status, perfil e plano.
class AppController extends ChangeNotifier {
  AppController({
    StorageService? storage,
    PlanService? planService,
    NotificationService? notifications,
  })  : _storage = storage ?? StorageService(),
        _plan = planService ?? PlanService(),
        _notifications = notifications ?? NotificationService.instance;

  final StorageService _storage;
  final PlanService _plan;
  final NotificationService _notifications;
  final _uuid = const Uuid();

  List<Subscription> _subscriptions = [];
  List<CategoryItem> _categories = [];
  List<StatusItem> _statuses = [];
  UserProfile _profile = UserProfile();
  bool _loading = true;
  int _currentNavIndex = 0;

  List<Subscription> get subscriptions => List.unmodifiable(_subscriptions);
  List<CategoryItem> get categories => List.unmodifiable(_categories);
  List<StatusItem> get statuses => List.unmodifiable(_statuses);
  UserProfile get profile => _profile;
  PlanService get planService => _plan;
  bool get isPremium => _plan.isPremium;
  bool get loading => _loading;
  int get currentNavIndex => _currentNavIndex;

  List<Subscription> get activeSubscriptions =>
      _subscriptions.where((s) => s.isActive).toList();

  List<Subscription> get canceledSubscriptions =>
      _subscriptions.where((s) => s.isCanceled).toList();

  double get monthlySpend =>
      _subscriptions.fold(0.0, (sum, s) => sum + s.monthlyEquivalent);

  double get yearlyProjection => monthlySpend * 12;

  double get dailySpend => monthlySpend / 30;

  Future<void> init() async {
    _loading = true;
    notifyListeners();

    await _plan.load();
    _categories = await _storage.loadCategories();
    _statuses = await _storage.loadStatuses();
    _profile = await _storage.loadProfile();
    _subscriptions = await _storage.loadSubscriptions();

    final seeded = await _storage.isDemoSeeded();
    if (_subscriptions.isEmpty && !seeded) {
      _subscriptions = _buildSeedData();
      await _storage.saveSubscriptions(_subscriptions);
      await _storage.saveCategories(_categories);
      await _storage.saveStatuses(_statuses);
      await _storage.setDemoSeeded(true);
    }

    await _notifications.init();
    await _notifications.rescheduleAll(_subscriptions);

    _loading = false;
    notifyListeners();
  }

  void setNavIndex(int index) {
    _currentNavIndex = index;
    notifyListeners();
  }

  CategoryItem? categoryById(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return _categories.isNotEmpty ? _categories.last : null;
    }
  }

  StatusItem? statusById(String id) {
    try {
      return _statuses.firstWhere((s) => s.id == id);
    } catch (_) {
      return _statuses.isNotEmpty ? _statuses.first : null;
    }
  }

  StatusKind kindForSubscription(Subscription sub) {
    return statusById(sub.statusId)?.kind ?? StatusKind.opcional;
  }

  Map<String, double> spendByCategory() {
    final map = <String, double>{};
    for (final sub in activeSubscriptions) {
      final cat = categoryById(sub.categoryId);
      final key = cat?.name ?? 'Outros';
      map[key] = (map[key] ?? 0) + sub.monthlyEquivalent;
    }
    return map;
  }

  Map<StatusKind, ({int count, double amount})> spendByStatusKind() {
    final map = <StatusKind, ({int count, double amount})>{
      StatusKind.essencial: (count: 0, amount: 0),
      StatusKind.opcional: (count: 0, amount: 0),
      StatusKind.desperdicio: (count: 0, amount: 0),
    };
    for (final sub in activeSubscriptions) {
      final kind = kindForSubscription(sub);
      final prev = map[kind]!;
      map[kind] = (
        count: prev.count + 1,
        amount: prev.amount + sub.monthlyEquivalent,
      );
    }
    return map;
  }

  List<Subscription> upcomingBillings({int days = 30}) {
    final list = activeSubscriptions.where((s) => s.isDueWithinDays(days)).toList()
      ..sort((a, b) => a.daysUntilBilling().compareTo(b.daysUntilBilling()));
    return list;
  }

  List<Subscription> wasteCandidates() {
    return activeSubscriptions
        .where((s) {
          final kind = kindForSubscription(s);
          return kind == StatusKind.desperdicio || kind == StatusKind.opcional;
        })
        .toList()
      ..sort((a, b) => b.monthlyEquivalent.compareTo(a.monthlyEquivalent));
  }

  // ---- Subscriptions CRUD ----

  Future<bool> addSubscription(Subscription draft) async {
    if (!_plan.canAddSubscription(activeSubscriptions.length)) {
      return false;
    }
    _subscriptions = [..._subscriptions, draft];
    await _persistSubs();
    await _notifications.scheduleForSubscription(draft);
    return true;
  }

  Future<void> updateSubscription(Subscription sub) async {
    final index = _subscriptions.indexWhere((s) => s.id == sub.id);
    if (index < 0) return;
    _subscriptions = [..._subscriptions]..[index] = sub;
    await _persistSubs();
    if (sub.isActive) {
      await _notifications.scheduleForSubscription(sub);
    } else {
      await _notifications.cancelForSubscription(sub.id);
    }
  }

  Future<void> deleteSubscription(String id) async {
    _subscriptions = _subscriptions.where((s) => s.id != id).toList();
    await _notifications.cancelForSubscription(id);
    await _persistSubs();
  }

  Future<void> markCanceled(String id) async {
    final sub = _subscriptions.cast<Subscription?>().firstWhere(
          (s) => s?.id == id,
          orElse: () => null,
        );
    if (sub == null) return;
    await updateSubscription(sub.copyWith(
      lifecycle: SubscriptionLifecycle.canceled,
      canceledAt: DateTime.now(),
    ));
  }

  Future<void> reactivate(String id) async {
    if (!_plan.canAddSubscription(activeSubscriptions.length)) {
      return;
    }
    final sub = _subscriptions.cast<Subscription?>().firstWhere(
          (s) => s?.id == id,
          orElse: () => null,
        );
    if (sub == null) return;
    await updateSubscription(sub.copyWith(
      lifecycle: SubscriptionLifecycle.active,
      clearCanceledAt: true,
    ));
  }

  Future<void> changeStatus(String subscriptionId, String statusId) async {
    final sub = _subscriptions.cast<Subscription?>().firstWhere(
          (s) => s?.id == subscriptionId,
          orElse: () => null,
        );
    if (sub == null) return;
    await updateSubscription(sub.copyWith(statusId: statusId));
  }

  String newId() => _uuid.v4();

  // ---- Categories CRUD ----

  Future<void> addCategory(CategoryItem item) async {
    _categories = [..._categories, item];
    await _storage.saveCategories(_categories);
    notifyListeners();
  }

  Future<void> updateCategory(CategoryItem item) async {
    final i = _categories.indexWhere((c) => c.id == item.id);
    if (i < 0) return;
    _categories = [..._categories]..[i] = item;
    await _storage.saveCategories(_categories);
    notifyListeners();
  }

  Future<void> deleteCategory(String id) async {
    if (_categories.length <= 1) return;
    final fallback = _categories.firstWhere((c) => c.id != id).id;
    _categories = _categories.where((c) => c.id != id).toList();
    _subscriptions = _subscriptions
        .map((s) => s.categoryId == id ? s.copyWith(categoryId: fallback) : s)
        .toList();
    await _storage.saveCategories(_categories);
    await _persistSubs();
  }

  // ---- Statuses CRUD ----

  Future<void> addStatus(StatusItem item) async {
    _statuses = [..._statuses, item];
    await _storage.saveStatuses(_statuses);
    notifyListeners();
  }

  Future<void> updateStatus(StatusItem item) async {
    final i = _statuses.indexWhere((s) => s.id == item.id);
    if (i < 0) return;
    _statuses = [..._statuses]..[i] = item;
    await _storage.saveStatuses(_statuses);
    notifyListeners();
  }

  Future<void> deleteStatus(String id) async {
    if (_statuses.length <= 1) return;
    final fallback = _statuses.firstWhere((s) => s.id != id).id;
    _statuses = _statuses.where((s) => s.id != id).toList();
    _subscriptions = _subscriptions
        .map((s) => s.statusId == id ? s.copyWith(statusId: fallback) : s)
        .toList();
    await _storage.saveStatuses(_statuses);
    await _persistSubs();
  }

  // ---- Profile & Plan ----

  Future<void> updateProfile(UserProfile profile) async {
    _profile = profile;
    await _storage.saveProfile(profile);
    notifyListeners();
  }

  Future<bool> activatePremiumCode(String code) async {
    final ok = await _plan.activateWithCode(code);
    notifyListeners();
    return ok;
  }

  Future<void> purchasePremium({required bool yearly}) async {
    await _plan.activatePremium(yearly: yearly);
    notifyListeners();
  }

  Future<void> resetToFree() async {
    await _plan.resetToFree();
    notifyListeners();
  }

  Future<List<Subscription>> verifyAlerts() async {
    final upcoming = await _notifications.checkUpcoming(_subscriptions);
    notifyListeners();
    return upcoming;
  }

  String cancellationMessage(Subscription sub) {
    final link = (sub.cancelLink != null && sub.cancelLink!.isNotEmpty)
        ? '\n\nLink/caminho: ${sub.cancelLink}'
        : '';
    return 'Olá,\n\n'
        'Gostaria de solicitar o cancelamento da minha assinatura '
        '"${sub.name}" com efeito imediato, evitando a próxima cobrança '
        '(dia ${sub.billingDay}).\n\n'
        'Por favor, confirmem o cancelamento por e-mail.'
        '$link\n\n'
        'Atenciosamente,\n${_profile.name}';
  }

  Future<String> exportBackup() {
    return _storage.exportBackup(
      subscriptions: _subscriptions,
      categories: _categories,
      statuses: _statuses,
      profile: _profile,
      plan: _plan.plan,
    );
  }

  Future<bool> importBackup(String raw) async {
    final data = await _storage.importBackup(raw);
    if (data == null) return false;

    try {
      if (data['subscriptions'] is List) {
        _subscriptions = (data['subscriptions'] as List)
            .map((e) => Subscription.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (data['categories'] is List) {
        _categories = (data['categories'] as List)
            .map((e) => CategoryItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (data['statuses'] is List) {
        _statuses = (data['statuses'] as List)
            .map((e) => StatusItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (data['profile'] is Map) {
        _profile =
            UserProfile.fromJson(data['profile'] as Map<String, dynamic>);
      }
      if (data['plan'] == 'premium') {
        await _plan.setPlan(PlanType.premium);
      } else if (data['plan'] == 'free') {
        await _plan.setPlan(PlanType.free);
      }

      await _storage.saveSubscriptions(_subscriptions);
      await _storage.saveCategories(_categories);
      await _storage.saveStatuses(_statuses);
      await _storage.saveProfile(_profile);
      await _notifications.rescheduleAll(_subscriptions);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _persistSubs() async {
    await _storage.saveSubscriptions(_subscriptions);
    notifyListeners();
  }

  List<Subscription> _buildSeedData() {
    final now = DateTime.now();
    return [
      Subscription(
        id: _uuid.v4(),
        name: 'Netflix',
        amount: 55.90,
        cycle: BillingCycle.monthly,
        billingDay: ((now.day + 2 - 1) % 28) + 1,
        categoryId: 'cat_streaming',
        statusId: 'st_essencial',
        alertDays: 3,
        cancelLink: 'netflix.com/cancelplan',
      ),
      Subscription(
        id: _uuid.v4(),
        name: 'Spotify',
        amount: 27.90,
        cycle: BillingCycle.monthly,
        billingDay: ((now.day + 5 - 1) % 28) + 1,
        categoryId: 'cat_musica',
        statusId: 'st_opcional',
        alertDays: 3,
        cancelLink: 'spotify.com/account',
      ),
      Subscription(
        id: _uuid.v4(),
        name: 'ChatGPT Plus',
        amount: 109.00,
        cycle: BillingCycle.monthly,
        billingDay: ((now.day + 1 - 1) % 28) + 1,
        categoryId: 'cat_produtividade',
        statusId: 'st_desperdicio',
        alertDays: 1,
        notes: 'Pouco uso no último mês',
        cancelLink: 'chat.openai.com/settings',
      ),
      Subscription(
        id: _uuid.v4(),
        name: 'iCloud+',
        amount: 10.90,
        cycle: BillingCycle.monthly,
        billingDay: 15,
        categoryId: 'cat_cloud',
        statusId: 'st_essencial',
        alertDays: 7,
      ),
    ];
  }
}
