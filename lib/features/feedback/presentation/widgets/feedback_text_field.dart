import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:can_i_eat_it/app/theme/app_colors.dart';
import 'package:can_i_eat_it/app/theme/app_spacing.dart';
import 'package:can_i_eat_it/app/theme/app_text_styles.dart';

/// 의견 보내기 입력란 — 흰 카드 + 테두리(포커스 시 primary).
///
/// 글자 수는 표시하지 않는다. [maxLength]는 입력 자체만 막는다.
class FeedbackTextField extends StatelessWidget {
  const FeedbackTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    this.maxLength,
    this.minLines = 1,
    this.maxLines = 1,
    this.keyboardType,
    this.hasError = false,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final int? maxLength;
  final int minLines;
  final int maxLines;
  final TextInputType? keyboardType;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return Focus(
      child: Builder(
        builder: (context) {
          final borderColor = hasError
              ? AppColors.danger
              : Focus.of(context).hasFocus
                  ? AppColors.primary
                  : AppColors.border;
          return Container(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
              border: Border.all(color: borderColor),
            ),
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              minLines: minLines,
              maxLines: maxLines,
              keyboardType: keyboardType,
              inputFormatters: [
                if (maxLength != null)
                  LengthLimitingTextInputFormatter(maxLength),
              ],
              style: AppTextStyles.body2Regular.copyWith(
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: AppTextStyles.body2Medium.copyWith(
                  color: AppColors.textTertiary,
                ),
                isCollapsed: true,
                border: InputBorder.none,
              ),
            ),
          );
        },
      ),
    );
  }
}
