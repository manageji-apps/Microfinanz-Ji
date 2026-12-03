import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:microfinanz_ji/core/app_state.dart';
import 'package:microfinanz_ji/core/db.dart';
import 'package:microfinanz_ji/core/report_data.dart';
import 'package:microfinanz_ji/core/store.dart';
import 'package:microfinanz_ji/core/util.dart';
import 'package:microfinanz_ji/screens/dashboard.dart';
import 'package:microfinanz_ji/screens/forms.dart';
import 'package:microfinanz_ji/screens/notifications_screen.dart';
import 'package:microfinanz_ji/screens/reports_screen.dart';
import 'package:microfinanz_ji/ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final ids = <String, String>{};
final samples = <String, Map<String, dynamic>>{
    tGroup: {"name": "Sample name", "centre": "Sample centre", "leader": "Sample leader", "meetingDay": "Mon"},
    tMember: {"name": "Sample name", "mobile": "9000000001", "kyc": "Sample kyc details", "savings": "100"},
    tProduct: {"name": "Sample name", "minAmount": "100", "maxAmount": "100", "interestPct": "2", "tenure": "2", "frequency": "Weekly"},
    tLoan: {"amount": "100", "interestPct": "12", "tenure": "50", "frequency": "Weekly", "firstDue": "2026-12-05", "instalment": "100", "insurance": "100", "scheduled": "Sample scheduled", "mobile": "9000000001", "status": "Applied"},
    tInst: {"instNo": "2", "dueDate": "2026-12-05", "amount": "100", "paid": "100", "paidOn": "2026-11-25", "receiptNo": "Sample receipt no", "mobile": "9000000001", "status": "Due"},
    tSaving: {"savDate": "2026-11-25", "kind": "Deposit", "amount": "100", "receiptNo": "Sample receipt no"},
};

Future<void> show(WidgetTester t, Widget w, {Size size = const Size(420, 900)}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  await t.runAsync(() async {
    await t.pumpWidget(MaterialApp(theme: buildTheme(Brightness.light), builder: (c, child) => SkyBackground(child: child!), home: KeyedSubtree(key: UniqueKey(), child: w)));
    for (var i = 0; i < 3; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await t.pump(const Duration(milliseconds: 100));
    }
  });
  await t.pump(const Duration(milliseconds: 300));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final dir = await Directory.systemTemp.createTemp('ji_test');
    await databaseFactory.setDatabasesPath(dir.path);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (call) async => dir.path);
    final a = AppState.instance;
    a.session = {'mobile': '9000000001', 'name': 'Admin One', 'role': 'admin', 'status': 'approved', 'orgId': 'org1', 'local': true};
    a.org = {'id': 'org1', 'name': 'Grace Org', 'code': 'ABCDEFGH'};
    final u = await Store.save(tUnit, data: {'name': 'Main branch'});
    ids[tUnit] = u.id;
    for (final e in samples.entries) {
      final d = {...e.value};
      if (specs[e.key]!.field('unitId') != null) d['unitId'] = u.id;
      ids[e.key] = (await Store.save(e.key, data: d)).id;
    }
  });

  testWidgets('dashboard on a phone and on a wide window', (t) async {
    await show(t, Scaffold(body: DashboardBody(open: (_) {})));
    expect(find.text('At a Glance'), findsOneWidget);
    await show(t, Scaffold(body: DashboardBody(open: (_) {}, showTools: false)), size: const Size(1280, 800));
    expect(find.text('At a Glance'), findsOneWidget);
  });

  testWidgets('every list, detail and form renders', (t) async {
    for (final spec in specs.values) {
      await show(t, EntityListScreen(spec: spec));
      expect(find.byType(RecordRow), findsWidgets, reason: spec.plural);
      await show(t, EntityDetailScreen(id: ids[spec.type]!, spec: spec));
      expect(find.text(spec.title), findsWidgets, reason: spec.title);
      await show(t, EntityEditScreen(spec: spec, id: ids[spec.type]));
      expect(find.byType(TextFormField), findsWidgets, reason: spec.title);
    }
  });

  testWidgets('alerts and reports', (t) async {
    await show(t, const NotificationsScreen());
    await show(t, const ReportsScreen());
    for (final n in reportNames) {
      final r = await t.runAsync(() => buildReport(n, DateRange(DateTime(2000), DateTime(2100))));
      expect(r!.headers, isNotEmpty, reason: n);
    }
  });
  test('group: before-save rules accept the saved sample record', () async {
    final rec = await Store.get(ids[tGroup]!);
    final d = await groupBefore({...rec!.data}, rec);
    expect(d, isNotNull);
  });
  test('member: before-save rules accept the saved sample record', () async {
    final rec = await Store.get(ids[tMember]!);
    final d = await memberBefore({...rec!.data}, rec);
    expect(d, isNotNull);
  });
  test('loan: before-save rules accept the saved sample record', () async {
    final rec = await Store.get(ids[tLoan]!);
    final d = await loanBefore({...rec!.data}, rec);
    expect(d, isNotNull);
  });
  test('inst: before-save rules accept the saved sample record', () async {
    final rec = await Store.get(ids[tInst]!);
    final d = await instBefore({...rec!.data}, rec);
    expect(d, isNotNull);
  });
  test('saving: before-save rules accept the saved sample record', () async {
    final rec = await Store.get(ids[tSaving]!);
    final d = await savingBefore({...rec!.data}, rec);
    expect(d, isNotNull);
  });
}
