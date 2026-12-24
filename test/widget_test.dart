import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:portfolio/app.dart';
import 'package:portfolio/core/storage/app_storage.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/widgets/glass.dart';
import 'package:portfolio/features/contact/contact_screen.dart';
import 'package:portfolio/features/contact/request_sent_screen.dart';

void main() {
  testWidgets('theme builds', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: const Scaffold(body: GlassPanel(child: Text('ok'))),
    ));
    expect(find.text('ok'), findsOneWidget);
  });

  testWidgets('glass surface renders at small width', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      home: const Scaffold(body: Center(child: SizedBox(width: 280, child: GlassPanel(child: Text('Hello'))))),
    ));
    expect(tester.takeException(), isNull);
    expect(find.text('Hello'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('contact screen has no overflow at 320', (tester) async {
    final dir = Directory.systemTemp.createTempSync('portfolio_test_');
    await AppStorage.initForTest(dir.path);
    addTearDown(() async {
      await Hive.close();
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });

    final router = GoRouter(
      initialLocation: '/flutter/contact',
      routes: [
        GoRoute(
          path: '/:role/contact',
          builder: (c, s) => const Scaffold(
            body: SingleChildScrollView(
              child: Padding(padding: EdgeInsets.all(16), child: ContactScreen()),
            ),
          ),
        ),
      ],
    );

    await tester.binding.setSurfaceSize(const Size(320, 800));
    await tester.pumpWidget(MaterialApp.router(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: router,
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
    expect(find.text('Send a connection request'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('request sent screen has no overflow at 320', (tester) async {
    final router = GoRouter(
      initialLocation: '/flutter/contact/sent',
      routes: [
        GoRoute(
          path: '/:role/contact/sent',
          builder: (c, s) => const Scaffold(
            body: SingleChildScrollView(
              child: Padding(padding: EdgeInsets.all(16), child: RequestSentScreen()),
            ),
          ),
        ),
      ],
    );

    await tester.binding.setSurfaceSize(const Size(320, 800));
    await tester.pumpWidget(MaterialApp.router(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: router,
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Request sent'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  for (final size in const [
    Size(320, 640),
    Size(768, 1024),
    Size(1280, 720),
  ]) {
    testWidgets('full app renders cleanly at ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      final dir = Directory.systemTemp.createTempSync('portfolio_shell_test_');
      await AppStorage.initForTest(dir.path);
      addTearDown(() async {
        await Hive.close();
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });

      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(const ProviderScope(child: PortfolioApp()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      expect(find.text('Flutter Developer'), findsOneWidget);
      await tester.binding.setSurfaceSize(null);
    });
  }
}
