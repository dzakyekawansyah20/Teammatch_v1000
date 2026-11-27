import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:flutter/services.dart';

import 'package:image_picker/image_picker.dart';

import 'package:intl/intl.dart';

import 'package:provider/provider.dart';

import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/widgets/app_button.dart';

import '../../../../core/widgets/app_smart_image.dart';

import '../../../../core/widgets/app_text_field.dart';

import '../../../auth/presentation/providers/auth_provider.dart';

import '../../../recommendations/domain/services/saw_engine.dart';

import '../../domain/models/project.dart';

import '../providers/project_provider.dart';

class ProjectFormScreen extends StatefulWidget {

  final Project? project;

  const ProjectFormScreen({super.key, this.project});

  @override

  State<ProjectFormScreen> createState() => _ProjectFormScreenState();

}

class _ProjectFormScreenState extends State<ProjectFormScreen> {

  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;

  late TextEditingController _descController;

  late TextEditingController _memberSlotsController;

  final TextEditingController _skillInputController = TextEditingController();

  final TextEditingController _skillCountController = TextEditingController(

    text: '1',

  );

  late String _selectedCategory;

  late int _memberSlots;

  late Map<String, int> _skillSlots;

  late List<String> _requiredSkills;

  late List<String> _targetPrograms;

  late List<int> _targetCohorts;

  DateTime? _deadline;

  String? _posterUrl;

  bool _isUploadingPoster = false;

  bool _isSaving = false;

  late String _selectedPreset;

  late Map<String, double> _weights;

  final Set<String> _lockedWeights = {};

  static const List<String> _officialPresets = [

    'Standar Berimbang',

    'Fokus Akademik',

    'Fokus Portofolio',

    'Fokus Keahlian',

  ];

  static const Map<String, String> _presetDescriptions = {

    'Standar Berimbang':

        'Bobot merata dengan fokus seimbang antara keahlian dan kriteria pendukung.',

    'Fokus Akademik':

        'Memprioritaskan kesesuaian program studi dan pencapaian akademik (IPK).',

    'Fokus Portofolio':

        'Mengutamakan karya portofolio dan pengalaman terverifikasi.',

    'Fokus Keahlian':

        'Menitikberatkan kecocokan teknis (hard skills) sebagai prioritas utama tim.',

    'Custom':

        'Atur bobot 5 kriteria SPK SAW secara manual dengan slider.',

  };

  static const List<MapEntry<String, String>> _criteriaSummaryOrder = [

    MapEntry('skill_match', 'Skill'),

    MapEntry('study_program_match', 'Program Studi'),

    MapEntry('availability', 'Ketersediaan Waktu'),

    MapEntry('experience', 'Portofolio'),

    MapEntry('gpa', 'IPK'),

  ];

  static const List<String> _suggestedSkills = [

    'Backend',

    'Frontend',

    'UIUX',

    'Mobile Dev',

    'Flutter',

    'IoT',

    'Machine Learning',

    'Data Science',

    'DevOps',

    'Database / SQL',

    'System Analyst',

    'Project Manager',

    'Cyber Security',

    'Academic Writing',

    'Figma',

  ];

  final List<String> _categories = const [

    'IoT & Lingkungan',

    'EdTech',

    'Healthcare',

    'Artificial Intelligence',

    'Mobile App',

    'Sistem Informasi',

    'FinTech',

    'UI/UX Design',

    'Software Dev',

    'Data Science',

    'Business',

    'KTI',

  ];

  final List<String> _allPrograms = const ['TRPL', 'TRI', 'TRE', 'MI'];

  bool get isEditing => widget.project != null && widget.project!.id.isNotEmpty;

  @override

  void initState() {

    super.initState();

    final p = widget.project;

    _titleController = TextEditingController(text: p?.title ?? '');

    _descController = TextEditingController(text: p?.description ?? '');

    final cat = p?.category;

    _selectedCategory = (cat != null && _categories.contains(cat))

        ? cat

        : _categories.first;

    _posterUrl = p?.posterUrl;

    _memberSlots = p?.memberSlots ?? 3;

    _memberSlotsController = TextEditingController(

      text: _memberSlots.toString(),

    );

    if (p?.skillSlots != null && p!.skillSlots!.isNotEmpty) {

      _skillSlots = Map.from(p.skillSlots!);

    } else if (p != null && p.requiredSkills.isNotEmpty) {

      _skillSlots = {for (var s in p.requiredSkills) s: 1};

    } else {

      _skillSlots = {'Backend': 2, 'UIUX': 2};

    }

    _requiredSkills = _skillSlots.keys.toList();

    _targetPrograms = p != null ? List.from(p.targetPrograms) : ['TRPL', 'TRI'];

    _targetCohorts = p != null ? List.from(p.targetCohorts) : [];

    _deadline = p?.deadline ?? DateTime.now().add(const Duration(days: 60));

    if (p?.preset != null && _officialPresets.contains(p!.preset)) {

      _selectedPreset = p.preset!;

      _weights = Map.from(SawEngine.defaultWeightPresets[_selectedPreset]!);

    } else if (p?.criteriaWeights != null && p!.criteriaWeights!.isNotEmpty) {

      _weights = Map.from(p.criteriaWeights!);

      String matched = 'Standar Berimbang';

      for (final preset in _officialPresets) {

        final presetWeights = SawEngine.defaultWeightPresets[preset]!;

        bool isMatch = true;

        for (final k in presetWeights.keys) {

          if ((presetWeights[k]! - (_weights[k] ?? 0.0)).abs() > 0.02) {

            isMatch = false;

            break;

          }

        }

        if (isMatch) {

          matched = preset;

          break;

        }

      }

      _selectedPreset = matched;

    } else {

      _selectedPreset = 'Standar Berimbang';

      _weights = Map.from(SawEngine.defaultWeightPresets['Standar Berimbang']!);

    }

  }

