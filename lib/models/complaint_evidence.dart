class ComplaintEvidence {
  final int? evidenceId;
  final String imgUrl;
  final DateTime? uploadDate;
  final int complaintId;

  ComplaintEvidence({
    this.evidenceId,
    required this.imgUrl,
    this.uploadDate,
    required this.complaintId,
  });

  factory ComplaintEvidence.fromJson(Map<String, dynamic> json) {
    return ComplaintEvidence(
      evidenceId: json['EvidenceID'],
      imgUrl: json['ImgURL'],
      uploadDate: json['UploadDate'] != null ? DateTime.parse(json['UploadDate']) : null,
      complaintId: json['ComplaintID'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (evidenceId != null) 'EvidenceID': evidenceId,
      'ImgURL': imgUrl,
      'ComplaintID': complaintId,
    };
  }
}