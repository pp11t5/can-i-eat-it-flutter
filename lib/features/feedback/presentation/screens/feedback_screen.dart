import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:can_i_eat_it/app/theme/app_colors.dart';
import 'package:can_i_eat_it/app/theme/app_icon_sizes.dart';
import 'package:can_i_eat_it/app/theme/app_icons.dart';
import 'package:can_i_eat_it/app/theme/app_spacing.dart';
import 'package:can_i_eat_it/app/theme/app_text_styles.dart';
import 'package:can_i_eat_it/app/widgets/app_button.dart';
import 'package:can_i_eat_it/app/widgets/app_icon.dart';
import 'package:can_i_eat_it/app/widgets/app_toast.dart';
import 'package:can_i_eat_it/app/widgets/confirm_modal.dart';
import 'package:can_i_eat_it/app/widgets/selectable_chip.dart';
import 'package:can_i_eat_it/features/feedback/domain/entities/feedback.dart';
import 'package:can_i_eat_it/features/feedback/presentation/providers/feedback_form_controller.dart';
import 'package:can_i_eat_it/features/feedback/presentation/screens/feedback_photo_viewer_screen.dart';
import 'package:can_i_eat_it/features/feedback/presentation/widgets/feedback_photo_attachments.dart';
import 'package:can_i_eat_it/features/feedback/presentation/widgets/feedback_text_field.dart';

/// 의견 보내기 화면 (마이 > 의견 보내기, 홈 안내 `바로 작성하기`).
class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  static const String routePath = '/mypage/feedback';

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _contentController = TextEditingController();
  final _emailController = TextEditingController();

  FeedbackFormController get _form =>
      ref.read(feedbackFormControllerProvider.notifier);

  @override
  void dispose() {
    _contentController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _onAddPhotos() async {
    try {
      await _form.pickImages();
    } catch (_) {
      if (mounted) await showAppToast(context, '사진을 불러오지 못했어요.');
    }
  }

  Future<void> _onOpenPhoto(String path) async {
    final deleted = await context.push<bool>(
      FeedbackPhotoViewerScreen.routePath,
      extra: path,
    );
    if (deleted != true || !mounted) return;
    _form.removeImage(path);
    await showConfirmModal(
      context,
      title: '사진이 삭제되었어요.',
      primaryLabel: '확인하기',
      primaryColor: AppColors.primary,
    );
  }

  Future<void> _onSubmit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final result = await _form.submit();
    if (!mounted) return;
    switch (result) {
      case FeedbackSubmitResult.success:
        await _showSubmittedModal();
      case FeedbackSubmitResult.failed:
        await showAppToast(context, '의견을 보내지 못했어요. 다시 시도해주세요.');
      case FeedbackSubmitResult.invalidEmail:
        break;
    }
  }

  Future<void> _showSubmittedModal() async {
    final action = await showConfirmModal(
      context,
      title: '소중한 의견 감사해요.',
      body: "의견이 제출되었어요.\n이어서 작성하려면 '계속 작성'을 눌러주세요.",
      bodyStyle: AppTextStyles.body2Medium,
      primaryLabel: '나가기',
      primaryColor: AppColors.primary,
      secondaryLabel: '계속 작성',
      layout: ConfirmModalLayout.horizontal,
    );
    if (!mounted) return;
    if (action == ConfirmModalAction.primary) {
      // 홈 안내로 들어온 경우에도 마이페이지로 나간다.
      context.go('/mypage');
      return;
    }
    _contentController.clear();
    _emailController.clear();
    _form.reset();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(feedbackFormControllerProvider);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: const _FeedbackAppBar(),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.sectionGap,
                AppSpacing.screenPadding,
                AppSpacing.sectionGap,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionLabel('어떤 의견을 보내시나요?'),
                  Wrap(
                    spacing: AppSpacing.itemGap,
                    runSpacing: AppSpacing.itemGap,
                    children: [
                      for (final type in FeedbackType.values)
                        SelectableChip(
                          label: type.label,
                          selected: type == state.type,
                          onTap: () => _form.selectType(type),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),
                  const _SectionLabel('의견 내용 (필수)'),
                  FeedbackTextField(
                    controller: _contentController,
                    hintText: state.type.contentHint,
                    onChanged: _form.updateContent,
                    maxLength: FeedbackLimits.contentMaxLength,
                    minLines: 3,
                    maxLines: 6,
                    keyboardType: TextInputType.multiline,
                  ),
                  if (state.type.requiresImage) ...[
                    const SizedBox(height: AppSpacing.sectionGap),
                    const _SectionLabel('오류 화면 (필수)'),
                    FeedbackPhotoAttachments(
                      imagePaths: state.imagePaths,
                      canAdd: state.canAddImage,
                      onAdd: _onAddPhotos,
                      onOpen: _onOpenPhoto,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sectionGap),
                  const _SectionLabel('답변받을 이메일 (선택)'),
                  FeedbackTextField(
                    controller: _emailController,
                    hintText: 'canieat@gmail.com',
                    onChanged: _form.updateEmail,
                    keyboardType: TextInputType.emailAddress,
                    hasError: state.showEmailError,
                  ),
                  if (state.showEmailError) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '이메일 형식을 확인해주세요.',
                      style: AppTextStyles.body2Medium.copyWith(
                        color: AppColors.danger,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          // Scaffold가 키보드 높이만큼 body를 줄이므로 CTA는 키보드 위에 붙는다.
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.itemGap,
              AppSpacing.screenPadding,
              AppSpacing.cardPadding + bottomInset,
            ),
            child: AppButton.primary(
              label: '의견 보내기',
              onPressed: state.canSubmit ? _onSubmit : null,
              isLoading: state.isSubmitting,
              isExpanded: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedbackAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _FeedbackAppBar();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: const AppIcon(
          AppIcons.chevronLeft,
          size: AppIconSizes.s32,
          semanticsLabel: '뒤로 가기',
        ),
        onPressed: () => context.pop(),
      ),
      title: Text(
        '의견 보내기',
        style: AppTextStyles.body1Medium.copyWith(color: AppColors.textPrimary),
      ),
      shape: const Border(
        bottom: BorderSide(color: AppColors.surfaceBackground),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.itemGap),
      child: Text(
        label,
        style: AppTextStyles.body2Bold.copyWith(color: AppColors.textPrimary),
      ),
    );
  }
}

extension on FeedbackType {
  String get label => switch (this) {
        FeedbackType.feature => '기능 제안',
        FeedbackType.bug => '오류 신고',
        FeedbackType.other => '기타',
      };

  String get contentHint => switch (this) {
        FeedbackType.feature => '궁금하거나 제안하고 싶은 내용을 설명해주세요.',
        FeedbackType.bug => '오류가 발생한 시간을 구체적으로 작성해주세요.',
        FeedbackType.other => '자유롭게 의견을 작성해주세요.',
      };
}
