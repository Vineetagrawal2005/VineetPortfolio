import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

enum PortfolioRole {
  flutter('flutter', 'Flutter', 'SDE', '01 / 03', '01'),
  ece('ece', 'ECE', 'ECE', '02 / 03', '02'),
  threeD('3d', '3D Design', '3D', '03 / 03', '03');

  const PortfolioRole(this.slug, this.label, this.shortLabel, this.badge, this.number);
  final String slug;
  final String label;
  final String shortLabel;
  final String badge;
  final String number;

  static PortfolioRole fromSlug(String? value) {
    for (final r in PortfolioRole.values) {
      if (r.slug == value) return r;
    }
    return PortfolioRole.flutter;
  }
}

class RoleTheme {
  const RoleTheme({
    required this.cover,
    required this.badge,
    required this.pill,
    required this.gradientStart,
    required this.gradientEnd,
    required this.accent,
  });

  final Color cover;
  final Color badge;
  final Color pill;
  final Color gradientStart;
  final Color gradientEnd;
  final Color accent;
  List<Color> get gradient => [gradientStart, gradientEnd];
}

const Map<PortfolioRole, RoleTheme> roleThemes = {
  PortfolioRole.flutter: RoleTheme(
    cover: AppColors.flutterCover,
    badge: AppColors.flutterBadge,
    pill: AppColors.flutterPill,
    gradientStart: AppColors.flutterGradientStart,
    gradientEnd: AppColors.flutterGradientEnd,
    accent: AppColors.flutterAccent,
  ),
  PortfolioRole.ece: RoleTheme(
    cover: AppColors.eceCover,
    badge: AppColors.eceBadge,
    pill: AppColors.ecePill,
    gradientStart: AppColors.eceGradientStart,
    gradientEnd: AppColors.eceGradientEnd,
    accent: AppColors.eceAccent,
  ),
  PortfolioRole.threeD: RoleTheme(
    cover: AppColors.threeDCover,
    badge: AppColors.threeDBadge,
    pill: AppColors.threeDPill,
    gradientStart: AppColors.threeDGradientStart,
    gradientEnd: AppColors.threeDGradientEnd,
    accent: AppColors.threeDAccent,
  ),
};

class AboutContent {
  const AboutContent({
    required this.headline,
    required this.bio,
    required this.secondaryBio,
    required this.location,
    required this.availability,
    required this.education,
    required this.highlights,
    required this.principles,
  });

  final String headline;
  final String bio;
  final String secondaryBio;
  final String location;
  final String availability;
  final String education;
  final List<(String value, String label)> highlights;
  final List<FocusItem> principles;
}

class SkillItem {
  const SkillItem({required this.name});
  final String name;
}

class SkillGroup {
  const SkillGroup({
    required this.title,
    required this.icon,
    required this.items,
  });

  final String title;
  final IconData icon;
  final List<SkillItem> items;
}

class SiteContent {
  SiteContent._();
  static const name = 'YOUR NAME'; // TODO: replace
  static const initials = 'YN'; // TODO: replace
  static const portfolioIndex = '/ PORTFOLIO INDEX';
  static const footerLeft = 'YN / PORTFOLIO'; // TODO: replace
  static const footerRightDesktop = 'DESIGN × ENGINEERING  /  FIELD INDEX';
  static const footerRightMobile = 'DESIGN × ENGINEERING';

  // Portfolio & Resume URLs for the QR Share page. // TODO: replace
  static const portfolioUrl = 'https://yourportfolio.com';
  static const resumeUrl = 'https://yourportfolio.com/resume.pdf';

  // Social links (hide if empty). // TODO: replace
  static const githubUrl = 'https://github.com/Vineetagrawal2005';
  static const linkedinUrl = 'https://linkedin.com/in/yourname';
  static const instagramUrl = 'https://instagram.com/yourname';

