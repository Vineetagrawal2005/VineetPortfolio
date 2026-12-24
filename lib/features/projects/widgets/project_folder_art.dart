import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../content/portfolio_content.dart';
import '../../../core/theme/app_colors.dart';
import 'project_visuals.dart';

class ProjectFolderArt extends StatelessWidget {
  const ProjectFolderArt({super.key, required this.project, required this.role, required this.width, required this.height});
  final ProjectItem project; final PortfolioRole role; final double width; final double height;
  @override
  Widget build(BuildContext context) {
    final t = roleThemes[role]!;
    final tabW = width * 0.34; final tabH = height * 0.14; final bodyTop = tabH * 0.55; const radius = 14.0;
    return SizedBox(width: width, height: height, child: Stack(clipBehavior: Clip.none, children: [
      Positioned(left: 10, top: 0, child: Container(width: tabW, height: tabH + 8, decoration: BoxDecoration(color: t.gradientStart.withValues(alpha: 0.95), borderRadius: const BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10))))),
      Positioned(left: 0, right: 0, top: bodyTop, bottom: 0, child: Container(decoration: BoxDecoration(color: t.cover, borderRadius: BorderRadius.circular(radius)))),
      Positioned(left: width * 0.12, right: width * 0.12, top: height * 0.08, bottom: height * 0.18, child: Transform.rotate(angle: -0.045, child: Container(decoration: BoxDecoration(color: AppColors.projectSheet, borderRadius: BorderRadius.circular(4))))),
      Positioned(left: width * 0.16, right: width * 0.16, top: height * 0.13, bottom: height * 0.24, child: Transform.rotate(angle: -0.045, child: ClipRRect(borderRadius: BorderRadius.circular(2), child: ProjectVisual(kind: project.visualKind)))),
      Positioned(left: 0, right: 0, bottom: 0, height: height * 0.46, child: Container(
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [t.gradientStart.withValues(alpha: 0.92), t.gradientEnd]), borderRadius: const BorderRadius.only(topLeft: Radius.circular(6), topRight: Radius.circular(6), bottomLeft: Radius.circular(radius), bottomRight: Radius.circular(radius))),
        padding: EdgeInsets.symmetric(horizontal: width * 0.07, vertical: height * 0.06),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
          Text('FILE ${project.fileNumber} / ${role.label.toUpperCase()}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: math.max(7, width * 0.032), fontWeight: FontWeight.w700, letterSpacing: 0.8, color: Colors.white.withValues(alpha: 0.75))),
          const SizedBox(height: 4),
          Text(project.type, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: math.max(8, width * 0.042), fontWeight: FontWeight.w800, letterSpacing: 0.4, color: Colors.white)),
        ]),
      )),
    ]));
  }
}