  void _onPresetChanged(String preset) {

    setState(() {

      _selectedPreset = preset;

      if (SawEngine.defaultWeightPresets.containsKey(preset)) {

        _weights = Map.from(SawEngine.defaultWeightPresets[preset]!);

      }

    });

  }

  void _onWeightSliderChanged(String key, double val) {

    setState(() {

      _selectedPreset = 'Custom';

      _weights = SawEngine.rebalanceWeights(

        _weights,

        key,

        val,

        lockedKeys: _lockedWeights,

      );

    });

  }

  void _toggleWeightLock(String key) {

    setState(() {

      if (_lockedWeights.contains(key)) {

        _lockedWeights.remove(key);

      } else {

        _lockedWeights.add(key);

      }

    });

  }

  void _normalizeWeights() {

    final sum = _weights.values.fold<double>(0.0, (acc, v) => acc + v);

    if (sum <= 0) return;

    setState(() {

      final keys = _weights.keys.toList();

      int allocatedUnits = 0;

      final newUnits = <String, int>{};

      String? largestKey;

      int maxUnits = -1;

      for (final k in keys) {

        final currentWeight = _weights[k] ?? 0.0;

        final units = ((currentWeight / sum) * 20).round().clamp(0, 20);

        newUnits[k] = units;

        allocatedUnits += units;

        if (units > maxUnits) {

          maxUnits = units;

          largestKey = k;

        }

      }

      final diff = 20 - allocatedUnits;

      if (diff != 0 && largestKey != null) {

        newUnits[largestKey] = (newUnits[largestKey]! + diff).clamp(0, 20);

      }

      final normalized = <String, double>{};

      for (final k in keys) {

        final u = newUnits[k] ?? 0;

        normalized[k] = double.parse((u * 0.05).toStringAsFixed(2));

      }

      _weights = normalized;

    });

  }

  @override

  void dispose() {

    _titleController.dispose();

    _descController.dispose();

    _memberSlotsController.dispose();

    _skillInputController.dispose();

    _skillCountController.dispose();

    super.dispose();

  }

  void _addSkillSlot() {

    final text = _skillInputController.text.trim();

    if (text.isEmpty) return;

    final count = int.tryParse(_skillCountController.text.trim()) ?? 1;

    setState(() {

      _skillSlots[text] = count > 0 ? count : 1;

      _requiredSkills = _skillSlots.keys.toList();

      _skillInputController.clear();

      _skillCountController.text = '1';

    });

  }

  void _removeSkillSlot(String skillName) {

    setState(() {

      _skillSlots.remove(skillName);

      _requiredSkills = _skillSlots.keys.toList();

    });

  }

  Future<void> _pickDeadline() async {

    final picked = await showDatePicker(

      context: context,

      initialDate: _deadline ?? DateTime.now().add(const Duration(days: 30)),

      firstDate: DateTime.now(),

      lastDate: DateTime.now().add(const Duration(days: 365)),

    );

    if (picked != null) {

      setState(() {

        _deadline = picked;

      });

    }

  }

  Future<void> _pickPosterFromGallery({
    BuildContext? sheetContext,
    VoidCallback? onSheetUpdate,
  }) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (picked == null) return;

      if (mounted) {
        setState(() => _isUploadingPoster = true);
      }
      onSheetUpdate?.call();

      String? finalUrl;
      try {
        final bytes = await picked.readAsBytes();
        final uploadRes = await ApiService.uploadFile(
          '/proyek/upload-poster',
          fileBytes: bytes,
          fileName: picked.name,
          fieldName: 'poster',
        );
        if (uploadRes['success'] == true && uploadRes['poster_url'] != null) {
          finalUrl = uploadRes['poster_url'].toString();
        } else if (uploadRes['data'] != null &&
            uploadRes['data']['poster_url'] != null) {
          finalUrl = uploadRes['data']['poster_url'].toString();
        }
      } catch (_) {
        // Fallback jika mode offline di HP (non-web)
        if (!kIsWeb && picked.path.isNotEmpty) {
          finalUrl = picked.path;
        }
      }

      if (!mounted) return;
      setState(() {
        _isUploadingPoster = false;
        if (finalUrl != null && finalUrl.isNotEmpty) {
          _posterUrl = finalUrl;
        } else if (!kIsWeb) {
          _posterUrl = picked.path;
        }
      });
      onSheetUpdate?.call();

      if (sheetContext != null && sheetContext.mounted) {
        Navigator.of(sheetContext).pop();
      }

