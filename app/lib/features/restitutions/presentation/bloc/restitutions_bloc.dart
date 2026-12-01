import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/restitution.dart';
import '../../domain/entities/restitution_report.dart';
import '../../domain/repositories/restitution_repository.dart';
import '../../domain/usecases/get_restitution_reports.dart';
import '../../domain/usecases/get_restitutions.dart';
import '../../domain/usecases/report_restitution.dart';
import '../../domain/usecases/resolve_restitution_report.dart';

sealed class RestitutionEvent extends Equatable {
  const RestitutionEvent();
  @override
  List<Object?> get props => [];
}

final class RestitutionsRequested extends RestitutionEvent {
  const RestitutionsRequested({
    this.page = 1,
    this.search = '',
    this.category,
    this.type,
  });
  final int page;
  final String search;
  final String? category, type;

  @override
  List<Object?> get props => [page, search, category, type];
}

final class RestitutionReportSubmitted extends RestitutionEvent {
  const RestitutionReportSubmitted({
    required this.recordId,
    required this.reason,
    required this.details,
  });
  final String recordId, reason, details;

  @override
  List<Object?> get props => [recordId, reason, details];
}

final class AdminRestitutionReportsRequested extends RestitutionEvent {
  const AdminRestitutionReportsRequested({this.page = 1, this.status});
  final int page;
  final String? status;

  @override
  List<Object?> get props => [page, status];
}

final class AdminRestitutionReportResolved extends RestitutionEvent {
  const AdminRestitutionReportResolved({
    required this.reportId,
    required this.status,
    this.note,
  });
  final String reportId, status;
  final String? note;

  @override
  List<Object?> get props => [reportId, status, note];
}

class RestitutionState extends Equatable {
  const RestitutionState({
    this.records = const [],
    this.page,
    this.loading = false,
    this.loadingMore = false,
    this.failure,
    this.search = '',
    this.category,
    this.type,
    this.reportingId,
    this.reportMessage,
    this.reports = const [],
    this.reportsPage,
    this.reportsLoading = false,
    this.reportsStatus,
    this.reportsFailure,
    this.busyReportId,
    this.resolutionMessage,
  });

  final List<Restitution> records;
  final RestitutionPage? page;
  final bool loading, loadingMore;
  final Failure? failure;
  final String search;
  final String? category, type;
  final String? reportingId, reportMessage;
  final List<RestitutionReport> reports;
  final RestitutionReportPage? reportsPage;
  final bool reportsLoading;
  final String? reportsStatus;
  final Failure? reportsFailure;
  final String? busyReportId, resolutionMessage;

  RestitutionState copyWith({
    List<Restitution>? records,
    RestitutionPage? page,
    bool? loading,
    bool? loadingMore,
    Failure? failure,
    bool clearFailure = false,
    String? search,
    String? category,
    bool clearCategory = false,
    String? type,
    bool clearType = false,
    String? reportingId,
    bool clearReporting = false,
    String? reportMessage,
    bool clearReportMessage = false,
    List<RestitutionReport>? reports,
    RestitutionReportPage? reportsPage,
    bool? reportsLoading,
    String? reportsStatus,
    bool clearReportsStatus = false,
    Failure? reportsFailure,
    bool clearReportsFailure = false,
    String? busyReportId,
    bool clearBusyReport = false,
    String? resolutionMessage,
    bool clearResolutionMessage = false,
  }) => RestitutionState(
    records: records ?? this.records,
    page: page ?? this.page,
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
    failure: clearFailure ? null : failure ?? this.failure,
    search: search ?? this.search,
    category: clearCategory ? null : category ?? this.category,
    type: clearType ? null : type ?? this.type,
    reportingId: clearReporting ? null : reportingId ?? this.reportingId,
    reportMessage: clearReportMessage
        ? null
        : reportMessage ?? this.reportMessage,
    reports: reports ?? this.reports,
    reportsPage: reportsPage ?? this.reportsPage,
    reportsLoading: reportsLoading ?? this.reportsLoading,
    reportsStatus: clearReportsStatus
        ? null
        : reportsStatus ?? this.reportsStatus,
    reportsFailure: clearReportsFailure
        ? null
        : reportsFailure ?? this.reportsFailure,
    busyReportId: clearBusyReport ? null : busyReportId ?? this.busyReportId,
    resolutionMessage: clearResolutionMessage
        ? null
        : resolutionMessage ?? this.resolutionMessage,
  );

