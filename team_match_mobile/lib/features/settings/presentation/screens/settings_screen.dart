import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/data/mock_seed_data.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_smart_image.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../chat/presentation/providers/chat_provider.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../../projects/presentation/providers/project_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _handleSwitchAccount(
    BuildContext context,
    String targetStudentId,
    String targetName,
  ) async {
    final authProv = context.read<AuthProvider>();
    final targetUser = MockSeedData.seedUsers.firstWhere(
      (u) => u.studentProfileId == targetStudentId,
      orElse: () => MockSeedData.seedUsers.first,
    );

    await authProv.login(targetUser.email, 'password123');
    if (context.mounted) {
      context.read<ChatProvider>().loadConversations(targetStudentId);
      context.read<ProjectProvider>().fetchProjects();
      context.read<ProfileProvider>().loadAllProfiles();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Beralih ke akun mahasiswa: $targetName'),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  void _handleResetDemo(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return ConfirmDialog(
          title: 'Reset Sesi Demo?',
          message:
              'Tindakan ini akan mengembalikan data proyek, rekomendasi, dan chat lokal ke kondisi seed awal.',
          confirmLabel: 'Ya, Reset Data',
          isDestructive: true,
          onConfirm: () {
            // Re-fetch default seed states
            final authProv = context.read<AuthProvider>();
            final currentId = authProv.currentProfile?.id;
            context.read<ProjectProvider>().fetchProjects();
            context.read<ProfileProvider>().loadAllProfiles();
            if (currentId != null) {
              context.read<ChatProvider>().loadConversations(currentId);
            }

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Sesi demo berhasil di-refresh ke kondisi awal!'),
                backgroundColor: AppColors.success,
              ),
            );
          },
        );
      },
    );
  }

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return ConfirmDialog(
          title: 'Keluar Akun?',
          message:
              'Apakah Anda yakin ingin keluar dari sesi mahasiswa saat ini?',
          confirmLabel: 'Keluar',
          isDestructive: true,
          onConfirm: () async {
            await context.read<AuthProvider>().logout();
            if (context.mounted) {
              Navigator.of(
                context,
              ).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProv = context.watch<AuthProvider>();
    final currentStudent = authProv.currentProfile;
    final allProfiles = MockSeedData.seedProfiles;

    return Container(
      decoration: AppColors.atmosphericDecoration,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Pengaturan & Demo Hub'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section 1: Profil Mahasiswa Aktif
              const Text(
                'Profil Mahasiswa Aktif',
                style: AppTypography.headingMedium,
              ),
              const SizedBox(height: 10),
              if (currentStudent != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: AppColors.primaryLight,
                          backgroundImage: (currentStudent.avatarUrl != null &&
                                  currentStudent.avatarUrl!.isNotEmpty)
                              ? AppImageHelper.getImageProvider(
                                  currentStudent.avatarUrl,
                                )
                              : null,
                          child: (currentStudent.avatarUrl == null ||
                                  currentStudent.avatarUrl!.isEmpty ||
                                  AppImageHelper.getImageProvider(
                                        currentStudent.avatarUrl,
                                      ) ==
                                      null)
                              ? Text(
                                  currentStudent.fullName.isNotEmpty
                                      ? currentStudent.fullName[0]
                                      : 'M',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                currentStudent.fullName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${currentStudent.studyProgram} • NIM ${currentStudent.studentNumberMock}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.success.withAlpha(25),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'Status: ${currentStudent.availability}',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.success,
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
              const SizedBox(height: 24),

              // Section 2: Demo Switcher
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Demo Switcher (Ganti Akun)',
                    style: AppTypography.headingMedium,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withAlpha(20),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Multi-Role Demo',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Ganti sudut pandang untuk menguji pencarian tim, perankingan SPK SAW, dan chat privat dari perspektif mahasiswa lain.',
                style: AppTypography.caption,
              ),
              const SizedBox(height: 12),

              ...allProfiles.map((p) {
                final isCurrent = p.id == currentStudent?.id;

                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isCurrent ? AppColors.primary : AppColors.border,
                      width: isCurrent ? 1.5 : 1.0,
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    leading: CircleAvatar(
                      radius: 18,
                      backgroundColor: isCurrent
                          ? AppColors.primary
                          : AppColors.surfaceVariant,
                      backgroundImage: (p.avatarUrl != null &&
                              p.avatarUrl!.isNotEmpty)
                          ? AppImageHelper.getImageProvider(p.avatarUrl)
                          : null,
                      child: (p.avatarUrl == null ||
                              p.avatarUrl!.isEmpty ||
                              AppImageHelper.getImageProvider(p.avatarUrl) ==
                                  null)
                          ? Text(
                              p.fullName.isNotEmpty ? p.fullName[0] : 'M',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isCurrent
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            )
                          : null,
                    ),
                    title: Text(
                      p.fullName,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isCurrent
                            ? FontWeight.bold
                            : FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      p.skills.isNotEmpty
                          ? '${p.studyProgram} • ${p.skills.take(2).join(", ")}'
                          : p.studyProgram,
                      style: const TextStyle(fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: isCurrent
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha(20),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Aktif',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          )
                        : OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: () =>
                                _handleSwitchAccount(context, p.id, p.fullName),
                            child: const Text(
                              'Ganti',
                              style: TextStyle(fontSize: 11),
                            ),
                          ),
                  ),
                );
              }),
              const SizedBox(height: 24),

              // Section 3: Data & Sesi Demo
              const Text(
                'Manajemen Sesi Demo',
                style: AppTypography.headingMedium,
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Reset Sesi Lokal',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Kembalikan seluruh data lamaran, lowongan proyek, dan percakapan ke data awal aplikasi.',
                        style: AppTypography.caption,
                      ),
                      const SizedBox(height: 12),
                      AppButton(
                        label: 'Segarkan & Reset Data Demo',
                        icon: Icons.refresh_rounded,
                        variant: AppButtonVariant.outline,
                        height: 40,
                        onPressed: () => _handleResetDemo(context),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Section 4: Tentang Aplikasi
              const Text(
                'Tentang Aplikasi',
                style: AppTypography.headingMedium,
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.diversity_3_rounded,
                            color: AppColors.primary,
                            size: 24,
                          ),
                          SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TeamMatch Mobile',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Versi 1.0.0-pjbl (Flutter + Provider)',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        'Engine SPK',
                        'Simple Additive Weighting (SAW)',
                      ),
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        'Kriteria SPK',
                        '5 Kriteria Bobot (C1-C5 = 100%)',
                      ),
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        'Arsitektur',
                        'Clean Feature-First + Repository',
                      ),
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        'Kesiapan API',
                        'Siap REST API Laravel & MySQL',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Section 5: Logout Button
              AppButton(
                label: 'Keluar dari Akun Demo',
                icon: Icons.logout_rounded,
                variant: AppButtonVariant.danger,
                onPressed: () => _handleLogout(context),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
