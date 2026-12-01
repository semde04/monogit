import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lostfound_app/core/error/result.dart';
import 'package:lostfound_app/features/restitutions/presentation/bloc/restitutions_bloc.dart';

import 'fakes/fake_repositories.dart';

void main() {
  final repository = FakeRestitutionRepository();
  blocTest<RestitutionsBloc, RestitutionState>(
    'charge l’historique public avec ses filtres',
    build: () {
      repository.lastRestitutionsPage = null;
      return RestitutionsBloc(repository);
    },
    act: (bloc) =>
        bloc.add(const RestitutionsRequested(search: 'Sac', type: 'FOUND')),
    verify: (bloc) {
      expect(repository.lastRestitutionsPage, 1);
      expect(repository.lastRestitutionsSearch, 'Sac');
      expect(repository.lastRestitutionsType, 'FOUND');
      expect(bloc.state.records, [testRestitution]);
      expect(bloc.state.loading, isFalse);
    },
  );

  blocTest<RestitutionsBloc, RestitutionState>(
    'accumule les restitutions lors du chargement de la page suivante',
    build: () => RestitutionsBloc(
      FakeRestitutionRepository(
        restitutionsResults: [
          Ok(testRestitutionPage.copyWith(items: [testRestitution])),
          Ok(
            testRestitutionPage.copyWith(
              items: [testRestitution.copyWith(id: 'r2')],
              page: 2,
            ),
          ),
        ],
      ),
    ),
    act: (bloc) {
      bloc.add(const RestitutionsRequested());
      bloc.add(const RestitutionsRequested(page: 2));
    },
    verify: (bloc) {
      expect(bloc.state.records.map((record) => record.id), ['r1', 'r2']);
      expect(bloc.state.records.last.id, 'r2');
      expect(bloc.state.loadingMore, isFalse);
    },
  );

  final reportRepository = FakeRestitutionRepository();
  blocTest<RestitutionsBloc, RestitutionState>(
    'transmet un signalement à l’administration',
    build: () => RestitutionsBloc(reportRepository),
    act: (bloc) => bloc.add(
      const RestitutionReportSubmitted(
        recordId: 'r1',
        reason: 'WRONG_OWNER',
        details: 'Le sac a été rendu à la mauvaise personne.',
      ),
    ),
    verify: (bloc) {
      expect(reportRepository.reportedRecordId, 'r1');
      expect(reportRepository.reportReason, 'WRONG_OWNER');
      expect(reportRepository.reportDetails, contains('mauvaise personne'));
      expect(bloc.state.reportingId, isNull);
      expect(bloc.state.reportMessage, contains('Signalement transmis'));
    },
  );

  blocTest<RestitutionsBloc, RestitutionState>(
    'signale un échec de signalement',
    build: () => RestitutionsBloc(
      FakeRestitutionRepository(reportResult: const Err(failure)),
    ),
    act: (bloc) => bloc.add(
      const RestitutionReportSubmitted(
        recordId: 'r1',
        reason: 'OTHER',
        details: 'Un autre problème grave à vérifier.',
      ),
    ),
    verify: (bloc) {
      expect(bloc.state.reportingId, isNull);
      expect(bloc.state.failure, failure);
    },
  );

  final adminRepository = FakeRestitutionRepository();
  blocTest<RestitutionsBloc, RestitutionState>(
    'charge la file des litiges en attente',
    build: () => RestitutionsBloc(adminRepository),
    act: (bloc) =>
        bloc.add(const AdminRestitutionReportsRequested(status: 'pending')),
    verify: (bloc) {
      expect(adminRepository.lastReportsStatus, 'pending');
      expect(bloc.state.reports, [testRestitutionReport]);
      expect(bloc.state.reportsLoading, isFalse);
    },
  );

  final resolveRepository = FakeRestitutionRepository();
  blocTest<RestitutionsBloc, RestitutionState>(
    'traite un litige puis rafraîchit la file',
    build: () => RestitutionsBloc(resolveRepository),
    act: (bloc) {
      bloc.add(const AdminRestitutionReportsRequested(status: 'pending'));
      bloc.add(
        const AdminRestitutionReportResolved(
          reportId: 'rr1',
          status: 'resolved',
          note: 'Restitution annulée.',
        ),
      );
    },
    verify: (bloc) {
      expect(resolveRepository.resolvedReportId, 'rr1');
      expect(resolveRepository.resolvedStatus, 'resolved');
      expect(resolveRepository.resolutionNote, 'Restitution annulée.');
      expect(resolveRepository.lastReportsStatus, 'pending');
      expect(bloc.state.busyReportId, isNull);
      expect(bloc.state.resolutionMessage, 'Signalement traité.');
    },
  );
}
