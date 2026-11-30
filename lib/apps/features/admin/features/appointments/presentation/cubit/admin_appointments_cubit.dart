import 'package:doctor_hunt/apps/features/admin/features/appointments/data/repository/admin_appointment_repository.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'admin_appointments_state.dart';

class AdminAppointmentsCubit extends Cubit<AdminAppointmentsState> {
  AdminAppointmentsCubit(this._repository)
    : super(const AdminAppointmentsInitial());

  final AdminAppointmentRepository _repository;

  Future<void> getAdminAppointments() async {
    if (isClosed) return;

    emit(const AdminAppointmentsLoading());

    try {
      final appointments = await _repository.getAdminAppointments();

      if (isClosed) return;

      emit(AdminAppointmentsLoaded(appointments));
    } catch (_) {
      if (isClosed) return;

      emit(AdminAppointmentsError(t.unableToLoadAppointments));
    }
  }

  Future<void> cancelAppointment(String appointmentId) async {
    if (isClosed) return;

    try {
      await _repository.cancelAppointment(appointmentId);

      if (isClosed) return;

      await getAdminAppointments();
    } catch (_) {
      if (isClosed) return;

      _emitActionError(t.unableToCancelAppointment);
    }
  }

  Future<void> completeAppointment(String appointmentId) async {
    if (isClosed) return;

    try {
      await _repository.completeAppointment(appointmentId);

      if (isClosed) return;

      await getAdminAppointments();
    } catch (_) {
      if (isClosed) return;

      _emitActionError(t.unableToCompleteAppointment);
    }
  }

  void _emitActionError(String message) {
    if (isClosed) return;

    final currentState = state;

    if (currentState is! AdminAppointmentsLoaded) return;

    emit(
      AdminAppointmentsLoaded(currentState.appointments, actionError: message),
    );
  }

  void clearActionError() {
    if (isClosed) return;

    final currentState = state;

    if (currentState is! AdminAppointmentsLoaded ||
        currentState.actionError == null) {
      return;
    }

    emit(AdminAppointmentsLoaded(currentState.appointments));
  }
}
