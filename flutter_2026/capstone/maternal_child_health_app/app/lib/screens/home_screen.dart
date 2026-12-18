import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/auth_session.dart';
import '../services/api_service.dart';
import '../services/store.dart';
import '../widgets/annual_immunization_line_chart.dart';
import '../widgets/growth_chart.dart';
import '../widgets/immunization_schedule_chart.dart';
import 'anc_visit_screen.dart';
import 'appointment_screen.dart';
import 'growth_record_screen.dart';
import 'immunization_screen.dart';
import 'login_screen.dart';
import 'manage_users_view.dart';
import 'maternal_care_guide_screen.dart';
import 'patient_record_screen.dart';
import 'register_child_screen.dart';
import 'register_screen.dart';

const _dashboardPink = Color(0xFFFFEAF2);
const _dashboardBlue = Color(0xFFEAF2FF);

class HomeScreen extends StatefulWidget {
  final ApiService apiService;
  final AuthSession session;

  const HomeScreen({
    super.key,
    required this.apiService,
    required this.session,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loading = true;
  String? _loadError;
  Map<String, dynamic> _me = {};
  int _selectedTab = 0;

  bool get _isAdmin => widget.session.role == 'admin';
  bool get _isWorker => widget.session.role == 'health_worker';
  bool get _isMother => widget.session.role == 'mother';

  @override
  void initState() {
    super.initState();
    _refreshAll();
  }

  Future<void> _refreshAll({bool showSpinner = true}) async {
    if (mounted) {
      setState(() {
        if (showSpinner) _loading = true;
        _loadError = null;
      });
    }

    try {
      final me = await widget.apiService.getMe(widget.session.accessToken);
      Store.current = AppUser.fromJson(me);
      await Store.syncFromBackend();
      if (!mounted) return;
      setState(() => _me = me);
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error.toString());
    } finally {
      if (mounted && showSpinner) setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    String? errorMessage;
    try {
      await widget.apiService.logout(widget.session.accessToken);
    } catch (error) {
      errorMessage = error.toString();
    }
    ApiService.clearToken();
    Store.current = null;
    if (!mounted) return;
    if (errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not end server session: $errorMessage')),
      );
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => LoginScreen(apiService: widget.apiService),
      ),
      (_) => false,
    );
  }

