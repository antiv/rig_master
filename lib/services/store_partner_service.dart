import 'dart:convert';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/gear_catalog.dart';
import '../models/gear_item.dart';
import '../models/rig_preset.dart';
import '../models/store_partner.dart';
import 'i18n_service.dart';

/// Upravlja regionalnim muzičkim prodavnicama (affiliate & B2B katalozi po tržištu).
///
/// - Podržava daljinsku JSON konfiguraciju (`PARTNER_CONFIG_URL`), keširanu lokalno 12h.
/// - Ima ugrađene podrazumevane partnere za EU (Thomann), US (Sweetwater) i RS.
/// - Radi 100% bezbedno i u offline režimu (nikada ne blokira UI).
class StorePartnerService {
  StorePartnerService._();
  static final StorePartnerService instance = StorePartnerService._();

  static const String remoteConfigUrl = String.fromEnvironment(
    'PARTNER_CONFIG_URL',
    defaultValue: 'https://antonijevic.rs/rigmaster/partners.json',
  );

  static const _cacheJsonKey = 'rig_master_partners_cache_v1';
  static const _cacheTsKey = 'rig_master_partners_cache_ts_v1';
  static const _marketOverrideKey = 'rig_master_partner_market_override_v1';
  static const _cacheTtlMs = 12 * 60 * 60 * 1000; // 12h

  static const Set<String> _euCountries = {
    'DE', 'AT', 'CH', 'FR', 'ES', 'IT', 'NL', 'BE', 'LU', 'PL', 'CZ', 'SK',
    'HU', 'HR', 'SI', 'BA', 'ME', 'MK', 'RO', 'BG', 'GR', 'PT', 'SE', 'NO',
    'DK', 'FI', 'IE', 'GB', 'UK',
  };

  static const Set<String> _usCountries = {'US', 'PR'};

  /// Podrazumevani partneri (svi su isključeni dok se ne uključe u daljinskom `partners.json`
  /// sa pravim affiliate / B2B podacima za svako tržište pojedinačno).
  static final Map<String, StorePartnerConfig> defaultPartners = {
    'EU': const StorePartnerConfig(
      marketCode: 'EU',
      storeName: 'Thomann',
      tagline: 'Europe’s largest music store',
      searchUrlTemplate:
          'https://www.thomann.de/intl/search_dir.html?sw={query}',
      enabled: false,
    ),
    'US': const StorePartnerConfig(
      marketCode: 'US',
      storeName: 'Sweetwater',
      tagline: 'US pro guitar & gear store',
      searchUrlTemplate: 'https://www.sweetwater.com/store/search?s={query}',
      enabled: false,
    ),
    'RS': const StorePartnerConfig(
      marketCode: 'RS',
      storeName: 'Partner Shop RS',
      tagline: 'Lokalna muzička prodavnica (Srbija)',
      searchUrlTemplate: 'https://example-music-shop.rs/pretraga?q={query}',
      enabled: false,
    ),
    'GLOBAL': const StorePartnerConfig(
      marketCode: 'GLOBAL',
      storeName: 'Reverb',
      tagline: 'Worldwide new & used guitar gear marketplace',
      searchUrlTemplate: 'https://reverb.com/marketplace?query={query}',
      enabled: false,
    ),
  };

  final ValueNotifier<String?> marketOverride = ValueNotifier<String?>(null);
  Map<String, StorePartnerConfig> _partners = Map.of(defaultPartners);
  bool _initialized = false;

  Map<String, StorePartnerConfig> get partners => Map.unmodifiable(_partners);

  /// Lista kodova tržišta koja trenutno imaju uključenu prodavnicu (`enabled == true`).
  List<String> get enabledMarketCodes => _partners.entries
      .where((e) => e.value.enabled)
      .map((e) => e.key)
      .toList();

  bool get hasAnyEnabledPartner => _partners.values.any((p) => p.enabled);

