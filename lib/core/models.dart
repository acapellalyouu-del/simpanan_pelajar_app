double _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse('$value') ?? 0;
}

class SavingsAccount {
  const SavingsAccount({
    required this.accountNumber,
    required this.balance,
    required this.currentStreak,
    required this.longestStreak,
  });

  final String accountNumber;
  final double balance;
  final int currentStreak;
  final int longestStreak;

  factory SavingsAccount.fromJson(Map<String, dynamic> json) {
    return SavingsAccount(
      accountNumber: json['account_number'] as String? ?? '',
      balance: _toDouble(json['balance']),
      currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
      longestStreak: (json['longest_streak'] as num?)?.toInt() ?? 0,
    );
  }
}

class StudentProfile {
  const StudentProfile({
    required this.nis,
    required this.fullName,
    this.phone,
    this.parentName,
    this.parentPhone,
    this.address,
    this.className,
    this.academicYear,
    this.account,
  });

  final String nis;
  final String fullName;
  final String? phone;
  final String? parentName;
  final String? parentPhone;
  final String? address;
  final String? className;
  final String? academicYear;
  final SavingsAccount? account;

  String get firstName => fullName.trim().isEmpty ? '' : fullName.trim().split(' ').first;

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    final account = json['account'];
    return StudentProfile(
      nis: json['nis'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      phone: json['phone'] as String?,
      parentName: json['parent_name'] as String?,
      parentPhone: json['parent_phone'] as String?,
      address: json['address'] as String?,
      className: json['class'] as String?,
      academicYear: json['academic_year'] as String?,
      account: account is Map<String, dynamic> ? SavingsAccount.fromJson(account) : null,
    );
  }

  StudentProfile copyWith({
    String? fullName,
    String? phone,
    String? parentName,
    String? parentPhone,
    String? address,
  }) {
    return StudentProfile(
      nis: nis,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      parentName: parentName ?? this.parentName,
      parentPhone: parentPhone ?? this.parentPhone,
      address: address ?? this.address,
      className: className,
      academicYear: academicYear,
      account: account,
    );
  }
}

class TransactionItem {
  const TransactionItem({
    required this.referenceNumber,
    required this.type,
    required this.amount,
    required this.balanceAfter,
    this.notes,
    this.transactedAt,
    this.recordedBy,
  });

  final String referenceNumber;
  final String type;
  final double amount;
  final double balanceAfter;
  final String? notes;
  final DateTime? transactedAt;
  final String? recordedBy;

  bool get isDeposit => type == 'deposit';

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      referenceNumber: json['reference_number'] as String? ?? '',
      type: json['type'] as String? ?? '',
      amount: _toDouble(json['amount']),
      balanceAfter: _toDouble(json['balance_after']),
      notes: json['notes'] as String?,
      transactedAt: DateTime.tryParse(json['transacted_at'] as String? ?? ''),
      recordedBy: json['recorded_by'] as String?,
    );
  }
}

class TransactionsPage {
  const TransactionsPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  final List<TransactionItem> items;
  final int currentPage;
  final int lastPage;
  final int total;

  factory TransactionsPage.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as List<dynamic>? ?? [])
        .map((item) => TransactionItem.fromJson((item as Map).cast<String, dynamic>()))
        .toList();
    final meta = (json['meta'] as Map?)?.cast<String, dynamic>() ?? {};
    return TransactionsPage(
      items: data,
      currentPage: (meta['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
      total: (meta['total'] as num?)?.toInt() ?? data.length,
    );
  }
}

/// Tema aktif bank dari GET /theme (bagian 5 dokumen API).
class ThemeInfo {
  const ThemeInfo({
    required this.code,
    required this.name,
    this.description,
    this.imageUrl,
    this.config = const {},
  });

  final String code;
  final String name;
  final String? description;
  final String? imageUrl;
  final Map<String, dynamic> config;

  bool get isDefault => code == 'default';

  factory ThemeInfo.fromJson(Map<String, dynamic> json) {
    return ThemeInfo(
      code: json['code'] as String? ?? 'default',
      name: json['name'] as String? ?? 'Default',
      description: json['description'] as String?,
      imageUrl: json['image_url'] as String?,
      config: _configMap(json['config']),
    );
  }

  static Map<String, dynamic> _configMap(dynamic value) {
    if (value is Map) return value.cast<String, dynamic>();
    return const {};
  }
}
