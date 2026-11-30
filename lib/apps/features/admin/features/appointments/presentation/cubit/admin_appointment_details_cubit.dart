import 'package:doctor_hunt/apps/core/error/app_error.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/data/repository/admin_appointment_repository.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'admin_appointment_details_state.dart';

class AdminAppointmentDetailsCubit extends Cubit<AdminAppointmentDetailsState> {
  AdminAppointmentDetailsCubit(this._repository)
    : super(const AdminAppointmentDetailsInitial());

  final AdminAppointmentRepository _repository;

  Future<void> loadAppointment(String appointmentId) async {
    emit(const AdminAppointmentDetailsLoading());

    try {
      final appointment = await _repository.getAppointmentById(appointmentId);

      if (isClosed) return;

      if (appointment == null) {
        emit(AdminAppointmentDetailsError(t.appointmentNotFound));
        return;
      }

      emit(AdminAppointmentDetailsLoaded(appointment));
    } catch (error, stackTrace) {
      mapAppFailure(error, stackTrace).logDiagnostic('loadAppointment');

      if (isClosed) return;

      emit(AdminAppointmentDetailsError(t.unableToLoadAppointmentDetails));
    }
  }

  Future<void> cancelAppointment(String appointmentId) async {
    await _performAction(
      appointmentId,
      () => _repository.cancelAppointment(appointmentId),
    );
  }

  Future<void> completeAppointment(String appointmentId) async {
    await _performAction(
      appointmentId,
      () => _repository.completeAppointment(appointmentId),
    );
  }

  Future<void> _performAction(
    String appointmentId,
    Future<void> Function() action,
  ) async {
    final currentState = state;

    if (currentState is! AdminAppointmentDetailsLoaded) return;

    if (currentState.appointment.status != 'upcoming') return;

    emit(AdminAppointmentDetailsActionLoading(currentState.appointment));

    try {
      await action();

      if (isClosed) return;

      await loadAppointment(appointmentId);
    } catch (error, stackTrace) {
      mapAppFailure(error, stackTrace).logDiagnostic('Appointment action');

      if (isClosed) return;

      emit(AdminAppointmentDetailsError(t.operationFailed));
    }
  }
}
