/// screens/status_screen.dart
/// ────────────────────────────
/// Shows all complaints submitted by the logged-in user.
/// Each card shows: type, location, status, and (for PERSONAL)
/// the assigned electrician's name and phone.

import 'package:flutter/material.dart';

import '../models/complaint.dart';
import '../services/api_service.dart';
import '../widgets/app_theme.dart';

class StatusScreen extends StatefulWidget {
  final int userId;
  const StatusScreen({super.key, required this.userId});

  @override
  State<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends State<StatusScreen> {
  List<Complaint> _complaints = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadComplaints();
  }

  Future<void> _loadComplaints() async {
    setState(() { _isLoading = true; _error = null; });

    final result = await ApiService.getUserComplaints(widget.userId);

    if (!mounted) return;

    if (result['success'] == true) {
      final list = result['complaints'] as List;
      setState(() {
        _complaints = list.map((j) => Complaint.fromJson(j)).toList();
        _isLoading  = false;
      });
    } else {
      setState(() {
        _error     = result['message'] ?? 'Failed to load complaints';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Complaints'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _loadComplaints,
          ),
        ],
      ),
      backgroundColor: AppColors.background,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: 14),
            Text('Loading your complaints...', style: TextStyle(color: AppColors.textGrey)),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off, size: 56, color: Colors.grey),
              const SizedBox(height: 16),
              Text(_error!, textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textGrey)),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _loadComplaints,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_complaints.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.inbox_outlined,
                    size: 56, color: AppColors.primary),
              ),
              const SizedBox(height: 20),
              const Text('No Complaints Yet',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text(
                'You haven\'t submitted any complaints yet.\nTap the + button to report an issue.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textGrey, height: 1.5),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadComplaints,
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _complaints.length + 1, // +1 for header
        itemBuilder: (ctx, index) {
          if (index == 0) return _buildHeader();
          final complaint = _complaints[index - 1];
          return _ComplaintCard(complaint: complaint);
        },
      ),
    );
  }

  Widget _buildHeader() {
    final pending  = _complaints.where((c) => c.status == 'PENDING').length;
    final assigned = _complaints.where((c) => c.status == 'ASSIGNED').length;
    final resolved = _complaints.where((c) => c.status == 'RESOLVED').length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${_complaints.length} total complaint(s)',
              style: const TextStyle(
                  fontWeight: FontWeight.w600, color: AppColors.textGrey)),
          const SizedBox(height: 12),
          Row(
            children: [
              _StatBadge('Pending',  pending,  Colors.orange),
              const SizedBox(width: 8),
              _StatBadge('Assigned', assigned, Colors.blue),
              const SizedBox(width: 8),
              _StatBadge('Resolved', resolved, Colors.green),
            ],
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

// ── Summary stat badge ───────────────────────────────────────────────
class _StatBadge extends StatelessWidget {
  final String label;
  final int    count;
  final Color  color;
  const _StatBadge(this.label, this.count, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        '$count $label',
        style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

// ── Single complaint card ────────────────────────────────────────────
class _ComplaintCard extends StatelessWidget {
  final Complaint complaint;
  const _ComplaintCard({required this.complaint});

  Color get _statusColor => statusColor(complaint.status);

  @override
  Widget build(BuildContext context) {
    final isPersonal = complaint.isPersonal;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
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
          // ── Top colored header ──────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: (isPersonal ? AppColors.primary : const Color(0xFF00838F))
                  .withOpacity(0.07),
              borderRadius: const BorderRadius.only(
                topLeft:  Radius.circular(18),
                topRight: Radius.circular(18),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isPersonal ? Icons.home_outlined : Icons.location_city_outlined,
                  color: isPersonal ? AppColors.primary : const Color(0xFF00838F),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  isPersonal ? 'Personal Failure' : 'Street Failure',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: isPersonal ? AppColors.primary : const Color(0xFF00838F),
                  ),
                ),
                const Spacer(),
                // Complaint ID
                Text(
                  '#${complaint.id}',
                  style: const TextStyle(
                    color: AppColors.textGrey,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // ── Body ────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status badge
                Row(
                  children: [
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: _statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                        border:
                            Border.all(color: _statusColor.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8, height: 8,
                            decoration: BoxDecoration(
                              color: _statusColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            complaint.statusLabel,
                            style: TextStyle(
                              color: _statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Location
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on_outlined,
                        size: 16, color: AppColors.textGrey),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        complaint.location,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Date
                Row(
                  children: [
                    const Icon(Icons.schedule, size: 15, color: AppColors.textGrey),
                    const SizedBox(width: 6),
                    Text(
                      _formatDate(complaint.createdAt),
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textGrey),
                    ),
                  ],
                ),

                // ── Electrician info (PERSONAL only) ──
                if (isPersonal && complaint.electricianName != null) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade100),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.engineering,
                              color: AppColors.primary, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Assigned Electrician',
                                style: TextStyle(
                                    fontSize: 11, color: AppColors.textGrey),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                complaint.electricianName!,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (complaint.electricianPhone != null)
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.phone,
                                color: AppColors.primary, size: 18),
                          ),
                      ],
                    ),
                  ),
                ],

                // ── No electrician yet (PERSONAL, pending) ──
                if (isPersonal &&
                    complaint.electricianName == null &&
                    complaint.status == 'PENDING') ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  const Row(
                    children: [
                      SizedBox(
                        width: 16, height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Waiting for an electrician to accept...',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textGrey),
                      ),
                    ],
                  ),
                ],

                // ── Government office info (STREET) ──
                if (!isPersonal && complaint.status == 'SENT_TO_OFFICE') ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.teal.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.teal.shade100),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.business, color: Colors.teal, size: 20),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Forwarded to the nearest government electricity office.',
                            style: TextStyle(fontSize: 12, color: Colors.teal),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final dt = DateTime.parse(dateStr).toLocal();
      final months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
      final m = dt.minute.toString().padLeft(2, '0');
      final ap = dt.hour >= 12 ? 'PM' : 'AM';
      return '${dt.day} ${months[dt.month]} ${dt.year}  •  $h:$m $ap';
    } catch (_) {
      return dateStr;
    }
  }
}