  List<NavigationDestination> get _destinations {
    if (_isAdmin) {
      return const [
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.manage_accounts_outlined),
          selectedIcon: Icon(Icons.manage_accounts),
          label: 'Accounts',
        ),
        NavigationDestination(
          icon: Icon(Icons.people_outline),
          selectedIcon: Icon(Icons.people),
          label: 'Records',
        ),
        NavigationDestination(
          icon: Icon(Icons.notifications_none),
          selectedIcon: Icon(Icons.notifications),
          label: 'Alerts',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ];
    }
    if (_isWorker) {
      return const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.people_outline),
          selectedIcon: Icon(Icons.people),
          label: 'Patients',
        ),
        NavigationDestination(
          icon: Icon(Icons.notifications_none),
          selectedIcon: Icon(Icons.notifications),
          label: 'Alerts',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ];
    }
    return const [
      NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home),
        label: 'Home',
      ),
      NavigationDestination(
        icon: Icon(Icons.child_care_outlined),
        selectedIcon: Icon(Icons.child_care),
        label: 'My child',
      ),
      NavigationDestination(
        icon: Icon(Icons.person_outline),
        selectedIcon: Icon(Icons.person),
        label: 'Profile',
      ),
      NavigationDestination(
        icon: Icon(Icons.favorite_border, color: Color(0xFFC2185B)),
        selectedIcon: Icon(Icons.favorite, color: Color(0xFFC2185B)),
        label: 'Care guide',
      ),
    ];
  }

  String get _tabTitle {
    if (_isAdmin) {
      return [
        'Admin dashboard',
        'Manage accounts',
        'Patient records',
        'Visits and alerts',
        'Profile'
      ][_selectedTab];
    }
    if (_isWorker) {
      return ['Health worker', 'Patients', 'Alerts', 'Profile'][_selectedTab];
    }
    return [
      'Mother dashboard',
      'My child',
      'My profile',
      'Pregnancy and baby care',
    ][_selectedTab];
  }

  Widget _selectedPage() {
    if (_isAdmin) {
      switch (_selectedTab) {
        case 1:
          return ManageUsersView(
            apiService: widget.apiService,
            accessToken: widget.session.accessToken,
            onChanged: () => _refreshAll(showSpinner: false),
          );
        case 2:
          return _buildPatientList();
        case 3:
          return _buildAlerts();
        case 4:
          return _buildProfile();
        default:
          return _buildDashboard();
      }
    }
    if (_isWorker) {
      switch (_selectedTab) {
        case 1:
          return _buildPatientList();
        case 2:
          return _buildAlerts();
        case 3:
          return _buildProfile();
        default:
          return _buildDashboard();
      }
    }
    switch (_selectedTab) {
      case 1:
        return _buildMotherChildren();
      case 2:
        return _buildProfile();
      case 3:
        return const MaternalCareGuideScreen();
      default:
        return _buildDashboard();
    }
  }

  Future<void> _open(Widget page) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => page),
    );
    if (mounted) await _refreshAll();
  }

  Widget _buildDashboard() {
    final children = Store.children;
    final mothers = Store.mothers;
    final reminders = Store.reminders;
    final visits = Store.visits;
    final dueVaccinations = Store.vaccinations
        .where((v) => v['status']?.toString().toLowerCase() == 'pending')
        .length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(_me['name']?.toString() ?? widget.session.name),
            subtitle: Text(
              '${widget.session.role.replaceAll('_', ' ')} • '
              '${_me['email'] ?? 'No email'} • ${_me['phone'] ?? 'No phone'}',
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_isAdmin)
          _buildStatGrid([
            (
              'Health workers',
              Store.users.where((u) => u.role == UserRole.worker).length
            ),
            ('Mothers', mothers.length),
            ('Children', children.length),
            ('Visits', visits.length),
          ])
        else if (_isWorker)
          _buildStatGrid([
            ('Mothers', mothers.length),
            ('Children', children.length),
            ('Visits', visits.length),
            ('Due vaccines', dueVaccinations),
          ])
        else
          _buildStatGrid([
            ('My children', children.length),
            ('Reminders', reminders.length),
            ('Visits', visits.length),
            ('Vaccines', Store.vaccinations.length),
          ]),
        const SizedBox(height: 20),
        Text(
          _isWorker
              ? 'Quick actions'
              : _isAdmin
                  ? 'Administration'
                  : 'Updates',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        if (_isWorker) ...[
          _actionTile(
            Icons.person_add_alt_1,
            'Register mother',
            'Create a mother profile and account',
            () => _open(const RegisterScreen()),
          ),
          _actionTile(
            Icons.child_care,
            'Register child',
            'Add a child to a mother’s records',
            () => _open(const RegisterChildScreen()),
          ),
          _actionTile(
            Icons.medical_services_outlined,
            'Record antenatal visit',
            'Record the mother’s clinic visit and measurements',
            () => _open(const AncVisitScreen()),
          ),
          _actionTile(
            Icons.monitor_weight_outlined,
            'Record child health visit',
            'Save the child’s weight and update age-based timelines',
            () => _open(const GrowthRecordScreen()),
          ),
          _actionTile(
            Icons.vaccines_outlined,
            'Immunization',
            'Record or review child vaccine records',
            () => _open(const ImmunizationScreen()),
          ),
          _actionTile(
            Icons.event_available_outlined,
            'Appointments',
            'Schedule a mother’s clinic appointment',
            () => _open(const AppointmentScreen()),
          ),
        ] else if (_isAdmin) ...[
          _actionTile(
            Icons.manage_accounts,
            'Manage health workers and mothers',
            'Register staff, deactivate accounts, or remove staff',
            () => setState(() => _selectedTab = 1),
          ),
          _actionTile(
            Icons.folder_shared_outlined,
            'Review mother and child records',
            'Open patient details and immunization history',
            () => setState(() => _selectedTab = 2),
          ),
          _actionTile(
            Icons.notifications_active_outlined,
            'Visits and reminders',
            'Review clinic reminders and overdue vaccines',
            () => setState(() => _selectedTab = 3),
          ),
          _actionTile(
            Icons.vaccines_outlined,
            'Immunization chart',
            'Review vaccine milestones for children',
            () => _open(const ImmunizationScreen()),
          ),
        ] else ...[
          const ListTile(
            leading: Icon(Icons.favorite_outline),
            title: Text('Your care information is available below.'),
            subtitle:
                Text('Only your profile and your child’s records appear here.'),
          ),
          _actionTile(
            Icons.notifications_active_outlined,
            'Child immunization reminders',
            'See upcoming vaccine milestones and the national schedule',
            () => setState(() => _selectedTab = 1),
          ),
          _actionTile(
            Icons.favorite_border,
            'Pregnancy and baby care guide',
            'Open the pink DO and DON’T guide',
            () => setState(() => _selectedTab = 3),
          ),
          ...children.map(_childTile),
        ],
        if (reminders.isNotEmpty && !_isAdmin) ...[
          const SizedBox(height: 12),
          Text('Latest reminders',
              style: Theme.of(context).textTheme.titleMedium),
          ...reminders.take(3).map((reminder) => ListTile(
                leading: const Icon(Icons.notifications_active_outlined),
                title: Text(reminder['message']?.toString() ?? 'Reminder'),
                subtitle: Text('Date: ${reminder['send_date'] ?? '—'}'),
              )),
        ],
      ],
    );
  }

  Widget _buildStatGrid(List<(String, int)> stats) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.65,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        for (final entry in stats.asMap().entries)
          Card(
            color: Colors.transparent,
            clipBehavior: Clip.antiAlias,
            child: Ink(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: entry.key.isEven
                      ? const [_dashboardPink, _dashboardBlue]
                      : const [_dashboardBlue, _dashboardPink],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${entry.value.$2}',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    Text(entry.value.$1),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _actionTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Card(
      color: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [_dashboardPink, _dashboardBlue],
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }

  Widget _buildPatientList() {
    final visibleMothers = Store.mothers.where(_matchesPatient).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            labelText: 'Search patient',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) =>
              setState(() => _patientQuery = value.trim().toLowerCase()),
        ),
        const SizedBox(height: 16),
        if (visibleMothers.isEmpty)
          const Center(child: Text('No mothers found.'))
        else
          ...visibleMothers.map((mother) {
            final children = _childrenForMother(mother['id']);
            return Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.pregnant_woman)),
                title: Text(mother['name']?.toString() ?? 'Mother'),
                subtitle: Text(
                  '${mother['phone'] ?? ''} • ${children.length} child'
                  '${children.length == 1 ? '' : 'ren'} • '
                  '${mother['is_active'] == false ? 'Inactive' : 'Active'}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _open(PatientRecordScreen(
                  mother: mother,
                  children: children,
                  apiService: widget.apiService,
                  session: widget.session,
                )),
              ),
            );
          }),
        const SizedBox(height: 16),
        Text('Children', style: Theme.of(context).textTheme.titleLarge),
        ...Store.children.map(_childTile),
      ],
    );
  }

  String _patientQuery = '';

  bool _matchesPatient(Map<String, dynamic> mother) {
    if (_patientQuery.isEmpty) return true;
    final text = '${mother['name']} ${mother['phone']} ${mother['village']}'
        .toLowerCase();
    return text.contains(_patientQuery);
  }

  List<Map<String, dynamic>> _childrenForMother(Object? motherId) =>
      Store.children.where((child) => child['mother_id'] == motherId).toList();

  Widget _buildMotherChildren() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Your children', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        if (Store.children.isEmpty)
          const Card(
            child: ListTile(
              leading: Icon(Icons.child_care),
              title: Text('No child records are linked to your account yet.'),
            ),
          )
        else
          ...Store.children.expand((child) {
            final vaccines = Store.vaccinations
                .where((record) => record['child_id'] == child['id'])
                .toList();
            return [
              _childTile(child),
              growthChart(context, child['id'] as int?),
              const SizedBox(height: 8),
              ImmunizationScheduleChart(
                child: child,
                vaccinations: vaccines,
              ),
              const SizedBox(height: 8),
            ];
          }),
        AnnualImmunizationLineChart(
          vaccinations: Store.vaccinations,
        ),
        Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(
                  'Uganda routine immunisation schedule',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Use this guide with your child’s health card and confirm each visit with a health worker.',
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.all(12),
                child: AspectRatio(
                  aspectRatio: 768 / 1152,
                  child: Image.asset(
                    'assets/images/uganda_immunization_schedule.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
          ),
        ),
        _buildAdditionalBabyGuide(),
      ],
    );
  }

  Widget _buildAdditionalBabyGuide() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              'Additional baby-vaccine infographic',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Reference image only: schedules can differ from Uganda’s. Follow the current child health card and ask a health worker if anything differs.',
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.all(12),
            child: AspectRatio(
              aspectRatio: 401 / 600,
              child: Image.asset(
                'assets/images/baby_vaccination_reference.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _childTile(Map<String, dynamic> child) {
    final mother = Store.mothers
        .where((item) => item['id'] == child['mother_id'])
        .firstOrNull;
    return Card(
      color: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [_dashboardBlue, _dashboardPink],
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: ListTile(
          leading: const CircleAvatar(child: Icon(Icons.child_care)),
          title: Text(child['name']?.toString() ?? 'Child'),
          subtitle: Text(
            'Born ${child['dob'] ?? '—'}'
            '${_isMother || mother == null ? '' : ' • Mother: ${mother['name']}'}',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _open(PatientRecordScreen(
            mother: mother ?? const <String, dynamic>{},
            children: [child],
            apiService: widget.apiService,
            session: widget.session,
            selectedChildId: child['id'] as int?,
          )),
        ),
      ),
    );
  }

  Widget _buildAlerts() {
    final overdue = Store.vaccinations.where((v) {
      final due = DateTime.tryParse(v['date_due']?.toString() ?? '');
      return v['status']?.toString().toLowerCase() != 'given' &&
          due != null &&
          due.isBefore(DateTime.now());
    }).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Vaccine alerts', style: Theme.of(context).textTheme.titleLarge),
        if (overdue.isEmpty)
          const Card(child: ListTile(title: Text('No overdue vaccines.')))
        else
          ...overdue.map((record) => _vaccineTile(record)),
        const SizedBox(height: 16),
        Text('Reminders', style: Theme.of(context).textTheme.titleLarge),
        if (Store.reminders.isEmpty)
          const Card(child: ListTile(title: Text('No reminders.')))
        else
          ...Store.reminders.map((record) => Card(
                child: ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: Text(record['message']?.toString() ?? 'Reminder'),
                  subtitle: Text(
                    'Date: ${record['send_date'] ?? '—'} • '
                    'Sent: ${record['sent'] == true ? 'Yes' : 'No'}',
                  ),
                ),
              )),
      ],
    );
  }

  Widget _vaccineTile(Map<String, dynamic> record) {
    final child = Store.children
        .where((item) => item['id'] == record['child_id'])
        .firstOrNull;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.vaccines),
        title: Text('${child?['name'] ?? 'Child'} • ${record['vaccine']}'),
        subtitle: Text(
          'Due ${record['date_due'] ?? '—'} • ${record['status'] ?? 'Pending'}',
        ),
      ),
    );
  }

  Widget _buildProfile() {
    final mother = Store.mothers.isEmpty ? null : Store.mothers.first;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(_me['name']?.toString() ?? widget.session.name),
            subtitle: Text(widget.session.role.replaceAll('_', ' ')),
          ),
        ),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.email_outlined),
                title: const Text('Email'),
                subtitle: Text(_me['email']?.toString() ?? 'Not recorded'),
              ),
              ListTile(
                leading: const Icon(Icons.phone_outlined),
                title: const Text('Phone'),
                subtitle: Text(_me['phone']?.toString() ?? 'Not recorded'),
              ),
              if (_isMother && mother != null) ...[
                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: const Text('Village'),
                  subtitle:
                      Text(mother['village']?.toString() ?? 'Not recorded'),
                ),
                ListTile(
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: const Text('Date of birth'),
                  subtitle: Text(mother['dob']?.toString() ?? 'Not recorded'),
                ),
                ListTile(
                  leading: const Icon(Icons.event_outlined),
                  title: const Text('Expected due date'),
                  subtitle:
                      Text(mother['due_date']?.toString() ?? 'Not recorded'),
                ),
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text("Father's name"),
                  subtitle: Text(
                      mother['father_name']?.toString().isNotEmpty == true
                          ? mother['father_name'].toString()
                          : 'Not recorded'),
                ),
                ListTile(
                  title: const Text("Father's phone and occupation"),
                  subtitle: Text(
                    '${mother['father_phone'] ?? 'No phone'} • '
                    '${mother['father_occupation'] ?? 'No occupation'}',
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 216, 39, 107),
        foregroundColor: const Color.fromARGB(255, 134, 58, 90),
        surfaceTintColor: const Color.fromARGB(0, 34, 141, 141),
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color.fromARGB(255, 233, 106, 149)),
        actionsIconTheme: const IconThemeData(color: Color.fromARGB(255, 81, 164, 231)),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFFC2185B), Color(0xFF1976D2)],
            ),
          ),
        ),
        title: Text(
          _tabTitle,
          style: const TextStyle(color: Color.fromARGB(255, 108, 110, 228)),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loading ? null : _refreshAll,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Log out',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_loadError != null)
                  MaterialBanner(
                    content: Text(_loadError!),
                    actions: [
                      TextButton(
                        onPressed: _refreshAll,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                Expanded(child: _selectedPage()),
              ],
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        indicatorColor:
            _isMother && _selectedTab == 3 ? const Color.fromARGB(255, 224, 94, 138) : null,
        destinations: _destinations,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
      ),
    );
  }
}
