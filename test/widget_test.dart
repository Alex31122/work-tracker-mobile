import 'package:blobatar_flutter/blobatar_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:work_tracker_mobile/core/config.dart';
import 'package:work_tracker_mobile/main.dart';
import 'package:work_tracker_mobile/models/project.dart';
import 'package:work_tracker_mobile/models/task.dart';

void main() {
  testWidgets('App renders login screen smoke test',
      (WidgetTester tester) async {
    await tester.pumpWidget(const WorkTrackerApp(initialUserLoggedIn: false));
    expect(find.text('Iniciar Sesión'), findsOneWidget);
  });

  test('AppConfig defaults directly to production https://hectorhv.com', () {
    expect(AppConfig.defaultBaseUrl, 'https://hectorhv.com');
    expect(AppConfig.defaultOrigin, 'https://hectorhv.com');
    expect(AppConfig.normalizeUrl('https://hectorhv.com/'), 'https://hectorhv.com');
  });

  test('ProjectItem and TaskItem parse project fields and colors accurately', () {
    final project = ProjectItem.fromJson({
      'id': 'p-1',
      'name': 'Dobot Pick N Place',
      'icon': '🤖',
      'color': '#2563eb',
    });
    expect(project.displayIcon, '🤖');
    expect(project.parsedColor, const Color(0xFF2563EB));

    final task = TaskItem.fromJson({
      'id': 't-1',
      'title': 'Calibrar pinza',
      'project_id': 'p-1',
      'is_done': false,
    });
    expect(task.projectId, 'p-1');
    expect(task.copyWith(clearProjectId: true).projectId, isNull);
  });

  testWidgets('Blobatar widget renders deterministically',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: Blobatar(
            name: '01a289dd-c21b-7088-8cfe-a160f0d8e703',
            size: 48,
            backdrop: BlobatarBackdrop.circle,
          ),
        ),
      ),
    );
    expect(find.byType(Blobatar), findsOneWidget);
  });
}
