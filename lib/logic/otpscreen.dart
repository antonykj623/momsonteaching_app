import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EmailOtpScreen extends StatefulWidget {
  final String email;
  final int otpLength;
  final int resendSeconds;

  /// Return `true` if OTP verification succeeded, `false` otherwise.
  /// If omitted, falls back to basic 4-6 digit format check.
  final Future<bool> Function(String otp)? onVerifyOtp;

  /// Optional callback to trigger a new OTP email.
  final Future<void> Function()? onResendOtp;

  const EmailOtpScreen({
    super.key,
    required this.email,
    this.otpLength = 6,
    this.resendSeconds = 60,
    this.onVerifyOtp,
    this.onResendOtp,
  }) : assert(otpLength >= 4 && otpLength <= 8);

  @override
  State<EmailOtpScreen> createState() => _EmailOtpScreenState();
}

class _EmailOtpScreenState extends State<EmailOtpScreen> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  Timer? _resendTimer;
  int _remainingSeconds = 0;
  bool _isVerifying = false;
  bool _isResending = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      widget.otpLength,
          (_) => TextEditingController(),
    );
    _focusNodes = List.generate(
      widget.otpLength,
          (_) => FocusNode(),
    );
    _startResendTimer();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNodes.first.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _remainingSeconds = widget.resendSeconds);

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() => _remainingSeconds = 0);
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  String get _otpValue => _controllers.map((c) => c.text.trim()).join();

  void _clearOtp() {
    for (final c in _controllers) {
      c.clear();
    }
    _focusNodes.first.requestFocus();
  }

  void _handleChanged(int index, String value) {
    if (_errorMessage != null) {
      setState(() => _errorMessage = null);
    }

    // Handle paste of full OTP into a single box
    if (value.length > 1) {
      final String digitsOnly = value.replaceAll(RegExp(r'\D'), '');
      if (digitsOnly.isNotEmpty) {
        for (int i = 0; i < widget.otpLength; i++) {
          _controllers[i].text = i < digitsOnly.length ? digitsOnly[i] : '';
        }
        final int targetIndex = digitsOnly.length < widget.otpLength
            ? digitsOnly.length
            : widget.otpLength - 1;
        _focusNodes[targetIndex].requestFocus();
        setState(() {});
        if (digitsOnly.length >= widget.otpLength) {
          _verifyOtp();
        }
      }
      return;
    }

    if (value.isNotEmpty && index < widget.otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    setState(() {});

    if (_otpValue.length == widget.otpLength && !_isVerifying) {
      _verifyOtp();
    }
  }

  Future<void> _verifyOtp() async {
    final String otp = _otpValue;
    if (otp.length != widget.otpLength) {
      setState(() {
        _errorMessage = 'Please enter all ${widget.otpLength} digits.';
      });
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    try {
      bool isValid;
      if (widget.onVerifyOtp != null) {
        isValid = await widget.onVerifyOtp!(otp);
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 300));
        isValid = RegExp(r'^\d{4,8}$').hasMatch(otp);
      }

      if (!mounted) return;

      if (isValid) {
        Navigator.of(context).pop(true);
      } else {
        setState(() {
          _isVerifying = false;
          _errorMessage = 'Invalid or expired OTP. Please try again.';
        });
      }
    } catch (e) {
      debugPrint('EmailOtpScreen verify error: $e');
      if (!mounted) return;
      setState(() {
        _isVerifying = false;
        _errorMessage = 'Could not verify OTP. Please try again.';
      });
    }
  }

  Future<void> _resendOtp() async {
    if (_remainingSeconds > 0 || _isResending) return;

    setState(() {
      _isResending = true;
      _errorMessage = null;
    });

    try {
      if (widget.onResendOtp != null) {
        await widget.onResendOtp!();
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }

      if (!mounted) return;
      _clearOtp();
      _startResendTimer();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('A new OTP was sent to ${widget.email}.')),
      );
    } catch (e) {
      debugPrint('EmailOtpScreen resend error: $e');
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to resend OTP. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isResending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Email OTP'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              CircleAvatar(
                radius: 34,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(
                  Icons.mark_email_read_outlined,
                  size: 34,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Enter Verification Code',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'We sent a ${widget.otpLength}-digit OTP to\n${widget.email}',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(widget.otpLength, (index) {
                  return SizedBox(
                    width: 46,
                    child: KeyboardListener(
                      focusNode: FocusNode(skipTraversal: true),
                      onKeyEvent: (event) {
                        if (event is KeyDownEvent &&
                            event.logicalKey == LogicalKeyboardKey.backspace &&
                            _controllers[index].text.isEmpty &&
                            index > 0) {
                          _focusNodes[index - 1].requestFocus();
                        }
                      },
                      child: TextField(
                        controller: _controllers[index],
                        focusNode: _focusNodes[index],
                        enabled: !_isVerifying,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        maxLength: widget.otpLength,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          counterText: '',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onChanged: (value) => _handleChanged(index, value),
                      ),
                    ),
                  );
                }),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontSize: 13,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _isVerifying ? null : _verifyOtp,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _isVerifying
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text('Verify OTP'),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Didn't receive the code? ",
                    style: theme.textTheme.bodyMedium,
                  ),
                  TextButton(
                    onPressed:
                    (_remainingSeconds > 0 || _isResending || _isVerifying)
                        ? null
                        : _resendOtp,
                    child: _isResending
                        ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : Text(
                      _remainingSeconds > 0
                          ? 'Resend in ${_remainingSeconds}s'
                          : 'Resend OTP',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}