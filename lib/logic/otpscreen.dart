import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class SmtpOtpConfig {
  final String host;
  final int port;
  final String username;
  final String password;
  final String fromEmail;
  final String fromName;

  const SmtpOtpConfig({
    required this.host,
    required this.port,
    required this.username,
    required this.password,
    required this.fromEmail,
    this.fromName = 'MOT Verification',
  });
}

class EmailOtpScreen extends StatefulWidget {
  final String email;
  final int otpLength;
  final int resendSeconds;
  final Duration otpExpiry;

  /// If provided, sends OTP via `mailer` SMTP on open and on resend.
  final SmtpOtpConfig? smtpConfig;

  /// Automatically dispatches the initial OTP when the screen opens.
  final bool sendOnOpen;

  /// Return `true` if OTP verification succeeded, `false` otherwise.
  /// If omitted, verifies against the OTP sent by `smtpConfig` (or digit check).
  final Future<bool> Function(String otp)? onVerifyOtp;

  /// Optional override for resending OTP (e.g., calling Laravel `PhpMailerService`).
  final Future<void> Function()? onResendOtp;

  const EmailOtpScreen({
    super.key,
    required this.email,
    this.otpLength = 6,
    this.resendSeconds = 60,
    this.otpExpiry = const Duration(minutes: 5),
    this.smtpConfig,
    this.sendOnOpen = true,
    this.onVerifyOtp,
    this.onResendOtp,
  }) : assert(otpLength >= 4 && otpLength <= 8);

  @override
  State<EmailOtpScreen> createState() => _EmailOtpScreenState();
}

class _EmailOtpScreenState extends State<EmailOtpScreen> {
  static const Color _navy = Color(0xFF141E46);

  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  late final List<FocusNode> _keyListenerNodes;

  Timer? _resendTimer;
  int _remainingSeconds = 0;
  bool _isVerifying = false;
  bool _isResending = false;
  String? _errorMessage;

  String? _activeOtp;
  DateTime? _otpExpiresAt;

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
    _keyListenerNodes = List.generate(
      widget.otpLength,
          (_) => FocusNode(skipTraversal: true),
    );
    _startResendTimer();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focusNodes.first.requestFocus();
      if (widget.smtpConfig != null && widget.sendOnOpen) {
        _sendOtpViaMailer(showSnackbar: false);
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
    for (final k in _keyListenerNodes) {
      k.dispose();
    }
    super.dispose();
  }

  String _generateOtp() {
    final rng = Random.secure();
    final buffer = StringBuffer();
    for (int i = 0; i < widget.otpLength; i++) {
      buffer.write(rng.nextInt(10));
    }
    return buffer.toString();
  }

  Future<bool> _dispatchMailerOtp(String otp) async {
    final cfg = widget.smtpConfig;
    if (cfg == null) return false;

    final int expiryMinutes =
    (widget.otpExpiry.inMinutes <= 0) ? 5 : widget.otpExpiry.inMinutes;

    final smtpServer = SmtpServer(
      cfg.host,
      port: cfg.port,
      username: cfg.username,
      password: cfg.password,
      ssl: cfg.port == 465,
    );

    final message = Message()
      ..from = Address(cfg.fromEmail, cfg.fromName)
      ..recipients.add(widget.email.trim())
      ..subject = 'Your MOT Verification Code'
      ..text = 'Your OTP is $otp. It expires in $expiryMinutes minutes.'
      ..html = '''
        <p>Your verification code is:</p>
        <h2 style="letter-spacing: 4px;">$otp</h2>
        <p>This code expires in $expiryMinutes minutes.</p>
      ''';

    try {
      await send(message, smtpServer);
      return true;
    } on MailerException catch (e) {
      debugPrint('Mailer OTP error: $e');
      return false;
    }
  }

  Future<void> _sendOtpViaMailer({required bool showSnackbar}) async {
    if (_isResending) return;

    setState(() {
      _isResending = true;
      _errorMessage = null;
    });

    try {
      if (widget.onResendOtp != null) {
        await widget.onResendOtp!();
      } else if (widget.smtpConfig != null) {
        final String otp = _generateOtp();
        final bool sent = await _dispatchMailerOtp(otp);
        if (!mounted) return;
        if (!sent) {
          setState(() {
            _errorMessage = 'Failed to send OTP email. Check SMTP settings.';
          });
          return;
        }
        _activeOtp = otp;
        _otpExpiresAt = DateTime.now().add(widget.otpExpiry);
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }

      if (!mounted) return;
      _clearOtp(focusFirst: false);
      _startResendTimer();
      if (showSnackbar) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('A new OTP was sent to ${widget.email}.')),
        );
      }
    } catch (e) {
      debugPrint('EmailOtpScreen send error: $e');
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to send OTP. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isResending = false);
      }
    }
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

  void _clearOtp({bool focusFirst = true}) {
    for (final c in _controllers) {
      c.clear();
    }
    setState(() {});
    if (focusFirst && mounted) {
      _focusNodes.first.requestFocus();
    }
  }

  void _handleChanged(int index, String value) {
    if (_errorMessage != null) {
      setState(() => _errorMessage = null);
    }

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
        if (digitsOnly.length >= widget.otpLength && !_isVerifying) {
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
    if (_isVerifying) return;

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
      } else if (_activeOtp != null && _otpExpiresAt != null) {
        isValid =
            DateTime.now().isBefore(_otpExpiresAt!) && otp == _activeOtp;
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
        _clearOtp(focusFirst: true);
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
    if (_remainingSeconds > 0 || _isResending || _isVerifying) return;
    await _sendOtpViaMailer(showSnackbar: true);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        title: const Text(
          'Verify Email OTP',
          style: TextStyle(color: Colors.white),
        ),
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
                  color: _navy,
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
              LayoutBuilder(
                builder: (context, constraints) {
                  const double gap = 8;
                  final double boxWidth =
                  ((constraints.maxWidth - gap * (widget.otpLength - 1)) /
                      widget.otpLength)
                      .clamp(38.0, 54.0);

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(widget.otpLength, (index) {
                      return Padding(
                        padding: EdgeInsets.only(
                          right: index < widget.otpLength - 1 ? gap : 0,
                        ),
                        child: SizedBox(
                          width: boxWidth,
                          child: KeyboardListener(
                            focusNode: _keyListenerNodes[index],
                            onKeyEvent: (event) {
                              if (event is KeyDownEvent &&
                                  event.logicalKey ==
                                      LogicalKeyboardKey.backspace &&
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
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onChanged: (value) => _handleChanged(index, value),
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                },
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
                  backgroundColor: _navy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _isVerifying
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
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