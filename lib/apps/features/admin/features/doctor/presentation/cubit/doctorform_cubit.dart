import 'dart:io';

import 'package:doctor_hunt/apps/core/repository/doctor_management_repository.dart';
import 'package:doctor_hunt/apps/core/repository/doctor_medical_service_repository.dart';
import 'package:doctor_hunt/apps/core/repository/doctor_repository.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/data/models/medical_service_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/cubit/doctorform_state.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:doctor_hunt/apps/core/error/app_error.dart';

class DoctorFormCubit extends Cubit<DoctorFormState> {
  final DoctorRepository _repository;
  final DoctorMedicalServiceRepository _medicalServiceRepository;
  final DoctorManagementRepository _managementRepository;

  int _medicalServicesRequestId = 0;

  DoctorFormCubit(
    this._repository,
    this._medicalServiceRepository,
    this._managementRepository,
  ) : super(const DoctorFormState());

  bool get isEditMode => state.doctor != null;

  Future<void> initialize({String? doctorId}) async {
    // Invalidate any previous medical services request.
    final requestId = ++_medicalServicesRequestId;

    emit(
      state.copyWith(
        status: DoctorFormStatus.loading,
        clearErrorMessage: true,
        clearDoctor: true,
        clearSelectedSpecialtyId: true,
        clearSelectedImageFile: true,
        clearImageExtension: true,
        clearMedicalServices: true,
        clearSelectedMedicalServiceIds: true,
        isLoadingMedicalServices: false,
      ),
    );

    try {
      final specialtiesFuture = _medicalServiceRepository.getSpecialties();

      final doctorFuture = doctorId != null
          ? _repository.getDoctorById(doctorId)
          : null;

      final specialties = await specialtiesFuture;
      final doctor = doctorFuture != null ? await doctorFuture : null;

      List<MedicalServiceModel> services = [];
      List<String> selectedServiceIds = [];

      if (doctor != null) {
        final (availableServices, existingIds) = await (
          _medicalServiceRepository.getMedicalServicesBySpecialty(
            doctor.specialtyId,
          ),
          _medicalServiceRepository.getDoctorMedicalServiceIds(doctor.id),
        ).wait;

        services = availableServices;

        final availableIds = services.map((service) => service.id).toSet();

        selectedServiceIds = existingIds
            .where(availableIds.contains)
            .toSet()
            .toList();
      }

      if (isClosed || requestId != _medicalServicesRequestId) return;

      emit(
        state.copyWith(
          status: DoctorFormStatus.ready,
          specialties: specialties,
          doctor: doctor,
          selectedSpecialtyId: doctor?.specialtyId,
          isActive: doctor?.isActive ?? true,
          medicalServices: services,
          selectedMedicalServiceIds: selectedServiceIds,
        ),
      );
    } catch (_) {
      if (isClosed || requestId != _medicalServicesRequestId) return;

      _emitFailure(t.unableToLoadDoctorForm);
    }
  }

  Future<void> selectSpecialty(String? specialtyId) async {
    if (specialtyId == null || specialtyId == state.selectedSpecialtyId) {
      return;
    }

    final requestId = ++_medicalServicesRequestId;

    emit(
      state.copyWith(
        selectedSpecialtyId: specialtyId,
        clearMedicalServices: true,
        clearSelectedMedicalServiceIds: true,
        clearErrorMessage: true,
        isLoadingMedicalServices: true,
      ),
    );

    try {
      final services = await _medicalServiceRepository
          .getMedicalServicesBySpecialty(specialtyId);

      // Ignore outdated results.
      if (isClosed ||
          requestId != _medicalServicesRequestId ||
          state.selectedSpecialtyId != specialtyId) {
        return;
      }

      emit(
        state.copyWith(
          medicalServices: services,
          isLoadingMedicalServices: false,
        ),
      );
    } catch (_) {
      if (isClosed || requestId != _medicalServicesRequestId) return;

      emit(
        state.copyWith(
          clearMedicalServices: true,
          clearSelectedMedicalServiceIds: true,
          isLoadingMedicalServices: false,
          errorMessage: t.unableToLoadDoctorForm,
        ),
      );
    }
  }

  void toggleMedicalService(String serviceId) {
    if (state.isLoadingMedicalServices ||
        !state.medicalServices.any((service) => service.id == serviceId)) {
      return;
    }

    final selectedIds = List<String>.from(state.selectedMedicalServiceIds);

    if (selectedIds.contains(serviceId)) {
      selectedIds.remove(serviceId);
    } else {
      selectedIds.add(serviceId);
    }

    emit(
      state.copyWith(
        selectedMedicalServiceIds: selectedIds,
        clearErrorMessage: true,
      ),
    );
  }

  void setImage({required File file, required String extension}) {
    emit(
      state.copyWith(
        selectedImageFile: file,
        imageExtension: extension,
        clearErrorMessage: true,
      ),
    );
  }

  void setActive(bool value) {
    emit(state.copyWith(isActive: value, clearErrorMessage: true));
  }

