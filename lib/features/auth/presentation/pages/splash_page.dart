import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/widgets/tamil_nadu_gov_emblem.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../bloc/auth_bloc.dart';

/// Official Tamil Nadu Government Splash Screen
/// directly inspired by the official Tamil Nadu inspection mobile application.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _scaleAnimation = Tween<double>(
      begin: 0.88,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _controller.forward();

    // Trigger Config fetch on every splash screen so master configurations stay up to date in Hive DB
    context.read<ConfigBloc>().add(RefetchConfigRequested());

    // Check auth status after splash delay, seamlessly supporting offline mode
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) {
        context.read<AuthBloc>().add(AuthCheckStatusRequested());
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageBloc>().state.strings;
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Authenticated) {
          Navigator.pushReplacementNamed(context, '/dashboard');
        } else if (state is Unauthenticated || state is AuthError) {
          Navigator.pushReplacementNamed(context, '/login');
        }
      },
      child: Scaffold(
        backgroundColor: isDark
            ? AppColors.darkBackground
            : const Color(0xFFEDF7F6), // Official soft mint surface tint
        body: Stack(
          children: [
            // Top Government Gradient Ambient
            Positioned(
              top: -80,
              left: -40,
              right: -40,
              child: Container(
                height: 280,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.topCenter,
                    radius: 1.1,
                    colors: [
                      AppColors.primary.withValues(alpha: 0.25),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // Center Content: Official State Seal, App Name & Department
            Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Official Kuppaiyilla Kovai Logo & State Emblem
                        Container(
                          width: 120,
                          height: 120,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.08)
                                : Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/kuppaiilla_kovai.png',
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) =>
                                  const TamilNaduGovEmblem(size: 104),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Official Inspection Title
                        Text(
                          isTamil
                              ? 'குப்பையில்லா - கோவை'
                              : 'Kuppaiyilla Kovai',
                          style: TextStyle(
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF0E526E), // Deep Navy
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),

                        // Subtitle: Rural Development & PR Department
                        Text(
                          strings.corporationName,
                          style: TextStyle(
                            color: isDark
                                ? Colors.white70
                                : const Color(0xFF0074D0), // Sky Blue
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),

                        // Government of Tamil Nadu
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            isTamil
                                ? 'தமிழ்நாடு அரசு • கள ஆய்வு போர்ட்டல்'
                                : 'Government of Tamil Nadu • Field Inspection Portal',
                            style: TextStyle(
                              color: isDark
                                  ? AppColors.primaryLight
                                  : AppColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        const SizedBox(height: 36),

                        // Loading Indicator in primary Sky Blue
                        SizedBox(
                          width: 26,
                          height: 26,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Bottom Wave and Illustration (Matching Image 4)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildBottomGovernmentWave(isDark),
            ),

            // Footer Credits
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: Text(
                AppConstants.developerCredit,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark
                      ? Colors.white38
                      : const Color(0xFF64748B),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomGovernmentWave(bool isDark) {
    return Container(
      height: 120,
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.elliptical(260, 48)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.domain_verification_rounded,
              color: AppColors.primary,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              'Rural Development & Panchayat Raj Monitoring',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white60 : const Color(0xFF475569),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
