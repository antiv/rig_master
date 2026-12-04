import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Traženje ocene u store-u (App Store / Google Play).
///
/// Koristi se nativni dijalog (`SKStoreReviewController` na iOS-u, Play
/// In-App Review na Androidu) — korisnik ne izlazi iz aplikacije, a tekst
/// dijaloga lokalizuje sam sistem.
///
/// Ne dodaje nikakve permisije i ne šalje lične podatke.

/// Minimalan broj uspešno generisanih preseta pre traženja ocene.
const int minPresetsForReview = 3;

/// Koliko dana mora da prođe od prvog generisanog preseta (znak da se korisnik vratio).
const int minDaysForReview = 2;

const String _firstSeenKey = 'rig_master_review_first_seen';
const String _presetCountKey = 'rig_master_review_preset_count';
const String _askedKey = 'rig_master_review_asked';

/// Čista odluka bez Fluttera i plugina — lako za unit testiranje.
bool shouldAskForReview({
  required int presetCount,
  required DateTime? firstSeen,
  required bool alreadyAsked,
  required DateTime now,
}) {
  if (alreadyAsked) return false;
  if (firstSeen == null) return false;
  if (presetCount < minPresetsForReview) return false;
  return now.difference(firstSeen).inDays >= minDaysForReview;
}

/// Beleži uspešno generisan preset i startuje brojač dana pri prvom korišćenju.
Future<void> recordPresetGenerated({DateTime? now}) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final currentTime = now ?? DateTime.now();

    if (prefs.getString(_firstSeenKey) == null) {
      await prefs.setString(_firstSeenKey, currentTime.toIso8601String());
    }
    final count = prefs.getInt(_presetCountKey) ?? 0;
    await prefs.setInt(_presetCountKey, count + 1);
  } catch (e) {
    debugPrint('ReviewPrompt recordPresetGenerated greška: $e');
  }
}

/// Poziva se u pozitivnom trenutku (npr. nakon povratka sa ekrana preseta ili
/// čuvanja omiljenog tona), nikada usred podešavanja opreme.
Future<void> maybeAskForReview({DateTime? now}) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final firstSeenRaw = prefs.getString(_firstSeenKey);
    if (firstSeenRaw == null) return;

    final presetCount = prefs.getInt(_presetCountKey) ?? 0;
    final alreadyAsked = prefs.getBool(_askedKey) ?? false;

    if (!shouldAskForReview(
      presetCount: presetCount,
      firstSeen: DateTime.tryParse(firstSeenRaw),
      alreadyAsked: alreadyAsked,
      now: now ?? DateTime.now(),
    )) {
      return;
    }

    final reviewer = InAppReview.instance;
    if (!await reviewer.isAvailable()) return;

    // Pamtimo PRE poziva: Apple i Google imaju kvote i mogu tiho da ne prikažu
    // dijalog. Bolje propustiti jednu ocenu nego dosađivati korisniku u petlji.
    await prefs.setBool(_askedKey, true);
    await reviewer.requestReview();
  } catch (e) {
    // Plugin nedostupan (test, desktop, nepodržana platforma) — nikad ne obara ekran.
    debugPrint('ReviewPrompt maybeAskForReview preskočen: $e');
  }
}
