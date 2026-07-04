class Complaint {
  final int? complaintId;
  final String complaintTitle;
  final String complaintDesc;
  final String incidentLocation;
  final DateTime incidentDate;
  final String complaintStatus;
  final DateTime? createdAt;
  final int categoryId;
  final String userId;

  Complaint({
    this.complaintId,
    required this.complaintTitle,
    required this.complaintDesc,
    required this.incidentLocation,
    required this.incidentDate,
    this.complaintStatus = 'Pending',
    this.createdAt,
    required this.categoryId,
    required this.userId,
  });

  factory Complaint.fromJson(Map<String, dynamic> json) {
    return Complaint(
      complaintId: json['ComplaintID'],
      complaintTitle: json['ComplaintTitle'],
      complaintDesc: json['ComplaintDesc'],
      incidentLocation: json['IncidentLocation'],
      incidentDate: DateTime.parse(json['IncidentDate']),
      complaintStatus: json['ComplaintStatus'] ?? 'Pending',
      createdAt: json['CreatedAt'] != null ? DateTime.parse(json['CreatedAt']) : null,
      categoryId: json['CategoryID'],
      userId: json['UserID'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (complaintId != null) 'ComplaintID': complaintId,
      'ComplaintTitle': complaintTitle,
      'ComplaintDesc': complaintDesc,
      'IncidentLocation': incidentLocation,
      'IncidentDate': incidentDate.toIso8601String(),
      'ComplaintStatus': complaintStatus,
      'CategoryID': categoryId,
      'UserID': userId,
    };
  }
}