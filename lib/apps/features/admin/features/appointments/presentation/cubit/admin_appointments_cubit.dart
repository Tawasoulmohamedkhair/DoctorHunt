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

      await _reloadAppointmentsWithSuccess(t.appointmentCancelledSuccessfully);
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

      await _reloadAppointmentsWithSuccess(t.appointmentCompletedSuccessfully);
    } catch (_) {
      if (isClosed) return;

      _emitActionError(t.unableToCompleteAppointment);
    }
  }

  Future<void> _reloadAppointmentsWithSuccess(String message) async {
    try {
      final appointments = await _repository.getAdminAppointments();

      if (isClosed) return;

      emit(AdminAppointmentsLoaded(appointments, actionSuccess: message));
    } catch (_) {
      if (isClosed) return;

      emit(AdminAppointmentsError(t.unableToLoadAppointments));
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

  void clearActionMessage() {
    if (isClosed) return;

    final currentState = state;

    if (currentState is! AdminAppointmentsLoaded) return;

    if (currentState.actionError == null &&
        currentState.actionSuccess == null) {
      return;
    }

    emit(AdminAppointmentsLoaded(currentState.appointments));
  }
}
