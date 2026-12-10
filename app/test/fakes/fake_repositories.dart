import 'package:lostfound_app/core/error/failures.dart';
import 'package:lostfound_app/core/error/result.dart';
import 'package:lostfound_app/features/auth/domain/entities/app_user.dart';
import 'package:lostfound_app/features/auth/domain/entities/auth_session.dart';
import 'package:lostfound_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:lostfound_app/features/claims/domain/entities/claim.dart';
import 'package:lostfound_app/features/claims/domain/repositories/claim_repository.dart';
import 'package:lostfound_app/features/items/domain/entities/item.dart';
import 'package:lostfound_app/features/items/domain/repositories/item_repository.dart';
import 'package:lostfound_app/features/messages/domain/entities/chat_message.dart';
import 'package:lostfound_app/features/messages/domain/repositories/message_repository.dart';
import 'package:lostfound_app/features/moderation/domain/entities/admin_activity.dart';
import 'package:lostfound_app/features/moderation/domain/entities/admin_overview.dart';
import 'package:lostfound_app/features/moderation/domain/repositories/moderation_repository.dart';
import 'package:lostfound_app/features/restitutions/domain/entities/restitution.dart';
import 'package:lostfound_app/features/restitutions/domain/entities/restitution_report.dart';
import 'package:lostfound_app/features/restitutions/domain/repositories/restitution_repository.dart';

const testUser = AppUser(
  id: 'u1',
  name: 'Ada',
  email: 'ada@univ.fr',
  isSuspended: false,
);
const testSession = AuthSession(
  accessToken: 'access',
  refreshToken: 'refresh',
  user: testUser,
);
const failure = ServerFailure('Erreur serveur', code: 'SERVER_ERROR');

final testItem = Item(
  id: 'i1',
  title: 'Sac',
  description: 'Trouvé en amphi',
  category: 'BAGS',
  location: 'Amphi C',
  type: 'FOUND',
  ownerId: 'u1',
  createdAt: DateTime(2026),
);

final testClaim = Claim(
  id: 'c1',
  itemId: 'i1',
  itemTitle: 'Sac',
  claimantId: 'u2',
  claimantName: 'Bob',
  status: 'pending',
  createdAt: DateTime(2026),
);

final testMessage = ChatMessage(
  id: 'm1',
  senderId: 'u2',
  senderName: 'Bob',
  text: 'Bonjour',
  createdAt: DateTime(2026),
);

final testAdminItem = AdminItemSummary(
  id: 'i1',
  title: 'Sac',
  description: 'Trouvé en amphi',
  location: 'Amphi C',
  type: 'FOUND',
  ownerId: 'u1',
  category: 'BAGS',
  ownerName: 'Ada',
  ownerMatricule: 'A1',
  createdAt: DateTime(2026),
  isRemoved: false,
  isClosed: true,
  isReturned: true,
);

final testOverview = AdminOverview(
  userCount: 1,
  itemCount: 1,
  claimCount: 1,
  pendingClaimCount: 1,
  newUsersToday: 1,
  actionsToday: 2,
  foundReportsToday: 1,
  returnedItems: 1,
  users: const [
    AdminUserSummary(
      id: 'u1',
      name: 'Ada',
      email: 'ada@univ.fr',
      matricule: 'A1',
      role: 'user',
      isSuspended: false,
    ),
  ],
  items: [testAdminItem],
);

final testAdminItemsPage = AdminItemPage(
  items: [testAdminItem],
  page: 1,
  totalPages: 2,
);

const testImageData =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';

final testRestitution = Restitution(
  id: 'r1',
  itemTitle: 'Sac restitué',
  itemType: 'FOUND',
  category: 'BAGS',
  returnedAt: DateTime(2026, 11, 30),
  imageData: testImageData,
  reportsCount: 1,
);

final testRestitutionPage = RestitutionPage(
  items: [testRestitution],
  page: 1,
  totalPages: 2,
);

final testRestitutionReport = RestitutionReport(
  id: 'rr1',
  recordId: 'r1',
  itemTitle: 'Sac restitué',
  itemType: 'FOUND',
  category: 'BAGS',
  returnedAt: DateTime(2026, 11, 30),
  imageData: testImageData,
  finderName: 'Alice Trouveuse',
  claimantName: 'Bob Réclamant',
  recipientName: 'Bob Réclamant',
  reporterName: 'Charlie Signalant',
  reporterEmail: 'charlie@univ.fr',
  reason: 'WRONG_OWNER',
  details: 'Le sac a été rendu à la mauvaise personne.',
  status: 'pending',
  createdAt: DateTime(2026, 12, 1),
);

