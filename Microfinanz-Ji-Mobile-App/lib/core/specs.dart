import 'package:flutter/material.dart';

import 'app_state.dart';
import 'db.dart';
import 'perms.dart';
import 'store.dart';
import 'util.dart';
import '../widgets.dart';

// ====================================================================== record types
const tUnit = 'unit'; // branch / department: the scope a person is assigned to
const tGroup = 'group';
const tMember = 'member';
const tProduct = 'product';
const tLoan = 'loan';
const tInst = 'inst';
const tSaving = 'saving';
const tAudit = 'audit';
const tSettings = 'settings';
const entityTypes = {tUnit, tGroup, tMember, tProduct, tLoan, tInst, tSaving, tAudit, tSettings};
/// Types where the newest write simply wins (no conflict dialog).
const lastWriterWinsTypes = {tAudit, tSettings};
/// Types that must reach a new device before the records that refer to them.
const syncFirstTypes = {tUnit, tGroup, tProduct};

// ====================================================================== field model
enum FT { text, multiline, number, money, date, time, choice, ref, multiref, flag, phone, email }

class Fld {
  final String key, label;
  final FT t;
  final List<String> opts;
  final String? ref; // record type this field points to
  final bool req;
  final String? hint;
  final String? def;
  const Fld(this.key, this.label, this.t, {this.opts = const [], this.ref, this.req = false, this.hint, this.def});
}

/// A one-tap workflow button on a record (Approve, Resolve, Check out ...): sets fields and saves.
class RecAction {
  final String label;
  final IconData icon;
  final Set<String>? roles; // null = anyone who may edit the record
  final bool Function(Rec) visible;
  final Map<String, dynamic> Function(Rec) apply;
  final String? confirm;
  const RecAction(this.label, this.icon, this.visible, this.apply, {this.roles, this.confirm});
}

/// Records of another type that point to this one (replies of a ticket, movements of an item ...), shown on the detail screen.
class ChildDef {
  final String type, refKey, label;
  const ChildDef(this.type, this.refKey, this.label);
}

typedef SpecBefore = Future<Map<String, dynamic>?> Function(Map<String, dynamic> data, Rec? existing);
typedef SpecAfter = Future<void> Function(Rec rec);

/// 0 = none, 1 = fine (green), 2 = soon (orange), 3 = overdue / expired (light red).
Color? alertTint(int level) => switch (level) { 3 => const Color(0xFFFFDADA), 2 => const Color(0xFFFFE8CC), 1 => const Color(0xFFDDF3E1), _ => null };
Color alertColor(int level) => switch (level) { 3 => const Color(0xFFE5484D), 2 => const Color(0xFFF08A24), _ => const Color(0xFF2EA66B) };

class Spec {
  final String type, title, plural;
  final IconData icon;
  final Color color;
  final List<Fld> fields;
  final String Function(Rec) titleOf;
  final String Function(Rec) subtitleOf;
  final String? statusKey; // field shown as a coloured chip
  final String? numberPrefix; // e.g. 'TKT' -> TKT-2026-001 in field `no`
  final String? dateKey; // used to sort
  final bool descending;
  final int Function(Rec)? alert; // colour coding of a row (see alertTint)
  final List<RecAction> actions;
  final List<ChildDef> children;
  final SpecBefore? beforeSave;
  final SpecAfter? afterSave;
  final int? alertRecent; // the Alerts screen only lists records of the last N days (history types)
  final String? privType; // (not used by the generated apps)
  final List<Fld> privFields;
  const Spec({
    required this.type, required this.title, required this.plural, required this.icon, required this.color, required this.fields,
    required this.titleOf, required this.subtitleOf, this.statusKey, this.numberPrefix, this.dateKey, this.descending = false,
    this.alert, this.actions = const [], this.children = const [], this.beforeSave, this.afterSave, this.alertRecent, this.privType, this.privFields = const [],
  });

  Fld? field(String k) {
    for (final f in [...fields, ...privFields]) {
      if (f.key == k) return f;
    }
    return null;
  }
}

String _s(Rec r, String k) => r.s(k);

