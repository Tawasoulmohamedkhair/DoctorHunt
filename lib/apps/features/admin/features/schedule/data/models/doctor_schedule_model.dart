import 'package:equatable/equatable.dart';

class DoctorScheduleModel extends Equatable {
  const DoctorScheduleModel({
    required this.id,
    required this.doctorId,
    required this.monthStart,
    required this.version,
    required this.status,
    this.createdBy,
    this.publishedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String doctorId;
  final DateTime monthStart;
  final int version;
  final String status;
  final String? createdBy;
  final DateTime? publishedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isPublished => status == 'published';

  bool get isDraft => status == 'draft';

  factory DoctorScheduleModel.fromJson(Map<String, dynamic> json) {
    return DoctorScheduleModel(
      id: json['id'] as String,
      doctorId: json['doctor_id'] as String,
      monthStart: DateTime.parse(json['month_start'] as String),
      version: json['version'] as int,
      status: json['status'] as String,
      createdBy: json['created_by'] as String?,
      publishedAt: json['published_at'] == null
          ? null
          : DateTime.parse(json['published_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  @override
  List<Object?> get props => [
    id,
    doctorId,
    monthStart,
    version,
    status,
    createdBy,
    publishedAt,
    createdAt,
    updatedAt,
  ];
}
