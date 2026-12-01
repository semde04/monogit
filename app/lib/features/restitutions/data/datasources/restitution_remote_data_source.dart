import 'package:dio/dio.dart';

import '../models/restitution_model.dart';
import '../models/restitution_report_model.dart';
import '../../domain/entities/restitution.dart';
import '../../domain/entities/restitution_report.dart';

class RestitutionRemoteDataSource {
  RestitutionRemoteDataSource(this._dio);
  final Dio _dio;

  Future<RestitutionPage> getRestitutions({
    required int page,
    required int limit,
    String? search,
    String? category,
    String? type,
  }) async {
    final body = (await _dio.get<Map<String, dynamic>>(
      '/restitutions',
      queryParameters: <String, dynamic>{
        'page': page,
        'limit': limit,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (category != null && category.isNotEmpty) 'category': category,
        if (type != null && type.isNotEmpty) 'type': type,
      },
    )).data!;
    return RestitutionModel.fromList(body, page: page);
  }

  Future<void> reportRestitution(
    String recordId, {
    required String reason,
    required String details,
  }) async {
    await _dio.post<void>(
      '/restitutions/$recordId/reports',
      data: {'reason': reason, 'details': details.trim()},
    );
  }

  Future<RestitutionReportPage> getRestitutionReports({
    required int page,
    required int limit,
    String? status,
  }) async {
    final body = (await _dio.get<Map<String, dynamic>>(
      '/admin/restitution-reports',
      queryParameters: <String, dynamic>{
        'page': page,
        'limit': limit,
        if (status != null && status.isNotEmpty) 'status': status,
      },
    )).data!;
    return RestitutionReportModel.fromList(body, page: page);
  }

  Future<void> resolveRestitutionReport(
    String reportId, {
    required String status,
    String? note,
  }) async {
    await _dio.patch<void>(
      '/admin/restitution-reports/$reportId',
      data: <String, dynamic>{
        'status': status,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      },
    );
  }
}
