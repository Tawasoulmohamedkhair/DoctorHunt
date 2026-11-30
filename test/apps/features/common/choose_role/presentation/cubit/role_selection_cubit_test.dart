import 'package:doctor_hunt/apps/features/common/choose_role/presentation/cubit/role_selection_cubit.dart';
import 'package:doctor_hunt/apps/features/common/choose_role/presentation/cubit/role_selection_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late RoleSelectionCubit cubit;

  setUp(() {
    cubit = RoleSelectionCubit();
  });

  tearDown(() {
    cubit.close();
  });

  group('RoleSelectionCubit', () {
    test('initial state should have patient as the selected role', () {
      expect(cubit.state.selectedRole, UserRole.patient);
    });

    test('selectRole should update the selected role to admin', () {
      cubit.selectRole(UserRole.admin);

      expect(cubit.state.selectedRole, UserRole.admin);
    });

    test('selectRole should update the selected role to patient', () {
      cubit.selectRole(UserRole.admin);
      cubit.selectRole(UserRole.patient);

      expect(cubit.state.selectedRole, UserRole.patient);
    });

    test('selectRole should emit the updated state', () {
      expect(
        cubit.stream,
        emitsInOrder([
          isA<RoleSelectionState>().having(
            (state) => state.selectedRole,
            'selectedRole',
            UserRole.admin,
          ),
        ]),
      );

      cubit.selectRole(UserRole.admin);
    });
  });
}
