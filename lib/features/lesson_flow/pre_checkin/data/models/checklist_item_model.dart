class ChecklistItemModel {
  final String id;
  final String contentKey;
  final bool isCompleted;

  const ChecklistItemModel({
    required this.id,
    required this.contentKey,
    this.isCompleted = false,
  });

  ChecklistItemModel copyWith({
    String? id,
    String? contentKey,
    bool? isCompleted,
  }) {
    return ChecklistItemModel(
      id: id ?? this.id,
      contentKey: contentKey ?? this.contentKey,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
