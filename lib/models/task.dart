class Task {
  final int? id;
  final String title;
  final bool isCompleted;

  const Task({this.id, required this.title, this.isCompleted = false});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted ? 1 : 0,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    final completed = map['isCompleted'];
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String,
      isCompleted: completed == 1 || completed == true,
    );
  }

  Task copyWith({int? id, String? title, bool? isCompleted}) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Task &&
          other.id == id &&
          other.title == title &&
          other.isCompleted == isCompleted;

  @override
  int get hashCode => Object.hash(id, title, isCompleted);

  @override
  String toString() => 'Task(id: $id, title: $title, isCompleted: $isCompleted)';
}
