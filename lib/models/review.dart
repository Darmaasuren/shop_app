import 'package:cloud_firestore/cloud_firestore.dart';

class Review {
  final String id;
  final String userId;
  final String username;
  final String comment;
  final int rating;

  Review({
    required this.id,
    required this.userId,
    required this.username,
    required this.comment,
    required this.rating,
  });

  factory Review.fromJson(String id, Map<String, dynamic> json) {
    return Review(
      id: id,
      userId: json['userId'],
      username: json['username'],
      comment: json['comment'],
      rating: json['rating'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'username': username,
      'comment': comment,
      'rating': rating,
      'timestamp': FieldValue.serverTimestamp(),
    };
  }
}
