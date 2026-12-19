// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/input_type.dart';
import '../models/submission_state.dart';
import '../providers/submission_provider.dart';
import '../theme/phishguard_theme.dart';
import 'analysis_dashboard.dart';
import 'attachment_menu.dart';
import 'input_type_chip.dart';

/// Central PhishGuard message submission card with a bottom-left "+"
/// attachment button replacing separate channel tabs and long placeholders.
class SubmissionCard extends ConsumerStatefulWidget {
  const SubmissionCard({super.key});

  @override
  ConsumerState<SubmissionCard> createState() => _SubmissionCardState();
}

class _SubmissionCardState extends ConsumerState<SubmissionCard> {
  final GlobalKey _plusButtonKey = GlobalKey();

  late final TextEditingController _messageController;
  late final TextEditingController _emailSenderController;
  late final TextEditingController _emailSubjectController;
  late final TextEditingController _emailBodyController;
  late final TextEditingController _companyController;
  late final TextEditingController _recruiterEmailController;
  late final TextEditingController _offerDetailsController;
  late final TextEditingController _screenshotManualController;
  late final TextEditingController _urlController;
  late final TextEditingController _voiceManualController;

  @override
  void initState() {
    super.initState();
    final initial = ref.read(submissionControllerProvider);
    _messageController = TextEditingController(text: initial.messageText);
    _emailSenderController = TextEditingController(text: initial.emailSender);
    _emailSubjectController = TextEditingController(text: initial.emailSubject);
    _emailBodyController = TextEditingController(text: initial.emailBody);
    _companyController = TextEditingController(text: initial.companyName);
    _recruiterEmailController = TextEditingController(
      text: initial.recruiterEmail,
    );
    _offerDetailsController = TextEditingController(text: initial.offerDetails);
    _screenshotManualController = TextEditingController(
      text: initial.screenshotManualText,
    );
    _urlController = TextEditingController(text: initial.suspiciousUrl);
    _voiceManualController = TextEditingController(
      text: initial.voiceManualTranscript,
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _emailSenderController.dispose();
    _emailSubjectController.dispose();
    _emailBodyController.dispose();
    _companyController.dispose();
    _recruiterEmailController.dispose();
    _offerDetailsController.dispose();
    _screenshotManualController.dispose();
    _urlController.dispose();
    _voiceManualController.dispose();
    super.dispose();
  }

  void _syncController(TextEditingController controller, String value) {
    if (controller.text != value) {
      controller.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
  }

  Future<void> _openAttachmentMenu(SubmissionInputType? selectedType) async {
    final chosen = await showAttachmentMenu(
      context: context,
      anchorKey: _plusButtonKey,
      selectedType: selectedType,
    );
    if (!mounted || chosen == null) return;
    ref.read(submissionControllerProvider.notifier).selectInputType(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(submissionControllerProvider);
    final controller = ref.read(submissionControllerProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    // Keep text controllers synchronized with Riverpod state (e.g., samples, clear).
    _syncController(_messageController, form.messageText);
    _syncController(_emailSenderController, form.emailSender);
    _syncController(_emailSubjectController, form.emailSubject);
    _syncController(_emailBodyController, form.emailBody);
    _syncController(_companyController, form.companyName);
    _syncController(_recruiterEmailController, form.recruiterEmail);
    _syncController(_offerDetailsController, form.offerDetails);
    _syncController(_screenshotManualController, form.screenshotManualText);
    _syncController(_urlController, form.suspiciousUrl);
    _syncController(_voiceManualController, form.voiceManualTranscript);

    final isCompact =
        MediaQuery.sizeOf(context).width < PhishGuardBreakpoints.mobile;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: PhishGuardColors.surface,
            borderRadius: BorderRadius.circular(PhishGuardRadii.xl),
            border: Border.all(
              color: form.selectedType != null
                  ? PhishGuardColors.primaryBorder
                  : PhishGuardColors.borderStrong,
              width: form.selectedType != null ? 1.3 : 1.0,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0E0E1F2F),
                blurRadius: 28,
                offset: Offset(0, 12),
              ),
              BoxShadow(
                color: Color(0x080E1F2F),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              isCompact ? 14 : 20,
              isCompact ? 14 : 18,
              isCompact ? 14 : 20,
              isCompact ? 12 : 14,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Selected input type header chip with Change / Remove controls.
                AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  child: form.selectedType == null
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: InputTypeChip(
                            inputType: form.selectedType!,
                            loadedSampleTitle: form.loadedSampleTitle,
                            onChangeRequested: () =>
                                _openAttachmentMenu(form.selectedType),
                            onRemoveRequested: controller.clearSelectedInput,
                          ),
                        ),
                ),

                // Adaptive composer body area.
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    child: _buildComposerBody(
                      context: context,
                      form: form,
                      controller: controller,
                    ),
                  ),
                ),

                const SizedBox(height: 14),
                const Divider(),
                const SizedBox(height: 10),

                // Bottom toolbar: "+" button at bottom-left, Check Message at bottom-right.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _PlusAttachmentButton(
                      key: _plusButtonKey,
                      hasSelection: form.selectedType != null,
                      onPressed: () => _openAttachmentMenu(form.selectedType),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          form.validationHint,
                          style: textTheme.bodySmall?.copyWith(
                            color: form.canCheckMessage
                                ? PhishGuardColors.primaryDark
                                : PhishGuardColors.textMuted,
                            fontWeight: form.canCheckMessage
                                ? FontWeight.w500
                                : FontWeight.w400,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (form.selectedType != null && !isCompact) ...[
                      TextButton(
                        key: const ValueKey('clear_fields_button'),
                        onPressed: controller.clearCurrentInputFields,
                        child: const Text('Clear'),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Semantics(
                      button: true,
                      enabled: form.canCheckMessage,
                      label: form.canCheckMessage
                          ? 'Check Message'
                          : 'Check Message disabled. ${form.validationHint}',
                      child: FilledButton.icon(
                        key: const ValueKey('check_message_button'),
                        onPressed: form.canCheckMessage
                            ? controller.submitScan
                            : null,
                        icon: form.isSubmitting
                            ? const SizedBox(
                                width: 15,
                                height: 15,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.shield_outlined, size: 17),
                        label: Text(
                          form.isSubmitting
                              ? (isCompact ? 'Checking...' : 'Checking...')
                              : (isCompact ? 'Check' : 'Check Message'),
                        ),
                        style: FilledButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            horizontal: isCompact ? 14 : 18,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Server validation error banner.
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: form.submissionError == null
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Container(
                    key: const ValueKey('submission_error_banner'),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: PhishGuardColors.errorBg,
                      borderRadius: BorderRadius.circular(PhishGuardRadii.md),
                      border: Border.all(color: PhishGuardColors.errorBorder),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          size: 19,
                          color: PhishGuardColors.error,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            form.submissionError!,
                            style: textTheme.bodySmall?.copyWith(
                              color: PhishGuardColors.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),

        // Structured Serverpod / n8n analysis result card.
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: form.analysisResult == null
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: AnalysisDashboard(
                    result: form.analysisResult!,
                    onDismiss: controller.dismissAnalysisResult,
                    onReset: controller.clearSelectedInput,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildComposerBody({
    required BuildContext context,
    required SubmissionFormState form,
    required SubmissionController controller,
  }) {
    final type = form.selectedType;
    if (type == null) {
      return _EmptyComposerPrompt(
        key: const ValueKey('composer_empty'),
        onOpenMenu: () => _openAttachmentMenu(null),
      );
    }

    if (type.isChatTextType) {
      return _ChatTextInputView(
        key: ValueKey('composer_${type.name}'),
        inputType: type,
        controller: _messageController,
        characterCount: form.activeCharacterCount,
        onChanged: controller.updateMessageText,
      );
    }

    return switch (type) {
      SubmissionInputType.email => _EmailInputView(
        key: const ValueKey('composer_email'),
        senderController: _emailSenderController,
        subjectController: _emailSubjectController,
        bodyController: _emailBodyController,
        senderError: form.emailSenderError,
        onSenderChanged: controller.updateEmailSender,
        onSubjectChanged: controller.updateEmailSubject,
        onBodyChanged: controller.updateEmailBody,
      ),
      SubmissionInputType.jobOffer => _JobOfferInputView(
        key: const ValueKey('composer_job_offer'),
        companyController: _companyController,
        recruiterEmailController: _recruiterEmailController,
        offerDetailsController: _offerDetailsController,
        recruiterEmailError: form.recruiterEmailError,
        onCompanyChanged: controller.updateCompanyName,
        onRecruiterEmailChanged: controller.updateRecruiterEmail,
        onOfferDetailsChanged: controller.updateOfferDetails,
      ),
      SubmissionInputType.screenshot => _ScreenshotInputView(
        key: const ValueKey('composer_screenshot'),
        form: form,
        manualTextController: _screenshotManualController,
        onPickImage: controller.pickScreenshot,
        onRemoveImage: controller.removeScreenshot,
        onManualTextChanged: controller.updateScreenshotManualText,
      ),
      SubmissionInputType.suspiciousLink => _SuspiciousLinkInputView(
        key: const ValueKey('composer_suspicious_link'),
        urlController: _urlController,
        urlError: form.suspiciousUrlError,
        defangedPreview: form.defangedUrlPreview,
        onChanged: controller.updateSuspiciousUrl,
      ),
      SubmissionInputType.voiceInput => _VoiceInputView(
        key: const ValueKey('composer_voice_input'),
        transcriptController: _voiceManualController,
        isTranscribing: form.isTranscribingVoice,
        voiceError: form.voiceError,
        voiceStatusMessage: form.voiceStatusMessage,
        onPickAudio: controller.pickAndTranscribeVoiceAudio,
        onTranscriptChanged: controller.updateVoiceManualTranscript,
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

class _PlusAttachmentButton extends StatelessWidget {
  const _PlusAttachmentButton({
    super.key,
    required this.hasSelection,
    required this.onPressed,
  });

  final bool hasSelection;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: hasSelection
          ? 'Change input type'
          : 'Add input type: SMS, WhatsApp, Telegram, Email, Job Offer, Upload Screenshot, Suspicious Link, or Voice Input',
      child: Tooltip(
        message: hasSelection ? 'Change input type' : 'Add message or media',
        child: Material(
          color: hasSelection
              ? PhishGuardColors.primarySoft
              : PhishGuardColors.surfaceSubtle,
          shape: const CircleBorder(),
          child: InkWell(
            key: const ValueKey('plus_attachment_button'),
            onTap: onPressed,
            customBorder: const CircleBorder(),
            hoverColor: PhishGuardColors.primarySoft,
            focusColor: PhishGuardColors.primarySoft,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: hasSelection
                      ? PhishGuardColors.primaryBorder
                      : PhishGuardColors.borderStrong,
                ),
              ),
              child: Icon(
                Icons.add_rounded,
                size: 22,
                color: hasSelection
                    ? PhishGuardColors.primaryDark
                    : PhishGuardColors.navy,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyComposerPrompt extends StatelessWidget {
  const _EmptyComposerPrompt({
    super.key,
    required this.onOpenMenu,
  });

  final VoidCallback onOpenMenu;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onOpenMenu,
      borderRadius: BorderRadius.circular(PhishGuardRadii.md),
      hoverColor: PhishGuardColors.surfaceSubtle.withValues(alpha: 0.45),
      child: Container(
        constraints: const BoxConstraints(minHeight: 112),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 18),
        alignment: Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Tap + to attach a message, email, offer, screenshot, link, or voice note.',
              style: textTheme.bodyLarge?.copyWith(
                color: PhishGuardColors.textMuted,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Or pick one of the synthetic sample messages below to explore.',
              style: textTheme.bodySmall?.copyWith(
                color: PhishGuardColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatTextInputView extends StatelessWidget {
  const _ChatTextInputView({
    super.key,
    required this.inputType,
    required this.controller,
    required this.characterCount,
    required this.onChanged,
  });

  final SubmissionInputType inputType;
  final TextEditingController controller;
  final int characterCount;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          textField: true,
          label: '${inputType.label} message content',
          child: TextField(
            key: ValueKey('text_input_${inputType.name}'),
            controller: controller,
            onChanged: onChanged,
            minLines: 4,
            maxLines: 9,
            maxLength: 5000,
            decoration: InputDecoration(
              hintText: inputType.hint,
              alignLabelWithHint: true,
              counterText: '',
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 2,
                vertical: 6,
              ),
            ),
            style: textTheme.bodyLarge?.copyWith(
              color: PhishGuardColors.navy,
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            '$characterCount / 5000',
            style: textTheme.labelSmall?.copyWith(
              color: PhishGuardColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmailInputView extends StatelessWidget {
  const _EmailInputView({
    super.key,
    required this.senderController,
    required this.subjectController,
    required this.bodyController,
    required this.senderError,
    required this.onSenderChanged,
    required this.onSubjectChanged,
    required this.onBodyChanged,
  });

  final TextEditingController senderController;
  final TextEditingController subjectController;
  final TextEditingController bodyController;
  final String? senderError;
  final ValueChanged<String> onSenderChanged;
  final ValueChanged<String> onSubjectChanged;
  final ValueChanged<String> onBodyChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final sideBySide = constraints.maxWidth >= 520;
            final senderField = TextField(
              key: const ValueKey('email_sender_field'),
              controller: senderController,
              onChanged: onSenderChanged,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: 'Sender email',
                hintText: 'sender@domain.example',
                errorText: senderError,
              ),
            );
            final subjectField = TextField(
              key: const ValueKey('email_subject_field'),
              controller: subjectController,
              onChanged: onSubjectChanged,
              decoration: const InputDecoration(
                labelText: 'Subject',
                hintText: 'Email subject line',
              ),
            );

            if (sideBySide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: senderField),
                  const SizedBox(width: 12),
                  Expanded(child: subjectField),
                ],
              );
            }
            return Column(
              children: [
                senderField,
                const SizedBox(height: 12),
                subjectField,
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('email_body_field'),
          controller: bodyController,
          onChanged: onBodyChanged,
          minLines: 4,
          maxLines: 8,
          maxLength: 5000,
          decoration: const InputDecoration(
            labelText: 'Email message',
            hintText: 'Paste the email text (exclude passwords or OTPs)...',
            alignLabelWithHint: true,
            counterText: '',
          ),
        ),
      ],
    );
  }
}

class _JobOfferInputView extends StatelessWidget {
  const _JobOfferInputView({
    super.key,
    required this.companyController,
    required this.recruiterEmailController,
    required this.offerDetailsController,
    required this.recruiterEmailError,
    required this.onCompanyChanged,
    required this.onRecruiterEmailChanged,
    required this.onOfferDetailsChanged,
  });

  final TextEditingController companyController;
  final TextEditingController recruiterEmailController;
  final TextEditingController offerDetailsController;
  final String? recruiterEmailError;
  final ValueChanged<String> onCompanyChanged;
  final ValueChanged<String> onRecruiterEmailChanged;
  final ValueChanged<String> onOfferDetailsChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final sideBySide = constraints.maxWidth >= 520;
            final companyField = TextField(
              key: const ValueKey('job_company_field'),
              controller: companyController,
              onChanged: onCompanyChanged,
              decoration: const InputDecoration(
                labelText: 'Company name',
                hintText: 'Company claiming to hire',
              ),
            );
            final recruiterField = TextField(
              key: const ValueKey('job_recruiter_email_field'),
              controller: recruiterEmailController,
              onChanged: onRecruiterEmailChanged,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: 'Recruiter email',
                hintText: 'recruiter@company.example',
                errorText: recruiterEmailError,
              ),
            );

            if (sideBySide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: companyField),
                  const SizedBox(width: 12),
                  Expanded(child: recruiterField),
                ],
              );
            }
            return Column(
              children: [
                companyField,
                const SizedBox(height: 12),
                recruiterField,
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('job_offer_details_field'),
          controller: offerDetailsController,
          onChanged: onOfferDetailsChanged,
          minLines: 4,
          maxLines: 8,
          maxLength: 5000,
          decoration: const InputDecoration(
            labelText: 'Offer details',
            hintText:
                'Paste role description, salary claims, interview process, or requested fees...',
            alignLabelWithHint: true,
            counterText: '',
          ),
        ),
      ],
    );
  }
}

class _ScreenshotInputView extends StatelessWidget {
  const _ScreenshotInputView({
    super.key,
    required this.form,
    required this.manualTextController,
    required this.onPickImage,
    required this.onRemoveImage,
    required this.onManualTextChanged,
  });

  final SubmissionFormState form;
  final TextEditingController manualTextController;
  final VoidCallback onPickImage;
  final VoidCallback onRemoveImage;
  final ValueChanged<String> onManualTextChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final screenshot = form.screenshot;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Honest Phase 1 integration notice for OCR.
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: PhishGuardColors.infoBg,
            borderRadius: BorderRadius.circular(PhishGuardRadii.md),
            border: Border.all(color: PhishGuardColors.infoBorder),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: PhishGuardColors.infoText,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'OCR extraction is not configured yet in Phase 1. Images stay '
                  'in local memory for preview only. You can also type the '
                  'visible message text manually below.',
                  style: textTheme.bodySmall?.copyWith(
                    color: PhishGuardColors.infoText,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Image picker box or validated image preview.
        if (screenshot == null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
            decoration: BoxDecoration(
              color: PhishGuardColors.surfaceElevated,
              borderRadius: BorderRadius.circular(PhishGuardRadii.md),
              border: Border.all(
                color: form.screenshotError != null
                    ? PhishGuardColors.errorBorder
                    : PhishGuardColors.borderStrong,
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.add_photo_alternate_outlined,
                  size: 32,
                  color: PhishGuardColors.primary,
                ),
                const SizedBox(height: 8),
                Text(
                  'Select a message screenshot',
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: 3),
                Text(
                  'PNG, JPG, JPEG, or WebP Â· Max ${ScreenshotConstraints.maxSizeLabel}',
                  style: textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const ValueKey('pick_screenshot_button'),
                  onPressed: form.isPickingScreenshot ? null : onPickImage,
                  icon: form.isPickingScreenshot
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.upload_outlined, size: 18),
                  label: Text(
                    form.isPickingScreenshot
                        ? 'Opening selector...'
                        : 'Choose image',
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: PhishGuardColors.surfaceElevated,
              borderRadius: BorderRadius.circular(PhishGuardRadii.md),
              border: Border.all(color: PhishGuardColors.primaryBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(PhishGuardRadii.sm),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 210),
                    child: Image.memory(
                      screenshot.bytes,
                      key: const ValueKey('screenshot_preview_image'),
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => Container(
                        height: 100,
                        color: PhishGuardColors.surfaceSubtle,
                        alignment: Alignment.center,
                        child: Text(
                          'Image preview unavailable for this file payload.',
                          style: textTheme.bodySmall,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.image_outlined,
                      size: 16,
                      color: PhishGuardColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${screenshot.fileName} Â· ${screenshot.formattedSize}',
                        style: textTheme.bodySmall?.copyWith(
                          color: PhishGuardColors.navy,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton(
                      onPressed: onPickImage,
                      child: const Text('Replace'),
                    ),
                    IconButton(
                      key: const ValueKey('remove_screenshot_button'),
                      tooltip: 'Remove screenshot',
                      onPressed: onRemoveImage,
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      color: PhishGuardColors.error,
                    ),
                  ],
                ),
              ],
            ),
          ),

        if (form.screenshotError != null) ...[
          const SizedBox(height: 8),
          Container(
            key: const ValueKey('screenshot_error_banner'),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: PhishGuardColors.errorBg,
              borderRadius: BorderRadius.circular(PhishGuardRadii.sm),
              border: Border.all(color: PhishGuardColors.errorBorder),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 17,
                  color: PhishGuardColors.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    form.screenshotError!,
                    style: textTheme.bodySmall?.copyWith(
                      color: PhishGuardColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('screenshot_manual_text_field'),
          controller: manualTextController,
          onChanged: onManualTextChanged,
          minLines: 2,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'Manual text alternative (optional)',
            hintText: 'Type or paste text visible in the screenshot...',
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }
}

class _SuspiciousLinkInputView extends StatelessWidget {
  const _SuspiciousLinkInputView({
    super.key,
    required this.urlController,
    required this.urlError,
    required this.defangedPreview,
    required this.onChanged,
  });

  final TextEditingController urlController;
  final String? urlError;
  final String defangedPreview;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasValidPreview = defangedPreview.isNotEmpty && urlError == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('suspicious_url_field'),
          controller: urlController,
          onChanged: onChanged,
          keyboardType: TextInputType.url,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            labelText: 'Suspicious URL (never opened)',
            hintText: 'https://example.invalid/login',
            prefixIcon: const Icon(Icons.link_off_rounded, size: 20),
            errorText: urlError,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.lock_outline_rounded,
              size: 16,
              color: PhishGuardColors.textMuted,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Links are treated as plain text only. PhishGuard never opens, '
                'fetches, or makes suspicious URLs clickable.',
                style: textTheme.bodySmall,
              ),
            ),
          ],
        ),
        if (hasValidPreview) ...[
          const SizedBox(height: 12),
          Semantics(
            label: 'Defanged non-clickable URL preview',
            child: Container(
              key: const ValueKey('defanged_url_preview'),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: PhishGuardColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(PhishGuardRadii.sm),
                border: Border.all(color: PhishGuardColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SAFE NON-CLICKABLE PREVIEW',
                    style: textTheme.labelSmall?.copyWith(
                      color: PhishGuardColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Intentionally a plain non-interactive Text widget.
                  Text(
                    defangedPreview,
                    style: textTheme.bodyMedium?.copyWith(
                      color: PhishGuardColors.navy,
                      fontFamily: 'monospace',
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _VoiceInputView extends StatelessWidget {
  const _VoiceInputView({
    super.key,
    required this.transcriptController,
    required this.isTranscribing,
    required this.voiceError,
    required this.voiceStatusMessage,
    required this.onPickAudio,
    required this.onTranscriptChanged,
  });

  final TextEditingController transcriptController;
  final bool isTranscribing;
  final String? voiceError;
  final String? voiceStatusMessage;
  final VoidCallback onPickAudio;
  final ValueChanged<String> onTranscriptChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: PhishGuardColors.infoBg,
            borderRadius: BorderRadius.circular(PhishGuardRadii.md),
            border: Border.all(color: PhishGuardColors.infoBorder),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: PhishGuardColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: PhishGuardColors.infoBorder),
                ),
                child: const Icon(
                  Icons.mic_off_outlined,
                  size: 20,
                  color: PhishGuardColors.infoText,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gnani AI voice integration is not configured yet',
                      style: textTheme.titleSmall?.copyWith(
                        color: PhishGuardColors.infoText,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Live voice recording and multilingual transcription via '
                      'Gnani AI are planned for a later phase. Use the manual '
                      'transcript box below as an alternative.',
                      style: textTheme.bodySmall?.copyWith(
                        color: PhishGuardColors.infoText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.tonalIcon(
                          key: const ValueKey('voice_pick_audio_button'),
                          onPressed: isTranscribing ? null : onPickAudio,
                          icon: isTranscribing
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.audio_file_outlined, size: 17),
                          label: Text(
                            isTranscribing
                                ? 'Transcribing...'
                                : 'Choose audio file',
                          ),
                        ),
                        OutlinedButton.icon(
                          key: const ValueKey(
                            'voice_record_placeholder_button',
                          ),
                          onPressed: null,
                          icon: const Icon(Icons.mic_none_rounded, size: 17),
                          label: const Text('Record live (pending)'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (isTranscribing) ...[
          const SizedBox(height: 10),
          Container(
            key: const ValueKey('voice_transcribing_banner'),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: PhishGuardColors.primarySoft,
              borderRadius: BorderRadius.circular(PhishGuardRadii.sm),
              border: Border.all(color: PhishGuardColors.primaryBorder),
            ),
            child: Row(
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    voiceStatusMessage ?? 'Transcribing audio via Serverpod...',
                    style: textTheme.bodySmall?.copyWith(
                      color: PhishGuardColors.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ] else if (voiceStatusMessage != null) ...[
          const SizedBox(height: 10),
          Container(
            key: const ValueKey('voice_status_banner'),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: PhishGuardColors.successBg,
              borderRadius: BorderRadius.circular(PhishGuardRadii.sm),
              border: Border.all(color: PhishGuardColors.successBorder),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  size: 16,
                  color: PhishGuardColors.success,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    voiceStatusMessage!,
                    style: textTheme.bodySmall?.copyWith(
                      color: PhishGuardColors.success,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (voiceError != null) ...[
          const SizedBox(height: 10),
          Container(
            key: const ValueKey('voice_error_banner'),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: PhishGuardColors.errorBg,
              borderRadius: BorderRadius.circular(PhishGuardRadii.sm),
              border: Border.all(color: PhishGuardColors.errorBorder),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 16,
                  color: PhishGuardColors.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    voiceError!,
                    style: textTheme.bodySmall?.copyWith(
                      color: PhishGuardColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('voice_manual_transcript_field'),
          controller: transcriptController,
          onChanged: onTranscriptChanged,
          minLines: 3,
          maxLines: 7,
          maxLength: 5000,
          decoration: const InputDecoration(
            labelText: 'Manual transcript alternative',
            hintText:
                'Type or paste what the caller or voice note said (do not enter OTPs)...',
            alignLabelWithHint: true,
            counterText: '',
          ),
        ),
      ],
    );
  }
}
