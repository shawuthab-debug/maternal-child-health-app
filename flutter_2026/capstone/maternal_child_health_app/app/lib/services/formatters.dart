import 'store.dart';

const kMonths = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

String fmtDate(DateTime d) => '${d.day} ${kMonths[d.month - 1]} ${d.year}';

String fmtTime(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m ${d.hour >= 12 ? 'PM' : 'AM'}';
}

int overdueCount() {
  final now = DateTime.now();
  final overdueAppointments = Store.appointments.where((a) {
    final status = a['status']?.toString();
    final rawDate = a['appt_date']?.toString();
    final date = rawDate == null ? null : DateTime.tryParse(rawDate);
    return status == 'Pending' && date != null && date.isBefore(now);
  }).length;

  final overdueImmunizations = Store.immunizations.where((i) {
    final rawDate = i['next_due']?.toString();
    final date = rawDate == null ? null : DateTime.tryParse(rawDate);
    return date != null && date.isBefore(now);
  }).length;

  return overdueAppointments + overdueImmunizations;
}
