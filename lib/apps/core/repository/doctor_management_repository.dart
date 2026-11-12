import 'dart:io';

import 'package:doctor_hunt/apps/core/models/doctor_model.dart';
import 'package:doctor_hunt/apps/core/service/avatar_storage_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DoctorManagementRepository {
  DoctorManagementRepository(this.supabaseClient, this.avatarStorageService);

  final SupabaseClient supabaseClient;
  final AvatarStorageService avatarStorageService;

  Future<DoctorModel> createDoctor({
    required String fullName,
    required String specialtyId,
    required double fee,
    required bool isActive,
  }) async {
    final response = await supabaseClient
        .from('doctors')
        .insert({
          'full_name': fullName,
          'specialty_id': specialtyId,
          'fee': fee,
          'rating': 0,
          'reviews_count': 0,
          'is_active': isActive,
        })
        .select('''
          id,
          full_name,
          specialty_id,
          image_url,
          rating,
          reviews_count,
          fee,
          is_active,
          specialties (
            id,
            name
          )
        ''')
        .single();

    return DoctorModel.fromMap(Map<String, dynamic>.from(response));
  }

  Future<void> updateDoctor({
    required String doctorId,
    required String fullName,
    required String specialtyId,
    required double fee,
  }) async {
    await supabaseClient
        .from('doctors')
        .update({
          'full_name': fullName,
          'specialty_id': specialtyId,
          'fee': fee,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', doctorId);
  }

  Future<void> updateDoctorStatus({
    required String doctorId,
    required bool isActive,
  }) async {
    await supabaseClient
        .from('doctors')
        .update({
          'is_active': isActive,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', doctorId);
  }

  Future<void> deleteDoctor(String doctorId) async {
    await supabaseClient.from('doctors').delete().eq('id', doctorId);
  }

  Future<String> uploadDoctorImage({
    required String doctorId,
    required File file,
    required String extension,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final path = 'doctors/$doctorId/profile_$timestamp.$extension';

    final imageUrl = await avatarStorageService.upload(
      path: path,
      file: file,
      upsert: false,
    );

    await supabaseClient
        .from('doctors')
        .update({
          'image_url': imageUrl,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', doctorId);

    return imageUrl;
  }
}
