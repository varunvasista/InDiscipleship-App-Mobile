class MentorModel {
  final String id;
  final String name;
  final String roleKey;
  final int yearsOfExperience;
  final List<String> languageKeys;
  final String quoteKey;
  final String? profileImageUrl;
  final String? contentKey; // mapped to availabilityStatus
  final String? region;
  final String? country;
  final bool acceptingNewDisciples;
  final bool isOnline;
  final DateTime? lastSeen;

  const MentorModel({
    required this.id,
    required this.name,
    required this.roleKey,
    required this.yearsOfExperience,
    required this.languageKeys,
    required this.quoteKey,
    this.profileImageUrl,
    this.contentKey,
    this.region,
    this.country,
    this.acceptingNewDisciples = true,
    this.isOnline = false,
    this.lastSeen,
  });

  factory MentorModel.fromJson(Map<String, dynamic> json) {
    return MentorModel(
      id: json['id'] as String,
      name: json['name'] as String,
      roleKey: json['roleKey'] as String,
      yearsOfExperience: json['yearsOfExperience'] as int,
      languageKeys: List<String>.from(json['languageKeys'] as List),
      quoteKey: json['quoteKey'] as String,
      profileImageUrl: json['profileImageUrl'] as String?,
      contentKey: json['contentKey'] as String?,
      region: json['region'] as String?,
      country: json['country'] as String?,
      acceptingNewDisciples: json['acceptingNewDisciples'] as bool? ?? true,
      isOnline: json['isOnline'] as bool? ?? false,
      lastSeen: json['lastSeen'] != null
          ? DateTime.tryParse(json['lastSeen'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'roleKey': roleKey,
      'yearsOfExperience': yearsOfExperience,
      'languageKeys': languageKeys,
      'quoteKey': quoteKey,
      'profileImageUrl': profileImageUrl,
      'contentKey': contentKey,
      'region': region,
      'country': country,
      'acceptingNewDisciples': acceptingNewDisciples,
      'isOnline': isOnline,
      'lastSeen': lastSeen?.toIso8601String(),
    };
  }
}
