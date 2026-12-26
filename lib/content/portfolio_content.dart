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
  static const name = 'Vineet Agrawal'; 
  static const initials = 'VA'; 
  static const portfolioIndex = '/ PORTFOLIO INDEX';
  static const footerLeft = 'VA / PORTFOLIO'; 
  static const footerRightDesktop = 'DESIGN × ENGINEERING  /  FIELD INDEX';
  static const footerRightMobile = 'DESIGN × ENGINEERING';

  // Portfolio & Resume URLs for the QR Share page. 
  static const portfolioUrl = 'https://vineetagrawal2005.github.io/VineetPortfolio/';
  static const resumeUrl = 'https://vineetagrawal2005.github.io/VineetPortfolio/resumes/Vineet_SDE_Resume.pdf';

  // Social links (hide if empty).
  static const githubUrl = 'https://github.com/Vineetagrawal2005';
  static const linkedinUrl = 'https://www.linkedin.com/in/vineet-agrawal-012487334/';
  static const instagramUrl = 'https://www.instagram.com/vineetagrawal2005/';

  // About Myself page content. 
  static const about = AboutContent(
headline: 'Builder across code, circuits & 3D form.',
bio: 'I’m a third-year ECE student at IIIT Naya Raipur who builds Flutter apps, '
    'works with embedded systems and FPGA design, and creates 3D models in Blender.',
secondaryBio: 'I’m currently a Software Development Engineer Intern at CloseKart. '
    'I like projects where software and hardware meet, such as VOLTRA, '
    'an EV battery safety prototype built by a team of three.',
location: 'Raipur, India',
availability: 'Open to internships & collaborations',
education: 'B.Tech in ECE, IIIT Naya Raipur (expected April 2028)',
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
  ]; 
  static const requestSentTitle = 'Connection request confirmation';
  static const requestSentBody = 'Your message was received. I’ll reply by email.'; 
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
  final String? heroImageAsset; 
  final String? resumeUrl; 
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
  final String? verifyUrl; 
  final String? imageAsset; 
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
      heroImageAsset: null, 
      resumeUrl: 'https://vineetagrawal2005.github.io/VineetPortfolio/resumes/Vineet_SDE_Resume.pdf', 
      aboutFilesLine: 'A small set of Flutter files showing interface ideas and mobile UI work.',
      experienceIntro: 'Software Development Engineer Intern at CloseKart Private Limited '
    '(remote), October 2026 to present.',
      certificatesIntro: 'Courses and credentials that support my Flutter learning.',
      portfolioNote: 'This portfolio is organised by role, so each section shows only Flutter work.',
      skillsIntro: 'The tools I use to build clear, reliable mobile apps.',
      skillGroups: [
  SkillGroup(title: 'Flutter & UI', icon: Icons.phone_iphone_outlined, items: [
    SkillItem(name: 'Flutter'),
    SkillItem(name: 'Dart'),
    SkillItem(name: 'Material 3'),
    SkillItem(name: 'Hero animations'),
    SkillItem(name: 'Custom theming'),
  ]),
  SkillGroup(title: 'State & navigation', icon: Icons.account_tree_outlined, items: [
    SkillItem(name: 'Provider'),
    SkillItem(name: 'Riverpod'),
    SkillItem(name: 'go_router'),
  ]),
  SkillGroup(title: 'Data & storage', icon: Icons.inventory_2_outlined, items: [
    SkillItem(name: 'Hive'),
    SkillItem(name: 'MySQL'),
  ]),
  SkillGroup(title: 'Backend', icon: Icons.cloud_outlined, items: [
    SkillItem(name: 'Firebase Auth'),
    SkillItem(name: 'Firestore'),
    SkillItem(name: 'Realtime Database'),
    SkillItem(name: 'REST APIs'),
    SkillItem(name: 'FastAPI'),
  ]),
        SkillGroup(title: 'Programming languages', icon: Icons.code_outlined, items: [
  SkillItem(name: 'Python'),
  SkillItem(name: 'C'),
  SkillItem(name: 'C++'),
]),
      ],
      tools: ['Git', 'GitHub', 'VS Code', 'Android Studio', 'Figma', 'Postman'],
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
    title: 'The Complete Flutter Development Bootcamp with Dart',
    issuer: 'Udemy',
    date: '18 Jan 2026',
    about: 'A 29-hour course by Dr. Angela Yu on app development with Flutter.',
    whatILearned: 'Dart, widgets and layouts, state management, APIs and Firebase.',
    verifyUrl: 'https://ude.my/UC-fd66d76b-7f38-4047-b758-9ff63ac3f38c',
    imageAsset: 'assets/images/certificates/flutter.png',
  ),
  CertificateSlot(
    id: 'ml-az',
    fileNumber: '02',
    title: 'Machine Learning A-Z: AI, Python & R',
    issuer: 'Udemy',
    date: '27 Jun 2025',
    about: 'A 43-hour course on machine learning methods.',
    whatILearned: 'Data preparation, regression, classification, clustering and basic deep learning.',
    verifyUrl: 'https://ude.my/UC-641663f8-3c34-43ed-a2a9-598f9542333e',
    imageAsset: 'assets/images/certificates/ml.jpg',
  ),
  CertificateSlot(
    id: 'cpp',
    fileNumber: '03',
    title: 'C++ Course: Learn the Essentials',
    issuer: 'Scaler Topics',
    date: '24 May 2025',
    about: '91 video tutorials, 14 modules and 14 challenges.',
    whatILearned: 'C++ fundamentals and problem solving.',
    verifyUrl: null,
    imageAsset: 'assets/images/certificates/cpp.png',
  ),
  CertificateSlot(
    id: 'python',
    fileNumber: '04',
    title: 'Python Course for Beginners: Mastering the Essentials',
    issuer: 'Scaler Topics',
    date: '28 Dec 2024',
    about: '121 video tutorials, 16 modules and 10 challenges.',
    whatILearned: 'Python fundamentals.',
    verifyUrl: null,
    imageAsset: 'assets/images/certificates/python.png',
  ),
    CertificateSlot(
    id: 'c-tutorial',
    fileNumber: '05',
    title: 'C Tutorial Module',
    issuer: 'Scaler Topics',
    date: '',
    about: 'Certificate of excellence for completing the C tutorial.',
    whatILearned: 'C fundamentals.',
    verifyUrl: null,
    imageAsset: 'assets/images/certificates/c.png',
  ),
  CertificateSlot(
    id: 'omnikon',
    fileNumber: '06',
    title: 'Omnikon National Hackathon 2026',
    issuer: 'Omnikon (via Unstop)',
    date: '2026',
    about: 'Certificate of participation in a national hackathon.',
    whatILearned: 'Working on a problem statement under hackathon conditions.',
    verifyUrl: null,
    imageAsset: 'assets/images/certificates/omnikon.png',
  ),
  CertificateSlot(
    id: 'prompt-coding',
    fileNumber: '07',
    title: 'Prompt Coding',
    issuer: 'IIIT Naya Raipur',
    date: '',
    about: 'Participated as part of Team Smashers.',
    whatILearned: 'Using prompts to work through coding problems.',
    verifyUrl: null,
    imageAsset: 'assets/images/certificates/prompt_coding.png',
  ),
      ],
      aboutRoleLine: 'Flutter developer and SDE intern building apps with Provider, Hive, Firebase and REST APIs.',
    ),
    PortfolioRole.ece: RoleContent(
      role: PortfolioRole.ece,
      heroTags: 'EMBEDDED / SIGNALS',
      heroTitle: 'ECE Engineer',
      heroIntro: 'I explore how circuits, signals, and embedded systems work together.',
      heroImageAsset: null, 
      resumeUrl: 'https://vineetagrawal2005.github.io/VineetPortfolio/resumes/Vineet_ECE_Resume.pdf', 
      aboutFilesLine: 'A small set of ECE files showing circuits, signals, and embedded explorations.',
      experienceIntro: 'A quick look at the work and interests behind my ECE projects.',
      certificatesIntro: 'Courses and credentials that support my ECE learning.',
      portfolioNote: 'This portfolio is organised by role, so each section shows only ECE work.',
      skillsIntro: 'VLSI, FPGA and embedded tools I have worked with.',
      skillGroups: [
  SkillGroup(title: 'VLSI & FPGA', icon: Icons.memory_outlined, items: [
    SkillItem(name: 'Verilog HDL'),
    SkillItem(name: 'Xilinx Vivado'),
    SkillItem(name: 'ZedBoard (Zynq-7000)'),
    SkillItem(name: 'Cadence Virtuoso'),
  ]),
  SkillGroup(title: 'Embedded & IoT', icon: Icons.sensors_outlined, items: [
    SkillItem(name: 'ESP32'),
    SkillItem(name: 'SPI, UART, PWM'),
    SkillItem(name: 'Sensor interfacing'),
  ]),
      ],
      tools: ['Vivado', 'Cadence Virtuoso', 'ESP32', 'Arduino IDE', 'Keil', 'MATLAB', 'Simulink', 'OrCAD', 'Cisco Packet Tracer'],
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
    id: 'make-in-silicon',
    fileNumber: '01',
    title: 'Make in Silicon Research Forum',
    issuer: 'IIIT Naya Raipur',
    date: '13–15 Nov 2026',
    about: 'Presented team research: Comparative FPGA Design of 16-bit and 32-bit Multicycle RISC Processors.',
    whatILearned: 'Processor design in Verilog and presenting research.',
    verifyUrl: null,
    imageAsset: 'assets/images/certificates/make_in_silicon.jpeg',
  ),
  CertificateSlot(
    id: 'matlab-fundamentals',
    fileNumber: '02',
    title: 'MATLAB Fundamentals',
    issuer: 'MathWorks',
    date: '17 Jan 2025',
    about: 'Self-paced training course, 100% completed.',
    whatILearned: 'Core MATLAB programming, data analysis and plotting.',
    verifyUrl: null,
    imageAsset: 'assets/images/certificates/matlab_fundamentals.png',
  ),
  CertificateSlot(
    id: 'matlab-onramp',
    fileNumber: '03',
    title: 'MATLAB Onramp',
    issuer: 'MathWorks',
    date: '22 Jan 2025',
    about: 'Introductory self-paced course, 100% completed.',
    whatILearned: 'MATLAB basics: variables, arrays and plots.',
    verifyUrl: null,
    imageAsset: 'assets/images/certificates/matlab_onramp.png',
  ),
  CertificateSlot(
    id: 'c-tutorial',
    fileNumber: '04',
    title: 'C Tutorial Module',
    issuer: 'Scaler Topics',
    date: '',
    about: 'Certificate of excellence for completing the C tutorial.',
    whatILearned: 'C fundamentals.',
    verifyUrl: null,
    imageAsset: 'assets/images/certificates/c.png',
  ),
      ],
      aboutRoleLine: 'ECE student working on Verilog/FPGA design, ESP32 systems and MATLAB/Simulink modelling.',
    ),
    PortfolioRole.threeD: RoleContent(
      role: PortfolioRole.threeD,
      heroTags: 'MODELING / LIGHTING',
      heroTitle: '3D Designer',
      heroIntro: 'I turn ideas into 3D forms through modeling, materials, and lighting.',
      heroImageAsset: null, 
      resumeUrl: null,
      aboutFilesLine: 'A small set of 3D files showing form, materials, and lighting studies.',
      experienceIntro: 'A quick look at the work and interests behind my 3D projects.',
      certificatesIntro: 'Courses and credentials that support my 3D learning.',
      portfolioNote: 'This portfolio is organised by role, so each section shows only 3D work.',
      skillsIntro: '3D skills focused on form, materials, light, and final renders.', 
      skillGroups: [
        SkillGroup(title: 'Design tools', icon: Icons.palette_outlined, items: [
  SkillItem(name: 'Blender'),
  SkillItem(name: 'Figma'),
  SkillItem(name: 'Canva'),
]),
      ],
      tools: ['Blender', 'Cycles', 'Eevee', 'PBR Shading', 'HDRI Lighting', 'UV Mapping', 'GLTF', 'Figma', 'Canva', 'Photoshop', 'Storyboarding'],
      focusItems: [
        FocusItem(
          category: 'ROLE FOCUS / 01',
          title: '3D modeling & visualization',
          description: 'Form exploration, materials, lighting, and presentation renders.',
          icon: Icons.view_in_ar_outlined,
        ),
      ],
      certificateSlots: [],
      aboutRoleLine: '3D product designer using Blender for modeling, materials and lighting.',
    ),
  };

  static const List<ProjectItem> projects = [
     ProjectItem(
    id: 'voltra',
    fileNumber: '01',
    roles: {PortfolioRole.flutter, PortfolioRole.ece},
    type: 'TEAM PROTOTYPE',
    title: 'VOLTRA',
    shortDescription: 'EV battery safety and range monitoring.',
    idea: 'Warn riders about overheating risk early.',
    approach: 'Team of 3, AI-assisted: ESP32 bench pack and Simulink scooter model feeding a FastAPI server.',
    inside: 'Risk model, web and Flutter dashboards, range estimate.',
    visualKind: ProjectVisualKind.signalBench,
    githubUrl: 'https://github.com/rpdops/ev-scooter-sim',
    demoUrl: 'https://rpdops.github.io/ev-scooter-sim/',
    apkUrl: 'https://github.com/rpdops/ev-scooter-sim/releases/tag/v1.0.0',
  ),
  ProjectItem(
    id: 'anubhuti',
    fileNumber: '02',
    roles: {PortfolioRole.flutter},
    type: 'MOBILE APP',
    title: 'Anubhuti',
    shortDescription: 'An offline mindfulness journal.',
    idea: 'A calm space to listen to nature sounds and write.',
    approach: 'Built from scratch with Provider and Hive.',
    inside: 'Looping ambiences, live theming, search and mood tags.',
    visualKind: ProjectVisualKind.pocketPlanner,
    githubUrl: 'https://github.com/Vineetagrawal2005/Anubhuti',
    apkUrl: 'https://github.com/Vineetagrawal2005/Anubhuti/releases',
  ),
  ProjectItem(
    id: 'lead-tracker',
    fileNumber: '03',
    roles: {PortfolioRole.flutter},
    type: 'MOBILE APP',
    title: 'Lead Tracker',
    shortDescription: 'A small sales CRM (AI-assisted).',
    idea: 'Keep sales leads and their status in one place.',
    approach: 'Layered design: UI, Provider, services, storage and API.',
    inside: 'Lead editing, status pipeline, filters, dashboard and tests.',
    visualKind: ProjectVisualKind.pocketPlanner,
    githubUrl: 'https://github.com/Vineetagrawal2005/Lead-Tracker-App',
    apkUrl: 'https://github.com/Vineetagrawal2005/Lead-Tracker-App/releases/tag/v1.0',
  ),
  ProjectItem(
    id: 'portfolio',
    fileNumber: '04',
    roles: {PortfolioRole.flutter},
    type: 'WEB APP',
    title: 'This Portfolio',
    shortDescription: 'One portfolio, three roles.',
    idea: 'Show software, ECE and 3D work separately.',
    approach: 'A Flutter site that filters content by role.',
    inside: 'Projects, skills, certificates and QR sharing.',
    visualKind: ProjectVisualKind.pocketPlanner,
    githubUrl: 'https://github.com/Vineetagrawal2005/VineetPortfolio',
    demoUrl: 'https://vineetagrawal2005.github.io/VineetPortfolio/',
  ),
  ProjectItem(
    id: 'risc-16',
    fileNumber: '05',
    roles: {PortfolioRole.ece},
    type: 'FPGA DESIGN',
    title: '16-bit RISC Processor',
    shortDescription: 'A custom multicycle processor.',
    idea: 'Build a compact processor and measure it.',
    approach: 'Verilog with Moore FSM control, on ZedBoard.',
    inside: '330 MHz, 475 LUTs, CPI 5.44 on test programs.',
    visualKind: ProjectVisualKind.signalBench,
    githubUrl: 'https://github.com/Vineetagrawal2005/RISC-16-PROCESSOR',
  ),
  ProjectItem(
    id: 'risc-32',
    fileNumber: '06',
    roles: {PortfolioRole.ece},
    type: 'FPGA DESIGN',
    title: '32-bit RISC Processor',
    shortDescription: 'A MIPS-I subset processor.',
    idea: 'Compare a 32-bit design with the 16-bit one.',
    approach: 'Multicycle Verilog design with a carry lookahead adder.',
    inside: '368 MHz, 1044 LUTs, CPI 3.46 on test programs.',
    visualKind: ProjectVisualKind.signalBench,
    githubUrl: 'https://github.com/Vineetagrawal2005/32bitmriscperfomance',
  ),
  ProjectItem(
    id: '5g-slicing',
    fileNumber: '07',
    roles: {PortfolioRole.ece},
    type: 'NETWORK LAB',
    title: 'Dynamic 5G Network Slicing',
    shortDescription: 'Traffic profiles on a 5G testbed.',
    idea: 'See how service types behave on a shared network.',
    approach: 'Team of 3: rate, delay and loss profiles for five devices.',
    inside: 'IEEE 5G Testbed, Kubernetes and iperf3.',
    visualKind: ProjectVisualKind.signalBench,
  ),
  ProjectItem(
    id: 'perfume',
    fileNumber: '08',
    roles: {PortfolioRole.threeD},
    type: 'PRODUCT RENDER',
    title: 'Agrawal Perfume',
    shortDescription: 'Perfume bottle concepts.',
    idea: 'Design a bottle and label for an imagined brand.',
    approach: 'Explored a glowing blue glass look and a glossy black one.',
    inside: 'Glass, liquid and label materials with studio lighting.',
    visualKind: ProjectVisualKind.orbitalStudy,
    mediaAssets: [
      'assets/images/3d/perfume_blue.jpg',
      'assets/images/3d/perfume_black.jpg',
    ],
  ),
  ProjectItem(
    id: 'chess',
    fileNumber: '09',
    roles: {PortfolioRole.threeD},
    type: 'SCENE AND ANIMATION',
    title: 'Metal Chess Set',
    shortDescription: 'A chess set in a lounge.',
    idea: 'Show metal pieces up close and in a room.',
    approach: 'Gold and silver materials, then a furnished scene.',
    inside: 'Close-up render, room render and animation.',
    visualKind: ProjectVisualKind.orbitalStudy,
    mediaAssets: [
      'assets/images/3d/chess_closeup.jpg',
      'assets/images/3d/chess_room.jpg',
    ],
    videoUrl: 'https://vineetagrawal2005.github.io/VineetPortfolio/assets/videos/chess_animation.mp4',
  ),
  ProjectItem(
    id: 'ring',
    fileNumber: '10',
    roles: {PortfolioRole.threeD},
    type: 'JEWELLERY RENDER',
    title: 'Blue Stone Ring',
    shortDescription: 'A gold ring on a display hand.',
    idea: 'Present jewellery as it would look when worn.',
    approach: 'Gold and gemstone materials with soft lighting.',
    inside: 'Close-up product render.',
    visualKind: ProjectVisualKind.orbitalStudy,
    mediaAssets: [
      'assets/images/3d/ring.jpg',
    ],
  ),
  ProjectItem(
    id: 'portal',
    fileNumber: '11',
    roles: {PortfolioRole.threeD},
    type: 'ENVIRONMENT',
    title: 'Neon Portal',
    shortDescription: 'A portal lit in red and blue.',
    idea: 'Create mood using coloured light.',
    approach: 'Stone ring and steps with contrasting lights.',
    inside: 'Environment render.',
    visualKind: ProjectVisualKind.orbitalStudy,
    mediaAssets: [
      'assets/images/3d/portal.jpg',
    ],
  ),
  ProjectItem(
    id: 'cube',
    fileNumber: '12',
    roles: {PortfolioRole.threeD},
    type: 'PRODUCT RENDER',
    title: 'Puzzle Cube',
    shortDescription: 'A cube on a polished table.',
    idea: 'Practise clean reflections.',
    approach: 'Glossy plastic and wood materials.',
    inside: 'Single render.',
    visualKind: ProjectVisualKind.orbitalStudy,
    mediaAssets: [
      'assets/images/3d/cube.jpg',
    ],
  ),
  ProjectItem(
    id: 'bird',
    fileNumber: '13',
    roles: {PortfolioRole.threeD},
    type: 'CHARACTER',
    title: 'Cartoon Bird',
    shortDescription: 'A simple, bright character.',
    idea: 'Make a character from basic shapes.',
    approach: 'Smooth modeling with bold colours.',
    inside: 'Character render.',
    visualKind: ProjectVisualKind.orbitalStudy,
    mediaAssets: [
      'assets/images/3d/bird.jpg',
    ],
  ),
  ProjectItem(
    id: 'coffee',
    fileNumber: '14',
    roles: {PortfolioRole.threeD},
    type: 'PRODUCT RENDER',
    title: 'Coffee Cup',
    shortDescription: 'A cup with floating beans.',
    idea: 'Make a still product feel lively.',
    approach: 'Ceramic and foam materials with scattered beans.',
    inside: 'Single render.',
    visualKind: ProjectVisualKind.orbitalStudy,
    mediaAssets: [
      'assets/images/3d/coffee.jpg',
    ],
  ),
  // Keep your 3D item only after you swap in a real project,
  // and set videoUrl to null until you have a real video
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
