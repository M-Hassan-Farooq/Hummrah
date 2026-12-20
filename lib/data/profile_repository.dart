import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import '../models/emergency_contact.dart';
import '../models/review.dart';
import '../models/user.dart';
import '../models/user_report.dart';
import '../models/vehicle.dart';
import 'supabase_service.dart';

/// In-memory repository for user profiles, vehicles, emergency contacts,
/// reviews, reports, blocked users, and privacy/notification settings.
class ProfileRepository extends ChangeNotifier {
  ProfileRepository() { _resetToEmpty(); }

  final Map<String, User> _users = {};
  String _currentUserId = '';
  final Map<String, Vehicle> _vehicles = {};
  List<EmergencyContact> _emergencyContacts = [];
  final List<Review> _reviews = [];
  final List<UserReport> _reports = [];
  int _nextId = 200;

  // Settings & privacy toggles
  bool notifyRideRequests = true;
  bool notifyMessages = true;
  bool notifyReminders = true;
  String language = 'English';
  bool showPhoneOnlyAfterAccept = true;
  bool womenOnlyFilter = false;

  void _resetToEmpty() {
    _currentUserId = '';
    _users.clear();
    _vehicles.clear();
    _emergencyContacts.clear();
    _reviews.clear();
    _reports.clear();
  }

  User get currentUser => _users[_currentUserId] ??
      const User(id: '', name: 'Guest', phone: '', rating: 0);

  List<User> get allUsers => List.unmodifiable(_users.values);

  User? getUserById(String userId) => _users[userId];

  Vehicle? get myVehicle => _vehicles[_currentUserId];

  Vehicle? vehicleForUser(String userId) => _vehicles[userId];

  List<EmergencyContact> get emergencyContacts =>
      List.unmodifiable(_emergencyContacts);

  List<String> get blockedUserIds =>
      List.unmodifiable(currentUser.blockedUserIds);

  List<User> get blockedUsers => currentUser.blockedUserIds
      .map((id) => _users[id])
      .whereType<User>()
      .toList();

  List<UserReport> get reports => List.unmodifiable(_reports);

  bool isBlocked(String userId) =>
      currentUser.blockedUserIds.contains(userId);

  bool get isFemale =>
      currentUser.gender.toLowerCase() == 'female';

  /// Loads profiles, vehicles, and contacts from Supabase for the active user.
  Future<void> loadFromSupabase() async {
    final authUser = SupabaseService.currentAuthUser;
    if (authUser == null) return;

    try {
      final client = SupabaseService.client;
      final results = await Future.wait<dynamic>([
        client.from('profiles').select(),
        client.from('vehicles').select(),
        client.from('emergency_contacts').select().eq('user_id', authUser.id),
        client.from('blocked_users').select('blocked_id').eq(
              'blocker_id',
              authUser.id,
            ),
      ]);
      final profilesRows = results[0] as List<dynamic>;
      final vehicleRows = results[1] as List<dynamic>;
      final contactRows = results[2] as List<dynamic>;
      final blockedRows = results[3] as List<dynamic>;
      for (final row in profilesRows) {
        final user = User.fromJson(row);
        _users[user.id] = user;
      }

      if (!_users.containsKey(authUser.id)) {
        final meta = authUser.userMetadata ?? {};
        final fallback = User(
          id: authUser.id,
          name: (meta['name'] as String?) ?? 'RideShare User',
          phone: (meta['phone'] as String?) ?? '',
          email: authUser.email ?? '',
          rating: 5.0,
        );
        await client.from('profiles').upsert(fallback.toJson());
        _users[authUser.id] = fallback;
      }
      _currentUserId = authUser.id;

      for (final row in vehicleRows) {
        final uid = row['user_id'] as String;
        _vehicles[uid] = Vehicle.fromJson(row);
      }

      _emergencyContacts = contactRows
          .map(
            (r) => EmergencyContact(
              id: r['id'] as String,
              name: (r['name'] as String?) ?? '',
              phone: (r['phone'] as String?) ?? '',
              relationship: (r['relationship'] as String?) ?? '',
            ),
          )
          .toList();

      final blockedIds =
          blockedRows.map((r) => r['blocked_id'] as String).toList();
      _users[_currentUserId] =
          currentUser.copyWith(blockedUserIds: blockedIds);

      notifyListeners();
    } catch (e) {
      debugPrint('Supabase loadFromSupabase error: $e');
    }
  }

  /// Updates profile details for the currently logged-in user.
  void updateProfile({
    required String name,
    required String email,
    required String phone,
    required String gender,
    required String bio,
    String? photoPath,
  }) {
    final updated = currentUser.copyWith(
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      gender: gender,
      bio: bio.trim(),
      photoPath: photoPath ?? currentUser.photoPath,
    );
    _users[_currentUserId] = updated;
    // Reset women-only filter if user switches away from female
    if (gender.toLowerCase() != 'female') {
      womenOnlyFilter = false;
    }
    if (SupabaseService.currentAuthUser != null) {
      SupabaseService.client
          .from('profiles')
          .upsert(updated.toJson())
          .ignore();
    }
    notifyListeners();
  }

  /// Sets verification status (e.g. after CNIC signup step).
  void setVerified(bool verified) {
    _users[_currentUserId] = currentUser.copyWith(verified: verified);
    if (SupabaseService.currentAuthUser != null) {
      SupabaseService.client
          .from('profiles')
          .update({'verified': verified})
          .eq('id', _currentUserId)
          .ignore();
    }
    notifyListeners();
  }

