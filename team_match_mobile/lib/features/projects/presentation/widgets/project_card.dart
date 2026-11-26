import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_smart_image.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/models/project.dart';
import '../providers/project_provider.dart';

/// Kartu Proyek Modern dengan estetika Soft Blue TeamMatch,
/// visual depth elegan, badge skor kecocokan SPK SAW, dan bebas dari emoji.
class ProjectCard extends StatelessWidget {
  final Project project;
  final VoidCallback onTap;
  final String? ownerName;
  final VoidCallback? onLikeToggle;
  final VoidCallback? onBookmarkToggle;
  final VoidCallback? onShare;
  final bool? isLiked;
  final bool? isBookmarked;

  /// Parameter opsional untuk rekomendasi berbasis SPK SAW
  final int? matchPercentage;
  final List<String>? matchedSkills;
  final String? matchReason;

  const ProjectCard({
    super.key,
    required this.project,
    required this.onTap,
    this.ownerName,
    this.onLikeToggle,
    this.onBookmarkToggle,
    this.onShare,
    this.isLiked,
    this.isBookmarked,
    this.matchPercentage,
    this.matchedSkills,
    this.matchReason,
  });

  @override
  Widget build(BuildContext context) {
    final isOpen = project.isOpen;

    ProjectProvider? projectProvider;
    AuthProvider? authProvider;
    try {
      projectProvider = Provider.of<ProjectProvider>(context);
      authProvider = Provider.of<AuthProvider>(context, listen: false);
    } catch (_) {}

    final effectiveIsBookmarked =
        isBookmarked ??
        (projectProvider?.isProjectBookmarked(project.id) ?? false);

    final effectiveOnShare =
        onShare ??
        () {
          Clipboard.setData(
            ClipboardData(
              text:
                  'Ayo bergabung di proyek "${project.title}" pada aplikasi TeamMatch! Kunjungi: https://teammatch.id/projects/${project.id}',
            ),
          );
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Tautan proyek "${project.title}" berhasil disalin!',
              ),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
        };

    final effectiveOnBookmark =
        onBookmarkToggle ??
        () {
          final studentId =
              authProvider?.currentProfile?.id ??
              authProvider?.currentUser?.studentProfileId;
          if (studentId != null && projectProvider != null) {
            final willBookmark = !effectiveIsBookmarked;
            projectProvider.toggleBookmark(project.id, studentId);
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  willBookmark
                      ? 'Lowongan proyek disimpan ke profil Anda'
                      : 'Lowongan proyek dihapus dari simpanan',
                ),
                duration: const Duration(seconds: 2),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        };

