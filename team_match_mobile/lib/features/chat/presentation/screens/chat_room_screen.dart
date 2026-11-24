import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/app_smart_image.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../profile/domain/models/student_profile.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../domain/models/message.dart';
import '../providers/chat_provider.dart';

class ChatRoomScreen extends StatefulWidget {
  final StudentProfile? partner;

  const ChatRoomScreen({super.key, this.partner});

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isSending = false;
  Timer? _pollingTimer;

  final List<String> _quickReplies = [
    'Halo! Tertarik kolaborasi di proyek ini?',
    'Bisa diskusi singkat mengenai role & jadwal?',
    'Portofolio kamu sangat pas dengan kriteria kami.',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
      _markMessagesAsRead();
    });

    // Polling sinkronisasi dua arah setiap 2 detik saat chat room terbuka
    _pollingTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted) {
        final chatProv = context.read<ChatProvider>();
        chatProv.refreshActiveMessages();
        _markMessagesAsRead();
      }
    });
  }

  void _markMessagesAsRead() {
    final chatProv = context.read<ChatProvider>();
    final authProv = context.read<AuthProvider>();
    final conv = chatProv.activeConversation;
    final currentUserId =
        authProv.currentUser?.id ?? authProv.currentProfile?.id ?? '';
    final cleanCurrent = currentUserId.replaceAll(RegExp(r'[^0-9]'), '');

    if (conv != null && currentUserId.isNotEmpty) {
      final hasUnread = (conv.unreadCount > 0) ||
          chatProv.activeMessages.any(
            (m) =>
                m.senderId != currentUserId &&
                m.senderId.replaceAll(RegExp(r'[^0-9]'), '') != cleanCurrent &&
                !m.isRead,
          );
      if (!hasUnread) return;

      final partnerId = conv.participantIds.firstWhere(
        (id) =>
            id != currentUserId &&
            id.replaceAll(RegExp(r'[^0-9]'), '') != cleanCurrent,
        orElse: () => '',
      );
      chatProv.markAsRead(
        conv.id,
        currentUserId: currentUserId,
        partnerId: partnerId,
      );
    }
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  StudentProfile? _resolvePartner(BuildContext context) {
    if (widget.partner != null) return widget.partner;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is StudentProfile) return args;

    final chatProv = context.read<ChatProvider>();
    final authProv = context.read<AuthProvider>();
    final profileProv = context.read<ProfileProvider>();
    final activeConv = chatProv.activeConversation;
    final currentUserId =
        authProv.currentUser?.id ?? authProv.currentProfile?.id;

    if (activeConv != null && currentUserId != null) {
      final cleanCurrent = currentUserId.replaceAll(RegExp(r'[^0-9]'), '');
      final partnerId = activeConv.participantIds.firstWhere(
        (id) =>
            id != currentUserId &&
            id.replaceAll(RegExp(r'[^0-9]'), '') != cleanCurrent,
        orElse: () => '',
      );
      try {
        final cleanPartner = partnerId.replaceAll(RegExp(r'[^0-9]'), '');
        return profileProv.allProfiles.firstWhere(
          (p) =>
              p.id == partnerId ||
              (cleanPartner.isNotEmpty &&
                  p.id.replaceAll(RegExp(r'[^0-9]'), '') == cleanPartner),
        );
      } catch (_) {
        if (activeConv.partner != null) {
          return StudentProfile.fromApiJson(activeConv.partner!);
        }
        return null;
      }
    }
    return null;
  }

  void _handleSend(String currentUserId, {String? customText}) async {
    final text = (customText ?? _textController.text).trim();
    if (text.isEmpty) return;

    if (currentUserId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sesi belum siap. Silakan login kembali.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isSending = true;
    });

    final chatProv = context.read<ChatProvider>();
    final success = await chatProv.sendMessage(
      senderId: currentUserId,
      body: text,
    );

    if (mounted) {
      setState(() {
        _isSending = false;
      });
      if (success) {
        if (customText == null) {
          _textController.clear();
        }
        Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              chatProv.errorMessage ??
                  'Gagal mengirim pesan ke server. Silakan coba lagi.',
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _simulateReply(String partnerId, String partnerName) async {
    final chatProv = context.read<ChatProvider>();
    final sampleReplies = [
      'Halo! Terima kasih sudah menghubungi saya. Saya sangat tertarik untuk bergabung di proyek ini!',
      'Siap, jadwal saya cukup fleksibel di akhir pekan dan sore hari untuk sprint meeting PJBL.',
      'Boleh banget, link portofolio GitHub & Figma saya sudah terlampir di profil!',
    ];
    final reply = sampleReplies[DateTime.now().second % sampleReplies.length];

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$partnerName sedang mengetik balasan demo...'),
        duration: const Duration(seconds: 1),
      ),
    );

    await Future.delayed(const Duration(seconds: 1));
    await chatProv.sendMessage(senderId: partnerId, body: reply);

    if (mounted) {
      Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
    }
  }

  String _formatMessageTime(DateTime dateTime) {
    final localTime = dateTime.toLocal();
    final hour = localTime.hour.toString().padLeft(2, '0');
    final minute = localTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final authProv = context.watch<AuthProvider>();
    final chatProv = context.watch<ChatProvider>();
    final activeConv = chatProv.activeConversation;
    final isGroup = activeConv?.isGroup == true;
    final partner = _resolvePartner(context);
    final currentUserId =
        authProv.currentUser?.id ?? authProv.currentProfile?.id ?? '';
    final partnerName = isGroup
        ? (activeConv?.groupName ?? 'Grup Tim Proyek')
        : (partner?.fullName ?? (activeConv?.groupName ?? 'Mahasiswa Demo'));

    return Container(
      decoration: AppColors.atmosphericDecoration,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          titleSpacing: 0,
          title: Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.primaryPale,
                    backgroundImage: (!isGroup &&
                            partner?.avatarUrl != null &&
                            partner!.avatarUrl!.isNotEmpty)
                        ? AppImageHelper.getImageProvider(partner.avatarUrl)
                        : null,
                    child: (!isGroup &&
                            partner?.avatarUrl != null &&
                            partner!.avatarUrl!.isNotEmpty &&
                            AppImageHelper.getImageProvider(
                                  partner.avatarUrl,
                                ) !=
                                null)
                        ? null
                        : (isGroup
                            ? const Icon(
                                Icons.groups_rounded,
                                size: 20,
                                color: AppColors.primary,
                              )
                            : Text(
                                partnerName.isNotEmpty ? partnerName[0] : 'M',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: AppColors.primary,
                                ),
                              )),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      partnerName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      isGroup
                          ? '${activeConv?.participantIds.length ?? 0} Anggota Tim Proyek'
                          : (partner != null
                                ? '${partner.studyProgram} (Demo)'
                                : 'Mahasiswa PJBL (Demo)'),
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
          actions: [
            IconButton(
              icon: const Icon(Icons.smart_toy_outlined),
              tooltip: 'Simulasi Balasan Mitra',
              onPressed: () {
                final partnerId = activeConv?.participantIds.firstWhere(
                  (id) => id != currentUserId,
                  orElse: () => partner?.id ?? '',
                ) ?? (partner?.id ?? '');
                if (partnerId.isNotEmpty) {
                  _simulateReply(partnerId, partnerName);
                }
              },
            ),
            if (partner != null)
              IconButton(
                icon: const Icon(Icons.account_box_outlined),
                tooltip: 'Lihat Profil Kandidat',
                onPressed: () {
                  Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.candidateProfile, arguments: partner);
                },
              ),
          ],
        ),
        body: Column(
          children: [
            // Banner Status Integrasi API
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: AppColors.surfaceVariant,
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.cloud_done_outlined,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Pesan 1-on-1 terhubung langsung ke Laravel API & PostgreSQL.',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),

            // Message Bubbles Area
            Expanded(
              child: chatProv.activeMessages.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 48,
                              color: AppColors.primaryLight,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Mulai percakapan dengan $partnerName',
                              style: AppTypography.headingMedium,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Gunakan template di bawah atau ketik pesan langsung.',
                              style: AppTypography.caption,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      itemCount: chatProv.activeMessages.length,
                      itemBuilder: (context, index) {
                        final msg = chatProv.activeMessages[index];
                        final isMe = msg.senderId == currentUserId;

                        return _buildMessageBubble(msg, isMe);
                      },
                    ),
            ),

            // Quick Replies Chips
            Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _quickReplies.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final text = _quickReplies[index];
                  return ActionChip(
                    label: Text(
                      text,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.primary,
                      ),
                    ),
                    backgroundColor: AppColors.primaryPale,
                    shape: const StadiumBorder(),
                    side: const BorderSide(
                      color: AppColors.primaryLight,
                      width: 1.0,
                    ),
                    onPressed: () {
                      _textController.text = text;
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 6),

            // Bottom Input Bar
            Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(10),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('chat_input_field'),
                        controller: _textController,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: 'Tulis pesan privat...',
                          hintStyle: const TextStyle(fontSize: 13),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                          filled: true,
                          fillColor: AppColors.background,
                        ),
                        onSubmitted: (_) => _handleSend(currentUserId),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        key: const Key('chat_send_button'),
                        icon: _isSending
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(
                                Icons.send_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                        onPressed: _isSending
                            ? null
                            : () => _handleSend(currentUserId),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMessageActionSheet(BuildContext context, Message msg, bool isMe) {
    if (!isMe) {
      return;
    }

    final authProv = context.read<AuthProvider>();
    final currentUserId =
        authProv.currentUser?.id ?? authProv.currentProfile?.id ?? '';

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
                        msg.body,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 16),
              ListTile(
                key: const Key('action_delete_single_message'),
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.error,
                ),
                title: const Text(
                  'Hapus Pesan',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                  ),
                ),
                subtitle: const Text(
                  'Hapus hanya bubble pesan ini dari percakapan',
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
                      title: const Center(
                        child: Text(
                          'Hapus Pesan?',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      content: const Text(
                        'Apakah kamu yakin ingin menghapus pesan ini?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      actionsAlignment: MainAxisAlignment.center,
                      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                      actions: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Tombol Batal (di tengah secara horizontal, tepat di atas tombol Hapus)
                            TextButton(
                              key: const Key('btn_cancel_delete_single_message'),
                              onPressed: () => Navigator.pop(dCtx, false),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 8,
                                ),
                              ),
                              child: const Text(
                                'Batal',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            // Tombol Hapus (di bawah tombol Batal)
                            ElevatedButton(
                              key: const Key('btn_confirm_delete_single_message'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.error,
                                foregroundColor: Colors.white,
                                shape: const StadiumBorder(),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                  vertical: 8,
                                ),
                                elevation: 0,
                              ),
                              onPressed: () => Navigator.pop(dCtx, true),
                              child: const Text('Hapus'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    if (!context.mounted) return;
                    final chatProv = context.read<ChatProvider>();
                    final success = await chatProv.deleteMessage(
                      msg.id,
                      currentUserId: currentUserId,
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            success
                                ? 'Pesan berhasil dihapus'
                                : (chatProv.errorMessage ?? 'Gagal menghapus pesan'),
                          ),
                          duration: const Duration(seconds: 2),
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

  Widget _buildMessageBubble(Message msg, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        key: Key('message_bubble_${msg.id}'),
        onLongPress: isMe ? () => _showMessageActionSheet(context, msg, isMe) : null,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          decoration: BoxDecoration(
            color: isMe ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: Radius.circular(isMe ? 20 : 4),
              bottomRight: Radius.circular(isMe ? 4 : 20),
            ),
            border: isMe ? null : Border.all(color: AppColors.border, width: 1),
            boxShadow: [
              BoxShadow(
                color: isMe
                    ? AppColors.primary.withAlpha(35)
                    : Colors.black.withAlpha(6),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: isMe
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              Text(
                msg.body,
                style: TextStyle(
                  fontSize: 13,
                  color: isMe ? Colors.white : AppColors.textPrimary,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _formatMessageTime(msg.sentAt),
                    style: TextStyle(
                      fontSize: 10,
                      color: isMe
                          ? Colors.white.withAlpha(180)
                          : AppColors.textMuted,
                    ),
                  ),
                  if (isMe) ...[
                    const SizedBox(width: 4),
                    Icon(
                      msg.localStatus == MessageStatus.read
                          ? Icons.done_all_rounded
                          : Icons.done_rounded,
                      size: 13,
                      color: Colors.white.withAlpha(200),
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      key: Key('btn_msg_options_${msg.id}'),
                      onTap: () => _showMessageActionSheet(context, msg, isMe),
                      child: Icon(
                        Icons.more_vert_rounded,
                        size: 13,
                        color: Colors.white.withAlpha(200),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
