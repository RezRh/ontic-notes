import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';
import '../widgets/glass_button.dart';

/// Onboarding Screen for Pinotes
/// Pure black background with hero image and collaboration messaging.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _currentPage = 2; // 0, 1, 2 (showing 3rd dot active)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.pureBlack,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // ============================================
              // BRAND NAME "Ontic Notes"
              // ============================================
              Text('Ontic Notes', style: AppTheme.brandStyle(size: 20)),

              const SizedBox(height: 24),

              // ============================================
              // HERO IMAGE
              // ============================================
              Container(
                height: 240,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                  color: AppTheme.darkSurface,
                  image: const DecorationImage(
                    image: NetworkImage(
                      'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=800',
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Stack(
                  children: [
                    // Gradient overlay
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          AppTheme.radiusLarge,
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            AppTheme.pureBlack.withOpacity(0.6),
                          ],
                        ),
                      ),
                    ),
                    // Pin icon overlay
                    Positioned(
                      bottom: 16,
                      right: 16,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: AppTheme.liquidGlassDecoration(radius: 12),
                        child: const Icon(
                          Icons.push_pin,
                          color: AppTheme.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // ============================================
              // HEADLINE
              // ============================================
              RichText(
                text: TextSpan(
                  style: AppTheme.displayLarge(),
                  children: const [
                    TextSpan(text: 'Your Ultimate\nOnboarding Guide for '),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Icon(
                        Icons.arrow_forward,
                        color: AppTheme.white,
                        size: 28,
                      ),
                    ),
                    TextSpan(text: '\nSeamless '),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Avatars row
              Row(
                children: [
                  Text('Collaboration.', style: AppTheme.displayLarge()),
                  const SizedBox(width: 12),
                  // Avatar stack
                  SizedBox(
                    width: 80,
                    height: 32,
                    child: Stack(
                      children: List.generate(3, (index) {
                        return Positioned(
                          left: index * 20.0,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppTheme.pureBlack,
                                width: 2,
                              ),
                              color: [
                                Colors.orange,
                                Colors.blue,
                                Colors.purple,
                              ][index],
                            ),
                            child: ClipOval(
                              child: Image.network(
                                'https://i.pravatar.cc/100?img=${index + 10}',
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Icon(
                                  Icons.person,
                                  color: AppTheme.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // ============================================
              // BOTTOM NAV: Pagination + Continue Button
              // ============================================
              Padding(
                padding: const EdgeInsets.only(bottom: 32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Pagination dots
                    Row(
                      children: List.generate(3, (index) {
                        final isActive = index == _currentPage;
                        return Container(
                          width: isActive ? 10 : 8,
                          height: isActive ? 10 : 8,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isActive
                                ? AppTheme.white
                                : AppTheme.greyText,
                          ),
                        );
                      }),
                    ),

                    // Progress bar + Arrow button
                    Row(
                      children: [
                        // Progress track
                        Container(
                          width: 100,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppTheme.darkGreyPill,
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: (_currentPage + 1) / 3,
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppTheme.white,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 16),

                        GlassIconButton(
                          onPressed: () => context.go('/'),
                          icon: Icons.arrow_forward,
                          size: 24,
                          radius: 28,
                          color: AppTheme.vibrantOrange.withOpacity(0.5),
                        ),
                      ],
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
