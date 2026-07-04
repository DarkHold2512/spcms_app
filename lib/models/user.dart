class User {
  final String authUid;
  final String userId;
  final String fullName;
  final String phoneNumber;
  final String email;
  final String? address;
  final String accountStatus;
  final DateTime? createdAt;
  final int levelId;

  User({
    required this.authUid,
    required this.userId,
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    this.address,
    this.accountStatus = 'Active',
    this.createdAt,
    required this.levelId,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      authUid: json['AuthUID'],
      userId: json['UserID'],
      fullName: json['FullName'],
      phoneNumber: json['PhoneNumber'],
      email: json['Email'],
      address: json['Address'],
      accountStatus: json['AccountStatus'] ?? 'Active',
      createdAt: json['CreatedAt'] != null ? DateTime.parse(json['CreatedAt']) : null,
      levelId: json['LevelID'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'AuthUID': authUid,
      'UserID': userId,
      'FullName': fullName,
      'PhoneNumber': phoneNumber,
      'Email': email,
      'Address': address,
      'AccountStatus': accountStatus,
      'LevelID': levelId,
    };
  }
}