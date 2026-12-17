/// screens/job_detail_screen.dart
/// ─────────────────────────────────
/// Full detail view for a single job.
/// Shows: user info, location, photo, complaint ID, status
/// Action buttons based on status:
///   PENDING  → ✅ Accept Job
///   ACCEPTED → ✅ Mark as Complete
///   COMPLETED/REJECTED → read-only view

import 'package:flutter/material.dart';
import '../models/job.dart';
import '../services/api_service.dart';
import '../widgets/app_theme.dart';

class JobDetailScreen extends StatefulWidget {
  final Job          job;
  final int          electricianId;
  final VoidCallback onAction; // refresh home screen

  const JobDetailScreen({
    super.key,
    required this.job,
    required this.electricianId,
    required this.onAction,
  });

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  bool _isLoading = false;

  Future<void> _acceptJob() async {
    final confirmed = await _confirm(
      title:   'Accept this job?',
      message: 'You will be assigned to this complaint and marked as busy.',
      action:  'Accept',
      color:   EColors.success,
    );
    if (!confirmed) return;

    setState(() => _isLoading = true);
    final result = await ElectricianApiService.acceptJob(
      complaintId:   widget.job.complaintId,
      electricianId: widget.electricianId,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    _showResultSnack(result);
    if (result['success'] == true) {
      widget.onAction();
      Navigator.pop(context);
    }
  }

  Future<void> _completeJob() async {
    final confirmed = await _confirm(
      title:   'Mark as Completed?',
      message: 'Confirm that the electricity issue has been resolved.',
      action:  'Complete',
      color:   Colors.blue,
    );
    if (!confirmed) return;

    setState(() => _isLoading = true);
    final result = await ElectricianApiService.completeJob(
      complaintId:   widget.job.complaintId,
      electricianId: widget.electricianId,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    _showResultSnack(result);
    if (result['success'] == true) {
      widget.onAction();
      Navigator.pop(context);
    }
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String action,
    required Color  color,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title),
        content: Text(message, style: const TextStyle(height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: color),
            child: Text(action),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _showResultSnack(Map<String, dynamic> result) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message'] ?? ''),
        backgroundColor: result['success'] == true ? EColors.success : EColors.danger,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final job   = widget.job;
    final color = jobStatusColor(job.assignmentStatus);

    return Scaffold(
      appBar: AppBar(
        title: Text('Job #${job.complaintId}'),
        backgroundColor: EColors.primary,
      ),
      backgroundColor: EColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Status banner ─────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color.withOpacity(0.15), color.withOpacity(0.05)],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(_statusIcon(job.assignmentStatus),
                        color: color, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        jobStatusLabel(job.assignmentStatus),
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        _statusDesc(job.assignmentStatus),
                        style: const TextStyle(
                            color: EColors.textGrey, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Customer info card ─────────────
            _SectionCard(
              title: 'Customer Details',
              icon: Icons.person_outline,
              child: Column(
                children: [
                  _InfoRow(Icons.person, 'Name',  job.userName),
                  const SizedBox(height: 10),
                  _InfoRow(Icons.phone, 'Phone', job.userPhone),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ── Complaint info card ─────────────
            _SectionCard(
              title: 'Complaint Details',
              icon: Icons.bolt_outlined,
              child: Column(
                children: [
                  _InfoRow(Icons.tag,              'ID',       '#${job.complaintId}'),
                  const SizedBox(height: 10),
                  _InfoRow(Icons.category_outlined, 'Type',    job.type),
                  const SizedBox(height: 10),
                  _InfoRow(Icons.location_on_outlined, 'Location', job.location),
                  const SizedBox(height: 10),
                  _InfoRow(Icons.schedule, 'Reported', _fmt(job.createdAt)),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ── Photo (if available) ─────────────
            if (job.photoUrl != null) ...[
              _SectionCard(
                title: 'Failure Photo',
                icon: Icons.photo_outlined,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    // Replace 10.0.2.2 with your backend IP if needed
                    'http://10.0.2.2:3000${job.photoUrl}',
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: 200,
                    errorBuilder: (_, __, ___) => Container(
                      height: 100,
                      color: Colors.grey.shade100,
                      child: const Center(
                        child: Text('Photo unavailable',
                            style: TextStyle(color: EColors.textGrey)),
                      ),
                    ),
                    loadingBuilder: (ctx, child, progress) {
                      if (progress == null) return child;
                      return SizedBox(
                        height: 100,
                        child: Center(
                          child: CircularProgressIndicator(
                            value: progress.expectedTotalBytes != null
                                ? progress.cumulativeBytesLoaded /
                                    progress.expectedTotalBytes!
                                : null,
                            color: EColors.primary,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],

            const SizedBox(height: 8),

            // ── Action Buttons ────────────────────
            if (job.isPending) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _acceptJob,
                  style: ElevatedButton.styleFrom(backgroundColor: EColors.success),
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white))
                      : const Icon(Icons.check_circle_outline),
                  label: Text(_isLoading ? 'Accepting...' : 'Accept This Job'),
                ),
              ),
              const SizedBox(height: 12),
              // Show note about first-come first-served
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.timer_outlined, size: 16, color: Colors.orange),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'First electrician to accept gets the job. Act fast!',
                        style: TextStyle(fontSize: 12, color: Colors.orange),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if (job.isAccepted) ...[
              // Call customer button
              OutlinedButton.icon(
                onPressed: () {}, // integrate url_launcher in production
                icon: const Icon(Icons.phone_outlined),
                label: Text('Call ${job.userName} (${job.userPhone})'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  side: const BorderSide(color: EColors.primary),
                  foregroundColor: EColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _completeJob,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700),
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white))
                      : const Icon(Icons.task_alt),
                  label: Text(_isLoading ? 'Completing...' : 'Mark as Completed'),
                ),
              ),
            ],

            if (job.isCompleted)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, color: EColors.success, size: 22),
                    SizedBox(width: 10),
                    Text(
                      'Job Completed Successfully',
                      style: TextStyle(
                          color: EColors.success, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  IconData _statusIcon(String s) {
    switch (s) {
      case 'PENDING':   return Icons.notification_important_outlined;
      case 'ACCEPTED':  return Icons.engineering;
      case 'COMPLETED': return Icons.check_circle_outline;
      default:          return Icons.cancel_outlined;
    }
  }

  String _statusDesc(String s) {
    switch (s) {
      case 'PENDING':   return 'Waiting for you to accept';
      case 'ACCEPTED':  return 'You are assigned — go fix it!';
      case 'COMPLETED': return 'Great work — job is done!';
      default:          return 'Another electrician took this job';
    }
  }

  String _fmt(String s) {
    try {
      final dt = DateTime.parse(s).toLocal();
      final months = ['','Jan','Feb','Mar','Apr','May','Jun',
                      'Jul','Aug','Sep','Oct','Nov','Dec'];
      final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
      final m = dt.minute.toString().padLeft(2, '0');
      final ap = dt.hour >= 12 ? 'PM' : 'AM';
      return '${dt.day} ${months[dt.month]} ${dt.year}, $h:$m $ap';
    } catch (_) { return s; }
  }
}

// ── Reusable section card ────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  final String  title;
  final IconData icon;
  final Widget  child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: EColors.primary),
              const SizedBox(width: 7),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: EColors.primary,
                ),
              ),
            ],
          ),
          const Divider(height: 18),
          child,
        ],
      ),
    );
  }
}

// ── Info row inside a card ───────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   value;

  const _InfoRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: EColors.textGrey),
        const SizedBox(width: 10),
        SizedBox(
          width: 72,
          child: Text(
            '$label:',
            style: const TextStyle(color: EColors.textGrey, fontSize: 13),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: EColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
