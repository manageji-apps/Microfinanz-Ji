import 'db.dart';
import 'store.dart';
import 'util.dart';

class ReportTable {
  final String title;
  final List<String> headers;
  final List<List<String>> rows;
  final List<String> notes;
  ReportTable(this.title, this.headers, this.rows, {this.notes = const []});
}

class DateRange {
  final DateTime from, to; // inclusive
  const DateRange(this.from, this.to);
  bool has(String? s) {
    final d = parseDate(s);
    return d != null && !d.isBefore(from) && !d.isAfter(to);
  }

  String get label => '${fmtDate(dateStr(from))} to ${fmtDate(dateStr(to))}';
}

String _n(num v) => v % 1 == 0 ? '${v.toInt()}' : v.toStringAsFixed(1);
String d(Rec x, String k) => x.s(k).isEmpty ? '' : fmtDate(x.s(k));

/// The reports of the requirements document. Every figure is calculated from the recorded data, not typed in.
const reportNames = ['Groups', 'Members', 'Loan products', 'Loans', 'Loans by status', 'Collections', 'Collections by status', 'Overdue collections', 'Savings'];

Future<ReportTable> buildReport(String name, DateRange r) async {
  switch (name) {
    case 'Groups':
      final rows = [for (final x in await Store.sorted(tGroup)) if (true) [x.s('name'), x.s('centre'), x.s('leader'), x.s('meetingDay')]];
      return ReportTable(name, ['Name', 'Centre', 'Leader', 'Meeting day'], rows, notes: []);
    case 'Members':
      final rows = [for (final x in await Store.sorted(tMember)) if (true) [x.s('name'), x.s('groupName'), x.s('mobile'), x.s('kyc'), x.s('savings')]];
      return ReportTable(name, ['Name', 'Group', 'Mobile', 'KYC details', 'Savings'], rows, notes: []);
    case 'Loan products':
      final rows = [for (final x in await Store.sorted(tProduct)) if (true) [x.s('name'), x.s('minAmount'), x.s('maxAmount'), x.s('interestPct'), x.s('tenure'), x.s('frequency')]];
      return ReportTable(name, ['Name', 'Min amount', 'Max amount', 'Flat interest %', 'Instalments', 'Frequency'], rows, notes: []);
    case 'Loans':
      final rows = [for (final x in await Store.sorted(tLoan)) if (r.has(x.s('firstDue'))) [x.s('no'), x.s('memberName'), x.s('productName'), x.s('amount'), x.s('interestPct'), x.s('tenure'), x.s('frequency')]];
      return ReportTable(name, ['No', 'Member', 'Loan product', 'Amount', 'Flat interest %', 'Instalments', 'Frequency'], rows, notes: []);
    case 'Loans by status':
      final rs = [for (final x in await Store.list(tLoan)) if (r.has(x.s('firstDue'))) x];
      final by = <String, int>{};
      for (final x in rs) {
        final k = x.s('status').isEmpty ? '(none)' : x.s('status');
        by[k] = (by[k] ?? 0) + 1;
      }
      final rows = [for (final e in by.entries) [e.key, '${e.value}']];
      rows.sort((a, b) => a[0].compareTo(b[0]));
      return ReportTable(name, ['Status', 'Count'], rows, notes: [r.label]);
    case 'Collections':
      final rows = [for (final x in await Store.sorted(tInst)) if (r.has(x.s('dueDate'))) [x.s('loanName'), x.s('instNo'), d(x, 'dueDate'), x.s('amount'), x.s('paid'), d(x, 'paidOn')]];
      return ReportTable(name, ['Loan', 'Inst no', 'Due date', 'Amount', 'Paid', 'Paid on'], rows, notes: []);
    case 'Collections by status':
      final rs = [for (final x in await Store.list(tInst)) if (r.has(x.s('dueDate'))) x];
      final by = <String, int>{};
      for (final x in rs) {
        final k = x.s('status').isEmpty ? '(none)' : x.s('status');
        by[k] = (by[k] ?? 0) + 1;
      }
      final rows = [for (final e in by.entries) [e.key, '${e.value}']];
      rows.sort((a, b) => a[0].compareTo(b[0]));
      return ReportTable(name, ['Status', 'Count'], rows, notes: [r.label]);
    case 'Overdue collections':
      final rows = [for (final x in await Store.sorted(tInst)) if (r.has(x.s('dueDate')) && (instAlert(x) == 3)) [x.s('loanName'), x.s('instNo'), d(x, 'dueDate'), x.s('amount'), x.s('paid'), d(x, 'paidOn')]];
      return ReportTable(name, ['Loan', 'Inst no', 'Due date', 'Amount', 'Paid', 'Paid on'], rows, notes: ['Records whose date has passed and which are not finished.']);
    case 'Savings':
      final rows = [for (final x in await Store.sorted(tSaving)) if (r.has(x.s('savDate'))) [x.s('memberName'), d(x, 'savDate'), x.s('kind'), x.s('amount'), x.s('receiptNo')]];
      return ReportTable(name, ['Member', 'Sav date', 'Kind', 'Amount', 'Receipt no'], rows, notes: []);
  }
  return ReportTable(name, ['Report'], const [], notes: ['Unknown report']);
}
