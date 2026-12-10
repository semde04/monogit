import '../../domain/entities/restitution_report.dart';

class RestitutionReportModel {
  const RestitutionReportModel._();

  static RestitutionReportPage fromList(
    Map<String, dynamic> body, {
    required int page,
  }) {
    final rows = body['data'] as List<dynamic>? ?? const [];
    final meta = body['meta'] as Map<String, dynamic>? ?? const {};
    return RestitutionReportPage(
      items: rows.whereType<Map<String, dynamic>>().map(_report).toList(),
      page: page,
      totalPages: meta['totalPages'] is num
          ? (meta['totalPages'] as num).toInt()
          : 1,
    );
  }

  static RestitutionReport _report(Map<String, dynamic> json) {
    final record = _object(json['record']);
    final reporter = _object(json['reporter']);
    return RestitutionReport(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      recordId: _id(record),
      itemTitle: record['itemTitle']?.toString() ?? 'Objet',
      itemType: record['itemType']?.toString() ?? 'FOUND',
      category: record['category']?.toString() ?? 'AUTRE',
      returnedAt: _date(record['returnedAt']),
      imageData: record['imageData']?.toString(),
      finderName: record['finderName']?.toString() ?? 'Non renseigné',
      claimantName: record['claimantName']?.toString() ?? 'Non renseigné',
      recipientName: record['recipientName']?.toString() ?? 'Non renseigné',
      reporterName: reporter['name']?.toString() ?? 'Étudiant',
      reporterEmail: reporter['email']?.toString() ?? '',
      reason: json['reason']?.toString() ?? 'OTHER',
      details: json['details']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      createdAt: _date(json['createdAt']),
      resolutionNote: json['resolutionNote']?.toString(),
      resolvedAt: json['resolvedAt'] == null ? null : _date(json['resolvedAt']),
    );
  }

  static Map<String, dynamic> _object(Object? value) =>
      value is Map<String, dynamic> ? value : const <String, dynamic>{};

  static String _id(Map<String, dynamic> json) =>
      (json['_id'] ?? json['id'] ?? '').toString();

  static DateTime _date(Object? value) =>
      DateTime.tryParse(value?.toString() ?? '') ??
      DateTime.fromMillisecondsSinceEpoch(0);
}