  // About Myself page content. // TODO: replace
  static const about = AboutContent(
    headline: 'Builder across code, circuits & 3D form.',
    bio:
        'I’m a multidisciplinary creator who loves turning ideas into tactile, memorable experiences — whether that’s a fast Flutter app, a clean embedded prototype, or a sculpted 3D render.',
    secondaryBio:
        'I believe great work sits right at the intersection of engineering precision and visual clarity. Every project is an opportunity to simplify complexity and craft something people enjoy using.',
    location: 'India', // TODO: replace
    availability: 'Open to internships & collaborations', // TODO: replace
    education: 'B.Tech in Electronics & Communication Engineering', // TODO: replace
    highlights: [
      ('03', 'Core disciplines'),
      ('10+', 'Tools & frameworks'),
      ('100%', 'Driven by curiosity'),
    ],
    principles: [
      FocusItem(
        category: '01 / CLARITY FIRST',
        title: 'Clean architecture & craft',
        description: 'Readable code, intentional spacing, and responsive layouts that feel effortless on every screen size.',
        icon: Icons.layers_outlined,
      ),
      FocusItem(
        category: '02 / SYSTEMS THINKING',
        title: 'Hardware meets software',
        description: 'Understanding both low-level signals and high-level interfaces helps me solve problems end-to-end.',
        icon: Icons.hub_outlined,
      ),
      FocusItem(
        category: '03 / VISUAL IMPACT',
        title: 'Depth, light & motion',
        description: 'Bringing subtle 3D depth, lighting, and smooth motion together so digital products feel alive.',
        icon: Icons.auto_awesome_outlined,
      ),
    ],
  );

  /// Combined scannable text for the Portfolio & Resume QR code.
  static String portfolioResumeQrData({String? roleResumeUrl}) {
    final res = (roleResumeUrl != null && roleResumeUrl.isNotEmpty) ? roleResumeUrl : resumeUrl;
    final parts = <String>[
      if (portfolioUrl.isNotEmpty) 'Portfolio: $portfolioUrl',
      if (res.isNotEmpty) 'Resume: $res',
    ];
    return parts.join('\n');
  }

  /// Active social links as (label, url) pairs.
  static List<(String, String)> get socialLinks => <(String, String)>[
        ('GitHub', githubUrl),
        ('LinkedIn', linkedinUrl),
        ('Instagram', instagramUrl),
      ].where((e) => e.$2.isNotEmpty).toList();

  /// Combined scannable text for the Social Media QR code.
  static String get socialLinksQrData => socialLinks.map((e) => '${e.$1}: ${e.$2}').join('\n');

  static const connectReasons = <String>[
    'Project collaboration',
    'Job opportunity',
    'Freelance work',
    'General question',
    'Other',
  ]; // TODO: replace
  static const requestSentTitle = 'Connection request confirmation';
  static const requestSentBody = 'Your message was received. I’ll reply by email.'; // TODO: replace
  static const requestSentPanelTitle = 'Request sent';
  static const requestSentPanelBody = 'Thanks for reaching out.';
}

class RoleContent {
  const RoleContent({
    required this.role,
    required this.heroTags,
    required this.heroTitle,
    required this.heroIntro,
    required this.heroImageAsset, // same image used for hero and blurred background
    required this.resumeUrl,
    required this.aboutFilesLine,
    required this.experienceIntro,
    required this.certificatesIntro,
    required this.portfolioNote,
    required this.skillsIntro,
    required this.skillGroups,
    required this.tools,
    required this.focusItems,
    required this.certificateSlots,
    required this.aboutRoleLine,
  });

  final PortfolioRole role;
  final String heroTags;
  final String heroTitle;
  final String heroIntro;
  final String? heroImageAsset; // TODO: replace per role (same for hero + background)
  final String? resumeUrl; // TODO: replace
  final String aboutFilesLine;
  final String experienceIntro;
  final String certificatesIntro;
  final String portfolioNote;
  final String skillsIntro;
  final List<SkillGroup> skillGroups;
  final List<String> tools;
  final List<FocusItem> focusItems;
  final List<CertificateSlot> certificateSlots;
  final String aboutRoleLine;
}

