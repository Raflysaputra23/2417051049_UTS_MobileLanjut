import 'package:uts_mola/data/models/user_model.dart';

class ProfileModel {
  const ProfileModel({
    this.fullName,
    this.gender,
    this.birthDate,
    this.avatar,
    this.address,
    this.city,
    this.province,
    this.postalCode,
  });

  final String? fullName;
  final String? gender;
  final String? birthDate;
  final String? avatar;
  final String? address;
  final String? city;
  final String? province;
  final String? postalCode;

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      fullName: json['full_name']?.toString(),
      gender: json['gender']?.toString(),
      birthDate: json['birth_date']?.toString(),
      avatar: json['avatar']?.toString(),
      address: json['address']?.toString(),
      city: json['city']?.toString(),
      province: json['province']?.toString(),
      postalCode: json['postal_code']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName,
      'gender': gender,
      'birth_date': birthDate,
      'avatar': avatar,
      'address': address,
      'city': city,
      'province': province,
      'postal_code': postalCode,
    };
  }
}

class UserProfileModel {
  const UserProfileModel({
    required this.user,
    this.profile,
  });

  final UserModel user;
  final ProfileModel? profile;

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final userRaw = data['user'] is Map<String, dynamic>
        ? data['user'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final profileRaw = data['profile'];

    return UserProfileModel(
      user: UserModel.fromJson(userRaw),
      profile: profileRaw is Map<String, dynamic>
          ? ProfileModel.fromJson(profileRaw)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'profile': profile?.toJson(),
    };
  }
}
