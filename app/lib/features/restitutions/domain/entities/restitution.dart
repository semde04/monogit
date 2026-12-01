import 'package:equatable/equatable.dart';

class Restitution extends Equatable {
  const Restitution({
    required this.id,
    required this.itemTitle,
    required this.itemType,
    required this.category,
    required this.returnedAt,
    this.reportsCount = 0,
  });

  final String id, itemTitle, itemType, category;
  final DateTime returnedAt;
  final int reportsCount;

  Restitution copyWith({
    String? id,
    String? itemTitle,
    String? itemType,
    String? category,
    DateTime? returnedAt,
    int? reportsCount,
  }) => Restitution(
    id: id ?? this.id,
    itemTitle: itemTitle ?? this.itemTitle,
    itemType: itemType ?? this.itemType,
    category: category ?? this.category,
    returnedAt: returnedAt ?? this.returnedAt,
    reportsCount: reportsCount ?? this.reportsCount,
  );

  @override
  List<Object?> get props => [
    id,
    itemTitle,
    itemType,
    category,
    returnedAt,
    reportsCount,
  ];
}

class RestitutionPage extends Equatable {
  const RestitutionPage({
    required this.items,
    required this.page,
    required this.totalPages,
  });

  final List<Restitution> items;
  final int page, totalPages;

  RestitutionPage copyWith({
    List<Restitution>? items,
    int? page,
    int? totalPages,
  }) => RestitutionPage(
    items: items ?? this.items,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
  );

  @override
  List<Object?> get props => [items, page, totalPages];
}
