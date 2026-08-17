import '../../../../core/enums/app_enums.dart';
import '../../../auth/domain/entities/app_user.dart';

class UserProfileDto {
  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final String? photoUrl;
  final String authProvider;
  final bool emailVerified;
  final String createdAt;
  final String updatedAt;

  const UserProfileDto({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.photoUrl,
    required this.authProvider,
    required this.emailVerified,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserProfileDto.fromJson(Map<String, dynamic> json) {
    return UserProfileDto(
      uid: json['uid'] as String? ?? '',
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      photoUrl: json['photo_url'] as String?,
      authProvider: json['auth_provider'] as String? ?? 'email',
      emailVerified: json['email_verified'] as bool? ?? false,
      createdAt: json['created_at'] as String? ?? '',
      updatedAt: json['updated_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'first_name': firstName,
    'last_name': lastName,
    'email': email,
    'photo_url': photoUrl,
    'auth_provider': authProvider,
    'email_verified': emailVerified,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };

  AppUser toEntity() {
    return AppUser(
      uid: uid,
      fullName: '$firstName $lastName'.trim(),
      email: email,
      photoUrl: photoUrl,
      authProvider: AuthProvider.fromString(authProvider),
      emailVerified: emailVerified,
      createdAt: createdAt,
    );
  }
}