      if (_posterUrl != null && _posterUrl!.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Poster proyek berhasil dipilih!'),
            backgroundColor: AppColors.primary,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal mengunggah poster ke server.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUploadingPoster = false);
      onSheetUpdate?.call();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih gambar dari galeri: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _openPosterPicker() {
    final urlController = TextEditingController(text: _posterUrl ?? '');
    final samplePosters = [
      'https://images.unsplash.com/photo-1522071820081-009f0129c71c?w=600',
      'https://images.unsplash.com/photo-1531482615713-2afd69097998?w=600',
      'https://images.unsplash.com/photo-1517245386807-bb43f82c33c4?w=600',
      'https://images.unsplash.com/photo-1518770660439-4636190af475?w=600',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          return SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Poster / Pamflet Proyek',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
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
                  const SizedBox(height: 14),

                  // Tombol Utama: Upload dari Galeri HP (Sama seperti Foto Profil & Portofolio)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      key: const Key('btn_pick_poster_gallery'),
                      icon: _isUploadingPoster
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.photo_library_rounded, size: 20),
                      label: Text(
                        _isUploadingPoster
                            ? 'Mengunggah Poster...'
                            : 'Pilih Foto dari Galeri HP',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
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
                      onPressed: _isUploadingPoster
                          ? null
                          : () => _pickPosterFromGallery(
                                sheetContext: ctx,
                                onSheetUpdate: () {
                                  if (ctx.mounted) setSheetState(() {});
                                },
                              ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Row(
                    children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          'ATAU PILIH TEMPLATE',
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
                    'Pilih template poster relevan:',
                    style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 75,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: samplePosters.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final url = samplePosters[index];
                        final isSelected = _posterUrl == url;
                        return GestureDetector(
                          onTap: () {
                            setState(() => _posterUrl = url);
                            Navigator.of(ctx).pop();
                          },
                          child: Container(
                            width: 120,
                            height: 75,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : Colors.transparent,
                                width: 3,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: AppSmartImage(
                                imageSource: url,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Atau masukkan URL gambar / pamflet online:',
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
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          final trimmed = urlController.text.trim();
                          setState(
                            () => _posterUrl = trimmed.isEmpty ? null : trimmed,
                          );
                          Navigator.of(ctx).pop();
                        },
                        child: const Text('Terapkan'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleSubmit() async {

    if (!_formKey.currentState!.validate()) return;

    final parsedSlots = int.tryParse(_memberSlotsController.text.trim());

    if (parsedSlots == null || parsedSlots < 1) {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content: Text('Jumlah kuota anggota tim minimal 1 orang'),

          backgroundColor: AppColors.error,

        ),

      );

      return;

    }

    _memberSlots = parsedSlots;

    if (_skillSlots.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content: Text('Minimal masukkan 1 keahlian yang dibutuhkan'),

          backgroundColor: AppColors.error,

        ),

      );

      return;

    }

    if (_targetPrograms.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content: Text('Pilih minimal 1 target program studi'),

          backgroundColor: AppColors.error,

        ),

      );

      return;

    }

    final totalWeight = _weights.values.fold<double>(0.0, (acc, v) => acc + v);

    if ((totalWeight - 1.0).abs() > 0.02) {

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(

          content: Text(

            'Total bobot kriteria SAW harus 100% (Saat ini: ${(totalWeight * 100).round()}%).',

          ),

          backgroundColor: AppColors.error,

        ),

      );

      return;

    }

    setState(() => _isSaving = true);

    final authProv = context.read<AuthProvider>();

    debugPrint('CURRENT USER ID: ${authProv.currentUser?.id}');

    debugPrint('CURRENT PROFILE ID: ${authProv.currentProfile?.id}');

    final projectProv = context.read<ProjectProvider>();

    final currentStudentId = authProv.currentUser?.id ?? '';

    final now = DateTime.now();

    final projectData = Project(

      id: widget.project?.id ?? 'proj-${const Uuid().v4().substring(0, 8)}',

      ownerId: (widget.project?.ownerId.isNotEmpty == true)

          ? widget.project!.ownerId

          : currentStudentId,

      title: _titleController.text.trim(),

      description: _descController.text.trim(),

      category: _selectedCategory,

      requiredSkills: _requiredSkills,

      skillSlots: _skillSlots,

      targetPrograms: _targetPrograms,

      targetCohorts: _targetCohorts,

      memberSlots: _memberSlots,

      filledSlots: widget.project?.filledSlots ?? 0,

      deadline: _deadline,

      status: widget.project?.status ?? ProjectStatus.open,

      criteriaWeights: _weights,

      preset: _selectedPreset,

      posterUrl: _posterUrl,

      createdAt: widget.project?.createdAt ?? now,

      updatedAt: now,

    );

    bool success;

    if (isEditing) {

      success = await projectProv.updateProject(projectData);

    } else {

      success = await projectProv.createProject(projectData);

    }

    if (!mounted) return;

    setState(() => _isSaving = false);

    if (success) {

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(

          content: Text(

            isEditing

                ? 'Proyek berhasil diperbarui!'

                : 'Proyek baru berhasil dibuat!',

          ),

          backgroundColor: AppColors.success,

        ),

      );

      Navigator.of(context).pop();

    } else {

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(

          content: Text(projectProv.errorMessage ?? 'Gagal menyimpan proyek'),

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

          title: Text(

            isEditing ? 'Edit Lowongan Proyek' : 'Buat Lowongan Proyek',

          ),

        ),

        body: SingleChildScrollView(

          padding: const EdgeInsets.all(20),

          child: Form(

            key: _formKey,

            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                // Title Field

                AppTextField(

                  label: 'Judul Proyek PJBL',

                  hint: 'Contoh: Sistem Cerdas Pemantau Sampah IoT',

                  controller: _titleController,

                  validator: (val) {

                    if (val == null || val.trim().isEmpty) {

                      return 'Judul proyek wajib diisi';

                    }

                    if (val.length < 5) {

                      return 'Judul minimal 5 karakter';

                    }

                    return null;

                  },

                ),

                const SizedBox(height: 16),

                // Description Field

                AppTextField(

                  label: 'Deskripsi Rencana Proyek',

                  hint:

                      'Jelaskan tujuan, ruang lingkup, dan peran yang dicari...',

                  controller: _descController,

                  maxLines: 4,

                  validator: (val) {

                    if (val == null || val.trim().isEmpty) {

                      return 'Deskripsi proyek wajib diisi';

                    }

                    if (val.length < 10) {

                      return 'Deskripsi minimal 10 karakter';

                    }

                    return null;

                  },

                ),

                const SizedBox(height: 16),

                // Poster / Pamflet Proyek (Opsional)

                const Text(

                  'Poster / Pamflet Proyek (Opsional)',

                  style: TextStyle(

                    fontSize: 13,

                    fontWeight: FontWeight.w600,

                    color: AppColors.textPrimary,

                  ),

                ),

                const SizedBox(height: 6),

                if (_posterUrl != null && _posterUrl!.isNotEmpty) ...[

                  ClipRRect(

                    borderRadius: BorderRadius.circular(12),

                    child: SizedBox(

                      width: double.infinity,

                      child: AspectRatio(

                        aspectRatio: 16 / 9,

                        child: Stack(

                          fit: StackFit.expand,

                          children: [

                            AppSmartImage(

                              imageSource: _posterUrl,

                              fit: BoxFit.cover,

                              fallbackIcon: Icons.image_outlined,

                              fallbackLabel: 'Pamflet Proyek',

                            ),

                            Positioned(

                              top: 8,

                              right: 8,

                              child: Material(

                                color: Colors.black54,

                                shape: const CircleBorder(),

                                child: IconButton(

                                  icon: const Icon(

                                    Icons.close_rounded,

                                    color: Colors.white,

                                    size: 20,

                                  ),

                                  tooltip: 'Hapus Poster',

                                  onPressed: () {

                                    setState(() => _posterUrl = null);

                                  },

                                ),

                              ),

                            ),

                          ],

                        ),

                      ),

                    ),

                  ),

                  const SizedBox(height: 8),

                  Align(

                    alignment: Alignment.centerLeft,

                    child: TextButton.icon(

                      onPressed: _openPosterPicker,

                      icon: const Icon(Icons.edit_outlined, size: 16),

                      label: const Text('Ganti Poster'),

                    ),

                  ),

                ] else ...[

                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      key: const Key('btn_open_poster_picker'),
                      onTap: _openPosterPicker,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 22,
                          horizontal: 16,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFBFDBFE),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight.withAlpha(50),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primary.withAlpha(80),
                                ),
                              ),
                              child: const Icon(
                                Icons.add_photo_alternate_rounded,
                                size: 26,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Upload Poster / Pamflet Proyek (Opsional)',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Pilih foto dari galeri HP, template, atau URL gambar pamflet',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF64748B),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: _isUploadingPoster
                                  ? null
                                  : () => _pickPosterFromGallery(),
                              icon: _isUploadingPoster
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.photo_library_outlined,
                                      size: 16,
                                    ),
                              label: Text(
                                _isUploadingPoster
                                    ? 'Mengunggah...'
                                    : 'Pilih Foto dari Galeri HP',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 40),
                                foregroundColor: AppColors.primary,
                                side: const BorderSide(
                                  color: AppColors.primary,
                                  width: 1.3,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextButton(
                              onPressed: _openPosterPicker,
                              style: TextButton.styleFrom(
                                minimumSize: const Size(0, 32),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                              ),
                              child: const Text(
                                'Atau pilih template / masukkan URL',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                ],

                const SizedBox(height: 16),

                // Category Field

                const Text(

                  'Kategori Proyek',

                  style: TextStyle(

                    fontSize: 13,

                    fontWeight: FontWeight.w600,

                    color: AppColors.textPrimary,

                  ),

                ),

                const SizedBox(height: 6),

                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _selectedCategory,

                  items: _categories.map((c) {

                    return DropdownMenuItem(value: c, child: Text(c));

                  }).toList(),

                  onChanged: (val) {

                    if (val != null) setState(() => _selectedCategory = val);

                  },

                  decoration: const InputDecoration(),

                ),

                const SizedBox(height: 16),

                // Member Slots Text Field (Numeric input only)

                AppTextField(

                  label: 'Jumlah Kuota Anggota Tim',

                  hint: 'Contoh: 3',

                  controller: _memberSlotsController,

                  keyboardType: TextInputType.number,

                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],

                  suffixText: 'Orang',

                  validator: (val) {

                    if (val == null || val.trim().isEmpty) {

                      return 'Jumlah kuota wajib diisi';

                    }

                    final n = int.tryParse(val.trim());

                    if (n == null || n < 1) {

                      return 'Kuota minimal 1 orang';

                    }

                    return null;

                  },

                  onChanged: (val) {

                    final n = int.tryParse(val.trim());

                    if (n != null && n >= 1) {

                      _memberSlots = n;

                    }

                  },

                ),

