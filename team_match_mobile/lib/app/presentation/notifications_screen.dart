import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/state_views.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/competitions/domain/models/competition.dart';
import '../../features/competitions/domain/repositories/competition_repository.dart';
import '../../features/competitions/presentation/providers/competition_provider.dart';
import '../../features/competitions/presentation/widgets/competition_urgency_badge.dart';
import '../../features/competitions/presentation/widgets/deadline_countdown_banner.dart';
import '../../features/profile/presentation/providers/profile_provider.dart';
import '../../features/projects/domain/models/join_request.dart';
import '../../features/projects/domain/models/project_invitation.dart';
import '../../features/projects/presentation/providers/invitation_provider.dart';
import '../../features/projects/presentation/providers/project_provider.dart';
import '../../features/notifications/domain/models/app_notification.dart';
import '../../features/notifications/presentation/providers/notification_provider.dart';
import '../router.dart';

enum NotificationCategoryFilter {
  all,
  invitations,
  joinRequests,
  competitionReminders,
}

enum NotificationItemType { invitation, joinRequest, competitionReminder }

class UnifiedNotificationItem {
  final String id;
  final NotificationItemType type;
  final DateTime timestamp;
  final ProjectInvitation? invitation;
  final JoinRequest? joinRequest;
  final Competition? competition;
  final AppNotification? apiNotification;

  UnifiedNotificationItem({
    required this.id,
    required this.type,
    required this.timestamp,
    this.invitation,
    this.joinRequest,
    this.competition,
    this.apiNotification,
  });
}

