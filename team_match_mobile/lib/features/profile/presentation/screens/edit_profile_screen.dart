import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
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
  late String _studyProgram;
  late double _selectedGpa;
  late String _availability;
  String? _avatarUrl;

  late List<String> _skills;
  late List<String> _portfolioLinks;
  late List<PortfolioItem> _portfolioItems;

  final _portfolioInputController = TextEditingController();

  bool _isSaving = false;

  static final List<double> _gpaOptions = List.generate(
    401,
    (i) => double.parse((i * 0.01).toStringAsFixed(2)),
  );

  static String _resolveStudyProgram(String? current) {
    if (current == null || current.isEmpty) return AppConstants.studyPrograms.first;
    if (AppConstants.studyPrograms.contains(current)) return current;

    final upper = current.toUpperCase();
    if (upper.contains('INFORMATIKA') ||
        upper.contains('REKAYASA PERANGKAT LUNAK') ||
        upper == 'TI') {
      return 'TRPL';
    }
    if (upper.contains('INTERNET') ||
        upper.contains('JARINGAN') ||
        upper.contains('TELEKOMUNIKASI')) {
      return 'TRI';
    }
    if (upper.contains('ELEKTRONIKA') ||
        upper.contains('KOMPUTER') ||
        upper.contains('ELEKTRO')) {
      return 'TRE';
    }
    if (upper.contains('MANAJEMEN') ||
        upper.contains('SISTEM INFORMASI') ||
        upper.contains('DKV')) {
      return 'MI';
    }
    return AppConstants.studyPrograms.first;
  }

  @override
  void initState() {
    super.initState();
    _bioController = TextEditingController(text: widget.profile.bio);

    _studyProgram = _resolveStudyProgram(widget.profile.studyProgram);

    final clampedGpa = widget.profile.gpa.clamp(0.0, 4.0);
    _selectedGpa = double.parse(clampedGpa.toStringAsFixed(2));

    _availability = AppConstants.availabilityOptions.contains(widget.profile.availability)
        ? widget.profile.availability
        : AppConstants.availabilityOptions.first;

    _avatarUrl = widget.profile.avatarUrl;
    _skills = List.from(widget.profile.skills);
    _portfolioLinks = List.from(widget.profile.portfolioLinks);
    _portfolioItems = List.from(widget.profile.portfolioItems);
  }

  @override
  void dispose() {
    _bioController.dispose();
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

  void _openSkillMultiSelect() {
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
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.75,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
                            'Pilih Keahlian (Multi-select)',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ],
                    ),
                    const Text(
                      'Pilih satu atau lebih keahlian resmi berikut:',
                      style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 12),
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: AppConstants.allowedSkills.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final skill = AppConstants.allowedSkills[index];
                          final isSelected = _skills.contains(skill);
                          return CheckboxListTile(
                            key: Key('skill_checkbox_$skill'),
                            value: isSelected,
                            title: Text(
                              skill,
                              style: TextStyle(
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? AppColors.primary : AppColors.textPrimary,
                              ),
                            ),
                            activeColor: AppColors.primary,
                            dense: true,
                            onChanged: (bool? checked) {
                              setState(() {
                                if (checked == true) {
                                  if (!_skills.contains(skill)) {
                                    _skills.add(skill);
                                  }
                                } else {
                                  _skills.remove(skill);
                                }
                              });
                              setModalState(() {});
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: AppButton(
                        label: 'Selesai (${_skills.length} Dipilih)',
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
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

    final updated = widget.profile.copyWith(
      bio: _bioController.text.trim(),
      studyProgram: _studyProgram,
      gpa: _selectedGpa,
      availability: _availability,
      skills: _skills,
      interests: widget.profile.interests,
      portfolioLinks: _portfolioLinks,
      portfolioItems: _portfolioItems,
      avatarUrl: _avatarUrl,
    );

    final profileProv = context.read<ProfileProvider>();
    final authProv = context.read<AuthProvider>();

    final savedProfile = await profileProv.updateProfile(updated);

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (savedProfile != null) {
      authProv.updateCurrentProfile(savedProfile);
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
                        child: (_avatarUrl == null ||
                                _avatarUrl!.isEmpty ||
                                AppImageHelper.getImageProvider(_avatarUrl) == null)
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
                      'Ceritakan keahlian dan motivasi proyek Anda...',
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

                // Program Studi Dropdown
                const Text(
                  'Program Studi',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  key: const Key('dropdown_study_program'),
                  value: _studyProgram,
                  items: AppConstants.studyPrograms.map((prog) {
                    return DropdownMenuItem<String>(
                      value: prog,
                      child: Text(prog),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _studyProgram = val);
                  },
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.school_outlined),
                    helperText: 'Pilih program studi resmi terdaftar',
                  ),
                  validator: (val) => val == null || val.isEmpty ? 'Program studi wajib dipilih' : null,
                ),
                const SizedBox(height: 20),

                // IPK Dropdown (0.00 - 4.00, interval 0.01)
                const Text(
                  'Indeks Prestasi Kumulatif (IPK)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<double>(
                  key: const Key('dropdown_gpa'),
                  value: _selectedGpa,
                  menuMaxHeight: 320,
                  items: _gpaOptions.map((gpa) {
                    return DropdownMenuItem<double>(
                      value: gpa,
                      child: Text(gpa.toStringAsFixed(2)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedGpa = val);
                  },
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.grade_outlined),
                    helperText: 'Pilih nilai IPK (rentang 0.00 - 4.00, interval 0.01)',
                  ),
                  validator: (val) {
                    if (val == null) return 'IPK wajib dipilih';
                    if (val < 0.0 || val > 4.0) return 'IPK harus di antara 0.00 - 4.00';
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Status Ketersediaan Dropdown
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
                  key: const Key('dropdown_availability'),
                  value: _availability,
                  items: AppConstants.availabilityOptions.map((opt) {
                    return DropdownMenuItem<String>(
                      value: opt,
                      child: Text(opt),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _availability = val);
                  },
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.schedule_outlined),
                  ),
                ),
                const SizedBox(height: 24),

                // Multi-select Keahlian (Skills) Section
                const Text(
                  'Keahlian (Skills)',
                  style: AppTypography.headingMedium,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Pilih satu atau lebih keahlian terstruktur dari daftar resmi.',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                const SizedBox(height: 8),
                InkWell(
                  key: const Key('dropdown_multi_select_skill'),
                  onTap: _openSkillMultiSelect,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Pilih Keahlian (Multi-select Dropdown)',
                      prefixIcon: Icon(Icons.psychology_outlined),
                      suffixIcon: Icon(Icons.arrow_drop_down, size: 28),
                    ),
                    child: Text(
                      _skills.isEmpty
                          ? 'Klik untuk memilih keahlian...'
                          : '${_skills.length} keahlian dipilih',
                      style: TextStyle(
                        color: _skills.isEmpty ? AppColors.textMuted : AppColors.textPrimary,
                        fontWeight: _skills.isEmpty ? FontWeight.normal : FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (_skills.isNotEmpty)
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
                  )
                else
                  const Text(
                    'Belum ada keahlian yang dipilih.',
                    style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: AppColors.textMuted),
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
                  label: 'Simpan Perubahan',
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
