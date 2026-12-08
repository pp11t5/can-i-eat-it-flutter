import 'dart:io';

import 'package:flutter/material.dart';

import 'package:can_i_eat_it/app/theme/app_colors.dart';
import 'package:can_i_eat_it/app/theme/app_icon_sizes.dart';
import 'package:can_i_eat_it/app/theme/app_icons.dart';
import 'package:can_i_eat_it/app/theme/app_spacing.dart';
import 'package:can_i_eat_it/app/theme/app_text_styles.dart';
import 'package:can_i_eat_it/app/widgets/app_icon.dart';

/// 오류 화면 첨부 행 — 썸네일(순번 배지) + `사진 추가` 타일.
class FeedbackPhotoAttachments extends StatelessWidget {
  const FeedbackPhotoAttachments({
    super.key,
    required this.imagePaths,
    required this.canAdd,
    required this.onAdd,
    required this.onOpen,
  });

  final List<String> imagePaths;
  final bool canAdd;
  final VoidCallback onAdd;
  final ValueChanged<String> onOpen;

  static const double _tileSize = 88;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.itemGap,
      runSpacing: AppSpacing.itemGap,
      children: [
        for (final (index, path) in imagePaths.indexed)
          _Thumbnail(
            path: path,
            order: index + 1,
            size: _tileSize,
            onTap: () => onOpen(path),
          ),
        if (canAdd) _AddTile(size: _tileSize, onTap: onAdd),
      ],
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({
    required this.path,
    required this.order,
    required this.size,
    required this.onTap,
  });

  final String path;
  final int order;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSpacing.radiusCard);
    return GestureDetector(
      onTap: onTap,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: radius,
                child: Image.file(
                  File(path),
                  fit: BoxFit.cover,
                  cacheWidth: size.toInt() * 3,
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: AppColors.primary),
                ),
              ),
            ),
            Positioned(
              top: AppSpacing.xs,
              right: AppSpacing.xs,
              child: Container(
                width: AppIconSizes.s20,
                height: AppIconSizes.s20,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$order',
                  style: AppTextStyles.caption1Bold.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.size, required this.onTap});

  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSpacing.radiusCard);
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: SizedBox.square(
          dimension: size,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AppIcon(AppIcons.plusCircle, size: AppIconSizes.s20),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '사진 추가',
                style: AppTextStyles.caption1Medium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
