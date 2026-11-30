class MentorProfileModel {
  final String title;
  final List<String> languages;
  final int yearsOfExperience;
  final String aboutYourself;
  final String region;
  final String country;
  final List<String> dailyAvailableTimings;

  MentorProfileModel({
    this.title = 'Mentor',
    this.languages = const [],
    this.yearsOfExperience = 0,
    this.aboutYourself = '',
    this.region = '',
    this.country = '',
    this.dailyAvailableTimings = const [],
  });

  factory MentorProfileModel.fromJson(Map<String, dynamic> json) {
    return MentorProfileModel(
      title: json['title'] as String? ?? 'Mentor',
      languages: (json['languages'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      yearsOfExperience: json['yearsOfExperience'] as int? ?? 0,
      aboutYourself: json['aboutYourself'] as String? ?? '',
      region: json['region'] as String? ?? '',
      country: json['country'] as String? ?? '',
      dailyAvailableTimings: (json['dailyAvailableTimings'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'languages': languages,
      'yearsOfExperience': yearsOfExperience,
      'aboutYourself': aboutYourself,
      'region': region,
      'country': country,
      'dailyAvailableTimings': dailyAvailableTimings,
    };
  }

  MentorProfileModel copyWith({
    String? title,
    List<String>? languages,
    int? yearsOfExperience,
    String? aboutYourself,
    String? region,
    String? country,
    List<String>? dailyAvailableTimings,
  }) {
    return MentorProfileModel(
      title: title ?? this.title,
      languages: languages ?? this.languages,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      aboutYourself: aboutYourself ?? this.aboutYourself,
      region: region ?? this.region,
      country: country ?? this.country,
      dailyAvailableTimings:
          dailyAvailableTimings ?? this.dailyAvailableTimings,
    );
  }
}
