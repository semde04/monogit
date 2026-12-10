import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../domain/entities/restitution.dart';
import '../bloc/restitutions_bloc.dart';

const _brand = Color(0xff087765);
const _brandSoft = Color(0xffe3f1ec);
const _ink = Color(0xff202624);
const _muted = Color(0xff58625e);

const _reasonLabels = <String, String>{
  'WRONG_OWNER': 'Mauvais propriétaire',
  'FAKE_ITEM': 'Objet fictif',
  'IMPROPER_RETURN': 'Restitution irrégulière',
  'OTHER': 'Autre motif',
};

class RestitutionsPage extends StatelessWidget {
  const RestitutionsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final bloc = getIt<RestitutionsBloc>();
      bloc.add(const RestitutionsRequested());
      return bloc;
    },
    child: const _RestitutionsView(),
  );
}

class _RestitutionsView extends StatefulWidget {
  const _RestitutionsView();

  @override
  State<_RestitutionsView> createState() => _RestitutionsViewState();
}

class _RestitutionsViewState extends State<_RestitutionsView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _refresh() => context.read<RestitutionsBloc>().add(
    RestitutionsRequested(
      page: 1,
      search: _searchController.text.trim(),
      category: context.read<RestitutionsBloc>().state.category,
      type: context.read<RestitutionsBloc>().state.type,
    ),
  );

  @override
  Widget build(BuildContext context) =>
      BlocListener<RestitutionsBloc, RestitutionState>(
        listenWhen: (previous, current) =>
            previous.failure?.message != current.failure?.message ||
            previous.reportMessage != current.reportMessage,
        listener: (context, state) {
          final message = state.reportMessage ?? state.failure?.message;
          if (message == null) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        },
        child: Scaffold(
          backgroundColor: const Color(0xfff8f9f7),
          appBar: AppBar(
            title: const Text('Restitutions'),
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            actions: [
              IconButton(
                tooltip: 'Actualiser',
                onPressed: _refresh,
                icon: const Icon(Icons.refresh_outlined),
              ),
            ],
          ),
          body: BlocBuilder<RestitutionsBloc, RestitutionState>(
            builder: (context, state) {
              return RefreshIndicator(
                onRefresh: () async => _refresh(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                  children: [
                    _Intro(
                      controller: _searchController,
                      type: state.type,
                      onSearch: _refresh,
                      onTypeChanged: (type) =>
                          context.read<RestitutionsBloc>().add(
                            RestitutionsRequested(
                              search: _searchController.text.trim(),
                              type: type,
                            ),
                          ),
                    ),
                    const SizedBox(height: 14),
                    if (state.loading && state.records.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 60),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (state.records.isEmpty)
                      _Empty(message: state.failure?.message)
                    else
                      Column(
                        children: [
                          for (final record in state.records)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _RecordCard(
                                record: record,
                                busy: state.reportingId == record.id,
                                onReport: () =>
                                    _openReportDialog(context, record),
                              ),
                            ),
                          if (state.loadingMore)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 18),
                              child: Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          else if ((state.page?.totalPages ?? 1) >
                              (state.page?.page ?? 1))
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () {
                                  final bloc = context.read<RestitutionsBloc>();
                                  bloc.add(
                                    RestitutionsRequested(
                                      page: (state.page?.page ?? 1) + 1,
                                      search: state.search,
                                      category: state.category,
                                      type: state.type,
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.expand_more),
                                label: const Text('Voir plus'),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      );

  Future<void> _openReportDialog(
    BuildContext context,
    Restitution record,
  ) async {
    final reasonController = ValueNotifier<String>('WRONG_OWNER');
    final detailsController = TextEditingController();
    String? error;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Signaler cette restitution'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  record.itemTitle,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: reasonController.value,
                  decoration: const InputDecoration(
                    labelText: 'Motif',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final entry in _reasonLabels.entries)
                      DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => reasonController.value = value);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: detailsController,
                  maxLines: 4,
                  maxLength: 500,
                  decoration: const InputDecoration(
                    labelText: 'Précisez le problème',
                    hintText: 'Au moins 10 caractères',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      error!,
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () {
                final details = detailsController.text.trim();
                if (details.length < 10) {
                  setState(
                    () =>
                        error = 'Ajoutez au moins 10 caractères de précision.',
                  );
                  return;
                }
                context.read<RestitutionsBloc>().add(
                  RestitutionReportSubmitted(
                    recordId: record.id,
                    reason: reasonController.value,
                    details: details,
                  ),
                );
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Envoyer'),
            ),
          ],
        ),
      ),
    );
    reasonController.dispose();
    detailsController.dispose();
  }
}

class _Intro extends StatelessWidget {
  const _Intro({
    required this.controller,
    required this.type,
    required this.onSearch,
    required this.onTypeChanged,
  });

  final TextEditingController controller;
  final String? type;
  final VoidCallback onSearch;
  final ValueChanged<String?> onTypeChanged;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _brandSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.redeem_outlined, color: _brand),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Historique public',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: _ink,
                      ),
                    ),
                    Text(
                      'Les restitutions sont anonymisées. Signalez un abus à l’administration.',
                      style: TextStyle(color: _muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: controller,
            onSubmitted: (_) => onSearch(),
            decoration: InputDecoration(
              hintText: 'Rechercher un objet ou une catégorie…',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: IconButton(
                icon: const Icon(Icons.arrow_forward, size: 18),
                tooltip: 'Rechercher',
                onPressed: onSearch,
              ),
              isDense: true,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 7,
            children: [
              for (final entry in <String?, String>{
                null: 'Tous',
                'FOUND': 'Objets trouvés',
                'LOST': 'Objets perdus',
              }.entries)
                ChoiceChip(
                  label: Text(entry.value),
                  selected: type == entry.key,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => onTypeChanged(entry.key),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({
    required this.record,
    required this.busy,
    required this.onReport,
  });

  final Restitution record;
  final bool busy;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      child: Row(
        children: [
          _recordImage(record),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.itemTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  children: [
                    _Tag(label: record.itemType == 'LOST' ? 'Perdu' : 'Trouvé'),
                    _Tag(label: record.category),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  'Restitué le ${_formatDate(record.returnedAt)}'
                  '${record.reportsCount > 0 ? ' · ${record.reportsCount} signalement(s)' : ''}',
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Signaler un abus',
            onPressed: busy ? null : onReport,
            icon: busy
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.flag_outlined, color: _brand),
          ),
        ],
      ),
    ),
  );
}

Widget _recordImage(Restitution record) {
  final placeholder = Container(
    width: 52,
    height: 52,
    decoration: BoxDecoration(
      color: _brandSoft,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(
      record.itemType == 'LOST'
          ? Icons.search_off_outlined
          : Icons.redeem_outlined,
      color: _brand,
    ),
  );
  final imageData = record.imageData;
  if (imageData == null || imageData.isEmpty) return placeholder;
  try {
    final bytes = base64Decode(imageData.split(',').last);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.memory(
        bytes,
        width: 52,
        height: 52,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
      ),
    );
  } catch (_) {
    return placeholder;
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: _brandSoft,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: _brand,
        fontSize: 10,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty({this.message});
  final String? message;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 20),
      child: Column(
        children: [
          const Icon(
            Icons.history_toggle_off_outlined,
            size: 36,
            color: _muted,
          ),
          const SizedBox(height: 12),
          Text(
            message ?? 'Aucune restitution publiée pour le moment.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted),
          ),
        ],
      ),
    ),
  );
}

String _formatDate(DateTime value) =>
    '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
