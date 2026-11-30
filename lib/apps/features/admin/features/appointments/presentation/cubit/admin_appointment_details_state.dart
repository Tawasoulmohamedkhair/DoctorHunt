import 'package:doctor_hunt/apps/features/admin/features/appointments/data/model/admin_appointment_details_model.dart';
import 'package:equatable/equatable.dart';

abstract class AdminAppointmentDetailsState extends Equatable {
  const AdminAppointmentDetailsState();

  @override
  List<Object?> get props => [];
}

class AdminAppointmentDetailsInitial
    extends AdminAppointmentDetailsState {
  const AdminAppointmentDetailsInitial();
}

class AdminAppointmentDetailsLoading
    extends AdminAppointmentDetailsState {
  const AdminAppointmentDetailsLoading();
}

class AdminAppointmentDetailsLoaded
    extends AdminAppointmentDetailsState {
  final AdminAppointmentDetailsModel appointment;

  const AdminAppointmentDetailsLoaded(this.appointment);

  @override
  List<Object?> get props => [appointment];
}

class AdminAppointmentDetailsActionLoading
    extends AdminAppointmentDetailsState {
  final AdminAppointmentDetailsModel appointment;

  const AdminAppointmentDetailsActionLoading(this.appointment);

  @override
  List<Object?> get props => [appointment];
}

class AdminAppointmentDetailsError
    extends AdminAppointmentDetailsState {
  final String message;

  const AdminAppointmentDetailsError(this.message);

  @override
  List<Object?> get props => [message];
}
