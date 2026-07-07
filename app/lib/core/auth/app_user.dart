class ChildProfile {
  final String id;
  final String name;
  final String? avatarUrl;

  ChildProfile({required this.id, required this.name, this.avatarUrl});

  factory ChildProfile.fromJson(Map<String, dynamic> json) => ChildProfile(
        id: json['id'] as String,
        name: json['name'] as String,
        avatarUrl: json['avatarUrl'] as String?,
      );
}

class AppUser {
  final String id;
  final String role;
  final String? displayName;
  final List<ChildProfile> children;

  AppUser({
    required this.id,
    required this.role,
    this.displayName,
    required this.children,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String,
        role: json['role'] as String,
        displayName: json['displayName'] as String?,
        children: (json['children'] as List<dynamic>? ?? [])
            .map((c) => ChildProfile.fromJson(c as Map<String, dynamic>))
            .toList(),
      );
}
