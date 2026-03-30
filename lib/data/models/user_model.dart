class UserModel {
  final String id;
  final String userType;
  final String? identityNumber;
  final String phone;
  final bool isVerified;
  final String? email;
  final String name;
  final String profile;
  final bool isActive;
  final String? bannedReason;
  final DateTime? lastLogin;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.userType,
    this.identityNumber,
    required this.phone,
    required this.isVerified,
    this.email,
    required this.name,
    required this.profile,
    required this.isActive,
    this.bannedReason,
    this.lastLogin,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? json['id'] ?? '',
      userType: json['userType'] ?? 'customer',
      identityNumber: json['identityNumber'],
      phone: json['phone'] ?? '',
      isVerified: json['isVerified'] ?? json['phoneVerification'] ?? false,
      email: json['email'],
      name: json['name'] ?? 'مستخدم',
      profile: json['profile'] ?? 'https://a.top4top.io/p_356432nv81.png',
      isActive: json['isActive'] ?? true,
      bannedReason: json['bannedReason'],
      lastLogin: json['lastLogin'] != null ? DateTime.parse(json['lastLogin']) : null,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userType': userType,
      'identityNumber': identityNumber,
      'phone': phone,
      'isVerified': isVerified,
      'email': email,
      'name': name,
      'profile': profile,
      'isActive': isActive,
      'bannedReason': bannedReason,
      'lastLogin': lastLogin?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // ✅ دوال مساعدة
  bool get canLogin => isActive && isVerified;
  bool get isDriver => userType == 'driver';
  bool get isCustomer => userType == 'customer';
  bool get isAdmin => userType == 'admin';

  UserModel copyWith({
    String? id,
    String? userType,
    String? identityNumber,
    String? phone,
    bool? isVerified,
    String? email,
    String? name,
    String? profile,
    bool? isActive,
    String? bannedReason,
    DateTime? lastLogin,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      userType: userType ?? this.userType,
      identityNumber: identityNumber ?? this.identityNumber,
      phone: phone ?? this.phone,
      isVerified: isVerified ?? this.isVerified,
      email: email ?? this.email,
      name: name ?? this.name,
      profile: profile ?? this.profile,
      isActive: isActive ?? this.isActive,
      bannedReason: bannedReason ?? this.bannedReason,
      lastLogin: lastLogin ?? this.lastLogin,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, userType: $userType)';
  }
}