    final matchedSet = (matchedSkills ?? const <String>[])
        .map((s) => s.toLowerCase().trim())
        .toSet();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 7.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFBFDBFE),
          width: matchPercentage != null ? 1.4 : 1.25,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D4ED8).withAlpha(12),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Subtle Accent Strip (Memberikan sentuhan modern non-flat)
                Container(
                  height: 3.5,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF1D4ED8),
                        Color(0xFF2563EB),
                        Color(0xFF60A5FA),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                ),

                // Poster / Pamflet Proyek (Opsional)
                if (project.posterUrl != null &&
                    project.posterUrl!.trim().isNotEmpty)
                  SizedBox(
                    height: 150,
                    width: double.infinity,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: AppSmartImage(
                            imageSource: project.posterUrl,
                            fit: BoxFit.cover,
                            fallbackIcon: Icons.image_outlined,
                            fallbackLabel: 'Pamflet Proyek',
                          ),
                        ),
                        // Gradient shading for aesthetic depth
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: 36,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withAlpha(45),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Badge Pamflet Proyek di sudut kanan atas
                        Positioned(
                          top: 8,
                          right: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3.5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withAlpha(140),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.white.withAlpha(100),
                                width: 0.8,
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.photo_outlined,
                                  size: 11,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Pamflet',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Kategori, Status Buka, dan Match Score Badge SAW
                      Row(
                        children: [
                          // Kategori Pill
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4.5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: const Color(0xFFBFDBFE),
                                  width: 0.9,
                                ),
                              ),
                              child: Text(
                                project.category,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1D4ED8),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Status Badge
                          _buildStatusBadge(project),

                          // Match Score Badge (Rekomendasi SPK SAW)
                          if (matchPercentage != null) ...[
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFEFF6FF),
                                    Color(0xFFDBEAFE),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: const Color(0xFF93C5FD),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF2563EB,
                                    ).withAlpha(18),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.verified_rounded,
                                    size: 13,
                                    color: Color(0xFF1D4ED8),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '$matchPercentage% Cocok',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF1D4ED8),
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 11),

                      // Title Proyek
                      Text(
                        project.title,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          height: 1.3,
                          letterSpacing: -0.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (project.description.trim().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          project.description.trim(),
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 8),

                      // Target Program Studi & Kriteria IPK
                      if ((project.targetPrograms.isNotEmpty ||
                              (project.prodi != null &&
                                  project.prodi!.isNotEmpty)) ||
                          project.minGpa != null) ...[
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            if (project.targetPrograms.isNotEmpty ||
                                (project.prodi != null &&
                                    project.prodi!.isNotEmpty))
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2.5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: const Color(0xFFE2E8F0),
                                    width: 0.8,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.school_outlined,
                                      size: 12,
                                      color: Color(0xFF475569),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Prodi: ${project.targetPrograms.isNotEmpty ? project.targetPrograms.join(", ") : project.prodi}',
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF334155),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (project.minGpa != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2.5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: const Color(0xFFE2E8F0),
                                    width: 0.8,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.grade_outlined,
                                      size: 12,
                                      color: Color(0xFF475569),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Min. IPK ${project.minGpa!.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF334155),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],

                      // Skill Badges (Highlight keahlian yang cocok untuk mahasiswa)
                      if (project.requiredSkills.isNotEmpty) ...[
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: project.requiredSkills.take(3).map((skill) {
                            final isMatched = matchedSet.contains(
                              skill.toLowerCase().trim(),
                            );
                            return _buildSkillTag(
                              skill: skill,
                              isMatched: isMatched,
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Sleek Info Box: Metrik Kuota Slot & Deadline Pendaftaran
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFEDF2F7),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            // Slot Anggota
                            Expanded(
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: isOpen
                                          ? const Color(0xFFEFF6FF)
                                          : const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                    child: Icon(
                                      Icons.group_outlined,
                                      size: 15,
                                      color: isOpen
                                          ? const Color(0xFF2563EB)
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Slot Anggota',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: AppColors.textMuted,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        Text(
                                          project.remainingSlots > 0
                                              ? '${project.filledSlots}/${project.memberSlots} (Sisa ${project.remainingSlots} Slot)'
                                              : 'Kuota Penuh',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: isOpen && !project.isFull
                                                ? const Color(0xFF1E293B)
                                                : AppColors.textMuted,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Divider Vertikal Halus
                            Container(
                              width: 1,
                              height: 26,
                              color: const Color(0xFFE2E8F0),
                              margin: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                            ),

                            // Tenggat Waktu
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFF6FF),
                                    borderRadius: BorderRadius.circular(7),
                                  ),
                                  child: const Icon(
                                    Icons.calendar_today_outlined,
                                    size: 14,
                                    color: Color(0xFF2563EB),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Tenggat',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: AppColors.textMuted,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      project.deadline != null
                                          ? DateFormatter.formatShortDate(
                                              project.deadline!,
                                            )
                                          : 'Fleksibel',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (matchReason != null &&
                          matchReason!.trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(0xFFBBF7D0),
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.auto_awesome,
                                size: 13,
                                color: Color(0xFF16A34A),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  matchReason!.trim(),
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: Color(0xFF15803D),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),

                      // Action Bar: Share, Bookmark, dan Tombol Pill Detail Proyek
                      Row(
                        children: [
                          // Tombol Bagikan (Touch Target 48x48 dp)
                          Tooltip(
                            message: 'Bagikan Lowongan Proyek',
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                key: Key('project_card_share_${project.id}'),
                                onTap: effectiveOnShare,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFFE2E8F0),
                                      width: 0.9,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.share_outlined,
                                    size: 19,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),

                          // Tombol Simpan (Bookmark) (Touch Target 48x48 dp)
                          Tooltip(
                            message: effectiveIsBookmarked
                                ? 'Hapus Simpanan'
                                : 'Simpan Lowongan',
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                key: Key('project_card_bookmark_${project.id}'),
                                onTap: effectiveOnBookmark,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: effectiveIsBookmarked
                                        ? const Color(0xFFEFF6FF)
                                        : const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: effectiveIsBookmarked
                                          ? const Color(0xFFBFDBFE)
                                          : const Color(0xFFE2E8F0),
                                      width: 0.9,
                                    ),
                                  ),
                                  child: Icon(
                                    effectiveIsBookmarked
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                    size: 20,
                                    color: effectiveIsBookmarked
                                        ? AppColors.primary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Tombol Pill Detail Proyek (Fleksibel & Anti-Overflow pada Layar Kecil)
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: onTap,
                                    borderRadius: BorderRadius.circular(999),
                                    child: Container(
                                      constraints: const BoxConstraints(
                                        minHeight: 40,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFF1D4ED8),
                                            Color(0xFF2563EB),
                                          ],
                                          begin: Alignment.centerLeft,
                                          end: Alignment.centerRight,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(
                                              0xFF2563EB,
                                            ).withAlpha(45),
                                            blurRadius: 8,
                                            offset: const Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Detail Proyek',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                              letterSpacing: -0.2,
                                            ),
                                          ),
                                          SizedBox(width: 4),
                                          Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 14,
                                            color: Colors.white,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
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
      ),
    );
  }

  Widget _buildStatusBadge(Project project) {
    if (project.status == ProjectStatus.open) {
      if (project.isFull) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF3C7),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Color(0xFFD97706),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              const Text(
                'Penuh',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF92400E),
                ),
              ),
            ],
          ),
        );
      }
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.secondaryLight,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.secondary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
            const Text(
              'Belum Penuh',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF166534),
              ),
            ),
          ],
        ),
      );
    }

    Color bg;
    Color fg;
    Color dotColor;
    switch (project.status) {
      case ProjectStatus.open:
        bg = AppColors.secondaryLight;
        fg = const Color(0xFF166534);
        dotColor = AppColors.secondary;
        break;
      case ProjectStatus.inProgress:
        bg = AppColors.warningLight;
        fg = const Color(0xFF92400E);
        dotColor = AppColors.warning;
        break;
      case ProjectStatus.closed:
        bg = AppColors.errorLight;
        fg = const Color(0xFF991B1B);
        dotColor = AppColors.error;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            project.status.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillTag({required String skill, required bool isMatched}) {
    if (isMatched) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFDBEAFE),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF93C5FD), width: 0.9),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_rounded,
              size: 12,
              color: Color(0xFF1D4ED8),
            ),
            const SizedBox(width: 4),
            Text(
              skill,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1D4ED8),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 0.8),
      ),
      child: Text(
        skill,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: Color(0xFF475569),
        ),
      ),
    );
  }
}
