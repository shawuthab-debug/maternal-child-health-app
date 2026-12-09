import '../models/app_user.dart';

class UserValidators {
  static String? validateTwoFullNames(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) return 'Enter full name';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length < 2 || parts.any((p) => p.length < 2)) {
      return 'Enter at least two full names (e.g., Grace Nabirye)';
    }
    return null;
  }

  static String? validateComEmail(String? value) {
    final trimmed = (value ?? '').trim().toLowerCase();
    if (trimmed.isEmpty) return 'Enter email address';
    if (!AppUser.isValidComEmail(trimmed)) {
      return 'Email must end with .com (e.g., nurse_grace@mchclinic.com)';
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
}