import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:can_i_eat_it/app/theme/app_colors.dart';
import 'package:can_i_eat_it/app/theme/app_icons.dart';
import 'package:can_i_eat_it/app/theme/app_spacing.dart';
import 'package:can_i_eat_it/app/theme/app_text_styles.dart';
import 'package:can_i_eat_it/app/widgets/app_button.dart';
import 'package:can_i_eat_it/app/widgets/app_icon.dart';

/// 첨부 사진 크게 보기. `사진 삭제`를 누르면 true를 돌려주며 닫힌다.
class FeedbackPhotoViewerScreen extends StatelessWidget {
  const FeedbackPhotoViewerScreen({super.key, required this.imagePath});

  static const String routePath = '/mypage/feedback/photo';

  final String imagePath;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const AppIcon(AppIcons.close, semanticsLabel: '닫기'),
          onPressed: () => context.pop(),
        ),
        title: Text(
          '첨부 사진',
          style: AppTextStyles.body1Medium.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sectionGap),
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                  child: Image.file(File(imagePath), fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.cardPadding,
              AppSpacing.cardPadding,
              AppSpacing.cardPadding,
              AppSpacing.sectionGap + bottomInset,
            ),
            child: AppButton.danger(
              label: '사진 삭제',
              onPressed: () => context.pop(true),
              isExpanded: true,
            ),
          ),
        ],
      ),
    );
  }
}
