import '../../domain/entities/claim.dart';

class ClaimModel {
  const ClaimModel(this.entity);
  final Claim entity;

  factory ClaimModel.fromJson(Map<String, dynamic> json) {
    final item = json['item'];
    final claimant = json['claimant'];
    final itemMap = item is Map<String, dynamic>
        ? item
        : const <String, dynamic>{};
    final claimantMap = claimant is Map<String, dynamic>
        ? claimant
        : const <String, dynamic>{};
    final receipt = json['returnReceipt'] is Map<String, dynamic>
        ? json['returnReceipt'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final createdAt =
        DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
        DateTime.now();
    final timeline = (json['timeline'] as List<dynamic>? ?? const <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(
          (entry) => ClaimTimelineEntry(
            type: entry['type']?.toString() ?? 'claim.status',
            actorRole: entry['actorRole']?.toString() ?? 'system',
            actorName: entry['actorName']?.toString() ?? 'LostFound',
            summary: entry['summary']?.toString() ?? '',
            at: DateTime.tryParse(entry['at']?.toString() ?? '') ?? createdAt,
          ),
        )
        .toList();
    return ClaimModel(
      Claim(
        id: (json['_id'] ?? json['id'] ?? '').toString(),
        itemId: (itemMap['_id'] ?? itemMap['id'] ?? item ?? '').toString(),
        itemTitle:
            itemMap['title']?.toString() ??
            json['itemTitleSnapshot']?.toString() ??
            receipt['itemTitle']?.toString() ??
            'Objet',
        itemType:
            itemMap['type']?.toString() ??
            json['itemTypeSnapshot']?.toString() ??
            receipt['itemType']?.toString() ??
            'FOUND',
        proofQuestion: itemMap['proofQuestion']?.toString(),
        claimantId: (claimantMap['_id'] ?? claimantMap['id'] ?? claimant ?? '')
            .toString(),
        claimantName: claimantMap['name']?.toString() ?? 'Utilisateur',
        status: json['status']?.toString() ?? 'pending',
        proofAnswer: json['proofAnswer']?.toString() ?? '',
        createdAt: createdAt,
        ownerConfirmedReturn: json['ownerConfirmedReturnAt'] != null,
        claimantConfirmedReturn: json['claimantConfirmedReturnAt'] != null,
        returnedAt: DateTime.tryParse(
          (json['returnedAt'] ?? receipt['confirmedAt'])?.toString() ?? '',
        ),
        finderName:
            (receipt['finder'] is Map<String, dynamic>
                    ? receipt['finder']['name']
                    : receipt['finderName'])
                ?.toString(),
        recipientName:
            (receipt['recipient'] is Map<String, dynamic>
                    ? receipt['recipient']['name']
                    : receipt['recipientName'])
                ?.toString(),
        timeline: timeline,
      ),
    );
  }
}
