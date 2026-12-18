import 'dart:convert';
import 'package:crypto/crypto.dart';

import '../models/app_user.dart';
import 'api_service.dart';

class Store {
  // Empty initially; populated dynamically from backend API with zero hardcoded names
  static final List<AppUser> users = [];
  static final List<Map<String, dynamic>> mothers = [];
  static final List<Map<String, dynamic>> children = [];
  static final List<Map<String, dynamic>> visits = [];
  static final List<Map<String, dynamic>> vaccinations = [];
  static final List<Map<String, dynamic>> appointments = [];
  static final List<Map<String, dynamic>> reminders = [];
  static final List<Map<String, dynamic>> immunizations = [];
  static final List<Map<String, dynamic>> growth = [];
  static Map<String, dynamic> adminSummary = {};

  static int smsSent = 0;

  static AppUser? current;

  static String hashPassword(String plainTextPassword) {
    final bytes = utf8.encode(plainTextPassword);
    return sha256.convert(bytes).toString();
  }

  /// Loads live records from backend and isolates mother data to the logged-in mother only
  static Future<void> syncFromBackend() async {
    final loggedIn = current;
    if (loggedIn == null) return;

    users.clear();
    if (loggedIn.role == UserRole.admin) {
      final rawUsers = await ApiService.get('/admin/users') as List<dynamic>;
      users.addAll(
        rawUsers.map((e) => AppUser.fromJson(Map<String, dynamic>.from(e))),
      );
      adminSummary = Map<String, dynamic>.from(
        await ApiService.get('/admin/reports/summary') as Map<String, dynamic>,
      );
    } else {
      adminSummary = {};
    }

    final rawMothers = await ApiService.get('/mothers') as List<dynamic>;
    final allMothers =
        rawMothers.map((e) => Map<String, dynamic>.from(e)).toList();
    if (loggedIn.role != UserRole.admin) {
      users
        ..clear()
        ..addAll(allMothers.map((mother) => AppUser(
              id: mother['user_id'] as int?,
              name: mother['name']?.toString() ?? '',
              email: mother['email']?.toString() ?? '',
              phone: mother['phone']?.toString() ?? '',
              role: UserRole.mother,
              active: mother['is_active'] as bool? ?? true,
            )));
    }

    final rawChildren = await ApiService.get('/children') as List<dynamic>;
    final allChildren =
        rawChildren.map((e) => Map<String, dynamic>.from(e)).toList();

    final rawVisits = await ApiService.get('/visits') as List<dynamic>;
    final allVisits =
        rawVisits.map((e) => Map<String, dynamic>.from(e)).toList();

    final rawVaccinations =
        await ApiService.get('/vaccinations') as List<dynamic>;
    final allVaccinations =
        rawVaccinations.map((e) => Map<String, dynamic>.from(e)).toList();

    final rawAppointments =
        await ApiService.get('/appointments') as List<dynamic>;
    final allAppointments =
        rawAppointments.map((e) => Map<String, dynamic>.from(e)).toList();

    final rawReminders = await ApiService.get('/reminders') as List<dynamic>;
    final allReminders =
        rawReminders.map((e) => Map<String, dynamic>.from(e)).toList();

    if (loggedIn.role == UserRole.mother) {
      // Strict isolation: mother sees only her own profile, child(ren), and records
      final myMothers =
          allMothers.where((m) => m['user_id'] == loggedIn.id).toList();
      final myMotherIds = myMothers.map((m) => m['id']).toSet();

      final myKids = allChildren
          .where((c) => myMotherIds.contains(c['mother_id']))
          .toList();
      final myChildIds = myKids.map((c) => c['id']).toSet();

      mothers
        ..clear()
        ..addAll(myMothers);
      children
        ..clear()
        ..addAll(myKids);
      visits
        ..clear()
        ..addAll(
          allVisits.where((v) => myMotherIds.contains(v['mother_id'])),
        );
      vaccinations
        ..clear()
        ..addAll(
          allVaccinations.where((v) => myChildIds.contains(v['child_id'])),
        );
      appointments
        ..clear()
        ..addAll(
          allAppointments.where((a) => myMotherIds.contains(a['mother_id'])),
        );
      reminders
        ..clear()
        ..addAll(
          allReminders.where((r) => r['user_id'] == loggedIn.id),
        );
    } else {
      mothers
        ..clear()
        ..addAll(allMothers);
      children
        ..clear()
        ..addAll(allChildren);
      visits
        ..clear()
        ..addAll(allVisits);
      vaccinations
        ..clear()
        ..addAll(allVaccinations);
      appointments
        ..clear()
        ..addAll(allAppointments);
      reminders
        ..clear()
        ..addAll(allReminders);
    }
  }

  /// Registers a mother through the health-worker API and optionally books an appointment.
  static Future<Map<String, dynamic>> registerMotherByHealthWorker({
    required String name,
    required String phone,
    required String initialPassword,
    required String village,
    required DateTime dob,
    DateTime? dueDate,
    DateTime? nextAppointmentDate,
    String? fatherName,
    String? fatherPhone,
    String? fatherOccupation,
  }) async {
    final staff = current;
    if (staff == null || staff.role != UserRole.worker) {
      throw StateError('Only a logged-in health worker can register a mother.');
    }

    final result = await ApiService.post('/health-worker/register-mother', {
      'name': name.trim(),
      'phone': phone.trim(),
      'password': initialPassword,
      'dob': dob.toIso8601String().split('T').first,
      'village': village.trim(),
      if (fatherName != null && fatherName.trim().isNotEmpty)
        'father_name': fatherName.trim(),
      if (fatherPhone != null && fatherPhone.trim().isNotEmpty)
        'father_phone': fatherPhone.trim(),
      if (fatherOccupation != null && fatherOccupation.trim().isNotEmpty)
        'father_occupation': fatherOccupation.trim(),
      if (dueDate != null)
        'due_date': dueDate.toIso8601String().split('T').first,
    }) as Map<String, dynamic>;
    final createdUser = AppUser.fromJson(
      Map<String, dynamic>.from(result['user'] as Map<String, dynamic>),
    );
    final createdMother = Map<String, dynamic>.from(
      result['mother'] as Map<String, dynamic>,
    );

    if (nextAppointmentDate != null) {
      final apptDateStr =
          nextAppointmentDate.toIso8601String().split('T').first;

      await ApiService.post('/appointments', {
        'mother_id': createdMother['id'],
        'appt_date': apptDateStr,
        'type': 'Antenatal',
        'status': 'Pending',
        'send_sms_reminder': true,
      });
    }

    await syncFromBackend();
    return {
      'user': createdUser,
      'mother': createdMother,
    };
  }
}
