import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../content/portfolio_content.dart';
import '../core/storage/app_storage.dart';
import '../features/about/about_screen.dart';
import '../features/certificates/certificate_detail_screen.dart';
import '../features/certificates/certificates_screen.dart';
import '../features/contact/contact_screen.dart';
import '../features/contact/request_sent_screen.dart';
import '../features/experience/experience_screen.dart';
import '../features/home/home_screen.dart';
import '../features/projects/project_detail_screen.dart';
import '../features/projects/projects_screen.dart';
import '../features/share/share_screen.dart';
import '../features/skills/skills_screen.dart';
import '../features/shell/app_shell.dart';

final _rootKey = GlobalKey<NavigatorState>();
final _shellKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final initial = PortfolioRole.fromSlug(AppStorage.readLastRole());
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/${initial.slug}',
    redirect: (context, state) {
      final segs = state.uri.pathSegments;
      if (segs.isEmpty) return '/${PortfolioRole.fromSlug(AppStorage.readLastRole()).slug}';
      final known = PortfolioRole.values.any((r) => r.slug == segs.first);
      if (!known) return '/${PortfolioRole.fromSlug(AppStorage.readLastRole()).slug}';
      return null;
    },
    routes: [
      ShellRoute(
        navigatorKey: _shellKey,
        builder: (context, state, child) {
          final role = roleFromState(state);
          AppStorage.saveLastRole(role.slug);
          return AppShell(role: role, child: child);
        },
        routes: [
          GoRoute(path: '/:role', pageBuilder: (c, s) => _page(s, const HomeScreen()), routes: [
            GoRoute(path: 'about', pageBuilder: (c, s) => _page(s, const AboutScreen())),
            GoRoute(path: 'skills', pageBuilder: (c, s) => _page(s, const SkillsScreen())),
            GoRoute(path: 'projects', pageBuilder: (c, s) => _page(s, const ProjectsScreen()), routes: [
              GoRoute(path: ':id', pageBuilder: (c, s) => _page(s, ProjectDetailScreen(projectId: s.pathParameters['id'] ?? ''))),
            ]),
            GoRoute(path: 'experience', pageBuilder: (c, s) => _page(s, const ExperienceScreen())),
            GoRoute(path: 'certificates', pageBuilder: (c, s) => _page(s, const CertificatesScreen()), routes: [
              GoRoute(path: ':id', pageBuilder: (c, s) => _page(s, CertificateDetailScreen(certificateId: s.pathParameters['id'] ?? ''))),
            ]),
            GoRoute(path: 'contact', pageBuilder: (c, s) => _page(s, const ContactScreen()), routes: [
              GoRoute(path: 'sent', pageBuilder: (c, s) => _page(s, const RequestSentScreen())),
            ]),
            GoRoute(path: 'share', pageBuilder: (c, s) => _page(s, const ShareScreen())),
          ]),
        ],
      ),
    ],
    errorBuilder: (context, state) => AppShell(role: PortfolioRole.fromSlug(AppStorage.readLastRole()), child: const HomeScreen()),
  );
});

CustomTransitionPage<void> _page(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 420),
    reverseTransitionDuration: const Duration(milliseconds: 160),
    transitionsBuilder: (context, animation, secondary, child) {
      final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
      if (reduce) return FadeTransition(opacity: animation, child: child);

      final enterCurve = CurvedAnimation(
        parent: animation,
        curve: const Interval(0.18, 1.0, curve: Curves.easeOutQuart),
      );
      final slideIn = Tween<Offset>(
        begin: const Offset(0, 0.03),
        end: Offset.zero,
      ).animate(enterCurve);
      final scaleIn = Tween<double>(begin: 0.985, end: 1.0).animate(enterCurve);
      final fadeOut = Tween<double>(begin: 1.0, end: 0.0).animate(
        CurvedAnimation(
          parent: secondary,
          curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
        ),
      );

      return FadeTransition(
        opacity: fadeOut,
        child: FadeTransition(
          opacity: enterCurve,
          child: SlideTransition(
            position: slideIn,
            child: ScaleTransition(scale: scaleIn, child: child),
          ),
        ),
      );
    },
  );
}

PortfolioRole roleFromState(GoRouterState state) {
  final segs = state.uri.pathSegments;
  if (segs.isEmpty) return PortfolioRole.flutter;
  return PortfolioRole.fromSlug(segs.first);
}

String locationForSection(PortfolioRole role, ShellSection section) => switch (section) {
      ShellSection.home => '/${role.slug}',
      ShellSection.about => '/${role.slug}/about',
      ShellSection.skills => '/${role.slug}/skills',
      ShellSection.projects => '/${role.slug}/projects',
      ShellSection.work => '/${role.slug}/experience',
      ShellSection.certs => '/${role.slug}/certificates',
      ShellSection.connect => '/${role.slug}/contact',
      ShellSection.share => '/${role.slug}/share',
    };

enum ShellSection { home, about, skills, projects, work, certs, connect, share }

ShellSection sectionFromPath(String path) {
  if (path.contains('/about')) return ShellSection.about;
  if (path.contains('/skills')) return ShellSection.skills;
  if (path.contains('/projects')) return ShellSection.projects;
  if (path.contains('/experience')) return ShellSection.work;
  if (path.contains('/certificates')) return ShellSection.certs;
  if (path.contains('/contact')) return ShellSection.connect;
  if (path.contains('/share')) return ShellSection.share;
  return ShellSection.home;
}
