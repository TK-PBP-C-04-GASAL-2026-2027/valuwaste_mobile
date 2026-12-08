import 'package:flutter/material.dart';

import '../../auth/pages/profile_page.dart';
import 'province_mapper.dart';

const List<Color> _categoryBannerPalette = [
  Color(0xFF8BB7CE),
  Color(0xFFD6CA7E),
  Color(0xFFB58C5E),
  Color(0xFFD1CFC2),
  Color(0xFF9AC5B3),
  Color(0xFF96C7B5),
];

Color bannerColorForCategory(int categoryId) {
  final idx = categoryId.abs() % _categoryBannerPalette.length;
  return _categoryBannerPalette[idx];
}

int _asInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) {
    final parsed = double.tryParse(value);
    if (parsed != null) return parsed.round();
  }
  return fallback;
}

int? _asNullableInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return double.tryParse(value)?.round();
  return null;
}

class DiscoverySessionInfo {
  final bool authenticated;
  final DemoAccount? role;
  final int? userId;
  final String? username;
  final String? displayName;
  final bool isBlocked;

  const DiscoverySessionInfo({
    required this.authenticated,
    required this.role,
    this.userId,
    this.username,
    this.displayName,
    this.isBlocked = false,
  });

  factory DiscoverySessionInfo.fromJson(Map<String, dynamic> json) {
    final rawRole = (json['role'] as String?)?.toUpperCase();
    final role = switch (rawRole) {
      'BUYER' => DemoAccount.buyer,
      'SELLER' => DemoAccount.seller,
      'ADMIN' => DemoAccount.admin,
      _ => null,
    };
    return DiscoverySessionInfo(
      authenticated: json['authenticated'] == true && role != null,
      role: role,
      userId: _asNullableInt(json['user_id']),
      username: json['username'] as String?,
      displayName: json['display_name'] as String?,
      isBlocked: json['is_blocked'] == true,
    );
  }
}

class PriceTier {
  final int pricePerKg;
  final int supplyKg;
  final int sellerCount;

  const PriceTier({
    required this.pricePerKg,
    required this.supplyKg,
    required this.sellerCount,
  });

  factory PriceTier.fromJson(Map<String, dynamic> json) {
    return PriceTier(
      pricePerKg: _asInt(json['price_per_kg'] ?? json['price']),
      supplyKg: _asInt(json['available_kg'] ?? json['supply_kg']),
      sellerCount: _asInt(json['seller_count']),
    );
  }
}

class MarketSupplierListing {
  final int id;
  final int categoryId;
  final String categoryName;
  final String title;
  final int pricePerKg;
  final int quantityKg;
  final String city;
  final int? sellerId;
  final String sellerName;
  final String? sellerLocation;
  final bool sellerVerified;
  final String description;
  final String updatedAt;
  final String sellerCapacity;
  final String sellerMemberSince;
  final String? imageUrl;
  final String status;
  final bool available;
  final bool isOwner;
  final bool isBookmarked;
  final bool isNewSeller;
  final Color bannerColor;

  const MarketSupplierListing({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.title,
    required this.pricePerKg,
    required this.quantityKg,
    required this.city,
    required this.sellerName,
    required this.description,
    this.sellerId,
    this.sellerLocation,
    this.sellerVerified = false,
    this.updatedAt = '',
    this.sellerCapacity = '',
    this.sellerMemberSince = '',
    this.imageUrl,
    this.status = 'available',
    this.available = true,
    this.isOwner = false,
    this.isBookmarked = false,
    this.isNewSeller = false,
    this.bannerColor = const Color(0xFF9AC5B3),
  });

  int get lotValue => pricePerKg * quantityKg;

