import 'package:doctor_hunt/apps/core/di/injection.dart';
import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/models/doctor_model.dart';
import 'package:doctor_hunt/apps/core/helper/medical_service_localization.dart';
import 'package:doctor_hunt/apps/core/widgets/doctor_card.dart';
import 'package:doctor_hunt/apps/core/widgets/header_appbar.dart';
import 'package:doctor_hunt/apps/features/common/auth/data/repository/auth_repo.dart';
import 'package:doctor_hunt/apps/features/patient/features/doctor_details/presentation/cubit/doctordetails_cubit.dart';
import 'package:doctor_hunt/apps/features/patient/features/doctor_details/presentation/cubit/doctordetails_state.dart';
import 'package:doctor_hunt/apps/features/patient/features/doctor_details/presentation/widgets/clinic_location_section.dart';
import 'package:doctor_hunt/apps/features/patient/features/doctor_details/presentation/widgets/doctor_reviews_section.dart';
import 'package:doctor_hunt/apps/features/patient/features/favourites/presentation/cubit/favorites_cubit.dart';
import 'package:doctor_hunt/apps/features/patient/features/favourites/presentation/cubit/favorites_state.dart';
import 'package:doctor_hunt/apps/router/app_routers.dart';
import 'package:doctor_hunt/generated/assets.gen.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DoctorDetailsScreen extends StatefulWidget {
  final String doctorId;

  const DoctorDetailsScreen({super.key, required this.doctorId});

  @override
  State<DoctorDetailsScreen> createState() => _DoctorDetailsScreenState();
}

class _DoctorDetailsScreenState extends State<DoctorDetailsScreen> {
  @override
  void initState() {
    super.initState();

    context.read<DoctorDetailsCubit>().loadDoctorDetails(widget.doctorId);

    final patientId = getIt<AuthRepository>().currentUserId;
    if (patientId != null) {
      context.read<FavoritesCubit>().loadFavorites(patientId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(Assets.images.bg.path, fit: BoxFit.cover),
          ),
          SafeArea(
            bottom: false,
            child: BlocBuilder<DoctorDetailsCubit, DoctorDetailsState>(
              builder: (context, state) {
                if (state is DoctorDetailsLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is DoctorDetailsError) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(context.w(16)),
                      child: Text(state.message, textAlign: TextAlign.center),
                    ),
                  );
                }

                if (state is DoctorDetailsLoaded) {
                  final DoctorModel doctor = state.doctor;

                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.w(16),
                      vertical: context.h(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: context.h(10)),

                        HeaderAppBar(
                          title: t.doctorDetails,
                          actionIcon: Icons.search,
                        ),

                        SizedBox(height: context.h(16)),

                        // Doctor information
                        BlocBuilder<FavoritesCubit, FavoritesState>(
                          builder: (context, favoritesState) {
                            final isFavorite = favoritesState.doctorIds
                                .contains(doctor.id);
                            return DoctorCard(
                              doctor: doctor,
                              isFavorite: isFavorite,
                              showFee: true,
                              showButton: true,
                              buttonLabel: t.bookNow,
                              onButtonTap: () {
                                SelectTimeRoute(
                                  doctorId: doctor.id,
                                ).push(context);
                              },
                              onFavoriteTap: () {
                                final patientId =
                                    getIt<AuthRepository>().currentUserId;

                                if (patientId == null) return;

                                context.read<FavoritesCubit>().toggleFavorite(
                                  patientId: patientId,
                                  doctorId: doctor.id,
                                );
                              },
                            );
                          },
                        ),

                        SizedBox(height: context.h(24)),

                        // Doctor services
                        Text(t.service, style: context.medium18textSecondary),

                        SizedBox(height: context.h(12)),

                        if (state.services.isEmpty)
                          Text(
                            t.noServicesAvailableForDoctor,
                            style: context.light13textSub,
                          )
                        else
                          ...state.services.map(
                            (service) => Padding(
                              padding: EdgeInsets.only(bottom: context.h(20)),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.check_circle_outline,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    size: context.sp(18),
                                  ),
                                  SizedBox(width: context.w(8)),
                                  Expanded(
                                    child: Text(
                                      localizeMedicalService(context, service),
                                      style: context.light13textSub,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                        SizedBox(height: context.h(20)),
                        DoctorReviewsSection(
                          reviews: state.reviews,
                          reviewsCount: doctor.reviewsCount,
                        ),

                        SizedBox(height: context.h(20)),

                        // Clinic location
                        const ClinicLocationSection(),

                        SizedBox(height: context.h(20)),
                      ],
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}
