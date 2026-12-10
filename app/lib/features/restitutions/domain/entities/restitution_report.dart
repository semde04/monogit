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
    this.imageData,
    this.finderName = 'Non renseigné',
    this.claimantName = 'Non renseigné',
    this.recipientName = 'Non renseigné',
    this.resolutionNote,
    this.resolvedAt,
  });

  final String id, recordId, itemTitle, itemType, category;
  final String reporterName, reporterEmail, reason, details, status;
  final String? imageData;
  final String finderName, claimantName, recipientName;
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
    imageData,
    finderName,
    claimantName,
    recipientName,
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
