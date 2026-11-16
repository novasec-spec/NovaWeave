import 'package:flutter/foundation.dart';

import '../../core/storage/local_store.dart';

enum ListingType { selling, buying }

class Listing {
  const Listing({
    required this.id,
    required this.type,
    required this.crop,
    required this.quantityKg,
    required this.pricePerKg,
    required this.location,
    required this.postedBy,
    required this.postedAt,
    this.isSample = false,
  });

  final String id;
  final ListingType type;
  final String crop;
  final double quantityKg;
  final double pricePerKg;
  final String location;
  final String postedBy;
  final DateTime postedAt;
  final bool isSample;

  double get totalValue => quantityKg * pricePerKg;

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'crop': crop,
    'quantityKg': quantityKg,
    'pricePerKg': pricePerKg,
    'location': location,
    'postedBy': postedBy,
    'postedAt': postedAt.toIso8601String(),
    'isSample': isSample,
  };

  factory Listing.fromJson(Map<String, dynamic> j) => Listing(
    id: j['id'] as String,
    type: ListingType.values.byName(j['type'] as String),
    crop: j['crop'] as String,
    quantityKg: (j['quantityKg'] as num).toDouble(),
    pricePerKg: (j['pricePerKg'] as num).toDouble(),
    location: j['location'] as String,
    postedBy: j['postedBy'] as String,
    postedAt: DateTime.parse(j['postedAt'] as String),
    isSample: j['isSample'] as bool? ?? false,
  );
}

/// Marketplace listings and simple price intelligence.
class MarketplaceStore extends ChangeNotifier {
  MarketplaceStore(this._local);

  static const _key = 'marketplace.listings.v1';
  final LocalStore _local;
  final List<Listing> _listings = [];

  List<Listing> get listings => List.unmodifiable(_listings);

  /// Average price per kg for each crop across all listings.
  Map<String, double> get averagePriceByCrop {
    final sums = <String, double>{};
    final counts = <String, int>{};
    for (final l in _listings) {
      sums[l.crop] = (sums[l.crop] ?? 0) + l.pricePerKg;
      counts[l.crop] = (counts[l.crop] ?? 0) + 1;
    }
    return {for (final crop in sums.keys) crop: sums[crop]! / counts[crop]!};
  }

  List<Listing> filtered(ListingType? type) =>
      type == null ? listings : _listings.where((l) => l.type == type).toList();

  Future<void> load() async {
    final raw = _local.readJson(_key);
    _listings.clear();
    if (raw is List) {
      for (final item in raw) {
        try {
          _listings.add(
            Listing.fromJson((item as Map).cast<String, dynamic>()),
          );
        } catch (_) {
          // Skip corrupt entries.
        }
      }
    }
    if (_listings.isEmpty) {
      _listings.addAll(_seedListings());
      await _save();
    }
    notifyListeners();
  }

  Future<void> addListing({
    required ListingType type,
    required String crop,
    required double quantityKg,
    required double pricePerKg,
    required String location,
    required String postedBy,
  }) async {
    _listings.insert(
      0,
      Listing(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        type: type,
        crop: crop,
        quantityKg: quantityKg,
        pricePerKg: pricePerKg,
        location: location.trim(),
        postedBy: postedBy,
        postedAt: DateTime.now(),
      ),
    );
    await _save();
    notifyListeners();
  }

  Future<void> removeListing(String id) async {
    _listings.removeWhere((l) => l.id == id);
    await _save();
    notifyListeners();
  }

  Future<void> _save() =>
      _local.writeJson(_key, _listings.map((l) => l.toJson()).toList());

  static List<Listing> _seedListings() {
    final now = DateTime.now();
    Listing sample(
      String id,
      ListingType type,
      String crop,
      double kg,
      double price,
      String place,
    ) => Listing(
      id: 'sample-$id',
      type: type,
      crop: crop,
      quantityKg: kg,
      pricePerKg: price,
      location: place,
      postedBy: 'Sample listing',
      postedAt: now.subtract(Duration(hours: int.parse(id) * 5)),
      isSample: true,
    );
    return [
      sample('1', ListingType.selling, 'Tomato', 500, 0.60, 'Riverside co-op'),
      sample('2', ListingType.selling, 'Maize', 2000, 0.22, 'North district'),
      sample('3', ListingType.buying, 'Cassava', 800, 0.18, 'Market town'),
      sample('4', ListingType.selling, 'Mango', 300, 0.85, 'Valley farms'),
      sample('5', ListingType.buying, 'Groundnut', 400, 0.90, 'Processing hub'),
      sample('6', ListingType.selling, 'Potato', 1000, 0.35, 'Highlands'),
    ];
  }
}
