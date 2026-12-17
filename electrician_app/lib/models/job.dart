/// models/job.dart
/// ─────────────────
/// Represents a job assignment from the server.

class Job {
  final int    assignmentId;
  final String assignmentStatus; // PENDING, ACCEPTED, COMPLETED, REJECTED
  final String assignedAt;
  final int    complaintId;
  final String type;             // PERSONAL (always for electricians)
  final String location;
  final String? photoUrl;
  final String complaintStatus;
  final String createdAt;
  final String userName;
  final String userPhone;

  const Job({
    required this.assignmentId,
    required this.assignmentStatus,
    required this.assignedAt,
    required this.complaintId,
    required this.type,
    required this.location,
    this.photoUrl,
    required this.complaintStatus,
    required this.createdAt,
    required this.userName,
    required this.userPhone,
  });

  factory Job.fromJson(Map<String, dynamic> j) {
    return Job(
      assignmentId:     j['assignment_id']     as int,
      assignmentStatus: j['assignment_status']  as String,
      assignedAt:       j['assigned_at']        as String,
      complaintId:      j['complaint_id']       as int,
      type:             j['type']               as String,
      location:         j['location']           as String,
      photoUrl:         j['photo_url']          as String?,
      complaintStatus:  j['complaint_status']   as String,
      createdAt:        j['created_at']         as String,
      userName:         j['user_name']          as String,
      userPhone:        j['user_phone']         as String,
    );
  }

  bool get isPending   => assignmentStatus == 'PENDING';
  bool get isAccepted  => assignmentStatus == 'ACCEPTED';
  bool get isCompleted => assignmentStatus == 'COMPLETED';
}
