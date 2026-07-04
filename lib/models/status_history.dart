class StatusHistory {
  final int? historyId;
  final String status;
  final String? remarks;
  final DateTime? updateAt;
  final int complaintId;
  final String userId;

  StatusHistory({
    this.historyId,
    required this.status,
    this.remarks,
    this.updateAt,
    required this.complaintId,
    required this.userId,
  });

  factory StatusHistory.fromJson(Map<String, dynamic> json) {
    return StatusHistory(
      historyId: json['HistoryID'],
      status: json['Status'],
      remarks: json['Remarks'],
      updateAt: json['UpdateAt'] != null ? DateTime.parse(json['UpdateAt']) : null,
      complaintId: json['ComplaintID'],
      userId: json['UserID'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (historyId != null) 'HistoryID': historyId,
      'Status': status,
      'Remarks': remarks,
      'ComplaintID': complaintId,
      'UserID': userId,
    };
  }
}