/// 1234567.5 -> "12,34,567.50" (Indian digit grouping).
String money(num v) {
  final neg = v < 0;
  final parts = v.abs().toStringAsFixed(2).split('.');
  var i = parts[0];
  if (i.length > 3) {
    final last3 = i.substring(i.length - 3);
    var rest = i.substring(0, i.length - 3);
    final g = <String>[];
    while (rest.length > 2) {
      g.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) g.insert(0, rest);
    i = '${g.join(',')},$last3';
  }
  return '${neg ? '-' : ''}$i.${parts[1]}';
}

/// Colour of a status chip.
Color statusColor(String s) {
  const green = {'Active', 'Approved', 'Completed', 'Resolved', 'Closed', 'Done', 'Present', 'Received', 'Valid', 'Delivered', 'Paid', 'Available', 'Verified', 'Passed', 'Fixed'};
  const orange = {'Pending', 'Planned', 'Requested', 'Submitted', 'New', 'Open', 'In progress', 'In Progress', 'On hold', 'On Hold', 'Assigned', 'Waiting', 'Late', 'Half day', 'Draft', 'Scheduled', 'Due soon', 'Low stock'};
  const red = {'Rejected', 'Cancelled', 'Inactive', 'Absent', 'Overdue', 'Expired', 'Breached', 'Urgent', 'Failed', 'Out of stock', 'Suspended'};
  if (green.contains(s)) return const Color(0xFF2E9E5B);
  if (orange.contains(s)) return const Color(0xFFE08A00);
  if (red.contains(s)) return const Color(0xFFD64545);
  return const Color(0xFF3F7FEA);
}

double num_(Rec r, String k) => double.tryParse(r.s(k)) ?? 0;
String _joinNonEmpty(Iterable<String> a, [String sep = ' · ']) => a.where((x) => x.trim().isNotEmpty).join(sep);
int daysTo(String? date) {
  final d = parseDate(date);
  return d == null ? 99999 : d.difference(today()).inDays;
}
/// Light red when the date has passed, orange when it is within [soon] days, green otherwise (0 when there is no date).
int dateAlert(String? date, [int soon = 10]) {
  if (date == null || date.isEmpty) return 0;
  final n = daysTo(date);
  return n < 0 ? 3 : (n <= soon ? 2 : 1);
}

// ====================================================================== choices
const groupMeetingday = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const productFrequency = ['Weekly', 'Monthly'];
const loanFrequency = ['Weekly', 'Monthly'];
const loanStatus = ['Applied', 'Approved', 'Disbursed', 'Closed', 'Written off'];
const instStatus = ['Due', 'Part paid', 'Paid'];
const savingKind = ['Deposit', 'Withdrawal'];

final specUnit = Spec(
  type: tUnit, title: 'Branch', plural: 'Branches', icon: Icons.apartment_rounded, color: const Color(0xFF8B6CF0),
  fields: const [
    Fld('name', 'Name', FT.text, req: true),
    Fld('code', 'Code', FT.text),
    Fld('address', 'Address / location', FT.multiline),
    Fld('head', 'Head / in-charge', FT.text),
  ],
  titleOf: (r) => _s(r, 'name'), subtitleOf: (r) => _joinNonEmpty([_s(r, 'code'), _s(r, 'head')]),
);

final specGroup = Spec(
  type: tGroup, title: 'Group', plural: 'Groups', icon: Icons.people_alt_rounded, color: const Color(0xFF2F6AE0),
  fields: [
    Fld('name', 'Name', FT.text, req: true),
    Fld('centre', 'Centre', FT.text),
    Fld('leader', 'Leader', FT.text),
    Fld('meetingDay', 'Meeting day', FT.choice, opts: groupMeetingday, def: 'Mon'),
    Fld('unitId', 'Branch', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('name')]),
  subtitleOf: (r) => _joinNonEmpty([r.s('centre'), r.s('leader'), r.s('meetingDay')]),
  beforeSave: groupBefore,
  children: [ChildDef(tMember, 'groupId', 'Members')],
);

