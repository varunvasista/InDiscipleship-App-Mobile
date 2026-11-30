class User {
  final String id;
  final String name;
  final String email;
  final String ageGroup;
  final String language;
  final bool allowNotifications;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.ageGroup,
    required this.language,
    required this.allowNotifications,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? ageGroup,
    String? language,
    bool? allowNotifications,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      ageGroup: ageGroup ?? this.ageGroup,
      language: language ?? this.language,
      allowNotifications: allowNotifications ?? this.allowNotifications,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'ageGroup': ageGroup,
      'language': language,
      'allowNotifications': allowNotifications,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      ageGroup: json['ageGroup'] as String,
      language: json['language'] as String,
      allowNotifications: json['allowNotifications'] as bool,
    );
  }
}
