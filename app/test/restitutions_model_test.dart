import 'package:flutter_test/flutter_test.dart';
import 'package:lostfound_app/features/restitutions/data/models/restitution_model.dart';
import 'package:lostfound_app/features/restitutions/data/models/restitution_report_model.dart';

const _image = 'data:image/png;base64,aGVsbG8=';

void main() {
  test('parse la photo de l’objet restitué', () {
    final page = RestitutionModel.fromList({
      'data': [
        {
          '_id': 'r1',
          'itemTitle': 'Sac bleu',
          'itemType': 'FOUND',
          'category': 'BAGS',
          'returnedAt': '2026-11-30T10:00:00.000Z',
          'imageData': _image,
        },
      ],
      'meta': {'totalPages': 1},
    }, page: 1);

    expect(page.items.single.imageData, _image);
  });

  test('parse la photo et les noms des deux parties du litige', () {
    final page = RestitutionReportModel.fromList({
      'data': [
        {
          '_id': 'rr1',
          'record': {
            '_id': 'r1',
            'itemTitle': 'Sac bleu',
            'itemType': 'FOUND',
            'category': 'BAGS',
            'returnedAt': '2026-11-30T10:00:00.000Z',
            'imageData': _image,
            'finderName': 'Alice Trouveuse',
            'claimantName': 'Bob Réclamant',
          },
          'reporter': {'name': 'Charlie Signalant', 'email': 'charlie@univ.fr'},
          'reason': 'WRONG_OWNER',
          'details': 'Le sac a été remis à la mauvaise personne.',
          'status': 'pending',
          'createdAt': '2026-12-01T10:00:00.000Z',
        },
      ],
      'meta': {'totalPages': 1},
    }, page: 1);

    final report = page.items.single;
    expect(report.imageData, _image);
    expect(report.finderName, 'Alice Trouveuse');
    expect(report.claimantName, 'Bob Réclamant');
    expect(report.reporterName, 'Charlie Signalant');
  });
}
