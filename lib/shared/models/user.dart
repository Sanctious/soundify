/// Authenticated user profile.
class User {
  const User({
    required this.id,
    required this.username,
    required this.email,
    this.displayName,
    this.avatarUrl,
    this.isVerified = false,
    this.createdAt,
  });

  /// Parses both the summary and the full profile shapes returned by the server.
  factory User.fromJson(Map<String, dynamic> json) => User(
    id: (json['id'] as num).toInt(),
    username: json['username'] as String? ?? '',
    email: json['email'] as String? ?? '',
    displayName: json['display_name'] as String?,
    avatarUrl: json['avatar_url'] as String?,
    isVerified: json['is_verified'] as bool? ?? false,
    createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
  );

  final int id;
  final String username;
  final String email;
  final String? displayName;
  final String? avatarUrl;
  final bool isVerified;
  final DateTime? createdAt;

  /// Display name when set, otherwise the username.
  String get name =>
      (displayName?.trim().isNotEmpty ?? false) ? displayName! : username;
}
