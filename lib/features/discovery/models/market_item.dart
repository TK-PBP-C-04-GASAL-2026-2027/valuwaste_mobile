import 'package:flutter/material.dart';
import 'province_mapper.dart';

class PriceTier {
  final int pricePerKg;
  final int supplyKg;
  final int sellerCount;

  const PriceTier({
    required this.pricePerKg,
    required this.supplyKg,
    required this.sellerCount,
  });
}

class MarketSupplierListing {
  final int id;
  final int categoryId;
  final String categoryName;
  final String title;
  final int pricePerKg;
  final int quantityKg;
  final String city;
  final String sellerName;
  final String description;
  final String updatedAt;
  final String sellerCapacity;
  final String sellerMemberSince;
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
    this.updatedAt = '27 Oct 2026',
    this.sellerCapacity = '8 listings, 421 kg in supply',
    this.sellerMemberSince = 'Oct 2026',
    this.bannerColor = const Color(0xFF9AC5B3),
  });

  int get lotValue => pricePerKg * quantityKg;
}

class MarketItem {
  final int id;
  final String name;
  final String description;
  final int totalStockKg;
  final int sellerCount;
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
    required this.startingPricePerKg,
    required this.avgPricePerKg,
    required this.tiers,
    required this.listings,
  });

  bool hasListingsInProvince(String province) {
    if (province == 'All Provinces') return true;
    return listings.any(
      (listing) => locationMatchesProvince(listing.city, province),
    );
  }
}