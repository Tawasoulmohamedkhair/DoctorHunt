
import 'package:doctor_hunt/apps/features/admin/features/appointments/data/model/admin_appointment_details_model.dart';
import 'package:equatable/equatable.dart';

abstract class AdminAppointmentsState extends Equatable {
  const AdminAppointmentsState();

  @override
  List<Object?> get props => [];
}

class AdminAppointmentsInitial extends AdminAppointmentsState {
  const AdminAppointmentsInitial();
}

class AdminAppointmentsLoading extends AdminAppointmentsState {
  const AdminAppointmentsLoading();
}

class AdminAppointmentsLoaded extends AdminAppointmentsState {
  const AdminAppointmentsLoaded(
    this.appointments, {
    this.actionError,
    this.actionSuccess,
  });

  final List<AdminAppointmentDetailsModel> appointments;
  final String? actionError;
  final String? actionSuccess;

  @override
  List<Object?> get props => [
    appointments,
    actionError,
    actionSuccess,
  ];
}

class AdminAppointmentsError extends AdminAppointmentsState {
  const AdminAppointmentsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