final specMember = Spec(
  type: tMember, title: 'Member', plural: 'Members', icon: Icons.receipt_long_rounded, color: const Color(0xFF2EA66B),
  fields: [
    Fld('name', 'Name', FT.text, req: true),
    Fld('groupId', 'Group', FT.ref, ref: tGroup, req: true),
    Fld('mobile', 'Mobile', FT.phone),
    Fld('kyc', 'KYC details', FT.text),
    Fld('savings', 'Savings', FT.money),
    Fld('unitId', 'Branch', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('name')]),
  subtitleOf: (r) => _joinNonEmpty([r.s('groupName'), r.s('mobile'), (r.s('savings').isEmpty ? '' : money(num_(r, 'savings')))]),
  beforeSave: memberBefore,
  children: [ChildDef(tLoan, 'memberId', 'Loans')],
);

final specProduct = Spec(
  type: tProduct, title: 'Loan product', plural: 'Loan products', icon: Icons.inventory_2_rounded, color: const Color(0xFFF08A24),
  fields: [
    Fld('name', 'Name', FT.text, req: true),
    Fld('minAmount', 'Min amount', FT.money),
    Fld('maxAmount', 'Max amount', FT.money),
    Fld('interestPct', 'Flat interest %', FT.number),
    Fld('tenure', 'Instalments', FT.number),
    Fld('frequency', 'Frequency', FT.choice, opts: productFrequency, def: 'Weekly'),
    Fld('unitId', 'Branch', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('name')]),
  subtitleOf: (r) => _joinNonEmpty([(r.s('minAmount').isEmpty ? '' : money(num_(r, 'minAmount'))), (r.s('maxAmount').isEmpty ? '' : money(num_(r, 'maxAmount'))), r.s('interestPct')]),
  
);

final specLoan = Spec(
  type: tLoan, title: 'Loan', plural: 'Loans', icon: Icons.event_note_rounded, color: const Color(0xFF8B6CF0),
  fields: [
    Fld('memberId', 'Member', FT.ref, ref: tMember, req: true),
    Fld('productId', 'Loan product', FT.ref, ref: tProduct),
    Fld('amount', 'Amount', FT.money, req: true),
    Fld('interestPct', 'Flat interest %', FT.number, def: '12'),
    Fld('tenure', 'Instalments', FT.number, req: true, def: '50'),
    Fld('frequency', 'Frequency', FT.choice, opts: loanFrequency, def: 'Weekly'),
    Fld('firstDue', 'First due', FT.date, req: true),
    Fld('instalment', 'Instalment', FT.money),
    Fld('insurance', 'Insurance', FT.money),
    Fld('scheduled', 'Scheduled', FT.text),
    Fld('mobile', 'Mobile', FT.phone),
    Fld('status', 'Status', FT.choice, opts: loanStatus, def: 'Applied'),
    Fld('unitId', 'Branch', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('no'), r.s('memberName')]),
  subtitleOf: (r) => _joinNonEmpty([(r.s('amount').isEmpty ? '' : money(num_(r, 'amount'))), (r.s('instalment').isEmpty ? '' : money(num_(r, 'instalment'))), r.s('status')]),
  statusKey: 'status',
  numberPrefix: 'MFL',
  dateKey: 'firstDue',
  descending: true,
  beforeSave: loanBefore,
  afterSave: loanAfter,
  actions: [
      RecAction('Approve', Icons.thumb_up_alt_rounded, (r) => r.s('status') == 'Applied', (r) => {'status': 'Approved'}, roles: {'org_admin', 'manager'}, ),
      RecAction('Disburse', Icons.account_balance_wallet_rounded, (r) => r.s('status') == 'Approved', (r) => {'status': 'Disbursed'}, roles: {'org_admin', 'manager', 'accountant'}, confirm: 'Disburse this loan and create the instalment schedule?', ),
      RecAction('Close', Icons.lock_outline, (r) => r.s('status') == 'Disbursed', (r) => {'status': 'Closed'}, roles: {'org_admin', 'manager'}, ),
      RecAction('Request write-off', Icons.report_gmailerrorred, (r) => r.s('status') == 'Disbursed', (r) => {'status': 'Written off'}, roles: {'org_admin', 'manager'}, confirm: 'Write this loan off?', ),
    ],
  children: [ChildDef(tInst, 'loanId', 'Instalments')],
);

