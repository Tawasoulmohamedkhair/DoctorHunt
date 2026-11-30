import 'package:doctor_hunt/apps/core/error/app_error.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/data/model/appointment_model.dart';
import 'package:equatable/equatable.dart';

abstract class AppointmentState extends Equatable {
  const AppointmentState();

  @override
  List<Object?> get props => [];
}

class AppointmentInitial extends AppointmentState {
  const AppointmentInitial();
}

class AppointmentLoading extends AppointmentState {
  const AppointmentLoading();
}

class AppointmentLoaded extends AppointmentState {
  const AppointmentLoaded(this.appointments, {this.refreshErrorCode});

  final List<AppointmentModel> appointments;
  final AppErrorCode? refreshErrorCode;

  @override
  List<Object?> get props => [appointments, refreshErrorCode];
}

class AppointmentError extends AppointmentState {
  const AppointmentError(this.errorCode);

  final AppErrorCode errorCode;

  @override
  List<Object?> get props => [errorCode];
}