final testRestitutionReportPage = RestitutionReportPage(
  items: [testRestitutionReport],
  page: 1,
  totalPages: 1,
);

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    this.currentResult,
    this.loginResult,
    this.registerResult,
    this.throwOnCurrent = false,
  });

  Result<AppUser>? currentResult;
  bool throwOnCurrent;
  Result<AuthSession>? loginResult;
  Result<AuthSession>? registerResult;
  int logoutCalls = 0;

  @override
  Future<Result<AppUser>> currentUser() async {
    if (throwOnCurrent) throw StateError('Stockage indisponible');
    return currentResult ?? const Ok<AppUser>(testUser);
  }

  @override
  Future<Result<AuthSession>> login(String email, String password) async =>
      loginResult ?? const Ok<AuthSession>(testSession);

  @override
  Future<Result<AuthSession>> register(
    String name,
    String email,
    String matricule,
    String password,
  ) async => registerResult ?? const Ok<AuthSession>(testSession);

  @override
  Future<void> logout() async {
    logoutCalls++;
  }
}

class FakeItemRepository implements ItemRepository {
  FakeItemRepository({
    this.itemsResult,
    this.itemResult,
    this.closeResult,
    this.createResult,
    this.cached = const [],
  });

  Result<List<Item>>? itemsResult;
  Result<Item>? itemResult;
  Result<Item>? closeResult;
  Result<Item>? createResult;
  List<Item> cached;

  @override
  Future<List<Item>> cachedItems() async => cached;

  @override
  Future<Result<List<Item>>> getItems({
    String? search,
    String? category,
    String? type,
  }) async => itemsResult ?? Ok<List<Item>>([testItem]);

  @override
  Future<Result<Item>> getItem(String id) async =>
      itemResult ?? Ok<Item>(testItem);

  @override
  Future<Result<Item>> createItem({
    required String title,
    required String description,
    required String category,
    required String location,
    required String type,
    String? proofQuestion,
    String? imageData,
  }) async => createResult ?? Ok<Item>(testItem);

  @override
  Future<Result<Item>> closeItem(String id) async =>
      closeResult ?? Ok<Item>(testItem.copyWith(isClosed: true));
}

class FakeClaimRepository implements ClaimRepository {
  FakeClaimRepository({
    this.claimsResult,
    this.createdResult,
    this.statusResult,
    this.confirmResult,
  });

  Result<List<Claim>>? claimsResult;
  Result<Claim>? createdResult;
  Result<Claim>? statusResult;
  Result<Claim>? confirmResult;

  @override
  Future<Result<List<Claim>>> getClaims() async =>
      claimsResult ?? Ok<List<Claim>>([testClaim]);

  @override
  Future<Result<Claim>> createClaim(String itemId, String proofAnswer) async =>
      createdResult ?? Ok<Claim>(testClaim);

  @override
  Future<Result<Claim>> updateStatus(String claimId, String status) async =>
      statusResult ?? Ok<Claim>(testClaim.copyWith(status: status));

  @override
  Future<Result<Claim>> confirmReturn(String claimId) async =>
      confirmResult ?? Ok<Claim>(testClaim.copyWith(status: 'returned'));
}

class FakeMessageRepository implements MessageRepository {
  FakeMessageRepository({this.messagesResult, this.sentResult});

  Result<List<ChatMessage>>? messagesResult;
  Result<ChatMessage>? sentResult;

  @override
  Future<Result<List<ChatMessage>>> getMessages(String claimId) async =>
      messagesResult ?? Ok<List<ChatMessage>>([testMessage]);

  @override
  Future<Result<ChatMessage>> send(String claimId, String text) async =>
      sentResult ?? Ok<ChatMessage>(testMessage);
}

final testActivityPage = AdminActivityPage(
  items: [
    AdminActivity(
      id: 'a1',
      type: 'auth.register',
      actorName: 'Ada',
      summary: 'Nouveau compte créé : Ada',
      createdAt: DateTime(2026),
    ),
  ],
  page: 1,
  totalPages: 1,
);

class FakeModerationRepository implements ModerationRepository {
  FakeModerationRepository({
    this.overviewResult,
    this.activityResult,
    this.itemsResult,
    this.moderationResult,
    this.suspensionResult,
  });

  Result<AdminOverview>? overviewResult;
  Result<AdminActivityPage>? activityResult;
  Result<AdminItemPage>? itemsResult;
  Result<void>? moderationResult;
  Result<AdminUserSummary>? suspensionResult;

