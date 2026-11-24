import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/portfolio_card.dart';
import '../../../../app/router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/data/mock_seed_data.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_smart_image.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/skill_chip.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../projects/domain/models/project.dart';
import '../../../projects/presentation/providers/project_provider.dart';
import '../../domain/models/portfolio_item.dart';
import '../../domain/models/student_profile.dart';
import '../providers/profile_provider.dart';
import '../widgets/submit_portfolio_bottom_sheet.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showSwitchAccountSheet(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    final allProfiles = MockSeedData.seedProfiles;
    final currentStudentId = authProvider.currentProfile?.id;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(
                    'Pilih Akun Mahasiswa Demo',
                    style: AppTypography.headingMedium,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 4),
                  child: Text(
                    'Beralih profil mahasiswa untuk menguji sudut pandang berbeda.',
                    style: AppTypography.caption,
                  ),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: allProfiles.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final p = allProfiles[index];
                      final isCurrent = p.id == currentStudentId;
                      final user = MockSeedData.seedUsers.firstWhere(
                        (u) => u.studentProfileId == p.id,
                        orElse: () => MockSeedData.seedUsers.first,
                      );

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isCurrent
                              ? AppColors.primary
                              : AppColors.primaryLight,
                          child: Text(
                            p.fullName[0],
                            style: TextStyle(
                              color: isCurrent
                                  ? Colors.white
                                  : AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          p.fullName,
                          style: TextStyle(
                            fontWeight: isCurrent
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: isCurrent
                                ? AppColors.primary
                                : AppColors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          '${p.studyProgram} • ${p.skills.take(2).join(', ')}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: isCurrent
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.primary,
                              )
                            : null,
                        onTap: () async {
                          Navigator.of(ctx).pop();
                          await authProvider.switchDemoUser(user.id);
                          if (context.mounted) {
                            context
                                .read<ProjectProvider>()
                                .loadUserInteractions(p.id);
                          }
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleLogout(BuildContext context) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Konfirmasi Keluar',
      message:
          'Apakah Anda yakin ingin keluar dari akun demo ini? Sesi lokal akan direset.',
      confirmLabel: 'Keluar',
      isDestructive: true,
    );

    if (confirmed == true && context.mounted) {
      await context.read<AuthProvider>().logout();
      if (context.mounted) {
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
      }
    }
  }

  void _openSubmitPortfolio(BuildContext context, StudentProfile student) {
    SubmitPortfolioBottomSheet.show(
      context,
      title: 'Upload Sertifikat (PDF)',
      onSubmit: (newItem) async {
        final updatedItems =
            List<PortfolioItem>.from(student.portfolioItems)..add(newItem);
        final updatedLinks = List<String>.from(student.portfolioLinks);
        if (newItem.link != null &&
            newItem.link!.isNotEmpty &&
            !updatedLinks.contains(newItem.link!)) {
          updatedLinks.add(newItem.link!);
        }

        final updated = student.copyWith(
          portfolioItems: updatedItems,
          portfolioLinks: updatedLinks,
        );

        final profileProv = context.read<ProfileProvider>();
        final authProv = context.read<AuthProvider>();

        final success = await profileProv.updateProfile(updated);
        if (success) {
          authProv.updateCurrentProfile(updated);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Sertifikat PDF berhasil disimpan ke profil.',
                ),
                backgroundColor: AppColors.primary,
              ),
            );
          }
        } else {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  profileProv.errorMessage ?? 'Gagal menyimpan sertifikat ke profil.',
                ),
                backgroundColor: AppColors.error,
              ),
            );
          }
        }
      },
    );
  }

  void _confirmDeletePortfolio(
    BuildContext context,
    StudentProfile student,
    PortfolioItem item,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Portofolio?'),
        content: Text(
          'Apakah Anda yakin ingin menghapus portofolio "${item.title}"? Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final updatedItems =
                  List<PortfolioItem>.from(student.portfolioItems)
                    ..removeWhere((i) => i.id == item.id);
              final updated = student.copyWith(
                portfolioItems: updatedItems,
              );

              final profileProv = context.read<ProfileProvider>();
              final authProv = context.read<AuthProvider>();

              final success = await profileProv.updateProfile(updated);
              if (success) {
                authProv.updateCurrentProfile(updated);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                          Text('Portofolio "${item.title}" berhasil dihapus.'),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final projectProv = context.watch<ProjectProvider>();
    final student = authProvider.currentProfile;
    final savedProjects = projectProv.savedProjects;

    if (authProvider.isLoading) {
      return const LoadingView(message: 'Memuat data profil...');
    }

    if (student == null) {
      if (authProvider.isAuthenticated) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.person_off_outlined,
                    size: 56,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Gagal Memuat Profil Mahasiswa',
                    style: AppTypography.headingMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    authProvider.errorMessage ??
                        'Tidak dapat mengambil data profil dari server. Silakan coba lagi.',
                    textAlign: TextAlign.center,
                    style: AppTypography.caption,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => authProvider.retryLoadProfile(),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Coba Lagi'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      return EmptyView(
        title: 'Profil Belum Tersedia',
        message: 'Silakan masuk dengan akun mahasiswa.',
        actionLabel: 'Login',
        onAction: () => Navigator.of(context).pushNamed(AppRoutes.login),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: const Text(
          'Profil Saya',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: -0.4,
          ),
        ),
        actions: [
          _buildTopBarButton(
            icon: Icons.swap_horiz_rounded,
            tooltip: 'Ganti Akun Demo',
            iconColor: AppColors.primary,
            bgColor: AppColors.primaryPale,
            borderColor: AppColors.primaryLight,
            onPressed: () => _showSwitchAccountSheet(context),
          ),
          const SizedBox(width: 8),
          _buildTopBarButton(
            icon: Icons.settings_outlined,
            tooltip: 'Pengaturan & Demo Hub',
            iconColor: AppColors.textPrimary,
            bgColor: const Color(0xFFF1F5F9),
            borderColor: const Color(0xFFBFDBFE),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.settings),
          ),
          const SizedBox(width: 8),
          _buildTopBarButton(
            icon: Icons.logout_rounded,
            tooltip: 'Keluar Akun',
            iconColor: AppColors.error,
            bgColor: AppColors.errorLight,
            borderColor: AppColors.error.withAlpha(40),
            onPressed: () => _handleLogout(context),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Modern Master Showcase ID Card
            _buildMasterProfileCard(context, student, savedProjects),
            const SizedBox(height: 18),

            // Segmented Tab Bar Navigation
            _buildSegmentedTabBar(),
            const SizedBox(height: 14),

            // Tab Content
            if (_tabController.index == 0)
              _buildAboutTab(context, student)
            else
              _buildPortfolioAndSavedTab(
                context,
                student,
                savedProjects,
                projectProv,
              ),

            const SizedBox(height: 18),

            // Quick App Settings & Demo Switcher
            AppButton(
              label: 'Buka Pengaturan & Demo Switcher',
              icon: Icons.tune_rounded,
              variant: AppButtonVariant.outline,
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.settings),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBarButton({
    required IconData icon,
    required String tooltip,
    required Color iconColor,
    required Color bgColor,
    required Color borderColor,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: 1.1),
          ),
          child: Icon(icon, size: 20, color: iconColor),
        ),
      ),
    );
  }

  Widget _buildMasterProfileCard(
    BuildContext context,
    StudentProfile student,
    List<Project> savedProjects,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFBFDBFE), width: 1.3),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D4ED8).withAlpha(12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Banner & Avatar Overlap Stack
          Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              // Rich Modern Blue Gradient Banner
              Container(
                height: 104,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF2563EB), // Rich Primary Blue
                      Color(0xFF3B82F6), // Vibrant Sky Blue
                      Color(0xFF60A5FA), // Soft Light Blue
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -10,
                      top: -15,
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withAlpha(35),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      bottom: -25,
                      child: Container(
                        width: 75,
                        height: 75,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withAlpha(25),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Overlapping Avatar with White Border & Real-Time Availability Dock
              Positioned(
                bottom: -42,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(30),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 40,
                        backgroundColor: AppColors.primaryLight,
                        backgroundImage:
                            student.avatarUrl != null &&
                                student.avatarUrl!.isNotEmpty
                            ? AppImageHelper.getImageProvider(
                                student.avatarUrl!,
                              )
                            : null,
                        onBackgroundImageError:
                            student.avatarUrl != null &&
                                student.avatarUrl!.isNotEmpty
                            ? (_, _) {}
                            : null,
                        child:
                            (student.avatarUrl == null ||
                                student.avatarUrl!.isEmpty)
                            ? Text(
                                student.fullName.isNotEmpty
                                    ? student.fullName[0]
                                    : 'M',
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              )
                            : null,
                      ),
                    ),
                    // Docked Status Dot on Avatar
                    Positioned(
                      right: 2,
                      bottom: 2,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color:
                              student.availability.toLowerCase() == 'tersedia'
                              ? AppColors.success
                              : AppColors.warning,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 50),

          // Student Identity Details
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                Text(
                  student.fullName,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                    letterSpacing: -0.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      'NIM: ${student.studentNumberMock}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (student.email != null && student.email!.isNotEmpty) ...[
                      const Text(
                        '•',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                      Text(
                        student.email!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryPale,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.primary.withAlpha(35),
                        ),
                      ),
                      child: Text(
                        '${student.studyProgram} \'${student.cohortYear}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _buildAvailabilityBadge(student.availability),
                if (student.bio.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Text(
                      '"${student.bio}"',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: Color(0xFF475569),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          if (student.portfolioItems.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildPortfolioVerificationBanner(student),
          ],

          const SizedBox(height: 16),

          // Main Edit Profile Action Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: AppButton(
              label: 'Edit Profil Saya',
              icon: Icons.edit_outlined,
              variant: AppButtonVariant.primary,
              onPressed: () {
                Navigator.of(
                  context,
                ).pushNamed(AppRoutes.editProfile, arguments: student);
              },
            ),
          ),

          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Divider(height: 1, color: Color(0xFFF1F5F9)),
          ),
          const SizedBox(height: 14),

          // 4 Modern Stat Micro-Cards with Micro-Icons & Pastel Themes
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _buildModernStatCard(
                    label: 'IPK',
                    value: student.gpa.toStringAsFixed(2),
                    icon: Icons.school_outlined,
                    color: AppColors.primary,
                    bgColor: const Color(0xFFEFF6FF),
                    borderColor: const Color(0xFFBFDBFE),
                    onTap: () => _tabController.animateTo(0),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildModernStatCard(
                    label: 'Proyek',
                    value: '${student.projectCount}',
                    icon: Icons.rocket_launch_outlined,
                    color: const Color(0xFF4F46E5),
                    bgColor: const Color(0xFFEEF2FF),
                    borderColor: const Color(0xFFC7D2FE),
                    onTap: () => _tabController.animateTo(0),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildModernStatCard(
                    label: 'Keahlian',
                    value: '${student.skills.length}',
                    icon: Icons.psychology_outlined,
                    color: const Color(0xFF059669),
                    bgColor: const Color(0xFFECFDF5),
                    borderColor: const Color(0xFFA7F3D0),
                    onTap: () => _tabController.animateTo(0),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildModernStatCard(
                    label: 'Tersimpan',
                    value: '${savedProjects.length}',
                    icon: Icons.bookmark_outline_rounded,
                    color: const Color(0xFFD97706),
                    bgColor: const Color(0xFFFFFBEB),
                    borderColor: const Color(0xFFFDE68A),
                    onTap: () => _tabController.animateTo(1),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildModernStatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required Color bgColor,
    required Color borderColor,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Ink(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 1.2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: color,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color.withAlpha(210),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentedTabBar() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9), // Soft slate pill background
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBFDBFE), width: 1.1),
      ),
      child: TabBar(
        controller: _tabController,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(14),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textMuted,
        labelStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.bold,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
        dividerColor: Colors.transparent,
        tabs: const [
          Tab(
            icon: Icon(Icons.person_outline_rounded, size: 18),
            iconMargin: EdgeInsets.only(bottom: 2),
            text: 'Tentang Diri',
          ),
          Tab(
            icon: Icon(Icons.folder_special_outlined, size: 18),
            iconMargin: EdgeInsets.only(bottom: 2),
            text: 'Portofolio & Simpanan',
          ),
        ],
      ),
    );
  }

  Widget _buildSurfaceSection({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFBFDBFE), width: 1.25),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D4ED8).withAlpha(10),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: child,
    );
  }

  Widget _buildAboutTab(BuildContext context, StudentProfile student) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Bio Section Surface
        _buildSurfaceSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: AppColors.primaryPale,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.notes_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Tentang Saya (Bio)',
                      style: AppTypography.headingMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                student.bio.isNotEmpty
                    ? student.bio
                    : 'Belum ada bio yang ditulis.',
                style: AppTypography.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Skills Section Surface
        _buildSurfaceSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: AppColors.primaryPale,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.psychology_outlined,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Flexible(
                          child: Text(
                            'Keahlian (Skills)',
                            style: AppTypography.headingMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (student.skills.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryPale,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${student.skills.length} Keahlian',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              if (student.skills.isEmpty)
                const Text('Belum ada keahlian ditambahkan.')
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: student.skills.map((skill) {
                    return SkillChip(label: skill, isSelected: true);
                  }).toList(),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Interests Section Surface
        _buildSurfaceSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: AppColors.secondaryPale,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.lightbulb_outline_rounded,
                            size: 16,
                            color: AppColors.secondary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Flexible(
                          child: Text(
                            'Minat & Topik Proyek',
                            style: AppTypography.headingMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (student.interests.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryPale,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${student.interests.length} Topik',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              if (student.interests.isEmpty)
                const Text('Belum ada minat topik ditambahkan.')
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: student.interests.map((interest) {
                    return SkillChip(
                      label: interest,
                      customColor: AppColors.secondary,
                      isSelected: true,
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPortfolioAndSavedTab(
    BuildContext context,
    StudentProfile student,
    List<Project> savedProjects,
    ProjectProvider projectProv,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Portfolio & Certificate Section Surface
        _buildSurfaceSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: AppColors.primaryPale,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.card_membership_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Flexible(
                          child: Text(
                            'Portofolio & Sertifikat',
                            style: AppTypography.headingMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _openSubmitPortfolio(context, student),
                    icon: const Icon(Icons.add_rounded, size: 15),
                    label: const Text(
                      'Ajukan Portofolio',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      minimumSize: const Size(0, 32),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                      elevation: 0,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (student.portfolioItems.isEmpty &&
                  student.portfolioLinks.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 24,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.picture_as_pdf_rounded,
                        size: 38,
                        color: Color(0xFFDC2626),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Belum Ada Sertifikat Ditambahkan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Unggah dokumen sertifikat resmi berformat PDF untuk melengkapi profil Anda.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: () => _openSubmitPortfolio(context, student),
                        icon: const Icon(Icons.add_rounded, size: 15),
                        label: const Text(
                          'Unggah Sertifikat PDF',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                ...student.portfolioItems.map(
                  (item) => PortfolioCard(
                    item: item,
                    onDelete: () => _confirmDeletePortfolio(
                      context,
                      student,
                      item,
                    ),
                  ),
                ),
                ...student.portfolioLinks
                    .where(
                      (l) => !student.portfolioItems.any((i) => i.link == l),
                    )
                    .map(
                      (link) => Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.open_in_new_rounded,
                              size: 16,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                link,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.primary,
                                  decoration: TextDecoration.underline,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Saved Projects Section Surface
        _buildSurfaceSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: AppColors.primaryPale,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.bookmark_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Flexible(
                          child: Text(
                            'Lowongan Proyek Tersimpan',
                            style: AppTypography.headingMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryPale,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${savedProjects.length}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (savedProjects.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 24,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.bookmark_border_rounded,
                        size: 40,
                        color: AppColors.textMuted,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Belum ada lowongan tersimpan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Simpan lowongan proyek menarik dari menu Jelajah untuk memantaunya di sini.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Column(
                  children: savedProjects
                      .map(
                        (p) => _buildSavedProjectItem(
                          context,
                          p,
                          projectProv,
                          student.id,
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSavedProjectItem(
    BuildContext context,
    Project project,
    ProjectProvider projectProv,
    String studentId,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBFDBFE), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D4ED8).withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.of(
            context,
          ).pushNamed(AppRoutes.projectDetail, arguments: project);
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryPale,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        project.category,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  IconButton(
                    key: Key('remove_saved_project_${project.id}'),
                    icon: const Icon(
                      Icons.bookmark_remove_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    tooltip: 'Hapus dari Simpanan',
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    onPressed: () {
                      projectProv.toggleBookmark(project.id, studentId);
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Proyek dihapus dari simpanan'),
                          duration: Duration(seconds: 2),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                project.title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.group_outlined,
                    size: 14,
                    color: AppColors.secondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${project.remainingSlots} slot tersisa',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondary,
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'Buka Detail',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 14,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvailabilityBadge(String availability) {
    Color badgeColor;
    Color containerColor;
    switch (availability.toLowerCase()) {
      case 'tersedia':
        badgeColor = AppColors.success;
        containerColor = AppColors.successLight;
        break;
      case 'sibuk':
        badgeColor = AppColors.error;
        containerColor = AppColors.errorLight;
        break;
      default:
        badgeColor = AppColors.warning;
        containerColor = AppColors.warningLight;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: badgeColor.withAlpha(50)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 6,
            width: 6,
            decoration: BoxDecoration(
              color: badgeColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            availability,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: badgeColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPortfolioVerificationBanner(StudentProfile student) {
    Color bg;
    Color border;
    Color text;
    IconData icon;
    String title;
    String subtitle;

    switch (student.portfolioVerificationStatus) {
      case 'verified':
        bg = const Color(0xFFECFDF5);
        border = const Color(0xFFA7F3D0);
        text = const Color(0xFF047857);
        icon = Icons.verified_user_rounded;
        title = '✓ Portofolio Terverifikasi Dosen';
        subtitle =
            'Sertifikat telah di-ACC. Skor rekomendasi tim SPK SAW C5 maksimal (1.00).';
        break;
      case 'pending':
        bg = const Color(0xFFFFFBEB);
        border = const Color(0xFFFDE68A);
        text = const Color(0xFFB45309);
        icon = Icons.schedule_rounded;
        title = '⏳ Menunggu Verifikasi Dosen';
        subtitle =
            '${student.portfolioItems.length} sertifikat dalam antrean review oleh Dosen Pembina.';
        break;
      case 'revision':
        bg = const Color(0xFFFFF1F2);
        border = const Color(0xFFFECDD3);
        text = const Color(0xFFBE123C);
        icon = Icons.error_outline_rounded;
        title = '⚠️ Portofolio Perlu Revisi';
        subtitle =
            'Dosen meminta perbaikan dokumen. Cek catatan reviewer pada kartu sertifikat.';
        break;
      default:
        return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: text),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: text.withAlpha(220),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
