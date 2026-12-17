/// screens/home_screen.dart
/// ─────────────────────────
/// Main dashboard with 3 tabs:
///   1. NEW JOBS   — pending assignments to accept/reject
///   2. ACTIVE     — accepted jobs in progress
///   3. HISTORY    — completed / missed jobs
/// Plus: online/offline toggle in the app bar

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/job.dart';
import '../services/api_service.dart';
import '../widgets/app_theme.dart';
import 'job_detail_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  String _name         = '';
  int    _id           = 0;
  bool   _isAvailable  = true;
  bool   _isLoading    = true;
  bool   _isTogglingAvailability = false;

  List<Job> _pending   = [];
  List<Job> _active    = [];
  List<Job> _history   = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadPrefs().then((_) => _loadJobs());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _name        = prefs.getString('e_name')         ?? '';
      _id          = prefs.getInt('e_id')              ?? 0;
      _isAvailable = prefs.getBool('e_availability')   ?? true;
    });
  }

  Future<void> _loadJobs() async {
    setState(() => _isLoading = true);
    final result = await ElectricianApiService.getMyJobs(_id);
    if (!mounted) return;
    if (result['success'] == true) {
      setState(() {
        _pending = (result['pending'] as List).map((j) => Job.fromJson(j)).toList();
        _active  = (result['active']  as List).map((j) => Job.fromJson(j)).toList();
        _history = (result['history'] as List).map((j) => Job.fromJson(j)).toList();
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleAvailability() async {
    setState(() => _isTogglingAvailability = true);
    final newVal = !_isAvailable;
    final result = await ElectricianApiService.toggleAvailability(
      electricianId: _id,
      availability:  newVal,
    );
    if (!mounted) return;
    setState(() => _isTogglingAvailability = false);

    if (result['success'] == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('e_availability', newVal);
      setState(() => _isAvailable = newVal);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? ''),
          backgroundColor: newVal ? EColors.success : EColors.danger,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout', style: TextStyle(color: EColors.danger)),
          ),
        ],
      ),
    );
    if (ok == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      if (!mounted) return;
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EColors.background,
      appBar: AppBar(
        title: Column(
          children: [
            const Text('PowerAlert'),
            Text(
              'Electrician Panel',
              style: TextStyle(
                  fontSize: 11, color: Colors.white.withOpacity(0.8)),
            ),
          ],
        ),
        actions: [
          // Online / Offline toggle
          _isTogglingAvailability
              ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white)),
                )
              : GestureDetector(
                  onTap: _toggleAvailability,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _isAvailable
                          ? EColors.success.withOpacity(0.25)
                          : EColors.danger.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _isAvailable ? EColors.success : EColors.danger,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8, height: 8,
                          decoration: BoxDecoration(
                            color: _isAvailable ? EColors.success : EColors.danger,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _isAvailable ? 'Online' : 'Offline',
                          style: TextStyle(
                            color: _isAvailable ? EColors.success : EColors.danger,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

          // Profile
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profile',
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => ProfileScreen(electricianId: _id))),
          ),

          // Logout
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: EColors.secondary,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('New Jobs'),
                  if (_pending.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: const BoxDecoration(
                        color: EColors.secondary,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${_pending.length}',
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87),
                      ),
                    )
                  ]
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Active'),
                  if (_active.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: const BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                      ),
                      child: Text('${_active.length}',
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                    )
                  ]
                ],
              ),
            ),
            const Tab(text: 'History'),
          ],
        ),
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: EColors.primary))
          : RefreshIndicator(
              onRefresh: _loadJobs,
              color: EColors.primary,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _JobList(
                    jobs: _pending,
                    emptyIcon: Icons.inbox_outlined,
                    emptyTitle: 'No New Jobs',
                    emptySubtitle: 'New job requests will appear here.\nMake sure you are Online!',
                    electricianId: _id,
                    onRefresh: _loadJobs,
                  ),
                  _JobList(
                    jobs: _active,
                    emptyIcon: Icons.work_outline,
                    emptyTitle: 'No Active Jobs',
                    emptySubtitle: 'Jobs you accept will appear here.',
                    electricianId: _id,
                    onRefresh: _loadJobs,
                  ),
                  _JobList(
                    jobs: _history,
                    emptyIcon: Icons.history,
                    emptyTitle: 'No History Yet',
                    emptySubtitle: 'Your completed and missed jobs\nwill appear here.',
                    electricianId: _id,
                    onRefresh: _loadJobs,
                  ),
                ],
              ),
            ),
    );
  }
}

// ── Job List widget ──────────────────────────────────────────────────
class _JobList extends StatelessWidget {
  final List<Job>    jobs;
  final IconData     emptyIcon;
  final String       emptyTitle;
  final String       emptySubtitle;
  final int          electricianId;
  final VoidCallback onRefresh;

  const _JobList({
    required this.jobs,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.electricianId,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (jobs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: EColors.primary.withOpacity(0.07),
                  shape: BoxShape.circle,
                ),
                child: Icon(emptyIcon, size: 50, color: EColors.primary),
              ),
              const SizedBox(height: 18),
              Text(emptyTitle,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(emptySubtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: EColors.textGrey, height: 1.5)),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: jobs.length,
      itemBuilder: (ctx, i) => _JobCard(
        job:           jobs[i],
        electricianId: electricianId,
        onAction:      onRefresh,
      ),
    );
  }
}

// ── Single Job Card ──────────────────────────────────────────────────
class _JobCard extends StatelessWidget {
  final Job          job;
  final int          electricianId;
  final VoidCallback onAction;

  const _JobCard({
    required this.job,
    required this.electricianId,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = jobStatusColor(job.assignmentStatus);

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => JobDetailScreen(
            job:           job,
            electricianId: electricianId,
            onAction:      onAction,
          ),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: job.isPending
              ? Border.all(color: Colors.orange.withOpacity(0.4), width: 1.5)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            // Top bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.08),
                borderRadius: const BorderRadius.only(
                  topLeft:  Radius.circular(18),
                  topRight: Radius.circular(18),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 10, height: 10,
                    decoration: BoxDecoration(
                        color: statusColor, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    jobStatusLabel(job.assignmentStatus),
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const Spacer(),
                  Text('#${job.complaintId}',
                      style: const TextStyle(
                          color: EColors.textGrey, fontSize: 12)),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User name
                  Row(
                    children: [
                      const Icon(Icons.person_outline,
                          size: 16, color: EColors.textGrey),
                      const SizedBox(width: 6),
                      Text(job.userName,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Location
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 16, color: EColors.textGrey),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(job.location,
                            style: const TextStyle(
                                fontSize: 13,
                                color: EColors.textPrimary,
                                height: 1.4)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Bottom row: time + tap hint
                  Row(
                    children: [
                      const Icon(Icons.schedule, size: 14, color: EColors.textGrey),
                      const SizedBox(width: 4),
                      Text(_fmt(job.createdAt),
                          style: const TextStyle(
                              fontSize: 11, color: EColors.textGrey)),
                      const Spacer(),
                      if (job.isPending)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: EColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Tap to Accept →',
                            style: TextStyle(
                                fontSize: 11,
                                color: EColors.primary,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(String s) {
    try {
      final dt = DateTime.parse(s).toLocal();
      final months = ['','Jan','Feb','Mar','Apr','May','Jun',
                      'Jul','Aug','Sep','Oct','Nov','Dec'];
      final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
      final m = dt.minute.toString().padLeft(2, '0');
      final ap = dt.hour >= 12 ? 'PM' : 'AM';
      return '${dt.day} ${months[dt.month]}  •  $h:$m $ap';
    } catch (_) { return s; }
  }
}
