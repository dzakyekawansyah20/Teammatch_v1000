import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_smart_image.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../profile/domain/models/student_profile.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../domain/models/conversation.dart';
import '../../domain/models/message.dart';
import '../providers/chat_provider.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  String? _lastLoadedStudentId;
  String _selectedFilter = 'all'; // 'all', 'pinned', 'unread'
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadConversationsIfNeeded(force: true);
    });

    // Polling sinkronisasi dua arah setiap 3 detik untuk Inbox agar pesan baru dari Laravel otomatis muncul
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (mounted) {
        _loadConversationsIfNeeded(force: true);
      }
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
    _searchController.dispose();
    super.dispose();
  }

  void _loadConversationsIfNeeded({bool force = false}) {
    if (!mounted) return;
    final authProv = context.read<AuthProvider>();
    final studentId = authProv.currentProfile?.id ?? authProv.currentUser?.id;
    if (studentId != null && (force || _lastLoadedStudentId != studentId)) {
      _lastLoadedStudentId = studentId;
      context.read<ChatProvider>().loadConversations(studentId);
    }
  }

  String _formatTime(DateTime dateTime) {
    final localTime = dateTime.toLocal();
    final now = DateTime.now();
    final diff = now.difference(localTime);

    if (diff.inDays == 0 && localTime.day == now.day) {
      final hour = localTime.hour.toString().padLeft(2, '0');
      final minute = localTime.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    } else if (diff.inDays <= 1 &&
        localTime.day == now.subtract(const Duration(days: 1)).day) {
      return 'Kemarin';
    } else {
      final day = localTime.day.toString().padLeft(2, '0');
      final month = localTime.month.toString().padLeft(2, '0');
      return '$day/$month';
    }
  }

  StudentProfile? _findPartnerProfile(
    Conversation conv,
    String currentUserId,
    List<StudentProfile> allProfiles,
  ) {
    final cleanCurrent = currentUserId.replaceAll(RegExp(r'[^0-9]'), '');
    final partnerId = conv.participantIds.firstWhere(
      (id) =>
          id != currentUserId &&
          id.replaceAll(RegExp(r'[^0-9]'), '') != cleanCurrent,
      orElse: () => '',
    );
    try {
      final cleanPartner = partnerId.replaceAll(RegExp(r'[^0-9]'), '');
      return allProfiles.firstWhere(
        (p) =>
            p.id == partnerId ||
            (cleanPartner.isNotEmpty &&
                p.id.replaceAll(RegExp(r'[^0-9]'), '') == cleanPartner),
      );
    } catch (_) {
      if (conv.partner != null) {
        return StudentProfile.fromApiJson(conv.partner!);
      }
      return null;
    }
  }

  void _openChatRoom(Conversation conv, StudentProfile? partner) async {
    final chatProv = context.read<ChatProvider>();
    await chatProv.selectConversation(conv);
    if (!mounted) return;

    await Navigator.of(
      context,
    ).pushNamed(AppRoutes.chatRoom, arguments: partner);

    if (!mounted) return;
    final authProv = context.read<AuthProvider>();
    final studentId = authProv.currentProfile?.id ?? authProv.currentUser?.id;
    if (studentId != null) {
      chatProv.loadConversations(studentId);
    }
  }

  void _showConversationActionSheet(
    BuildContext context,
    Conversation conv,
    String displayName,
  ) {
    final chatProv = context.read<ChatProvider>();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        displayName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 16),
              ListTile(
                key: const Key('action_pin_conversation'),
                leading: Icon(
                  conv.isPinned
                      ? Icons.push_pin_outlined
                      : Icons.push_pin_rounded,
                  color: AppColors.primary,
                ),
                title: Text(
                  conv.isPinned
                      ? 'Lepas Sematan (Unpin)'
                      : 'Sematkan Obrolan (Pin)',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  conv.isPinned
                      ? 'Kembalikan percakapan ke urutan normal'
                      : 'Tampilkan percakapan selalu di posisi paling atas',
                  style: const TextStyle(fontSize: 12),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  chatProv.togglePin(conv.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        conv.isPinned
                            ? 'Percakapan berhasil dilepas dari sematan'
                            : 'Percakapan berhasil disematkan di atas',
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
              ),
              ListTile(
                key: const Key('action_delete_conversation'),
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.error,
                ),
                title: const Text(
                  'Hapus Percakapan',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                  ),
                ),
                subtitle: const Text(
                  'Hapus riwayat obrolan ini dari daftar',
                  style: TextStyle(fontSize: 12),
                ),
                onTap: () async {
                  Navigator.pop(ctx);
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (dCtx) => AlertDialog(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      title: const Text('Hapus Percakapan?'),
                      content: Text(
                        'Apakah Anda yakin ingin menghapus seluruh riwayat percakapan dengan "$displayName"?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dCtx, false),
                          child: const Text('Batal'),
                        ),
                        ElevatedButton(
                          key: const Key('btn_confirm_delete_chat'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.error,
                            foregroundColor: Colors.white,
                            shape: const StadiumBorder(),
                          ),
                          onPressed: () => Navigator.pop(dCtx, true),
                          child: const Text('Hapus'),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    await chatProv.deleteConversation(conv.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Percakapan berhasil dihapus'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String id, String label, {int badgeCount = 0}) {
    final isSelected = _selectedFilter == id;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key('filter_chat_$id'),
        onTap: () => setState(() => _selectedFilter = id),
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isSelected ? AppColors.primary : const Color(0xFFBFDBFE),
              width: 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected ? Colors.white : const Color(0xFF1D4ED8),
                ),
              ),
              if (badgeCount > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white : AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    badgeCount > 9 ? '9+' : '$badgeCount',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? AppColors.primary : Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProv = context.watch<AuthProvider>();
    final chatProv = context.watch<ChatProvider>();
    final profileProv = context.watch<ProfileProvider>();
    final currentStudentId =
        authProv.currentProfile?.id ?? authProv.currentUser?.id;

    if (currentStudentId != null && _lastLoadedStudentId != currentStudentId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadConversationsIfNeeded(force: true);
      });
    }

    final allConversations = chatProv.sortedConversations;
    final totalUnread = allConversations.where((c) => c.unreadCount > 0).length;

    // Filter conversations
    final filteredConversations = allConversations.where((conv) {
      // 1. Filter Category
      if (_selectedFilter == 'pinned' && (!conv.isPinned || conv.isGroup)) {
        return false;
      }
      if (_selectedFilter == 'unread' && conv.unreadCount <= 0) {
        return false;
      }

      // 2. Filter Search Query
      if (_searchQuery.trim().isNotEmpty) {
        final query = _searchQuery.trim().toLowerCase();
        final currentUserId = currentStudentId ?? '';
        final partner = _findPartnerProfile(
          conv,
          currentUserId,
          profileProv.allProfiles,
        );
        final title = conv.isGroup
            ? (conv.groupName ?? '')
            : (partner?.fullName ?? '');
        final lastMsg = conv.lastMessage?.body ?? '';
        final matchesTitle = title.toLowerCase().contains(query);
        final matchesMsg = lastMsg.toLowerCase().contains(query);
        if (!matchesTitle && !matchesMsg) {
          return false;
        }
      }

      return true;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Percakapan Privat (Demo)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Segarkan',
            onPressed: () {
              if (currentStudentId != null) {
                chatProv.loadConversations(currentStudentId);
              }
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner Info Demo
          Container(
            margin: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryPale,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primaryLight, width: 1),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.mark_chat_read_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Demo Chat 1-on-1: Diskusi langsung antar mahasiswa untuk kolaborasi tim proyek PJBL.',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textPrimary,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
            child: TextField(
              key: const Key('chat_search_input'),
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Cari rekan mahasiswa...',
                hintStyle: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: AppColors.textMuted,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.clear,
                          size: 18,
                          color: AppColors.textMuted,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
          ),

          // Horizontal Filter Chips (Semua, Grup, Belum Dibaca) - Rata Kiri
          Align(
            alignment: Alignment.centerLeft,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildFilterChip('all', 'Semua'),
                  const SizedBox(width: 8),
                  _buildFilterChip('pinned', 'Disematkan'),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    'unread',
                    'Belum Dibaca',
                    badgeCount: totalUnread,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),

          // Content Area
          Expanded(
            child: Builder(
              builder: (context) {
                if (chatProv.isLoading && chatProv.conversations.isEmpty) {
                  return const LoadingView(message: 'Memuat percakapan...');
                }

                if (chatProv.errorMessage != null &&
                    chatProv.conversations.isEmpty) {
                  return ErrorView(
                    message: chatProv.errorMessage!,
                    onRetry: () {
                      if (currentStudentId != null) {
                        chatProv.loadConversations(currentStudentId);
                      }
                    },
                  );
                }

                if (allConversations.isEmpty) {
                  return const EmptyView(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: 'Belum Ada Pesan',
                    message:
                        'Mulai diskusi melalui tombol "Ajak Chat" di tab Rekomendasi atau rincian pelamar proyek.',
                  );
                }

                if (filteredConversations.isEmpty) {
                  return EmptyView(
                    icon: _selectedFilter == 'pinned'
                        ? Icons.push_pin_outlined
                        : (_selectedFilter == 'unread'
                              ? Icons.mark_email_read_outlined
                              : Icons.search_off_rounded),
                    title: _selectedFilter == 'pinned'
                        ? 'Belum Ada Obrolan Disematkan'
                        : (_selectedFilter == 'unread'
                              ? 'Semua Pesan Sudah Dibaca'
                              : 'Tidak Ada Percakapan Ditemukan'),
                    message: _selectedFilter == 'pinned'
                        ? 'Sematkan obrolan penting agar selalu berada di posisi paling atas.'
                        : (_selectedFilter == 'unread'
                              ? 'Tidak ada pesan yang menunggu untuk Anda balas saat ini.'
                              : 'Coba kata kunci pencarian lain atau pilih filter "Semua".'),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  itemCount: filteredConversations.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    final conv = filteredConversations[index];
                    final currentUserId = currentStudentId ?? '';
                    final partner = _findPartnerProfile(
                      conv,
                      currentUserId,
                      profileProv.allProfiles,
                    );
                    final displayName = conv.isGroup
                        ? (conv.groupName ?? 'Grup Tim PJBL')
                        : (partner?.fullName ??
                              (conv.groupName ?? 'Mahasiswa PJBL Demo'));
                    final lastMsg = conv.lastMessage;
                    final isSentByMe = lastMsg?.senderId == currentUserId;

                    return Card(
                      key: Key('chat_card_${conv.id}'),
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(
                          color: conv.isPinned
                              ? AppColors.primaryLight
                              : AppColors.border,
                          width: conv.isPinned ? 1.5 : 1.0,
                        ),
                      ),
                      color: conv.isPinned
                          ? const Color(0xFFF8FAFC)
                          : AppColors.surface,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        onTap: () => _openChatRoom(conv, partner),
                        onLongPress: () => _showConversationActionSheet(
                          context,
                          conv,
                          displayName,
                        ),
                        leading: Stack(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: conv.isGroup
                                  ? const Color(0xFFDBEAFE)
                                  : AppColors.primaryPale,
                              backgroundImage: (!conv.isGroup &&
                                      partner?.avatarUrl != null &&
                                      partner!.avatarUrl!.isNotEmpty)
                                  ? AppImageHelper.getImageProvider(
                                      partner.avatarUrl,
                                    )
                                  : null,
                              child: (!conv.isGroup &&
                                      partner?.avatarUrl != null &&
                                      partner!.avatarUrl!.isNotEmpty &&
                                      AppImageHelper.getImageProvider(
                                            partner.avatarUrl,
                                          ) !=
                                          null)
                                  ? null
                                  : (conv.isGroup
                                      ? const Icon(
                                          Icons.groups_rounded,
                                          size: 22,
                                          color: AppColors.primary,
                                        )
                                      : Text(
                                          displayName.isNotEmpty
                                              ? displayName[0]
                                              : 'M',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.primary,
                                          ),
                                        )),
                            ),
                            if (!conv.isGroup)
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: AppColors.success,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      displayName,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: conv.unreadCount > 0
                                            ? FontWeight.w800
                                            : FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (conv.isPinned) ...[
                                    const SizedBox(width: 5),
                                    const Icon(
                                      Icons.push_pin_rounded,
                                      size: 13,
                                      color: AppColors.primary,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Text(
                              _formatTime(conv.updatedAt),
                              style: TextStyle(
                                fontSize: 11,
                                color: conv.unreadCount > 0
                                    ? AppColors.primary
                                    : AppColors.textMuted,
                                fontWeight: conv.unreadCount > 0
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Row(
                            children: [
                              if (isSentByMe)
                                Padding(
                                  padding: const EdgeInsets.only(right: 4.0),
                                  child: Icon(
                                    lastMsg?.localStatus == MessageStatus.read
                                        ? Icons.done_all_rounded
                                        : Icons.done_rounded,
                                    size: 14,
                                    color: AppColors.primary,
                                  ),
                                ),
                              Expanded(
                                child: Text(
                                  lastMsg?.body ?? 'Percakapan baru dibuat',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: conv.unreadCount > 0
                                        ? AppColors.textPrimary
                                        : (isSentByMe
                                              ? AppColors.textSecondary
                                              : AppColors.textPrimary),
                                    fontWeight: conv.unreadCount > 0
                                        ? FontWeight.bold
                                        : (isSentByMe
                                              ? FontWeight.normal
                                              : FontWeight.w500),
                                  ),
                                ),
                              ),
                              if (conv.unreadCount > 0) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${conv.unreadCount}',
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
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.more_vert_rounded,
                            size: 18,
                            color: AppColors.textMuted,
                          ),
                          tooltip: 'Opsi Obrolan',
                          onPressed: () => _showConversationActionSheet(
                            context,
                            conv,
                            displayName,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
