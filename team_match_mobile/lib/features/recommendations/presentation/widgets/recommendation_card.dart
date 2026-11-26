import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_smart_image.dart';
import '../../../../core/widgets/availability_badge.dart';
import '../../../../core/widgets/skill_chip.dart';
import '../../../profile/domain/models/student_profile.dart';
import '../../domain/models/recommendation.dart';
import '../../domain/services/saw_engine.dart';

import '../../../projects/domain/models/project.dart';
import '../../../projects/domain/models/project_invitation.dart';
import '../../../projects/presentation/providers/invitation_provider.dart';
import '../../../projects/presentation/widgets/invite_candidate_modal.dart';

class RecommendationCard extends StatelessWidget {
  final int rank;
  final Recommendation recommendation;
  final StudentProfile candidate;
  final Project? project;
  final VoidCallback onChatPressed;

  const RecommendationCard({
    super.key,
    required this.rank,
    required this.recommendation,
    required this.candidate,
    this.project,
    required this.onChatPressed,
  });

  void _showSawBreakdownModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final scorePercent = (recommendation.totalScore * 100).toStringAsFixed(
          1,
        );
        final activeCriteria = project != null
            ? SawEngine.getCriteriaForProject(project!)
            : SawEngine.defaultCriteria;
        final isBusy = candidate.availability.trim().toLowerCase() == 'sibuk';

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Transparansi Skor Rekomendasi',
                        style: AppTypography.headingMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withAlpha(25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Total $scorePercent%',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Rincian perhitungan untuk kandidat: ${candidate.fullName} (IPK ${candidate.gpa.toStringAsFixed(2)})',
                  style: AppTypography.caption,
                ),
                const SizedBox(height: 16),

