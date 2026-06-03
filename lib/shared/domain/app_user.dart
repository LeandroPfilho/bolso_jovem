import 'package:cloud_firestore/cloud_firestore.dart';

import 'profile_type.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.profileType,
    required this.goal,
    required this.monthlySavingTarget,
    required this.hasAllowance,
    required this.balance,
    required this.xp,
    required this.level,
    required this.streakDays,
    required this.isPro,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String email;
  final ProfileType profileType;
  final String goal;
  final double monthlySavingTarget;
  final bool hasAllowance;
  final double balance;
  final int xp;
  final int level;
  final int streakDays;
  final bool isPro;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory AppUser.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return AppUser(
      id: doc.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      profileType: ProfileType.fromName(data['profileType'] as String? ?? ''),
      goal: data['goal'] as String? ?? '',
      monthlySavingTarget:
          (data['monthlySavingTarget'] as num?)?.toDouble() ?? 0,
      hasAllowance: data['hasAllowance'] as bool? ?? false,
      balance: (data['balance'] as num?)?.toDouble() ?? 0,
      xp: (data['xp'] as num?)?.toInt() ?? 0,
      level: (data['level'] as num?)?.toInt() ?? 1,
      streakDays: (data['streakDays'] as num?)?.toInt() ?? 0,
      isPro: data['isPro'] as bool? ?? false,
      createdAt: _date(data['createdAt']),
      updatedAt: _date(data['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'profileType': profileType.name,
      'goal': goal,
      'monthlySavingTarget': monthlySavingTarget,
      'hasAllowance': hasAllowance,
      'balance': balance,
      'xp': xp,
      'level': level,
      'streakDays': streakDays,
      'isPro': isPro,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  AppUser copyWith({
    String? name,
    String? email,
    ProfileType? profileType,
    String? goal,
    double? monthlySavingTarget,
    bool? hasAllowance,
    double? balance,
    int? xp,
    int? level,
    int? streakDays,
    bool? isPro,
    DateTime? updatedAt,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      profileType: profileType ?? this.profileType,
      goal: goal ?? this.goal,
      monthlySavingTarget: monthlySavingTarget ?? this.monthlySavingTarget,
      hasAllowance: hasAllowance ?? this.hasAllowance,
      balance: balance ?? this.balance,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      streakDays: streakDays ?? this.streakDays,
      isPro: isPro ?? this.isPro,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

DateTime _date(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return DateTime.now();
}
