class ReminderConfig {
  final bool enabled;
  final bool useAdminDefault;
  final int? customTimeMinutes; // For users
  final int? defaultTimeMinutes; // For admin defaults
  final String? title; // For admin defaults
  final String? message; // For admin defaults

  ReminderConfig({
    this.enabled = true,
    this.useAdminDefault = true,
    this.customTimeMinutes,
    this.defaultTimeMinutes,
    this.title,
    this.message,
  });

  int get effectiveTimeMinutes {
    if (!useAdminDefault && customTimeMinutes != null) {
      return customTimeMinutes!;
    }
    return defaultTimeMinutes ?? 420; // fallback to 7:00 AM
  }

  factory ReminderConfig.fromMap(Map<String, dynamic> map) {
    return ReminderConfig(
      enabled: map['enabled'] ?? true,
      useAdminDefault: map['useAdminDefault'] ?? true,
      customTimeMinutes: map['customTimeMinutes'],
      defaultTimeMinutes: map['defaultTimeMinutes'],
      title: map['title'],
      message: map['message'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'enabled': enabled,
      'useAdminDefault': useAdminDefault,
      if (customTimeMinutes != null) 'customTimeMinutes': customTimeMinutes,
      if (defaultTimeMinutes != null) 'defaultTimeMinutes': defaultTimeMinutes,
      if (title != null) 'title': title,
      if (message != null) 'message': message,
    };
  }

  ReminderConfig copyWith({
    bool? enabled,
    bool? useAdminDefault,
    int? customTimeMinutes,
    int? defaultTimeMinutes,
    String? title,
    String? message,
  }) {
    return ReminderConfig(
      enabled: enabled ?? this.enabled,
      useAdminDefault: useAdminDefault ?? this.useAdminDefault,
      customTimeMinutes: customTimeMinutes ?? this.customTimeMinutes,
      defaultTimeMinutes: defaultTimeMinutes ?? this.defaultTimeMinutes,
      title: title ?? this.title,
      message: message ?? this.message,
    );
  }
}

class ReminderSettingsModel {
  final ReminderConfig prayer;
  final ReminderConfig lesson;

  ReminderSettingsModel({
    required this.prayer,
    required this.lesson,
  });

  factory ReminderSettingsModel.fromMap(Map<String, dynamic>? map) {
    if (map == null) {
      return ReminderSettingsModel(
        prayer: ReminderConfig(),
        lesson: ReminderConfig(),
      );
    }
    return ReminderSettingsModel(
      prayer: map['prayer'] != null
          ? ReminderConfig.fromMap(Map<String, dynamic>.from(map['prayer']))
          : ReminderConfig(),
      lesson: map['lesson'] != null
          ? ReminderConfig.fromMap(Map<String, dynamic>.from(map['lesson']))
          : ReminderConfig(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'prayer': prayer.toMap(),
      'lesson': lesson.toMap(),
    };
  }

  ReminderSettingsModel copyWith({
    ReminderConfig? prayer,
    ReminderConfig? lesson,
  }) {
    return ReminderSettingsModel(
      prayer: prayer ?? this.prayer,
      lesson: lesson ?? this.lesson,
    );
  }
}
