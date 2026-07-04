class OfficerAssignment {
  final int? assignmentId;
  final DateTime? assignDate;
  final int complaintId;
  final String officerId;

  OfficerAssignment({
    this.assignmentId,
    this.assignDate,
    required this.complaintId,
    required this.officerId,
  });

  factory OfficerAssignment.fromJson(Map<String, dynamic> json) {
    return OfficerAssignment(
      assignmentId: json['AssignmentID'],
      assignDate: json['AssignDate'] != null ? DateTime.parse(json['AssignDate']) : null,
      complaintId: json['ComplaintID'],
      officerId: json['OfficerID'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (assignmentId != null) 'AssignmentID': assignmentId,
      'ComplaintID': complaintId,
      'OfficerID': officerId,
    };
  }
}