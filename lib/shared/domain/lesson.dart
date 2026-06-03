import 'package:cloud_firestore/cloud_firestore.dart';

class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.description,
    required this.content,
    required this.example,
    required this.xpReward,
    required this.order,
  });

  final String id;
  final String title;
  final String description;
  final String content;
  final String example;
  final int xpReward;
  final int order;

  factory Lesson.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Lesson(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      content: data['content'] as String? ?? '',
      example: data['example'] as String? ?? '',
      xpReward: (data['xpReward'] as num?)?.toInt() ?? 0,
      order: (data['order'] as num?)?.toInt() ?? 0,
    );
  }
}
