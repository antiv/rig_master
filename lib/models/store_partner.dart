class StoreProductOffer {
  const StoreProductOffer({
    required this.url,
    this.priceText,
    this.inStock = true,
  });

  final String url;
  final String? priceText;
  final bool inStock;

  factory StoreProductOffer.fromJson(Map<String, dynamic> json) {
    return StoreProductOffer(
      url: (json['url'] as String? ?? '').trim(),
      priceText: (json['priceText'] as String?)?.trim(),
      inStock: json['inStock'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'url': url,
        if (priceText != null && priceText!.isNotEmpty) 'priceText': priceText,
        'inStock': inStock,
      };
}

class StorePartnerConfig {
  const StorePartnerConfig({
    required this.marketCode,
    required this.storeName,
    required this.searchUrlTemplate,
    this.tagline = '',
    this.couponCode = '',
    this.couponLabel = '',
    this.itemOverrides = const {},
    this.enabled = true,
    this.appendUtm = true,
  });

  final String marketCode;
  final String storeName;
  final String searchUrlTemplate;
  final String tagline;
  final String couponCode;
  final String couponLabel;
  final Map<String, StoreProductOffer> itemOverrides;
  final bool enabled;
  final bool appendUtm;

  bool get hasCoupon => couponCode.trim().isNotEmpty;

  factory StorePartnerConfig.fromJson(
    String marketCode,
    Map<String, dynamic> json,
  ) {
    final rawOverrides = json['itemOverrides'];
    final overrides = <String, StoreProductOffer>{};
    if (rawOverrides is Map) {
      for (final entry in rawOverrides.entries) {
        if (entry.value is Map<String, dynamic>) {
          final offer = StoreProductOffer.fromJson(
            entry.value as Map<String, dynamic>,
          );
          if (offer.url.isNotEmpty) {
            overrides[entry.key.toString()] = offer;
          }
        }
      }
    }
    return StorePartnerConfig(
      marketCode: marketCode.toUpperCase(),
      storeName: (json['storeName'] as String? ?? '').trim(),
      searchUrlTemplate: (json['searchUrlTemplate'] as String? ?? '').trim(),
      tagline: (json['tagline'] as String? ?? '').trim(),
      couponCode: (json['couponCode'] as String? ?? '').trim(),
      couponLabel: (json['couponLabel'] as String? ?? '').trim(),
      itemOverrides: overrides,
      enabled: json['enabled'] as bool? ?? true,
      appendUtm: json['appendUtm'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'storeName': storeName,
        'searchUrlTemplate': searchUrlTemplate,
        if (tagline.isNotEmpty) 'tagline': tagline,
        if (couponCode.isNotEmpty) 'couponCode': couponCode,
        if (couponLabel.isNotEmpty) 'couponLabel': couponLabel,
        if (itemOverrides.isNotEmpty)
          'itemOverrides': {
            for (final e in itemOverrides.entries) e.key: e.value.toJson(),
          },
        'enabled': enabled,
        if (!appendUtm) 'appendUtm': appendUtm,
      };
}

class ResolvedGearOffer {
  const ResolvedGearOffer({
    required this.partner,
    required this.url,
    this.priceText,
    this.inStock = true,
    this.isDirectProduct = false,
  });

  final StorePartnerConfig partner;
  final String url;
  final String? priceText;
  final bool inStock;
  final bool isDirectProduct;
}
