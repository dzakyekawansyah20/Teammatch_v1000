import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../profile/domain/models/student_profile.dart';
import '../../domain/models/project.dart';
import '../../domain/models/project_invitation.dart';
import '../providers/invitation_provider.dart';
import '../providers/project_provider.dart';

Future<void> showInviteCandidateModal(
  BuildContext context, {
  required StudentProfile candidate,
  Project? project,
}) async {
  final authProv = context.read<AuthProvider>();
  final projectProv = context.read<ProjectProvider>();
  final currentStudent = authProv.currentProfile;

  if (currentStudent == null) return;

  if (candidate.availability.trim().toLowerCase() == 'sibuk') {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Mahasiswa sedang berstatus Sibuk dan tidak menerima ajakan bergabung saat ini.',
        ),
        backgroundColor: AppColors.error,
      ),
    );
    return;
  }

  // Find candidate eligible projects (owned by current student)
  final ownedProjects = projectProv.projects
      .where((p) => p.ownerId == currentStudent.id && p.isOpen)
      .toList();

  Project? selectedProject =
      project ?? (ownedProjects.isNotEmpty ? ownedProjects.first : null);

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          if (selectedProject == null && ownedProjects.isEmpty) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.folder_off_outlined,
                      size: 48,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Tidak Ada Proyek Aktif',
                      style: AppTypography.headingMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Anda belum memiliki proyek terbuka untuk mengundang kandidat. Silakan buat proyek terlebih dahulu.',
                      style: AppTypography.caption,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    AppButton(
                      label: 'Tutup',
                      variant: AppButtonVariant.outline,
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
              ),
            );
          }

          final availableRoles = selectedProject?.availableRoles ?? [];
          String selectedRole = availableRoles.isNotEmpty
              ? availableRoles.first
              : 'Anggota Tim';

          final messageController = TextEditingController(
            text:
                'Halo ${candidate.fullName.split(' ').first}, kami tertarik mengajak Anda bergabung di tim "${selectedProject?.title ?? 'Proyek'}" untuk posisi $selectedRole.',
          );
          bool isSubmitting = false;

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Ajukan Undangan Tim',
                          style: AppTypography.headingMedium,
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Undang ${candidate.fullName} untuk berkolaborasi dalam proyek Anda.',
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: 16),

                    // Project Selection if multiple owned projects
                    if (ownedProjects.length > 1 && project == null) ...[
                      const Text(
                        'Pilih Proyek:',
                        style: AppTypography.labelMedium,
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<Project>(
                        initialValue: selectedProject,
                        isExpanded: true,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                        items: ownedProjects.map((p) {
                          return DropdownMenuItem<Project>(
                            value: p,
                            child: Text(
                              p.isFull ? '${p.title} (Penuh)' : p.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (p) {
                          if (p != null) {
                            setModalState(() {
                              selectedProject = p;
                              final newRoles = p.availableRoles;
                              selectedRole = newRoles.isNotEmpty
                                  ? newRoles.first
                                  : 'Anggota Tim';
                              messageController.text =
                                  'Halo ${candidate.fullName.split(' ').first}, kami tertarik mengajak Anda bergabung di tim "${p.title}" untuk posisi $selectedRole.';
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight.withAlpha(20),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.primaryLight.withAlpha(60),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.folder_shared_outlined,
                              color: AppColors.primary,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Proyek Dituju',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  Text(
                                    selectedProject!.title,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    if (selectedProject?.isFull == true) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: Color(0xFF92400E),
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Kuota tim untuk proyek ini sudah penuh (${selectedProject!.filledSlots}/${selectedProject!.memberSlots}). Anda tidak dapat mengirim undangan baru.',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF92400E),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Role Offered Selection
                    const Text(
                      'Pilih Role yang Ditawarkan:',
                      style: AppTypography.labelMedium,
                    ),
                    const SizedBox(height: 6),
                    if (availableRoles.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEBEE),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Seluruh role pada proyek ini telah terisi atau belum dikonfigurasi.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFFC62828),
                          ),
                        ),
                      )
                    else
                      DropdownButtonFormField<String>(
                        key: const Key('invite_role_dropdown'),
                        initialValue: selectedRole,
                        isExpanded: true,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                        items: availableRoles.map((r) {
                          return DropdownMenuItem<String>(
                            value: r,
                            child: Text(r),
                          );
                        }).toList(),
                        onChanged: (r) {
                          if (r != null) {
                            setModalState(() {
                              selectedRole = r;
                              messageController.text =
                                  'Halo ${candidate.fullName.split(' ').first}, kami tertarik mengajak Anda bergabung di tim "${selectedProject?.title ?? 'Proyek'}" untuk posisi $selectedRole.';
                            });
                          }
                        },
                      ),
                    const SizedBox(height: 14),

                    // Message Field
                    AppTextField(
                      label: 'Pesan Undangan',
                      hint: 'Tulis pesan singkat untuk kandidat...',
                      controller: messageController,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 20),

                    // Submit Button
                    AppButton(
                      key: const Key('send_invitation_submit_button'),
                      label: 'Kirim Undangan Sekarang',
                      icon: Icons.send_rounded,
                      isLoading: isSubmitting,
                      onPressed: (availableRoles.isEmpty || selectedProject?.isFull == true)
                          ? null
                          : () async {
                              setModalState(() => isSubmitting = true);

                              final invitation = ProjectInvitation(
                                id: 'inv-${DateTime.now().millisecondsSinceEpoch}',
                                projectId: selectedProject!.id,
                                projectTitle: selectedProject!.title,
                                inviterStudentId: currentStudent.id,
                                inviterName: currentStudent.fullName,
                                invitedStudentId: candidate.id,
                                invitedStudentName: candidate.fullName,
                                roleOffered: selectedRole,
                                message: messageController.text.trim(),
                                status: InvitationStatus.pending,
                                createdAt: DateTime.now(),
                              );

                              final success = await context
                                  .read<InvitationProvider>()
                                  .createInvitation(invitation);

                              if (!ctx.mounted) return;
                              Navigator.of(ctx).pop();

                              if (success) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Undangan kolaborasi berhasil dikirim kepada ${candidate.fullName}!',
                                    ),
                                    backgroundColor: AppColors.success,
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Gagal mengirimkan undangan.',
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
            ),
          );
        },
      );
    },
  );
}
