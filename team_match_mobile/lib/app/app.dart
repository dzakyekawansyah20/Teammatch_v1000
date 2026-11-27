import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../features/auth/data/repositories/api_auth_repository.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/onboarding_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/chat/data/repositories/api_chat_repository.dart';
import '../features/chat/domain/repositories/chat_repository.dart';
import '../features/chat/presentation/providers/chat_provider.dart';
import '../features/profile/data/repositories/api_profile_repository.dart';
import '../features/profile/domain/models/student_profile.dart';
import '../features/profile/domain/repositories/profile_repository.dart';
import '../features/profile/presentation/providers/profile_provider.dart';
import '../features/profile/presentation/screens/edit_profile_screen.dart';
import '../features/projects/data/repositories/api_join_request_repository.dart';
import '../features/projects/domain/models/project.dart';
import '../features/projects/domain/repositories/join_request_repository.dart';
import '../features/projects/domain/repositories/project_repository.dart';
import '../features/projects/presentation/providers/project_provider.dart';
import '../features/projects/presentation/screens/my_projects_screen.dart';
import '../features/projects/presentation/screens/project_detail_screen.dart';
import '../features/projects/presentation/screens/project_form_screen.dart';
import '../features/recommendations/data/repositories/api_recommendation_repository.dart';
import '../features/recommendations/domain/repositories/recommendation_repository.dart';
import '../features/recommendations/presentation/providers/recommendation_provider.dart';
import '../features/recommendations/presentation/screens/candidate_profile_screen.dart';
import '../features/recommendations/presentation/screens/recommendations_screen.dart';
import '../features/chat/presentation/screens/chat_room_screen.dart';
import '../features/competitions/data/repositories/mock_competition_repository.dart';
import '../features/competitions/domain/models/competition.dart';
import '../features/competitions/domain/repositories/competition_repository.dart';
import '../features/competitions/presentation/providers/competition_provider.dart';
import '../features/competitions/presentation/screens/competition_catalog_screen.dart';
import '../features/competitions/presentation/screens/competition_detail_screen.dart';
import '../features/competitions/presentation/screens/competition_reminders_screen.dart';
import '../features/projects/domain/repositories/invitation_repository.dart';
import '../features/projects/data/repositories/api_invitation_repository.dart';
import '../features/projects/presentation/providers/invitation_provider.dart';
import '../features/projects/presentation/screens/invitations_screen.dart';
import '../features/projects/presentation/screens/join_requests_screen.dart';
import '../features/projects/domain/models/join_request.dart';
import '../features/projects/domain/models/project_invitation.dart';
import '../features/projects/presentation/screens/join_request_detail_screen.dart';
import '../features/projects/presentation/screens/invitation_detail_screen.dart';
import '../features/projects/data/repositories/api_project_repository.dart';
import '../features/notifications/data/repositories/notification_repository.dart';
import '../features/notifications/presentation/providers/notification_provider.dart';
import 'presentation/main_shell.dart';
import 'presentation/notifications_screen.dart';
import 'router.dart';
import 'theme.dart';

class TeamMatchApp extends StatelessWidget {
  final AuthRepository? authRepository;
  final ProfileRepository? profileRepository;
  final ProjectRepository? projectRepository;
  final JoinRequestRepository? joinRequestRepository;
  final InvitationRepository? invitationRepository;
  final ChatRepository? chatRepository;
  final RecommendationRepository? recommendationRepository;
  final CompetitionRepository? competitionRepository;
  final String? initialRoute;

  const TeamMatchApp({
    super.key,
    this.authRepository,
    this.profileRepository,
    this.projectRepository,
    this.joinRequestRepository,
    this.invitationRepository,
    this.chatRepository,
    this.recommendationRepository,
    this.competitionRepository,
    this.initialRoute,
  });

