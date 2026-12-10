import 'package:flutter_test/flutter_test.dart';
import 'package:lostfound_app/core/di/injection.dart';
import 'package:lostfound_app/features/restitutions/domain/repositories/restitution_repository.dart';
import 'package:lostfound_app/features/restitutions/presentation/bloc/restitutions_bloc.dart';
import 'package:lostfound_app/features/restitutions/presentation/pages/restitutions_page.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/fake_repositories.dart';

void main() {
  setUp(() {
    getIt.reset();
    getIt.registerFactory<RestitutionRepository>(
      () => FakeRestitutionRepository(),
    );
    getIt.registerFactory(
      () => RestitutionsBloc(getIt<RestitutionRepository>()),
    );
  });

  tearDown(() => getIt.reset());

  testWidgets('affiche la photo de l’objet restitué', (tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: RestitutionsPage()));
    await tester.pumpAndSettle();

    expect(find.text('Sac restitué'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });
}
