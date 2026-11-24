import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/skill_chip.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../chat/presentation/providers/chat_provider.dart';
import '../../../profile/domain/models/student_profile.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../domain/models/project.dart';
import '../../domain/models/project_invitation.dart';
import '../providers/invitation_provider.dart';
import '../providers/project_provider.dart';

class InvitationDetailScreen extends StatefulWidget {
  final ProjectInvitation invitation;

  const InvitationDetailScreen({super.key, required this.invitation});

  @override
  State<InvitationDetailScreen> createState() => _InvitationDetailScreenState();
}

class _InvitationDetailScreenState extends State<InvitationDetailScreen> {
  late ProjectInvitation _currentInvitation;

  @override
  void initState() {
    super.initState();
    _currentInvitation = widget.invitation;
  }

  void _openChatWith(
    BuildContext context,
    String otherUserId, {
    String? defaultName,
  }) async {
    final currentStudent = context.read<AuthProvider>().currentProfile;
    if (currentStudent != null) {
      final profileProv = context.read<ProfileProvider>();
      final otherProfile = profileProv.allProfiles
          .where((p) => p.id == otherUserId)
          .firstOrNull;

      await context.read<ChatProvider>().openChatWith(
        currentUserId: currentStudent.id,
        otherUserId: otherUserId,
      );
      if (context.mounted) {
        Navigator.of(context).pushNamed(
          AppRoutes.chatRoom,
          arguments:
              otherProfile ??
              StudentProfile(
                id: otherUserId,
                fullName: defaultName ?? 'Pengundang Proyek',
                studentNumberMock: '220101000',
                studyProgram: 'Teknologi Informasi',
                cohortYear: 2022,
                bio: 'Inisiator proyek PJBL.',
                skills: const ['Kolaborator'],
                interests: const ['PJBL'],
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              ),
        );
      }
    }
  }

