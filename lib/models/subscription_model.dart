import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum BillingCycle { monthly, yearly }

enum SubscriptionLifecycle { active, canceled }

enum StatusKind { essencial, opcional, desperdicio }

enum PlanType { free, premium }

class CategoryItem {
  CategoryItem({
    required this.id,
    required this.name,
    required this.colorValue,
    this.iconKey = 'apps',
    this.isDefault = false,
  });

  final String id;
  final String name;
  final int colorValue;
  final String iconKey;
  final bool isDefault;

  Color get color => Color(colorValue);

  /// Constant IconData map — required for Flutter Web icon tree-shaking.
  IconData get icon {
    switch (iconKey) {
      case 'movie':
        return Icons.movie_outlined;
      case 'music':
        return Icons.music_note_outlined;
      case 'work':
        return Icons.work_outline;
      case 'cloud':
        return Icons.cloud_outlined;
      case 'fitness':
        return Icons.fitness_center;
      case 'category':
        return Icons.category_outlined;
      case 'apps':
      default:
        return Icons.apps;
    }
  }

  CategoryItem copyWith({
    String? name,
    int? colorValue,
    String? iconKey,
  }) {
    return CategoryItem(
      id: id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      iconKey: iconKey ?? this.iconKey,
      isDefault: isDefault,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'colorValue': colorValue,
        'iconKey': iconKey,
        'isDefault': isDefault,
      };

  factory CategoryItem.fromJson(Map<String, dynamic> json) => CategoryItem(
        id: json['id'] as String,
        name: json['name'] as String,
        colorValue: json['colorValue'] as int,
        iconKey: json['iconKey'] as String? ?? 'apps',
        isDefault: json['isDefault'] as bool? ?? false,
      );

  static List<CategoryItem> defaults() => [
        CategoryItem(
          id: 'cat_streaming',
          name: 'Streaming',
          colorValue: 0xFFEF4444,
          iconKey: 'movie',
          isDefault: true,
        ),
        CategoryItem(
          id: 'cat_musica',
          name: 'Música',
          colorValue: 0xFF8B5CF6,
          iconKey: 'music',
          isDefault: true,
        ),
        CategoryItem(
          id: 'cat_produtividade',
          name: 'Produtividade',
          colorValue: 0xFF3B82F6,
          iconKey: 'work',
          isDefault: true,
        ),
        CategoryItem(
          id: 'cat_cloud',
          name: 'Cloud',
          colorValue: 0xFF06B6D4,
          iconKey: 'cloud',
          isDefault: true,
        ),
        CategoryItem(
          id: 'cat_fitness',
          name: 'Fitness',
          colorValue: 0xFF10B981,
          iconKey: 'fitness',
          isDefault: true,
        ),
        CategoryItem(
          id: 'cat_outros',
          name: 'Outros',
          colorValue: 0xFF6B7280,
          iconKey: 'apps',
          isDefault: true,
        ),
      ];
}

class StatusItem {
  StatusItem({
    required this.id,
    required this.name,
    required this.kind,
    this.isDefault = false,
  });

  final String id;
  final String name;
  final StatusKind kind;
  final bool isDefault;

  Color get color {
    switch (kind) {
      case StatusKind.essencial:
        return AppColors.essencial;
      case StatusKind.opcional:
        return AppColors.opcional;
      case StatusKind.desperdicio:
        return AppColors.desperdicio;
    }
  }

  Color get backgroundColor {
    switch (kind) {
      case StatusKind.essencial:
        return AppColors.essencialBg;
      case StatusKind.opcional:
        return AppColors.opcionalBg;
      case StatusKind.desperdicio:
        return AppColors.desperdicioBg;
    }
  }

  StatusItem copyWith({String? name, StatusKind? kind}) {
    return StatusItem(
      id: id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      isDefault: isDefault,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'kind': kind.name,
        'isDefault': isDefault,
      };

  factory StatusItem.fromJson(Map<String, dynamic> json) => StatusItem(
        id: json['id'] as String,
        name: json['name'] as String,
        kind: StatusKind.values.firstWhere(
          (k) => k.name == json['kind'],
          orElse: () => StatusKind.opcional,
        ),
        isDefault: json['isDefault'] as bool? ?? false,
      );

  static List<StatusItem> defaults() => [
        StatusItem(
          id: 'st_essencial',
          name: 'Essencial',
          kind: StatusKind.essencial,
          isDefault: true,
        ),
        StatusItem(
          id: 'st_opcional',
          name: 'Opcional',
          kind: StatusKind.opcional,
          isDefault: true,
        ),
        StatusItem(
          id: 'st_desperdicio',
          name: 'Desperdício',
          kind: StatusKind.desperdicio,
          isDefault: true,
        ),
      ];
}

class UserProfile {
  UserProfile({this.name = 'Usuário', this.email = ''});

  final String name;
  final String email;

  UserProfile copyWith({String? name, String? email}) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
    );
  }

