import 'package:equatable/equatable.dart';

class RestitutionReport extends Equatable {
  const RestitutionReport({
    required this.id,
    required this.recordId,
    required this.itemTitle,
    required this.itemType,
    required this.category,
    required this.returnedAt,
    required this.reporterName,
    required this.reporterEmail,
    required this.reason,
    required this.details,
    required this.status,
    required this.createdAt,
    this.resolutionNote,
    this.resolvedAt,
  });

  final String id, recordId, itemTitle, itemType, category;
  final String reporterName, reporterEmail, reason, details, status;
  final DateTime returnedAt, createdAt;
  final String? resolutionNote;
  final DateTime? resolvedAt;

  @override
  List<Object?> get props => [
    id,
    recordId,
    itemTitle,
    itemType,
    category,
    returnedAt,
    reporterName,
    reporterEmail,
    reason,
    details,
    status,
    createdAt,
    resolutionNote,
    resolvedAt,
  ];
}

class RestitutionReportPage extends Equatable {
  const RestitutionReportPage({
    required this.items,
    required this.page,
    required this.totalPages,
  });

  final List<RestitutionReport> items;
  final int page, totalPages;

  @override
  List<Object?> get props => [items, page, totalPages];
}
