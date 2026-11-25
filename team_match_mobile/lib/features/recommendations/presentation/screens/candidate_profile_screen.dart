import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_smart_image.dart';
import '../../../../core/widgets/skill_chip.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../chat/presentation/providers/chat_provider.dart';
import '../../../profile/domain/models/student_profile.dart';
import '../../../profile/presentation/widgets/portfolio_card.dart';
import '../../../projects/presentation/widgets/invite_candidate_modal.dart';

class CandidateProfileScreen extends StatelessWidget {
  final StudentProfile candidate;

  const CandidateProfileScreen({super.key, required this.candidate});

  void _handleStartChat(BuildContext context) async {
    final authProv = context.read<AuthProvider>();
    final chatProv = context.read<ChatProvider>();
    final currentStudentId =
        authProv.currentUser?.id ?? authProv.currentProfile?.id;

    if (currentStudentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Sesi pengguna belum siap. Silakan login kembali untuk mengirim pesan.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    try {
      await chatProv.openChatWith(
        currentUserId: currentStudentId,
        otherUserId: candidate.id,
      );
      if (context.mounted) {
        Navigator.of(context).pushNamed(AppRoutes.chatRoom);
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal memulai percakapan privat.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppColors.atmosphericDecoration,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Profil Kandidat'),
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppButton(
                  key: const Key('candidate_profile_invite_button'),
                  label: 'Ajukan Undangan Kolaborasi',
                  icon: Icons.person_add_alt_1_rounded,
                  variant: AppButtonVariant.primary,
                  onPressed: () =>
                      showInviteCandidateModal(context, candidate: candidate),
                ),
                const SizedBox(height: 10),
                AppButton(
                  label:
                      'Kirim Pesan Privat ke ${candidate.fullName.split(' ').first}',
                  icon: Icons.chat_bubble_outline_rounded,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => _handleStartChat(context),
                ),
              ],
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Candidate Header Card
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: const BorderSide(color: AppColors.border, width: 1.0),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: AppColors.primaryPale,
                        backgroundImage: (candidate.avatarUrl != null && candidate.avatarUrl!.isNotEmpty)
                            ? AppImageHelper.getImageProvider(candidate.avatarUrl)
                            : null,
                        child: (candidate.avatarUrl == null ||
                                candidate.avatarUrl!.isEmpty ||
                                AppImageHelper.getImageProvider(candidate.avatarUrl) == null)
                            ? Text(
                                candidate.fullName.isNotEmpty
                                    ? candidate.fullName[0]
                                    : 'K',
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              candidate.fullName,
                              style: AppTypography.headingLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${candidate.studyProgram} \'${candidate.cohortYear}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: candidate.availability == 'Tersedia'
                                        ? AppColors.successLight
                                        : AppColors.warningLight,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color:
                                          candidate.availability == 'Tersedia'
                                          ? AppColors.success.withAlpha(60)
                                          : AppColors.warning.withAlpha(60),
                                    ),
                                  ),
                                  child: Text(
                                    'Status: ${candidate.availability}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color:
                                          candidate.availability == 'Tersedia'
                                          ? const Color(0xFF166534)
                                          : const Color(0xFFB45309),
                                    ),
                                  ),
                                ),
                                if (candidate.portfolioVerificationStatus ==
                                    'verified')
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFECFDF5),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: const Color(0xFFA7F3D0),
                                      ),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.check_circle_rounded,
                                          size: 12,
                                          color: Color(0xFF059669),
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          'Terverifikasi Dosen',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF059669),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryPale,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: AppColors.primary.withAlpha(60),
                                    ),
                                  ),
                                  child: Text(
                                    'IPK: ${candidate.gpa.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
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
              const SizedBox(height: 16),

              // Bio
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Bio / Deskripsi',
                        style: AppTypography.headingMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(candidate.bio, style: AppTypography.bodyMedium),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Skills
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Keahlian (Skills)',
                        style: AppTypography.headingMedium,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: candidate.skills.map((s) {
                          return SkillChip(label: s, isSelected: true);
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Interests (if any legacy data exists)
              if (candidate.interests.isNotEmpty) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Minat & Topik Proyek',
                          style: AppTypography.headingMedium,
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: candidate.interests.map((i) {
                            return SkillChip(
                              label: i,
                              customColor: AppColors.secondary,
                              isSelected: true,
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Portfolio & Certificate Section
              if (candidate.portfolioItems.isNotEmpty ||
                  candidate.portfolioLinks.isNotEmpty) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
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
                                    padding: const EdgeInsets.all(6),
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
                                  const SizedBox(width: 8),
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
                            if (candidate.portfolioItems.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryPale,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '${candidate.portfolioItems.length} Sertifikat',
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
                        const SizedBox(height: 12),
                        ...candidate.portfolioItems.map(
                          (item) => PortfolioCard(item: item),
                        ),
                        ...candidate.portfolioLinks
                            .where(
                              (l) => !candidate.portfolioItems.any(
                                (i) => i.link == l,
                              ),
                            )
                            .map(
                              (link) => Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.link_rounded,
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
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