  Map<String, dynamic> toJson() => {'name': name, 'email': email};

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: json['name'] as String? ?? 'Usuário',
        email: json['email'] as String? ?? '',
      );
}

class Subscription {
  Subscription({
    required this.id,
    required this.name,
    required this.amount,
    required this.cycle,
    required this.billingDay,
    required this.categoryId,
    required this.statusId,
    this.alertDays = 3,
    this.notes,
    this.cancelLink,
    this.lifecycle = SubscriptionLifecycle.active,
    this.canceledAt,
  });

  final String id;
  final String name;
  final double amount;
  final BillingCycle cycle;
  final int billingDay;
  final String categoryId;
  final String statusId;
  final int alertDays;
  final String? notes;
  final String? cancelLink;
  final SubscriptionLifecycle lifecycle;
  final DateTime? canceledAt;

  bool get isActive => lifecycle == SubscriptionLifecycle.active;
  bool get isCanceled => lifecycle == SubscriptionLifecycle.canceled;

  double get monthlyEquivalent {
    if (!isActive) return 0;
    return cycle == BillingCycle.yearly ? amount / 12 : amount;
  }

  double get yearlyProjection {
    if (!isActive) return 0;
    return cycle == BillingCycle.yearly ? amount : amount * 12;
  }

  /// Próxima data de cobrança a partir de hoje (dia do mês).
  DateTime get nextBillingDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = billingDay.clamp(1, 31);
    var candidate = DateTime(
      now.year,
      now.month,
      _safeDay(now.year, now.month, day),
    );
    if (candidate.isBefore(today)) {
      final nextMonth = now.month == 12 ? 1 : now.month + 1;
      final nextYear = now.month == 12 ? now.year + 1 : now.year;
      candidate = DateTime(
        nextYear,
        nextMonth,
        _safeDay(nextYear, nextMonth, day),
      );
    }
    return candidate;
  }

  int daysUntilBilling() {
    final next = nextBillingDate;
    final today = DateTime.now();
    final a = DateTime(today.year, today.month, today.day);
    final b = DateTime(next.year, next.month, next.day);
    return b.difference(a).inDays;
  }

  bool isDueWithinDays(int days) {
    if (!isActive) return false;
    final d = daysUntilBilling();
    return d >= 0 && d <= days;
  }

  static int _safeDay(int year, int month, int day) {
    final last = DateTime(year, month + 1, 0).day;
    return day.clamp(1, last);
  }

  Subscription copyWith({
    String? name,
    double? amount,
    BillingCycle? cycle,
    int? billingDay,
    String? categoryId,
    String? statusId,
    int? alertDays,
    String? notes,
    String? cancelLink,
    SubscriptionLifecycle? lifecycle,
    DateTime? canceledAt,
    bool clearCanceledAt = false,
  }) {
    return Subscription(
      id: id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      cycle: cycle ?? this.cycle,
      billingDay: billingDay ?? this.billingDay,
      categoryId: categoryId ?? this.categoryId,
      statusId: statusId ?? this.statusId,
      alertDays: alertDays ?? this.alertDays,
      notes: notes ?? this.notes,
      cancelLink: cancelLink ?? this.cancelLink,
      lifecycle: lifecycle ?? this.lifecycle,
      canceledAt: clearCanceledAt ? null : (canceledAt ?? this.canceledAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'amount': amount,
        'cycle': cycle.name,
        'billingDay': billingDay,
        'categoryId': categoryId,
        'statusId': statusId,
        'alertDays': alertDays,
        'notes': notes,
        'cancelLink': cancelLink,
        'lifecycle': lifecycle.name,
        'canceledAt': canceledAt?.toIso8601String(),
      };

  factory Subscription.fromJson(Map<String, dynamic> json) => Subscription(
        id: json['id'] as String,
        name: json['name'] as String,
        amount: (json['amount'] as num).toDouble(),
        cycle: BillingCycle.values.firstWhere(
          (c) => c.name == json['cycle'],
          orElse: () => BillingCycle.monthly,
        ),
        billingDay: json['billingDay'] as int? ?? 1,
        categoryId: json['categoryId'] as String? ?? 'cat_outros',
        statusId: json['statusId'] as String? ?? 'st_opcional',
        alertDays: json['alertDays'] as int? ?? 3,
        notes: json['notes'] as String?,
        cancelLink: json['cancelLink'] as String?,
        lifecycle: SubscriptionLifecycle.values.firstWhere(
          (l) => l.name == json['lifecycle'],
          orElse: () => SubscriptionLifecycle.active,
        ),
        canceledAt: json['canceledAt'] != null
            ? DateTime.tryParse(json['canceledAt'] as String)
            : null,
      );
}

class Formatters {
  static String currency(double value) {
    final fixed = value.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final decPart = parts[1];
    final buffer = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      final reverseIndex = intPart.length - i;
      buffer.write(intPart[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'R\$ $buffer,$decPart';
  }

  static String countdown(int days) {
    if (days <= 0) return 'Hoje';
    if (days == 1) return 'Amanhã';
    return 'Em $days dias';
  }
}