  @override
  List<Object?> get props => [
    records,
    page,
    loading,
    loadingMore,
    failure,
    search,
    category,
    type,
    reportingId,
    reportMessage,
    reports,
    reportsPage,
    reportsLoading,
    reportsStatus,
    reportsFailure,
    busyReportId,
    resolutionMessage,
  ];
}

class RestitutionsBloc extends Bloc<RestitutionEvent, RestitutionState> {
  RestitutionsBloc(RestitutionRepository repository)
    : _getRestitutions = GetRestitutions(repository),
      _reportRestitution = ReportRestitution(repository),
      _getReports = GetRestitutionReports(repository),
      _resolveReport = ResolveRestitutionReport(repository),
      super(const RestitutionState()) {
    on<RestitutionsRequested>(_load);
    on<RestitutionReportSubmitted>(_report);
    on<AdminRestitutionReportsRequested>(_loadReports);
    on<AdminRestitutionReportResolved>(_resolve);
  }

  final GetRestitutions _getRestitutions;
  final ReportRestitution _reportRestitution;
  final GetRestitutionReports _getReports;
  final ResolveRestitutionReport _resolveReport;

  Future<void> _load(
    RestitutionsRequested event,
    Emitter<RestitutionState> emit,
  ) async {
    final previous = state;
    final sameFilters =
        event.search == previous.search &&
        event.category == previous.category &&
        event.type == previous.type;
    emit(
      state.copyWith(
        loading: event.page == 1,
        loadingMore: event.page > 1,
        clearFailure: true,
        search: event.search,
        category: event.category,
        clearCategory: event.category == null,
        type: event.type,
        clearType: event.type == null,
      ),
    );
    final result = await _getRestitutions(
      page: event.page,
      search: event.search.trim().isEmpty ? null : event.search.trim(),
      category: event.category,
      type: event.type,
    );
    result.fold(
      (page) => emit(
        state.copyWith(
          page: page,
          records: event.page > 1 && sameFilters
              ? [...previous.records, ...page.items]
              : page.items,
          loading: false,
          loadingMore: false,
        ),
      ),
      (failure) => emit(
        state.copyWith(loading: false, loadingMore: false, failure: failure),
      ),
    );
  }

  Future<void> _report(
    RestitutionReportSubmitted event,
    Emitter<RestitutionState> emit,
  ) async {
    emit(
      state.copyWith(
        reportingId: event.recordId,
        clearFailure: true,
        clearReportMessage: true,
      ),
    );
    final result = await _reportRestitution(
      event.recordId,
      reason: event.reason,
      details: event.details,
    );
    result.fold(
      (_) => emit(
        state.copyWith(
          clearReporting: true,
          reportMessage: 'Signalement transmis à l’administration.',
        ),
      ),
      (failure) => emit(state.copyWith(clearReporting: true, failure: failure)),
    );
  }

  Future<void> _loadReports(
    AdminRestitutionReportsRequested event,
    Emitter<RestitutionState> emit,
  ) async {
    final previousReports = state.reports;
    final sameStatus = event.status == state.reportsStatus;
    emit(
      state.copyWith(
        reportsLoading: true,
        clearReportsFailure: true,
        reportsStatus: event.status,
        clearReportsStatus: event.status == null,
      ),
    );
    final result = await _getReports(page: event.page, status: event.status);
    result.fold(
      (page) => emit(
        state.copyWith(
          reportsPage: page,
          reports: event.page > 1 && sameStatus
              ? [...previousReports, ...page.items]
              : page.items,
          reportsLoading: false,
        ),
      ),
      (failure) =>
          emit(state.copyWith(reportsLoading: false, reportsFailure: failure)),
    );
  }

  Future<void> _resolve(
    AdminRestitutionReportResolved event,
    Emitter<RestitutionState> emit,
  ) async {
    emit(
      state.copyWith(
        busyReportId: event.reportId,
        clearReportsFailure: true,
        clearResolutionMessage: true,
      ),
    );
    final result = await _resolveReport(
      event.reportId,
      status: event.status,
      note: event.note,
    );
    result.fold(
      (_) {
        emit(
          state.copyWith(
            clearBusyReport: true,
            resolutionMessage: event.status == 'resolved'
                ? 'Signalement traité.'
                : 'Signalement rejeté.',
          ),
        );
        add(
          AdminRestitutionReportsRequested(
            status: state.reportsStatus,
            page: 1,
          ),
        );
      },
      (failure) =>
          emit(state.copyWith(clearBusyReport: true, reportsFailure: failure)),
    );
  }
}
