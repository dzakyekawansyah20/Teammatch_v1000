import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../chat/presentation/providers/chat_provider.dart';
import '../../../profile/domain/models/student_profile.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../domain/models/project_invitation.dart';
import '../providers/invitation_provider.dart';

class InvitationsScreen extends StatefulWidget {
  const InvitationsScreen({super.key});

  @override
  State<InvitationsScreen> createState() => _InvitationsScreenState();
}

class _InvitationsScreenState extends State<InvitationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInvitations();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadInvitations() {
    final student = context.read<AuthProvider>().currentProfile;
    final studentId = student?.id ?? 'student-1';
    final invProv = context.read<InvitationProvider>();
    invProv.fetchInvitations(studentId);
    invProv.fetchSentInvitations(studentId);
  }

  Future<void> _showDeclineIncomingDialog(ProjectInvitation inv) async {
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Tolak Undangan',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tolak tawaran bergabung ke proyek "${inv.projectTitle}"?'),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'Alasan penolakan (opsional)...',
                border: OutlineInputBorder(),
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
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Tolak'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final reason = reasonController.text.trim();
      final ok = await context.read<InvitationProvider>().respondInvitation(
        inv.id,
        InvitationStatus.declined,
        declineReason: reason.isNotEmpty ? reason : null,
      );
      if (ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Undangan berhasil ditolak.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _acceptIncoming(ProjectInvitation inv) async {
    final ok = await context.read<InvitationProvider>().respondInvitation(
      inv.id,
      InvitationStatus.accepted,
    );
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Selamat! Anda telah bergabung di "${inv.projectTitle}".'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  void _openChatWith(String otherUserId, {String? defaultName}) async {
    final authProvider = context.read<AuthProvider>();
    final currentStudent = authProvider.currentProfile;

    if (currentStudent != null) {
      final profileProv = context.read<ProfileProvider>();
      final otherProfile = profileProv.allProfiles
          .where((p) => p.id == otherUserId)
          .firstOrNull;

      await context.read<ChatProvider>().openChatWith(
        currentUserId: currentStudent.id,
        otherUserId: otherUserId,
      );
      if (mounted) {
        Navigator.of(context).pushNamed(
          AppRoutes.chatRoom,
          arguments:
              otherProfile ??
              StudentProfile(
                id: otherUserId,
                fullName: defaultName ?? 'Mahasiswa',
                studentNumberMock: '220101000',
                studyProgram: 'Teknologi Informasi',
                cohortYear: 2022,
                bio: 'Mahasiswa aktif berkolaborasi pada proyek tim.',
                skills: const ['Kolaborator'],
                interests: const ['PJBL'],
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              ),
        );
      }
    }
  }

  void _openProfile(String studentId, {String? defaultName}) {
    final profileProv = context.read<ProfileProvider>();
    final profile = profileProv.allProfiles
        .where((p) => p.id == studentId)
        .firstOrNull;

    if (profile != null) {
      Navigator.of(
        context,
      ).pushNamed(AppRoutes.candidateProfile, arguments: profile);
    } else {
      final fallbackProfile = StudentProfile(
        id: studentId,
        fullName: defaultName ?? 'Mahasiswa',
        studentNumberMock: '220101099',
        studyProgram: 'Teknik Informatika',
        cohortYear: 2022,
        bio: 'Profil mahasiswa anggota tim.',
        skills: const ['Flutter', 'Teamwork'],
        interests: const ['PJBL', 'Mobile Development'],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      Navigator.of(
        context,
      ).pushNamed(AppRoutes.candidateProfile, arguments: fallbackProfile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final invProv = context.watch<InvitationProvider>();

    return Container(
      decoration: AppColors.atmosphericDecoration,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            key: const Key('invitations_back_button'),
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.mainShell,
                  (route) => false,
                );
              }
            },
          ),
          title: const Text('Undangan Bergabung'),
        ),
        body: Column(
          children: [
            // Segmented TabBar
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border, width: 1.0),
                boxShadow: AppColors.subtleShadow,
              ),
              child: TabBar(
                controller: _tabController,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textMuted,
                indicator: BoxDecoration(
                  color: AppColors.primaryPale,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primaryLight, width: 1.0),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                tabs: [
                  Tab(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.inbox_rounded, size: 16),
                          const SizedBox(width: 6),
                          const Text(
                            'Undangan Masuk',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          if (invProv.pendingCount > 0) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${invProv.pendingCount}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Tab(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.outbox_rounded, size: 16),
                          const SizedBox(width: 6),
                          const Text(
                            'Undangan Keluar',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          if (invProv.sentInvitations.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.secondary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${invProv.sentInvitations.length}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // TabBar Views
            Expanded(
              child: invProv.isLoading
                  ? const LoadingView(message: 'Memuat daftar undangan...')
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _buildIncomingInvitationsTab(context, invProv),
                        _buildSentInvitationsTab(context, invProv),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // TAB 1: Undangan Masuk
  Widget _buildIncomingInvitationsTab(
    BuildContext context,
    InvitationProvider invProv,
  ) {
    final invitations = invProv.invitations;

    if (invitations.isEmpty) {
      return EmptyView(
        icon: Icons.mark_email_read_outlined,
        title: 'Belum Ada Undangan Masuk',
        message:
            'Anda belum menerima undangan bergabung dari pemilik proyek manapun.',
        actionLabel: 'Jelajah Lowongan Proyek',
        onAction: () => Navigator.of(context).pop(),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      itemCount: invitations.length,
      itemBuilder: (context, index) {
        final inv = invitations[index];
        final isPending = inv.isPending;

        return Card(
          margin: const EdgeInsets.only(bottom: 14.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: isPending ? AppColors.primaryLight : AppColors.border,
              width: 1.2,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Project & Role
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: AppColors.primaryPale,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.mail_outline_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            inv.projectTitle,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Role ditawarkan: ${inv.roleOffered}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildStatusChip(inv.status),
                  ],
                ),
                const SizedBox(height: 12),

                // Inviter Info & Date
                Row(
                  children: [
                    const Icon(
                      Icons.person_outline_rounded,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Pengundang: ${inv.inviterName}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textMuted,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      DateFormatter.formatRelative(inv.createdAt),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Invitation Message
                if (inv.message.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      '"${inv.message}"',
                      style: const TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: AppColors.textPrimary,
                        height: 1.35,
                      ),
                    ),
                  ),

                // Rejection Reason Box (if declined)
                if (inv.status == InvitationStatus.declined &&
                    inv.declineReason != null &&
                    inv.declineReason!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Text(
                      'Alasan menolak: ${inv.declineReason}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),

                if (isPending) ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: Key('btn_decline_inv_${inv.id}'),
                          onPressed: () => _showDeclineIncomingDialog(inv),
                          icon: const Icon(Icons.close_rounded, size: 16, color: AppColors.error),
                          label: const Text('Tolak', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 40),
                            side: const BorderSide(color: Color(0xFFFECACA)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          key: Key('btn_accept_inv_${inv.id}'),
                          onPressed: () => _acceptIncoming(inv),
                          icon: const Icon(Icons.check_rounded, size: 16),
                          label: const Text('Terima', style: TextStyle(fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 40),
                            backgroundColor: AppColors.success,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],

                // Tombol Lihat Detail Undangan
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    key: Key('btn_view_invitation_detail_${inv.id}'),
                    onPressed: () {
                      Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.invitationDetail, arguments: inv);
                    },
                    icon: const Icon(Icons.visibility_outlined, size: 16),
                    label: const Text('Lihat Detail Undangan'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // TAB 2: Undangan Keluar
  Widget _buildSentInvitationsTab(
    BuildContext context,
    InvitationProvider invProv,
  ) {
    final sentList = invProv.sentInvitations;

    if (sentList.isEmpty) {
      return EmptyView(
        icon: Icons.outbox_rounded,
        title: 'Belum Ada Undangan Keluar',
        message:
            'Anda belum mengajukan undangan bergabung ke mahasiswa lain untuk proyek Anda.',
        actionLabel: 'Cari Mahasiswa Rekomendasi',
        onAction: () => Navigator.of(context).pop(),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      itemCount: sentList.length,
      itemBuilder: (context, index) {
        final inv = sentList[index];
        final invitedName = inv.invitedStudentName;

        return Card(
          margin: const EdgeInsets.only(bottom: 14.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.border, width: 1.0),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Project & Status
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF3E8FF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        color: Color(0xFF7E22CE),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            inv.projectTitle,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Undangan kepada: $invitedName',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Role ditawarkan: ${inv.roleOffered}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildStatusChip(inv.status),
                  ],
                ),
                const SizedBox(height: 10),

                // Sent date
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 15,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Dikirim ${DateFormatter.formatRelative(inv.createdAt)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),

                // Rejection reason note if declined
                if (inv.status == InvitationStatus.declined &&
                    inv.declineReason != null &&
                    inv.declineReason!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 15,
                          color: AppColors.error,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Alasan ditolak: ${inv.declineReason}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),

                // Buttons: Chat & Lihat Profil
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: Key('chat_sent_${inv.id}'),
                        onPressed: () => _openChatWith(
                          inv.invitedStudentId,
                          defaultName: invitedName,
                        ),
                        icon: const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 15,
                        ),
                        label: const Text('Chat'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 38),
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        key: Key('profile_sent_${inv.id}'),
                        onPressed: () => _openProfile(
                          inv.invitedStudentId,
                          defaultName: invitedName,
                        ),
                        icon: const Icon(
                          Icons.person_outline_rounded,
                          size: 15,
                        ),
                        label: const Text('Lihat Profil'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 38),
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),

                if (inv.status == InvitationStatus.pending) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      key: Key('btn_cancel_invitation_${inv.id}'),
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final invProvider = context.read<InvitationProvider>();
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            title: const Text(
                              'Batalkan Undangan',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            content: Text(
                              'Tarik kembali tawaran undangan untuk $invitedName?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(false),
                                child: const Text('Kembali'),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.error,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () => Navigator.of(ctx).pop(true),
                                child: const Text('Ya, Batalkan'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true && mounted) {
                          final ok = await invProvider.cancelInvitation(inv.id);
                          if (ok && mounted) {
                            messenger.showSnackBar(
                              const SnackBar(
                                content: Text('Undangan berhasil dibatalkan.'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          }
                        }
                      },
                      icon: const Icon(
                        Icons.cancel_outlined,
                        size: 15,
                        color: AppColors.error,
                      ),
                      label: const Text(
                        'Batalkan Undangan',
                        style: TextStyle(color: AppColors.error, fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        side: const BorderSide(color: Color(0xFFFECACA)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusChip(InvitationStatus status) {
    Color bg;
    Color textColor;
    String label = status.label;

    switch (status) {
      case InvitationStatus.pending:
        bg = const Color(0xFFFEF3C7);
        textColor = const Color(0xFF92400E);
        break;
      case InvitationStatus.accepted:
        bg = AppColors.success.withValues(alpha: 0.15);
        textColor = AppColors.success;
        break;
      case InvitationStatus.declined:
        bg = AppColors.error.withValues(alpha: 0.15);
        textColor = AppColors.error;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }
}