  Future<void> save({required String fullName, required double fee}) async {
    if (state.status == DoctorFormStatus.saving ||
        state.status == DoctorFormStatus.deleting) {
      return;
    }

    final name = fullName.trim();

    if (name.isEmpty) {
      _emitFailure(t.pleaseEnterDoctorName);
      return;
    }

    if (!fee.isFinite || fee < 0) {
      _emitFailure(t.pleaseEnterValidConsultationFee);
      return;
    }

    if (state.selectedSpecialtyId == null) {
      _emitFailure(t.pleaseSelectSpecialty);
      return;
    }

    if (state.isLoadingMedicalServices) return;

    emit(
      state.copyWith(status: DoctorFormStatus.saving, clearErrorMessage: true),
    );

    try {
      if (isEditMode) {
        await _updateDoctor(fullName: name, fee: fee);
      } else {
        await _createDoctor(fullName: name, fee: fee);
      }

      if (isClosed) return;

      emit(
        state.copyWith(
          status: DoctorFormStatus.success,
          clearErrorMessage: true,
        ),
      );
    } catch (_) {
      _emitFailure(t.unableToSaveDoctor);
    }
  }

  Future<void> _createDoctor({
    required String fullName,
    required double fee,
  }) async {
    final doctor = await _runSaveStep(
      'createDoctor',
      () => _managementRepository.createDoctor(
        fullName: fullName,
        specialtyId: state.selectedSpecialtyId!,
        fee: fee,
        isActive: state.isActive,
      ),
    );

    if (isClosed) return;

    // Keep the created record if a subsequent operation fails.
    emit(state.copyWith(doctor: doctor));

    await _runSaveStep(
      'saveDoctorMedicalServices',
      () => _medicalServiceRepository.saveDoctorMedicalServices(
        doctorId: doctor.id,
        medicalServiceIds: state.selectedMedicalServiceIds,
      ),
    );

    final imageFile = state.selectedImageFile;

    if (imageFile != null) {
      await _runSaveStep(
        'uploadDoctorImage',
        () => _managementRepository.uploadDoctorImage(
          doctorId: doctor.id,
          file: imageFile,
          extension: state.imageExtension ?? 'jpg',
        ),
      );
    }
  }

  Future<void> _updateDoctor({
    required String fullName,
    required double fee,
  }) async {
    final doctor = state.doctor!;

    // Step 1: Update basic doctor information.
    await _runSaveStep(
      'updateDoctor',
      () => _managementRepository.updateDoctor(
        doctorId: doctor.id,
        fullName: fullName,
        specialtyId: state.selectedSpecialtyId!,
        fee: fee,
      ),
    );

    // Step 2: Save doctor medical services.
    await _runSaveStep(
      'saveDoctorMedicalServices',
      () => _medicalServiceRepository.saveDoctorMedicalServices(
        doctorId: doctor.id,
        medicalServiceIds: state.selectedMedicalServiceIds,
      ),
    );

    // Step 3: Upload the image if a new one was selected.
    final imageFile = state.selectedImageFile;
    String? updatedImageUrl;

    if (imageFile != null) {
      updatedImageUrl = await _runSaveStep(
        'uploadDoctorImage',
        () => _managementRepository.uploadDoctorImage(
          doctorId: doctor.id,
          file: imageFile,
          extension: state.imageExtension ?? 'jpg',
        ),
      );
    }

    // Step 4: Update doctor active status if it changed.
    if (state.isActive != doctor.isActive) {
      await _runSaveStep(
        'updateDoctorStatus',
        () => _managementRepository.updateDoctorStatus(
          doctorId: doctor.id,
          isActive: state.isActive,
        ),
      );
    }

    if (isClosed) return;

    final updatedDoctor = doctor.copyWith(
      fullName: fullName,
      specialtyId: state.selectedSpecialtyId!,
      fee: fee,
      isActive: state.isActive,
      imageUrl: updatedImageUrl ?? doctor.imageUrl,
    );

    emit(state.copyWith(doctor: updatedDoctor));
  }

  /// Executes a save operation and logs its exact failure location.
  Future<T> _runSaveStep<T>(
    String operation,
    Future<T> Function() action,
  ) async {
    try {
      return await action();
    } catch (error, stackTrace) {
      mapAppFailure(
        error,
        stackTrace,
      ).logDiagnostic('DoctorFormCubit.$operation');

      rethrow;
    }
  }

  Future<void> deleteDoctor() async {
    if (state.status == DoctorFormStatus.saving ||
        state.status == DoctorFormStatus.deleting) {
      return;
    }

    final doctor = state.doctor;

    if (doctor == null) return;

    emit(
      state.copyWith(
        status: DoctorFormStatus.deleting,
        clearErrorMessage: true,
      ),
    );

    try {
      await _managementRepository.deleteDoctor(doctor.id);

      if (isClosed) return;

      emit(
        state.copyWith(
          status: DoctorFormStatus.success,
          clearErrorMessage: true,
        ),
      );
    } catch (_) {
      _emitFailure(t.unableToDeleteDoctor);
    }
  }

  void _emitFailure(String message) {
    if (isClosed) return;

    emit(
      state.copyWith(status: DoctorFormStatus.failure, errorMessage: message),
    );
  }
}
