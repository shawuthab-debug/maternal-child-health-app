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

    final rawUsers = await ApiService.get('/users') as List<dynamic>;
    users
      ..clear()
      ..addAll(
        rawUsers.map((e) => AppUser.fromJson(Map<String, dynamic>.from(e))),
      );

    final rawMothers = await ApiService.get('/mothers') as List<dynamic>;
    final allMothers =
        rawMothers.map((e) => Map<String, dynamic>.from(e)).toList();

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

  /// Health-worker-only mother registration: generates .com email, creates mother record,
  /// and creates a phone reminder for the next appointment.
  static Future<Map<String, dynamic>> registerMotherByHealthWorker({
    required String name,
    required String phone,
    required String initialPassword,
    required String village,
    DateTime? dob,
    DateTime? dueDate,
    DateTime? nextAppointmentDate,
  }) async {
    final staff = current;
    if (staff == null ||
        (staff.role != UserRole.worker && staff.role != UserRole.admin)) {
      throw StateError('Only a logged-in health worker can register a mother.');
    }

    final generatedEmail = AppUser.generateMotherEmail(name, phone);

    final createdUserJson = await ApiService.post('/users', {
      'name': name.trim(),
      'email': generatedEmail,
      'phone': phone.trim(),
      'role': UserRole.mother.value,
      'password': initialPassword,
    }) as Map<String, dynamic>;

    final createdUser = AppUser.fromJson(createdUserJson);

    final createdMother = await ApiService.post('/mothers', {
      'user_id': createdUser.id,
      if (dob != null) 'dob': dob.toIso8601String().split('T').first,
      'village': village.trim(),
      if (dueDate != null)
        'due_date': dueDate.toIso8601String().split('T').first,
    }) as Map<String, dynamic>;

    if (nextAppointmentDate != null) {
      final apptDateStr =
          nextAppointmentDate.toIso8601String().split('T').first;

      await ApiService.post('/appointments', {
        'mother_id': createdMother['id'],
        'appt_date': apptDateStr,
        'type': 'Antenatal',
        'status': 'Pending',
      });

      await ApiService.post('/reminders', {
        'user_id': createdUser.id,
        'message':
            'Hello ${createdUser.name}, your next clinic appointment is scheduled for $apptDateStr.',
        'send_date': apptDateStr,
        'sent': false,
      });
    }

    await syncFromBackend();
    return {
      'user': createdUser,
      'mother': createdMother,
    };
  }
}