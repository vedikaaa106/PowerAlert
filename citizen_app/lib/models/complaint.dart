/// models/complaint.dart
/// ──────────────────────
/// Represents a single electricity failure complaint.

class Complaint {
  final int     id;
  final int     userId;
  final String  type;      // "PERSONAL" or "STREET"
  final String  location;
  final String? photoUrl;
  final String  status;
  final String  createdAt;
  final String? electricianName;
  final String? electricianPhone;

  const Complaint({
    required this.id,
    required this.userId,
    required this.type,
    required this.location,
    this.photoUrl,
    required this.status,
    required this.createdAt,
    this.electricianName,
    this.electricianPhone,
  });

  factory Complaint.fromJson(Map<String, dynamic> json) {
    return Complaint(
      id:               json['id'] as int,
      userId:           json['user_id'] as int,
      type:             json['type'] as String,
      location:         json['location'] as String,
      photoUrl:         json['photo_url'] as String?,
      status:           json['status'] as String,
      createdAt:        json['created_at'] as String,
      electricianName:  json['electrician_name'] as String?,
      electricianPhone: json['electrician_phone'] as String?,
    );
  }

  // Human-readable status label with emoji
  String get statusLabel {
    switch (status) {
      case 'PENDING':        return 'Pending';
      case 'ASSIGNED':       return 'Electrician Assigned';
      case 'IN_PROGRESS':    return 'In Progress';
      case 'RESOLVED':       return 'Resolved';
      case 'SENT_TO_OFFICE': return 'Sent to Government Office';
      default:               return status;
    }
  }

  bool get isPersonal => type == 'PERSONAL';
  bool get isResolved  => status == 'RESOLVED';
}