  factory MarketSupplierListing.fromJson(Map<String, dynamic> json) {
    final seller = json['seller'] is Map<String, dynamic>
        ? json['seller'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final catId = _asInt(json['category_id']);
    final activeCount = _asInt(seller['active_listings_count']);
    final activeKg = _asInt(seller['active_capacity_kg']);
    final capacityText = activeCount > 0 || activeKg > 0
        ? '$activeCount listing${activeCount == 1 ? '' : 's'}, $activeKg kg in supply'
        : 'Active supplier';
    final location = (json['location'] as String?) ?? '';

    return MarketSupplierListing(
      id: _asInt(json['id']),
      categoryId: catId,
      categoryName: (json['category_name'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      pricePerKg: _asInt(json['price_per_kg']),
      quantityKg: _asInt(json['quantity_kg']),
      city: location,
      sellerId: _asNullableInt(seller['id']),
      sellerName: (seller['name'] as String?) ?? 'Supplier',
      sellerLocation: (seller['location'] as String?) ?? location,
      sellerVerified: seller['verified'] == true,
      description: (json['description'] as String?) ?? '',
      updatedAt: (json['updated_at_display'] as String?) ?? '',
      sellerCapacity: capacityText,
      sellerMemberSince: (seller['member_since'] as String?) ?? '',
      imageUrl: json['image_url'] as String?,
      status: (json['status'] as String?) ?? 'available',
      available: json['available'] != false,
      isOwner: json['is_owner'] == true,
      isBookmarked: json['is_bookmarked'] == true,
      isNewSeller: json['is_new_seller'] == true,
      bannerColor: bannerColorForCategory(catId),
    );
  }
}

class MarketItem {
  final int id;
  final String name;
  final String description;
  final int totalStockKg;
  final int sellerCount;
  final int listingCount;
  final int startingPricePerKg;
  final int avgPricePerKg;
  final List<PriceTier> tiers;
  final List<MarketSupplierListing> listings;

  const MarketItem({
    required this.id,
    required this.name,
    required this.description,
    required this.totalStockKg,
    required this.sellerCount,
    this.listingCount = 0,
    required this.startingPricePerKg,
    required this.avgPricePerKg,
    required this.tiers,
    required this.listings,
  });

  factory MarketItem.fromSummaryJson(Map<String, dynamic> json) {
    final lowest = _asInt(json['lowest_price']);
    final avg = _asInt(json['average_price'], fallback: lowest);
    return MarketItem(
      id: _asInt(json['id']),
      name: (json['name'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      totalStockKg: _asInt(json['available_kg']),
      sellerCount: _asInt(json['seller_count']),
      listingCount: _asInt(json['listing_count']),
      startingPricePerKg: lowest,
      avgPricePerKg: avg,
      tiers: const [],
      listings: const [],
    );
  }

  factory MarketItem.fromDetailJson(Map<String, dynamic> json) {
    final stats = json['stats'] is Map<String, dynamic>
        ? json['stats'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final lowest = _asInt(stats['lowest_price']);
    final avg = _asInt(stats['average_price'], fallback: lowest);
    final rawTiers = json['tiers'] is List ? json['tiers'] as List : const [];
    final rawListings =
        json['listings'] is List ? json['listings'] as List : const [];

    return MarketItem(
      id: _asInt(json['id']),
      name: (json['name'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      totalStockKg: _asInt(stats['available_kg']),
      sellerCount: _asInt(stats['seller_count']),
      listingCount: _asInt(json['listing_total'], fallback: rawListings.length),
      startingPricePerKg: lowest,
      avgPricePerKg: avg,
      tiers: rawTiers
          .whereType<Map<String, dynamic>>()
          .map(PriceTier.fromJson)
          .toList(),
      listings: rawListings
          .whereType<Map<String, dynamic>>()
          .map(MarketSupplierListing.fromJson)
          .toList(),
    );
  }

  bool hasListingsInProvince(String province) {
    if (province == 'All Provinces') return true;
    return listings.any(
      (listing) => locationMatchesProvince(listing.city, province),
    );
  }
}

class MarketDetailData {
  final MarketItem market;
  final List<MarketItem> otherMarkets;
  final int listingTotal;
  final int totalAllCount;
  final String location;

  const MarketDetailData({
    required this.market,
    required this.otherMarkets,
    required this.listingTotal,
    required this.totalAllCount,
    required this.location,
  });

  factory MarketDetailData.fromJson(Map<String, dynamic> json) {
    final rawOthers = json['other_markets'] is List
        ? json['other_markets'] as List
        : const [];
    return MarketDetailData(
      market: MarketItem.fromDetailJson(json),
      otherMarkets: rawOthers
          .whereType<Map<String, dynamic>>()
          .map(MarketItem.fromSummaryJson)
          .toList(),
      listingTotal: _asInt(json['listing_total']),
      totalAllCount: _asInt(json['total_all_count']),
      location: (json['location'] as String?) ?? '',
    );
  }
}

class ListingDetailData {
  final MarketSupplierListing listing;
  final bool isOwner;
  final bool available;
  final int stockValue;
  final bool isBookmarked;
  final List<MarketSupplierListing> moreFromSeller;
  final List<MarketSupplierListing> similarListings;
  final MarketItem? market;

  const ListingDetailData({
    required this.listing,
    required this.isOwner,
    required this.available,
    required this.stockValue,
    required this.isBookmarked,
    required this.moreFromSeller,
    required this.similarListings,
    this.market,
  });

  factory ListingDetailData.fromJson(Map<String, dynamic> json) {
    final rawListing = json['listing'] is Map<String, dynamic>
        ? json['listing'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final rawMore = json['more_from_seller'] is List
        ? json['more_from_seller'] as List
        : const [];
    final rawSimilar = json['similar_listings'] is List
        ? json['similar_listings'] as List
        : const [];
    final rawMarket = json['market'] is Map<String, dynamic>
        ? json['market'] as Map<String, dynamic>
        : null;

    return ListingDetailData(
      listing: MarketSupplierListing.fromJson(rawListing),
      isOwner: json['is_owner'] == true,
      available: json['available'] != false,
      stockValue: _asInt(json['stock_value']),
      isBookmarked: json['is_bookmarked'] == true,
      moreFromSeller: rawMore
          .whereType<Map<String, dynamic>>()
          .map(MarketSupplierListing.fromJson)
          .toList(),
      similarListings: rawSimilar
          .whereType<Map<String, dynamic>>()
          .map(MarketSupplierListing.fromJson)
          .toList(),
      market: rawMarket == null ? null : MarketItem.fromSummaryJson(rawMarket),
    );
  }
}

class SellerProfileData {
  final int id;
  final String name;
  final String location;
  final String? photoUrl;
  final bool verified;
  final String memberSince;
  final int listingCount;
  final int totalStockKg;
  final List<MarketSupplierListing> listings;

  const SellerProfileData({
    required this.id,
    required this.name,
    required this.location,
    this.photoUrl,
    required this.verified,
    required this.memberSince,
    required this.listingCount,
    required this.totalStockKg,
    required this.listings,
  });

  factory SellerProfileData.fromJson(Map<String, dynamic> json) {
    final rawListings =
        json['listings'] is List ? json['listings'] as List : const [];
    return SellerProfileData(
      id: _asInt(json['id']),
      name: (json['name'] as String?) ?? 'Supplier',
      location: (json['location'] as String?) ?? 'Indonesia',
      photoUrl: json['photo_url'] as String?,
      verified: json['verified'] == true,
      memberSince: (json['member_since'] as String?) ?? '',
      listingCount: _asInt(json['listing_count'], fallback: rawListings.length),
      totalStockKg: _asInt(json['total_stock_kg']),
      listings: rawListings
          .whereType<Map<String, dynamic>>()
          .map(MarketSupplierListing.fromJson)
          .toList(),
    );
  }
}
