import '../models/subscription_model.dart';
import 'storage_service.dart';

/// Controle do plano Gratuito vs. Radar Premium.
class PlanService {
  PlanService({StorageService? storage}) : _storage = storage ?? StorageService();

  final StorageService _storage;

  static const int freeSubscriptionLimit = 5;
  static const String activationCode = 'RADARPRO2026';
  static const double monthlyPrice = 19.0;
  static const double yearlyPrice = 149.0;

  PlanType _plan = PlanType.free;

  PlanType get plan => _plan;
  bool get isPremium => _plan == PlanType.premium;
  bool get isFree => _plan == PlanType.free;

  Future<void> load() async {
    _plan = await _storage.loadPlan();
  }

  Future<void> _persist() async {
    await _storage.savePlan(_plan);
  }

  bool canAddSubscription(int activeCount) {
    if (isPremium) return true;
    return activeCount < freeSubscriptionLimit;
  }

  /// Ativa Premium via código. Retorna true se o código for válido.
  Future<bool> activateWithCode(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized == activationCode) {
      _plan = PlanType.premium;
      await _persist();
      return true;
    }
    return false;
  }

  /// Simula compra de plano (mensal ou anual) — desbloqueio imediato no PWA.
  Future<void> activatePremium({required bool yearly}) async {
    _plan = PlanType.premium;
    await _persist();
  }

  /// Reseta para Gratuito (útil para testes no iPhone).
  Future<void> resetToFree() async {
    _plan = PlanType.free;
    await _persist();
  }

  Future<void> setPlan(PlanType plan) async {
    _plan = plan;
    await _persist();
  }
}
