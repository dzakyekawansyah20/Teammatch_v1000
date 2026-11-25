import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../projects/domain/models/project.dart';
import '../../../recommendations/domain/services/saw_engine.dart';
import '../../domain/models/competition.dart';
import '../providers/competition_provider.dart';
import '../widgets/competition_urgency_badge.dart';

class CompetitionDetailScreen extends StatelessWidget {
  final Competition competition;

  const CompetitionDetailScreen({super.key, required this.competition});

  @override
  Widget build(BuildContext context) {
    final compProvider = context.watch<CompetitionProvider>();
    final currentComp = compProvider.competitions.firstWhere(
      (c) => c.id == competition.id,
      orElse: () => competition,
    );

    return Container(
      decoration: AppColors.atmosphericDecoration,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Rincian Kompetisi'),
          actions: [
            IconButton(
              tooltip: currentComp.isBookmarked
                  ? 'Hapus Simpan'
                  : 'Simpan Lomba',
              icon: Icon(
                currentComp.isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_outline_rounded,
                color: currentComp.isBookmarked ? AppColors.primary : null,
              ),
              onPressed: () {
                final wasBookmarked = currentComp.isBookmarked;
                compProvider.toggleBookmark(currentComp.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      wasBookmarked
                          ? 'Lomba dihapus dari bookmark'
                          : 'Lomba disimpan ke daftar favorit',
                    ),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Badges
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryPale,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.primaryLight),
                    ),
                    child: Text(
                      currentComp.category,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      currentComp.level,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                  CompetitionUrgencyBadge(competition: currentComp),
                ],
              ),
              const SizedBox(height: 14),

              // Title
              Text(
                currentComp.title,
                style: AppTypography.headingLarge.copyWith(height: 1.3),
              ),
              const SizedBox(height: 8),

              // Organizer
              Row(
                children: [
                  const Icon(
                    Icons.account_balance_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      currentComp.organizer,
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Deadline Countdown Card
              _buildDeadlineCountdownCard(context, currentComp),
              const SizedBox(height: 20),

              // Key Info Cards Grid
              Row(
                children: [
                  Expanded(
                    child: _buildInfoCard(
                      title: 'Total Hadiah',
                      value: currentComp.prizePool,
                      icon: Icons.emoji_events_rounded,
                      iconColor: Colors.amber.shade800,
                      bgColor: Colors.amber.shade50,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInfoCard(
                      title: 'Biaya Pendaftaran',
                      value: currentComp.registrationFee,
                      icon: Icons.payments_outlined,
                      iconColor: AppColors.secondary,
                      bgColor: AppColors.secondary.withValues(alpha: 0.08),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildInfoCard(
                      title: 'Batas Pendaftaran',
                      value: _formatDate(currentComp.registrationDeadline),
                      icon: Icons.event_busy_rounded,
                      iconColor: currentComp.isCritical
                          ? AppColors.error
                          : AppColors.primary,
                      bgColor: currentComp.isCritical
                          ? AppColors.error.withValues(alpha: 0.08)
                          : AppColors.primary.withValues(alpha: 0.06),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInfoCard(
                      title: 'Pelaksanaan Lomba',
                      value: _formatDate(currentComp.eventDate),
                      icon: Icons.calendar_today_rounded,
                      iconColor: Colors.blue.shade700,
                      bgColor: Colors.blue.shade50,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Deskripsi
              const Text(
                'Deskripsi & Tema Lomba',
                style: AppTypography.headingMedium,
              ),
              const SizedBox(height: 8),
              Text(
                currentComp.description,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textPrimary,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 24),

              // Keahlian Rekan Tim yang Dibutuhkan
              if (currentComp.requiredSkills.isNotEmpty) ...[
                const Text(
                  'Keahlian Tim yang Dibutuhkan',
                  style: AppTypography.headingMedium,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Skill ini akan diprioritaskan oleh algoritma SAW saat Anda mencari rekan tim.',
                  style: AppTypography.caption,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: currentComp.requiredSkills.map((skill) {
                    return Chip(
                      backgroundColor: AppColors.primary.withValues(
                        alpha: 0.06,
                      ),
                      label: Text(
                        skill,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                      avatar: const Icon(
                        Icons.check_circle_outline_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      side: BorderSide(
                        color: AppColors.primary.withValues(alpha: 0.2),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
              ],

              // Tautan Resmi & Panduan
              const Text(
                'Tautan & Panduan Resmi',
                style: AppTypography.headingMedium,
              ),
              const SizedBox(height: 10),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primaryLight,
                  child: Icon(
                    Icons.menu_book_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                title: const Text(
                  'Buku Panduan & Juknis Lomba',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                subtitle: const Text(
                  'Pelajari syarat, timeline, dan rubrik penilaian resmi',
                  style: TextStyle(fontSize: 11),
                ),
                trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                onTap: () {
                  _showGuidebookDialog(context, currentComp);
                },
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  offset: const Offset(0, -4),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              children: [
                // Button Ingatkan Saya
                OutlinedButton.icon(
                  onPressed: () {
                    compProvider.toggleReminder(currentComp.id);
                    final isSet = !currentComp.isReminderSet;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isSet
                              ? 'Pengingat deadline aktif untuk "${currentComp.title}"'
                              : 'Pengingat deadline dinonaktifkan',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  icon: Icon(
                    currentComp.isReminderSet
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_none_rounded,
                    color: currentComp.isReminderSet
                        ? AppColors.primary
                        : AppColors.textPrimary,
                    size: 20,
                  ),
                  label: Text(
                    currentComp.isReminderSet ? 'Diingatkan' : 'Ingatkan',
                    style: TextStyle(
                      color: currentComp.isReminderSet
                          ? AppColors.primary
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(110, 48),
                    side: BorderSide(
                      color: currentComp.isReminderSet
                          ? AppColors.primary
                          : Colors.grey.shade300,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Button Buat Tim Lomba Ini (Direct to SAW Team Formation)
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _startTeamFormation(context, currentComp);
                    },
                    icon: const Icon(Icons.group_add_rounded, size: 20),
                    label: const Text(
                      'Buat Tim Lomba Ini',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 48),
                      elevation: 0,
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeadlineCountdownCard(BuildContext context, Competition comp) {
    final isCritical = comp.isCritical;
    final days = comp.daysUntilDeadline;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCritical
            ? AppColors.error.withValues(alpha: 0.08)
            : Colors.blue.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCritical
              ? AppColors.error.withValues(alpha: 0.3)
              : Colors.blue.shade200,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCritical
                    ? Icons.warning_amber_rounded
                    : Icons.access_time_filled_rounded,
                color: isCritical ? AppColors.error : AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isCritical
                      ? 'Peringatan: Deadline Segera Ditutup!'
                      : 'Hitung Mundur Pendaftaran Lomba',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: isCritical ? AppColors.error : AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (comp.isExpired)
            const Text(
              'Pendaftaran untuk lomba ini telah resmi ditutup.',
              style: TextStyle(fontSize: 13, color: AppColors.textMuted),
            )
          else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildTimeBox('$days', 'Hari Lagi', isCritical),
                _buildTimeBox('12', 'Jam', isCritical),
                _buildTimeBox('45', 'Menit', isCritical),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              isCritical
                  ? 'Segera selesaikan berkas pendaftaran dan bentuk tim sebelum batas waktu berakhir!'
                  : 'Siapkan tim dan portofolio Anda lebih awal agar tidak terburu-buru.',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textPrimary,
                height: 1.3,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeBox(String value, String unit, bool isCritical) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isCritical
                  ? AppColors.error.withValues(alpha: 0.4)
                  : Colors.blue.shade200,
            ),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isCritical ? AppColors.error : AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          unit,
          style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(height: 8),
          Text(title, style: AppTypography.caption),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  void _showGuidebookDialog(BuildContext context, Competition comp) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buku Panduan & Portal Resmi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Penyelenggara: ${comp.organizer}'),
            const SizedBox(height: 10),
            const Text(
              'Tautan Buku Panduan:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            SelectableText(
              comp.guidebookUrl ??
                  'https://${comp.organizer.toLowerCase().replaceAll(' ', '')}.ac.id/juknis',
              style: const TextStyle(color: AppColors.primary, fontSize: 12),
            ),
            const SizedBox(height: 12),
            const Text(
              'Tautan Pendaftaran Resmi:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            SelectableText(
              comp.registrationUrl ??
                  'https://${comp.organizer.toLowerCase().replaceAll(' ', '')}.ac.id/daftar',
              style: const TextStyle(color: AppColors.primary, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _startTeamFormation(BuildContext context, Competition comp) {
    // Siapkan project draft berbasis data kompetisi untuk langsung masuk ke SAW engine
    final now = DateTime.now();
    final draftProject = Project(
      id: '', // id kosong menandakan create baru, bukan edit
      ownerId: '',
      title: 'Tim ${comp.title}',
      category: comp.category,
      description:
          'Proyek kolaborasi untuk persiapan keikutsertaan kompetisi "${comp.title}" yang diselenggarakan oleh ${comp.organizer}. Batas pendaftaran ${comp.urgencyLabel}.',
      memberSlots: 3,
      requiredSkills: comp.requiredSkills.isNotEmpty
          ? comp.requiredSkills
          : ['Flutter'],
      targetPrograms: const ['Teknik Informatika', 'Sistem Informasi'],
      targetCohorts: const [2022, 2023, 2024],
      deadline: comp.registrationDeadline,
      status: ProjectStatus.open,
      preset: 'Fokus Akademik',
      criteriaWeights: Map.from(
        SawEngine.defaultWeightPresets['Fokus Akademik'] ??
            SawEngine.defaultWeightPresets['Fokus Akademik / Lomba Ilmiah']!,
      ),
      createdAt: now,
      updatedAt: now,
    );

    Navigator.of(
      context,
    ).pushNamed(AppRoutes.projectForm, arguments: draftProject);
  }

  static String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