class FocusItem {
  const FocusItem({
    required this.category,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String category;
  final String title;
  final String description;
  final IconData icon;
}

class CertificateSlot {
  const CertificateSlot({
    required this.id,
    required this.fileNumber,
    required this.title,
    required this.issuer,
    required this.date,
    required this.about,
    required this.whatILearned,
    required this.verifyUrl,
    required this.imageAsset,
  });

  final String id;
  final String fileNumber;
  final String title;
  final String issuer;
  final String date;
  final String about;
  final String whatILearned;
  final String? verifyUrl; // TODO: replace
  final String? imageAsset; // TODO: replace
}

class ProjectItem {
  const ProjectItem({
    required this.id,
    required this.fileNumber,
    required this.roles,
    required this.type,
    required this.title,
    required this.shortDescription,
    required this.idea,
    required this.approach,
    required this.inside,
    required this.visualKind,
    this.githubUrl,
    this.demoUrl,
    this.apkUrl,
    this.mediaAssets = const [],
    this.videoUrl,
  });

  final String id;
  final String fileNumber;
  final Set<PortfolioRole> roles;
  final String type;
  final String title;
  final String shortDescription;
  final String idea;
  final String approach;
  final String inside;
  final ProjectVisualKind visualKind;
  final String? githubUrl; // Flutter & ECE repo URL (leave null for 3D)
  final String? demoUrl; // Live deployed demo URL (Flutter)
  final String? apkUrl; // Direct APK download URL (Flutter)
  final List<String> mediaAssets; // Photo assets for 3D showcase gallery
  final String? videoUrl; // Demonstration video URL (3D)
}

enum ProjectVisualKind { pocketPlanner, signalBench, orbitalStudy }

class PortfolioContent {
  PortfolioContent._();

  static const Map<PortfolioRole, RoleContent> byRole = {
    PortfolioRole.flutter: RoleContent(
      role: PortfolioRole.flutter,
      heroTags: 'DART / MOBILE UI',
      heroTitle: 'Flutter Developer',
      heroIntro: 'I build mobile interfaces that feel clear, fast, and easy to use.',
      heroImageAsset: null, // TODO: replace (hero + blurred background)
      resumeUrl: 'https://yourportfolio.com/resume/flutter.pdf', // TODO: replace
      aboutFilesLine: 'A small set of Flutter files showing interface ideas and mobile UI work.',
      experienceIntro: 'A quick look at the work and interests behind my Flutter projects.',
      certificatesIntro: 'Courses and credentials that support my Flutter learning.',
      portfolioNote: 'This portfolio is organised by role, so each section shows only Flutter work.',
      skillsIntro: 'The tools I use to build clear, reliable mobile apps.',
      skillGroups: [
        SkillGroup(
          title: 'Flutter',
          icon: Icons.phone_iphone_outlined,
          items: [
            SkillItem(name: 'Flutter'),
          ],
        ),
        SkillGroup(
          title: 'State management',
          icon: Icons.account_tree_outlined,
          items: [
            SkillItem(name: 'Provider (state management)'),
          ],
        ),
        SkillGroup(
          title: 'Local storage',
          icon: Icons.inventory_2_outlined,
          items: [
            SkillItem(name: 'Hive (local storage)'),
          ],
        ),
        SkillGroup(
          title: 'Backend',
          icon: Icons.cloud_outlined,
          items: [
            SkillItem(name: 'Firebase and RESTful APIs (backend)'),
          ],
        ),
      ],
      tools: ['Flutter', 'Dart', 'Riverpod', 'go_router', 'Hive', 'Firebase', 'Git', 'VS Code', 'Figma', 'Postman'],
      focusItems: [
        FocusItem(
          category: 'ROLE FOCUS / 01',
          title: 'Mobile development',
          description: 'Cross-platform interfaces, reusable UI patterns, and mobile interaction design.',
          icon: Icons.phone_iphone_outlined,
        ),
      ],
      certificateSlots: [
        CertificateSlot(
          id: 'flutter-dart',
          fileNumber: '01',
          title: 'Flutter & Dart',
          issuer: 'Add issuer',
          date: 'Add completion date',
          about: 'Add a short description of this certificate.',
          whatILearned: 'Add what you learned.',
          verifyUrl: null,
          imageAsset: null,
        ),
      ],
      aboutRoleLine: 'Flutter developer with about 6 months of hands-on experience building mobile apps.',
    ),
    PortfolioRole.ece: RoleContent(
      role: PortfolioRole.ece,
      heroTags: 'EMBEDDED / SIGNALS',
      heroTitle: 'ECE Engineer',
      heroIntro: 'I explore how circuits, signals, and embedded systems work together.',
      heroImageAsset: null, // TODO: replace
      resumeUrl: 'https://yourportfolio.com/resume/ece.pdf', // TODO: replace
      aboutFilesLine: 'A small set of ECE files showing circuits, signals, and embedded explorations.',
      experienceIntro: 'A quick look at the work and interests behind my ECE projects.',
      certificatesIntro: 'Courses and credentials that support my ECE learning.',
      portfolioNote: 'This portfolio is organised by role, so each section shows only ECE work.',
      skillsIntro: 'Core ECE areas I work with across circuits, sensors, and signals.', // TODO: replace
      skillGroups: [
        SkillGroup(
          title: 'ECE fundamentals',
          icon: Icons.memory_outlined,
          items: [
            SkillItem(name: 'Circuit fundamentals'),
            SkillItem(name: 'Sensor workflows'),
            SkillItem(name: 'Signal visualization'),
          ],
        ),
      ],
      tools: ['ESP32', 'Arduino', 'C / C++', 'MATLAB', 'Proteus', 'KiCad', 'Multimeter', 'Oscilloscope', 'UART/I2C', 'IoT'],
      focusItems: [
        FocusItem(
          category: 'ROLE FOCUS / 01',
          title: 'Electronics & communication',
          description: 'Circuit fundamentals, sensor workflows, and signal visualization.',
          icon: Icons.memory_outlined,
        ),
      ],
      certificateSlots: [
        CertificateSlot(
          id: 'embedded-systems',
          fileNumber: '01',
          title: 'Embedded systems',
          issuer: 'Add issuer',
          date: 'Add completion date',
          about: 'Add a short description of this certificate.',
          whatILearned: 'Add what you learned.',
          verifyUrl: null,
          imageAsset: null,
        ),
      ],
      aboutRoleLine: 'TODO: replace with ECE role line.', // TODO: replace
    ),
    PortfolioRole.threeD: RoleContent(
      role: PortfolioRole.threeD,
      heroTags: 'MODELING / LIGHTING',
      heroTitle: '3D Designer',
      heroIntro: 'I turn ideas into 3D forms through modeling, materials, and lighting.',
      heroImageAsset: null, // TODO: replace
      resumeUrl: 'https://yourportfolio.com/resume/3d-design.pdf', // TODO: replace
      aboutFilesLine: 'A small set of 3D files showing form, materials, and lighting studies.',
      experienceIntro: 'A quick look at the work and interests behind my 3D projects.',
      certificatesIntro: 'Courses and credentials that support my 3D learning.',
      portfolioNote: 'This portfolio is organised by role, so each section shows only 3D work.',
      skillsIntro: '3D skills focused on form, materials, light, and final renders.', // TODO: replace
      skillGroups: [
        SkillGroup(
          title: '3D workflow',
          icon: Icons.view_in_ar_outlined,
          items: [
            SkillItem(name: 'Modeling'),
            SkillItem(name: 'Materials'),
            SkillItem(name: 'Lighting'),
            SkillItem(name: 'Rendering'),
          ],
        ),
      ],
      tools: ['Blender', 'Cycles', 'Eevee', 'PBR Shading', 'HDRI Lighting', 'UV Mapping', 'GLTF', 'Figma', 'Photoshop', 'Storyboarding'],
      focusItems: [
        FocusItem(
          category: 'ROLE FOCUS / 01',
          title: '3D modeling & visualization',
          description: 'Form exploration, materials, lighting, and presentation renders.',
          icon: Icons.view_in_ar_outlined,
        ),
      ],
      certificateSlots: [
        CertificateSlot(
          id: '3d-modeling',
          fileNumber: '01',
          title: '3D modeling',
          issuer: 'Add issuer',
          date: 'Add completion date',
          about: 'Add a short description of this certificate.',
          whatILearned: 'Add what you learned.',
          verifyUrl: null,
          imageAsset: null,
        ),
      ],
      aboutRoleLine: 'TODO: replace with 3D role line.', // TODO: replace
    ),
  };

  static const List<ProjectItem> projects = [
    ProjectItem(
      id: 'pocket-planner',
      fileNumber: '01',
      roles: {PortfolioRole.flutter},
      type: 'MOBILE APP',
      title: 'Pocket Planner',
      shortDescription: 'A calmer way to plan the day.',
      idea: 'A sample Flutter concept for turning a busy to-do list into a focused daily plan.',
      approach: 'Start with the daily view, then separate adding, prioritizing, and completing a task into small, reusable interactions.',
      inside: 'Task list, planner view, and reusable Flutter UI patterns.',
      visualKind: ProjectVisualKind.pocketPlanner,
      githubUrl: 'https://github.com/yourname/pocket-planner', // TODO: replace
      demoUrl: 'https://yourportfolio.com/demos/pocket-planner', // TODO: replace with live deployed demo URL
      apkUrl: 'https://yourportfolio.com/downloads/pocket-planner.apk', // TODO: replace with APK download URL
    ),
    ProjectItem(
      id: 'signal-bench',
      fileNumber: '02',
      roles: {PortfolioRole.ece},
      type: 'LAB PROTOTYPE',
      title: 'Signal Bench',
      shortDescription: 'A compact interface for reading signals.',
      idea: 'A sample ECE concept for turning raw sensor readings into a visual trace that is easier to inspect.',
      approach: 'Organize the display around a waveform, an input configuration, and a compact readout for key measurements.',
      inside: 'Signal display concept, circuit notes, and capture workflow.',
      visualKind: ProjectVisualKind.signalBench,
      githubUrl: 'https://github.com/yourname/signal-bench', // TODO: replace
    ),
    ProjectItem(
      id: 'orbital-study',
      fileNumber: '03',
      roles: {PortfolioRole.threeD},
      type: '3D CONCEPT',
      title: 'Orbital Study',
      shortDescription: 'A study of form, finish, and light.',
      idea: 'A sample 3D concept exploring how shape, materials, and lighting give a mechanical object character.',
      approach: 'Block out the silhouette first, then test matte and polished finishes under the same light setup.',
      inside: 'Modeling studies, material tests, and final presentation views.',
      visualKind: ProjectVisualKind.orbitalStudy,
      mediaAssets: [], // TODO: add local image paths e.g. 'assets/images/orbital_1.png'
      videoUrl: 'https://yourportfolio.com/demos/orbital-study.mp4', // TODO: replace with demonstration video URL
    ),
  ];

  static List<ProjectItem> projectsFor(PortfolioRole role) =>
      projects.where((p) => p.roles.contains(role)).toList();

  static ProjectItem? projectById(String id) {
    for (final p in projects) {
      if (p.id == id) return p;
    }
    return null;
  }

  static List<CertificateSlot> certificatesFor(PortfolioRole role) =>
      byRole[role]?.certificateSlots ?? const [];

  static CertificateSlot? certificateById(PortfolioRole role, String id) {
    for (final c in certificatesFor(role)) {
      if (c.id == id) return c;
    }
    return null;
  }
}
