import 'package:flutter/material.dart';
import '../../../../app/router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/app_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardingItem> _items = const [
    _OnboardingItem(
      icon: Icons.groups_rounded,
      title: 'Bangun Tim PJBL Ideal',
      description:
          'Temukan rekan tim lintas program studi yang memiliki keahlian dan minat yang saling melengkapi untuk menyelesaikan proyek kuliah.',
      badge: 'Kolaborasi Terarah',
    ),
    _OnboardingItem(
      icon: Icons.auto_awesome_rounded,
      title: 'Rekomendasi Cerdas',
      description:
          'Dapatkan saran kandidat anggota terbaik melalui perhitungan objektif berdasarkan kecocokan skill, minat, prodi, dan ketersediaan.',
      badge: 'Transparan & Terukur',
    ),
    _OnboardingItem(
      icon: Icons.chat_bubble_outline_rounded,
      title: 'Komunikasi Privat Langsung',
      description:
          'Kirim pesan privat 1-on-1 ke pemilik proyek atau kandidat untuk berdiskusi dan menyelaraskan komitmen sebelum memulai proyek.',
      badge: 'Diskusi Terfokus',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToLogin() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.login);
  }

  void _navigateToMain() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.mainShell);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppColors.atmosphericDecoration,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 16.0,
            ),
            child: Column(
              children: [
                // Top Bar with Skip Button
                Align(
                  alignment: Alignment.topRight,
                  child: TextButton(
                    onPressed: _navigateToLogin,
                    child: const Text(
                      'Lewati',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ),

                // PageView Content
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _items.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(28),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withAlpha(20),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                item.icon,
                                size: 72,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 32),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.secondary.withAlpha(25),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                item.badge,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.secondary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              item.title,
                              style: AppTypography.pageTitle,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              item.description,
                              style: AppTypography.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Indicators & Navigation Controls
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_items.length, (index) {
                        final isActive = index == _currentPage;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          height: 8,
                          width: isActive ? 24 : 8,
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.primary
                                : AppColors.primaryLight.withAlpha(120),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 32),

                    if (_currentPage == _items.length - 1) ...[
                      AppButton(
                        label: 'Masuk ke Aplikasi',
                        onPressed: _navigateToLogin,
                      ),
                      const SizedBox(height: 12),
                      AppButton(
                        label: 'Langsung Coba Mode Demo',
                        variant: AppButtonVariant.outline,
                        onPressed: _navigateToMain,
                      ),
                    ] else ...[
                      AppButton(
                        label: 'Lanjutkan',
                        onPressed: () {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: 16),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingItem {
  final IconData icon;
  final String title;
  final String description;
  final String badge;

  const _OnboardingItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.badge,
  });
}
