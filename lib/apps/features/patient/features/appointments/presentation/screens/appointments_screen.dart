import 'package:doctor_hunt/apps/core/di/injection.dart';
import 'package:doctor_hunt/apps/core/helper/app_error_localization.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/core/widgets/header_appbar.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/presentation/cubit/appointment_cubit.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/presentation/cubit/appointment_state.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/presentation/widgets/appointment_card.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/presentation/widgets/appointment_message_view.dart';
import 'package:doctor_hunt/generated/assets.gen.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum _AppointmentFilter {
  upcoming,
  completed,
  cancelled;

  String get status {
    return switch (this) {
      upcoming => 'upcoming',
      completed => 'completed',
      cancelled => 'cancelled',
    };
  }

  String label(Translations t) {
    return switch (this) {
      upcoming => t.upcoming,
      completed => t.completed,
      cancelled => t.cancelled,
    };
  }

  String emptyMessage(Translations t) {
    return switch (this) {
      upcoming => t.noUpcomingAppointments,
      completed => t.noCompletedAppointments,
      cancelled => t.noCancelledAppointments,
    };
  }
}

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AppointmentCubit>()..getMyAppointments(),
      child: const _AppointmentsView(),
    );
  }
}

class _AppointmentsView extends StatefulWidget {
  const _AppointmentsView();

  @override
  State<_AppointmentsView> createState() => _AppointmentsViewState();
}

class _AppointmentsViewState extends State<_AppointmentsView> {
  _AppointmentFilter _selectedFilter = _AppointmentFilter.upcoming;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(Assets.images.bg.path, fit: BoxFit.cover),
          ),
          SafeArea(
            child: Column(
              children: [
                HeaderAppBar(
                  title: t.appointments,
                  onBackPressed: () {},
                  showBackButton: true,
                ),
                _buildTabs(t),
                Expanded(child: _buildAppointmentsContent(t)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs(Translations t) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: _AppointmentFilter.values.map((filter) {
          final isSelected = _selectedFilter == filter;

          return Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                end: filter != _AppointmentFilter.cancelled ? 8 : 0,
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () {
                  setState(() {
                    _selectedFilter = filter;
                  });
                },
                child: Container(
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.surfaceMint,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    filter.label(t),
                    style: context.regularPx12.copyWith(
                      fontWeight: isSelected
                          ? FontWeight.w500
                          : FontWeight.w400,
                      color: isSelected ? AppColors.white : AppColors.primary,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAppointmentsContent(Translations t) {
    return BlocConsumer<AppointmentCubit, AppointmentState>(
      listener: _handleAppointmentState,
      builder: (context, state) {
        if (state is AppointmentInitial || state is AppointmentLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        if (state is AppointmentError) {
          return MessageView(
            message: localizeAppError(context, state.errorCode),
            actionLabel: t.tryAgain,
            onAction: () {
              context.read<AppointmentCubit>().getMyAppointments();
            },
          );
        }

        if (state is AppointmentLoaded) {
          return _buildLoadedAppointments(context, state, t);
        }

        return const SizedBox.shrink();
      },
    );
  }

  void _handleAppointmentState(BuildContext context, AppointmentState state) {
    if (state is! AppointmentLoaded || state.refreshErrorCode == null) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(localizeAppError(context, state.refreshErrorCode!)),
        ),
      );
  }

  Widget _buildLoadedAppointments(
    BuildContext context,
    AppointmentLoaded state,
    Translations t,
  ) {
    final appointments = state.appointments
        .where((appointment) => appointment.status == _selectedFilter.status)
        .toList();

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () {
        return context.read<AppointmentCubit>().getMyAppointments();
      },
      child: appointments.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.5,
                  child: Center(
                    child: MessageView(
                      message: _selectedFilter.emptyMessage(t),
                    ),
                  ),
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              itemCount: appointments.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return AppointmentCard(appointment: appointments[index]);
              },
            ),
    );
  }
}
