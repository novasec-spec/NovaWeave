import 'package:flutter/foundation.dart';

import '../../core/storage/local_store.dart';

const List<String> userRoles = [
  'Farmer',
  'Researcher',
  'Agricultural expert',
  'Student',
  'Food processor',
  'Agribusiness',
  'Innovator',
];

class ProfileStore extends ChangeNotifier {
  ProfileStore(this._local);

  static const _key = 'profile.v1';
  final LocalStore _local;

  String name = '';
  String role = userRoles.first;
  String region = '';

  bool get hasProfile => name.trim().isNotEmpty;

  String get displayName => hasProfile ? name.trim() : 'Friend';

  Future<void> load() async {
    final raw = _local.readJson(_key);
    if (raw is Map) {
      name = raw['name'] as String? ?? '';
      role = raw['role'] as String? ?? userRoles.first;
      region = raw['region'] as String? ?? '';
      if (!userRoles.contains(role)) role = userRoles.first;
    }
    notifyListeners();
  }

  Future<void> save({
    required String name,
    required String role,
    required String region,
  }) async {
    this.name = name.trim();
    this.role = userRoles.contains(role) ? role : userRoles.first;
    this.region = region.trim();
    await _local.writeJson(_key, {
      'name': this.name,
      'role': this.role,
      'region': this.region,
    });
    notifyListeners();
  }

  /// Removes all NovaWeave data stored on this device.
  Future<void> resetAll() async {
    for (final key in const [
      _key,
      'community.posts.v1',
      'marketplace.listings.v1',
      'learn.completed.v1',
    ]) {
      await _local.remove(key);
    }
    name = '';
    role = userRoles.first;
    region = '';
    notifyListeners();
  }
}
