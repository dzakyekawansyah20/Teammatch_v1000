import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../projects/domain/models/project.dart';
import '../../../projects/presentation/providers/project_provider.dart';
import '../../../projects/presentation/widgets/project_card.dart';

class DiscoveryScreen extends StatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  State<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = const [
    'Semua',
    'IoT & Lingkungan',
    'EdTech',
    'Healthcare',
    'Artificial Intelligence',
    'Mobile',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterModal(BuildContext context) {
    final projectProv = context.read<ProjectProvider>();
    String tempProgram = projectProv.selectedStudyProgram;
    int? tempCohort = projectProv.selectedCohort;
    ProjectStatus? tempStatus = projectProv.selectedStatus;

    final programs = const [
      'Semua',
      'Teknik Informatika',
      'Sistem Informasi',
      'Desain Komunikasi Visual',
      'Teknik Komputer',
    ];

    final cohorts = const [null, 2021, 2022, 2023, 2024];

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
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 5,
                        margin: const EdgeInsets.only(bottom: 16),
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
                          child: Row(
                            children: [
                              Icon(
                                Icons.tune_rounded,
                                size: 20,
                                color: AppColors.primary,
                              ),
                              SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Filter Proyek & Kriteria',
                                  style: AppTypography.headingMedium,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              tempProgram = 'Semua';
                              tempCohort = null;
                              tempStatus = null;
                            });
                          },
                          child: const Text(
                            'Reset',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Target Program Studi
                    const Text(
                      'Target Program Studi',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: tempProgram,
                      items: programs.map((p) {
                        return DropdownMenuItem(
                          value: p,
                          child: Text(p, overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => tempProgram = val);
                        }
                      },
                      decoration: const InputDecoration(),
                    ),
                    const SizedBox(height: 16),

                    // Target Angkatan
                    const Text(
                      'Target Tahun Angkatan',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<int?>(
                      isExpanded: true,
                      initialValue: tempCohort,
                      items: cohorts.map((c) {
                        return DropdownMenuItem(
                          value: c,
                          child: Text(
                            c == null ? 'Semua Angkatan' : 'Angkatan $c',
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setModalState(() => tempCohort = val);
                      },
                      decoration: const InputDecoration(),
                    ),
                    const SizedBox(height: 16),

                    // Status Lowongan
                    const Text(
                      'Status Lowongan',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        ChoiceChip(
                          label: const Text('Semua'),
                          selected: tempStatus == null,
                          onSelected: (_) {
                            setModalState(() => tempStatus = null);
                          },
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Buka'),
                          selected: tempStatus == ProjectStatus.open,
                          onSelected: (_) {
                            setModalState(
                              () => tempStatus = ProjectStatus.open,
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Ditutup'),
                          selected: tempStatus == ProjectStatus.closed,
                          onSelected: (_) {
                            setModalState(
                              () => tempStatus = ProjectStatus.closed,
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Apply Button
                    AppButton(
                      label: 'Terapkan Filter',
                      onPressed: () {
                        projectProv.setStudyProgram(tempProgram);
                        projectProv.setCohort(tempCohort);
                        projectProv.setStatus(tempStatus);
                        Navigator.of(ctx).pop();
                      },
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

  @override
  Widget build(BuildContext context) {
    final projectProv = context.watch<ProjectProvider>();
    final hasActiveFilter =
        projectProv.selectedStudyProgram != 'Semua' ||
        projectProv.selectedCohort != null ||
        projectProv.selectedStatus != null;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Jelajah Proyek'),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: AppTextField(
              hint: 'Cari proyek, deskripsi, atau keahlian...',
              controller: _searchController,
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        projectProv.setSearchQuery('');
                      },
                    )
                  : null,
              onChanged: (val) {
                projectProv.setSearchQuery(val);
              },
            ),
          ),

          // Horizontal Categories
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: _categories.map((cat) {
                final isSelected = projectProv.selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(cat),
                    selected: isSelected,
                    backgroundColor: AppColors.surface,
                    selectedColor: AppColors.primary,
                    checkmarkColor: Colors.white,
                    showCheckmark: false,
                    shape: const StadiumBorder(),
                    elevation: isSelected ? 2 : 0,
                    shadowColor: AppColors.primary.withAlpha(70),
                    side: BorderSide(
                      color: isSelected
                          ? AppColors.primary
                          : const Color(0xFFBFDBFE),
                      width: 1,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    labelStyle: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? Colors.white
                          : AppColors.textSecondary,
                    ),
                    onSelected: (_) {
                      projectProv.setCategory(cat);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 4),

          // Filter & Counter Bar di Bawah Kategori Chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Menampilkan ${projectProv.projects.length} Proyek',
                          style: AppTypography.caption.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (hasActiveFilter ||
                          projectProv.selectedCategory != 'Semua' ||
                          projectProv.searchQuery.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            projectProv.resetFilters();
                          },
                          child: const Text(
                            'Reset',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Tooltip(
                  message: 'Filter Lanjutan',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => _showFilterModal(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: hasActiveFilter
                            ? const Color(0xFFDBEAFE)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: hasActiveFilter
                              ? const Color(0xFF93C5FD)
                              : const Color(0xFFBFDBFE),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.tune_rounded,
                            size: 16,
                            color: hasActiveFilter
                                ? const Color(0xFF1D4ED8)
                                : AppColors.textPrimary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Filter Lanjutan',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: hasActiveFilter
                                  ? const Color(0xFF1D4ED8)
                                  : AppColors.textPrimary,
                            ),
                          ),
                          if (hasActiveFilter) ...[
                            const SizedBox(width: 4),
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF1D4ED8),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Project List with Loading, Empty, and Error States
          Expanded(
            child: Builder(
              builder: (context) {
                if (projectProv.isLoading) {
                  return const LoadingView(
                    message: 'Memuat lowongan proyek...',
                  );
                }

                if (projectProv.errorMessage != null) {
                  return ErrorView(
                    message: projectProv.errorMessage!,
                    onRetry: () => projectProv.fetchProjects(),
                  );
                }

                if (projectProv.projects.isEmpty) {
                  return EmptyView(
                    icon: Icons.search_off_rounded,
                    title: 'Tidak Ada Proyek Ditemukan',
                    message:
                        'Coba ubah kata kunci pencarian atau reset filter kategori.',
                    actionLabel: 'Reset Semua Filter',
                    onAction: () {
                      _searchController.clear();
                      projectProv.resetFilters();
                    },
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => projectProv.fetchProjects(),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    itemCount: projectProv.projects.length,
                    itemBuilder: (context, index) {
                      final project = projectProv.projects[index];
                      return ProjectCard(
                        project: project,
                        onTap: () {
                          Navigator.of(context).pushNamed(
                            AppRoutes.projectDetail,
                            arguments: project,
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
