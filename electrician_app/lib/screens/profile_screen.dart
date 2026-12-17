/// screens/profile_screen.dart
/// ─────────────────────────────
/// Electrician's profile screen showing their stats:
/// total jobs, completed, active, rejected.

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../widgets/app_theme.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final int electricianId;
  const ProfileScreen({super.key, required this.electricianId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool   _isLoading = true;
  Map<String, dynamic>? _profile;
  Map<String, dynamic>? _stats;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final result = await ElectricianApiService.getProfile(widget.electricianId);
    if (!mounted) return;
    if (result['success'] == true) {
      setState(() {
        _profile  = result['profile'];
        _stats    = result['stats'];
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      backgroundColor: EColors.background,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: EColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // ── Profile card ────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [EColors.primary, Color(0xFFBF360C)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: EColors.primary.withOpacity(0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        // Avatar
                        Container(
                          width: 80, height: 80,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.engineering,
                              size: 44, color: Colors.white),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          _profile?['name'] ?? '',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _profile?['phone'] ?? '',
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                        // Online/offline badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: (_profile?['availability'] == true)
                                ? EColors.success.withOpacity(0.25)
                                : Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: (_profile?['availability'] == true)
                                  ? EColors.success
                                  : Colors.white38,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8, height: 8,
                                decoration: BoxDecoration(
                                  color: (_profile?['availability'] == true)
                                      ? EColors.success
                                      : Colors.white54,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                (_profile?['availability'] == true)
                                    ? 'Currently Online'
                                    : 'Currently Offline',
                                style: TextStyle(
                                  color: (_profile?['availability'] == true)
                                      ? EColors.success
                                      : Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Stats heading ───────────────
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Your Performance',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: EColors.textPrimary),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ── Stats grid ──────────────────
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.4,
                    children: [
                      _StatCard(
                        label: 'Total Jobs',
                        value: '${_stats?['total'] ?? 0}',
                        icon:  Icons.work_outline,
                        color: EColors.primary,
                      ),
                      _StatCard(
                        label: 'Completed',
                        value: '${_stats?['completed'] ?? 0}',
                        icon:  Icons.check_circle_outline,
                        color: EColors.success,
                      ),
                      _StatCard(
                        label: 'Active',
                        value: '${_stats?['active'] ?? 0}',
                        icon:  Icons.engineering,
                        color: Colors.blue,
                      ),
                      _StatCard(
                        label: 'Missed',
                        value: '${_stats?['rejected'] ?? 0}',
                        icon:  Icons.cancel_outlined,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // ── Logout button ───────────────
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _logout,
                      icon: const Icon(Icons.logout, color: EColors.danger),
                      label: const Text('Logout',
                          style: TextStyle(color: EColors.danger)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: EColors.danger),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

// ── Stat card ────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String   label;
  final String   value;
  final IconData icon;
  final Color    color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
                fontSize: 12, color: EColors.textGrey),
          ),
        ],
      ),
    );
  }
}