  @override
  Widget build(BuildContext context) {
    // Siapkan repository default jika tidak di-inject (misal untuk test)
    final effectiveAuthRepo = authRepository ?? ApiAuthRepository();
    final effectiveProfileRepo = profileRepository ?? ApiProfileRepository();
    final effectiveProjectRepo = ApiProjectRepository();
    final effectiveJoinRequestRepo =
        joinRequestRepository ?? ApiJoinRequestRepository();
    final effectiveInvitationRepo =
        invitationRepository ?? ApiInvitationRepository();
    final effectiveChatRepo = chatRepository ?? ApiChatRepository();
    final effectiveRecRepo =
        recommendationRepository ?? ApiRecommendationRepository();
    final effectiveCompetitionRepo =
        competitionRepository ?? MockCompetitionRepository();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(
            authRepository: effectiveAuthRepo,
            profileRepository: effectiveProfileRepo,
          ),
        ),
        ChangeNotifierProvider<ProfileProvider>(
          create: (_) =>
              ProfileProvider(profileRepository: effectiveProfileRepo),
        ),
        ChangeNotifierProvider<ProjectProvider>(
          create: (_) => ProjectProvider(
            projectRepository: effectiveProjectRepo,
            joinRequestRepository: effectiveJoinRequestRepo,
          ),
        ),
        ChangeNotifierProvider<InvitationProvider>(
          create: (_) =>
              InvitationProvider(repository: effectiveInvitationRepo),
        ),
        ChangeNotifierProvider<ChatProvider>(
          create: (_) => ChatProvider(chatRepository: effectiveChatRepo),
        ),
        ChangeNotifierProvider<RecommendationProvider>(
          create: (_) => RecommendationProvider(
            recommendationRepository: effectiveRecRepo,
          ),
        ),
        ChangeNotifierProvider<CompetitionProvider>(
          create: (_) => CompetitionProvider(
            competitionRepository: effectiveCompetitionRepo,
          ),
        ),
        ChangeNotifierProvider<NotificationProvider>(
          create: (_) => NotificationProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'TeamMatch Mobile',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        builder: (context, child) {
          final mediaQuery = MediaQuery.of(context);
          return MediaQuery(
            data: mediaQuery.copyWith(
              textScaler: mediaQuery.textScaler.clamp(
                minScaleFactor: 0.85,
                maxScaleFactor: 1.15,
              ),
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
        initialRoute: initialRoute ?? AppRoutes.initial,
        routes: {
          AppRoutes.initial: (context) => const AuthGate(),
          AppRoutes.mainShell: (context) => const MainShell(),
          AppRoutes.onboarding: (context) => const OnboardingScreen(),
          AppRoutes.login: (context) => const LoginScreen(),
          AppRoutes.register: (context) => const RegisterScreen(),
          AppRoutes.myProjects: (context) => const MyProjectsScreen(),
          AppRoutes.competitions: (context) => const CompetitionCatalogScreen(),
          AppRoutes.competitionReminders: (context) =>
              const CompetitionRemindersScreen(),
          AppRoutes.notifications: (context) => const NotificationsScreen(),
          AppRoutes.invitations: (context) => const InvitationsScreen(),
          AppRoutes.joinRequests: (context) => const JoinRequestsScreen(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == AppRoutes.competitionDetail) {
            final comp = settings.arguments as Competition;
            return MaterialPageRoute(
              builder: (context) => CompetitionDetailScreen(competition: comp),
            );
          }
          if (settings.name == AppRoutes.chatRoom) {
            final partner = settings.arguments as StudentProfile?;
            return MaterialPageRoute(
              builder: (context) => ChatRoomScreen(partner: partner),
            );
          }
          if (settings.name == AppRoutes.editProfile) {
            final profile = settings.arguments as StudentProfile;
            return MaterialPageRoute(
              builder: (context) => EditProfileScreen(profile: profile),
            );
          }
          if (settings.name == AppRoutes.projectDetail) {
            final project = settings.arguments as Project;
            return MaterialPageRoute(
              builder: (context) => ProjectDetailScreen(project: project),
            );
          }
          if (settings.name == AppRoutes.projectForm) {
            final project = settings.arguments as Project?;
            return MaterialPageRoute(
              builder: (context) => ProjectFormScreen(project: project),
            );
          }
          if (settings.name == AppRoutes.candidateProfile) {
            final candidate = settings.arguments as StudentProfile;
            return MaterialPageRoute(
              builder: (context) =>
                  CandidateProfileScreen(candidate: candidate),
            );
          }
          if (settings.name == AppRoutes.recommendations) {
            final project = settings.arguments as Project?;
            return MaterialPageRoute(
              builder: (context) =>
                  RecommendationsScreen(initialProject: project),
            );
          }
          if (settings.name == AppRoutes.joinRequestDetail) {
            final req = settings.arguments as JoinRequest;
            return MaterialPageRoute(
              builder: (context) => JoinRequestDetailScreen(request: req),
            );
          }
          if (settings.name == AppRoutes.invitationDetail) {
            final inv = settings.arguments as ProjectInvitation;
            return MaterialPageRoute(
              builder: (context) => InvitationDetailScreen(invitation: inv),
            );
          }
          return null;
        },
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authProv = context.watch<AuthProvider>();

    if (authProv.isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (authProv.isAuthenticated) {
      return const MainShell();
    }

    return const LoginScreen();
  }
}
