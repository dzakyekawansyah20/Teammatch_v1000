import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_smart_image.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/skill_chip.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/models/portfolio_item.dart';
import '../../domain/models/student_profile.dart';
import '../widgets/portfolio_card.dart';
import '../widgets/submit_portfolio_bottom_sheet.dart';
import '../providers/profile_provider.dart';

class EditProfileScreen extends StatefulWidget {
  final StudentProfile profile;

  const EditProfileScreen({super.key, required this.profile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _bioController;
  late TextEditingController _gpaController;
  late String _availability;
  String? _avatarUrl;

  late List<String> _skills;
  late List<String> _interests;
  late List<String> _portfolioLinks;
  late List<PortfolioItem> _portfolioItems;

  final _skillInputController = TextEditingController();
  final _interestInputController = TextEditingController();
  final _portfolioInputController = TextEditingController();

  bool _isSaving = false;

  final List<String> _availabilityOptions = const [
    'Tersedia',
    'Terbatas',
    'Sibuk',
  ];

  @override
  void initState() {
    super.initState();
    _bioController = TextEditingController(text: widget.profile.bio);
    _gpaController = TextEditingController(
      text: widget.profile.gpa.toStringAsFixed(2),
    );
    _availability = widget.profile.availability;
    _avatarUrl = widget.profile.avatarUrl;
    _skills = List.from(widget.profile.skills);
    _interests = List.from(widget.profile.interests);
    _portfolioLinks = List.from(widget.profile.portfolioLinks);
    _portfolioItems = List.from(widget.profile.portfolioItems);
  }

  @override
  void dispose() {
    _bioController.dispose();
    _gpaController.dispose();
    _skillInputController.dispose();
    _interestInputController.dispose();
    _portfolioInputController.dispose();
    super.dispose();
  }

  void _openAvatarPicker() {
    final urlController = TextEditingController(text: _avatarUrl ?? '');
    final sampleAvatars = [
      'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
      'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200',
      'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200',
      'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200',
      'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=200',
      'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=200',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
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
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Foto Profil Mahasiswa',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Tombol Utama: Upload dari Galeri HP
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                key: const Key('btn_pick_avatar_gallery'),
                icon: const Icon(Icons.photo_library_rounded, size: 20),
                label: const Text(
                  'Pilih Foto dari Galeri HP',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                onPressed: () async {
                  try {
                    final picker = ImagePicker();
                    final picked = await picker.pickImage(
                      source: ImageSource.gallery,
                      maxWidth: 1024,
                      maxHeight: 1024,
                      imageQuality: 85,
                    );
                    if (picked != null) {
                      if (kIsWeb) {
                        final bytes = await picked.readAsBytes();
                        final uploadRes = await ApiService.uploadFile(
                          '/mahasiswa/${widget.profile.id}/avatar',
                          fileBytes: bytes,
                          fileName: picked.name,
                          fieldName: 'avatar',
                        );
                        if (uploadRes['success'] == true && uploadRes['avatar_url'] != null) {
                          setState(() => _avatarUrl = uploadRes['avatar_url'].toString());
                        } else if (uploadRes['data'] != null && uploadRes['data']['avatar_url'] != null) {
                          setState(() => _avatarUrl = uploadRes['data']['avatar_url'].toString());
                        } else {
                          setState(() => _avatarUrl = picked.path);
                        }
                      } else {
                        setState(() => _avatarUrl = picked.path);
                      }
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    }
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Gagal memilih gambar dari galeri: $e'),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                },
              ),
            ),
            const SizedBox(height: 16),
            const Row(
              children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    'ATAU OPSI LAIN',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Pilih dari avatar representatif:',
              style: TextStyle(fontSize: 13, color: AppColors.textMuted),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: sampleAvatars.map((url) {
                  return GestureDetector(
                    onTap: () {
                      setState(() => _avatarUrl = url);
                      Navigator.of(ctx).pop();
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _avatarUrl == url
                              ? AppColors.primary
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 26,
                        backgroundImage: NetworkImage(url),
                        onBackgroundImageError: (err, st) {},
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Atau masukkan URL foto / gambar:',
              style: TextStyle(fontSize: 13, color: AppColors.textMuted),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: urlController,
                    decoration: const InputDecoration(
                      hintText: 'https://...',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                  ),
                  onPressed: () {
                    final trimmed = urlController.text.trim();
                    setState(
                      () => _avatarUrl = trimmed.isEmpty ? null : trimmed,
                    );
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('Terapkan'),
                ),
              ],
            ),
            if (_avatarUrl != null && _avatarUrl!.isNotEmpty) ...[
              const SizedBox(height: 14),
              Center(
                child: TextButton.icon(
                  onPressed: () {
                    setState(() => _avatarUrl = null);
                    Navigator.of(ctx).pop();
                  },
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.error,
                  ),
                  label: const Text(
                    'Hapus Foto Profil',
                    style: TextStyle(color: AppColors.error),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _addSkill() {
    final text = _skillInputController.text.trim();
    if (text.isNotEmpty && !_skills.contains(text)) {
      setState(() {
        _skills.add(text);
        _skillInputController.clear();
      });
    }
  }

  void _addInterest() {
    final text = _interestInputController.text.trim();
    if (text.isNotEmpty && !_interests.contains(text)) {
      setState(() {
        _interests.add(text);
        _interestInputController.clear();
      });
    }
  }

  void _openAddPortfolioDialog() {
    SubmitPortfolioBottomSheet.show(
      context,
      title: 'Tambah Sertifikat (PDF)',
      onSubmit: (newItem) {
        setState(() {
          _portfolioItems.add(newItem);
          if (newItem.link != null &&
              newItem.link!.isNotEmpty &&
              !_portfolioLinks.contains(newItem.link!)) {
            _portfolioLinks.add(newItem.link!);
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Sertifikat PDF berhasil ditambahkan ke daftar profil.',
            ),
            backgroundColor: AppColors.primary,
          ),
        );
      },
    );
  }

  void _addPortfolio() {
    final text = _portfolioInputController.text.trim();
    if (text.isNotEmpty && !_portfolioLinks.contains(text)) {
      setState(() {
        _portfolioLinks.add(text);
        _portfolioInputController.clear();
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final parsedGpa =
        double.tryParse(_gpaController.text.trim()) ?? widget.profile.gpa;

    final updated = widget.profile.copyWith(
      bio: _bioController.text.trim(),
      gpa: parsedGpa,
      availability: _availability,
      skills: _skills,
      interests: _interests,
      portfolioLinks: _portfolioLinks,
      portfolioItems: _portfolioItems,
      avatarUrl: _avatarUrl,
    );

    final profileProv = context.read<ProfileProvider>();
    final authProv = context.read<AuthProvider>();

    final success = await profileProv.updateProfile(updated);

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      authProv.updateCurrentProfile(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil berhasil diperbarui!'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(profileProv.errorMessage ?? 'Gagal menyimpan profil'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppColors.atmosphericDecoration,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Edit Profil Mahasiswa'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar Picker Header
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 46,
                        backgroundColor: AppColors.primaryLight,
                        backgroundImage:
                            _avatarUrl != null && _avatarUrl!.isNotEmpty
                            ? AppImageHelper.getImageProvider(_avatarUrl!)
                            : null,
                        onBackgroundImageError:
                            _avatarUrl != null && _avatarUrl!.isNotEmpty
                            ? (err, st) {}
                            : null,
                        child: (_avatarUrl == null || _avatarUrl!.isEmpty)
                            ? Text(
                                widget.profile.fullName.isNotEmpty
                                    ? widget.profile.fullName[0]
                                    : 'M',
                                style: const TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Material(
                          color: AppColors.primary,
                          shape: const CircleBorder(),
                          elevation: 2,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: _openAvatarPicker,
                            child: const Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Icon(
                                Icons.camera_alt_rounded,
                                size: 20,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton.icon(
                    key: const Key('btn_open_avatar_picker'),
                    onPressed: _openAvatarPicker,
                    icon: const Icon(Icons.photo_library_outlined, size: 18),
                    label: Text(
                      _avatarUrl != null && _avatarUrl!.isNotEmpty
                          ? 'Ganti Foto Profil'
                          : 'Upload Foto Profil',
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Bio Field
                AppTextField(
                  label: 'Bio / Deskripsi Diri',
                  hint:
                      'Ceritakan minat, keahlian, dan motivasi proyek Anda...',
                  controller: _bioController,
                  maxLines: 4,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Bio tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // IPK Field
                AppTextField(
                  label: 'Indeks Prestasi Kumulatif (IPK)',
                  hint: 'Contoh: 3.75 (skala 0.00 - 4.00)',
                  controller: _gpaController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'IPK wajib diisi';
                    }
                    final numVal = double.tryParse(val.trim());
                    if (numVal == null || numVal < 0.0 || numVal > 4.0) {
                      return 'Masukkan IPK valid antara 0.00 hingga 4.00';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Status Ketersediaan
                const Text(
                  'Status Ketersediaan Kolaborasi',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _availability,
                  items: _availabilityOptions.map((opt) {
                    return DropdownMenuItem(value: opt, child: Text(opt));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _availability = val);
                  },
                  decoration: const InputDecoration(),
                ),
                const SizedBox(height: 24),

                // Dynamic Skills Section
                const Text(
                  'Keahlian (Skills)',
                  style: AppTypography.headingMedium,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        hint: 'Tambah keahlian (misal: Flutter, MySQL)',
                        controller: _skillInputController,
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppButton(
                      label: 'Tambah',
                      icon: Icons.add,
                      width: 100,
                      height: 48,
                      onPressed: _addSkill,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _skills.map((skill) {
                    return SkillChip(
                      label: skill,
                      isSelected: true,
                      onDeleted: () {
                        setState(() => _skills.remove(skill));
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Dynamic Interests Section
                const Text(
                  'Minat / Topik PJBL',
                  style: AppTypography.headingMedium,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        hint: 'Tambah minat topik (misal: AI, FinTech)',
                        controller: _interestInputController,
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppButton(
                      label: 'Tambah',
                      icon: Icons.add,
                      width: 100,
                      height: 48,
                      variant: AppButtonVariant.secondary,
                      onPressed: _addInterest,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _interests.map((interest) {
                    return SkillChip(
                      label: interest,
                      customColor: AppColors.secondary,
                      isSelected: true,
                      onDeleted: () {
                        setState(() => _interests.remove(interest));
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Dynamic Portfolio & Certificate Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Portofolio & Sertifikat',
                        style: AppTypography.headingMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton.icon(
                      key: const Key('btn_add_portfolio_certificate'),
                      onPressed: _openAddPortfolioDialog,
                      icon: const Icon(
                        Icons.add_photo_alternate_rounded,
                        size: 18,
                      ),
                      label: const Text('Tambah'),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Unggah dokumen sertifikat resmi berformat PDF lengkap dengan keterangan deskripsinya.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                if (_portfolioItems.isNotEmpty) ...[
                  Column(
                    children: _portfolioItems.map((item) {
                      return PortfolioCard(
                        item: item,
                        onDelete: () {
                          setState(() => _portfolioItems.remove(item));
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                ],

                // Tambah Tautan Portofolio Cepat (GitHub, Figma, etc.)
                const Text(
                  'Atau Tambah Tautan Web (Opsional)',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        hint: 'https://github.com/username/project',
                        controller: _portfolioInputController,
                        keyboardType: TextInputType.url,
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppButton(
                      label: 'Tambah',
                      icon: Icons.add,
                      width: 100,
                      height: 48,
                      variant: AppButtonVariant.outline,
                      onPressed: _addPortfolio,
                    ),
                  ],
                ),
                if (_portfolioLinks.any(
                  (l) => !_portfolioItems.any((i) => i.link == l),
                )) ...[
                  const SizedBox(height: 12),
                  Column(
                    children: _portfolioLinks
                        .where((l) => !_portfolioItems.any((i) => i.link == l))
                        .map((link) {
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.link_rounded,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      link,
                                      style: const TextStyle(fontSize: 13),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 20,
                                      color: AppColors.error,
                                    ),
                                    onPressed: () {
                                      setState(
                                        () => _portfolioLinks.remove(link),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        })
                        .toList(),
                  ),
                ],
                const SizedBox(height: 32),

                // Submit Button
                AppButton(
                  label: 'Simpan Perubahan Profil',
                  isLoading: _isSaving,
                  onPressed: _saveProfile,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
