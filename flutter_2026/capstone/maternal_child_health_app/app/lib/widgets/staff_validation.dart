enum StaffRole { admin, worker }

class StaffValidators {
  static String? validateTwoFullNames(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) return 'Enter full name';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length < 2 || parts.any((p) => p.length < 2)) {
      return 'Enter at least two full names (e.g., Grace Nabirye)';
    }
    return null;
  }

  /// Accepts internal clinic emails like admin_sarah@mchclinic without .com
  static String? validateStaffEmail(String? value) {
    final trimmed = (value ?? '').trim().toLowerCase();
    if (trimmed.isEmpty) return 'Enter staff email';
    final pattern = RegExp(r'^[a-z0-9._-]+@mchclinic$');
    if (!pattern.hasMatch(trimmed)) {
      return 'Use a valid @mchclinic email (e.g., nurse_grace@mchclinic)';
    }
    return null;
  }

  static String normalizePhone(String raw) {
    var digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('256') && digits.length == 12) {
      digits = '0${digits.substring(3)}';
    }
    return digits;
  }

  static String? validatePhone(String? value) {
    final normalized = normalizePhone(value ?? '');
    if (!RegExp(r'^07\d{8}$').hasMatch(normalized)) {
      return 'Enter a 10-digit phone number starting with 07';
    }
    return null;
  }

  static String? validateStaffId(String? value, StaffRole role) {
    final trimmed = (value ?? '').trim().toUpperCase();
    final prefix = role == StaffRole.admin ? 'ADM-' : 'HW-';
    if (!RegExp('^$prefix\\d{3}\$').hasMatch(trimmed)) {
      return 'Staff ID must match ${prefix}001 format';
    }
    return null;
  }
}