/// Pusat Notifikasi Terpadu (Unified Timeline Feed & Filter Pills)
/// Menghilangkan sistem tab bergeser yang membingungkan dan menggantikannya
/// dengan linimasa terpadu vertikal yang intuitif, cepat, dan modern.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationCategoryFilter _selectedFilter = NotificationCategoryFilter.all;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final student = context.read<AuthProvider>().currentProfile;
    final studentId = student?.id ?? 'student-1';
    context.read<InvitationProvider>().fetchInvitations(studentId);
    context.read<ProjectProvider>().fetchIncomingJoinRequests(studentId);
    context.read<CompetitionProvider>().loadCompetitions();
    context.read<NotificationProvider>().fetchNotifications(studentId);
  }

  @override
  Widget build(BuildContext context) {
    final compProv = context.watch<CompetitionProvider>();
    final invProv = context.watch<InvitationProvider>();
    final projectProv = context.watch<ProjectProvider>();
    final profileProv = context.watch<ProfileProvider>();
    final notifProv = context.watch<NotificationProvider>();

    // Build unified list of all notifications sorted by time descending
    final List<UnifiedNotificationItem> allItems = [];

    // Prioritaskan notifikasi dari backend Laravel jika ada
    if (notifProv.notifications.isNotEmpty) {
      for (final n in notifProv.notifications) {
        NotificationItemType itemType = NotificationItemType.competitionReminder;
        if (n.category == 'invitation') {
          itemType = NotificationItemType.invitation;
        } else if (n.category == 'join_request') {
          itemType = NotificationItemType.joinRequest;
        }

        allItems.add(
          UnifiedNotificationItem(
            id: n.id,
            type: itemType,
            timestamp: n.createdAt,
            apiNotification: n,
          ),
        );
      }
    } else {
      // Fallback ke local provider items jika belum terhubung / test
      for (final inv in invProv.invitations) {
        allItems.add(
          UnifiedNotificationItem(
            id: 'inv_${inv.id}',
            type: NotificationItemType.invitation,
            timestamp: inv.createdAt,
            invitation: inv,
          ),
        );
      }

      for (final req in projectProv.incomingJoinRequests) {
        allItems.add(
          UnifiedNotificationItem(
            id: 'req_${req.id}',
            type: NotificationItemType.joinRequest,
            timestamp: req.createdAt,
            joinRequest: req,
          ),
        );
      }

      for (final comp in compProv.allCompetitions.where((c) => c.isReminderSet)) {
        allItems.add(
          UnifiedNotificationItem(
            id: 'comp_${comp.id}',
            type: NotificationItemType.competitionReminder,
            timestamp: comp.registrationDeadline,
            competition: comp,
          ),
        );
      }
    }

    // Urutkan berdasarkan waktu terbaru
    allItems.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    // Filter items based on active category
    final List<UnifiedNotificationItem> displayedItems;
    switch (_selectedFilter) {
      case NotificationCategoryFilter.all:
        displayedItems = allItems;
        break;
      case NotificationCategoryFilter.invitations:
        displayedItems = allItems
            .where((i) => i.type == NotificationItemType.invitation)
            .toList();
        break;
      case NotificationCategoryFilter.joinRequests:
        displayedItems = allItems
            .where((i) => i.type == NotificationItemType.joinRequest)
            .toList();
        break;
      case NotificationCategoryFilter.competitionReminders:
        displayedItems = allItems
            .where((i) => i.type == NotificationItemType.competitionReminder)
            .toList();
        break;
    }

    return Container(
      decoration: AppColors.atmosphericDecoration,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Pusat Notifikasi'),
        ),
        body: Column(
          children: [
            // Top Section: Urgent Competition Alert Banner
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: compProv.urgentCount > 0
                  ? DeadlineCountdownBanner(
                      urgentCount: compProv.urgentCount,
                      onViewUrgent: () {
                        compProv.setDeadlineFilter(DeadlineFilter.urgent);
                        Navigator.of(context).pushNamed(AppRoutes.competitions);
                      },
                    )
                  : Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(
                          color: Color(0xFFBFDBFE),
                          width: 1.1,
                        ),
                      ),
                      color: AppColors.surface,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight.withAlpha(40),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.emoji_events_outlined,
                                color: AppColors.primary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Pusat Informasi Lomba',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Tidak ada lomba yang mendesak dalam 7 hari ini.',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.of(
                                  context,
                                ).pushNamed(AppRoutes.competitions);
                              },
                              child: const Text('Katalog'),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),

            // Modern Unified Filter Chips Row (No awkward swipe gestures)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              clipBehavior: Clip.none,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _buildFilterPill(
                    key: const Key('filter_pill_all'),
                    label: 'Semua',
                    icon: Icons.notifications_active_outlined,
                    isSelected:
                        _selectedFilter == NotificationCategoryFilter.all,
                    count: allItems.length,
                    onTap: () {
                      setState(() {
                        _selectedFilter = NotificationCategoryFilter.all;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildFilterPill(
                    key: const Key('filter_pill_invitations'),
                    label: 'Undangan Bergabung',
                    icon: Icons.mail_outline_rounded,
                    isSelected:
                        _selectedFilter ==
                        NotificationCategoryFilter.invitations,
                    count: invProv.pendingCount,
                    onTap: () {
                      setState(() {
                        _selectedFilter =
                            NotificationCategoryFilter.invitations;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildFilterPill(
                    key: const Key('filter_pill_requests'),
                    label: 'Permintaan Bergabung',
                    icon: Icons.group_add_outlined,
                    isSelected:
                        _selectedFilter ==
                        NotificationCategoryFilter.joinRequests,
                    count: projectProv.incomingJoinRequests.length,
                    onTap: () {
                      setState(() {
                        _selectedFilter =
                            NotificationCategoryFilter.joinRequests;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildFilterPill(
                    key: const Key('filter_pill_reminders'),
                    label: 'Pengingat Lomba',
                    icon: Icons.timer_outlined,
                    isSelected:
                        _selectedFilter ==
                        NotificationCategoryFilter.competitionReminders,
                    count: compProv.activeReminders.length,
                    onTap: () {
                      setState(() {
                        _selectedFilter =
                            NotificationCategoryFilter.competitionReminders;
                      });
                    },
                  ),
                ],
              ),
            ),

            // Unified Notification Feed
            Expanded(
              child: displayedItems.isEmpty
                  ? _buildEmptyState(context, compProv)
                  : RefreshIndicator(
                      onRefresh: () async => _loadData(),
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                        itemCount: displayedItems.length,
                        itemBuilder: (context, index) {
                          final item = displayedItems[index];
                          if (item.apiNotification != null) {
                            return _buildApiNotificationCard(
                              context,
                              item.apiNotification!,
                              notifProv,
                            );
                          }
                          switch (item.type) {
                            case NotificationItemType.invitation:
                              return _buildInvitationCard(
                                context,
                                item.invitation!,
                              );
                            case NotificationItemType.joinRequest:
                              return _buildJoinRequestCard(
                                context,
                                item.joinRequest!,
                                profileProv,
                                projectProv,
                              );
                            case NotificationItemType.competitionReminder:
                              return _buildCompetitionReminderCard(
                                context,
                                item.competition!,
                                compProv,
                              );
                          }
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterPill({
    Key? key,
    required String label,
    required IconData icon,
    required bool isSelected,
    required int count,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7.5),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected ? AppColors.primary : const Color(0xFFBFDBFE),
            width: isSelected ? 1.2 : 1.1,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: AppColors.primary.withAlpha(50),
                blurRadius: 8,
                offset: const Offset(0, 3),
              )
            else
              BoxShadow(
                color: Colors.black.withAlpha(5),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? Colors.white : AppColors.primary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withAlpha(220)
                      : const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(999),
                  border: isSelected
                      ? null
                      : Border.all(color: const Color(0xFFBFDBFE), width: 0.8),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isSelected
                        ? AppColors.primary
                        : const Color(0xFF1D4ED8),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    CompetitionProvider compProv,
  ) {
    switch (_selectedFilter) {
      case NotificationCategoryFilter.invitations:
        return const EmptyView(
          icon: Icons.mail_outline_rounded,
          title: 'Belum Ada Undangan',
          message: 'Tidak ada notifikasi undangan bergabung baru untuk Anda.',
        );
      case NotificationCategoryFilter.joinRequests:
        return const EmptyView(
          icon: Icons.group_add_outlined,
          title: 'Belum Ada Permintaan',
          message:
              'Tidak ada pelamar yang mengajukan diri ke proyek Anda saat ini.',
        );
      case NotificationCategoryFilter.competitionReminders:
        return EmptyView(
          icon: Icons.timer_outlined,
          title: 'Belum Ada Pengingat',
          message:
              'Anda belum menyalakan pengingat deadline untuk lomba apa pun. Buka katalog lomba untuk memantau tenggat waktu.',
          actionLabel: 'Buka Katalog Lomba',
          onAction: () {
            Navigator.of(context).pushNamed(AppRoutes.competitions);
          },
        );
      case NotificationCategoryFilter.all:
        return const EmptyView(
          icon: Icons.notifications_none_rounded,
          title: 'Belum Ada Notifikasi',
          message:
              'Semua kabar terbaru terkait undangan proyek, permohonan pelamar, dan pengingat lomba akan dihimpun di sini.',
        );
    }
  }

  Widget _buildApiNotificationCard(
    BuildContext context,
    AppNotification notif,
    NotificationProvider notifProv,
  ) {
    final isUnread = !notif.isRead;
    final isSuccess = notif.type == 'success';
    final isWarning = notif.type == 'warning';

    return GestureDetector(
      onTap: () {
        if (isUnread) {
          notifProv.markAsRead(notif.id);
        }

        // Navigasi berdasarkan target
        final target = notif.data['target_tab']?.toString();
        if (target == 'invitations' || notif.category == 'invitation') {
          Navigator.of(context).pushNamed(AppRoutes.invitations);
        } else if (target == 'join-requests' || notif.category == 'join_request') {
          Navigator.of(context).pushNamed(AppRoutes.joinRequests);
        } else if (target == 'competitions' || notif.category == 'competition') {
          Navigator.of(context).pushNamed(AppRoutes.competitions);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isUnread ? const Color(0xFFF0F9FF) : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isUnread ? const Color(0xFF60A5FA) : const Color(0xFFE2E8F0),
            width: isUnread ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(isUnread ? 8 : 4),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isUnread)
              Container(
                height: 3,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF2563EB), Color(0xFF60A5FA)],
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isSuccess
                          ? const Color(0xFFDCFCE7)
                          : (isWarning ? const Color(0xFFFEF3C7) : const Color(0xFFEFF6FF)),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isSuccess
                          ? Icons.check_circle_outline_rounded
                          : (isWarning ? Icons.warning_amber_rounded : Icons.notifications_active_rounded),
                      color: isSuccess
                          ? const Color(0xFF16A34A)
                          : (isWarning ? const Color(0xFFD97706) : AppColors.primary),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                notif.title,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isUnread ? FontWeight.w800 : FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            if (isUnread) ...[
                              const SizedBox(width: 8),
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF2563EB),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          notif.message,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isUnread ? AppColors.textPrimary : AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          DateFormatter.formatRelative(notif.createdAt),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvitationCard(
    BuildContext context,
    ProjectInvitation inv,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFBFDBFE), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D4ED8).withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
          BoxShadow(
            color: Colors.black.withAlpha(4),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Accent Strip
          Container(
            height: 3,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2563EB), Color(0xFF60A5FA)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: const Color(0xFFBFDBFE),
                            width: 0.8,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.mail_outline_rounded,
                              size: 12,
                              color: Color(0xFF1D4ED8),
                            ),
                            SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                'Undangan Bergabung',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1D4ED8),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Color(0xFFEFF6FF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.mail_rounded,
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
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Diundang oleh: ${inv.inviterName} (${inv.roleOffered})',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    key: Key('btn_view_invitation_${inv.id}'),
                    onPressed: () {
                      Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.invitationDetail, arguments: inv);
                    },
                    icon: const Icon(Icons.open_in_new_rounded, size: 16),
                    label: const Text('Lihat Detail Undangan'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 44),
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJoinRequestCard(
    BuildContext context,
    JoinRequest req,
    ProfileProvider profileProv,
    ProjectProvider projectProv,
  ) {
    final applicant = profileProv.allProfiles
        .where((p) => p.id == req.studentId)
        .firstOrNull;
    final applicantName = applicant?.fullName ?? 'Mahasiswa Pelamar';

    final project = projectProv.findProjectById(req.projectId);
    final projectTitle = project?.title ?? 'Proyek #${req.projectId}';
    final role = req.roleApplied;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFBFDBFE), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D4ED8).withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
          BoxShadow(
            color: Colors.black.withAlpha(4),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Accent Strip
          Container(
            height: 3,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF059669), Color(0xFF34D399)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: const Color(0xFFA7F3D0),
                            width: 0.8,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.group_add_rounded,
                              size: 12,
                              color: Color(0xFF059669),
                            ),
                            SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                'Permintaan Bergabung',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF059669),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      DateFormatter.formatRelative(req.createdAt),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Color(0xFFECFDF5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person_add_alt_1_rounded,
                        color: Color(0xFF059669),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            applicantName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Melamar ke: $projectTitle ($role)',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (req.message.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Text(
                      '"${req.message}"',
                      style: const TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    key: Key('btn_view_request_${req.id}'),
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        AppRoutes.joinRequestDetail,
                        arguments: req,
                      );
                    },
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                    label: const Text('Lihat Detail Permintaan'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 44),
                      backgroundColor: const Color(0xFF059669),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompetitionReminderCard(
    BuildContext context,
    Competition comp,
    CompetitionProvider compProv,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: comp.isCritical
              ? AppColors.error.withValues(alpha: 0.5)
              : const Color(0xFFBFDBFE),
          width: comp.isCritical ? 1.4 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D4ED8).withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
          BoxShadow(
            color: Colors.black.withAlpha(4),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Accent Strip
          Container(
            height: 3,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: comp.isCritical
                    ? const [Color(0xFFDC2626), Color(0xFFF87171)]
                    : const [Color(0xFF2563EB), Color(0xFF60A5FA)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: const Color(0xFFBFDBFE),
                            width: 0.8,
                          ),
                        ),
                        child: Text(
                          comp.category,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1D4ED8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CompetitionUrgencyBadge(competition: comp),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: comp.isCritical
                            ? const Color(0xFFFEF2F2)
                            : const Color(0xFFEFF6FF),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.timer_outlined,
                        color: comp.isCritical
                            ? const Color(0xFFDC2626)
                            : AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            comp.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            comp.organizer,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFB7EBC5)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: 14,
                        color: Color(0xFF1B8A49),
                      ),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Jadwal Peringatan: H-7, H-3, H-1 Aktif',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1B8A49),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pushNamed(
                            AppRoutes.competitionDetail,
                            arguments: comp,
                          );
                        },
                        icon: const Icon(Icons.visibility_outlined, size: 15),
                        label: const Text(
                          'Rincian Lomba',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 40),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: Color(0xFFBFDBFE)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, 40),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          foregroundColor: AppColors.error,
                        ),
                        icon: const Icon(
                          Icons.notifications_off_outlined,
                          size: 15,
                        ),
                        label: const Text(
                          'Hapus Pengingat',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onPressed: () {
                          compProv.toggleReminder(comp.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Pengingat "${comp.title}" dinonaktifkan',
                              ),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
