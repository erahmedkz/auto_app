import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../shared/widgets/premium_button.dart';
import '../../../../shared/widgets/premium_text_field.dart';
import '../../../../shared/widgets/glass_card.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signInWithEmail() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      try {
        // Используем authStateProvider для правильного обновления состояния
        await ref.read(authStateProvider.notifier).signInWithEmail(
          _emailController.text.trim(),
          _passwordController.text,
        );
        
        // Router автоматически перенаправит на home благодаря redirect
        // Но для надёжности делаем явный переход
        if (!mounted) return;
        
        // Проверяем успешность входа
        final authState = ref.read(authStateProvider);
        if (authState.hasValue && authState.value != null) {
          context.go(AppRoutes.home);
        } else if (authState.hasError) {
          _showErrorSnackBar(authState.error.toString());
        }
      } catch (e) {
        if (!mounted) return;
        _showErrorSnackBar(e.toString().replaceAll('Exception: ', ''));
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    // Show friendly message - Google Sign In not yet configured
    _showErrorSnackBar('Вход через Google скоро будет доступен. Используйте Email.');
  }

  Future<void> _signInWithApple() async {
    // Apple Sign In недоступен на веб и Android
    final isIOS = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    if (!isIOS) {
      _showErrorSnackBar('Apple Sign In доступен только на iOS');
      return;
    }
    
    setState(() => _isLoading = true);
    
    try {
      await ref.read(authControllerProvider.notifier).signInWithApple();
      
      if (!mounted) return;
      context.go(AppRoutes.home);
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackBar(e.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      backgroundColor: AppColors.deepBlack,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.deepBlack,
              AppColors.deepBlackLight,
              AppColors.charcoal,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo and Title - Premium Design
                  Center(
                    child: Column(
                      children: [
                        // Animated Logo with Glow
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.electricGradient,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.electricBlue.withValues(alpha: 0.5),
                                blurRadius: 40,
                                spreadRadius: 10,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.directions_car_rounded,
                            size: 70,
                            color: AppColors.deepBlack,
                          ),
                        ),
                        const SizedBox(height: 32),
                        
                        // App Name with Gradient
                        ShaderMask(
                          shaderCallback: (bounds) => AppColors.electricGradient
                              .createShader(bounds),
                          child: Text(
                            l10n.appName,
                            style: GoogleFonts.inter(
                              fontSize: 40,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        
                        // Subtitle
                        Text(
                          'Войдите в свой аккаунт',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            color: AppColors.textSecondaryDark,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 60),
                
                  // Email Field - Premium Design
                  GlassCard(
                    padding: EdgeInsets.zero,
                    margin: EdgeInsets.zero,
                    child: PremiumTextField(
                      controller: _emailController,
                      label: l10n.email,
                      hint: 'example@email.com',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      showBorder: false,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Введите email';
                        }
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                            .hasMatch(value)) {
                          return 'Введите корректный email';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Password Field - Premium Design
                  GlassCard(
                    padding: EdgeInsets.zero,
                    margin: EdgeInsets.zero,
                    child: PremiumTextField(
                      controller: _passwordController,
                      label: l10n.password,
                      hint: '••••••••',
                      prefixIcon: Icons.lock_outline,
                      suffixIcon: _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      onSuffixTap: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                      obscureText: _obscurePassword,
                      showBorder: false,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Введите пароль';
                        }
                        if (value.length < 6) {
                          return 'Пароль должен быть не менее 6 символов';
                        }
                        return null;
                      },
                    ),
                  ),
                const SizedBox(height: 12),
                
                  // Forgot Password
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => context.push(AppRoutes.forgotPassword),
                      child: Text(
                        l10n.translate('forgot_password'),
                        style: GoogleFonts.inter(
                          color: AppColors.electricBlue,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Sign In Button - Premium Design
                  PremiumButton(
                    text: l10n.login.toUpperCase(),
                    onPressed: _isLoading ? null : _signInWithEmail,
                    isLoading: _isLoading,
                    isExpanded: true,
                    height: 60,
                  ),
                const SizedBox(height: 32),
                
                  // Or divider
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 1,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                AppColors.borderDark,
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          l10n.translate('or_continue_with'),
                          style: GoogleFonts.inter(
                            color: AppColors.textSecondaryDark,
                            fontSize: 14,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          height: 1,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.borderDark,
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 24),
                
                  // Social Login Buttons - Premium Design
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Google Sign In
                      _PremiumSocialButton(
                        onPressed: _isLoading ? null : _signInWithGoogle,
                        icon: FontAwesomeIcons.google,
                        color: AppColors.electricBlue,
                      ),
                      const SizedBox(width: 20),
                      
                      // Apple Sign In (iOS only)
                      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS)
                        _PremiumSocialButton(
                          onPressed: _isLoading ? null : _signInWithApple,
                          icon: FontAwesomeIcons.apple,
                          color: AppColors.textPrimaryDark,
                        ),
                    ],
                  ),
                const SizedBox(height: 32),
                
                  // Sign Up Link - Premium Design
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.translate('dont_have_account'),
                        style: GoogleFonts.inter(
                          color: AppColors.textSecondaryDark,
                          fontSize: 15,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.push(AppRoutes.register),
                        child: ShaderMask(
                          shaderCallback: (bounds) => AppColors.electricGradient
                              .createShader(bounds),
                          child: Text(
                            l10n.register,
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              letterSpacing: 0.5,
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
        ),
      ),
    );
  }
}

// Premium Social Login Button
class _PremiumSocialButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final IconData icon;
  final Color color;

  const _PremiumSocialButton({
    required this.onPressed,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlowCard(
      glowColor: color,
      padding: EdgeInsets.zero,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 70,
          height: 70,
          alignment: Alignment.center,
          child: FaIcon(
            icon,
            size: 28,
            color: color,
          ),
        ),
      ),
    );
  }
}
