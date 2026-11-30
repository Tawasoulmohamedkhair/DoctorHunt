import 'dart:async';

import 'package:doctor_hunt/apps/core/helper/specialty_search_localization.dart';
import 'package:doctor_hunt/apps/core/models/doctor_model.dart';
import 'package:doctor_hunt/apps/core/repository/doctor_repository.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'finddoctor_state.dart';

class FindDoctorsCubit extends Cubit<FindDoctorsState> {
  final DoctorRepository _doctorRepository;

  FindDoctorsCubit(this._doctorRepository) : super(FindDoctorsInitial());

  List<DoctorModel> _allDoctors = [];

  bool _sortByRating = false;
  bool _isLoading = false;

  String _currentQuery = '';

  int _loadRequestId = 0;

  Timer? _debounceTimer;

  Future<void> loadDoctors({
    String query = '',
    bool sortByRating = false,
  }) async {
    final requestId = ++_loadRequestId;

    _debounceTimer?.cancel();

    _currentQuery = query;
    _sortByRating = sortByRating;
    _isLoading = true;

    emit(FindDoctorsLoading());

    try {
      final doctors = await _doctorRepository.getActiveDoctors();

      if (isClosed || requestId != _loadRequestId) return;

      _allDoctors = doctors;
      _isLoading = false;

      _filterDoctors(_currentQuery);
    } catch (e) {
      if (isClosed || requestId != _loadRequestId) return;

      _isLoading = false;
      emit(FindDoctorsError(t.unabletoloaddoctors));
    }
  }

  void search(String query) {
    _currentQuery = query;

    _debounceTimer?.cancel();

    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (isClosed || _isLoading) return;

      _filterDoctors(_currentQuery);
    });
  }

  void _filterDoctors(String query) {
    if (isClosed) return;

    final normalizedQuery = query.trim().toLowerCase();

    final filteredDoctors = _allDoctors.where((doctor) {
      final firstName = doctor.fullName
          .trim()
          .split(RegExp(r'\s+'))
          .first
          .toLowerCase();

      final localizedSpecialty = localizeSpecialtyForSearch(
        doctor.specialtyName,
      ).trim().toLowerCase();

      return firstName.contains(normalizedQuery) ||
          localizedSpecialty.contains(normalizedQuery);
    }).toList();

    if (_sortByRating) {
      filteredDoctors.sort((a, b) => b.rating.compareTo(a.rating));
    }

    emit(FindDoctorsLoaded(doctors: filteredDoctors, query: query));
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    _loadRequestId++;

    return super.close();
  }
}
