class SecurityQuestion {
  final int id;
  final String key;
  final int order;

  SecurityQuestion({
    required this.id,
    required this.key,
    required this.order,
  });

  factory SecurityQuestion.fromJson(Map<String, dynamic> json) {
    return SecurityQuestion(
      id: json['id'] as int,
      key: json['key'] as String,
      order: json['order'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'key': key,
      'order': order,
    };
  }
}
