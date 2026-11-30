import 'package:doctor_hunt/apps/core/models/doctor_model.dart';
import 'package:doctor_hunt/apps/core/repository/doctor_repository.dart';
import 'package:doctor_hunt/apps/features/patient/features/doctor_details/data/model/review_model.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'doctordetails_state.dart';

class DoctorDetailsCubit extends Cubit<DoctorDetailsState> {
  final DoctorRepository _doctorRepository;

  int _requestId = 0;

  DoctorDetailsCubit(this._doctorRepository)
    : super(const DoctorDetailsInitial());

  Future<void> loadDoctorDetails(String doctorId) async {
    if (isClosed) return;

    final requestId = ++_requestId;

    emit(const DoctorDetailsLoading());

    try {
      final results = await Future.wait<Object>([
        _doctorRepository.getDoctorById(doctorId),
        _doctorRepository.getDoctorServices(doctorId),
        _doctorRepository.getDoctorReviews(doctorId),
      ]);

      if (isClosed || requestId != _requestId) return;

      final doctor = results[0] as DoctorModel;
      final services = results[1] as List<String>;
      final reviews = results[2] as List<ReviewModel>;

      emit(
        DoctorDetailsLoaded(
          doctor: doctor,
          services: services,
          reviews: reviews,
        ),
      );
    } catch (error) {
      if (isClosed || requestId != _requestId) return;

      emit(DoctorDetailsError(t.unableToLoadDoctorDetails));
    }
  }
}
