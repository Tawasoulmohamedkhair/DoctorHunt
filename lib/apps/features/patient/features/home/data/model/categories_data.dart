import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/generated/assets.gen.dart';

class CategoriesData {
  final categories = [
    {'image': Assets.images.orthopedics.path, 'color': AppColors.moderate},
    {'image': Assets.images.internal.path, 'color': AppColors.cyan},
    {'image': Assets.images.surgery.path, 'color': AppColors.yellow},
    {'image': Assets.images.pediatrics.path, 'color': AppColors.redaura},
  ];
}
