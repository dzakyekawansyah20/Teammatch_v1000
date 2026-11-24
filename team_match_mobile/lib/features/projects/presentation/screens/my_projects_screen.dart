import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/data/mock_seed_data.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_smart_image.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../chat/presentation/providers/chat_provider.dart';
import '../../../profile/domain/models/student_profile.dart';
import '../../domain/models/project.dart';
import '../providers/project_provider.dart';

class MyProjectsScreen extends StatefulWidget {
  const MyProjectsScreen({super.key});

  @override
  State<MyProjectsScreen> createState() => _MyProjectsScreenState();
}

class _MyProjectsScreenState extends State<MyProjectsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _lastLoadedStudentId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final studentId = context.read<AuthProvider>().currentProfile?.id;
    if (studentId != null && studentId != _lastLoadedStudentId) {
      _lastLoadedStudentId = studentId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _loadData();
        }
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadData() {
    if (!mounted) return;
    final studentId = context.read<AuthProvider>().currentProfile?.id;
    if (studentId != null) {
      _lastLoadedStudentId = studentId;
      final projectProv = context.read<ProjectProvider>();
      projectProv.fetchUserProjects(studentId);
      projectProv.fetchIncomingJoinRequests(studentId);
    }
  }

  void _openChatWith(String targetStudentId) async {
    final currentStudentId = context.read<AuthProvider>().currentProfile?.id;
    if (currentStudentId != null) {
      await context.read<ChatProvider>().openChatWith(
        currentUserId: currentStudentId,
        otherUserId: targetStudentId,
      );
      if (mounted) {
        Navigator.of(context).pushNamed(AppRoutes.chatRoom);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final projectProv = context.watch<ProjectProvider>();
    final myProjects = projectProv.myProjects;
    final joinedProjects = projectProv.joinedProjects;

    return Container(
      decoration: AppColors.atmosphericDecoration,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            key: const Key('my_projects_back_button'),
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
          title: const Text('Proyek Saya'),
          actions: [
            IconButton(
              key: const Key('my_projects_create_button'),
              icon: const Icon(Icons.add_rounded),
              tooltip: 'Buat Proyek Baru',
              onPressed: () {
                Navigator.of(
                  context,
                ).pushNamed(AppRoutes.projectForm).then((_) => _loadData());
              },
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(
                key: const Key('tab_owned_projects'),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Inisiasi Saya (${myProjects.length})',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              Tab(
                key: const Key('tab_joined_projects'),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Proyek yang Diikuti (${joinedProjects.length})',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildOwnedProjectsTab(context),
            _buildJoinedProjectsTab(context),
          ],
        ),
      ),
    );
  }

  Widget _buildOwnedProjectsTab(BuildContext context) {
    final projectProv = context.watch<ProjectProvider>();
    final myProjects = projectProv.myProjects;

    if (myProjects.isEmpty) {
      return EmptyView(
        icon: Icons.folder_open_rounded,
        title: 'Belum Ada Proyek Inisiasi',
        message:
            'Anda belum membuat lowongan proyek PJBL. Inisiasi proyek baru dan rekrut rekan tim.',
        actionLabel: 'Buat Proyek Baru',
        onAction: () {
          Navigator.of(
            context,
          ).pushNamed(AppRoutes.projectForm).then((_) => _loadData());
        },
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _loadData(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: myProjects.length,
        itemBuilder: (context, index) {
          final p = myProjects[index];
          final pendingApplicants = projectProv.incomingJoinRequests
              .where((r) => r.projectId == p.id && r.isPending)
              .toList();

          return Card(
            key: Key('owned_project_card_${p.id}'),
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.border),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.of(context)
                    .pushNamed(AppRoutes.projectDetail, arguments: p)
                    .then((_) => _loadData());
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category & Status
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(20),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            p.category,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: p.isOpen
                                ? (p.isFull ? const Color(0xFFFEF3C7) : const Color(0xFFE8F5E9))
                                : const Color(0xFFFFEBEE),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            p.isOpen
                                ? (p.isFull ? 'Penuh' : 'Belum Penuh')
                                : p.status.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: p.isOpen
                                  ? (p.isFull ? const Color(0xFFD97706) : const Color(0xFF2E7D32))
                                  : const Color(0xFFC62828),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Title
                    Text(
                      p.title,
                      style: AppTypography.headingMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),

                    // Slots & Deadline row
                    Row(
                      children: [
                        const Icon(
                          Icons.people_alt_outlined,
                          size: 16,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${p.filledSlots}/${p.memberSlots} Anggota Terisi',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (p.deadline != null) ...[
                          const SizedBox(width: 14),
                          const Icon(
                            Icons.event_note_outlined,
                            size: 16,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            DateFormatter.formatShortDate(p.deadline!),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Members Joined Box
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant.withAlpha(50),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.border.withAlpha(60),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Anggota Tim Bergabung:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                '${p.members.length} Orang',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          if (p.members.isEmpty)
                            const Text(
                              'Belum ada anggota tim yang bergabung. Bagikan tautan proyek untuk mengundang rekan.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                                fontStyle: FontStyle.italic,
                              ),
                            )
                          else
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: p.members.map((m) {
                                return Chip(
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  avatar: CircleAvatar(
                                    backgroundColor: AppColors.primary,
                                    backgroundImage: (m.avatarUrl != null &&
                                            m.avatarUrl!.isNotEmpty)
                                        ? AppImageHelper.getImageProvider(
                                            m.avatarUrl,
                                          )
                                        : null,
                                    child: (m.avatarUrl == null ||
                                            m.avatarUrl!.isEmpty ||
                                            AppImageHelper.getImageProvider(
                                                  m.avatarUrl,
                                                ) ==
                                                null)
                                        ? Text(
                                            (m.studentName?.isNotEmpty == true)
                                                ? m.studentName![0]
                                                : 'A',
                                            style: const TextStyle(
                                              fontSize: 10,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          )
                                        : null,
                                  ),
                                  label: Text(
                                    '${m.studentName ?? 'Anggota'} (${m.role})',
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  backgroundColor: AppColors.surface,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                );
                              }).toList(),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Pending applicants banner shortcut
                    if (pendingApplicants.isNotEmpty) ...[
                      InkWell(
                        key: Key('pending_applicants_banner_${p.id}'),
                        onTap: () {
                          Navigator.of(context)
                              .pushNamed(AppRoutes.joinRequests)
                              .then((_) => _loadData());
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight.withAlpha(30),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.primaryLight),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.notifications_active_outlined,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${pendingApplicants.length} pelamar menunggu respon konfirmasi',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 12,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Tombol Rekomendasi Anggota Tim (SPK SAW)
                    ElevatedButton.icon(
                      key: Key('my_projects_btn_recommendations_${p.id}'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 38),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                      label: const Text(
                        'Lihat Rekomendasi Anggota',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context)
                            .pushNamed(AppRoutes.recommendations, arguments: p)
                            .then((_) => _loadData());
                      },
                    ),
                    const SizedBox(height: 8),

                    // Action buttons row
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            key: Key('btn_detail_project_${p.id}'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 36),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                            ),
                            icon: const Icon(
                              Icons.visibility_outlined,
                              size: 16,
                            ),
                            label: const Text(
                              'Detail Proyek',
                              style: TextStyle(fontSize: 12),
                            ),
                            onPressed: () {
                              Navigator.of(context)
                                  .pushNamed(
                                    AppRoutes.projectDetail,
                                    arguments: p,
                                  )
                                  .then((_) => _loadData());
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          key: Key('btn_edit_project_${p.id}'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          icon: const Icon(Icons.edit_outlined, size: 16),
                          label: const Text(
                            'Edit',
                            style: TextStyle(fontSize: 12),
                          ),
                          onPressed: () {
                            Navigator.of(context)
                                .pushNamed(AppRoutes.projectForm, arguments: p)
                                .then((_) => _loadData());
                          },
                        ),
                        const SizedBox(width: 4),
                        PopupMenuButton<String>(
                          onSelected: (val) async {
                            if (val == 'toggle_status') {
                              if (p.isOpen) {
                                final conf = await ConfirmDialog.show(
                                  context,
                                  title: 'Tutup Lowongan',
                                  message:
                                      'Apakah Anda yakin ingin menutup pendaftaran lowongan proyek ini?',
                                  confirmLabel: 'Tutup Lowongan',
                                );
                                if (conf == true && context.mounted) {
                                  await context
                                      .read<ProjectProvider>()
                                      .closeProject(p.id);
                                  _loadData();
                                }
                              }
                            } else if (val == 'delete') {
                              final conf = await ConfirmDialog.show(
                                context,
                                title: 'Hapus Proyek',
                                message:
                                    'Apakah Anda yakin ingin menghapus proyek ini?',
                                confirmLabel: 'Hapus',
                                isDestructive: true,
                              );
                              if (conf == true && context.mounted) {
                                await context
                                    .read<ProjectProvider>()
                                    .deleteProject(p.id);
                                _loadData();
                              }
                            }
                          },
                          itemBuilder: (ctx) => [
                            if (p.isOpen)
                              const PopupMenuItem(
                                value: 'toggle_status',
                                child: Row(
                                  children: [
                                    Icon(Icons.lock_outline_rounded, size: 16),
                                    SizedBox(width: 8),
                                    Text(
                                      'Tutup Lowongan',
                                      style: TextStyle(fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_outline_rounded,
                                    size: 16,
                                    color: AppColors.error,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Hapus Proyek',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppColors.error,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildJoinedProjectsTab(BuildContext context) {
    final currentStudentId = context.watch<AuthProvider>().currentProfile?.id;
    final projectProv = context.watch<ProjectProvider>();
    final joinedProjects = projectProv.joinedProjects;

    if (joinedProjects.isEmpty) {
      return EmptyView(
        icon: Icons.group_work_outlined,
        title: 'Belum Mengikuti Proyek',
        message:
            'Anda belum bergabung dalam proyek tim manapun. Cari dan ajukan minat bergabung ke proyek yang sesuai di menu Jelajah.',
        actionLabel: 'Jelajah Lowongan Proyek',
        onAction: () {
          Navigator.of(context).pushNamed(AppRoutes.mainShell);
        },
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _loadData(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: joinedProjects.length,
        itemBuilder: (context, index) {
          final p = joinedProjects[index];
          final myMemberEntry = p.members.firstWhere(
            (m) => m.studentId == currentStudentId,
            orElse: () => ProjectMember(
              studentId: currentStudentId ?? '',
              role: 'Anggota Tim',
              joinedAt: DateTime.now(),
            ),
          );

          final ownerProfile = MockSeedData.seedProfiles.firstWhere(
            (s) => s.id == p.ownerId,
            orElse: () => StudentProfile(
              id: p.ownerId,
              fullName: 'Ketua Tim',
              studentNumberMock: '-',
              studyProgram: 'Teknik Informatika',
              cohortYear: 2022,
              bio: '',
              skills: const [],
              interests: const [],
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );

          final otherMembers = p.members
              .where((m) => m.studentId != currentStudentId)
              .toList();

          return Card(
            key: Key('joined_project_card_${p.id}'),
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.border),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.of(context)
                    .pushNamed(AppRoutes.projectDetail, arguments: p)
                    .then((_) => _loadData());
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(20),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            p.category,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Anggota Tim Aktif',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2E7D32),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Project Title
                    Text(
                      p.title,
                      style: AppTypography.headingMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),

                    // Ketua Proyek
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: AppColors.secondary.withAlpha(30),
                          backgroundImage: (ownerProfile.avatarUrl != null &&
                                  ownerProfile.avatarUrl!.isNotEmpty)
                              ? AppImageHelper.getImageProvider(
                                  ownerProfile.avatarUrl,
                                )
                              : null,
                          child: (ownerProfile.avatarUrl == null ||
                                  ownerProfile.avatarUrl!.isEmpty ||
                                  AppImageHelper.getImageProvider(
                                        ownerProfile.avatarUrl,
                                      ) ==
                                      null)
                              ? Text(
                                  ownerProfile.fullName.isNotEmpty
                                      ? ownerProfile.fullName[0]
                                      : 'K',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.secondary,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Ketua: ${ownerProfile.fullName}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Highlight Peran Pengguna
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight.withAlpha(30),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.primaryLight.withAlpha(60),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.workspace_premium_rounded,
                            color: AppColors.primary,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Peran / Posisi Anda:',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                Text(
                                  myMemberEntry.role,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Rekan Tim Lain
                    if (otherMembers.isNotEmpty) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.group_outlined,
                              size: 16,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Rekan Tim: ${otherMembers.map((m) => '${m.studentName ?? 'Anggota'} (${m.role})').join(', ')}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            key: Key('btn_detail_joined_${p.id}'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 36),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                            ),
                            icon: const Icon(
                              Icons.visibility_outlined,
                              size: 16,
                            ),
                            label: const Text(
                              'Detail Proyek',
                              style: TextStyle(fontSize: 12),
                            ),
                            onPressed: () {
                              Navigator.of(context)
                                  .pushNamed(
                                    AppRoutes.projectDetail,
                                    arguments: p,
                                  )
                                  .then((_) => _loadData());
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          key: Key('btn_chat_leader_${p.id}'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            minimumSize: const Size(0, 36),
                          ),
                          icon: const Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 16,
                          ),
                          label: const Text(
                            'Chat Ketua',
                            style: TextStyle(fontSize: 12),
                          ),
                          onPressed: () => _openChatWith(p.ownerId),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          key: Key('btn_leave_project_${p.id}'),
                          tooltip: 'Keluar dari Tim',
                          icon: const Icon(
                            Icons.exit_to_app_rounded,
                            color: AppColors.error,
                            size: 20,
                          ),
                          onPressed: () async {
                            final confirmed = await ConfirmDialog.show(
                              context,
                              title: 'Keluar dari Tim Proyek',
                              message:
                                  'Apakah Anda yakin ingin keluar dari tim proyek "${p.title}"? Posisi role ${myMemberEntry.role} akan dikosongkan kembali untuk pelamar lain.',
                              confirmLabel: 'Ya, Keluar',
                              isDestructive: true,
                            );
                            if (confirmed == true && context.mounted) {
                              final success = await context
                                  .read<ProjectProvider>()
                                  .leaveProject(
                                    projectId: p.id,
                                    studentId: currentStudentId ?? '',
                                  );
                              if (context.mounted && success) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Anda telah keluar dari tim proyek "${p.title}".',
                                    ),
                                    backgroundColor: AppColors.textPrimary,
                                  ),
                                );
                                _loadData();
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
