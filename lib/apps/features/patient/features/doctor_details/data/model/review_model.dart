import 'package:equatable/equatable.dart';

class ReviewModel extends Equatable {
  final String id;
  final String patientId;
  final String doctorId;
  final double rating;
  final String? comment;
  final DateTime? createdAt;
  final String? patientName;
  final String? patientAvatarUrl;

  const ReviewModel({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.rating,
    this.comment,
    this.createdAt,
    this.patientName,
    this.patientAvatarUrl,
  });

  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    final patient = _asMap(map['patients']);
    final user = _asMap(patient?['users']);

    return ReviewModel(
      id: map['id'] as String,
      patientId: map['patient_id'] as String,
      doctorId: map['doctor_id'] as String,
      rating: (map['rating'] as num).toDouble(),
      comment: map['comment'] as String?,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? ''),
      patientName: user?['full_name'] as String?,
      patientAvatarUrl: user?['avatar_url'] as String?,
    );
  }

  static Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;

    if (value is List && value.isNotEmpty) {
      final first = value.first;
      if (first is Map<String, dynamic>) return first;
    }

    return null;
  }

  @override
  List<Object?> get props => [
    id,
    patientId,
    doctorId,
    rating,
    comment,
    createdAt,
    patientName,
    patientAvatarUrl,
  ];
}
