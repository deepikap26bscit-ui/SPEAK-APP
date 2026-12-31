import 'package:material_ui/material_ui.dart';

import '../providers/speakora_store.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_chrome.dart';
import '../widgets/speakora_logo.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _acceptedLocalTerms = true;
  bool _showTermsError = false;
  bool _submitting = false;
  String? _registerError;

  static final RegExp _emailRegex = RegExp(
    r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
  );
  static final RegExp _nameRegex = RegExp(r"^[a-zA-Z\s'.-]+$");
  static final RegExp _hasLetter = RegExp(r'[a-zA-Z]');
  static final RegExp _hasNumber = RegExp(r'\d');
  static final RegExp _hasSpecial = RegExp(r'[^a-zA-Z0-9]');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) return 'Please enter your full name.';
    if (trimmed.length < 2) return 'Name must be at least 2 characters.';
    if (!_nameRegex.hasMatch(trimmed)) {
      return 'Use letters and spaces only in your name.';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) return 'Please enter your email address.';
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address (e.g., name@example.com).';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) return 'Please create a password.';
    if (raw.length < 8) {
      return 'Password must be at least 8 characters.';
    }
    if (!_hasLetter.hasMatch(raw)) {
      return 'Include at least one letter.';
    }
    if (!_hasNumber.hasMatch(raw)) {
      return 'Include at least one number.';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) return 'Please confirm your password.';
    if (raw != _passwordCtrl.text) {
      return 'Passwords do not match.';
    }
    return null;
  }

  int _passwordStrengthScore(String password) {
    var score = 0;
    if (password.length >= 8) score++;
    if (_hasLetter.hasMatch(password) && _hasNumber.hasMatch(password)) score++;
    if (password.contains(RegExp(r'[A-Z]')) &&
        password.contains(RegExp(r'[a-z]'))) {
      score++;
    }
    if (_hasSpecial.hasMatch(password) || password.length >= 12) score++;
    return score;
  }

  String _strengthLabel(int score) {
    return switch (score) {
      0 || 1 => 'Weak',
      2 => 'Fair',
      3 => 'Good',
      _ => 'Strong',
    };
  }

  Color _strengthColor(int score) {
    return switch (score) {
      0 || 1 => AppColors.coral,
      2 => AppColors.amber,
      3 => AppColors.sky,
      _ => AppColors.teal,
    };
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _registerError = null;
      _showTermsError = !_acceptedLocalTerms;
    });

    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid || !_acceptedLocalTerms) {
      return;
    }

    setState(() => _submitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (!mounted) return;

    final store = SpeakoraScope.of(context);
    final result = store.registerAccount(
      name: _nameCtrl.text,
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
      rememberMe: true,
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (!result.success) {
      setState(() => _registerError = result.errorMessage);
      return;
    }

    // Pop back to root so AnimatedSwitcher reveals the signed-in shell cleanly.
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final store = SpeakoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 840;

            if (isWide) {
              return Row(
                children: [
                  Expanded(
                    flex: 11,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: AuthShowcasePanel(
                        isDark: isDark,
                        headline: 'Create your SPEAKORA learning profile.',
                        description:
                            'Organize custom pronunciation cards, save tricky minimal pairs, track streaks, and build clear speaking confidence at your own pace.',
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 10,
                    child: Stack(
                      children: [
                        Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 28,
                            ),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 460),
                              child: _buildFormCard(context),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 16,
                          left: 20,
                          child: Tooltip(
                            message: 'Back to Login',
                            child: IconButton.filledTonal(
                              onPressed: () => Navigator.of(context).pop(),
                              style: IconButton.styleFrom(
                                backgroundColor: colors.surface,
                                foregroundColor: colors.onSurface,
                                side: BorderSide(color: colors.outlineVariant),
                              ),
                              icon: const Icon(
                                Icons.arrow_back_rounded,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 16,
                          right: 20,
                          child: AuthThemeToggleButton(
                            themeMode: store.themeMode,
                            onPressed: store.cycleThemeMode,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Tooltip(
                            message: 'Back to Login',
                            child: IconButton.filledTonal(
                              onPressed: () => Navigator.of(context).pop(),
                              style: IconButton.styleFrom(
                                backgroundColor: colors.surface,
                                foregroundColor: colors.onSurface,
                                side: BorderSide(color: colors.outlineVariant),
                              ),
                              icon: const Icon(
                                Icons.arrow_back_rounded,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: SpeakoraLogo(size: 34),
                            ),
                          ),
                          AuthThemeToggleButton(
                            themeMode: store.themeMode,
                            onPressed: store.cycleThemeMode,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      AuthCompactBanner(
                        isDark: isDark,
                        subtitle:
                            'Join SPEAKORA and track your pronunciation growth offline.',
                      ),
                      const SizedBox(height: 16),
                      _buildFormCard(context),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFormCard(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final password = _passwordCtrl.text;
    final confirm = _confirmCtrl.text;
    final hasLen = password.length >= 8;
    final hasLetter = _hasLetter.hasMatch(password);
    final hasNum = _hasNumber.hasMatch(password);
    final matches = confirm.isNotEmpty && confirm == password;
    final score = _passwordStrengthScore(password);
    final strengthColor = _strengthColor(score);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      Icons.person_add_alt_1_rounded,
                      size: 20,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Create Account',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontSize: 22,
                              ),
                        ),
                        Text(
                          'Set up your personal learning profile.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Full Name
              TextFormField(
                controller: _nameCtrl,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                autofillHints: const <String>[AutofillHints.name],
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  hintText: 'e.g., Deepika Priya',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: _validateName,
              ),
              const SizedBox(height: 14),

              // Email Address
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                autofillHints: const <String>[AutofillHints.email],
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  hintText: 'you@example.com',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
                validator: _validateEmail,
              ),
              const SizedBox(height: 14),

              // Password
              TextFormField(
                controller: _passwordCtrl,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.next,
                autofillHints: const <String>[AutofillHints.newPassword],
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Password',
                  hintText: 'Min. 8 chars with letter & number',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    tooltip:
                        _obscurePassword ? 'Show password' : 'Hide password',
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: _validatePassword,
              ),

              if (password.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    ...List<Widget>.generate(4, (index) {
                      final active = index < score;
                      return Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 5,
                          margin: EdgeInsets.only(right: index == 3 ? 0 : 5),
                          decoration: BoxDecoration(
                            color: active
                                ? strengthColor
                                : colors.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(width: 10),
                    Text(
                      _strengthLabel(score),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: strengthColor,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 14),

              // Confirm Password
              TextFormField(
                controller: _confirmCtrl,
                obscureText: _obscureConfirm,
                textInputAction: TextInputAction.done,
                autofillHints: const <String>[AutofillHints.newPassword],
                onChanged: (_) => setState(() {}),
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  hintText: 'Re-enter your password',
                  prefixIcon: const Icon(Icons.verified_user_outlined),
                  suffixIcon: IconButton(
                    tooltip:
                        _obscureConfirm ? 'Show password' : 'Hide password',
                    onPressed: () {
                      setState(() => _obscureConfirm = !_obscureConfirm);
                    },
                    icon: Icon(
                      _obscureConfirm
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: _validateConfirmPassword,
              ),
              const SizedBox(height: 12),

              // Live password checklist
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest.withValues(
                    alpha: isDark ? 0.5 : 0.72,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    _RulePill(label: '8+ chars', met: hasLen),
                    _RulePill(label: 'Letter', met: hasLetter),
                    _RulePill(label: 'Number', met: hasNum),
                    _RulePill(label: 'Matches', met: matches),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Agreement checkbox
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 30,
                    width: 28,
                    child: Checkbox(
                      value: _acceptedLocalTerms,
                      onChanged: (value) {
                        setState(() {
                          _acceptedLocalTerms = value ?? false;
                          if (_acceptedLocalTerms) _showTermsError = false;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _acceptedLocalTerms = !_acceptedLocalTerms;
                          if (_acceptedLocalTerms) _showTermsError = false;
                        });
                      },
                      child: Text(
                        'I understand my account is saved locally on this device.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_showTermsError)
                Padding(
                  padding: const EdgeInsets.only(left: 4, top: 4),
                  child: Text(
                    'Please confirm local account storage to continue.',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.error,
                    ),
                  ),
                ),

              if (_registerError != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.errorContainer.withValues(
                      alpha: isDark ? 0.55 : 0.8,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 18,
                        color: colors.onErrorContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _registerError!,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: colors.onErrorContainer,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 18),
              FilledButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.3,
                          color: Colors.white,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.how_to_reg_rounded, size: 19),
                          SizedBox(width: 8),
                          Text('Register'),
                        ],
                      ),
              ),
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Already have an account?',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Login'),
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

class _RulePill extends StatelessWidget {
  const _RulePill({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = met
        ? (isDark ? const Color(0xFF3CCAB6) : AppColors.teal)
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          met
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          size: 14,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: met ? FontWeight.w800 : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