                const SizedBox(height: 16),

                // Keahlian Yang Dibutuhkan (Visual Mockup Match)

                const Text(

                  'Keahlian Yang Dibutuhkan',

                  style: TextStyle(

                    fontSize: 14,

                    fontWeight: FontWeight.w600,

                    color: AppColors.textPrimary,

                  ),

                ),

                const SizedBox(height: 8),

                Container(

                  decoration: BoxDecoration(

                    color: AppColors.surface,

                    borderRadius: BorderRadius.circular(16),

                    border: Border.all(color: AppColors.border),

                    boxShadow: [

                      BoxShadow(

                        color: Colors.black.withAlpha(10),

                        blurRadius: 6,

                        offset: const Offset(0, 2),

                      ),

                    ],

                  ),

                  padding: const EdgeInsets.symmetric(

                    horizontal: 16,

                    vertical: 12,

                  ),

                  child: Column(

                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [

                      // Top Input Row: Dropdown/text for Skill, input for count, and '+'

                      Row(

                        crossAxisAlignment: CrossAxisAlignment.center,

                        children: [

                          // Skill textfield with dropdown menu button

                          Expanded(

                            flex: 5,

                            child: TextFormField(

                              key: const Key('skill_input_field'),

                              controller: _skillInputController,

                              style: const TextStyle(fontSize: 14),

                              decoration: InputDecoration(

                                hintText: 'Skill',

                                isDense: true,

                                contentPadding: const EdgeInsets.symmetric(

                                  horizontal: 12,

                                  vertical: 10,

                                ),

                                border: const UnderlineInputBorder(),

                                suffixIcon: PopupMenuButton<String>(

                                  key: const Key('skill_dropdown_button'),

                                  icon: const Icon(

                                    Icons.arrow_drop_down_rounded,

                                    color: Colors.black87,

                                    size: 26,

                                  ),

                                  tooltip: 'Pilih Keahlian',

                                  onSelected: (val) {

                                    _skillInputController.text = val;

                                  },

                                  itemBuilder: (ctx) => _suggestedSkills.map((

                                    s,

                                  ) {

                                    return PopupMenuItem<String>(

                                      value: s,

                                      child: Text(

                                        s,

                                        style: const TextStyle(fontSize: 13),

                                      ),

                                    );

                                  }).toList(),

                                ),

                              ),

                              onFieldSubmitted: (_) => _addSkillSlot(),

                            ),

                          ),

                          const SizedBox(width: 8),

                          // Number of people

                          SizedBox(

                            width: 85,

                            child: TextFormField(

                              key: const Key('skill_count_field'),

                              controller: _skillCountController,

                              keyboardType: TextInputType.number,

                              inputFormatters: [

                                FilteringTextInputFormatter.digitsOnly,

                              ],

                              textAlign: TextAlign.center,

                              style: const TextStyle(fontSize: 14),

                              decoration: const InputDecoration(

                                hintText: '1',

                                suffixText: 'Org',

                                isDense: true,

                                contentPadding: EdgeInsets.symmetric(

                                  horizontal: 6,

                                  vertical: 10,

                                ),

                                border: UnderlineInputBorder(),

                              ),

                              onFieldSubmitted: (_) => _addSkillSlot(),

                            ),

                          ),

                          const SizedBox(width: 6),

                          // Plus (+) button to add skill

                          IconButton(

                            key: const Key('add_skill_slot_button'),

                            onPressed: _addSkillSlot,

                            icon: const Icon(

                              Icons.add_rounded,

                              size: 26,

                              color: Colors.black87,

                            ),

                            tooltip: 'Tambah Keahlian',

                            constraints: const BoxConstraints(

                              minWidth: 40,

                              minHeight: 40,

                            ),

                          ),

                        ],

                      ),

                      const SizedBox(height: 6),

                      // Skill list with underline divider matching user mock

                      if (_skillSlots.isEmpty)

                        const Padding(

                          padding: EdgeInsets.symmetric(vertical: 12),

                          child: Center(

                            child: Text(

                              'Belum ada keahlian ditambahkan. Pilih atau ketik skill di atas lalu klik +',

                              style: TextStyle(

                                fontSize: 12,

                                color: AppColors.textMuted,

                              ),

                              textAlign: TextAlign.center,

                            ),

                          ),

                        )

                      else

                        ..._skillSlots.entries.map((entry) {

                          return Container(

                            decoration: const BoxDecoration(

                              border: Border(

                                bottom: BorderSide(

                                  color: Colors.black87,

                                  width: 1.2,

                                ),

                              ),

                            ),

                            padding: const EdgeInsets.symmetric(

                              vertical: 10,

                              horizontal: 2,

                            ),

                            child: Row(

                              mainAxisAlignment: MainAxisAlignment.spaceBetween,

                              children: [

                                Text(

                                  entry.key,

                                  style: const TextStyle(

                                    fontSize: 15,

                                    fontWeight: FontWeight.w500,

                                    color: Colors.black87,

                                  ),

                                ),

                                Row(

                                  mainAxisSize: MainAxisSize.min,

                                  children: [

                                    Text(

                                      '${entry.value} Orang',

                                      style: const TextStyle(

                                        fontSize: 14,

                                        fontWeight: FontWeight.w500,

                                        color: Colors.black87,

                                      ),

                                    ),

                                    const SizedBox(width: 4),

                                    InkWell(

                                      key: Key('delete_skill_${entry.key}'),

                                      onTap: () => _removeSkillSlot(entry.key),

                                      borderRadius: BorderRadius.circular(16),

                                      child: const Padding(

                                        padding: EdgeInsets.all(6),

                                        child: Icon(

                                          Icons.close_rounded,

                                          size: 16,

                                          color: AppColors.textMuted,

                                        ),

                                      ),

                                    ),

                                  ],

                                ),

                              ],

                            ),

                          );

                        }),

                    ],

                  ),

                ),

