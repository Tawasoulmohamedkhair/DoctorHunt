import 'package:doctor_hunt/apps/core/error/app_error.dart';
import 'package:doctor_hunt/apps/core/models/clinic_location_model.dart';
import 'package:doctor_hunt/apps/core/models/doctor_model.dart';
import 'package:doctor_hunt/apps/features/patient/features/doctor_details/data/model/review_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DoctorRepository {
  DoctorRepository(this.supabaseClient);

  final SupabaseClient supabaseClient;

  Future<ClinicLocationModel?> getClinicLocation() async {
    final response = await supabaseClient
        .from('clinic_settings')
        .select('location, latitude, longitude')
        .maybeSingle();

    if (response == null) return null;

    return ClinicLocationModel.fromMap(Map<String, dynamic>.from(response));
  }

  Future<List<DoctorModel>> getDoctors() async {
    final response = await supabaseClient
        .from('doctors')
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
        .order('created_at', ascending: false);

    return (response as List)
        .map((doctor) => DoctorModel.fromMap(Map<String, dynamic>.from(doctor)))
        .toList();
  }

  Future<DoctorModel> getDoctorById(String doctorId) async {
    final response = await supabaseClient
        .from('doctors')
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
        .eq('id', doctorId)
        .single();

    return DoctorModel.fromMap(Map<String, dynamic>.from(response));
  }

  Future<List<DoctorModel>> getActiveDoctors() async {
    final response = await supabaseClient
        .from('doctors')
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
        .eq('is_active', true)
        .order('created_at', ascending: false);

    return (response as List)
        .map((doctor) => DoctorModel.fromMap(Map<String, dynamic>.from(doctor)))
        .toList();
  }

  Future<AppResult<List<DoctorModel>>> getActiveDoctorsResult() async {
    try {
      return AppSuccess(await getActiveDoctors());
    } catch (error, stackTrace) {
      return AppError(mapAppFailure(error, stackTrace));
    }
  }

  Future<List<String>> getDoctorServices(String doctorId) async {
    final response = await supabaseClient
        .from('doctor_services')
        .select('''
        medical_services (
          name,
          is_active
        )
      ''')
        .eq('doctor_id', doctorId);

    final services = <String>[];

    for (final item in response as List) {
      final medicalService = item['medical_services'] as Map<String, dynamic>?;

      if (medicalService == null) continue;

      final isActive = medicalService['is_active'] as bool? ?? false;
      final name = medicalService['name'] as String?;

      if (isActive && name != null && name.isNotEmpty) {
        services.add(name);
      }
    }

    return services;
  }

  Future<List<ReviewModel>> getDoctorReviews(
    String doctorId, {
    int limit = 10,
  }) async {
    final response = await supabaseClient
        .from('reviews')
        .select('''
        id,
        appointment_id,
        patient_id,
        doctor_id,
        rating,
        comment,
        created_at,
        patients!reviews_patient_id_fkey (
          user_id,
          users!patients_user_id_fkey (
            full_name,
            avatar_url
          )
        )
      ''')
        .eq('doctor_id', doctorId)
        .order('created_at', ascending: false)
        .limit(limit);

    return response
        .map((review) => ReviewModel.fromMap(Map<String, dynamic>.from(review)))
        .toList();
  }
}
