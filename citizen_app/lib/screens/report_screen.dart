/// screens/report_screen.dart
/// ────────────────────────────
/// Form screen to submit a new electricity complaint.
/// Features:
///  • Shows the failure type (PERSONAL / STREET) passed from HomeScreen
///  • Location text input
///  • Optional photo — pick from gallery or camera
///  • Submits to POST /api/report-complaint
///  • Shows confirmation dialog on success

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/api_service.dart';
import '../widgets/app_theme.dart';
import 'status_screen.dart';

class ReportScreen extends StatefulWidget {
  final String failureType; // "PERSONAL" or "STREET"
  final int    userId;

  const ReportScreen({
    super.key,
    required this.failureType,
    required this.userId,
  });

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _formKey          = GlobalKey<FormState>();
  final _locationController = TextEditingController();

  File?  _selectedPhoto;
  bool   _isLoading = false;

  bool get _isPersonal => widget.failureType == 'PERSONAL';

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  // ── Photo picker ────────────────────────────
  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 80,
      );
      if (picked != null) {
        setState(() => _selectedPhoto = File(picked.path));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not access camera/gallery.')),
        );
      }
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Add Photo',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.camera_alt, color: Colors.white),
                ),
                title: const Text('Take a Photo'),
                onTap: () { Navigator.pop(context); _pickPhoto(ImageSource.camera); },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF7B1FA2),
                  child: Icon(Icons.photo_library, color: Colors.white),
                ),
                title: const Text('Choose from Gallery'),
                onTap: () { Navigator.pop(context); _pickPhoto(ImageSource.gallery); },
              ),
              if (_selectedPhoto != null)
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.danger,
                    child: Icon(Icons.delete, color: Colors.white),
                  ),
                  title: const Text('Remove Photo'),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _selectedPhoto = null);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Submit complaint ────────────────────────
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final result = await ApiService.reportComplaint(
      type:     widget.failureType,
      location: _locationController.text.trim(),
      photo:    _selectedPhoto,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success'] == true) {
      _showSuccessDialog(result);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Submission failed'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  void _showSuccessDialog(Map<String, dynamic> result) {
    final isPersonal = widget.failureType == 'PERSONAL';
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Success icon
            Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                color: Color(0xFFE8F5E9),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle, color: AppColors.success, size: 48),
            ),
            const SizedBox(height: 18),
            const Text(
              'Complaint Submitted!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              result['message'] ?? 'Your complaint has been registered.',
              style: const TextStyle(color: AppColors.textGrey, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),

            // Complaint ID badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Complaint ID: #${result['complaintId']}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Extra info
            if (isPersonal && result['notifiedElectricians'] != null)
              _InfoChip(
                icon: Icons.person_pin_circle,
                text: '${result['notifiedElectricians']} electrician(s) notified',
                color: Colors.blue,
              ),
            if (!isPersonal && result['forwardedTo'] != null) ...[
              _InfoChip(
                icon: Icons.business,
                text: result['forwardedTo']['name'],
                color: Colors.teal,
              ),
              _InfoChip(
                icon: Icons.phone,
                text: result['forwardedTo']['contact'],
                color: Colors.teal,
              ),
            ],

            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context); // close dialog
                      Navigator.pop(context); // back to home
                    },
                    child: const Text('Home'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context); // close dialog
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StatusScreen(userId: widget.userId),
                        ),
                      );
                    },
                    child: const Text('Track'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── UI ──────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final typeColor = _isPersonal ? AppColors.primary : const Color(0xFF00838F);
    final typeLabel = _isPersonal ? 'Personal Failure' : 'Street Failure';
    final typeIcon  = _isPersonal ? Icons.home_outlined : Icons.location_city_outlined;

    return Scaffold(
      appBar: AppBar(title: const Text('Report Failure')),
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Type indicator ────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: typeColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: typeColor.withOpacity(0.25)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: typeColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(typeIcon, color: typeColor, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Reporting',
                            style: TextStyle(fontSize: 11, color: AppColors.textGrey)),
                        Text(
                          typeLabel,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: typeColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── Location field ────────────────
              const Text('Location *',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _locationController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'e.g. House No. 42, Sector 5, Near Ram Temple, Mumbai',
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 36),
                    child: Icon(Icons.location_on_outlined),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Please enter the location';
                  if (v.trim().length < 10) return 'Please provide a more specific location';
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // ── Photo section ─────────────────
              const Text('Photo (Optional)',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _showPhotoOptions,
                child: Container(
                  height: _selectedPhoto != null ? 200 : 130,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _selectedPhoto != null
                          ? AppColors.primary
                          : Colors.grey.shade300,
                      width: _selectedPhoto != null ? 2 : 1,
                    ),
                  ),
                  child: _selectedPhoto != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(13),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(_selectedPhoto!, fit: BoxFit.cover),
                              Positioned(
                                top: 8, right: 8,
                                child: GestureDetector(
                                  onTap: () => setState(() => _selectedPhoto = null),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close, color: Colors.white, size: 18),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 8, right: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text('Tap to change',
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 11)),
                                ),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_outlined,
                                color: Colors.grey.shade400, size: 36),
                            const SizedBox(height: 8),
                            Text('Tap to add a photo',
                                style: TextStyle(color: Colors.grey.shade500)),
                            const SizedBox(height: 4),
                            Text('Camera or Gallery',
                                style: TextStyle(
                                    color: Colors.grey.shade400, fontSize: 12)),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 14),

              // ── Tips ──────────────────────────
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.lightbulb_outline, color: Colors.amber, size: 18),
                        SizedBox(width: 6),
                        Text('Tips for faster resolution',
                            style: TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...[
                      'Include landmark or house number in location',
                      'Photo helps electricians identify the issue faster',
                      _isPersonal
                          ? 'Stay available — an electrician will call you'
                          : 'Street issues may take 24–48 hours to resolve',
                    ].map((t) => Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• ', style: TextStyle(fontSize: 12)),
                          Expanded(
                              child: Text(t,
                                  style: const TextStyle(
                                      fontSize: 12, color: AppColors.textPrimary))),
                        ],
                      ),
                    )),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // ── Submit button ─────────────────
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _submit,
                  icon: _isLoading
                      ? const SizedBox(
                          height: 20, width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white),
                        )
                      : const Icon(Icons.send_rounded),
                  label: Text(
                    _isLoading ? 'Submitting...' : 'Submit Complaint',
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Cancel
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel',
                      style: TextStyle(color: AppColors.textGrey)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Small info chip used in success dialog ───────────────────────────
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String   text;
  final Color    color;
  const _InfoChip({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(text,
                style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