final specInst = Spec(
  type: tInst, title: 'Instalment', plural: 'Collections', icon: Icons.assignment_rounded, color: const Color(0xFFE5484D),
  fields: [
    Fld('loanId', 'Loan', FT.ref, ref: tLoan, req: true),
    Fld('instNo', 'Inst no', FT.number),
    Fld('dueDate', 'Due date', FT.date, req: true),
    Fld('amount', 'Amount', FT.money),
    Fld('paid', 'Paid', FT.money),
    Fld('paidOn', 'Paid on', FT.date),
    Fld('receiptNo', 'Receipt no', FT.text),
    Fld('mobile', 'Mobile', FT.phone),
    Fld('status', 'Status', FT.choice, opts: instStatus, def: 'Due'),
    Fld('unitId', 'Branch', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('loanName'), r.s('instNo')]),
  subtitleOf: (r) => _joinNonEmpty([fmtDate(r.s('dueDate')), (r.s('amount').isEmpty ? '' : money(num_(r, 'amount'))), r.s('status')]),
  statusKey: 'status',
  dateKey: 'dueDate',
  alert: (r) => instAlert(r),
  beforeSave: instBefore,
  actions: [
      RecAction('Collect', Icons.payments_rounded, (r) => r.s('status') == 'Due' || r.s('status') == 'Part paid', (r) => {'status': 'Paid', 'paid': r.s('amount'), 'paidOn': dateStr(today())}, roles: {'org_admin', 'manager', 'field', 'accountant'}, ),
    ],
);

final specSaving = Spec(
  type: tSaving, title: 'Savings', plural: 'Savings', icon: Icons.payments_rounded, color: const Color(0xFF0EA5C6),
  fields: [
    Fld('memberId', 'Member', FT.ref, ref: tMember, req: true),
    Fld('savDate', 'Sav date', FT.date, req: true),
    Fld('kind', 'Kind', FT.choice, opts: savingKind, def: 'Deposit'),
    Fld('amount', 'Amount', FT.money, req: true),
    Fld('receiptNo', 'Receipt no', FT.text),
    Fld('unitId', 'Branch', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('memberName'), r.s('kind')]),
  subtitleOf: (r) => _joinNonEmpty([fmtDate(r.s('savDate')), (r.s('amount').isEmpty ? '' : money(num_(r, 'amount')))]),
  dateKey: 'savDate',
  descending: true,
  beforeSave: savingBefore,
  afterSave: savingAfter,
);

final Map<String, Spec> specs = {
  tUnit: specUnit,
  tGroup: specGroup,
  tMember: specMember,
  tProduct: specProduct,
  tLoan: specLoan,
  tInst: specInst,
  tSaving: specSaving,
};

/// Choices a person may pick (approvals can only be given by the right roles; the spreadsheet script refuses them from anyone else).
List<String> domainOptions(Spec spec, Fld f, Map<String, dynamic> v) {
  if (spec.type == tLoan && f.key == 'status' && !Perms.hasAny({'org_admin', 'manager'})) return [for (final o in f.opts) if (o != 'Approved') o];
  if (spec.type == tLoan && f.key == 'status' && !Perms.hasAny({'org_admin', 'manager'})) return [for (final o in f.opts) if (o != 'Written off') o];
  return f.opts;
}

/// Called when a field changes in a form (dependent choices).
void domainOnChange(Spec spec, String key, Map<String, dynamic> v) {
}

void _say(String m) {
  final c = navKey.currentContext;
  if (c != null) toast(c, m);
}

double _r2(double v) => double.parse(v.toStringAsFixed(2));

double _nv(dynamic v) => double.tryParse('${v ?? ''}') ?? 0;


Future<Map<String, dynamic>?> groupBefore(Map<String, dynamic> data, Rec? existing) async {
  final d = data;
  if (existing == null && '${d['name'] ?? ''}'.isNotEmpty) {
    if ((await Store.list(tGroup)).any((x) => x.s('name').toLowerCase() == '${d['name'] ?? ''}'.toLowerCase())) {
      _say('This name already exists.');
      return null;
    }
  }
  return d;
}

