/// Access and refresh JWTs issued by the auth endpoints.
class TokenPair {
  const TokenPair({required this.access, required this.refresh});

  /// Parses the `access` and `refresh` fields of an auth response.
  factory TokenPair.fromJson(Map<String, dynamic> json) => TokenPair(
    access: json['access'] as String,
    refresh: json['refresh'] as String,
  );

  final String access;
  final String refresh;
}
