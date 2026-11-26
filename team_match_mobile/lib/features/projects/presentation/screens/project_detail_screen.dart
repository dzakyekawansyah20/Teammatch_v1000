import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../app/router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_smart_image.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/skill_chip.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../chat/presentation/providers/chat_provider.dart';
import '../../../profile/domain/models/student_profile.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../domain/models/join_request.dart';
import '../../domain/models/project.dart';
import '../providers/project_provider.dart';

class ProjectDetailScreen extends StatefulWidget {
  final Project project;

  const ProjectDetailScreen({super.key, required this.project});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  StudentProfile? _ownerProfile;

  @override
  void initState() {
    super.initState();
    _ownerProfile = widget.project.ownerProfile;
    _loadDetails();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProv = context.read<AuthProvider>();
      final studentId = authProv.currentUser?.id ?? authProv.currentProfile?.id;
      if (studentId != null) {
        context.read<ProjectProvider>().loadUserInteractions(studentId);
      }
    });
  }

  Future<void> _loadDetails() async {
    final profileProv = context.read<ProfileProvider>();
    final owner = await profileProv.getProfileById(widget.project.ownerId);

    if (mounted) {
      setState(() {
        _ownerProfile = owner ?? widget.project.ownerProfile;
      });
    }
  }

  void _navigateToProfile(
    BuildContext context,
    String studentId,
    String? defaultName,
  ) async {
    final profile = await context.read<ProfileProvider>().getProfileById(
      studentId,
    );
    if (!context.mounted) return;
    final targetProfile = profile ??
        (studentId == widget.project.ownerId
            ? widget.project.ownerProfile
            : null);
    if (targetProfile != null) {
      Navigator.of(
        context,
      ).pushNamed(AppRoutes.candidateProfile, arguments: targetProfile);
    } else {
      final fallbackProfile = StudentProfile(
        id: studentId,
        fullName: defaultName ?? 'Anggota Tim',
        studentNumberMock: '220101099',
        studyProgram: 'Teknik Informatika',
        cohortYear: 2022,
        bio: 'Profil anggota tim proyek.',
        skills: const ['Kolaborasi', 'Problem Solving'],
        interests: const ['PJBL', 'Inovasi Teknologi'],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      Navigator.of(
        context,
      ).pushNamed(AppRoutes.candidateProfile, arguments: fallbackProfile);
    }
  }

  void _showApplyModal(
    BuildContext context,
    String studentId,
    Project project,
  ) {
    final availableRoles = project.availableRoles;
    if (availableRoles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Posisi role untuk proyek ini belum tersedia.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    String selectedRole = availableRoles.first;

    final messageController = TextEditingController(
      text:
          'Halo, saya tertarik bergabung pada proyek ini dan memiliki keterampilan yang relevan.',
    );
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
                ),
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
                    const Text(
                      'Ajukan Minat Bergabung',
                      style: AppTypography.headingMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Pilih peran dan kirimkan pesan pengantar kepada pemilik proyek: ${project.title}',
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Pilih Posisi / Role yang Ingin Diajukan',
                      style: AppTypography.labelMedium,
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      key: const Key('apply_role_dropdown'),
                      initialValue: selectedRole,
                      isExpanded: true,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        filled: true,
                        fillColor: AppColors.surface,
                      ),
                      items: availableRoles.map((role) {
                        return DropdownMenuItem<String>(
                          value: role,
                          child: Text(role, style: AppTypography.bodyMedium),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => selectedRole = val);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Pesan / Motivasi Bergabung',
                      hint: 'Jelaskan kontribusi yang dapat Anda berikan...',
                      controller: messageController,
                      maxLines: 4,
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      label: 'Kirim Permintaan Bergabung',
                      isLoading: isSubmitting,
                      onPressed: () async {
                        setModalState(() => isSubmitting = true);
                        final projectProv = context.read<ProjectProvider>();
                        final success = await projectProv.applyToProject(
                          projectId: project.id,
                          studentId: studentId,
                          roleApplied: selectedRole,
                          message: messageController.text.trim(),
                        );

                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();

                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Permintaan bergabung berhasil diajukan!',
                              ),
                              backgroundColor: AppColors.success,
                            ),
                          );
                          _loadDetails();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                projectProv.errorMessage ??
                                    'Gagal mengajukan permintaan',
                              ),
                              backgroundColor: AppColors.error,
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _handleCancelRequest(BuildContext context, String requestId) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Batalkan Pengajuan',
      message: 'Apakah Anda yakin ingin membatalkan pengajuan bergabung ini?',
      confirmLabel: 'Ya, Batalkan',
      isDestructive: true,
    );

    if (confirmed == true && context.mounted) {
      final success = await context.read<ProjectProvider>().cancelJoinRequest(
        requestId,
      );
      if (context.mounted && success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pengajuan bergabung telah dibatalkan.'),
          ),
        );
        _loadDetails();
      }
    }
  }

  void _openChatWithOwner(BuildContext context, String currentStudentId) async {
    final chatProv = context.read<ChatProvider>();
    try {
      await chatProv.openChatWith(
        currentUserId: currentStudentId,
        otherUserId: widget.project.ownerId,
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

  void _showPosterPreview(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AppSmartImage(
                imageSource: imageUrl,
                fit: BoxFit.contain,
              ),
            ),
            IconButton(
              onPressed: () => Navigator.of(ctx).pop(),
              icon: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final projectProv = context.watch<ProjectProvider>();

    final currentStudentId =
        authProvider.currentUser?.id ?? authProvider.currentProfile?.id;
    final isOwner =
        currentStudentId != null && currentStudentId == widget.project.ownerId;

    // Cek join request mahasiswa saat ini
    final existingRequest = projectProv.myJoinRequests.firstWhere(
      (r) =>
          r.projectId == widget.project.id && r.studentId == currentStudentId,
      orElse: () => JoinRequest(
        id: '',
        projectId: '',
        studentId: '',
        message: '',
        status: JoinRequestStatus.cancelled,
        createdAt: DateTime.now(),
      ),
    );
    final hasSentRequest =
        existingRequest.id.isNotEmpty &&
        existingRequest.status != JoinRequestStatus.cancelled;

    final isBookmarked = projectProv.isProjectBookmarked(widget.project.id);
    final latestProject = projectProv.projects.firstWhere(
      (p) => p.id == widget.project.id,
      orElse: () => widget.project,
    );
    final isMember =
        currentStudentId != null &&
        (latestProject.members.any((m) => m.studentId == currentStudentId) ||
            projectProv.joinedProjects.any((p) => p.id == latestProject.id));

    return Container(
      decoration: AppColors.atmosphericDecoration,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Detail Proyek PJBL'),
          actions: [
            IconButton(
              key: const Key('project_detail_share_button'),
              tooltip: 'Bagikan Proyek',
              icon: const Icon(Icons.share_outlined, size: 22),
              onPressed: () {
                Clipboard.setData(
                  ClipboardData(
                    text:
                        'Ayo bergabung di proyek "${latestProject.title}" pada aplikasi TeamMatch! Kunjungi: https://teammatch.id/projects/${latestProject.id}',
                  ),
                );
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Tautan proyek "${latestProject.title}" berhasil disalin!',
                    ),
                    duration: const Duration(seconds: 2),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            IconButton(
              key: const Key('project_detail_bookmark_button'),
              tooltip: isBookmarked ? 'Hapus dari Tersimpan' : 'Simpan Proyek',
              icon: Icon(
                isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                color: isBookmarked ? AppColors.primary : null,
                size: 24,
              ),
              onPressed: currentStudentId == null
                  ? null
                  : () async {
                      final willBookmark = !isBookmarked;
                      await context.read<ProjectProvider>().toggleBookmark(
                        widget.project.id,
                        currentStudentId,
                      );
                      if (context.mounted) {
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
                    },
            ),
            if (isOwner)
              PopupMenuButton<String>(
                onSelected: (val) async {
                  if (val == 'edit') {
                    Navigator.of(context).pushNamed(
                      AppRoutes.projectForm,
                      arguments: widget.project,
                    );
                  } else if (val == 'close') {
                    final confirmed = await ConfirmDialog.show(
                      context,
                      title: 'Tutup Lowongan',
                      message:
                          'Apakah Anda yakin ingin menutup lowongan proyek ini? Anggota lain tidak akan dapat mendaftar lagi.',
                      confirmLabel: 'Tutup Proyek',
                    );
                    if (confirmed == true && context.mounted) {
                      await context.read<ProjectProvider>().closeProject(
                        widget.project.id,
                      );
                      if (context.mounted) Navigator.of(context).pop();
                    }
                  } else if (val == 'delete') {
                    final confirmed = await ConfirmDialog.show(
                      context,
                      title: 'Hapus Proyek',
                      message:
                          'Proyek akan dihapus permanen dari daftar lowongan mock.',
                      confirmLabel: 'Hapus',
                      isDestructive: true,
                    );
                    if (confirmed == true && context.mounted) {
                      await context.read<ProjectProvider>().deleteProject(
                        widget.project.id,
                      );
                      if (context.mounted) Navigator.of(context).pop();
                    }
                  }
                },
                itemBuilder: (ctx) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Edit Proyek'),
                      ],
                    ),
                  ),
                  if (widget.project.isOpen)
                    const PopupMenuItem(
                      value: 'close',
                      child: Row(
                        children: [
                          Icon(Icons.lock_outline_rounded, size: 18),
                          SizedBox(width: 8),
                          Text('Tutup Lowongan'),
                        ],
                      ),
                    ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: AppColors.error,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Hapus Proyek',
                          style: TextStyle(color: AppColors.error),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
        bottomNavigationBar: (isOwner || isMember)
            ? null
            : SafeArea(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: _buildBottomAction(
                    context: context,
                    project: latestProject,
                    currentStudentId: currentStudentId,
                    hasSentRequest: hasSentRequest,
                    existingRequest: existingRequest,
                  ),
                ),
              ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Poster / Pamflet Banner
              if (latestProject.posterUrl != null &&
                  latestProject.posterUrl!.trim().isNotEmpty) ...[
                GestureDetector(
                  onTap: () => _showPosterPreview(
                    context,
                    latestProject.posterUrl!,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: AppSmartImage(
                              imageSource: latestProject.posterUrl,
                              fit: BoxFit.cover,
                              fallbackIcon: Icons.image_outlined,
                              fallbackLabel: 'Pamflet Lowongan Proyek',
                            ),
                          ),
                          Positioned(
                            bottom: 10,
                            right: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withAlpha(150),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.fullscreen_rounded,
                                    size: 15,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Perbesar',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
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
                ),
                const SizedBox(height: 16),
              ],

              // Category & Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                      widget.project.category,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: widget.project.isOpen
                          ? (latestProject.isFull ? const Color(0xFFFEF3C7) : AppColors.successLight)
                          : AppColors.errorLight,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: widget.project.isOpen
                            ? (latestProject.isFull ? const Color(0xFFFDE68A) : AppColors.success.withAlpha(60))
                            : AppColors.error.withAlpha(60),
                      ),
                    ),
                    child: Text(
                      widget.project.isOpen
                          ? (latestProject.isFull ? 'Penuh' : 'Belum Penuh')
                          : widget.project.status.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: widget.project.isOpen
                            ? (latestProject.isFull ? const Color(0xFF92400E) : const Color(0xFF166534))
                            : const Color(0xFF991B1B),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Title
              Text(widget.project.title, style: AppTypography.pageTitle),
              const SizedBox(height: 16),

              // Owner Card
              Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    if (_ownerProfile != null) {
                      Navigator.of(context).pushNamed(
                        AppRoutes.candidateProfile,
                        arguments: _ownerProfile,
                      );
                    } else {
                      _navigateToProfile(
                        context,
                        widget.project.ownerId,
                        'Pemilik Proyek',
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.primaryLight,
                          backgroundImage: (_ownerProfile?.avatarUrl != null &&
                                  _ownerProfile!.avatarUrl!.isNotEmpty)
                              ? AppImageHelper.getImageProvider(
                                  _ownerProfile!.avatarUrl!,
                                )
                              : null,
                          child: (_ownerProfile?.avatarUrl == null ||
                                  _ownerProfile!.avatarUrl!.isEmpty)
                              ? Text(
                                  _ownerProfile?.fullName.isNotEmpty == true
                                      ? _ownerProfile!.fullName[0]
                                      : (widget.project.ownerName?.isNotEmpty ==
                                              true
                                          ? widget.project.ownerName![0]
                                          : 'M'),
                                  style: const TextStyle(
                                    fontSize: 18,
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
                              const Text(
                                'Pemilik Proyek (Inisiator)',
                                style: AppTypography.caption,
                              ),
                              Text(
                                _ownerProfile?.fullName ??
                                    widget.project.ownerName ??
                                    'Inisiator Proyek',
                                style: AppTypography.headingMedium,
                              ),
                              Text(
                                _ownerProfile?.studyProgram ??
                                    widget.project.ownerStudyProgram ??
                                    'Program Studi',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          key: const Key('project_detail_owner_profile_button'),
                          onPressed: () {
                            if (_ownerProfile != null) {
                              Navigator.of(context).pushNamed(
                                AppRoutes.candidateProfile,
                                arguments: _ownerProfile,
                              );
                            } else {
                              _navigateToProfile(
                                context,
                                widget.project.ownerId,
                                'Pemilik Proyek',
                              );
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            minimumSize: const Size(0, 32),
                            side: const BorderSide(color: AppColors.primary),
                          ),
                          child: const Text(
                            'Lihat Profil',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        if (!isOwner && currentStudentId != null) ...[
                          const SizedBox(width: 6),
                          IconButton.filledTonal(
                            icon: const Icon(Icons.chat_bubble_outline_rounded),
                            tooltip: 'Chat Privat',
                            onPressed: () =>
                                _openChatWithOwner(context, currentStudentId),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Slot & Deadline Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.groups_rounded,
                              color: AppColors.primary,
                              size: 26,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${latestProject.remainingSlots} dari ${latestProject.memberSlots}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              'Slot Tersisa',
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      ),
                      Container(height: 40, width: 1, color: AppColors.border),
                      Expanded(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.event_note_rounded,
                              color: AppColors.secondary,
                              size: 26,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              latestProject.deadline != null
                                  ? DateFormatter.formatShortDate(
                                      latestProject.deadline!,
                                    )
                                  : 'Fleksibel',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              'Batas Waktu',
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Description Section
              const Text(
                'Deskripsi Proyek',
                style: AppTypography.headingMedium,
              ),
              const SizedBox(height: 8),
              Text(latestProject.description, style: AppTypography.bodyLarge),
              const SizedBox(height: 24),

              // Required Skills Section (Dynamic Remaining Roles)
              const Text(
                'Keahlian yang Dibutuhkan',
                style: AppTypography.headingMedium,
              ),
              const SizedBox(height: 8),
              if (latestProject.isFull || latestProject.remainingSlots <= 0)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    'Semua kebutuhan role posisi tim telah terpenuhi.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                )
              else if (latestProject.remainingRoleSlots.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    'Kebutuhan role spesifik belum tersedia.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: latestProject.remainingRoleSlots.entries.map((
                    entry,
                  ) {
                    final label = '${entry.key} (${entry.value} Orang)';
                    return SkillChip(label: label, isSelected: true);
                  }).toList(),
                ),
              const SizedBox(height: 24),

              // Joined Team Members Section
              Row(
                children: [
                  const Icon(
                    Icons.people_alt_rounded,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Anggota Tim yang Bergabung (${latestProject.members.length})',
                      style: AppTypography.headingMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (latestProject.members.isEmpty) ...[
                Card(
                  elevation: 0,
                  color: AppColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: AppColors.textMuted,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Belum ada anggota tim tambahan yang bergabung. Jadilah yang pertama!',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                ...latestProject.members.map((member) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: AppColors.secondary.withAlpha(40),
                        backgroundImage: (member.avatarUrl != null &&
                                member.avatarUrl!.isNotEmpty)
                            ? AppImageHelper.getImageProvider(member.avatarUrl)
                            : null,
                        child: (member.avatarUrl == null ||
                                member.avatarUrl!.isEmpty ||
                                AppImageHelper.getImageProvider(
                                      member.avatarUrl,
                                    ) ==
                                    null)
                            ? Text(
                                (member.studentName?.isNotEmpty == true)
                                    ? member.studentName![0]
                                    : 'A',
                                style: const TextStyle(
                                  color: AppColors.secondary,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),
                      title: Text(
                        member.studentName ?? 'Anggota Tim',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight.withAlpha(40),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                member.role,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      trailing: OutlinedButton(
                        key: Key('view_member_profile_${member.studentId}'),
                        onPressed: () => _navigateToProfile(
                          context,
                          member.studentId,
                          member.studentName,
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          minimumSize: const Size(0, 32),
                        ),
                        child: const Text(
                          'Lihat Profil',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  );
                }),
              ],
              const SizedBox(height: 24),

              // Target Programs & Cohorts Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.school_outlined,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Kriteria Kolaborator',
                              style: AppTypography.headingMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Target Program Studi:',
                        style: AppTypography.labelMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.project.targetPrograms.join(', '),
                        style: AppTypography.bodyMedium,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Target Tahun Angkatan:',
                        style: AppTypography.labelMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.project.targetCohorts
                            .map((c) => 'Angkatan $c')
                            .join(', '),
                        style: AppTypography.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomAction({
    required BuildContext context,
    required Project project,
    required String? currentStudentId,
    required bool hasSentRequest,
    required JoinRequest existingRequest,
  }) {
    if (hasSentRequest) {
      final isPending = existingRequest.isPending;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isPending
                  ? AppColors.primaryLight.withAlpha(50)
                  : (existingRequest.status == JoinRequestStatus.accepted
                        ? const Color(0xFFE8F5E9)
                        : const Color(0xFFFFEBEE)),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isPending
                      ? Icons.hourglass_top_rounded
                      : (existingRequest.status == JoinRequestStatus.accepted
                            ? Icons.check_circle_outline_rounded
                            : Icons.cancel_outlined),
                  size: 18,
                  color: isPending
                      ? AppColors.primary
                      : (existingRequest.status == JoinRequestStatus.accepted
                            ? const Color(0xFF2E7D32)
                            : const Color(0xFFC62828)),
                ),
                const SizedBox(width: 8),
                Text(
                  'Status Pengajuan: ${existingRequest.status.label}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (isPending) ...[
            const SizedBox(height: 10),
            AppButton(
              label: 'Batalkan Pengajuan',
              variant: AppButtonVariant.outline,
              onPressed: () =>
                  _handleCancelRequest(context, existingRequest.id),
            ),
          ],
        ],
      );
    }

    if (!project.isOpen) {
      return const AppButton(
        label: 'Lowongan Proyek Telah Ditutup',
        onPressed: null,
      );
    }

    if (project.isFull || project.remainingSlots <= 0) {
      return const AppButton(label: 'Kuota Tim Telah Penuh', onPressed: null);
    }

    if (project.availableRoles.isEmpty) {
      return const AppButton(
        label: 'Posisi Role Belum Tersedia',
        onPressed: null,
      );
    }

    return AppButton(
      label: 'Ajukan Minat Bergabung',
      icon: Icons.send_rounded,
      onPressed: () {
        if (currentStudentId != null) {
          _showApplyModal(context, currentStudentId, project);
        }
      },
    );
  }
}