Future<Map<String, dynamic>?> memberBefore(Map<String, dynamic> data, Rec? existing) async {
  final d = data;
  if (existing == null && '${d['mobile'] ?? ''}'.isNotEmpty) {
    if ((await Store.list(tMember)).any((x) => x.s('mobile').toLowerCase() == '${d['mobile'] ?? ''}'.toLowerCase())) {
      _say('This mobile already exists.');
      return null;
    }
  }
  return d;
}

Future<Map<String, dynamic>?> loanBefore(Map<String, dynamic> data, Rec? existing) async {
  final d = data;
  d['instalment'] = _nv(d['tenure']) > 0 ? _r2(_nv(d['amount']) * (1 + _nv(d['interestPct']) / 100) / _nv(d['tenure'])) : 0;
  return d;
}

Future<void> loanAfter(Rec rec) async {
  if (rec.s('status') == 'Disbursed' && rec.s('scheduled').isEmpty) {
    final count = (int.tryParse(rec.s('tenure')) ?? 0).clamp(0, 400);
    final start = parseDate(rec.s('firstDue')) ?? today();
    for (var i = 1; i <= count; i++) {
      final due = rec.s('frequency') == 'Monthly' ? DateTime(start.year, start.month + i - 1, start.day) : start.add(Duration(days: 7 * (i - 1)));
      await Store.save(tInst, data: {'loanId': rec.id, 'instNo': i, 'dueDate': dateStr(due), 'amount': rec.s('instalment'), 'paid': 0, 'status': 'Due', 'mobile': rec.s('mobile')}, audit: false);
    }
    await Store.save(tLoan, id: rec.id, data: {...rec.data, 'scheduled': 'yes'}, audit: false);
  }
}

int instAlert(Rec r) {
  if ({'Paid'}.contains(r.s('status'))) return 1;
  return dateAlert(r.s('dueDate'), 3);
}

Future<Map<String, dynamic>?> instBefore(Map<String, dynamic> data, Rec? existing) async {
  final d = data;
  d['status'] = _nv(d['paid']) + 0.5 >= _nv(d['amount']) && _nv(d['amount']) > 0 ? 'Paid' : (_nv(d['paid']) > 0 ? 'Part paid' : 'Due');
  return d;
}

Future<Map<String, dynamic>?> savingBefore(Map<String, dynamic> data, Rec? existing) async {
  final d = data;
  final pid = '${d['memberId'] ?? ''}';
  if (pid.isNotEmpty) {
    final p = await Store.get(pid);
    if (p != null) {
      var cur = 0.0;
      for (final c in await Store.list(tSaving)) {
        if (c.s('memberId') != pid || c.id == existing?.id) continue;
        cur += _nv(c.data['amount']) * ({'Withdrawal'}.contains('${c.data['kind'] ?? ''}') ? -1 : 1);
      }
      if (cur + _nv(d['amount']) * ({'Withdrawal'}.contains('${d['kind'] ?? ''}') ? -1 : 1) < -0.0001) {
        _say('Not enough available: only ${cur.toStringAsFixed(0)} left.');
        return null;
      }
    }
  }
  return d;
}

Future<void> savingAfter(Rec rec) async {
  final pid = rec.s('memberId');
  if (pid.isNotEmpty) {
    final p = await Store.get(pid);
    if (p != null) {
      var sum = 0.0;
      for (final c in await Store.list(tSaving)) {
        if (c.s('memberId') != pid) continue;
        sum += _nv(c.data['amount']) * ({'Withdrawal'}.contains('${c.data['kind'] ?? ''}') ? -1 : 1);
      }
      final nd = <String, dynamic>{...p.data, 'savings': double.parse(sum.toStringAsFixed(2))};
      final nd2 = await memberBefore(nd, p);
      if (nd2 == null) return;
      await Store.save(tMember, id: p.id, data: nd2, audit: false);
    }
  }
}