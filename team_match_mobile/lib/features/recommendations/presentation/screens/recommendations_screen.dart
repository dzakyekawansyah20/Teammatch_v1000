import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../chat/presentation/providers/chat_provider.dart';
import '../../../profile/domain/models/student_profile.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../../projects/domain/models/project.dart';
import '../../../projects/presentation/providers/project_provider.dart';
import '../providers/recommendation_provider.dart';
import '../widgets/recommendation_card.dart';
import '../../domain/services/saw_engine.dart';

class RecommendationsScreen extends StatefulWidget {
  final Project? initialProject;

  const RecommendationsScreen({super.key, this.initialProject});

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  Project? _currentProject;
  String? _lastFetchedProjectId;
  String _selectedPreset = 'Standar Berimbang';

  @override
  void initState() {
    super.initState();
    _currentProject = widget.initialProject;
    if (_currentProject?.presetRekomendasi != null &&
        _currentProject!.presetRekomendasi!.isNotEmpty) {
      _selectedPreset = _currentProject!.presetRekomendasi!;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndInitProject();
    });
  }

  void _checkAndInitProject() {
    if (!mounted) return;
    final projectProv = context.read<ProjectProvider>();
    final profileProv = context.read<ProfileProvider>();
    final recProv = context.read<RecommendationProvider>();

    if (projectProv.projects.isNotEmpty && profileProv.allProfiles.isNotEmpty) {
      final defaultProj =
          widget.initialProject ??
          _currentProject ??
          projectProv.projects.first;
      if (_currentProject != defaultProj) {
        setState(() {
          _currentProject = defaultProj;
          if (defaultProj.presetRekomendasi != null &&
              defaultProj.presetRekomendasi!.isNotEmpty) {
            _selectedPreset = defaultProj.presetRekomendasi!;
          }
        });
      }
      if (_lastFetchedProjectId != defaultProj.id) {
        _lastFetchedProjectId = defaultProj.id;
        recProv.fetchRecommendations(
          project: defaultProj,
          allProfiles: profileProv.allProfiles,
          preset: _selectedPreset,
        );
      }
    }
  }

  void _handleStartChat(String candidateId) async {
    final authProv = context.read<AuthProvider>();
    final chatProv = context.read<ChatProvider>();
    final currentStudentId =
        authProv.currentProfile?.id ?? authProv.currentUser?.id;

    if (currentStudentId == null) return;

    try {
      await chatProv.openChatWith(
        currentUserId: currentStudentId,
        otherUserId: candidateId,
      );
      if (mounted) {
        Navigator.of(context).pushNamed(AppRoutes.chatRoom);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal memulai percakapan privat.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileProv = context.watch<ProfileProvider>();
    final recProv = context.watch<RecommendationProvider>();

    return Container(
      decoration: AppColors.atmosphericDecoration,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: Navigator.of(context).canPop()
              ? IconButton(
                  key: const Key('recommendations_back_button'),
                  icon: const Icon(Icons.arrow_back_rounded),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => Navigator.of(context).pop(),
                )
              : null,
          title: const Text('Rekomendasi Anggota Tim'),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Kotak Judul Proyek Rekomendasi (Elegan & Berlatar Belakang)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 6),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFEFF6FF), // Blue-50
                    Color(0xFFDBEAFE), // Blue-100
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFBFDBFE), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(20),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.folder_special_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Target Proyek PJBL',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                      if (_currentProject?.category != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: const Color(0xFFBFDBFE)),
                          ),
                          child: Text(
                            _currentProject!.category,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _currentProject?.title ?? 'Proyek PJBL',
                    key: const Key('recommendations_project_title'),
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (_currentProject != null) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.people_alt_outlined,
                              size: 14,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${_currentProject!.filledSlots}/${_currentProject!.memberSlots} Anggota Terisi',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        if (_currentProject!.deadline != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.event_note_outlined,
                                size: 14,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                DateFormatter.formatShortDate(
                                  _currentProject!.deadline!,
                                ),
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // Preset Bobot Kriteria SAW
            Container(
              margin: const EdgeInsets.fromLTRB(16, 2, 16, 6),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    const Icon(Icons.tune_rounded, size: 16, color: AppColors.primary),
                    const SizedBox(width: 8),
                    const Text(
                      'Preset:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ...[
                      'Standar Berimbang',
                      'Fokus Akademik',
                      'Fokus Portofolio',
                      'Fokus Keahlian',
                    ].map((presetName) {
                      final isSelected = _selectedPreset == presetName;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          key: Key('preset_chip_$presetName'),
                          label: Text(presetName),
                          selected: isSelected,
                          labelStyle: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                          ),
                          selectedColor: AppColors.primary,
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                            side: BorderSide(
                              color: isSelected ? AppColors.primary : const Color(0xFFBFDBFE),
                            ),
                          ),
                          onSelected: (selected) {
                            if (selected && _selectedPreset != presetName) {
                              setState(() {
                                _selectedPreset = presetName;
                              });
                              if (_currentProject != null) {
                                recProv.fetchRecommendations(
                                  project: _currentProject!,
                                  allProfiles: profileProv.allProfiles,
                                  preset: presetName,
                                );
                              }
                            }
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            // Notice Banner SPK SAW (Transparansi Objektif)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 4, 16, 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primaryPale,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.primaryLight.withAlpha(90)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      color: AppColors.primary,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final weights = SawEngine.defaultWeightPresets[_selectedPreset] ??
                            SawEngine.defaultWeightPresets['Standar Berimbang']!;
                        final parts = [
                          'Skill (${(weights['skill_match']! * 100).round()}%)',
                          'Prodi (${(weights['study_program_match']! * 100).round()}%)',
                          'Waktu (${(weights['availability']! * 100).round()}%)',
                          'Portofolio (${(weights['experience']! * 100).round()}%)',
                          'IPK (${(weights['gpa']! * 100).round()}%)',
                        ].join(', ');

                        return Text(
                          'Perankingan dihitung berdasarkan bobot preset $_selectedPreset: $parts.',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                            height: 1.35,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Recommendations List
            Expanded(
              child: Builder(
                builder: (context) {
                  if (recProv.isLoading) {
                    return const LoadingView(
                      message: 'Menghitung peringkat rekomendasi SAW...',
                    );
                  }

                  if (recProv.errorMessage != null) {
                    return ErrorView(
                      message: recProv.errorMessage!,
                      onRetry: () {
                        if (_currentProject != null) {
                          recProv.fetchRecommendations(
                            project: _currentProject!,
                            allProfiles: profileProv.allProfiles,
                          );
                        }
                      },
                    );
                  }

                  if (recProv.recommendations.isEmpty) {
                    return const EmptyView(
                      icon: Icons.person_search_rounded,
                      title: 'Tidak Ada Rekomendasi',
                      message:
                          'Belum ada data profil kandidat yang cocok untuk kriteria proyek ini.',
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: recProv.recommendations.length,
                    itemBuilder: (context, index) {
                      final rec = recProv.recommendations[index];
                      final candidate = rec.candidateProfile ??
                          profileProv.allProfiles.firstWhere(
                            (p) => p.id == rec.candidateId,
                            orElse: () => profileProv.allProfiles.isNotEmpty
                                ? profileProv.allProfiles.first
                                : StudentProfile(
                                    id: rec.candidateId,
                                    fullName: 'Mahasiswa ${rec.candidateId}',
                                    studentNumberMock: '-',
                                    studyProgram: 'Teknik Informatika',
                                    cohortYear: 2024,
                                    bio: '',
                                    skills: const [],
                                    interests: const [],
                                    portfolioLinks: const [],
                                    portfolioItems: const [],
                                    availability: rec.candidateAvailability ?? 'Tersedia',
                                    createdAt: DateTime.now(),
                                    updatedAt: DateTime.now(),
                                  ),
                          );

                      final effectiveCandidate = (rec.candidateAvailability != null &&
                              rec.candidateAvailability!.isNotEmpty &&
                              rec.candidateAvailability != candidate.availability)
                          ? candidate.copyWith(availability: rec.candidateAvailability!)
                          : candidate;

                      return RecommendationCard(
                        rank: index + 1,
                        recommendation: rec,
                        candidate: effectiveCandidate,
                        project: _currentProject,
                        onChatPressed: () => _handleStartChat(effectiveCandidate.id),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
