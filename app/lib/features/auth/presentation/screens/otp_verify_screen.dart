import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/auth/data/auth_notifier.dart';
import 'package:rivala/features/auth/presentation/widgets/rivala_logo.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';

class OtpVerifyScreen extends ConsumerStatefulWidget {
  const OtpVerifyScreen({
    super.key,
    this.email,
  });

  final String? email;

  @override
  ConsumerState<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends ConsumerState<OtpVerifyScreen> {
  static const int _otpLength = 6;
  static const int _resendCooldownSeconds = 45;

  final List<TextEditingController> _controllers = List.generate(
    _otpLength,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(
    _otpLength,
    (_) => FocusNode(),
  );

  Timer? _resendTimer;
  int _resendCountdown = _resendCooldownSeconds;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  String get _fullCode =>
      _controllers.map((controller) => controller.text).join();

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() {
      _resendCountdown = _resendCooldownSeconds;
    });
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendCountdown <= 1) {
        timer.cancel();
        setState(() {
          _resendCountdown = 0;
        });
        return;
      }
      setState(() {
        _resendCountdown -= 1;
      });
    });
  }

  void _onDigitChanged(int index, String value) {
    if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
      return;
    }

    if (value.length == 1 && index < _otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    }

    if (_fullCode.length == _otpLength) {
      _submit();
    }
  }

  Future<void> _handleResend(String email) async {
    if (_resendCountdown > 0 || email.isEmpty) {
      return;
    }

    unawaited(HapticFeedback.mediumImpact());
    await ref.read(authNotifierProvider.notifier).sendOtp(email);
    if (!mounted) {
      return;
    }
    for (final controller in _controllers) {
      controller.clear();
    }
    _focusNodes.first.requestFocus();
    _startResendTimer();
  }

  void _submit() {
    final code = _fullCode;
    if (code.length != _otpLength) {
      return;
    }
    HapticFeedback.mediumImpact();
    ref.read(authNotifierProvider.notifier).verifyOtp(code);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState.step == AuthStep.verifying;
    final email = authState.email ?? widget.email ?? '';
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return ArenaScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.foreground,
          ),
          onPressed: () {
            ref.read(authNotifierProvider.notifier).backToEmail();
            context.pop();
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + keyboardInset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              const _OtpHero(),
              const SizedBox(height: 24),
              ArenaCard(
                padding: const EdgeInsets.all(24),
                borderColor: AppColors.primary.withValues(alpha: 0.18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'auth.otp_title'.tr(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'SpaceGrotesk',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'auth.otp_subtitle'.tr(namedArgs: {'email': email}),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 14,
                        fontFamily: 'Inter',
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const _TrustStrip(),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(_otpLength, (index) {
                        return _DigitField(
                          controller: _controllers[index],
                          focusNode: _focusNodes[index],
                          onChanged: (value) => _onDigitChanged(index, value),
                          isFirstField: index == 0,
                          isError: authState.step == AuthStep.error,
                        );
                      }),
                    ),
                    if (authState.error != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.loss.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.loss.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          authState.error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.loss,
                            fontSize: 13,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.background,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.background,
                                ),
                              )
                            : Text(
                                'auth.verify_otp'.tr(),
                                style: const TextStyle(
                                  fontFamily: 'SpaceGrotesk',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  letterSpacing: 0.8,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextButton(
                      onPressed: _resendCountdown == 0
                          ? () => _handleResend(email)
                          : null,
                      child: Text(
                        _resendCountdown == 0
                            ? 'auth.resend_otp'.tr()
                            : '${'auth.resend_otp'.tr()} (${_resendCountdown}s)',
                        style: TextStyle(
                          color: _resendCountdown == 0
                              ? AppColors.accent
                              : AppColors.mutedForeground,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OtpHero extends StatelessWidget {
  const _OtpHero();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.22),
                blurRadius: 36,
                spreadRadius: -4,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: const RivalaLogo(
            size: 38,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'auth.tagline'.tr(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.foreground,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: 'SpaceGrotesk',
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}

class _TrustStrip extends StatelessWidget {
  const _TrustStrip();

  @override
  Widget build(BuildContext context) {
    final items = <_TrustItemData>[
      const _TrustItemData(
        icon: Icons.shield_outlined,
        label: 'OTP',
      ),
      const _TrustItemData(
        icon: Icons.flash_on_rounded,
        label: '6 DIGITS',
      ),
      const _TrustItemData(
        icon: Icons.verified_user_outlined,
        label: '18+',
      ),
    ];

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.14),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(item.icon, size: 13, color: AppColors.primary),
              const SizedBox(width: 5),
              Text(
                item.label,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'JetBrainsMono',
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _TrustItemData {
  const _TrustItemData({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;
}

class _DigitField extends StatelessWidget {
  const _DigitField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    this.isFirstField = false,
    this.isError = false,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final void Function(String) onChanged;
  final bool isFirstField;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 46,
      height: 60,
      child: AnimatedBuilder(
        animation: focusNode,
        builder: (context, _) {
          final hasFocus = focusNode.hasFocus;
          final borderColor = isError
              ? AppColors.loss
              : hasFocus
                  ? AppColors.primary
                  : AppColors.surfaceHover;

          return TextField(
            controller: controller,
            focusNode: focusNode,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            autofillHints:
                isFirstField ? const [AutofillHints.oneTimeCode] : null,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(1),
            ],
            style: const TextStyle(
              color: AppColors.foreground,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              fontFamily: 'JetBrainsMono',
            ),
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: hasFocus
                  ? AppColors.surface2
                  : AppColors.surface3.withValues(alpha: 0.94),
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: borderColor.withValues(alpha: hasFocus ? 1 : 0.65),
                  width: hasFocus ? 1.8 : 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: borderColor,
                  width: 2,
                ),
              ),
            ),
            onChanged: onChanged,
          );
        },
      ),
    );
  }
}
