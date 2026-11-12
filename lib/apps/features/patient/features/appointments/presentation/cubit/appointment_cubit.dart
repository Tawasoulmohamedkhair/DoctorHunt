import 'package:doctor_hunt/apps/core/error/app_error.dart';
import 'package:doctor_hunt/apps/core/repository/appointment_repository.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/data/model/appointment_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'appointment_state.dart';

class AppointmentCubit extends Cubit<AppointmentState> {
  AppointmentCubit(this._repository) : super(const AppointmentInitial());

  final AppointmentRepository _repository;
  List<AppointmentModel> _cachedAppointments = [];

  Future<void> getMyAppointments() async {
    if (isClosed) return;

    emit(const AppointmentLoading());

    try {
      final appointments = await _repository.getMyAppointments();

      if (isClosed) return;

      _cachedAppointments = appointments;

      emit(AppointmentLoaded(appointments));
    } catch (e, stackTrace) {
      if (isClosed) return;

      final failure = mapAppFailure(e, stackTrace);
      failure.logDiagnostic('Load appointments');

      if (_cachedAppointments.isNotEmpty) {
        emit(
          AppointmentLoaded(
            _cachedAppointments,
            refreshErrorCode: failure.code,
          ),
        );
      } else {
        emit(AppointmentError(failure.code));
      }
    }
  }

  Future<AppErrorCode?> cancelAppointment(String appointmentId) async {
    if (isClosed) return null;

    try {
      await _repository.cancelPatientAppointment(appointmentId);
    } catch (e, stackTrace) {
      if (isClosed) return null;

      final failure = mapAppFailure(e, stackTrace);
      failure.logDiagnostic('Cancel appointment');

      return failure.code;
    }

    if (isClosed) return null;

    await getMyAppointments();

    return null;
  }

  Future<void> submitReview({
    required String appointmentId,
    required String doctorId,
    required int rating,
    String? comment,
  }) async {
    if (isClosed) return;
    try {
      await _repository.submitReview(
        appointmentId: appointmentId,
        doctorId: doctorId,
        rating: rating,
        comment: comment,
      );
    } catch (e, stackTrace) {
      if (isClosed) return;
      final failure = mapAppFailure(e, stackTrace);
      failure.logDiagnostic('Submit appointment review');
      emit(AppointmentError(failure.code));
    }
  }

  Future<AppErrorCode?> rateAppointment({
    required String appointmentId,
    required String doctorId,
    required int rating,
    String? comment,
  }) async {
    if (isClosed) return null;

    try {
      await _repository.submitReview(
        appointmentId: appointmentId,
        doctorId: doctorId,
        rating: rating,
        comment: comment,
      );
    } catch (e, stackTrace) {
      if (isClosed) return null;

      final failure = mapAppFailure(e, stackTrace);
      failure.logDiagnostic('Submit appointment review');

      return failure.code;
    }

    if (isClosed) return null;

    await getMyAppointments();

    return null;
  }
}
