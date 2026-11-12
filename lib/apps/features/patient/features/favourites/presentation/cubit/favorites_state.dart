
import 'package:doctor_hunt/apps/core/error/app_error.dart';
import 'package:equatable/equatable.dart';

class FavoritesState extends Equatable {
  final Set<String> doctorIds;
  final bool isLoading;
  final AppErrorCode? errorCode;

  const FavoritesState({
    this.doctorIds = const {},
    this.isLoading = false,
    this.errorCode,
  });

  bool isFavorite(String doctorId) => doctorIds.contains(doctorId);

  FavoritesState copyWith({
    Set<String>? doctorIds,
    bool? isLoading,
    AppErrorCode? errorCode,
    bool clearError = false,
  }) {
    return FavoritesState(
      doctorIds: doctorIds ?? this.doctorIds,
      isLoading: isLoading ?? this.isLoading,
      errorCode: clearError ? null : errorCode ?? this.errorCode,
    );
  }

  @override
  List<Object?> get props => [doctorIds, isLoading, errorCode];
}