  /// Saves or updates the current user's vehicle.
  void saveVehicle(Vehicle vehicle) {
    _vehicles[_currentUserId] = vehicle;
    if (SupabaseService.currentAuthUser != null) {
      SupabaseService.client
          .from('vehicles')
          .upsert(vehicle.toJson(_currentUserId), onConflict: 'user_id')
          .ignore();
    }
    notifyListeners();
  }

  void deleteVehicle() {
    _vehicles.remove(_currentUserId);
    if (SupabaseService.currentAuthUser != null) {
      SupabaseService.client
          .from('vehicles')
          .delete()
          .eq('user_id', _currentUserId)
          .ignore();
    }
    notifyListeners();
  }

  // Emergency contacts (up to 3)
  String? addEmergencyContact({
    required String name,
    required String phone,
    required String relationship,
  }) {
    if (_emergencyContacts.length >= 3) {
      return 'You can save up to 3 emergency contacts.';
    }
    _emergencyContacts.add(
      EmergencyContact(
        id: 'ec_${_nextId++}',
        name: name.trim(),
        phone: phone.trim(),
        relationship: relationship.trim(),
      ),
    );
    notifyListeners();
    return null;
  }

  void updateEmergencyContact({
    required String id,
    required String name,
    required String phone,
    required String relationship,
  }) {
    final index = _emergencyContacts.indexWhere((c) => c.id == id);
    if (index == -1) return;
    _emergencyContacts[index] = _emergencyContacts[index].copyWith(
      name: name.trim(),
      phone: phone.trim(),
      relationship: relationship.trim(),
    );
    notifyListeners();
  }

  void deleteEmergencyContact(String id) {
    _emergencyContacts.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  // Reviews & ratings
  List<Review> reviewsForUser(String userId) {
    final list = _reviews.where((r) => r.toUserId == userId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  /// Returns the review the current user already gave [targetUserId] for [rideId], if any.
  Review? myReviewFor({
    required String rideId,
    required String targetUserId,
  }) {
    for (final review in _reviews) {
      if (review.rideId == rideId &&
          review.fromUserId == _currentUserId &&
          review.toUserId == targetUserId) {
        return review;
      }
    }
    return null;
  }

  bool hasRated({
    required String rideId,
    required String targetUserId,
  }) {
    return myReviewFor(rideId: rideId, targetUserId: targetUserId) != null;
  }

  /// Adds a review once per (ride, reviewer, target) and updates target's average rating.
  String? submitReview({
    required String rideId,
    required String targetUserId,
    required int rating,
    required List<String> tags,
    String comment = '',
  }) {
    if (hasRated(rideId: rideId, targetUserId: targetUserId)) {
      return 'You have already rated this user for this ride.';
    }
    final target = _users[targetUserId];
    if (target == null) return 'User not found.';

    final review = Review(
      id: 'rev_${_nextId++}',
      rideId: rideId,
      fromUserId: _currentUserId,
      fromUserName: currentUser.name,
      toUserId: targetUserId,
      rating: rating,
      tags: List<String>.from(tags),
      comment: comment.trim(),
      createdAt: DateTime.now(),
    );
    _reviews.insert(0, review);

    final newCount = target.ratingCount + 1;
    final newAverage =
        ((target.ratingAverage * target.ratingCount) + rating) / newCount;
    _users[targetUserId] = target.copyWith(
      ratingAverage: double.parse(newAverage.toStringAsFixed(1)),
      ratingCount: newCount,
    );
    notifyListeners();
    return null;
  }

  // Block / Unblock / Report
  void blockUser(String userId) {
    if (userId == _currentUserId) return;
    final blocked = List<String>.from(currentUser.blockedUserIds);
    if (blocked.contains(userId)) return;
    blocked.add(userId);
    _users[_currentUserId] = currentUser.copyWith(blockedUserIds: blocked);
    notifyListeners();
  }

  void unblockUser(String userId) {
    final blocked = List<String>.from(currentUser.blockedUserIds)
      ..remove(userId);
    _users[_currentUserId] = currentUser.copyWith(blockedUserIds: blocked);
    notifyListeners();
  }

  void reportUser({
    required String reportedUserId,
    required String reason,
    String details = '',
  }) {
    _reports.insert(
      0,
      UserReport(
        id: 'rep_${_nextId++}',
        reportedUserId: reportedUserId,
        reporterUserId: _currentUserId,
        reason: reason,
        details: details.trim(),
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  // Settings setters
  void setNotifyRideRequests(bool value) {
    notifyRideRequests = value;
    notifyListeners();
  }

  void setNotifyMessages(bool value) {
    notifyMessages = value;
    notifyListeners();
  }

  void setNotifyReminders(bool value) {
    notifyReminders = value;
    notifyListeners();
  }

  void setLanguage(String value) {
    language = value;
    notifyListeners();
  }

  void setShowPhoneOnlyAfterAccept(bool value) {
    showPhoneOnlyAfterAccept = value;
    notifyListeners();
  }

  void setWomenOnlyFilter(bool value) {
    womenOnlyFilter = value;
    notifyListeners();
  }

  /// Clears in-memory state on logout / delete account (restores defaults).
  void clearState() {
    if (SupabaseService.currentAuthUser != null) {
      SupabaseService.signOut().ignore();
    }
    notifyRideRequests = true;
    notifyMessages = true;
    notifyReminders = true;
    language = 'English';
    showPhoneOnlyAfterAccept = true;
    womenOnlyFilter = false;
    _resetToEmpty();
    notifyListeners();
  }
}
