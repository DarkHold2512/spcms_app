class ComplaintCategory {
  final int? categoryId;
  final String categoryName;
  final String? categoryDesc;

  ComplaintCategory({
    this.categoryId,
    required this.categoryName,
    this.categoryDesc,
  });

  factory ComplaintCategory.fromJson(Map<String, dynamic> json) {
    return ComplaintCategory(
      categoryId: json['CategoryID'],
      categoryName: json['CategoryName'],
      categoryDesc: json['CategoryDesc'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (categoryId != null) 'CategoryID': categoryId,
      'CategoryName': categoryName,
      'CategoryDesc': categoryDesc,
    };
  }
}