                const SizedBox(height: 20),

                // Target Program Studi Chips (TRPL, TRI, TRE, MI)

                const Text(

                  'Target Program Studi',

                  style: TextStyle(

                    fontSize: 13,

                    fontWeight: FontWeight.w600,

                    color: AppColors.textPrimary,

                  ),

                ),

                const SizedBox(height: 6),

                Wrap(

                  spacing: 8,

                  runSpacing: 8,

                  children: _allPrograms.map((prog) {

                    final isSelected = _targetPrograms.contains(prog);

                    return FilterChip(

                      key: Key('prog_chip_$prog'),

                      label: Text(prog),

                      selected: isSelected,

                      onSelected: (selected) {

                        setState(() {

                          if (selected) {

                            _targetPrograms.add(prog);

                          } else {

                            _targetPrograms.remove(prog);

                          }

                        });

                      },

                    );

                  }).toList(),

                ),

                const SizedBox(height: 20),

                // Deadline Picker

                const Text(

                  'Batas Waktu Pendaftaran (Opsional)',

                  style: TextStyle(

                    fontSize: 13,

                    fontWeight: FontWeight.w600,

                    color: AppColors.textPrimary,

                  ),

                ),

                const SizedBox(height: 6),

                InkWell(

                  onTap: _pickDeadline,

                  borderRadius: BorderRadius.circular(12),

                  child: Container(

                    padding: const EdgeInsets.symmetric(

                      horizontal: 16,

                      vertical: 14,

                    ),

                    decoration: BoxDecoration(

                      color: AppColors.surface,

                      borderRadius: BorderRadius.circular(12),

                      border: Border.all(color: AppColors.border),

                    ),

                    child: Row(

                      mainAxisAlignment: MainAxisAlignment.spaceBetween,

                      children: [

                        Text(

                          _deadline != null

                              ? DateFormat('d MMMM yyyy').format(_deadline!)

                              : 'Pilih Batas Waktu...',

                          style: TextStyle(

                            fontSize: 14,

                            color: _deadline != null

                                ? AppColors.textPrimary

                                : AppColors.textMuted,

                          ),

                        ),

                        const Icon(

                          Icons.calendar_month_rounded,

                          color: AppColors.primary,

                          size: 20,

                        ),

                      ],

                    ),

                  ),

                ),