  Future<void> _showDeclineDialog() async {
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.cancel_outlined, color: AppColors.error, size: 22),
            SizedBox(width: 8),
            Text(
              'Tolak Undangan',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Apakah Anda yakin ingin menolak undangan bergabung ke proyek "${_currentInvitation.projectTitle}"?',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: reasonController,
              maxLines: 3,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Tulis alasan menolak (opsional)...',
                hintStyle: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Ya, Tolak'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!mounted) return;

    final reason = reasonController.text.trim();
    final success = await context.read<InvitationProvider>().respondInvitation(
      _currentInvitation.id,
      InvitationStatus.declined,
      declineReason: reason.isNotEmpty ? reason : null,
    );

    if (!mounted) return;

    if (success) {
      setState(() {
        _currentInvitation = ProjectInvitation(
          id: _currentInvitation.id,
          projectId: _currentInvitation.projectId,
          projectTitle: _currentInvitation.projectTitle,
          inviterStudentId: _currentInvitation.inviterStudentId,
          inviterName: _currentInvitation.inviterName,
          invitedStudentId: _currentInvitation.invitedStudentId,
          invitedStudentName: _currentInvitation.invitedStudentName,
          roleOffered: _currentInvitation.roleOffered,
          message: _currentInvitation.message,
          status: InvitationStatus.declined,
          declineReason: reason.isNotEmpty ? reason : null,
          createdAt: _currentInvitation.createdAt,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Undangan berhasil ditolak.'),
          backgroundColor: AppColors.textPrimary,
        ),
      );
    }
  }

  Future<void> _showAcceptDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(
              Icons.check_circle_outline_rounded,
              color: AppColors.success,
              size: 22,
            ),
            SizedBox(width: 8),
            Text(
              'Terima Undangan',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
        content: Text(
          'Apakah Anda yakin ingin menerima undangan bergabung ke proyek "${_currentInvitation.projectTitle}" sebagai ${_currentInvitation.roleOffered}?',
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textPrimary,
            height: 1.35,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Ya, Terima'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!mounted) return;

    final success = await context.read<InvitationProvider>().respondInvitation(
      _currentInvitation.id,
      InvitationStatus.accepted,
    );

    if (!mounted) return;

    if (success) {
      setState(() {
        _currentInvitation = ProjectInvitation(
          id: _currentInvitation.id,
          projectId: _currentInvitation.projectId,
          projectTitle: _currentInvitation.projectTitle,
          inviterStudentId: _currentInvitation.inviterStudentId,
          inviterName: _currentInvitation.inviterName,
          invitedStudentId: _currentInvitation.invitedStudentId,
          invitedStudentName: _currentInvitation.invitedStudentName,
          roleOffered: _currentInvitation.roleOffered,
          message: _currentInvitation.message,
          status: InvitationStatus.accepted,
          declineReason: _currentInvitation.declineReason,
          createdAt: _currentInvitation.createdAt,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Selamat! Anda telah bergabung ke proyek "${_currentInvitation.projectTitle}".',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Widget _buildStatusBadge(InvitationStatus status) {
    Color bg;
    Color fg;
    String label;
    IconData icon;

    switch (status) {
      case InvitationStatus.pending:
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFD97706);
        label = 'Menunggu Respon';
        icon = Icons.schedule_rounded;
        break;
      case InvitationStatus.accepted:
        bg = AppColors.successLight;
        fg = AppColors.success;
        label = 'Diterima';
        icon = Icons.check_circle_outline_rounded;
        break;
      case InvitationStatus.declined:
        bg = AppColors.errorLight;
        fg = AppColors.error;
        label = 'Ditolak';
        icon = Icons.cancel_outlined;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final projectProv = context.watch<ProjectProvider>();
    final project = projectProv.findProjectById(_currentInvitation.projectId);

    final projectTitle = project?.title ?? _currentInvitation.projectTitle;

    return Container(
      decoration: AppColors.atmosphericDecoration,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Detail Undangan Bergabung'),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            // 1. Kartu Informasi Undangan & Pengundang
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: AppColors.border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: AppColors.primaryPale,
                          child: Text(
                            _currentInvitation.inviterName.isNotEmpty
                                ? _currentInvitation.inviterName[0]
                                      .toUpperCase()
                                : 'P',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _currentInvitation.inviterName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Inisiator / Pengundang Proyek',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryPale,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: AppColors.primaryLight,
                                  ),
                                ),
                                child: Text(
                                  'Ditawarkan: ${_currentInvitation.roleOffered}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        _buildStatusBadge(_currentInvitation.status),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 14,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Diundang ${DateFormatter.formatRelative(_currentInvitation.createdAt)}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Pesan undangan
                    if (_currentInvitation.message.isNotEmpty) ...[
                      const Text(
                        'Pesan Pengundang:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          '"${_currentInvitation.message}"',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontStyle: FontStyle.italic,
                            color: AppColors.textPrimary,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],

                    // Alasan menolak jika ditolak
                    if (_currentInvitation.status ==
                            InvitationStatus.declined &&
                        _currentInvitation.declineReason != null &&
                        _currentInvitation.declineReason!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.errorLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Alasan Menolak: ${_currentInvitation.declineReason}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2. Section Detail Proyek PJBL (seperti di Jelajah)
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: AppColors.border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryPale,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            project?.category ?? 'PJBL',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: (project?.status == ProjectStatus.open)
                                ? (project?.isFull == true ? const Color(0xFFFEF3C7) : AppColors.successLight)
                                : AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            (project?.status == ProjectStatus.open)
                                ? (project?.isFull == true ? 'Penuh' : 'Lowongan Buka')
                                : 'Ditutup',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: (project?.status == ProjectStatus.open)
                                  ? (project?.isFull == true ? const Color(0xFF92400E) : AppColors.success)
                                  : AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      projectTitle,
                      style: AppTypography.headingMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Deskripsi Proyek',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      project?.description ??
                          'Deskripsi proyek tim terpadu PJBL.',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Keahlian yang Dibutuhkan
                    if (project != null &&
                        project.requiredSkills.isNotEmpty) ...[
                      const Text(
                        'Keahlian yang Dibutuhkan',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: project.requiredSkills.map((skill) {
                          return SkillChip(label: skill);
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Kebutuhan Tim & Kuota
                    if (project != null) ...[
                      const Text(
                        'Kebutuhan Posisi & Tim',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.group_outlined,
                            size: 16,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Kuota: ${project.filledSlots} / ${project.memberSlots} Anggota Terisi',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),

        // Sticky Bottom Action Bar
        bottomNavigationBar: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Tombol Chat Pengundang
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    key: const Key('btn_chat_inviter_detail'),
                    onPressed: () => _openChatWith(
                      context,
                      _currentInvitation.inviterStudentId,
                      defaultName: _currentInvitation.inviterName,
                    ),
                    icon: const Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 16,
                    ),
                    label: Text('Chat ${_currentInvitation.inviterName}'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                // Tombol Tolak & Terima jika masih pending
                if (_currentInvitation.isPending) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          key: const Key('btn_decline_invitation_detail'),
                          onPressed: () => _showDeclineDialog(),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 44),
                            foregroundColor: AppColors.error,
                            side: const BorderSide(color: AppColors.error),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Tolak',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          key: const Key('btn_accept_invitation_detail'),
                          onPressed: () => _showAcceptDialog(),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 44),
                            backgroundColor: AppColors.success,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Terima',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