                // Table of Criteria & Contributions
                Table(
                  border: TableBorder.all(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  columnWidths: const {
                    0: FlexColumnWidth(2.5),
                    1: FlexColumnWidth(1.2),
                    2: FlexColumnWidth(1.2),
                    3: FlexColumnWidth(1.5),
                  },
                  children: [
                    TableRow(
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight.withAlpha(50),
                      ),
                      children: const [
                        Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text(
                            'Kriteria',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text(
                            'Bobot (w)',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text(
                            'Normal (r)',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text(
                            'Kontribusi',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                    ...activeCriteria.map((c) {
                      final rVal =
                          recommendation.normalizedScores[c.key] ?? 0.0;
                      final contrib =
                          recommendation.weightedContributions[c.key] ?? 0.0;

                      return TableRow(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              c.label,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              c.weight.toStringAsFixed(2),
                              style: const TextStyle(fontSize: 11),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              rVal.toStringAsFixed(2),
                              style: const TextStyle(fontSize: 11),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              '+${contrib.toStringAsFixed(3)}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 16),

                // Note Disclaimer
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 16,
                        color: AppColors.textMuted,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Catatan: Skor SAW merepresentasikan kecocokan multi-kriteria dan bukan probabilitas mutlak kelulusan proyek.',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Tutup Rincian',
                        variant: AppButtonVariant.outline,
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppButton(
                        key: const Key('saw_breakdown_invite_button'),
                        label: isBusy ? 'Tidak Menerima Ajakan' : 'Ajukan Undangan',
                        icon: isBusy ? Icons.do_not_disturb_on_rounded : Icons.person_add_alt_1_rounded,
                        variant: isBusy ? AppButtonVariant.outline : AppButtonVariant.primary,
                        onPressed: isBusy
                            ? null
                            : () {
                                Navigator.of(ctx).pop();
                                showInviteCandidateModal(
                                  context,
                                  candidate: candidate,
                                  project: project,
                                );
                              },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scorePercent = (recommendation.totalScore * 100).toStringAsFixed(1);

    Color rankColor;
    if (rank == 1) {
      rankColor = const Color(0xFFF59E0B); // Gold Amber
    } else if (rank == 2) {
      rankColor = const Color(0xFF64748B); // Slate Silver
    } else if (rank == 3) {
      rankColor = const Color(0xFFA855F7); // Purple Bronze
    } else {
      rankColor = AppColors.primary;
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.border, width: 1.0),
      ),
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row: Rank badge, Avatar, Name & Score
            Row(
              children: [
                // Rank Circle with subtle glow
                Container(
                  height: 32,
                  width: 32,
                  decoration: BoxDecoration(
                    color: rankColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: rankColor.withAlpha(70),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '#$rank',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Candidate Avatar
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primaryPale,
                  backgroundImage: (candidate.avatarUrl != null && candidate.avatarUrl!.isNotEmpty)
                      ? AppImageHelper.getImageProvider(candidate.avatarUrl)
                      : null,
                  child: (candidate.avatarUrl == null ||
                          candidate.avatarUrl!.isEmpty ||
                          AppImageHelper.getImageProvider(candidate.avatarUrl) == null)
                      ? Text(
                          candidate.fullName.isNotEmpty ? candidate.fullName[0] : 'M',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 10),

                // Name & Study Program & Status Ketersediaan
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        candidate.fullName,
                        style: AppTypography.headingMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${candidate.studyProgram} • \'${candidate.cohortYear}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 5),
                      AvailabilityBadge(availability: candidate.availability),
                    ],
                  ),
                ),

                // Score Badge (Pill with green container)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.successLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.success.withAlpha(60),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.verified_rounded,
                            size: 12,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '$scorePercent%',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF166534),
                            ),
                          ),
                        ],
                      ),
                      const Text(
                        'Kecocokan',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF166534),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Explanation Text Box
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primaryPale.withAlpha(120),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.primaryLight.withAlpha(80)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2.0),
                    child: Icon(
                      Icons.auto_awesome,
                      size: 14,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      recommendation.explanation,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Matched Skills Preview
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: candidate.skills.take(4).map((s) {
                return SkillChip(label: s, isSelected: false);
              }).toList(),
            ),
            const SizedBox(height: 12),

            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 10),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Rincian SAW',
                    icon: Icons.analytics_outlined,
                    variant: AppButtonVariant.outline,
                    height: 40,
                    onPressed: () => _showSawBreakdownModal(context),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    label: 'Ajak Chat',
                    icon: Icons.chat_bubble_outline_rounded,
                    height: 40,
                    onPressed: onChatPressed,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                    color: AppColors.textSecondary,
                    tooltip: 'Lihat Profil Lengkap',
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        AppRoutes.candidateProfile,
                        arguments: candidate,
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Tombol Ajukan Undangan Tim
            Builder(
              builder: (ctx) {
                final invProv = ctx.watch<InvitationProvider>();
                final isAlreadyInvited = project != null &&
                    invProv.sentInvitations.any(
                      (inv) =>
                          inv.projectId == project!.id &&
                          inv.invitedStudentId == candidate.id &&
                          inv.isPending,
                    );
                final isAlreadyAccepted = project != null &&
                    invProv.sentInvitations.any(
                      (inv) =>
                          inv.projectId == project!.id &&
                          inv.invitedStudentId == candidate.id &&
                          inv.status == InvitationStatus.accepted,
                    );

                if (isAlreadyAccepted) {
                  return AppButton(
                    key: Key('btn_accepted_member_${candidate.id}'),
                    label: 'Sudah Bergabung di Tim',
                    icon: Icons.check_circle_rounded,
                    variant: AppButtonVariant.outline,
                    height: 40,
                    onPressed: null,
                  );
                }

                if (isAlreadyInvited) {
                  return AppButton(
                    key: Key('btn_already_invited_${candidate.id}'),
                    label: 'Undangan Terkirim (Menunggu)',
                    icon: Icons.hourglass_top_rounded,
                    variant: AppButtonVariant.outline,
                    height: 40,
                    onPressed: null,
                  );
                }

                final isBusy = candidate.availability.trim().toLowerCase() == 'sibuk';
                if (isBusy) {
                  return AppButton(
                    key: Key('btn_busy_candidate_${candidate.id}'),
                    label: 'Tidak Menerima Ajakan',
                    icon: Icons.do_not_disturb_on_rounded,
                    variant: AppButtonVariant.outline,
                    height: 40,
                    onPressed: null,
                  );
                }

                return AppButton(
                  key: Key('btn_invite_candidate_${candidate.id}'),
                  label: 'Ajukan Undangan Tim',
                  icon: Icons.send_rounded,
                  height: 40,
                  onPressed: () {
                    showInviteCandidateModal(
                      context,
                      candidate: candidate,
                      project: project,
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
