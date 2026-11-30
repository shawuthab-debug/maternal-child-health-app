enum UserRole {
  mother('mother'),
  worker('worker'),
  admin('admin');

  final String value;
  const UserRole(this.value);

  static UserRole fromValue(String raw) {
    final normalized = raw.trim().toLowerCase();
    if (normalized == 'health_worker' || normalized == 'health worker') {
      return UserRole.worker;
    }
    return UserRole.values.firstWhere(
      (r) => r.value == normalized,
      orElse: () => UserRole.mother,
    );
  }
}

class AppUser {
  final int? id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  bool active;

  AppUser({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.active = true,
  });

  /// Auto-generates a mother email like `cleanname1234@mchclinic.com`.
  static String generateMotherEmail(String name, String phone) {
    final cleanName =
        name.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    final suffix =
        digits.length >= 4 ? digits.substring(digits.length - 4) : digits;
    final prefix = cleanName.isEmpty ? 'mother' : cleanName;
    return '$prefix$suffix@mchclinic.com';
  }

  /// Validates that any user email (admin, worker, mother) ends with .com
  static bool isValidComEmail(String email) {
    return RegExp(r'^[a-z0-9._-]+@[a-z0-9.-]+\.com$')
        .hasMatch(email.trim().toLowerCase());
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as int?,
      name: (json['name'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      phone: (json['phone'] ?? '') as String,
      role: UserRole.fromValue((json['role'] ?? 'mother') as String),
      active: json['active'] is bool ? json['active'] as bool : true,
    );
  }

  Map<String, dynamic> toJson({String? password}) {
    return {
      if (id != null) 'id': id,
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'phone': phone.trim(),
      'role': role.value,
      'active': active,
      if (password != null && password.isNotEmpty) 'password': password,
    };
  }
}