import 'package:flutter/material.dart';

/// One form of a report. [id] is the web path under /admin/reports and is null
/// for reports the web admin does not have yet.
class ReportType {
  const ReportType(
    this.label, {
    this.id,
    this.userId,
    this.extraFields = const [],
  });

  final String label;
  final String? id;

  /// Web path to use instead when a user code is entered.
  final String? userId;

  /// Inputs that must be filled in.
  final List<String> extraFields;
}

class Report {
  const Report(this.name, this.about, this.types);

  final String name;
  final String about;
  final List<ReportType> types;
}

class ReportGroup {
  const ReportGroup(this.name, this.icon, this.reports);

  final String name;
  final IconData icon;
  final List<Report> reports;
}

const reportFieldLabels = {
  'user_id': 'User Code',
  'doctor_id': 'Doctor Code',
  'transaction_no': 'Transaction No',
  'company_id': 'Company ID',
};

const _accounts = 'accounts';
const _sales = 'pharmacy/sales-report';
const _stockIn = 'pharmacy/stock-in-report';
const _stockSummary = 'pharmacy/stock-summary';

const List<ReportGroup> reportGroups = [
  ReportGroup('Hospital', Icons.local_hospital_outlined, [
    Report('Admissions', 'Patients admitted and currently in a bed', [
      ReportType('By Admission Date'),
      ReportType('Currently Admitted'),
    ]),
    Report('Bed Occupancy', 'Occupied and free beds, by type', [
      ReportType('Summary'),
      ReportType('Bed Wise'),
    ]),
    Report('Releases', 'Released patients and their final bills', [
      ReportType('Summary'),
      ReportType('Details'),
    ]),
    Report('Advance Collection', 'Advances taken from admitted patients', [
      ReportType('Details'),
    ]),
    Report('Hospital Due', 'Unpaid bills and dues collected', [
      ReportType('Outstanding'),
      ReportType('Collected'),
    ]),
  ]),
  ReportGroup('Income', Icons.trending_up, [
    Report('Income Report', 'Income for all users, or one user', [
      ReportType(
        'Summarised',
        id: 'income/summarised-print',
        userId: 'income/summarised-user-wise-print',
      ),
      ReportType(
        'Details',
        id: 'income/details-print',
        userId: 'income/details-user-wise-print',
      ),
    ]),
    Report('Daily Collection Statement', 'Money collected day by day', [
      ReportType('Statement', id: 'income/daily-collection-print'),
    ]),
  ]),
  ReportGroup('Consultation', Icons.medical_services_outlined, [
    Report('Consultant Invoice', 'Consultation tickets and fees', [
      ReportType('Summarised', id: 'consultant-invoice/summarised'),
      ReportType('Details', id: 'consultant-invoice/details'),
      ReportType(
        'Doctor Wise',
        id: 'consultant-invoice/details-doctor-wise',
        extraFields: ['doctor_id'],
      ),
    ]),
  ]),
  ReportGroup('Lab', Icons.science_outlined, [
    Report('Lab Test', 'Tests done, grouped by test', [
      ReportType('Summarised', id: 'lab/summarized-test-wise'),
      ReportType('Details', id: 'lab/details-test-wise'),
    ]),
    Report('Collection Kit', 'Kits used', [
      ReportType('Kit Wise', id: 'lab/summarized-kit-wise'),
    ]),
  ]),
  ReportGroup('Referral', Icons.people_alt_outlined, [
    Report('Top Contributor', 'Doctors bringing the most patients', [
      ReportType('Referring Doctor', id: 'top-contributor/ref-dr-wise'),
      ReportType('Consultant Doctor', id: 'top-contributor/consultant-dr-wise'),
    ]),
    Report('PCP Details', 'Referral records', [
      ReportType('PCP Wise', id: 'pcp/details-pcp-wise'),
      ReportType('User Wise', id: 'pcp/details-user-wise'),
    ]),
  ]),
  ReportGroup('Pharmacy', Icons.local_pharmacy_outlined, [
    Report('Sales', 'Medicine sales and collection', [
      ReportType('Daily', id: '$_sales/daily-sales-and-collection'),
      ReportType('Date Wise', id: '$_sales/date-wise-sales-report'),
      ReportType(
        'User Wise',
        id: '$_sales/income-report-user-wise',
        extraFields: ['user_id'],
      ),
    ]),
    Report('Pharmacy Due', 'Unpaid invoices and dues collected', [
      ReportType('All Due', id: '$_sales/due-invoice-report'),
      ReportType('Outdoor Due', id: '$_sales/due-invoice-report-outdoor-only'),
      ReportType('Collected', id: '$_sales/due-collection-report'),
    ]),
    Report('Sales Return', 'Returned medicine', [
      ReportType(
        'Details',
        id: 'pharmacy/return-related-report/sales-return-report',
      ),
    ]),
    Report('Current Stock', 'Medicine in stock now', [
      ReportType('All', id: '$_stockSummary/current-stock'),
      ReportType(
        'Company Wise',
        id: '$_stockSummary/current-stock-company-wise',
        extraFields: ['company_id'],
      ),
    ]),
    Report('Pharmacy Stock In', 'Medicine received', [
      ReportType('Summary', id: '$_stockIn/stock-in-summary'),
      ReportType('Details', id: '$_stockIn/details-report'),
      ReportType('Product Wise', id: '$_stockIn/stock-in-product-wise'),
      ReportType('Company Wise', id: '$_stockIn/stock-in-company-wise'),
    ]),
  ]),
  ReportGroup('Inventory', Icons.inventory_2_outlined, [
    Report('Inventory List', 'All items', [
      ReportType('List', id: 'inventory/list'),
    ]),
    Report('Stock Movement', 'For all users, or one user', [
      ReportType(
        'All',
        id: 'inventory/details',
        userId: 'inventory/details-user-wise',
      ),
      ReportType(
        'Stock In',
        id: 'inventory/stock-in',
        userId: 'inventory/stock-in-user-wise',
      ),
      ReportType(
        'Stock Out',
        id: 'inventory/stock-out',
        userId: 'inventory/stock-out-user-wise',
      ),
      ReportType(
        'Adjustment',
        id: 'inventory/stock-adjustment',
        userId: 'inventory/stock-adjustment-user-wise',
      ),
      ReportType(
        'Expiry',
        id: 'inventory/stock-expiry',
        userId: 'inventory/stock-expiry-user-wise',
      ),
      ReportType(
        'Damage',
        id: 'inventory/stock-damage',
        userId: 'inventory/stock-damage-user-wise',
      ),
    ]),
  ]),
  ReportGroup('Accounts', Icons.account_balance_wallet_outlined, [
    Report('Accounts Summary', 'Overall position', [
      ReportType('Summary', id: '$_accounts/accounts'),
    ]),
    Report('Income Statement', 'Income by account level', [
      ReportType('Level 1', id: '$_accounts/income-lavel-1'),
      ReportType('Level 2', id: '$_accounts/income-lavel-2'),
      ReportType('Level 3', id: '$_accounts/income-lavel-3'),
      ReportType('Level 4', id: '$_accounts/income-lavel-4'),
    ]),
    Report('Expense Statement', 'Expense by account level', [
      ReportType('Level 1', id: '$_accounts/expense-lavel-1'),
      ReportType('Level 2', id: '$_accounts/expense-lavel-2'),
      ReportType('Level 3', id: '$_accounts/expense-lavel-3'),
      ReportType('Level 4', id: '$_accounts/expense-lavel-4'),
    ]),
    Report('Account Heads', 'Transactions grouped by head of account', [
      ReportType('Summarised', id: '$_accounts/summarized-list-wise'),
      ReportType('Details', id: '$_accounts/details-list-wise'),
      ReportType('Head List', id: '$_accounts/list-of-accounts'),
    ]),
    Report('Transaction', 'One voucher by its number', [
      ReportType(
        'Details',
        id: '$_accounts/details-transaction-wise',
        extraFields: ['transaction_no'],
      ),
    ]),
  ]),
];
