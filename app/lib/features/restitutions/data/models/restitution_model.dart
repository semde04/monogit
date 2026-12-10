import '../../domain/entities/restitution.dart';

class RestitutionModel {
  const RestitutionModel._();

  static RestitutionPage fromList(
    Map<String, dynamic> body, {
    required int page,
  }) {
    final rows = body['data'] as List<dynamic>? ?? const [];
    final meta = body['meta'] as Map<String, dynamic>? ?? const {};
    return RestitutionPage(
      items: rows.whereType<Map<String, dynamic>>().map(_restitution).toList(),
      page: page,
      totalPages: _totalPages(meta),
    );
  }

  static Restitution _restitution(Map<String, dynamic> json) => Restitution(
    id: (json['_id'] ?? json['id'] ?? '').toString(),
    itemTitle: json['itemTitle']?.toString() ?? 'Objet',
    itemType: json['itemType']?.toString() ?? 'FOUND',
    category: json['category']?.toString() ?? 'AUTRE',
    returnedAt: _date(json['returnedAt'] ?? json['createdAt']),
    imageData: json['imageData']?.toString(),
    reportsCount: json['reportsCount'] is num
        ? (json['reportsCount'] as num).toInt()
        : 0,
  );

  static int _totalPages(Map<String, dynamic> meta) =>
      meta['totalPages'] is num ? (meta['totalPages'] as num).toInt() : 1;

  static DateTime _date(Object? value) =>
      DateTime.tryParse(value?.toString() ?? '') ??
      DateTime.fromMillisecondsSinceEpoch(0);
}
