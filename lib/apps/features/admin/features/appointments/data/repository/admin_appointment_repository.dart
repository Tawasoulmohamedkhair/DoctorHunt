
import 'package:doctor_hunt/apps/features/admin/features/appointments/data/model/admin_appointment_details_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminAppointmentRepository {
  AdminAppointmentRepository(this._supabase);

  final SupabaseClient _supabase;

  static const String _appointmentSelect = '''
    id,
    patient_id,
    availability_id,
    appointment_time,
    fee_at_booking,
    status,
    created_at,
    patients!appointments_patient_id_fkey!inner (
      user_id,
      users!patients_user_id_fkey!inner (
        id,
        full_name,
        email,
        phone,
        avatar_url
      )
    ),
    doctor_availability!appointments_availability_id_fkey!inner (
      work_date,
      shift,
      start_time,
      end_time,
      doctors!inner (
        id,
        full_name,
        image_url,
        specialties (
          name
        )
      ),
      medical_services (
        id,
        name
      )
    )
  ''';

  Future<List<AdminAppointmentDetailsModel>> getAdminAppointments() async {
    final response = await _supabase
        .from('appointments')
        .select(_appointmentSelect)
        .order('created_at', ascending: false);

    return response
        .map(
          (json) => AdminAppointmentDetailsModel.fromJson(
            Map<String, dynamic>.from(json),
          ),
        )
        .toList();
  }

  Future<AdminAppointmentDetailsModel?> getAppointmentById(
    String appointmentId,
  ) async {
    final response = await _supabase
        .from('appointments')
        .select(_appointmentSelect)
        .eq('id', appointmentId)
        .maybeSingle();

    if (response == null) return null;

    return AdminAppointmentDetailsModel.fromJson(
      Map<String, dynamic>.from(response),
    );
  }

  Future<void> cancelAppointment(String appointmentId) async {
    await _supabase.rpc(
      'admin_cancel_appointment',
      params: {'p_appointment_id': appointmentId},
    );
  }

  Future<void> completeAppointment(String appointmentId) async {
    await _supabase.rpc(
      'admin_complete_appointment',
      params: {'p_appointment_id': appointmentId},
    );
  }
}
