import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/models/portfolio_item.dart';

class SubmitPortfolioBottomSheet extends StatefulWidget {
  final String title;
  final FutureOr<void> Function(PortfolioItem item) onSubmit;

  const SubmitPortfolioBottomSheet({
    super.key,
    this.title = 'Upload Sertifikat (PDF)',
    required this.onSubmit,
  });

  static Future<void> show(
    BuildContext context, {
    String title = 'Upload Sertifikat (PDF)',
    required FutureOr<void> Function(PortfolioItem item) onSubmit,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SubmitPortfolioBottomSheet(
        title: title,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<SubmitPortfolioBottomSheet> createState() =>
      _SubmitPortfolioBottomSheetState();
}

class _SubmitPortfolioBottomSheetState
    extends State<SubmitPortfolioBottomSheet> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _linkController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  String? _selectedPdfPath;
  String? _selectedFileName;
  int? _selectedFileSize;
  bool _isSubmitting = false;

  static const int _maxFileSizeBytes = 10 * 1024 * 1024; // 10 MB

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  Future<void> _pickPdfFile() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (file == null) {
        return;
      }

      final ext = file.extension?.toLowerCase();

      // 1. Validasi format file harus PDF
      if (ext != 'pdf') {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Format file ditolak. Sertifikat harus berupa dokumen PDF (.pdf).',
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      // 2. Validasi ukuran file maksimal 10 MB
      final fileSize = file.lengthSync() ?? (await file.length()) ?? 0;
      if (fileSize > _maxFileSizeBytes) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Ukuran file PDF melebihi batas 10 MB (${_formatFileSize(fileSize)}). Silakan pilih dokumen lain.',
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      final resolvedPath = file.path ?? file.name;

      setState(() {
        _selectedPdfPath = resolvedPath;
        _selectedFileName = file.name;
        _selectedFileSize = fileSize;

        if (_titleController.text.trim().isEmpty) {
          final cleanTitle = file.name
              .replaceAll(RegExp(r'\.pdf$', caseSensitive: false), '')
              .replaceAll(RegExp(r'[_-]'), ' ');
          _titleController.text = cleanTitle;
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih file PDF: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: 'Pilih Tanggal Sertifikat / Terbit',
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _handleSubmit() async {
    final title = _titleController.text.trim();
    final desc = _descController.text.trim();
    final link = _linkController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Judul sertifikat / portofolio wajib diisi'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (desc.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Keterangan / deskripsi sertifikat wajib diisi'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final effectivePdf = _selectedPdfPath ??
        (link.toLowerCase().endsWith('.pdf') ? link : null);

    if (effectivePdf == null || effectivePdf.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Silakan pilih dokumen sertifikat berformat PDF (.pdf) terlebih dahulu.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final newItem = PortfolioItem(
        id: 'cert-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        description: desc,
        imageUrl: null,
        link: effectivePdf,
        date: _selectedDate,
        verificationStatus: 'verified',
        reviewerNotes: 'Dokumen sertifikat PDF resmi berhasil disimpan.',
        verifiedAt: DateTime.now(),
      );

      final result = widget.onSubmit(newItem);
      if (result is Future) {
        await result;
      }

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan sertifikat: $e'),
            backgroundColor: AppColors.error,
          ),
        );
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final formattedDate =
        '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';

    return Container(
      constraints: BoxConstraints(
        maxHeight: mediaQuery.size.height * 0.90,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 44,
              height: 4.5,
              margin: const EdgeInsets.only(top: 10, bottom: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFDC2626), Color(0xFFB91C1C)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33DC2626),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.picture_as_pdf_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Unggah dokumen sertifikat resmi berformat PDF (.pdf)',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF64748B),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                  onPressed: () => Navigator.of(context).pop(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // Scrollable Body
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 18,
                right: 18,
                top: 14,
                bottom: mediaQuery.viewInsets.bottom + 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info Callout
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.verified_rounded,
                          size: 18,
                          color: Color(0xFF2563EB),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Sertifikat berformat PDF akan disimpan ke server profil mahasiswa untuk melengkapi portofolio dan mendukung skor rekomendasi tim SPK SAW.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF1E40AF),
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Field 1: Judul
                  AppTextField(
                    label: 'Judul Sertifikat / Portofolio *',
                    hint: 'Contoh: Sertifikat Juara 1 Gemastik UI/UX',
                    controller: _titleController,
                  ),
                  const SizedBox(height: 14),

                  // Field 2: Deskripsi
                  AppTextField(
                    label: 'Keterangan / Deskripsi *',
                    hint:
                        'Deskripsikan pencapaian, peran, atau isi sertifikat...',
                    controller: _descController,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 14),

                  // Field 3: Tautan Kredensial (Opsional)
                  AppTextField(
                    label: 'Tautan Kredensial / Karya (Opsional)',
                    hint:
                        'https://credentials.example.com atau link figma / github',
                    controller: _linkController,
                    keyboardType: TextInputType.url,
                    prefixIcon: const Icon(
                      Icons.link_rounded,
                      size: 20,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Field 4: Tanggal Sertifikat / Terbit
                  const Text(
                    'Tanggal Sertifikat / Terbit',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 18,
                            color: Color(0xFF64748B),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            formattedDate,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const Spacer(),
                          const Text(
                            'Ubah Tanggal',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2563EB),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Field 5: Pilih Dokumen Sertifikat (PDF)
                  const Text(
                    'Pilih Dokumen Sertifikat (PDF):',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 8),

                  if (_selectedPdfPath != null &&
                      _selectedPdfPath!.isNotEmpty) ...[
                    // Preview Dokumen PDF Terpilih
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFFECACA),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFFCA5A5),
                              ),
                            ),
                            child: const Icon(
                              Icons.picture_as_pdf_rounded,
                              size: 26,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDC2626),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        'PDF',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    if (_selectedFileSize != null)
                                      Text(
                                        _formatFileSize(_selectedFileSize!),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF64748B),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _selectedFileName ?? 'dokumen_sertifikat.pdf',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F172A),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'File PDF siap disimpan ke profil',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF16A34A),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.refresh_rounded,
                              color: Color(0xFF2563EB),
                            ),
                            tooltip: 'Pilih File PDF Lain',
                            onPressed: _pickPdfFile,
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              color: Color(0xFFEF4444),
                            ),
                            tooltip: 'Hapus Pilihan',
                            onPressed: () {
                              setState(() {
                                _selectedPdfPath = null;
                                _selectedFileName = null;
                                _selectedFileSize = null;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    // Dropzone Container untuk PDF
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 24,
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
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFFFECACA),
                              ),
                            ),
                            child: const Icon(
                              Icons.picture_as_pdf_rounded,
                              size: 28,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Pilih Dokumen Sertifikat (PDF)',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Format yang didukung hanya dokumen PDF (.pdf) maks 10 MB',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF64748B),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 14),
                          OutlinedButton.icon(
                            key: const Key('btn_pick_portfolio_pdf'),
                            onPressed: _pickPdfFile,
                            icon: const Icon(
                              Icons.file_open_rounded,
                              size: 16,
                            ),
                            label: const Text(
                              'Pilih File PDF dari Perangkat',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFDC2626),
                              side: const BorderSide(
                                color: Color(0xFFDC2626),
                                width: 1.3,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Bottom Button Submit: "Simpan Perubahan Profil"
                  const SizedBox(height: 24),
                  AppButton(
                    label: 'Simpan Perubahan Profil',
                    icon: Icons.save_rounded,
                    isLoading: _isSubmitting,
                    onPressed: _handleSubmit,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
