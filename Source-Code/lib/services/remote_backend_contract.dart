// Authenticated remote backend contract for SpareSwap multi-user deployments.
//
// Defines authenticated operations for listings, pickup requests, reviews, and
// notifications. In production, the server MUST enforce ownership and access
// permissions (never trust client-side checks alone). When unconfigured, the
// app runs in clearly labelled local demo mode.

import '../models/marketplace_models.dart';
import 'review_service.dart';

class BackendAuthSession {
  const BackendAuthSession({
    required this.userId,
    required this.accessToken,
    required this.expiresAt,
  });

  final String userId;
  final String accessToken;
  final DateTime expiresAt;

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

class BackendNotConfiguredException implements Exception {
  const BackendNotConfiguredException([
    this.message =
        'No live backend is configured. SpareSwap is running in clearly labelled local demo mode.',
  ]);

  final String message;

  @override
  String toString() => 'BackendNotConfiguredException: $message';
}

class NotificationPayload {
  const NotificationPayload({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
}

/// Authenticated backend contract for live multi-user deployments.
///
/// Server-side requirements:
/// - Verify bearer token and user identity on every mutating request.
/// - Enforce listing ownership before allowing edit/delete.
/// - Enforce buyer/seller participation before revealing pickup zone or relay code.
/// - Enforce one review per completed pickup and validate rating bounds server-side.
/// - Strip exact phone/email/street address from all public listing responses.
abstract class AuthenticatedMarketplaceBackend {
  bool get isConfigured;
  String get modeLabel;

  Future<List<PartListing>> listPublicListings();
  Future<PartListing> createListing(BackendAuthSession session, PartListing listing);
  Future<PartListing> updateListing(BackendAuthSession session, PartListing listing);
  Future<void> deleteListing(BackendAuthSession session, String listingId);

  Future<PickupRequest> createPickupRequest(
    BackendAuthSession session,
    PickupRequest request,
  );
  Future<PickupRequest> updatePickupStatus(
    BackendAuthSession session,
    String requestId,
    RequestStatus nextStatus,
  );

  Future<PickupReview> submitReview(BackendAuthSession session, PickupReview review);
  Future<List<NotificationPayload>> fetchNotifications(BackendAuthSession session);
}

/// Default placeholder used when no remote server URL/credentials are configured.
class UnconfiguredBackend implements AuthenticatedMarketplaceBackend {
  @override
  bool get isConfigured => false;

  @override
  String get modeLabel => 'Local Demo Mode (No Live Backend Configured)';

  @override
  Future<List<PartListing>> listPublicListings() =>
      throw const BackendNotConfiguredException();

  @override
  Future<PartListing> createListing(BackendAuthSession session, PartListing listing) =>
      throw const BackendNotConfiguredException();

  @override
  Future<PartListing> updateListing(BackendAuthSession session, PartListing listing) =>
      throw const BackendNotConfiguredException();

  @override
  Future<void> deleteListing(BackendAuthSession session, String listingId) =>
      throw const BackendNotConfiguredException();

  @override
  Future<PickupRequest> createPickupRequest(
    BackendAuthSession session,
    PickupRequest request,
  ) =>
      throw const BackendNotConfiguredException();

  @override
  Future<PickupRequest> updatePickupStatus(
    BackendAuthSession session,
    String requestId,
    RequestStatus nextStatus,
  ) =>
      throw const BackendNotConfiguredException();

  @override
  Future<PickupReview> submitReview(BackendAuthSession session, PickupReview review) =>
      throw const BackendNotConfiguredException();

  @override
  Future<List<NotificationPayload>> fetchNotifications(BackendAuthSession session) =>
      throw const BackendNotConfiguredException();
}
