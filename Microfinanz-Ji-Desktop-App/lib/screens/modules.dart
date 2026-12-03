import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/perms.dart';
import '../core/store.dart';
import '../core/util.dart';
import '../ui.dart';
import 'forms.dart';
import 'notifications_screen.dart';
import 'reports_screen.dart';
import 'users_screen.dart';
import 'backup_screen.dart';


/// One module of the app (a tile on the phone dashboard, an entry in the Windows sidebar).
class Module {
  final IconData icon;
  final String label;
  final Color color;
  final bool Function() visible;
  final Widget Function() build;
  final bool badge; // pending-approval badge
  const Module(this.icon, this.label, this.color, this.visible, this.build, {this.badge = false});
}

List<Module> allModules() => [
      Module(Icons.people_alt_rounded, 'Groups', const Color(0xFF2F6AE0), () => Perms.canRead(tGroup), () => EntityListScreen(spec: specGroup)),
      Module(Icons.receipt_long_rounded, 'Members', const Color(0xFF2EA66B), () => Perms.canRead(tMember), () => EntityListScreen(spec: specMember)),
      Module(Icons.inventory_2_rounded, 'Loan products', const Color(0xFFF08A24), () => Perms.canRead(tProduct), () => EntityListScreen(spec: specProduct)),
      Module(Icons.event_note_rounded, 'Loans', const Color(0xFF8B6CF0), () => Perms.canRead(tLoan), () => EntityListScreen(spec: specLoan, prefill: {'firstDue': dateStr(today())})),
      Module(Icons.assignment_rounded, 'Collections', const Color(0xFFE5484D), () => Perms.canRead(tInst), () => EntityListScreen(spec: specInst, prefill: {'dueDate': dateStr(today())})),
      Module(Icons.payments_rounded, 'Savings', const Color(0xFF0EA5C6), () => Perms.canRead(tSaving), () => EntityListScreen(spec: specSaving, prefill: {'savDate': dateStr(today())})),

      Module(Icons.apartment_rounded, 'Branches', const Color(0xFF8B6CF0), () => Perms.canRead(tUnit), () => EntityListScreen(spec: specUnit)),
      Module(Icons.notifications_active_rounded, 'Alerts', accentViolet, () => true, () => const NotificationsScreen()),
      Module(Icons.insights_rounded, 'Reports', accentSky, () => Perms.reports, () => const ReportsScreen()),
      Module(Icons.manage_accounts_rounded, 'Users', accentViolet, () => AppState.instance.isAdmin, () => const UsersScreen()),
      Module(Icons.how_to_reg_rounded, 'Approvals', accentPink, () => AppState.instance.isAdmin, () => const UsersScreen(), badge: true),
      Module(Icons.backup_rounded, 'Backup', accentGreen, () => true, () => const BackupScreen()),
    ];

List<Module> visibleModules() => [for (final m in allModules()) if (m.visible()) m];

/// "+" shortcuts. Only what this person's roles may add.
List<(IconData, String, Color, Widget Function())> quickAddItems() => [
      if (Perms.canWrite(tGroup)) (Icons.people_alt_rounded, 'Add group', const Color(0xFF2F6AE0), () => EntityEditScreen(spec: specGroup)),
      if (Perms.canWrite(tMember)) (Icons.receipt_long_rounded, 'Add member', const Color(0xFF2EA66B), () => EntityEditScreen(spec: specMember)),
      if (Perms.canWrite(tProduct)) (Icons.inventory_2_rounded, 'Add loan product', const Color(0xFFF08A24), () => EntityEditScreen(spec: specProduct)),
      if (Perms.canWrite(tLoan)) (Icons.event_note_rounded, 'Add loan', const Color(0xFF8B6CF0), () => EntityEditScreen(spec: specLoan, prefill: {'firstDue': dateStr(today())})),
      if (Perms.canWrite(tInst)) (Icons.assignment_rounded, 'Add instalment', const Color(0xFFE5484D), () => EntityEditScreen(spec: specInst, prefill: {'dueDate': dateStr(today())})),
      if (Perms.canWrite(tSaving)) (Icons.payments_rounded, 'Add savings', const Color(0xFF0EA5C6), () => EntityEditScreen(spec: specSaving, prefill: {'savDate': dateStr(today())})),

    ];