  Future<void> init({bool fetchRemote = true}) async {
    if (_initialized) return;
    _initialized = true;
    final prefs = await SharedPreferences.getInstance();

    final savedOverride = prefs.getString(_marketOverrideKey)?.trim().toUpperCase();
    if (savedOverride != null &&
        savedOverride.isNotEmpty &&
        savedOverride != 'AUTO') {
      marketOverride.value = savedOverride;
    }

    final cachedRaw = prefs.getString(_cacheJsonKey);
    if (cachedRaw != null && cachedRaw.isNotEmpty) {
      _applyRawJson(cachedRaw);
    }

    if (fetchRemote && remoteConfigUrl.isNotEmpty) {
      final lastTs = prefs.getInt(_cacheTsKey) ?? 0;
      final now = DateTime.now().millisecondsSinceEpoch;
      if (now - lastTs >= _cacheTtlMs) {
        // Non-blocking background refresh
        refreshRemoteConfig();
      }
    }
  }

  Future<bool> refreshRemoteConfig() async {
    if (remoteConfigUrl.isEmpty) return false;
    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 4),
          receiveTimeout: const Duration(seconds: 4),
        ),
      );
      final resp = await dio.get<dynamic>(remoteConfigUrl);
      if (resp.statusCode == 200 && resp.data != null) {
        final raw = resp.data is String
            ? resp.data as String
            : jsonEncode(resp.data);
        if (_applyRawJson(raw)) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_cacheJsonKey, raw);
          await prefs.setInt(
            _cacheTsKey,
            DateTime.now().millisecondsSinceEpoch,
          );
          return true;
        }
      }
    } catch (_) {
      // Offline or unreachable — keep cached/default partners silently
    }
    return false;
  }

  Future<void> setMarketOverride(String? code) async {
    final normalized = code?.trim().toUpperCase();
    final prefs = await SharedPreferences.getInstance();
    if (normalized == null || normalized.isEmpty || normalized == 'AUTO') {
      marketOverride.value = null;
      await prefs.remove(_marketOverrideKey);
    } else {
      marketOverride.value = normalized;
      await prefs.setString(_marketOverrideKey, normalized);
    }
  }

  @visibleForTesting
  bool applyPartnerConfigJson(String raw) => _applyRawJson(raw);

  @visibleForTesting
  void resetForTesting() {
    _partners = Map.of(defaultPartners);
    marketOverride.value = null;
    _initialized = false;
  }

  bool _applyRawJson(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return false;
      final rawMarkets = decoded['markets'];
      if (rawMarkets is! Map) return false;

      final merged = Map<String, StorePartnerConfig>.of(defaultPartners);
      for (final entry in rawMarkets.entries) {
        if (entry.value is Map<String, dynamic>) {
          final key = entry.key.toString().trim().toUpperCase();
          final cfg = StorePartnerConfig.fromJson(
            key,
            entry.value as Map<String, dynamic>,
          );
          if (!cfg.enabled) {
            // Dozvoli isključivanje tržišta čak i minimalnim zapisom {"enabled": false}
            final existing = merged[key];
            merged[key] = StorePartnerConfig(
              marketCode: key,
              storeName: cfg.storeName.isNotEmpty
                  ? cfg.storeName
                  : (existing?.storeName ?? ''),
              searchUrlTemplate: cfg.searchUrlTemplate.isNotEmpty
                  ? cfg.searchUrlTemplate
                  : (existing?.searchUrlTemplate ?? ''),
              tagline: cfg.tagline,
              couponCode: cfg.couponCode,
              couponLabel: cfg.couponLabel,
              itemOverrides: cfg.itemOverrides,
              enabled: false,
              appendUtm: cfg.appendUtm,
            );
          } else if (cfg.storeName.isNotEmpty &&
              cfg.searchUrlTemplate.isNotEmpty) {
            merged[key] = cfg;
          }
        }
      }
      _partners = merged;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Određuje aktivno tržište (`RS`, `EU`, `US`, ...) na osnovu override-a,
  /// zemlje uređaja i jezika aplikacije.
  String resolveMarketCode({
    AppLanguage? language,
    String? deviceCountryCode,
  }) {
    final override = marketOverride.value;
    if (override != null && override.isNotEmpty && _partners.containsKey(override)) {
      return override;
    }

    final country = (deviceCountryCode ??
            ui.PlatformDispatcher.instance.locale.countryCode ??
            '')
        .trim()
        .toUpperCase();

    if (country.isNotEmpty && _partners.containsKey(country)) {
      return country;
    }
    if (country == 'RS') return 'RS';
    if (_usCountries.contains(country)) return 'US';
    if (_euCountries.contains(country)) return 'EU';
    if (country.isNotEmpty) return 'GLOBAL';

    final lang = language ?? I18nService.instance.language;
    switch (lang) {
      case AppLanguage.sr:
        return 'RS';
      case AppLanguage.de:
      case AppLanguage.fr:
      case AppLanguage.es:
        return 'EU';
      case AppLanguage.en:
        return 'GLOBAL';
    }
  }

  /// Vraća aktivnu prodavnicu isključivo ako je za korisnikovu zonu prodavnica
  /// eksplicitno uključena (`enabled: true`). Ako nije — vraća `null` i linkovi
  /// se nigde ne prikazuju.
  StorePartnerConfig? activePartner({
    AppLanguage? language,
    String? deviceCountryCode,
  }) {
    final code = resolveMarketCode(
      language: language,
      deviceCountryCode: deviceCountryCode,
    );
    final exact = _partners[code];
    if (exact != null) {
      return exact.enabled ? exact : null;
    }
    final global = _partners['GLOBAL'];
    if (global != null && global.enabled) {
      return global;
    }
    return null;
  }

  /// Čisti naziv modela od zagrada i alternativnih kosih crta radi boljih rezultata pretrage.
  static String buildSearchQuery(GearItem item) {
    var cleanName = item.name
        .replaceAll(RegExp(r'\([^)]*\)'), ' ')
        .split('/')
        .first
        .trim();
    var cleanBrand = item.brand.split('/').first.trim();
    if (cleanBrand.toLowerCase() == 'custom' ||
        cleanBrand.toLowerCase().contains('no-name')) {
      cleanBrand = '';
    }
    final combined = cleanBrand.isEmpty ? cleanName : '$cleanBrand $cleanName';
    return combined.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Gradi finalni URL (direktan proizvod iz XML feeda ili pretraga u prodavnici)
  /// sa automatskim UTM parametrima radi transparentnog praćenja klikova.
  ResolvedGearOffer? resolveOfferForGear(
    GearItem item, {
    required String placement,
    AppLanguage? language,
    String? deviceCountryCode,
  }) {
    final partner = activePartner(
      language: language,
      deviceCountryCode: deviceCountryCode,
    );
    if (partner == null) return null;

    final override = partner.itemOverrides[item.id];
    final String baseUrl;
    final bool isDirect;
    if (override != null && override.url.isNotEmpty) {
      baseUrl = override.url;
      isDirect = true;
    } else {
      final query = Uri.encodeQueryComponent(buildSearchQuery(item));
      final encodedQuery = Uri.encodeQueryComponent(query);
      baseUrl = partner.searchUrlTemplate
          .replaceAll('{encodedQuery}', encodedQuery)
          .replaceAll('{query}', query);
      isDirect = false;
    }

    final finalUrl = partner.appendUtm
        ? _appendUtmParams(baseUrl, placement: placement)
        : baseUrl;
    return ResolvedGearOffer(
      partner: partner,
      url: finalUrl,
      priceText: override?.priceText,
      inStock: override?.inStock ?? true,
      isDirectProduct: isDirect,
    );
  }

  static String _appendUtmParams(String url, {required String placement}) {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return url;
    final params = Map<String, String>.from(uri.queryParameters);
    params.putIfAbsent('utm_source', () => 'rigmaster');
    params.putIfAbsent('utm_medium', () => 'app');
    params.putIfAbsent('utm_campaign', () => placement);
    return uri.replace(queryParameters: params).toString();
  }

  /// Predlaže do 2 relevantna uređaja iz kataloga (pedale, gitare ili pojačala/modelere)
  /// koje korisnik NEMA u svojoj garaži, a koji prirodno dopunjuju dati preset.
  List<GearItem> recommendUpgradeGear({
    required SongRigPreset preset,
    required List<GearItem> userGear,
  }) {
    final ownedIds = userGear.map((g) => g.id).toSet();

    final ownedGuitarsText = userGear
        .where((g) => g.category == GearCategory.guitar)
        .map((g) => '${g.name} ${g.subType}'.toLowerCase())
        .join(' ');
    final ownedAmps =
        userGear.where((g) => g.category == GearCategory.amp).toList();
    final ownedAmpsText = ownedAmps
        .map((g) => '${g.brand} ${g.name} ${g.subType}'.toLowerCase())
        .join(' ');
    final ownedPedalsText = userGear
        .where((g) => g.category == GearCategory.pedal)
        .map((g) => '${g.name} ${g.subType}'.toLowerCase())
        .join(' ');

    final hasSingleCoil = ownedGuitarsText.contains('single') ||
        ownedGuitarsText.contains('strat') ||
        ownedGuitarsText.contains('tele') ||
        ownedGuitarsText.contains('p90') ||
        ownedGuitarsText.contains('coil-split');
    final hasHumbucker = ownedGuitarsText.contains('humbucker') ||
        ownedGuitarsText.contains('hh') ||
        ownedGuitarsText.contains('hss') ||
        ownedGuitarsText.contains('les paul') ||
        ownedGuitarsText.contains('sg');

    final hasOnlyBasicAmp = ownedAmps.isEmpty ||
        (ownedAmps.length == 1 &&
            (ownedAmpsText.contains('frontman') ||
                ownedAmpsText.contains('mg15') ||
                ownedAmpsText.contains('rage') ||
                ownedAmpsText.contains('debut') ||
                ownedAmpsText.contains('sqoe') ||
                ownedAmpsText.contains('practice')));

    final hasDrive = ownedPedalsText.contains('overdrive') ||
        ownedPedalsText.contains('screamer') ||
        ownedPedalsText.contains('distortion') ||
        ownedPedalsText.contains('fuzz') ||
        ownedPedalsText.contains('multi-fx');
    final hasDelay = ownedPedalsText.contains('delay') ||
        ownedPedalsText.contains('echo') ||
        ownedPedalsText.contains('multi-fx');
    final hasReverb = ownedPedalsText.contains('reverb') ||
        ownedPedalsText.contains('multi-fx');

    final vibe =
        '${preset.genreOrVibe} ${preset.songTitle} ${preset.artist}'.toLowerCase();
    final isHeavy = vibe.contains('metal') ||
        vibe.contains('grunge') ||
        vibe.contains('hard rock') ||
        vibe.contains('punk') ||
        vibe.contains('metallica') ||
        vibe.contains('ac/dc') ||
        vibe.contains('guns');
    final wantsSingleCoil = vibe.contains('pink floyd') ||
        vibe.contains('gilmour') ||
        vibe.contains('hendrix') ||
        vibe.contains('dire straits') ||
        vibe.contains('john mayer') ||
        vibe.contains('srv') ||
        vibe.contains('blues') ||
        vibe.contains('funk') ||
        vibe.contains('clean');

    final candidateIds = <String>[];

    // 1. Ključna nedostajuća pedala (brz i pristupačan upgrade)
    if (!hasDrive) {
      candidateIds.add(isHeavy ? 'pdl_boss_ds1' : 'pdl_ibanez_ts9');
    } else if (!hasDelay) {
      candidateIds.add('pdl_boss_dd8');
    }

    // 2. Gitara ako žanr traži drugačiji tip magneta od onoga što korisnik ima
    if (isHeavy && !hasHumbucker) {
      candidateIds.add('gtr_gibson_les_paul');
    } else if (wantsSingleCoil && !hasSingleCoil) {
      candidateIds.add('gtr_fender_strat_sss');
    }

    // 3. Pojačalo / digitalni modeler za korisnike sa bazičnim sobnim pojačalom
    if (hasOnlyBasicAmp) {
      candidateIds.add(
        ownedIds.contains('amp_boss_katana')
            ? 'amp_positive_grid_spark_2'
            : 'amp_boss_katana',
      );
    }

    // 4. Dopuna do 2 preporuke (Delay, Reverb ili popularan modeler)
    if (!hasDelay) candidateIds.add('pdl_boss_dd8');
    if (!hasReverb) candidateIds.add('pdl_boss_rv6');
    candidateIds.addAll([
      'amp_positive_grid_spark_2',
      'amp_boss_katana',
      'amp_line6_hx_stomp',
    ]);

    final result = <GearItem>[];
    final added = <String>{};
    for (final id in candidateIds) {
      if (ownedIds.contains(id) || added.contains(id)) continue;
      final match = kBuiltInGearCatalog.where((g) => g.id == id);
      if (match.isNotEmpty) {
        result.add(match.first);
        added.add(id);
      }
      if (result.length >= 2) break;
    }
    return result;
  }
}