  int? lastItemsPage;
  String? lastItemsSearch;
  String? lastItemsType;
  bool? lastItemsClosed;
  bool? lastItemsRemoved;
  bool? lastItemsReturned;
  String? suspendedUserId;
  bool? suspendedValue;
  String? suspensionReason;

  @override
  Future<Result<AdminOverview>> getOverview() async =>
      overviewResult ?? Ok<AdminOverview>(testOverview);

  @override
  Future<Result<AdminActivityPage>> getActivity({
    int page = 1,
    int limit = 20,
    String? type,
  }) async => activityResult ?? Ok<AdminActivityPage>(testActivityPage);

  @override
  Future<Result<AdminItemPage>> getAdminItems({
    int page = 1,
    String? search,
    String? type,
    bool? isClosed,
    bool? isRemoved,
    bool? isReturned,
  }) async {
    lastItemsPage = page;
    lastItemsSearch = search;
    lastItemsType = type;
    lastItemsClosed = isClosed;
    lastItemsRemoved = isRemoved;
    lastItemsReturned = isReturned;
    return itemsResult ??
        Ok<AdminItemPage>(
          AdminItemPage(
            items: testAdminItemsPage.items,
            page: page,
            totalPages: testAdminItemsPage.totalPages,
          ),
        );
  }

  @override
  Future<Result<void>> setItemRemoved(
    String itemId, {
    required bool isRemoved,
    String? reason,
  }) async => moderationResult ?? const Ok<void>(null);

  @override
  Future<Result<AdminUserSummary>> setUserSuspension(
    String userId, {
    required bool isSuspended,
    String? reason,
  }) async {
    suspendedUserId = userId;
    suspendedValue = isSuspended;
    suspensionReason = reason;
    return suspensionResult ??
        Ok<AdminUserSummary>(
          testOverview.users.single.copyWith(isSuspended: isSuspended),
        );
  }
}

class FakeRestitutionRepository implements RestitutionRepository {
  FakeRestitutionRepository({
    this.restitutionsResult,
    this.restitutionsResults,
    this.reportResult,
    this.reportsResult,
    this.resolveResult,
  });

  Result<RestitutionPage>? restitutionsResult;
  List<Result<RestitutionPage>>? restitutionsResults;
  int restitutionsCalls = 0;
  Result<void>? reportResult;
  Result<RestitutionReportPage>? reportsResult;
  Result<void>? resolveResult;

  int? lastRestitutionsPage;
  String? lastRestitutionsSearch;
  String? lastRestitutionsCategory;
  String? lastRestitutionsType;
  String? reportedRecordId;
  String? reportReason;
  String? reportDetails;
  String? lastReportsStatus;
  String? resolvedReportId;
  String? resolvedStatus;
  String? resolutionNote;

  @override
  Future<Result<RestitutionPage>> getRestitutions({
    int page = 1,
    int limit = 20,
    String? search,
    String? category,
    String? type,
  }) async {
    lastRestitutionsPage = page;
    lastRestitutionsSearch = search;
    lastRestitutionsCategory = category;
    lastRestitutionsType = type;
    final results = restitutionsResults;
    if (results != null && results.isNotEmpty) {
      final index = restitutionsCalls < results.length
          ? restitutionsCalls
          : results.length - 1;
      restitutionsCalls++;
      return results[index];
    }
    return restitutionsResult ??
        Ok<RestitutionPage>(
          RestitutionPage(
            items: testRestitutionPage.items,
            page: page,
            totalPages: testRestitutionPage.totalPages,
          ),
        );
  }

  @override
  Future<Result<void>> reportRestitution(
    String recordId, {
    required String reason,
    required String details,
  }) async {
    reportedRecordId = recordId;
    reportReason = reason;
    reportDetails = details;
    return reportResult ?? const Ok<void>(null);
  }

  @override
  Future<Result<RestitutionReportPage>> getRestitutionReports({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    lastReportsStatus = status;
    return reportsResult ??
        Ok<RestitutionReportPage>(
          RestitutionReportPage(
            items: testRestitutionReportPage.items,
            page: page,
            totalPages: testRestitutionReportPage.totalPages,
          ),
        );
  }

  @override
  Future<Result<void>> resolveRestitutionReport(
    String reportId, {
    required String status,
    String? note,
  }) async {
    resolvedReportId = reportId;
    resolvedStatus = status;
    resolutionNote = note;
    return resolveResult ?? const Ok<void>(null);
  }
}
