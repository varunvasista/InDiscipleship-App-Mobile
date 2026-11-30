enum FeedbackCategory {
  appExperience,
  bibleLessons,
  mentorExperience,
  technicalIssue,
  otherSuggestions,
}

extension FeedbackCategoryFirestoreValue on FeedbackCategory {
  String get firestoreValue {
    switch (this) {
      case FeedbackCategory.appExperience:
        return 'app_experience';
      case FeedbackCategory.bibleLessons:
        return 'bible_lessons';
      case FeedbackCategory.mentorExperience:
        return 'mentor_experience';
      case FeedbackCategory.technicalIssue:
        return 'technical_issue';
      case FeedbackCategory.otherSuggestions:
        return 'other_suggestions';
    }
  }
}

class FeedbackSubmission {
  const FeedbackSubmission({
    required this.uid,
    required this.name,
    required this.username,
    required this.rating,
    required this.category,
    required this.categoryLabel,
    required this.message,
  });

  final String uid;
  final String name;
  final String username;
  final int rating;
  final FeedbackCategory category;
  final String categoryLabel;
  final String message;

  Map<String, dynamic> toFirestore({
    required String feedbackId,
    required Object createdAt,
  }) {
    return {
      'feedbackId': feedbackId,
      'uid': uid,
      'name': name,
      'username': username,
      'rating': rating,
      'category': category.firestoreValue,
      'categoryLabel': categoryLabel,
      'message': message,
      'createdAt': createdAt,
    };
  }
}