                const SizedBox(height: 24),

                const Divider(),

                const SizedBox(height: 16),

                // SAW Criteria Prioritization & Weighting Card (Selaras Web)

                Builder(

                  builder: (context) {

                    final sum = _weights.values.fold<double>(

                      0.0,

                      (acc, v) => acc + v,

                    );

                    final isValid = (sum - 1.0).abs() <= 0.02;

                    final isCustom = _selectedPreset == 'Custom' ||

                        _selectedPreset == 'Kustom';

                    final activePreset = isCustom

                        ? 'Custom'

                        : (_officialPresets.contains(_selectedPreset)

                            ? _selectedPreset

                            : 'Standar Berimbang');

                    final dropdownPresets = [..._officialPresets, 'Custom'];

                    Widget buildPresetCard(String preset) {

                      final isSelected = activePreset == preset;

                      final desc = _presetDescriptions[preset] ?? '';

                      return InkWell(

                        key: Key('preset_chip_$preset'),

                        borderRadius: BorderRadius.circular(8),

                        onTap: () => _onPresetChanged(preset),

                        child: Container(

                          padding: const EdgeInsets.symmetric(

                            horizontal: 12,

                            vertical: 10,

                          ),

                          decoration: BoxDecoration(

                            color: isSelected

                                ? const Color(0xFFEFF6FF)

                                : Colors.white,

                            borderRadius: BorderRadius.circular(8),

                            border: Border.all(

                              color: isSelected

                                  ? const Color(0xFF2563EB)

                                  : const Color(0xFFE2E8F0),

                              width: isSelected ? 2.0 : 1.0,

                            ),

                          ),

                          child: Column(

                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [

                              Row(

                                crossAxisAlignment: CrossAxisAlignment.start,

                                children: [

                                  Expanded(

                                    child: Text(

                                      preset,

                                      style: TextStyle(

                                        fontSize: 12,

                                        fontWeight: FontWeight.w800,

                                        color: isSelected

                                            ? const Color(0xFF1D4ED8)

                                            : const Color(0xFF1E293B),

                                      ),

                                    ),

                                  ),

                                  if (isSelected) ...[

                                    const SizedBox(width: 4),

                                    Container(

                                      padding: const EdgeInsets.symmetric(

                                        horizontal: 6,

                                        vertical: 2,

                                      ),

                                      decoration: BoxDecoration(

                                        color: const Color(0xFF2563EB),

                                        borderRadius: BorderRadius.circular(4),

                                      ),

                                      child: const Text(

                                        'Aktif',

                                        style: TextStyle(

                                          fontSize: 9.5,

                                          fontWeight: FontWeight.w800,

                                          color: Colors.white,

                                        ),

                                      ),

                                    ),

                                  ],

                                ],

                              ),

                              const SizedBox(height: 4),

                              Text(

                                desc,

                                style: const TextStyle(

                                  fontSize: 10.5,

                                  color: Color(0xFF64748B),

                                  height: 1.35,

                                ),

                              ),

                            ],

                          ),

                        ),

                      );

                    }

                    Widget buildCriterionBox(MapEntry<String, String> item) {

                      final weight = _weights[item.key] ?? 0.0;

                      final pct = (weight * 100).round();

                      return Container(

                        padding: const EdgeInsets.symmetric(

                          horizontal: 6,

                          vertical: 8,

                        ),

                        decoration: BoxDecoration(

                          color: const Color(0xFFF8FAFC),

                          borderRadius: BorderRadius.circular(6),

                          border: Border.all(color: const Color(0xFFE2E8F0)),

                        ),

                        child: Column(

                          mainAxisSize: MainAxisSize.min,

                          children: [

                            Text(

                              '$pct%',

                              style: const TextStyle(

                                fontSize: 14,

                                fontWeight: FontWeight.w900,

                                color: Color(0xFF1E293B),

                              ),

                            ),

                            const SizedBox(height: 2),

                            Text(

                              item.value,

                              textAlign: TextAlign.center,

                              style: const TextStyle(

                                fontSize: 10,

                                fontWeight: FontWeight.w600,

                                color: Color(0xFF64748B),

                              ),

                            ),

                          ],

                        ),

                      );

                    }

                    return Container(

                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(

                        color: const Color(0xFFF8FAFC),

                        borderRadius: BorderRadius.circular(12),

                        border: Border.all(color: const Color(0xFFE2E8F0)),

                      ),

                      child: Column(

                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [

                          // Header

                          Row(

                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [

                              const Expanded(

                                child: Column(

                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  children: [

                                    Row(

                                      children: [

                                        Icon(

                                          Icons.tune_rounded,

                                          size: 16,

                                          color: Color(0xFF2563EB),

                                        ),

                                        SizedBox(width: 6),

                                        Expanded(

                                          child: Text(

                                            'Pengaturan Rekomendasi Anggota',

                                            style: TextStyle(

                                              fontSize: 13.5,

                                              fontWeight: FontWeight.w800,

                                              color: Color(0xFF1E293B),

                                            ),

                                          ),

                                        ),

                                      ],

                                    ),

                                    SizedBox(height: 3),

                                    Text(

                                      'Tentukan prioritas kriteria penilaian rekomendasi anggota tim (SPK SAW)',

                                      style: TextStyle(

                                        fontSize: 11.5,

                                        color: Color(0xFF64748B),

                                        height: 1.3,

                                      ),

                                    ),

                                  ],

                                ),

                              ),

                              const SizedBox(width: 8),

                              Container(

                                padding: const EdgeInsets.symmetric(

                                  horizontal: 10,

                                  vertical: 5,

                                ),

                                decoration: BoxDecoration(

                                  color: isValid

                                      ? const Color(0xFFECFDF5)

                                      : AppColors.error.withAlpha(25),

                                  borderRadius: BorderRadius.circular(6),

                                  border: Border.all(

                                    color: isValid

                                        ? const Color(0xFFA7F3D0)

                                        : AppColors.error,

                                  ),

                                ),

                                child: Text(

                                  'Total Bobot: ${(sum * 100).round()}%',

                                  key: const Key('total_saw_weight_badge'),

                                  style: TextStyle(

                                    fontSize: 11,

                                    fontWeight: FontWeight.w800,

                                    color: isValid

                                        ? const Color(0xFF047857)

                                        : AppColors.error,

                                  ),

                                ),

                              ),

                            ],

                          ),

                          const SizedBox(height: 14),

                          // Dropdown Pilihan Preset Rekomendasi

                          const Text(

                            'Pilihan Preset Rekomendasi:',

                            style: TextStyle(

                              fontSize: 11.5,

                              fontWeight: FontWeight.w700,

                              color: Color(0xFF475569),

                            ),

                          ),

                          const SizedBox(height: 6),

                          DropdownButtonFormField<String>(

                            value: activePreset,

                            isExpanded: true,

                            decoration: InputDecoration(

                              filled: true,

                              fillColor: Colors.white,

                              contentPadding: const EdgeInsets.symmetric(

                                horizontal: 12,

                                vertical: 10,

                              ),

                              border: OutlineInputBorder(

                                borderRadius: BorderRadius.circular(8),

                                borderSide: const BorderSide(

                                  color: Color(0xFFCBD5E1),

                                ),

                              ),

                              enabledBorder: OutlineInputBorder(

                                borderRadius: BorderRadius.circular(8),

                                borderSide: const BorderSide(

                                  color: Color(0xFFCBD5E1),

                                ),

                              ),

                            ),

                            items: dropdownPresets.map((preset) {

                              final desc = _presetDescriptions[preset] ?? '';

                              return DropdownMenuItem<String>(

                                value: preset,

                                child: Text(

                                  '$preset — $desc',

                                  maxLines: 1,

                                  overflow: TextOverflow.ellipsis,

                                  style: const TextStyle(

                                    fontSize: 12.5,

                                    fontWeight: FontWeight.w600,

                                    color: Color(0xFF1E293B),

                                  ),

                                ),

                              );

                            }).toList(),

                            onChanged: (val) {

                              if (val != null) _onPresetChanged(val);

                            },

                          ),

                          const SizedBox(height: 10),

                          // 4 Pilihan Kartu Preset (Grid 2x2) + Custom Card

                          IntrinsicHeight(

                            child: Row(

                              crossAxisAlignment: CrossAxisAlignment.stretch,

                              children: [

                                Expanded(

                                  child: buildPresetCard(_officialPresets[0]),

                                ),

                                const SizedBox(width: 8),

                                Expanded(

                                  child: buildPresetCard(_officialPresets[1]),

                                ),

                              ],

                            ),

                          ),

                          const SizedBox(height: 8),

                          IntrinsicHeight(

                            child: Row(

                              crossAxisAlignment: CrossAxisAlignment.stretch,

                              children: [

                                Expanded(

                                  child: buildPresetCard(_officialPresets[2]),

                                ),

                                const SizedBox(width: 8),

                                Expanded(

                                  child: buildPresetCard(_officialPresets[3]),

                                ),

                              ],

                            ),

                          ),

                          const SizedBox(height: 8),

                          SizedBox(

                            width: double.infinity,

                            child: buildPresetCard('Custom'),

                          ),

                          const SizedBox(height: 12),

                          // Rincian 5 Kriteria Bobot

                          Container(

                            padding: const EdgeInsets.all(12),

                            decoration: BoxDecoration(

                              color: Colors.white,

                              borderRadius: BorderRadius.circular(8),

                              border: Border.all(

                                color: const Color(0xFFE2E8F0),

                              ),

                            ),

                            child: Column(

                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [

                                Row(

                                  mainAxisAlignment:

                                      MainAxisAlignment.spaceBetween,

                                  children: [

                                    Expanded(

                                      child: Text(

                                        'RINCIAN 5 KRITERIA BOBOT (${activePreset.toUpperCase()}):',

                                        style: const TextStyle(

                                          fontSize: 11,

                                          fontWeight: FontWeight.w700,

                                          color: Color(0xFF334155),

                                          letterSpacing: 0.3,

                                        ),

                                      ),

                                    ),

                                    const SizedBox(width: 8),

                                    Text(

                                      'Total Bobot — ${(sum * 100).round()}%',

                                      style: const TextStyle(

                                        fontSize: 11,

                                        fontWeight: FontWeight.w800,

                                        color: Color(0xFF047857),

                                      ),

                                    ),

                                  ],

                                ),

                                const SizedBox(height: 8),

                                if (isCustom)

                                  Column(

                                    children: _criteriaSummaryOrder.map((item) {

                                      final weight = _weights[item.key] ?? 0.0;

                                      final pct = (weight * 100).round();

                                      final isLocked = _lockedWeights.contains(item.key);

                                      return Container(

                                        margin: const EdgeInsets.only(bottom: 8),

                                        padding: const EdgeInsets.symmetric(

                                          horizontal: 10,

                                          vertical: 6,

                                        ),

                                        decoration: BoxDecoration(

                                          color: isLocked

                                              ? const Color(0xFFFFFBEB)

                                              : const Color(0xFFF8FAFC),

                                          borderRadius: BorderRadius.circular(8),

                                          border: Border.all(

                                            color: isLocked

                                                ? const Color(0xFFFCD34D)

                                                : const Color(0xFFE2E8F0),

                                          ),

                                        ),

                                        child: Column(

                                          children: [

                                            Row(

                                              mainAxisAlignment:

                                                  MainAxisAlignment.spaceBetween,

                                              children: [

                                                Expanded(

                                                  child: Text(

                                                    item.value,

                                                    style: const TextStyle(

                                                      fontSize: 12,

                                                      fontWeight: FontWeight.w700,

                                                      color: Color(0xFF334155),

                                                    ),

                                                  ),

                                                ),

                                                InkWell(

                                                  key: Key('lock_weight_${item.key}'),

                                                  borderRadius: BorderRadius.circular(6),

                                                  onTap: () => _toggleWeightLock(item.key),

                                                  child: Container(

                                                    padding: const EdgeInsets.symmetric(

                                                      horizontal: 8,

                                                      vertical: 3,

                                                    ),

                                                    decoration: BoxDecoration(

                                                      color: isLocked

                                                          ? const Color(0xFFFEF3C7)

                                                          : Colors.white,

                                                      borderRadius: BorderRadius.circular(6),

                                                      border: Border.all(

                                                        color: isLocked

                                                            ? const Color(0xFFF59E0B)

                                                            : const Color(0xFFCBD5E1),

                                                      ),

                                                    ),

                                                    child: Row(

                                                      mainAxisSize: MainAxisSize.min,

                                                      children: [

                                                        Icon(

                                                          isLocked

                                                              ? Icons.lock_rounded

                                                              : Icons.lock_open_rounded,

                                                          size: 12,

                                                          color: isLocked

                                                              ? const Color(0xFFB45309)

                                                              : const Color(0xFF64748B),

                                                        ),

                                                        const SizedBox(width: 4),

                                                        Text(

                                                          isLocked ? 'Terkunci' : 'Kunci',

                                                          style: TextStyle(

                                                            fontSize: 10.5,

                                                            fontWeight: FontWeight.w700,

                                                            color: isLocked

                                                                ? const Color(0xFFB45309)

                                                                : const Color(0xFF64748B),

                                                          ),

                                                        ),

                                                      ],

                                                    ),

                                                  ),

                                                ),

                                                const SizedBox(width: 6),

                                                Container(

                                                  padding:

                                                      const EdgeInsets.symmetric(

                                                    horizontal: 8,

                                                    vertical: 2,

                                                  ),

                                                  decoration: BoxDecoration(

                                                    color: isLocked

                                                        ? const Color(0xFFFEF3C7)

                                                        : const Color(0xFFEFF6FF),

                                                    borderRadius:

                                                        BorderRadius.circular(6),

                                                  ),

                                                  child: Text(

                                                    '$pct%',

                                                    style: TextStyle(

                                                      fontSize: 12,

                                                      fontWeight: FontWeight.w800,

                                                      color: isLocked

                                                          ? const Color(0xFFB45309)

                                                          : const Color(0xFF2563EB),

                                                    ),

                                                  ),

                                                ),

                                              ],

                                            ),

                                            SliderTheme(

                                              data: SliderTheme.of(context)

                                                  .copyWith(

                                                activeTrackColor: isLocked

                                                    ? const Color(0xFFD97706)

                                                    : const Color(0xFF2563EB),

                                                thumbColor: isLocked

                                                    ? const Color(0xFFD97706)

                                                    : const Color(0xFF2563EB),

                                                inactiveTrackColor:

                                                    const Color(0xFFE2E8F0),

                                                trackHeight: 3.5,

                                                thumbShape:

                                                    const RoundSliderThumbShape(

                                                  enabledThumbRadius: 7,

                                                ),

                                              ),

                                              child: Slider(

                                                key: Key('slider_${item.key}'),

                                                value: weight.clamp(0.0, 1.0),

                                                min: 0.0,

                                                max: 1.0,

                                                divisions: 20,

                                                onChanged: isLocked

                                                    ? null

                                                    : (val) =>

                                                        _onWeightSliderChanged(

                                                            item.key, val),

                                              ),

                                            ),

                                          ],

                                        ),

                                      );

                                    }).toList(),

                                  )

                                else

                                  LayoutBuilder(

                                  builder: (context, constraints) {

                                    if (constraints.maxWidth >= 460) {

                                      return Row(

                                        children: [

                                          for (

                                            var i = 0;

                                            i < _criteriaSummaryOrder.length;

                                            i++

                                          ) ...[

                                            if (i > 0) const SizedBox(width: 6),

                                            Expanded(

                                              child: buildCriterionBox(

                                                _criteriaSummaryOrder[i],

                                              ),

                                            ),

                                          ],

                                        ],

                                      );

                                    }

                                    return Column(

                                      children: [

                                        Row(

                                          children: [

                                            Expanded(

                                              child: buildCriterionBox(

                                                _criteriaSummaryOrder[0],

                                              ),

                                            ),

                                            const SizedBox(width: 6),

                                            Expanded(

                                              child: buildCriterionBox(

                                                _criteriaSummaryOrder[1],

                                              ),

                                            ),

                                            const SizedBox(width: 6),

                                            Expanded(

                                              child: buildCriterionBox(

                                                _criteriaSummaryOrder[2],

                                              ),

                                            ),

                                          ],

                                        ),

                                        const SizedBox(height: 6),

                                        Row(

                                          children: [

                                            Expanded(

                                              child: buildCriterionBox(

                                                _criteriaSummaryOrder[3],

                                              ),

                                            ),

                                            const SizedBox(width: 6),

                                            Expanded(

                                              child: buildCriterionBox(

                                                _criteriaSummaryOrder[4],

                                              ),

                                            ),

                                          ],

                                        ),

                                      ],

                                    );

                                  },

                                ),

                              ],

                            ),

                          ),

                        ],

                      ),

                    );

                  },

                ),

                const SizedBox(height: 32),

                // Submit Button

                AppButton(

                  label: isEditing

                      ? 'Simpan Perubahan'

                      : 'Terbitkan Lowongan Proyek',

                  isLoading: _isSaving,

                  onPressed: _handleSubmit,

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
