import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage {
  sr,
  en,
  de,
  fr,
  es;

  String get code {
    switch (this) {
      case AppLanguage.sr:
        return 'sr';
      case AppLanguage.en:
        return 'en';
      case AppLanguage.de:
        return 'de';
      case AppLanguage.fr:
        return 'fr';
      case AppLanguage.es:
        return 'es';
    }
  }

  String get name {
    switch (this) {
      case AppLanguage.sr:
        return 'Srpski';
      case AppLanguage.en:
        return 'English';
      case AppLanguage.de:
        return 'Deutsch';
      case AppLanguage.fr:
        return 'Français';
      case AppLanguage.es:
        return 'Español';
    }
  }

  String get flag {
    switch (this) {
      case AppLanguage.sr:
        return '🇷🇸';
      case AppLanguage.en:
        return '🇬🇧';
      case AppLanguage.de:
        return '🇩🇪';
      case AppLanguage.fr:
        return '🇫🇷';
      case AppLanguage.es:
        return '🇪🇸';
    }
  }
}

class I18nService {
  I18nService._();
  static final I18nService instance = I18nService._();

  static const _prefKey = 'rig_master_app_language_v1';
  final ValueNotifier<AppLanguage> currentLanguage =
      ValueNotifier<AppLanguage>(AppLanguage.en);

  AppLanguage get language => currentLanguage.value;

  /// Određuje podrazumevani jezik aplikacije iz liste sistemskih lokaliteta uređaja.
  /// Ex-YU jezici (`sr`, `hr`, `bs`, `cnr`, `sh`) mapiraju se na srpski, podržani jezici
  /// (`en`, `de`, `fr`, `es`) direktno, a svi ostali na engleski (`AppLanguage.en`).
  static AppLanguage detectFromLocales(List<ui.Locale> locales) {
    for (final locale in locales) {
      final code = locale.languageCode.toLowerCase();
      switch (code) {
        case 'sr':
        case 'hr':
        case 'bs':
        case 'cnr':
        case 'sh':
          return AppLanguage.sr;
        case 'en':
          return AppLanguage.en;
        case 'de':
          return AppLanguage.de;
        case 'fr':
          return AppLanguage.fr;
        case 'es':
          return AppLanguage.es;
      }
    }
    return AppLanguage.en;
  }

  /// Vraća podrazumevani jezik na osnovu trenutnih sistemskih podešavanja uređaja.
  static AppLanguage detectDeviceLanguage({List<ui.Locale>? locales}) {
    final candidates = locales ??
        (ui.PlatformDispatcher.instance.locales.isNotEmpty
            ? ui.PlatformDispatcher.instance.locales
            : [ui.PlatformDispatcher.instance.locale]);
    return detectFromLocales(candidates);
  }

  Future<void> init({List<ui.Locale>? deviceLocales}) async {
    final prefs = await SharedPreferences.getInstance();
    final savedCode = prefs.getString(_prefKey);
    if (savedCode != null) {
      for (final l in AppLanguage.values) {
        if (l.code == savedCode) {
          currentLanguage.value = l;
          return;
        }
      }
    }
    currentLanguage.value = detectDeviceLanguage(locales: deviceLocales);
  }

  Future<void> setLanguage(AppLanguage lang) async {
    currentLanguage.value = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, lang.code);
  }

  // --- PREVODI (TRANSLATIONS) ---

  // Navigacija i Naslovi
  String get appTitle => 'RigMaster';
  String get appTagline {
    switch (language) {
      case AppLanguage.en:
        return 'AI & analog guitar tone for your gear';
      case AppLanguage.de:
        return 'KI- & analoger Gitarrenton für dein Equipment';
      case AppLanguage.fr:
        return 'Ton guitare IA & analogique adapté à votre matériel';
      case AppLanguage.es:
        return 'Tono de guitarra IA y analógico para tu equipo';
      case AppLanguage.sr:
        return 'AI & analogni gitarski ton za tvoju opremu';
    }
  }

  String get tabDialer {
    switch (language) {
      case AppLanguage.en:
        return 'Tone Dialer';
      case AppLanguage.de:
        return 'Ton-Finder';
      case AppLanguage.fr:
        return 'Générateur';
      case AppLanguage.es:
        return 'Generador';
      case AppLanguage.sr:
        return 'Predlog tona';
    }
  }

  String get tabSaved {
    switch (language) {
      case AppLanguage.en:
        return 'Saved Presets';
      case AppLanguage.de:
        return 'Gespeicherte Presets';
      case AppLanguage.fr:
        return 'Sauvegardés';
      case AppLanguage.es:
        return 'Guardados';
      case AppLanguage.sr:
        return 'Sačuvani tonovi';
    }
  }

  String get tabGear {
    switch (language) {
      case AppLanguage.en:
        return 'My Gear';
      case AppLanguage.de:
        return 'Mein Equipment';
      case AppLanguage.fr:
        return 'Mon matériel';
      case AppLanguage.es:
        return 'Mi equipo';
      case AppLanguage.sr:
        return 'Moja oprema';
    }
  }

  // Home Screen
  String get selectEnvironmentLabel {
    switch (language) {
      case AppLanguage.en:
        return 'WHERE ARE YOU PLAYING?';
      case AppLanguage.de:
        return 'WO SPIELST DU?';
      case AppLanguage.fr:
        return 'OÙ JOUEZ-VOUS ?';
      case AppLanguage.es:
        return '¿DÓNDE TOCAS?';
      case AppLanguage.sr:
        return 'GDE SVIRAŠ? (REŽIM GLASNOĆE I AKUSTIKE)';
    }
  }

  String get envBedroom {
    switch (language) {
      case AppLanguage.en:
        return 'Bedroom (Quiet)';
      case AppLanguage.de:
        return 'Zimmer (Leise)';
      case AppLanguage.fr:
        return 'Chambre (Silencieux)';
      case AppLanguage.es:
        return 'Habitación (Silencioso)';
      case AppLanguage.sr:
        return 'Soba (Tiho)';
    }
  }

  String get envStage {
    switch (language) {
      case AppLanguage.en:
        return 'Stage / Band (Loud)';
      case AppLanguage.de:
        return 'Bühne / Band (Laut)';
      case AppLanguage.fr:
        return 'Scène / Groupe (Fort)';
      case AppLanguage.es:
        return 'Escenario / Banda (Fuerte)';
      case AppLanguage.sr:
        return 'Bina / Bend (Glasno)';
    }
  }

  String get envHeadphones {
    switch (language) {
      case AppLanguage.en:
        return 'Headphones / Studio';
      case AppLanguage.de:
        return 'Kopfhörer / Studio';
      case AppLanguage.fr:
        return 'Casque / Studio';
      case AppLanguage.es:
        return 'Auriculares / Estudio';
      case AppLanguage.sr:
        return 'Slušalice / Studio';
    }
  }

  String get songInputPlaceholder {
    switch (language) {
      case AppLanguage.en:
        return 'Song or artist (e.g. Pink Floyd - Comfortably Numb)...';
      case AppLanguage.de:
        return 'Song oder Künstler (z.B. Pink Floyd - Comfortably Numb)...';
      case AppLanguage.fr:
        return 'Morceau ou artiste (ex. Pink Floyd - Comfortably Numb)...';
      case AppLanguage.es:
        return 'Canción o artista (ej. Pink Floyd - Comfortably Numb)...';
      case AppLanguage.sr:
        return 'Pesma ili izvođač (npr. Pink Floyd - Comfortably Numb)...';
    }
  }

  String get dialToneBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Dial Tone for My Gear';
      case AppLanguage.de:
        return 'Ton für mein Setup einstellen';
      case AppLanguage.fr:
        return 'Régler le son pour mon matériel';
      case AppLanguage.es:
        return 'Ajustar tono para mi equipo';
      case AppLanguage.sr:
        return 'Podesi ton za moju opremu';
    }
  }

  String get generatingBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Analyzing song & gear...';
      case AppLanguage.de:
        return 'Song & Equipment wird analysiert...';
      case AppLanguage.fr:
        return 'Analyse du son et du matériel...';
      case AppLanguage.es:
        return 'Analizando canción y equipo...';
      case AppLanguage.sr:
        return 'Analiziram pesmu i podešavam opremu...';
    }
  }

  String get quickSuggestionsTitle {
    switch (language) {
      case AppLanguage.en:
        return 'QUICK SONG SUGGESTIONS';
      case AppLanguage.de:
        return 'SCHNELLE SONG-VORSCHLÄGE';
      case AppLanguage.fr:
        return 'SUGGESTIONS RAPIDES';
      case AppLanguage.es:
        return 'SUGERENCIAS RÁPIDAS';
      case AppLanguage.sr:
        return 'BRZI PREDLOZI PESAMA';
    }
  }

  String activeGearSummary(int g, int a, int p) {
    switch (language) {
      case AppLanguage.en:
        return 'Active gear: $g guitars, $a amps, $p pedals';
      case AppLanguage.de:
        return 'Aktives Equipment: $g Gitarren, $a Verstärker, $p Pedale';
      case AppLanguage.fr:
        return 'Matériel actif : $g guitares, $a amplis, $p pédales';
      case AppLanguage.es:
        return 'Equipo activo: $g guitarras, $a amplificadores, $p pedales';
      case AppLanguage.sr:
        return 'Aktivna oprema: $g gitare, $a pojačala, $p pedala';
    }
  }

  String get noGearWarning {
    switch (language) {
      case AppLanguage.en:
        return 'You do not have any equipment added. Go to the "My Gear" tab to add your gear!';
      case AppLanguage.de:
        return 'Du hast noch kein Equipment hinzugefügt. Gehe zu "Mein Equipment", um deine Ausrüstung hinzuzufügen!';
      case AppLanguage.fr:
        return 'Vous n\'avez aucun matériel ajouté. Allez dans "Mon matériel" pour l\'ajouter !';
      case AppLanguage.es:
        return 'No tienes equipo añadido. ¡Ve a la pestaña "Mi equipo" para añadirlo!';
      case AppLanguage.sr:
        return 'Nemaš dodatu opremu. Idi na tab "Moja oprema" i izaberi gitare, pojačala i pedale koje poseduješ!';
    }
  }

  // Saved Presets Screen
  String get noSavedPresets {
    switch (language) {
      case AppLanguage.en:
        return 'No saved presets yet.\nGenerate a tone and tap "Save" in the top right corner!';
      case AppLanguage.de:
        return 'Noch keine Presets gespeichert.\nErstelle einen Ton und tippe oben rechts auf "Speichern"!';
      case AppLanguage.fr:
        return 'Aucun préréglage sauvegardé.\nGénérez un son et cliquez sur "Sauvegarder" en haut à droite !';
      case AppLanguage.es:
        return 'No hay ajustes guardados.\n¡Genera un tono y pulsa "Guardar" arriba a la derecha!';
      case AppLanguage.sr:
        return 'Nema sačuvanih tonova.\nGeneriši ton za pesmu i klikni "Sačuvaj" u gornjem desnom uglu!';
    }
  }

  String get searchSavedPresetsPlaceholder {
    switch (language) {
      case AppLanguage.en:
        return 'Search saved presets (song, artist, gear)...';
      case AppLanguage.de:
        return 'Gespeicherte Presets suchen (Song, Künstler, Equipment)...';
      case AppLanguage.fr:
        return 'Rechercher un preset (morceau, artiste, matériel)...';
      case AppLanguage.es:
        return 'Buscar ajustes guardados (canción, artista, equipo)...';
      case AppLanguage.sr:
        return 'Pretraži sačuvane tonove (pesma, izvođač, oprema)...';
    }
  }

  String get noMatchingSavedPresets {
    switch (language) {
      case AppLanguage.en:
        return 'No saved presets match your search.';
      case AppLanguage.de:
        return 'Keine gespeicherten Presets entsprechen deiner Suche.';
      case AppLanguage.fr:
        return 'Aucun préréglage ne correspond à votre recherche.';
      case AppLanguage.es:
        return 'Ningún ajuste guardado coincide con tu búsqueda.';
      case AppLanguage.sr:
        return 'Nijedan sačuvani ton ne odgovara pretrazi.';
    }
  }

  String get deletePresetTitle {
    switch (language) {
      case AppLanguage.en:
        return 'Delete saved preset?';
      case AppLanguage.de:
        return 'Gespeichertes Preset löschen?';
      case AppLanguage.fr:
        return 'Supprimer le préréglage ?';
      case AppLanguage.es:
        return '¿Eliminar ajuste guardado?';
      case AppLanguage.sr:
        return 'Obrisati sačuvani ton?';
    }
  }

  String deletePresetConfirm(String songTitle) {
    switch (language) {
      case AppLanguage.en:
        return 'Are you sure you want to remove "$songTitle" from your saved presets?';
      case AppLanguage.de:
        return 'Möchtest du "$songTitle" wirklich aus deinen gespeicherten Presets entfernen?';
      case AppLanguage.fr:
        return 'Voulez-vous vraiment supprimer « $songTitle » de vos préréglages sauvegardés ?';
      case AppLanguage.es:
        return '¿Seguro que quieres eliminar "$songTitle" de tus ajustes guardados?';
      case AppLanguage.sr:
        return 'Da li si siguran da želiš da obrišeš "$songTitle" iz sačuvanih tonova?';
    }
  }

  String get deleteBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Delete';
      case AppLanguage.de:
        return 'Löschen';
      case AppLanguage.fr:
        return 'Supprimer';
      case AppLanguage.es:
        return 'Eliminar';
      case AppLanguage.sr:
        return 'Obriši';
    }
  }

  String get presetSavedNotification {
    switch (language) {
      case AppLanguage.en:
        return 'Preset saved to your collection!';
      case AppLanguage.de:
        return 'Preset in deiner Sammlung gespeichert!';
      case AppLanguage.fr:
        return 'Préréglage enregistré dans votre collection !';
      case AppLanguage.es:
        return '¡Ajuste guardado en tu colección!';
      case AppLanguage.sr:
        return 'Ton je sačuvan u vašu kolekciju!';
    }
  }

  String get presetRemovedNotification {
    switch (language) {
      case AppLanguage.en:
        return 'Preset removed.';
      case AppLanguage.de:
        return 'Preset entfernt.';
      case AppLanguage.fr:
        return 'Préréglage supprimé.';
      case AppLanguage.es:
        return 'Ajuste eliminado.';
      case AppLanguage.sr:
        return 'Preset je uklonjen.';
    }
  }

  // Preset Detail Screen
  String get gearSetupTitle {
    switch (language) {
      case AppLanguage.en:
        return 'Gear Settings';
      case AppLanguage.de:
        return 'Equipment-Einstellungen';
      case AppLanguage.fr:
        return 'Réglages du matériel';
      case AppLanguage.es:
        return 'Ajustes de equipo';
      case AppLanguage.sr:
        return 'Podešavanje opreme';
    }
  }

  String get saveBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Save';
      case AppLanguage.de:
        return 'Speichern';
      case AppLanguage.fr:
        return 'Sauvegarder';
      case AppLanguage.es:
        return 'Guardar';
      case AppLanguage.sr:
        return 'Sačuvaj';
    }
  }

  String get savedBadge {
    switch (language) {
      case AppLanguage.en:
        return 'Saved ✓';
      case AppLanguage.de:
        return 'Gespeichert ✓';
      case AppLanguage.fr:
        return 'Sauvegardé ✓';
      case AppLanguage.es:
        return 'Guardado ✓';
      case AppLanguage.sr:
        return 'Sačuvano ✓';
    }
  }

  String get tuningLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Tuning';
      case AppLanguage.de:
        return 'Stimmung';
      case AppLanguage.fr:
        return 'Accordage';
      case AppLanguage.es:
        return 'Afinación';
      case AppLanguage.sr:
        return 'Štim';
    }
  }

  String get modeLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Mode';
      case AppLanguage.de:
        return 'Modus';
      case AppLanguage.fr:
        return 'Mode';
      case AppLanguage.es:
        return 'Modo';
      case AppLanguage.sr:
        return 'Režim';
    }
  }

  String get whyThisGearTitle {
    switch (language) {
      case AppLanguage.en:
        return 'WHY THIS GEAR COMBINATION';
      case AppLanguage.de:
        return 'WARUM DIESES EQUIPMENT';
      case AppLanguage.fr:
        return 'POURQUOI CE MATÉRIEL';
      case AppLanguage.es:
        return 'POR QUÉ ESTA COMBINACIÓN DE EQUIPO';
      case AppLanguage.sr:
        return 'ZAŠTO OVA KOMBINACIJA OPREME';
    }
  }

  String get gainStagingTitle {
    switch (language) {
      case AppLanguage.en:
        return 'GAIN-STAGING & ROOM ACOUSTICS';
      case AppLanguage.de:
        return 'GAIN-STAGING & RAUMAKUSTIK';
      case AppLanguage.fr:
        return 'GAIN-STAGING & ACOUSTIQUE';
      case AppLanguage.es:
        return 'GAIN-STAGING Y ACÚSTICA';
      case AppLanguage.sr:
        return 'GAIN-STAGING I AKUSTIKA PROSTORA';
    }
  }

  String get playingTipsTitle {
    switch (language) {
      case AppLanguage.en:
        return 'PLAYING TIPS & TECHNIQUE';
      case AppLanguage.de:
        return 'SPIELTIPPS & TECHNIK';
      case AppLanguage.fr:
        return 'CONSEILS DE JEU';
      case AppLanguage.es:
        return 'CONSEJOS DE INTERPRETACIÓN';
      case AppLanguage.sr:
        return 'SAVETI ZA SVIRANJE I TEHNIKU';
    }
  }

  String get signalChainTitle {
    switch (language) {
      case AppLanguage.en:
        return 'SIGNAL CHAIN';
      case AppLanguage.de:
        return 'SIGNALKETTE';
      case AppLanguage.fr:
        return 'CHAÎNE DE SIGNAL';
      case AppLanguage.es:
        return 'CADENA DE SEÑAL';
      case AppLanguage.sr:
        return 'REDOSLED POVEZIVANJA (SIGNAL CHAIN)';
    }
  }

  String get songSectionsTitle {
    switch (language) {
      case AppLanguage.en:
        return 'SONG SECTIONS';
      case AppLanguage.de:
        return 'SONG-ABSCHNITTE';
      case AppLanguage.fr:
        return 'SECTIONS DU MORCEAU';
      case AppLanguage.es:
        return 'SECCIONES DE LA CANCIÓN';
      case AppLanguage.sr:
        return 'DELOVI PESME (SECTIONS)';
    }
  }

  // Gear Garage Screen
  String get myGarageTitle {
    switch (language) {
      case AppLanguage.en:
        return 'My Gear Collection';
      case AppLanguage.de:
        return 'Meine Ausrüstung';
      case AppLanguage.fr:
        return 'Ma collection de matériel';
      case AppLanguage.es:
        return 'Mi colección de equipo';
      case AppLanguage.sr:
        return 'Moja kolekcija opreme';
    }
  }

  String get myGarageSubtitle {
    switch (language) {
      case AppLanguage.en:
        return 'Select the equipment you own. RigMaster will adapt to your exact gear.';
      case AppLanguage.de:
        return 'Wähle dein Equipment aus. RigMaster passt sich exakt an deine Hardware an.';
      case AppLanguage.fr:
        return 'Sélectionnez votre matériel. RigMaster s\'adapte exactement à vos équipements.';
      case AppLanguage.es:
        return 'Selecciona el equipo que tienes. RigMaster se adaptará a tu hardware.';
      case AppLanguage.sr:
        return 'Izaberi opremu koju poseduješ. RigMaster će se prilagoditi tvojim pojačalima i pedalama.';
    }
  }

  String get addGearBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Add Gear';
      case AppLanguage.de:
        return 'Equipment hinzufügen';
      case AppLanguage.fr:
        return 'Ajouter du matériel';
      case AppLanguage.es:
        return 'Añadir equipo';
      case AppLanguage.sr:
        return 'Dodaj opremu';
    }
  }

  String get addEquipmentTitle {
    switch (language) {
      case AppLanguage.en:
        return 'Add Gear';
      case AppLanguage.de:
        return 'Hinzufügen';
      case AppLanguage.fr:
        return 'Ajouter';
      case AppLanguage.es:
        return 'Añadir';
      case AppLanguage.sr:
        return 'Dodaj u opremu';
    }
  }

  String get tabCatalog {
    switch (language) {
      case AppLanguage.en:
        return 'Catalog';
      case AppLanguage.de:
        return 'Katalog';
      case AppLanguage.fr:
        return 'Catalogue';
      case AppLanguage.es:
        return 'Catálogo';
      case AppLanguage.sr:
        return 'Katalog';
    }
  }

  String get tabManualAi {
    switch (language) {
      case AppLanguage.en:
        return 'Custom / AI';
      case AppLanguage.de:
        return 'Manuell / KI';
      case AppLanguage.fr:
        return 'Manuel / IA';
      case AppLanguage.es:
        return 'Manual / IA';
      case AppLanguage.sr:
        return 'Ručni / AI';
    }
  }

  String get categoryGuitars {
    switch (language) {
      case AppLanguage.en:
        return 'Guitars';
      case AppLanguage.de:
        return 'Gitarren';
      case AppLanguage.fr:
        return 'Guitares';
      case AppLanguage.es:
        return 'Guitarras';
      case AppLanguage.sr:
        return 'Gitare';
    }
  }

  String get categoryAmps {
    switch (language) {
      case AppLanguage.en:
        return 'Amps';
      case AppLanguage.de:
        return 'Verstärker';
      case AppLanguage.fr:
        return 'Amplis';
      case AppLanguage.es:
        return 'Amplificadores';
      case AppLanguage.sr:
        return 'Pojačala';
    }
  }

  String get categoryPedals {
    switch (language) {
      case AppLanguage.en:
        return 'Pedals';
      case AppLanguage.de:
        return 'Pedale';
      case AppLanguage.fr:
        return 'Pédales';
      case AppLanguage.es:
        return 'Pedales';
      case AppLanguage.sr:
        return 'Pedale';
    }
  }

  String noGearInCategory(String cat) {
    switch (language) {
      case AppLanguage.en:
        return 'No gear added in $cat yet.';
      case AppLanguage.de:
        return 'Noch kein Equipment in $cat hinzugefügt.';
      case AppLanguage.fr:
        return 'Aucun matériel dans $cat pour le moment.';
      case AppLanguage.es:
        return 'No hay equipo en $cat todavía.';
      case AppLanguage.sr:
        return 'Nema dodate opreme u kategoriji $cat.';
    }
  }

  String get searchPlaceholder {
    switch (language) {
      case AppLanguage.en:
        return 'Search brand or model (e.g. Kramer, Fender, TS9)...';
      case AppLanguage.de:
        return 'Marke oder Modell suchen (z.B. Kramer, Fender, TS9)...';
      case AppLanguage.fr:
        return 'Rechercher marque ou modèle (ex. Kramer, Fender, TS9)...';
      case AppLanguage.es:
        return 'Buscar marca o modelo (ej. Kramer, Fender, TS9)...';
      case AppLanguage.sr:
        return 'Pretraži marku ili model (npr. Kramer, Fender, TS9)...';
    }
  }

  String get quickTemplatesTitle {
    switch (language) {
      case AppLanguage.en:
        return 'QUICK TEMPLATES (COPIES & NO-NAME GEAR)';
      case AppLanguage.de:
        return 'SCHNELL-VORLAGEN (KOPIEN & NO-NAME EQUIPMENT)';
      case AppLanguage.fr:
        return 'MODÈLES RAPIDES (COPIES ET SANS MARQUE)';
      case AppLanguage.es:
        return 'PLANTILLAS RÁPIDAS (COPIAS Y EQUIPO GENÉRICO)';
      case AppLanguage.sr:
        return 'BRZI ŠABLONI (KOPIJE I NO-NAME OPREMA)';
    }
  }

  String get brandFieldLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Brand';
      case AppLanguage.de:
        return 'Marke';
      case AppLanguage.fr:
        return 'Marque';
      case AppLanguage.es:
        return 'Marca';
      case AppLanguage.sr:
        return 'Marka';
    }
  }

  String get brandFieldHint {
    switch (language) {
      case AppLanguage.en:
        return 'e.g. Fender, Gibson, Kramer, No-Name';
      case AppLanguage.de:
        return 'z.B. Fender, Gibson, Kramer, No-Name';
      case AppLanguage.fr:
        return 'ex. Fender, Gibson, Kramer, Sans marque';
      case AppLanguage.es:
        return 'ej. Fender, Gibson, Kramer, Genérico';
      case AppLanguage.sr:
        return 'npr. Kramer, RotmanStraus, No-Name';
    }
  }

  String get modelFieldLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Model';
      case AppLanguage.de:
        return 'Modell';
      case AppLanguage.fr:
        return 'Modèle';
      case AppLanguage.es:
        return 'Modelo';
      case AppLanguage.sr:
        return 'Model';
    }
  }

  String get modelFieldHint {
    switch (language) {
      case AppLanguage.en:
        return 'e.g. Assault FR, Strat Copy, Lead 50';
      case AppLanguage.de:
        return 'z.B. Assault FR, Strat Copy, Lead 50';
      case AppLanguage.fr:
        return 'ex. Assault FR, Strat Copy, Lead 50';
      case AppLanguage.es:
        return 'ej. Assault FR, Strat Copy, Lead 50';
      case AppLanguage.sr:
        return 'npr. Assault FR, Strat kopija, Lead 50';
    }
  }

  String get subTypeFieldLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Type / Pickups';
      case AppLanguage.de:
        return 'Typ / Tonabnehmer';
      case AppLanguage.fr:
        return 'Type / Micros';
      case AppLanguage.es:
        return 'Tipo / Pastillas';
      case AppLanguage.sr:
        return 'Tip / Magneti';
    }
  }

  String get subTypeFieldHint {
    switch (language) {
      case AppLanguage.en:
        return 'e.g. HH + Coil-Split, SSS Strat, Overdrive';
      case AppLanguage.de:
        return 'z.B. HH + Coil-Split, SSS Strat, Overdrive';
      case AppLanguage.fr:
        return 'ex. HH + Coil-Split, SSS Strat, Overdrive';
      case AppLanguage.es:
        return 'ej. HH + Coil-Split, SSS Strat, Overdrive';
      case AppLanguage.sr:
        return 'npr. HH + Coil-Split, SSS Strat, Overdrive';
    }
  }

  String get knobsFieldLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Knobs / Controls (comma separated)';
      case AppLanguage.de:
        return 'Regler / Potis (kommagetrennt)';
      case AppLanguage.fr:
        return 'Boutons / Contrôles (séparés par une virgule)';
      case AppLanguage.es:
        return 'Controles / Potenciómetros (separados por coma)';
      case AppLanguage.sr:
        return 'Potenciometri (odvojeni zarezom)';
    }
  }

  String get knobsFieldHelper {
    switch (language) {
      case AppLanguage.en:
        return 'E.g.: Volume, Tone, Gain, Bass, Treble';
      case AppLanguage.de:
        return 'Z.B.: Volume, Tone, Gain, Bass, Treble';
      case AppLanguage.fr:
        return 'Ex. : Volume, Tone, Gain, Bass, Treble';
      case AppLanguage.es:
        return 'Ej.: Volume, Tone, Gain, Bass, Treble';
      case AppLanguage.sr:
        return 'Npr: Bridge Vol, Neck Vol, Master Tone';
    }
  }

  String get aiIdentifyBtn {
    switch (language) {
      case AppLanguage.en:
        return 'AI Identify specs & controls';
      case AppLanguage.de:
        return 'KI: Spezifikationen & Regler erkennen';
      case AppLanguage.fr:
        return 'IA : Détecter caractéristiques & contrôles';
      case AppLanguage.es:
        return 'IA: Identificar especificaciones y controles';
      case AppLanguage.sr:
        return 'AI Prepoznaj karakteristike i kontrole modela';
    }
  }

  String get aiIdentifyingProgress {
    switch (language) {
      case AppLanguage.en:
        return 'AI researching specs & knobs...';
      case AppLanguage.de:
        return 'KI analysiert Spezifikationen...';
      case AppLanguage.fr:
        return 'Recherche IA en cours...';
      case AppLanguage.es:
        return 'IA analizando especificaciones...';
      case AppLanguage.sr:
        return 'AI traži specifikacije i potenciometre...';
    }
  }

  String get coilSplitSwitchTitle {
    switch (language) {
      case AppLanguage.en:
        return 'Push-Pull Coil-Split (Single-Coil mode)';
      case AppLanguage.de:
        return 'Push-Pull Coil-Split (Single-Coil Modus)';
      case AppLanguage.fr:
        return 'Push-Pull Coil-Split (Mode simple bobinage)';
      case AppLanguage.es:
        return 'Push-Pull Coil-Split (Modo single-coil)';
      case AppLanguage.sr:
        return 'Push-Pull Coil-Split (Single-Coil mod)';
    }
  }

  String get coilSplitSwitchSubtitle {
    switch (language) {
      case AppLanguage.en:
        return 'Splits humbucker into single-coil operation';
      case AppLanguage.de:
        return 'Schaltet eine Humbucker-Spule ab für Single-Coil-Sound';
      case AppLanguage.fr:
        return 'Désactive une bobine du micro pour sonner en simple';
      case AppLanguage.es:
        return 'Desactiva una bobina del humbucker para sonar como single';
      case AppLanguage.sr:
        return 'Gasi jedan kalem hambakera tako da radi kao Single-Coil';
    }
  }

  String get saveGearBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Save & Add to My Gear';
      case AppLanguage.de:
        return 'Speichern & zum Equipment hinzufügen';
      case AppLanguage.fr:
        return 'Enregistrer dans mon matériel';
      case AppLanguage.es:
        return 'Guardar y añadir a mi equipo';
      case AppLanguage.sr:
        return 'Sačuvaj i dodaj u Moju opremu';
    }
  }

  String get addBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Add';
      case AppLanguage.de:
        return 'Hinzufügen';
      case AppLanguage.fr:
        return 'Ajouter';
      case AppLanguage.es:
        return 'Añadir';
      case AppLanguage.sr:
        return 'Dodaj';
    }
  }

  String get addedBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Added ✓';
      case AppLanguage.de:
        return 'Hinzugefügt ✓';
      case AppLanguage.fr:
        return 'Ajouté ✓';
      case AppLanguage.es:
        return 'Añadido ✓';
      case AppLanguage.sr:
        return 'Dodato ✓';
    }
  }

  // Edit Equipment Dialog
  String get editGearTitle {
    switch (language) {
      case AppLanguage.en:
        return 'Edit Gear & Controls';
      case AppLanguage.de:
        return 'Equipment & Regler bearbeiten';
      case AppLanguage.fr:
        return 'Modifier l\'équipement & contrôles';
      case AppLanguage.es:
        return 'Editar equipo y controles';
      case AppLanguage.sr:
        return 'Izmena opreme i kontrola';
    }
  }

  String get editGearSubtitle {
    switch (language) {
      case AppLanguage.en:
        return 'Modify hardware specs, potentiometers, and switch options.';
      case AppLanguage.de:
        return 'Hardware-Details, Potis und Schalter-Optionen anpassen.';
      case AppLanguage.fr:
        return 'Modifiez les caractéristiques, potentiomètres et sélecteurs.';
      case AppLanguage.es:
        return 'Modifica especificaciones, potenciómetros y selectores.';
      case AppLanguage.sr:
        return 'Prilagodi karakteristike, potenciometre i opcije preklopnika.';
    }
  }

  String get controlsSectionTitle {
    switch (language) {
      case AppLanguage.en:
        return 'PHYSICAL CONTROLS & SWITCHES';
      case AppLanguage.de:
        return 'PHYSIKALISCHE REGLER & SCHALTER';
      case AppLanguage.fr:
        return 'CONTRÔLES PHYSIQUES & COMMUTATEURS';
      case AppLanguage.es:
        return 'CONTROLES FÍSICOS Y CONMUTADORES';
      case AppLanguage.sr:
        return 'ELEMENTI I KONTROLE (POTENCIOMETRI I PREKIDAČI)';
    }
  }

  String get addControlBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Add Control / Switch';
      case AppLanguage.de:
        return 'Regler / Schalter hinzufügen';
      case AppLanguage.fr:
        return 'Ajouter un contrôle / commutateur';
      case AppLanguage.es:
        return 'Añadir control / interruptor';
      case AppLanguage.sr:
        return 'Dodaj kontrolu / potenciometar';
    }
  }

  String get saveChangesBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Save Changes';
      case AppLanguage.de:
        return 'Änderungen speichern';
      case AppLanguage.fr:
        return 'Enregistrer les modifications';
      case AppLanguage.es:
        return 'Guardar cambios';
      case AppLanguage.sr:
        return 'Sačuvaj izmene';
    }
  }

  String get cancelBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Cancel';
      case AppLanguage.de:
        return 'Abbrechen';
      case AppLanguage.fr:
        return 'Annuler';
      case AppLanguage.es:
        return 'Cancelar';
      case AppLanguage.sr:
        return 'Otkaži';
    }
  }

  String get controlNameLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Control Name';
      case AppLanguage.de:
        return 'Name des Reglers';
      case AppLanguage.fr:
        return 'Nom du contrôle';
      case AppLanguage.es:
        return 'Nombre del control';
      case AppLanguage.sr:
        return 'Naziv kontrole';
    }
  }

  String get controlTypeLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Control Type';
      case AppLanguage.de:
        return 'Typ des Reglers';
      case AppLanguage.fr:
        return 'Type de contrôle';
      case AppLanguage.es:
        return 'Tipo de control';
      case AppLanguage.sr:
        return 'Tip kontrole';
    }
  }

  String get controlTypeKnob {
    switch (language) {
      case AppLanguage.en:
        return 'Rotary Knob (0–10)';
      case AppLanguage.de:
        return 'Drehregler (0–10)';
      case AppLanguage.fr:
        return 'Bouton rotatif (0–10)';
      case AppLanguage.es:
        return 'Potenciómetro giratorio (0–10)';
      case AppLanguage.sr:
        return 'Obrtni potenciometar (0–10)';
    }
  }

  String get controlTypeSelector {
    switch (language) {
      case AppLanguage.en:
        return 'Multi-way Selector (Pickups / Channels)';
      case AppLanguage.de:
        return 'Mehrwege-Schalter (Pickups / Kanäle)';
      case AppLanguage.fr:
        return 'Sélecteur multiposition (Micros / Canaux)';
      case AppLanguage.es:
        return 'Selector multiposición (Pastillas / Canales)';
      case AppLanguage.sr:
        return 'Višepolni preklopnik (Magneti / Kanali)';
    }
  }

  String get controlTypeSwitch {
    switch (language) {
      case AppLanguage.en:
        return 'Toggle / Push-Pull Switch';
      case AppLanguage.de:
        return 'Kippschalter / Push-Pull';
      case AppLanguage.fr:
        return 'Interrupteur à bascule / Push-Pull';
      case AppLanguage.es:
        return 'Interruptor / Push-Pull';
      case AppLanguage.sr:
        return 'Prekidač / Push-Pull';
    }
  }

  String get selectorOptionsLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Options (comma separated, e.g. Clean, Crunch, Lead)';
      case AppLanguage.de:
        return 'Optionen (kommagetrennt, z.B. Clean, Crunch, Lead)';
      case AppLanguage.fr:
        return 'Options (séparées par des virgules, ex. Clean, Crunch, Lead)';
      case AppLanguage.es:
        return 'Opciones (separadas por coma, ej. Clean, Crunch, Lead)';
      case AppLanguage.sr:
        return 'Opcije (odvojene zarezom, npr. Clean, Crunch, Lead)';
    }
  }

  String get gearUpdatedNotification {
    switch (language) {
      case AppLanguage.en:
        return 'Equipment updated successfully!';
      case AppLanguage.de:
        return 'Equipment erfolgreich aktualisiert!';
      case AppLanguage.fr:
        return 'Équipement mis à jour avec succès !';
      case AppLanguage.es:
        return '¡Equipo actualizado con éxito!';
      case AppLanguage.sr:
        return 'Oprema je uspešno ažurirana!';
    }
  }

  String get languageSelectTitle {
    switch (language) {
      case AppLanguage.en:
        return 'Select Language';
      case AppLanguage.de:
        return 'Sprache wählen';
      case AppLanguage.fr:
        return 'Choisir la langue';
      case AppLanguage.es:
        return 'Seleccionar idioma';
      case AppLanguage.sr:
        return 'Izbor jezika';
    }
  }

  // Onboarding & Empty States
  String get addGuitarAndAmpFirst => addGuitarAndAmpFirstFor(language);

  String addGuitarAndAmpFirstFor(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.en:
        return 'Add at least one guitar and one amplifier in Garage before searching for tones.';
      case AppLanguage.de:
        return 'Füge mindestens eine Gitarre und einen Verstärker in der Ausrüstung hinzu.';
      case AppLanguage.fr:
        return 'Ajoutez au moins une guitare et un ampli dans votre équipement.';
      case AppLanguage.es:
        return 'Añade al menos una guitarra y un amplificador en tu Garaje.';
      case AppLanguage.sr:
        return 'Dodaj bar jednu gitaru i jedno pojačalo u Garažu pre pretrage tona.';
    }
  }

  String get emptyGarageWelcomeTitle {
    switch (language) {
      case AppLanguage.en:
        return 'Welcome to RigMaster!';
      case AppLanguage.de:
        return 'Willkommen bei RigMaster!';
      case AppLanguage.fr:
        return 'Bienvenue sur RigMaster !';
      case AppLanguage.es:
        return '¡Bienvenido a RigMaster!';
      case AppLanguage.sr:
        return 'Dobrodošao u RigMaster!';
    }
  }

  String get emptyGarageWelcomeSubtitle {
    switch (language) {
      case AppLanguage.en:
        return 'Your garage is currently empty. Add your instruments, amps, and pedals so RigMaster can dial tones specifically for your setup.';
      case AppLanguage.de:
        return 'Deine Ausrüstung ist noch leer. Füge deine Hardware hinzu, damit RigMaster Töne exakt für dein Setup berechnen kann.';
      case AppLanguage.fr:
        return 'Votre équipement est vide. Ajoutez vos instruments, amplis et pédales pour adapter les réglages à votre matériel.';
      case AppLanguage.es:
        return 'Tu garaje está vacío. Añade tus guitarras, amplis y pedales para que RigMaster adapte los tonos a tu equipo.';
      case AppLanguage.sr:
        return 'Tvoja garaža je trenutno prazna. Dodaj instrumente, pojačalo i pedale kako bi RigMaster prilagodio tonove tvojoj opremi.';
    }
  }

  String get openGarageBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Open Garage';
      case AppLanguage.de:
        return 'Ausrüstung öffnen';
      case AppLanguage.fr:
        return 'Ouvrir l\'équipement';
      case AppLanguage.es:
        return 'Abrir Garaje';
      case AppLanguage.sr:
        return 'Otvori Garažu';
    }
  }

  // About & Help
  String get aboutApp {
    switch (language) {
      case AppLanguage.en:
        return 'About RigMaster';
      case AppLanguage.de:
        return 'Über RigMaster';
      case AppLanguage.fr:
        return 'À propos de RigMaster';
      case AppLanguage.es:
        return 'Acerca de RigMaster';
      case AppLanguage.sr:
        return 'O aplikaciji';
    }
  }

  String get helpGuide {
    switch (language) {
      case AppLanguage.en:
        return 'Help & Guide';
      case AppLanguage.de:
        return 'Hilfe & Anleitung';
      case AppLanguage.fr:
        return 'Aide & Guide';
      case AppLanguage.es:
        return 'Ayuda y guía';
      case AppLanguage.sr:
        return 'Pomoć i uputstvo';
    }
  }

  String get poweredBy {
    switch (language) {
      case AppLanguage.en:
        return 'Powered by';
      case AppLanguage.de:
        return 'Unterstützt durch';
      case AppLanguage.fr:
        return 'Propulsé par';
      case AppLanguage.es:
        return 'Desarrollado con';
      case AppLanguage.sr:
        return 'Pokreće';
    }
  }

  String get website {
    switch (language) {
      case AppLanguage.en:
        return 'Website';
      case AppLanguage.de:
        return 'Webseite';
      case AppLanguage.fr:
        return 'Site web';
      case AppLanguage.es:
        return 'Sitio web';
      case AppLanguage.sr:
        return 'Veb sajt';
    }
  }

  String get versionLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Version';
      case AppLanguage.de:
        return 'Version';
      case AppLanguage.fr:
        return 'Version';
      case AppLanguage.es:
        return 'Versión';
      case AppLanguage.sr:
        return 'Verzija';
    }
  }

  String get close {
    switch (language) {
      case AppLanguage.en:
        return 'Close';
      case AppLanguage.de:
        return 'Schließen';
      case AppLanguage.fr:
        return 'Fermer';
      case AppLanguage.es:
        return 'Cerrar';
      case AppLanguage.sr:
        return 'Zatvori';
    }
  }

  String get helpStep1Title {
    switch (language) {
      case AppLanguage.en:
        return '1. Add Your Gear in Garage';
      case AppLanguage.de:
        return '1. Equipment in Ausrüstung anlegen';
      case AppLanguage.fr:
        return '1. Ajoutez votre matériel';
      case AppLanguage.es:
        return '1. Añade tu equipo en el Garaje';
      case AppLanguage.sr:
        return '1. Unesi opremu u Garažu';
    }
  }

  String get helpStep1Body {
    switch (language) {
      case AppLanguage.en:
        return 'Select your guitars (pickup types), amplifiers, and effects pedals. RigMaster calculates settings specifically for your actual gear.';
      case AppLanguage.de:
        return 'Wähle deine Gitarren (Tonabnehmer), Verstärker und Pedale. RigMaster berechnet Einstellungen gezielt für deine Hardware.';
      case AppLanguage.fr:
        return 'Sélectionnez vos guitares (micros), amplis et pédales. RigMaster calcule les réglages pour votre matériel réel.';
      case AppLanguage.es:
        return 'Elige tus guitarras (pastillas), amplis y pedales. RigMaster calcula ajustes adaptados a tu equipo real.';
      case AppLanguage.sr:
        return 'Izaberi gitare (vrste magneta), pojačala i pedale koje poseduješ. RigMaster proračunava podešavanja direktno za tvoju opremu.';
    }
  }

  String get helpStep2Title {
    switch (language) {
      case AppLanguage.en:
        return '2. Dial Any Song or Tone';
      case AppLanguage.de:
        return '2. Wähle Song oder Klangfarbe';
      case AppLanguage.fr:
        return '2. Choisissez un morceau ou un son';
      case AppLanguage.es:
        return '2. Elige una canción o estilo';
      case AppLanguage.sr:
        return '2. Izaberi pesmu ili zvuk';
    }
  }

  String get helpStep2Body {
    switch (language) {
      case AppLanguage.en:
        return 'Type any song, band, or genre (e.g. Comfortably Numb, Enter Sandman, Blues Crunch). Quick presets are also available on the home screen.';
      case AppLanguage.de:
        return 'Gib Song, Band oder Stil ein (z. B. Comfortably Numb, Enter Sandman, Blues Crunch). Beliebte Presets stehen direkt bereit.';
      case AppLanguage.fr:
        return 'Tapez une chanson, un groupe ou un style. Des préréglages recommandés sont également proposés directement.';
      case AppLanguage.es:
        return 'Escribe una canción, banda o estilo. También tienes presets listos para usar en la pantalla de inicio.';
      case AppLanguage.sr:
        return 'Upiši pesmu, izvođača ili stil (npr. Comfortably Numb, Enter Sandman, Blues Crunch). Možeš izabrati i gotove preporučene tonove.';
    }
  }

  String get helpStep3Title {
    switch (language) {
      case AppLanguage.en:
        return '3. Choose Your Environment';
      case AppLanguage.de:
        return '3. Umgebung auswählen';
      case AppLanguage.fr:
        return '3. Adaptez à votre environnement';
      case AppLanguage.es:
        return '3. Ajusta a tu entorno';
      case AppLanguage.sr:
        return '3. Prilagodi ambijentu svirke';
    }
  }

  String get helpStep3Body {
    switch (language) {
      case AppLanguage.en:
        return 'Select where you play: Bedroom (quiet master, tight presence), Rehearsal (with drums), Live Gig (stage volume), or Studio. RigMaster auto-compensates.';
      case AppLanguage.de:
        return 'Wähle Schlafzimmer (leise), Probe (mit Schlagzeug), Live oder Studio. RigMaster passt Lautstärke und Akustik automatisch an.';
      case AppLanguage.fr:
        return 'Choisissez : Chambre (silencieux), Répétition, Scène ou Studio. RigMaster compense le volume et l\'acoustique.';
      case AppLanguage.es:
        return 'Elige: Habitación, Ensayo (con batería), Concierto en vivo o Estudio. RigMaster ajusta volumen y presencia automáticamente.';
      case AppLanguage.sr:
        return 'Izaberi da li sviraš u Sobi (tiho vežbanje), na Probi (sa bubnjevima), Uživo (na bini) ili u Studiju. Algoritam kompenzuje glasnoću i akustiku.';
    }
  }

  String get helpStep4Title {
    switch (language) {
      case AppLanguage.en:
        return '4. Match the Physical Knobs';
      case AppLanguage.de:
        return '4. Regler physisch einstellen';
      case AppLanguage.fr:
        return '4. Positionnez vos potentiomètres';
      case AppLanguage.es:
        return '4. Ajusta los potenciómetros';
      case AppLanguage.sr:
        return '4. Namesti potenciometre';
    }
  }

  String get helpStep4Body {
    switch (language) {
      case AppLanguage.en:
        return 'Each song section (intro, verse, solo) shows exact rotary knob positions for your amp and pedals, plus the optimal signal chain order.';
      case AppLanguage.de:
        return 'Jeder Songteil (Intro, Rhythmus, Solo) zeigt die exakten Regler für Verstärker und Pedale sowie die optimale Signalkette.';
      case AppLanguage.fr:
        return 'Chaque section montre les réglages exacts de vos potentiomètres et l\'ordre optimal de la chaîne d\'effets.';
      case AppLanguage.es:
        return 'Cada sección de la canción muestra los ajustes exactos de los potenciómetros y el orden óptimo de pedales.';
      case AppLanguage.sr:
        return 'Svaka sekcija (uvod, ritam, solo) prikazuje tačan položaj potenciometara na tvom pojačalu i pedalama, kao i pravilan redosled u signalnom lancu.';
    }
  }

  String get helpStep5Title {
    switch (language) {
      case AppLanguage.en:
        return '5. Dual Engine: MATE AI & Offline';
      case AppLanguage.de:
        return '5. MATE KI & Offline-Modell';
      case AppLanguage.fr:
        return '5. IA MATE et Mode Hors-ligne';
      case AppLanguage.es:
        return '5. IA MATE y Modo Desconectado';
      case AppLanguage.sr:
        return '5. MATE AI i Offline model';
    }
  }

  String get helpStep5Body {
    switch (language) {
      case AppLanguage.en:
        return 'Works 100% offline via algorithmic tone modeling. When connected, the MATE AI agent enhances nuances and artist-specific gear staging.';
      case AppLanguage.de:
        return 'Funktioniert 100% offline mit algorithmischer Klangberechnung. Bei Internetverbindung optimiert der MATE KI-Agent Feinheiten.';
      case AppLanguage.fr:
        return 'Fonctionne hors ligne grâce à la modélisation sonore. En ligne, l\'IA MATE peaufine les nuances spécifiques des artistes.';
      case AppLanguage.es:
        return 'Funciona 100% desconectado con modelado tonal. Con conexión, el agente IA MATE perfecciona los matices del artista.';
      case AppLanguage.sr:
        return 'Radi potpuno offline uz ugrađeni fizički model zvuka. Kada je internet dostupan, MATE AI asistent unosi autentične detalje izvođača.';
    }
  }

  String get privacyGuarantee {
    switch (language) {
      case AppLanguage.en:
        return '100% Private: All your gear and saved presets remain saved locally on your device. No registration or personal data tracking.';
      case AppLanguage.de:
        return '100% privat: Dein Equipment und deine Presets bleiben sicher auf deinem Gerät. Keine Registrierung oder Datenverfolgung.';
      case AppLanguage.fr:
        return '100% Privé : Votre matériel et vos préréglages sont conservés sur votre appareil. Aucune inscription requise.';
      case AppLanguage.es:
        return '100% Privado: Tu equipo y ajustes quedan guardados únicamente en tu dispositivo. Sin registro ni recolección de datos.';
      case AppLanguage.sr:
        return '100% privatno: Sva oprema i sačuvani tonovi ostaju isključivo na tvom uređaju. Nema registracije niti prikupljanja podataka.';
    }
  }

  // --- ŠTIMER & METRONOM (TUNER & METRONOME) ---

  String get tabTools {
    switch (language) {
      case AppLanguage.en:
        return 'Tuner & BPM';
      case AppLanguage.de:
        return 'Tuner & BPM';
      case AppLanguage.fr:
        return 'Accordeur';
      case AppLanguage.es:
        return 'Afinador';
      case AppLanguage.sr:
        return 'Štimer & BPM';
    }
  }

  String get tunerTitle {
    switch (language) {
      case AppLanguage.en:
        return 'Tuner';
      case AppLanguage.de:
        return 'Stimmgerät';
      case AppLanguage.fr:
        return 'Accordeur';
      case AppLanguage.es:
        return 'Afinador';
      case AppLanguage.sr:
        return 'Štimer';
    }
  }

  String get metronomeTitle {
    switch (language) {
      case AppLanguage.en:
        return 'Metronome';
      case AppLanguage.de:
        return 'Metronom';
      case AppLanguage.fr:
        return 'Métronome';
      case AppLanguage.es:
        return 'Metrónomo';
      case AppLanguage.sr:
        return 'Metronom';
    }
  }

  String get tuneForSongBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Tuner for Instrument';
      case AppLanguage.de:
        return 'Instrument stimmen';
      case AppLanguage.fr:
        return 'Accorder l\'instrument';
      case AppLanguage.es:
        return 'Afinar instrumento';
      case AppLanguage.sr:
        return 'Štimer za instrument';
    }
  }

  String get metronomeForSongBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Song Metronome';
      case AppLanguage.de:
        return 'Song-Metronom';
      case AppLanguage.fr:
        return 'Métronome du morceau';
      case AppLanguage.es:
        return 'Metrónomo del tema';
      case AppLanguage.sr:
        return 'Metronom za numeru';
    }
  }

  String get tapTempoLabel {
    switch (language) {
      case AppLanguage.en:
        return 'TAP TEMPO';
      case AppLanguage.de:
        return 'TAP TEMPO';
      case AppLanguage.fr:
        return 'TAP TEMPO';
      case AppLanguage.es:
        return 'TAP TEMPO';
      case AppLanguage.sr:
        return 'TAP TEMPO';
    }
  }

  String get startMetronomeLabel {
    switch (language) {
      case AppLanguage.en:
        return 'START METRONOME';
      case AppLanguage.de:
        return 'METRONOM STARTEN';
      case AppLanguage.fr:
        return 'DÉMARRER MÉTRONOME';
      case AppLanguage.es:
        return 'INICIAR METRÓNOMO';
      case AppLanguage.sr:
        return 'POKRENI METRONOM';
    }
  }

  String get stopMetronomeLabel {
    switch (language) {
      case AppLanguage.en:
        return 'STOP METRONOME';
      case AppLanguage.de:
        return 'METRONOM STOPPEN';
      case AppLanguage.fr:
        return 'ARRÊTER MÉTRONOME';
      case AppLanguage.es:
        return 'DETENER METRÓNOMO';
      case AppLanguage.sr:
        return 'ZAUSTAVI METRONOM';
    }
  }

  String get micAutoTunerLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Mic Auto-Tuner';
      case AppLanguage.de:
        return 'Mikrofon-Tuner';
      case AppLanguage.fr:
        return 'Micro Auto';
      case AppLanguage.es:
        return 'Micrófono Auto';
      case AppLanguage.sr:
        return 'Mikrofon (Auto)';
    }
  }

  String get earReferenceTunerLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Reference Tone (By Ear)';
      case AppLanguage.de:
        return 'Referenzton (Gehör)';
      case AppLanguage.fr:
        return 'Ton de référence';
      case AppLanguage.es:
        return 'Tono de referencia';
      case AppLanguage.sr:
        return 'Referentni ton (Na uvo)';
    }
  }

  String get inTuneLabel {
    switch (language) {
      case AppLanguage.en:
        return 'IN TUNE';
      case AppLanguage.de:
        return 'GESTIMMT';
      case AppLanguage.fr:
        return 'ACCORDÉ';
      case AppLanguage.es:
        return 'AFINADO';
      case AppLanguage.sr:
        return 'TAČAN ŠTIM';
    }
  }

  String get flatTightenLabel {
    switch (language) {
      case AppLanguage.en:
        return 'TOO LOW (♭) — Tighten string';
      case AppLanguage.de:
        return 'ZU TIEF (♭) — Saite spannen';
      case AppLanguage.fr:
        return 'TROP BAS (♭) — Tendre la corde';
      case AppLanguage.es:
        return 'MUY BAJO (♭) — Tensar cuerda';
      case AppLanguage.sr:
        return 'PRENISKO (♭) — Zategni žicu';
    }
  }

  String get sharpLoosenLabel {
    switch (language) {
      case AppLanguage.en:
        return 'TOO HIGH (♯) — Loosen string';
      case AppLanguage.de:
        return 'ZU HOCH (♯) — Saite lockern';
      case AppLanguage.fr:
        return 'TROP HAUT (♯) — Détendre la corde';
      case AppLanguage.es:
        return 'MUY ALTO (♯) — Aflojar cuerda';
      case AppLanguage.sr:
        return 'PREVISOKO (♯) — Popusti žicu';
    }
  }

  String get instrumentFromGarage {
    switch (language) {
      case AppLanguage.en:
        return 'INSTRUMENT FROM YOUR GARAGE';
      case AppLanguage.de:
        return 'INSTRUMENT AUS DEINER GARAGE';
      case AppLanguage.fr:
        return 'INSTRUMENT DE VOTRE GARAGE';
      case AppLanguage.es:
        return 'INSTRUMENTO DE TU GARAJE';
      case AppLanguage.sr:
        return 'INSTRUMENT IZ TVOJE GARAŽE';
    }
  }

  String get instrumentTypeAndTuning {
    switch (language) {
      case AppLanguage.en:
        return 'INSTRUMENT TYPE & TUNING';
      case AppLanguage.de:
        return 'INSTRUMENTENTYP & STIMMUNG';
      case AppLanguage.fr:
        return 'TYPE D\'INSTRUMENT & ACCORDAGE';
      case AppLanguage.es:
        return 'TIPO DE INSTRUMENTO Y AFINACIÓN';
      case AppLanguage.sr:
        return 'VRSTA INSTRUMENTA I ŠTIM';
    }
  }

  String get metronomeSoundAndHaptics {
    switch (language) {
      case AppLanguage.en:
        return 'METRONOME SOUND & HAPTICS';
      case AppLanguage.de:
        return 'METRONOM SOUND & HAPTIK';
      case AppLanguage.fr:
        return 'SON DU MÉTRONOME & HAPTIQUE';
      case AppLanguage.es:
        return 'SONIDO DEL METRÓNOMO Y HÁPTICA';
      case AppLanguage.sr:
        return 'ZVUK METRONOMA I VIBRACIJA';
    }
  }

  String get quickTempoSuggestions {
    switch (language) {
      case AppLanguage.en:
        return 'QUICK TEMPO SUGGESTIONS';
      case AppLanguage.de:
        return 'SCHNELLE TEMPO-VORSCHLÄGE';
      case AppLanguage.fr:
        return 'SUGGESTIONS DE TEMPO RAPIDE';
      case AppLanguage.es:
        return 'SUGERENCIAS DE TEMPO RÁPIDO';
      case AppLanguage.sr:
        return 'BRZI TEMPO PO PESMAMA';
    }
  }

  String get tunedForSong {
    switch (language) {
      case AppLanguage.en:
        return 'TUNED FOR SONG';
      case AppLanguage.de:
        return 'FÜR SONG EINGESTELLT';
      case AppLanguage.fr:
        return 'ACCORDÉ POUR LE MORCEAU';
      case AppLanguage.es:
        return 'AJUSTADO PARA LA CANCIÓN';
      case AppLanguage.sr:
        return 'PODEŠENO PREMA NUMERI';
    }
  }

  String get speedTrainerLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Speed Trainer:';
      case AppLanguage.de:
        return 'Geschwindigkeitstraining:';
      case AppLanguage.fr:
        return 'Entraînement de vitesse :';
      case AppLanguage.es:
        return 'Entrenador de velocidad:';
      case AppLanguage.sr:
        return 'Vežba brzine:';
    }
  }

  String get hapticPulseLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Haptic pulse (vibrate on beat)';
      case AppLanguage.de:
        return 'Haptischer Impuls (Vibration auf Taktschlag)';
      case AppLanguage.fr:
        return 'Pulsation haptique (vibration au tempo)';
      case AppLanguage.es:
        return 'Pulso háptico (vibración en el tiempo)';
      case AppLanguage.sr:
        return 'Haptički puls (vibracija na udarac)';
    }
  }

  String targetStringNoteFreq(int stringNum, String fullNote, String freq) {
    switch (language) {
      case AppLanguage.en:
        return 'Target (String $stringNum $fullNote): $freq Hz';
      case AppLanguage.de:
        return 'Ziel ($stringNum. Saite $fullNote): $freq Hz';
      case AppLanguage.fr:
        return 'Cible (Corde $stringNum $fullNote) : $freq Hz';
      case AppLanguage.es:
        return 'Objetivo (Cuerda $stringNum $fullNote): $freq Hz';
      case AppLanguage.sr:
        return 'Cilj ($stringNum. žica $fullNote): $freq Hz';
    }
  }

  String playStringNote(int stringNum, String fullNote) {
    switch (language) {
      case AppLanguage.en:
        return 'Play String $stringNum ($fullNote)';
      case AppLanguage.de:
        return '$stringNum. Saite spielen ($fullNote)';
      case AppLanguage.fr:
        return 'Jouer corde $stringNum ($fullNote)';
      case AppLanguage.es:
        return 'Tocar cuerda $stringNum ($fullNote)';
      case AppLanguage.sr:
        return 'Odsviraj $stringNum. žicu ($fullNote)';
    }
  }

  String get pluckStringHint {
    switch (language) {
      case AppLanguage.en:
        return 'Pluck a string — microphone listening...';
      case AppLanguage.de:
        return 'Saite anschlagen — Mikrofon lauscht...';
      case AppLanguage.fr:
        return 'Pincez une corde — micro en écoute...';
      case AppLanguage.es:
        return 'Toca una cuerda — micrófono escuchando...';
      case AppLanguage.sr:
        return 'Okini žicu — mikrofon sluša...';
    }
  }

  String get micUnavailableHint {
    switch (language) {
      case AppLanguage.en:
        return 'Microphone unavailable — use Reference Tone below to tune by ear.';
      case AppLanguage.de:
        return 'Mikrofon nicht verfügbar — nutze Referenztöne unten zum Stimmen nach Gehör.';
      case AppLanguage.fr:
        return 'Micro indisponible — utilisez les tons de référence ci-dessous.';
      case AppLanguage.es:
        return 'Micrófono no disponible — usa los tonos de referencia abajo.';
      case AppLanguage.sr:
        return 'Mikrofon trenutno nije dostupan — koristi Referentni ton žica (ispod) za štimovanje po sluhu.';
    }
  }

  String get markStringTunedTooltip {
    switch (language) {
      case AppLanguage.en:
        return 'Mark string as tuned';
      case AppLanguage.de:
        return 'Saite als gestimmt markieren';
      case AppLanguage.fr:
        return 'Marquer la corde comme accordée';
      case AppLanguage.es:
        return 'Marcar cuerda como afinada';
      case AppLanguage.sr:
        return 'Označi žicu kao naštimovanu';
    }
  }

  String instrumentStringsTitle(String tuningName) {
    switch (language) {
      case AppLanguage.en:
        return 'INSTRUMENT STRINGS (${tuningName.toUpperCase()})';
      case AppLanguage.de:
        return 'INSTRUMENTENSAITEN (${tuningName.toUpperCase()})';
      case AppLanguage.fr:
        return 'CORDES DE L\'INSTRUMENT (${tuningName.toUpperCase()})';
      case AppLanguage.es:
        return 'CUERDAS DEL INSTRUMENTO (${tuningName.toUpperCase()})';
      case AppLanguage.sr:
        return 'ŽICE INSTRUMENTA (${tuningName.toUpperCase()})';
    }
  }

  String get thickestBassString {
    switch (language) {
      case AppLanguage.en:
        return 'Thickest string (Bass)';
      case AppLanguage.de:
        return 'Dickste Saite (Bass)';
      case AppLanguage.fr:
        return 'Corde la plus grave (Basse)';
      case AppLanguage.es:
        return 'Cuerda más gruesa (Grave)';
      case AppLanguage.sr:
        return 'Najdeblja žica (Bas)';
    }
  }

  String get thinnestString {
    switch (language) {
      case AppLanguage.en:
        return 'Thinnest string (1st string)';
      case AppLanguage.de:
        return 'Dünnste Saite (1. Saite)';
      case AppLanguage.fr:
        return 'Corde la plus fine (1ère)';
      case AppLanguage.es:
        return 'Cuerda más fina (1ª cuerda)';
      case AppLanguage.sr:
        return 'Najtanja žica (1. žica)';
    }
  }

  String stringNumberHint(int num) {
    switch (language) {
      case AppLanguage.en:
        return 'String $num';
      case AppLanguage.de:
        return '$num. Saite';
      case AppLanguage.fr:
        return 'Corde $num';
      case AppLanguage.es:
        return 'Cuerda $num';
      case AppLanguage.sr:
        return '$num. žica';
    }
  }

  String stringBadge(int num) {
    switch (language) {
      case AppLanguage.en:
        return '$num S';
      case AppLanguage.de:
        return '$num S';
      case AppLanguage.fr:
        return '$num C';
      case AppLanguage.es:
        return '$num C';
      case AppLanguage.sr:
        return '$num Ž';
    }
  }

  String get visualBeatTitle {
    switch (language) {
      case AppLanguage.en:
        return 'VISUAL BEAT (TAP TO SET ACCENT)';
      case AppLanguage.de:
        return 'VISUELLER BEAT (TIPPE FÜR AKZENT)';
      case AppLanguage.fr:
        return 'TEMPO VISUEL (APPUYEZ POUR ACCENTUER)';
      case AppLanguage.es:
        return 'COMPÁS VISUAL (TOCA PARA EL ACENTO)';
      case AppLanguage.sr:
        return 'VIZUELNI TAKT (DODIRNI UDARAC ZA NAGLASAK)';
    }
  }

  String get timeSignatureTitle {
    switch (language) {
      case AppLanguage.en:
        return 'TIME SIGNATURE';
      case AppLanguage.de:
        return 'TAKTART';
      case AppLanguage.fr:
        return 'MESURE (TIME SIGNATURE)';
      case AppLanguage.es:
        return 'COMPÁS (TIME SIGNATURE)';
      case AppLanguage.sr:
        return 'TAKT (TIME SIGNATURE)';
    }
  }

  // --- Gear Garage & Wizard Localization ---

  String get removeBtnTooltip {
    switch (language) {
      case AppLanguage.en:
        return 'Remove';
      case AppLanguage.de:
        return 'Entfernen';
      case AppLanguage.fr:
        return 'Supprimer';
      case AppLanguage.es:
        return 'Eliminar';
      case AppLanguage.sr:
        return 'Ukloni';
    }
  }

  String get deleteControlTooltip {
    switch (language) {
      case AppLanguage.en:
        return 'Delete control';
      case AppLanguage.de:
        return 'Regler löschen';
      case AppLanguage.fr:
        return 'Supprimer le contrôle';
      case AppLanguage.es:
        return 'Eliminar control';
      case AppLanguage.sr:
        return 'Obriši kontrolu';
    }
  }

  String get gearDescriptionLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Gear Description / Notes';
      case AppLanguage.de:
        return 'Equipment-Beschreibung / Notizen';
      case AppLanguage.fr:
        return 'Description du matériel / Notes';
      case AppLanguage.es:
        return 'Descripción del equipo / Notas';
      case AppLanguage.sr:
        return 'Opis opreme / Napomene';
    }
  }

  String get backBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Back';
      case AppLanguage.de:
        return 'Zurück';
      case AppLanguage.fr:
        return 'Retour';
      case AppLanguage.es:
        return 'Atrás';
      case AppLanguage.sr:
        return 'Nazad';
    }
  }

  String get selectedCategoryHeader {
    switch (language) {
      case AppLanguage.en:
        return 'SELECTED CATEGORY IN WIZARD';
      case AppLanguage.de:
        return 'AUSGEWÄHLTE KATEGORIE IM ASSISTENTEN';
      case AppLanguage.fr:
        return 'CATÉGORIE SÉLECTIONNÉE DANS L\'ASSISTANT';
      case AppLanguage.es:
        return 'CATEGORÍA SELECCIONADA EN EL ASISTENTE';
      case AppLanguage.sr:
        return 'IZABRANA KATEGORIJA U ČAROBNJAKU';
    }
  }

  String get wizardStep1Guitars {
    switch (language) {
      case AppLanguage.en:
        return 'STEP 1/3 • CHOOSE INSTRUMENT TYPE';
      case AppLanguage.de:
        return 'SCHRITT 1/3 • INSTRUMENTENTYP WÄHLEN';
      case AppLanguage.fr:
        return 'ÉTAPE 1/3 • CHOISIR LE TYPE D\'INSTRUMENT';
      case AppLanguage.es:
        return 'PASO 1/3 • ELEGIR TIPO DE INSTRUMENTO';
      case AppLanguage.sr:
        return 'KORAK 1/3 • IZABERI VRSTU INSTRUMENTA';
    }
  }

  String get wizardStep1Amps {
    switch (language) {
      case AppLanguage.en:
        return 'STEP 1/3 • CHOOSE AMPLIFIER TYPE';
      case AppLanguage.de:
        return 'SCHRITT 1/3 • VERSTÄRKERTYP WÄHLEN';
      case AppLanguage.fr:
        return 'ÉTAPE 1/3 • CHOISIR LE TYPE D\'AMPLI';
      case AppLanguage.es:
        return 'PASO 1/3 • ELEGIR TIPO DE AMPLIFICADOR';
      case AppLanguage.sr:
        return 'KORAK 1/3 • IZABERI TIP POJAČALA';
    }
  }

  String get wizardStep1Pedals {
    switch (language) {
      case AppLanguage.en:
        return 'STEP 1/3 • CHOOSE EFFECT TYPE';
      case AppLanguage.de:
        return 'SCHRITT 1/3 • EFFEKTTYP WÄHLEN';
      case AppLanguage.fr:
        return 'ÉTAPE 1/3 • CHOISIR LE TYPE D\'EFFET';
      case AppLanguage.es:
        return 'PASO 1/3 • ELEGIR TIPO DE EFECTO';
      case AppLanguage.sr:
        return 'KORAK 1/3 • IZABERI VRSTU EFEKTA';
    }
  }

  String get wizardStep2Guitars {
    switch (language) {
      case AppLanguage.en:
        return 'STEP 2/3 • CHOOSE SHAPE / CONFIGURATION';
      case AppLanguage.de:
        return 'SCHRITT 2/3 • FORM / KONFIGURATION WÄHLEN';
      case AppLanguage.fr:
        return 'ÉTAPE 2/3 • CHOISIR LA FORME / CONFIGURATION';
      case AppLanguage.es:
        return 'PASO 2/3 • ELEGIR FORMA / CONFIGURACIÓN';
      case AppLanguage.sr:
        return 'KORAK 2/3 • IZABERI OBLIK / KONFIGURACIJU';
    }
  }

  String get wizardStep2Amps {
    switch (language) {
      case AppLanguage.en:
        return 'STEP 2/3 • CHOOSE BRAND / CHARACTER';
      case AppLanguage.de:
        return 'SCHRITT 2/3 • MARKE / CHARAKTER WÄHLEN';
      case AppLanguage.fr:
        return 'ÉTAPE 2/3 • CHOISIR LA MARQUE / CARACTÈRE';
      case AppLanguage.es:
        return 'PASO 2/3 • ELEGIR MARCA / CARÁCTER';
      case AppLanguage.sr:
        return 'KORAK 2/3 • IZABERI MARKU / KARAKTER';
    }
  }

  String get wizardStep2Pedals {
    switch (language) {
      case AppLanguage.en:
        return 'STEP 2/3 • CHOOSE PEDAL SUBTYPE';
      case AppLanguage.de:
        return 'SCHRITT 2/3 • PEDAL-UNTERTYP WÄHLEN';
      case AppLanguage.fr:
        return 'ÉTAPE 2/3 • CHOISIR LE SOUS-TYPE DE PÉDALE';
      case AppLanguage.es:
        return 'PASO 2/3 • ELEGIR SUBTIPO DE PEDAL';
      case AppLanguage.sr:
        return 'KORAK 2/3 • IZABERI PODTIP PEDALE';
    }
  }

  String get wizardStep3 {
    switch (language) {
      case AppLanguage.en:
        return 'STEP 3/3 • CHOOSE MODEL OR NO-NAME';
      case AppLanguage.de:
        return 'SCHRITT 3/3 • MODELL ODER NO-NAME WÄHLEN';
      case AppLanguage.fr:
        return 'ÉTAPE 3/3 • CHOISIR LE MODÈLE OU SANS MARQUE';
      case AppLanguage.es:
        return 'PASO 3/3 • ELEGIR MODELO O GENÉRICO';
      case AppLanguage.sr:
        return 'KORAK 3/3 • IZABERI MODEL ILI NO-NAME';
    }
  }

  String notInCatalogAiSearch(String query) {
    switch (language) {
      case AppLanguage.en:
        return 'Not in catalog? AI Identify for "$query"';
      case AppLanguage.de:
        return 'Nicht im Katalog? KI-Erkennung für "$query"';
      case AppLanguage.fr:
        return 'Pas dans le catalogue ? Identification IA pour "$query"';
      case AppLanguage.es:
        return '¿No está en el catálogo? Identificación IA para "$query"';
      case AppLanguage.sr:
        return 'Nema u katalogu? AI Prepoznaj za "$query"';
    }
  }

  String get aiIdentifyAcousticBtn {
    switch (language) {
      case AppLanguage.en:
        return 'AI Identify model & acoustic features';
      case AppLanguage.de:
        return 'KI: Modell & akustische Merkmale erkennen';
      case AppLanguage.fr:
        return 'IA : Détecter modèle et caractéristiques acoustiques';
      case AppLanguage.es:
        return 'IA: Identificar modelo y características acústicas';
      case AppLanguage.sr:
        return 'AI Prepoznaj model i akustične karakteristike';
    }
  }

  String get unpluggedInfo {
    switch (language) {
      case AppLanguage.en:
        return 'Acoustic instrument without electronics — controls for Right Hand Position (Soundhole vs Bridge), Picking Technique, and Dynamics (0–10) are added automatically.';
      case AppLanguage.de:
        return 'Akustisches Instrument ohne Elektronik — Regler für Handposition (Schallloch vs. Steg), Anschlagtechnik und Dynamik (0–10) werden automatisch hinzugefügt.';
      case AppLanguage.fr:
        return 'Instrument acoustique sans électronique — les contrôles pour la Position de la main droite (Rosace vs Chevalet), Technique d\'attaque et Dynamique (0–10) sont ajoutés automatiquement.';
      case AppLanguage.es:
        return 'Instrumento acústico sin electrónica: se añaden automáticamente controles de Posición de la mano derecha (Boca vs Puente), Técnica de pulsación y Dinámica (0–10).';
      case AppLanguage.sr:
        return 'Akustični instrument bez elektronike — automatski se dodaju kontrole za Poziciju desne ruke (Otvor vs Kobilica), Tehniku okidanja i Dinamiku (0–10).';
    }
  }

  String subtypesAndModelsCount(int subtypes, int models) {
    switch (language) {
      case AppLanguage.en:
        return '$subtypes subtypes • $models models + No-Name';
      case AppLanguage.de:
        return '$subtypes Untertypen • $models Modelle + No-Name';
      case AppLanguage.fr:
        return '$subtypes sous-types • $models modèles + Sans marque';
      case AppLanguage.es:
        return '$subtypes subtipos • $models modelos + Genérico';
      case AppLanguage.sr:
        return '$subtypes podtipa • $models modela + No-Name';
    }
  }

  String modelsInCatalogCount(int count) {
    switch (language) {
      case AppLanguage.en:
        return '$count models in catalog + No-Name option';
      case AppLanguage.de:
        return '$count Modelle im Katalog + No-Name Option';
      case AppLanguage.fr:
        return '$count modèles au catalogue + Option sans marque';
      case AppLanguage.es:
        return '$count modelos en el catálogo + Opción genérica';
      case AppLanguage.sr:
        return '$count modela u katalogu + No-Name opcija';
    }
  }

  String noNameCardTitle(String customName) {
    switch (language) {
      case AppLanguage.en:
        return 'No-Name / Copy: $customName';
      case AppLanguage.de:
        return 'No-Name / Kopie: $customName';
      case AppLanguage.fr:
        return 'Sans marque / Copie : $customName';
      case AppLanguage.es:
        return 'Genérico / Copia: $customName';
      case AppLanguage.sr:
        return 'No-Name / Kopija: $customName';
    }
  }

  String noNameCardSubtitle(String customName, String knobs) {
    switch (language) {
      case AppLanguage.en:
        return 'Don\'t see your exact model below? Add generic "$customName" with preset controls ($knobs) or type your own name.';
      case AppLanguage.de:
        return 'Dein Modell ist unten nicht aufgeführt? Füge generisches "$customName" mit vordefinierten Reglern ($knobs) hinzu oder gib einen eigenen Namen ein.';
      case AppLanguage.fr:
        return 'Votre modèle exact n\'est pas listé ci-dessous ? Ajoutez "$customName" générique avec contrôles configurés ($knobs) ou tapez votre propre nom.';
      case AppLanguage.es:
        return '¿No ves tu modelo exacto abajo? Añade "$customName" genérico con controles preconfigurados ($knobs) o introduce tu propio nombre.';
      case AppLanguage.sr:
        return 'Nema tvog tačnog modela ispod? Dodaj generički "$customName" sa podešenim kontrolama ($knobs) ili upiši sopstveni naziv.';
    }
  }

  String get addNoNameBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Add No-Name';
      case AppLanguage.de:
        return 'No-Name hinzufügen';
      case AppLanguage.fr:
        return 'Ajouter sans marque';
      case AppLanguage.es:
        return 'Añadir genérico';
      case AppLanguage.sr:
        return 'Dodaj No-Name';
    }
  }

  String get enterNameAiBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Custom Name / AI';
      case AppLanguage.de:
        return 'Eigener Name / KI';
      case AppLanguage.fr:
        return 'Nom perso / IA';
      case AppLanguage.es:
        return 'Nombre personalizado / IA';
      case AppLanguage.sr:
        return 'Upiši naziv / AI';
    }
  }

  String get customGearDescription {
    switch (language) {
      case AppLanguage.en:
        return 'Custom / user-added gear';
      case AppLanguage.de:
        return 'Benutzerdefiniertes Equipment';
      case AppLanguage.fr:
        return 'Matériel personnalisé';
      case AppLanguage.es:
        return 'Equipo personalizado';
      case AppLanguage.sr:
        return 'Ručno dodata oprema';
    }
  }

  String get genericNoNameDevice {
    switch (language) {
      case AppLanguage.en:
        return 'Generic / No-Name device';
      case AppLanguage.de:
        return 'Generisches / No-Name Gerät';
      case AppLanguage.fr:
        return 'Appareil générique / sans marque';
      case AppLanguage.es:
        return 'Dispositivo genérico / sin marca';
      case AppLanguage.sr:
        return 'Generički / No-Name uređaj';
    }
  }

  String get customLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Custom';
      case AppLanguage.de:
        return 'Custom';
      case AppLanguage.fr:
        return 'Personnalisé';
      case AppLanguage.es:
        return 'Personalizado';
      case AppLanguage.sr:
        return 'Korisnički';
    }
  }

  // --- SubType & Hardware Term Localization ---

  String localizeSubType(String? subType, [AppLanguage? lang]) {
    if (subType == null || subType.trim().isEmpty) return '';
    final targetLang = lang ?? language;
    if (targetLang == AppLanguage.sr) return subType;

    final trimmed = subType.trim();

    // Map of known subTypes
    final map = {
      // Guitars
      'Gitara': {
        AppLanguage.en: 'Guitar',
        AppLanguage.de: 'Gitarre',
        AppLanguage.fr: 'Guitare',
        AppLanguage.es: 'Guitarra',
      },
      'Električna gitara': {
        AppLanguage.en: 'Electric Guitar',
        AppLanguage.de: 'E-Gitarre',
        AppLanguage.fr: 'Guitare électrique',
        AppLanguage.es: 'Guitarra eléctrica',
      },
      'Akustična gitara (Dreadnought)': {
        AppLanguage.en: 'Acoustic Guitar (Dreadnought)',
        AppLanguage.de: 'Akustikgitarre (Dreadnought)',
        AppLanguage.fr: 'Guitare acoustique (Dreadnought)',
        AppLanguage.es: 'Guitarra acústica (Dreadnought)',
      },
      'Akustična gitara (Concert / OM)': {
        AppLanguage.en: 'Acoustic Guitar (Concert / OM)',
        AppLanguage.de: 'Akustikgitarre (Concert / OM)',
        AppLanguage.fr: 'Guitare acoustique (Concert / OM)',
        AppLanguage.es: 'Guitarra acústica (Concert / OM)',
      },
      'Akustična gitara (Jumbo)': {
        AppLanguage.en: 'Acoustic Guitar (Jumbo)',
        AppLanguage.de: 'Akustikgitarre (Jumbo)',
        AppLanguage.fr: 'Guitare acoustique (Jumbo)',
        AppLanguage.es: 'Guitarra acústica (Jumbo)',
      },
      'Akustična gitara (Obična)': {
        AppLanguage.en: 'Acoustic Guitar (Standard)',
        AppLanguage.de: 'Akustikgitarre (Standard)',
        AppLanguage.fr: 'Guitare acoustique (Standard)',
        AppLanguage.es: 'Guitarra acústica (Estándar)',
      },
      'Akustična gitara': {
        AppLanguage.en: 'Acoustic Guitar',
        AppLanguage.de: 'Akustikgitarre',
        AppLanguage.fr: 'Guitare acoustique',
        AppLanguage.es: 'Guitarra acústica',
      },
      'Akustična (Obična)': {
        AppLanguage.en: 'Acoustic (Standard)',
        AppLanguage.de: 'Akustik (Standard)',
        AppLanguage.fr: 'Acoustique (Standard)',
        AppLanguage.es: 'Acústica (Estándar)',
      },
      'Ozvučena akustična (Cutaway EQ)': {
        AppLanguage.en: 'Electro-Acoustic (Cutaway EQ)',
        AppLanguage.de: 'Elektroakustik (Cutaway EQ)',
        AppLanguage.fr: 'Électro-acoustique (Pan coupé EQ)',
        AppLanguage.es: 'Electroacústica (Cutaway EQ)',
      },
      'Ozvučena akustična (Fishman EQ)': {
        AppLanguage.en: 'Electro-Acoustic (Fishman EQ)',
        AppLanguage.de: 'Elektroakustik (Fishman EQ)',
        AppLanguage.fr: 'Électro-acoustique (Fishman EQ)',
        AppLanguage.es: 'Electroacústica (Fishman EQ)',
      },
      'Ozvučena akustična (Dreadnought EQ)': {
        AppLanguage.en: 'Electro-Acoustic (Dreadnought EQ)',
        AppLanguage.de: 'Elektroakustik (Dreadnought EQ)',
        AppLanguage.fr: 'Électro-acoustique (Dreadnought EQ)',
        AppLanguage.es: 'Electroacústica (Dreadnought EQ)',
      },
      'Ozvučena akustična (Grand Auditorium ES2)': {
        AppLanguage.en: 'Electro-Acoustic (Grand Auditorium ES2)',
        AppLanguage.de: 'Elektroakustik (Grand Auditorium ES2)',
        AppLanguage.fr: 'Électro-acoustique (Grand Auditorium ES2)',
        AppLanguage.es: 'Electroacústica (Grand Auditorium ES2)',
      },
      'Ozvučena akustična (Auditorium)': {
        AppLanguage.en: 'Electro-Acoustic (Auditorium)',
        AppLanguage.de: 'Elektroakustik (Auditorium)',
        AppLanguage.fr: 'Électro-acoustique (Auditorium)',
        AppLanguage.es: 'Electroacústica (Auditorium)',
      },
      'Ozvučena akustična': {
        AppLanguage.en: 'Electro-Acoustic Guitar',
        AppLanguage.de: 'Elektroakustische Gitarre',
        AppLanguage.fr: 'Guitare électro-acoustique',
        AppLanguage.es: 'Guitarra electroacústica',
      },
      'Ozvučena Akustična': {
        AppLanguage.en: 'Electro-Acoustic Guitar',
        AppLanguage.de: 'Elektroakustische Gitarre',
        AppLanguage.fr: 'Guitare électro-acoustique',
        AppLanguage.es: 'Guitarra electroacústica',
      },
      'Klasična gitara (Najlonske žice)': {
        AppLanguage.en: 'Classical Guitar (Nylon Strings)',
        AppLanguage.de: 'Konzertgitarre (Nylonsaiten)',
        AppLanguage.fr: 'Guitare classique (Cordes nylon)',
        AppLanguage.es: 'Guitarra clásica (Cuerdas nailon)',
      },
      'Klasična gitara (Najlon)': {
        AppLanguage.en: 'Classical Guitar (Nylon)',
        AppLanguage.de: 'Konzertgitarre (Nylon)',
        AppLanguage.fr: 'Guitare classique (Nylon)',
        AppLanguage.es: 'Guitarra clásica (Nailon)',
      },
      'Klasična gitara': {
        AppLanguage.en: 'Classical Guitar',
        AppLanguage.de: 'Konzertgitarre',
        AppLanguage.fr: 'Guitare classique',
        AppLanguage.es: 'Guitarra clásica',
      },
      'Klasična (Najlon)': {
        AppLanguage.en: 'Classical (Nylon)',
        AppLanguage.de: 'Konzertgitarre (Nylon)',
        AppLanguage.fr: 'Classique (Nylon)',
        AppLanguage.es: 'Clásica (Nailon)',
      },
      'Ozvučena klasična gitara (Piezo + EQ)': {
        AppLanguage.en: 'Electro-Classical Guitar (Piezo + EQ)',
        AppLanguage.de: 'Elektro-Konzertgitarre (Piezo + EQ)',
        AppLanguage.fr: 'Guitare électro-classique (Piézo + EQ)',
        AppLanguage.es: 'Guitarra electroclásica (Piezo + EQ)',
      },
      'Ozvučena klasična gitara': {
        AppLanguage.en: 'Electro-Classical Guitar',
        AppLanguage.de: 'Elektro-Konzertgitarre',
        AppLanguage.fr: 'Guitare électro-classique',
        AppLanguage.es: 'Guitarra electroclásica',
      },
      'Bas gitara (Jazz / Precision)': {
        AppLanguage.en: 'Bass Guitar (Jazz / Precision)',
        AppLanguage.de: 'Bassgitarre (Jazz / Precision)',
        AppLanguage.fr: 'Basse (Jazz / Precision)',
        AppLanguage.es: 'Bajo (Jazz / Precision)',
      },
      'Bas gitara (Precision)': {
        AppLanguage.en: 'Bass Guitar (Precision)',
        AppLanguage.de: 'Bassgitarre (Precision)',
        AppLanguage.fr: 'Basse (Precision)',
        AppLanguage.es: 'Bajo (Precision)',
      },
      'Bas gitara (Precision Split-Coil)': {
        AppLanguage.en: 'Bass Guitar (Precision Split-Coil)',
        AppLanguage.de: 'Bassgitarre (Precision Split-Coil)',
        AppLanguage.fr: 'Basse (Precision Split-Coil)',
        AppLanguage.es: 'Bajo (Precision Split-Coil)',
      },
      'Bas gitara (Jazz Dual Single-Coil)': {
        AppLanguage.en: 'Bass Guitar (Jazz Dual Single-Coil)',
        AppLanguage.de: 'Bassgitarre (Jazz Dual Single-Coil)',
        AppLanguage.fr: 'Basse (Jazz Dual Single-Coil)',
        AppLanguage.es: 'Bajo (Jazz Dual Single-Coil)',
      },
      'Bas gitara (Modern Active HH)': {
        AppLanguage.en: 'Bass Guitar (Modern Active HH)',
        AppLanguage.de: 'Bassgitarre (Modern Active HH)',
        AppLanguage.fr: 'Basse (Actif moderne HH)',
        AppLanguage.es: 'Bajo (Activo moderno HH)',
      },
      'Bas gitara (Active 5-String)': {
        AppLanguage.en: 'Bass Guitar (Active 5-String)',
        AppLanguage.de: 'Bassgitarre (Active 5-String)',
        AppLanguage.fr: 'Basse (Active 5 cordes)',
        AppLanguage.es: 'Bajo (Activo 5 cuerdas)',
      },
      'Bas gitara (Short Scale)': {
        AppLanguage.en: 'Bass Guitar (Short Scale)',
        AppLanguage.de: 'Bassgitarre (Short Scale)',
        AppLanguage.fr: 'Basse (Short Scale)',
        AppLanguage.es: 'Bajo (Escala corta)',
      },
      'Bas gitara': {
        AppLanguage.en: 'Bass Guitar',
        AppLanguage.de: 'Bassgitarre',
        AppLanguage.fr: 'Guitare basse',
        AppLanguage.es: 'Bajo eléctrico',
      },
      'Bas gitara (P-Bass / J-Bass)': {
        AppLanguage.en: 'Bass Guitar (P-Bass / J-Bass)',
        AppLanguage.de: 'Bassgitarre (P-Bass / J-Bass)',
        AppLanguage.fr: 'Basse (P-Bass / J-Bass)',
        AppLanguage.es: 'Bajo (P-Bass / J-Bass)',
      },
      'Ukulele (Akustični Soprano/Concert)': {
        AppLanguage.en: 'Ukulele (Acoustic Soprano/Concert)',
        AppLanguage.de: 'Ukulele (Akustisch Sopran/Konzert)',
        AppLanguage.fr: 'Ukulélé (Acoustique soprano/concert)',
        AppLanguage.es: 'Ukelele (Acústico soprano/concierto)',
      },
      'Ukulele (Elektro-akustični EQ)': {
        AppLanguage.en: 'Ukulele (Electro-Acoustic EQ)',
        AppLanguage.de: 'Ukulele (Elektroakustik EQ)',
        AppLanguage.fr: 'Ukulélé (Électro-acoustique EQ)',
        AppLanguage.es: 'Ukelele (Electroacústico EQ)',
      },
      'Ukulele (Ozvučeni sa EQ)': {
        AppLanguage.en: 'Ukulele (Electro-Acoustic EQ)',
        AppLanguage.de: 'Ukulele (Elektroakustik EQ)',
        AppLanguage.fr: 'Ukulélé (Électro-acoustique EQ)',
        AppLanguage.es: 'Ukelele (Electroacústico EQ)',
      },
      'Ukulele': {
        AppLanguage.en: 'Ukulele',
        AppLanguage.de: 'Ukulele',
        AppLanguage.fr: 'Ukulélé',
        AppLanguage.es: 'Ukelele',
      },

      // Amps
      'Pojačalo': {
        AppLanguage.en: 'Amplifier',
        AppLanguage.de: 'Verstärker',
        AppLanguage.fr: 'Amplificateur',
        AppLanguage.es: 'Amplificador',
      },
      'Akustično pojačalo (Combo)': {
        AppLanguage.en: 'Acoustic Amplifier (Combo)',
        AppLanguage.de: 'Akustikverstärker (Combo)',
        AppLanguage.fr: 'Ampli acoustique (Combo)',
        AppLanguage.es: 'Amplificador acústico (Combo)',
      },
      'Akustično pojačalo (Acoustic Combo)': {
        AppLanguage.en: 'Acoustic Amplifier (Combo)',
        AppLanguage.de: 'Akustikverstärker (Combo)',
        AppLanguage.fr: 'Ampli acoustique (Combo)',
        AppLanguage.es: 'Amplificador acústico (Combo)',
      },
      'Akustično pojačalo': {
        AppLanguage.en: 'Acoustic Amplifier',
        AppLanguage.de: 'Akustikverstärker',
        AppLanguage.fr: 'Ampli acoustique',
        AppLanguage.es: 'Amplificador acústico',
      },
      'Bas pojačalo (Bass Combo)': {
        AppLanguage.en: 'Bass Amplifier (Bass Combo)',
        AppLanguage.de: 'Bassverstärker (Bass Combo)',
        AppLanguage.fr: 'Ampli basse (Combo)',
        AppLanguage.es: 'Amplificador de bajo (Combo)',
      },
      'Bas pojačalo': {
        AppLanguage.en: 'Bass Amplifier',
        AppLanguage.de: 'Bassverstärker',
        AppLanguage.fr: 'Ampli basse',
        AppLanguage.es: 'Amplificador de bajo',
      },
      'Sobno pojačalo (Practice Combo)': {
        AppLanguage.en: 'Practice Amp (Combo)',
        AppLanguage.de: 'Übungsverstärker (Combo)',
        AppLanguage.fr: 'Ampli de travail (Combo)',
        AppLanguage.es: 'Ampli de práctica (Combo)',
      },
      'Sobno pojačalo': {
        AppLanguage.en: 'Practice Amp',
        AppLanguage.de: 'Übungsverstärker',
        AppLanguage.fr: 'Ampli de travail',
        AppLanguage.es: 'Ampli de práctica',
      },
      'Sobno pojačalo (Clean/Drive)': {
        AppLanguage.en: 'Practice Amp (Clean/Drive)',
        AppLanguage.de: 'Übungsverstärker (Clean/Drive)',
        AppLanguage.fr: 'Ampli de travail (Clean/Drive)',
        AppLanguage.es: 'Ampli de práctica (Clean/Drive)',
      },
      'Sobno pojačalo za vežbu': {
        AppLanguage.en: 'Practice Amp for Home',
        AppLanguage.de: 'Übungsverstärker für Zuhause',
        AppLanguage.fr: 'Ampli de travail pour la maison',
        AppLanguage.es: 'Ampli de práctica para casa',
      },
      'Gitarsko kombo pojačalo': {
        AppLanguage.en: 'Guitar Combo Amp',
        AppLanguage.de: 'Gitarrencombo',
        AppLanguage.fr: 'Ampli combo guitare',
        AppLanguage.es: 'Ampli combo de guitarra',
      },
      'Glava i zvučna kutija': {
        AppLanguage.en: 'Head & Cabinet',
        AppLanguage.de: 'Topteil & Box',
        AppLanguage.fr: 'Tête et baffle',
        AppLanguage.es: 'Cabezal y pantalla',
      },
      'Glava + Kabinet (High-Gain)': {
        AppLanguage.en: 'Head + Cab (High-Gain)',
        AppLanguage.de: 'Topteil + Box (High-Gain)',
        AppLanguage.fr: 'Tête + Baffle (High-Gain)',
        AppLanguage.es: 'Cabezal + Pantalla (High-Gain)',
      },
      'Cevni kombo (Vintage American)': {
        AppLanguage.en: 'Tube Combo (Vintage American)',
        AppLanguage.de: 'Röhrencombo (Vintage American)',
        AppLanguage.fr: 'Combo à lampes (Vintage américain)',
        AppLanguage.es: 'Combo a válvulas (Vintage americano)',
      },
      'Cevna glava (High-Gain British)': {
        AppLanguage.en: 'Tube Head (High-Gain British)',
        AppLanguage.de: 'Röhrentopteil (High-Gain British)',
        AppLanguage.fr: 'Tête à lampes (High-Gain britannique)',
        AppLanguage.es: 'Cabezal a válvulas (High-Gain británico)',
      },
      'Cevni kombo (British Chime)': {
        AppLanguage.en: 'Tube Combo (British Chime)',
        AppLanguage.de: 'Röhrencombo (British Chime)',
        AppLanguage.fr: 'Combo à lampes (British Chime)',
        AppLanguage.es: 'Combo a válvulas (British Chime)',
      },
      'Digital Modeling Kombo': {
        AppLanguage.en: 'Digital Modeling Combo',
        AppLanguage.de: 'Digital-Modeling-Combo',
        AppLanguage.fr: 'Combo modélisation numérique',
        AppLanguage.es: 'Combo de modelado digital',
      },
      'Unplugged / Akustični prostor': {
        AppLanguage.en: 'Unplugged / Acoustic Space',
        AppLanguage.de: 'Unplugged / Akustikraum',
        AppLanguage.fr: 'Unplugged / Espace acoustique',
        AppLanguage.es: 'Unplugged / Espacio acústico',
      },
      'Lampaško Combo': {
        AppLanguage.en: 'Tube Combo',
        AppLanguage.de: 'Röhrencombo',
        AppLanguage.fr: 'Combo à lampes',
        AppLanguage.es: 'Combo a válvulas',
      },

      // Pedals
      'Pedala': {
        AppLanguage.en: 'Pedal',
        AppLanguage.de: 'Pedal',
        AppLanguage.fr: 'Pédale',
        AppLanguage.es: 'Pedal',
      },
      'No-name Overdrive': {
        AppLanguage.en: 'No-Name Overdrive',
        AppLanguage.de: 'No-Name Overdrive',
        AppLanguage.fr: 'Overdrive sans marque',
        AppLanguage.es: 'Overdrive genérico',
      },
      'No-name Distortion': {
        AppLanguage.en: 'No-Name Distortion',
        AppLanguage.de: 'No-Name Distortion',
        AppLanguage.fr: 'Distorsion sans marque',
        AppLanguage.es: 'Distorsión genérica',
      },
      'No-name Fuzz': {
        AppLanguage.en: 'No-Name Fuzz',
        AppLanguage.de: 'No-Name Fuzz',
        AppLanguage.fr: 'Fuzz sans marque',
        AppLanguage.es: 'Fuzz genérico',
      },
      'No-name Delay / Echo': {
        AppLanguage.en: 'No-Name Delay / Echo',
        AppLanguage.de: 'No-Name Delay / Echo',
        AppLanguage.fr: 'Delay / Echo sans marque',
        AppLanguage.es: 'Delay / Echo genérico',
      },
      'No-name Chorus': {
        AppLanguage.en: 'No-Name Chorus',
        AppLanguage.de: 'No-Name Chorus',
        AppLanguage.fr: 'Chorus sans marque',
        AppLanguage.es: 'Chorus genérico',
      },
    };

    final directMatch = map[trimmed]?[targetLang];
    if (directMatch != null) return directMatch;

    // Substring fallback translations for composed or modified strings
    var result = trimmed;
    final replacements = [
      ('Akustična gitara', 'Acoustic Guitar'),
      ('akustična gitara', 'acoustic guitar'),
      ('Ozvučena akustična', 'Electro-Acoustic'),
      ('ozvučena akustična', 'electro-acoustic'),
      ('Klasična gitara', 'Classical Guitar'),
      ('klasična gitara', 'classical guitar'),
      ('Bas gitara', 'Bass Guitar'),
      ('bas gitara', 'bass guitar'),
      ('Električna gitara', 'Electric Guitar'),
      ('električna gitara', 'electric guitar'),
      ('Akustično pojačalo', 'Acoustic Amp'),
      ('akustično pojačalo', 'acoustic amp'),
      ('Bas pojačalo', 'Bass Amp'),
      ('bas pojačalo', 'bass amp'),
      ('Sobno pojačalo', 'Practice Amp'),
      ('sobno pojačalo', 'practice amp'),
      ('Cevni kombo', 'Tube Combo'),
      ('Cevna glava', 'Tube Head'),
      ('Lampaško', 'Tube'),
      ('Najlonske žice', 'Nylon Strings'),
      ('Najlon', 'Nylon'),
      ('Obična', 'Standard'),
      ('Gitara', 'Guitar'),
      ('Pojačalo', 'Amplifier'),
      ('Pedala', 'Pedal'),
      ('Korisnički', 'Custom'),
      ('Korisnička', 'Custom'),
      ('Korisničko', 'Custom'),
    ];

    for (final (from, to) in replacements) {
      if (result.contains(from)) {
        result = result.replaceAll(from, to);
      }
    }
    return result;
  }

  String localizeGearName(String? name, [AppLanguage? lang]) {
    if (name == null || name.trim().isEmpty) return '';
    final targetLang = lang ?? language;
    if (targetLang == AppLanguage.sr) return name;

    final trimmed = name.trim();

    final map = {
      'Korisnički Gitara': {
        AppLanguage.en: 'Custom Guitar',
        AppLanguage.de: 'Benutzerdefinierte Gitarre',
        AppLanguage.fr: 'Guitare personnalisée',
        AppLanguage.es: 'Guitarra personalizada',
      },
      'Korisnički Pojačalo': {
        AppLanguage.en: 'Custom Amplifier',
        AppLanguage.de: 'Benutzerdefinierter Verstärker',
        AppLanguage.fr: 'Amplificateur personnalisé',
        AppLanguage.es: 'Amplificador personalizado',
      },
      'Korisnički Pedala': {
        AppLanguage.en: 'Custom Pedal',
        AppLanguage.de: 'Benutzerdefiniertes Pedal',
        AppLanguage.fr: 'Pédale personnalisée',
        AppLanguage.es: 'Pedal personalizado',
      },
      'Akustična Dreadnought': {
        AppLanguage.en: 'Acoustic Dreadnought',
        AppLanguage.de: 'Akustik Dreadnought',
        AppLanguage.fr: 'Dreadnought acoustique',
        AppLanguage.es: 'Dreadnought acústica',
      },
      'Akustična Concert / OM': {
        AppLanguage.en: 'Acoustic Concert / OM',
        AppLanguage.de: 'Akustik Concert / OM',
        AppLanguage.fr: 'Concert / OM acoustique',
        AppLanguage.es: 'Concert / OM acústica',
      },
      'Akustična Jumbo / 12-String': {
        AppLanguage.en: 'Acoustic Jumbo / 12-String',
        AppLanguage.de: 'Akustik Jumbo / 12-Saiter',
        AppLanguage.fr: 'Jumbo / 12 cordes acoustique',
        AppLanguage.es: 'Jumbo / 12 cuerdas acústica',
      },
      'Ozvučena Akustična (EQ)': {
        AppLanguage.en: 'Electro-Acoustic (EQ)',
        AppLanguage.de: 'Elektroakustik (EQ)',
        AppLanguage.fr: 'Électro-acoustique (EQ)',
        AppLanguage.es: 'Electroacústica (EQ)',
      },
      'Ozvučena Akustična': {
        AppLanguage.en: 'Electro-Acoustic Guitar',
        AppLanguage.de: 'Elektroakustische Gitarre',
        AppLanguage.fr: 'Guitare électro-acoustique',
        AppLanguage.es: 'Guitarra electroacústica',
      },
      'Ozvučena Auditorium': {
        AppLanguage.en: 'Electro-Acoustic Auditorium',
        AppLanguage.de: 'Elektroakustik Auditorium',
        AppLanguage.fr: 'Auditorium électro-acoustique',
        AppLanguage.es: 'Auditorium electroacústica',
      },
      'Klasična gitara 4/4': {
        AppLanguage.en: 'Classical Guitar 4/4',
        AppLanguage.de: 'Konzertgitarre 4/4',
        AppLanguage.fr: 'Guitare classique 4/4',
        AppLanguage.es: 'Guitarra clásica 4/4',
      },
      'Ozvučena Klasična (EQ)': {
        AppLanguage.en: 'Electro-Classical (EQ)',
        AppLanguage.de: 'Elektro-Klassik (EQ)',
        AppLanguage.fr: 'Électro-classique (EQ)',
        AppLanguage.es: 'Electroclásica (EQ)',
      },
      'Aktivni Bas (3-Band EQ)': {
        AppLanguage.en: 'Active Bass (3-Band EQ)',
        AppLanguage.de: 'Aktiver Bass (3-Band EQ)',
        AppLanguage.fr: 'Basse active (Égaliseur 3 bandes)',
        AppLanguage.es: 'Bajo activo (EQ de 3 bandas)',
      },
      'Ukulele (Soprano / Concert)': {
        AppLanguage.en: 'Ukulele (Soprano / Concert)',
        AppLanguage.de: 'Ukulele (Sopran / Konzert)',
        AppLanguage.fr: 'Ukulélé (Soprano / Concert)',
        AppLanguage.es: 'Ukelele (Soprano / Concierto)',
      },
      'Ozvučeni Ukulele (EQ)': {
        AppLanguage.en: 'Electro-Acoustic Ukulele (EQ)',
        AppLanguage.de: 'Elektro-Ukulele (EQ)',
        AppLanguage.fr: 'Ukulélé électro-acoustique (EQ)',
        AppLanguage.es: 'Ukelele electroacústico (EQ)',
      },
      'Sobno pojačalo (Clean/Drive)': {
        AppLanguage.en: 'Practice Amp (Clean/Drive)',
        AppLanguage.de: 'Übungsverstärker (Clean/Drive)',
        AppLanguage.fr: 'Ampli de travail (Clean/Drive)',
        AppLanguage.es: 'Ampli de práctica (Clean/Drive)',
      },
      'Lampaško Combo': {
        AppLanguage.en: 'Tube Combo Amp',
        AppLanguage.de: 'Röhrencombo',
        AppLanguage.fr: 'Combo à lampes',
        AppLanguage.es: 'Combo a válvulas',
      },
      'Glava + Kabinet (High-Gain)': {
        AppLanguage.en: 'High-Gain Head + Cab',
        AppLanguage.de: 'High-Gain Topteil + Box',
        AppLanguage.fr: 'Tête + Baffle High-Gain',
        AppLanguage.es: 'Cabezal + Pantalla High-Gain',
      },
      'Akustično pojačalo': {
        AppLanguage.en: 'Acoustic Combo Amp',
        AppLanguage.de: 'Akustikverstärker',
        AppLanguage.fr: 'Ampli acoustique',
        AppLanguage.es: 'Amplificador acústico',
      },
      'Bas pojačalo': {
        AppLanguage.en: 'Bass Combo Amp',
        AppLanguage.de: 'Bassverstärker',
        AppLanguage.fr: 'Ampli basse',
        AppLanguage.es: 'Amplificador de bajo',
      },
      'F-2512E / GD30CE-12 (12-žičana akustična)': {
        AppLanguage.en: 'F-2512E / GD30CE-12 (12-String Acoustic)',
        AppLanguage.de: 'F-2512E / GD30CE-12 (12-Saiter Akustik)',
        AppLanguage.fr: 'F-2512E / GD30CE-12 (12 cordes acoustique)',
        AppLanguage.es: 'F-2512E / GD30CE-12 (12 cuerdas acústica)',
      },
      'C40 / CG122MC (Klasična 4/4)': {
        AppLanguage.en: 'C40 / CG122MC (Classical 4/4)',
        AppLanguage.de: 'C40 / CG122MC (Konzertgitarre 4/4)',
        AppLanguage.fr: 'C40 / CG122MC (Classique 4/4)',
        AppLanguage.es: 'C40 / CG122MC (Clásica 4/4)',
      },
      'C5 / C7 (Španska klasična - Kedar/Smreka)': {
        AppLanguage.en: 'C5 / C7 (Spanish Classical - Cedar/Spruce)',
        AppLanguage.de: 'C5 / C7 (Spanische Konzertgitarre)',
        AppLanguage.fr: 'C5 / C7 (Classique espagnole - Cèdre/Épicéa)',
        AppLanguage.es: 'C5 / C7 (Clásica española - Cedro/Abeto)',
      },
      '1C / 4P (Tradicionalna španska klasična)': {
        AppLanguage.en: '1C / 4P (Traditional Spanish Classical)',
        AppLanguage.de: '1C / 4P (Traditionelle spanische Konzertgitarre)',
        AppLanguage.fr: '1C / 4P (Classique espagnole traditionnelle)',
        AppLanguage.es: '1C / 4P (Clásica española tradicional)',
      },
      'NTX1 / NCX1 (Ozvučena klasična)': {
        AppLanguage.en: 'NTX1 / NCX1 (Electro-Classical)',
        AppLanguage.de: 'NTX1 / NCX1 (Elektro-Konzertgitarre)',
        AppLanguage.fr: 'NTX1 / NCX1 (Électro-classique)',
        AppLanguage.es: 'NTX1 / NCX1 (Electroclásica)',
      },
      'Stage / GK Studio (Ozvučena Flamenco/Klasična)': {
        AppLanguage.en: 'Stage / GK Studio (Electro-Flamenco/Classical)',
        AppLanguage.de: 'Stage / GK Studio (Elektro-Flamenco/Klassik)',
        AppLanguage.fr: 'Stage / GK Studio (Électro-flamenco/classique)',
        AppLanguage.es: 'Stage / GK Studio (Electroflamenco/clásica)',
      },
      'KA-TE / Tenor EQ (Ozvučeni Ukulele)': {
        AppLanguage.en: 'KA-TE / Tenor EQ (Electro-Acoustic Ukulele)',
        AppLanguage.de: 'KA-TE / Tenor EQ (Elektro-Ukulele)',
        AppLanguage.fr: 'KA-TE / Tenor EQ (Ukulélé électro-acoustique)',
        AppLanguage.es: 'KA-TE / Tenor EQ (Ukelele electroacústico)',
      },
    };

    final directMatch = map[trimmed]?[targetLang];
    if (directMatch != null) return directMatch;

    return localizeSubType(trimmed, targetLang);
  }

  String localizeControlLabel(String label, [AppLanguage? lang]) {
    final targetLang = lang ?? language;
    if (targetLang == AppLanguage.sr) return label;

    final trimmed = label.trim();
    final map = {
      'Magnet (5-Way)': {
        AppLanguage.en: 'Pickup (5-Way)',
        AppLanguage.de: 'Tonabnehmer (5-Weg)',
        AppLanguage.fr: 'Micro (5 positions)',
        AppLanguage.es: 'Pastilla (5 vías)',
      },
      'Magnet (3-Way)': {
        AppLanguage.en: 'Pickup (3-Way)',
        AppLanguage.de: 'Tonabnehmer (3-Weg)',
        AppLanguage.fr: 'Micro (3 positions)',
        AppLanguage.es: 'Pastilla (3 vías)',
      },
      'Magnet': {
        AppLanguage.en: 'Pickup',
        AppLanguage.de: 'Tonabnehmer',
        AppLanguage.fr: 'Micro',
        AppLanguage.es: 'Pastilla',
      },
      'Pozicija desne ruke': {
        AppLanguage.en: 'Right Hand Position',
        AppLanguage.de: 'Handposition',
        AppLanguage.fr: 'Position main droite',
        AppLanguage.es: 'Posición mano derecha',
      },
      'Tehnika okidanja': {
        AppLanguage.en: 'Picking Technique',
        AppLanguage.de: 'Anschlagtechnik',
        AppLanguage.fr: 'Technique d\'attaque',
        AppLanguage.es: 'Técnica de pulsación',
      },
      'Dinamika / Projekcija (0-10)': {
        AppLanguage.en: 'Dynamics / Projection (0-10)',
        AppLanguage.de: 'Dynamik / Projektion (0-10)',
        AppLanguage.fr: 'Dynamique / Projection (0-10)',
        AppLanguage.es: 'Dinámica / Proyección (0-10)',
      },
      'Dinamika / Attack (0-10)': {
        AppLanguage.en: 'Dynamics / Attack (0-10)',
        AppLanguage.de: 'Dynamik / Attack (0-10)',
        AppLanguage.fr: 'Dynamique / Attaque (0-10)',
        AppLanguage.es: 'Dinámica / Ataque (0-10)',
      },
      'Pozicija okidanja': {
        AppLanguage.en: 'Picking Position',
        AppLanguage.de: 'Anschlagposition',
        AppLanguage.fr: 'Position d\'attaque',
        AppLanguage.es: 'Posición de pulsación',
      },
      'Dinamika / Jačina (0-10)': {
        AppLanguage.en: 'Dynamics / Volume (0-10)',
        AppLanguage.de: 'Dynamik / Lautstärke (0-10)',
        AppLanguage.fr: 'Dynamique / Volume (0-10)',
        AppLanguage.es: 'Dinámica / Volumen (0-10)',
      },
      'Prekidač (3-Way)': {
        AppLanguage.en: 'Switch (3-Way)',
        AppLanguage.de: 'Schalter (3-Weg)',
        AppLanguage.fr: 'Sélecteur (3 positions)',
        AppLanguage.es: 'Selector (3 vías)',
      },
      'Prekidač': {
        AppLanguage.en: 'Switch',
        AppLanguage.de: 'Schalter',
        AppLanguage.fr: 'Commutateur',
        AppLanguage.es: 'Interruptor',
      },
      'Ulaz (Sensitivity)': {
        AppLanguage.en: 'Input (Sensitivity)',
        AppLanguage.de: 'Eingang (Empfindlichkeit)',
        AppLanguage.fr: 'Entrée (Sensibilité)',
        AppLanguage.es: 'Entrada (Sensibilidad)',
      },
      'Filter (0=Oštro, 10=Tamno)': {
        AppLanguage.en: 'Filter (0=Bright, 10=Dark)',
        AppLanguage.de: 'Filter (0=Hell, 10=Dunkel)',
        AppLanguage.fr: 'Filtre (0=Brillant, 10=Sombre)',
        AppLanguage.es: 'Filtro (0=Brillante, 10=Oscuro)',
      },
      'Single-Coil / Humbucker Prekidač': {
        AppLanguage.en: 'Single-Coil / Humbucker Switch',
        AppLanguage.de: 'Single-Coil / Humbucker Schalter',
        AppLanguage.fr: 'Commutateur Simple / Humbucker',
        AppLanguage.es: 'Selector Single-Coil / Humbucker',
      },
      'Mode Prekidač': {
        AppLanguage.en: 'Mode Switch',
        AppLanguage.de: 'Modus-Schalter',
        AppLanguage.fr: 'Commutateur de mode',
        AppLanguage.es: 'Selector de modo',
      },
      'Kolo (Circuit)': {
        AppLanguage.en: 'Circuit',
        AppLanguage.de: 'Schaltung',
        AppLanguage.fr: 'Circuit',
        AppLanguage.es: 'Circuito',
      },
      'Magnet (Lead 3-Way)': {
        AppLanguage.en: 'Pickup (Lead 3-Way)',
        AppLanguage.de: 'Tonabnehmer (Lead 3-Weg)',
        AppLanguage.fr: 'Micro (Lead 3 positions)',
        AppLanguage.es: 'Pastilla (Lead 3 vías)',
      },
      'Magneti': {
        AppLanguage.en: 'Pickups',
        AppLanguage.de: 'Tonabnehmer',
        AppLanguage.fr: 'Micros',
        AppLanguage.es: 'Pastillas',
      },
      'Pozicija pedale (0-10)': {
        AppLanguage.en: 'Pedal Position (0-10)',
        AppLanguage.de: 'Pedalposition (0-10)',
        AppLanguage.fr: 'Position de la pédale (0-10)',
        AppLanguage.es: 'Posición del pedal (0-10)',
      },
      'Pozicija pedale (0=Peta, 10=Prsti)': {
        AppLanguage.en: 'Pedal Position (0=Heel, 10=Toe)',
        AppLanguage.de: 'Pedalposition (0=Ferse, 10=Spitze)',
        AppLanguage.fr: 'Position de la pédale (0=Talon, 10=Pointe)',
        AppLanguage.es: 'Posición del pedal (0=Talón, 10=Punta)',
      },
      'Tehnika okidanja (Prsti)': {
        AppLanguage.en: 'Picking Technique (Fingers)',
        AppLanguage.de: 'Anschlagtechnik (Finger)',
        AppLanguage.fr: 'Technique d\'attaque (Doigts)',
        AppLanguage.es: 'Técnica de pulsación (Dedos)',
      },
      'Tehnika sviranja': {
        AppLanguage.en: 'Playing Technique',
        AppLanguage.de: 'Spieltechnik',
        AppLanguage.fr: 'Technique de jeu',
        AppLanguage.es: 'Técnica de interpretación',
      },
      'Kanal': {
        AppLanguage.en: 'Channel',
        AppLanguage.de: 'Kanal',
        AppLanguage.fr: 'Canal',
        AppLanguage.es: 'Canal',
      },
    };

    return map[trimmed]?[targetLang] ?? trimmed;
  }

  String localizeControlOption(String option, [AppLanguage? lang]) {
    final targetLang = lang ?? language;
    if (targetLang == AppLanguage.sr || option.trim().isEmpty) return option;

    final trimmed = option.trim();
    final map = {
      'Bliže kobilici (Svetlo / Perkusiono)': {
        AppLanguage.en: 'Near Bridge (Bright / Percussive)',
        AppLanguage.de: 'Nahe am Steg (Hell / Perkussiv)',
        AppLanguage.fr: 'Près du chevalet (Brillant / Percussif)',
        AppLanguage.es: 'Cerca del puente (Brillante / Percusivo)',
      },
      'Bliže kobilici (Svetlo)': {
        AppLanguage.en: 'Near Bridge (Bright)',
        AppLanguage.de: 'Nahe am Steg (Hell)',
        AppLanguage.fr: 'Près du chevalet (Brillant)',
        AppLanguage.es: 'Cerca del puente (Brillante)',
      },
      'Bliže vratu (Meki bas)': {
        AppLanguage.en: 'Near Neck (Soft Bass)',
        AppLanguage.de: 'Nahe am Hals (Weicher Bass)',
        AppLanguage.fr: 'Près du manche (Basses douces)',
        AppLanguage.es: 'Cerca del mástil (Bajo suave)',
      },
      'Bliže vratu (Toplo / Intimno)': {
        AppLanguage.en: 'Near Neck (Warm / Intimate)',
        AppLanguage.de: 'Nahe am Hals (Warm / Intim)',
        AppLanguage.fr: 'Près du manche (Chaud / Intime)',
        AppLanguage.es: 'Cerca del mástil (Cálido / Íntimo)',
      },
      'Bliže vratu (Toplo / Meko)': {
        AppLanguage.en: 'Near Neck (Warm / Soft)',
        AppLanguage.de: 'Nahe am Hals (Warm / Weich)',
        AppLanguage.fr: 'Près du manche (Chaud / Doux)',
        AppLanguage.es: 'Cerca del mástil (Cálido / Suave)',
      },
      'Bliže vratu (Toplo)': {
        AppLanguage.en: 'Near Neck (Warm)',
        AppLanguage.de: 'Nahe am Hals (Warm)',
        AppLanguage.fr: 'Près du manche (Chaud)',
        AppLanguage.es: 'Cerca del mástil (Cálido)',
      },
      'Hibridno (Prsti + Trzalica)': {
        AppLanguage.en: 'Hybrid (Pick + Fingers)',
        AppLanguage.de: 'Hybrid (Plektrum + Finger)',
        AppLanguage.fr: 'Hybride (Médiator + Doigts)',
        AppLanguage.es: 'Híbrido (Púa + Dedos)',
      },
      'Humbucker (Prilagođen za jači izlaz)': {
        AppLanguage.en: 'Humbucker (High Output)',
        AppLanguage.de: 'Humbucker (Hoher Ausgangspegel)',
        AppLanguage.fr: 'Humbucker (Sortie élevée)',
        AppLanguage.es: 'Humbucker (Salida alta)',
      },
      'Humbucker (Uvučen)': {
        AppLanguage.en: 'Humbucker (Pushed / Down)',
        AppLanguage.de: 'Humbucker (Eingedrückt)',
        AppLanguage.fr: 'Humbucker (Enfoncé)',
        AppLanguage.es: 'Humbucker (Hundido)',
      },
      'Iznad rozete (Širok Chorus ton)': {
        AppLanguage.en: 'Over Soundhole (Wide Tone)',
        AppLanguage.de: 'Über dem Schallloch (Breiter Ton)',
        AppLanguage.fr: 'Au-dessus de la rosace (Son large)',
        AppLanguage.es: 'Sobre la boca (Tono amplio)',
      },
      'Kažiprst Strumming (Island Strum)': {
        AppLanguage.en: 'Index Finger Strumming (Island Strum)',
        AppLanguage.de: 'Zeigefinger-Strumming (Island Strum)',
        AppLanguage.fr: 'Strumming à l\'index (Island Strum)',
        AppLanguage.es: 'Rasgueo con índice (Island Strum)',
      },
      'Kod spoja vrata i tela (Sweet Spot - najtopliji ton)': {
        AppLanguage.en: 'Neck Joint (Sweet Spot - Warmest)',
        AppLanguage.de: 'Halsübergang (Sweet Spot - Wärmster Ton)',
        AppLanguage.fr: 'Jonction manche-corps (Sweet Spot - Plus chaud)',
        AppLanguage.es: 'Unión mástil-cuerpo (Sweet Spot - Más cálido)',
      },
      'Kod spoja vrata i tela (Sweet Spot)': {
        AppLanguage.en: 'Neck Joint (Sweet Spot)',
        AppLanguage.de: 'Halsübergang (Sweet Spot)',
        AppLanguage.fr: 'Jonction manche-corps (Sweet Spot)',
        AppLanguage.es: 'Unión mástil-cuerpo (Sweet Spot)',
      },
      'Kod spoja vrata i tela (Toplo)': {
        AppLanguage.en: 'Neck Joint (Warm)',
        AppLanguage.de: 'Halsübergang (Warm)',
        AppLanguage.fr: 'Jonction manche-corps (Chaud)',
        AppLanguage.es: 'Unión mástil-cuerpo (Cálido)',
      },
      'Ordinario (Iznad rozete - pun klasični ton)': {
        AppLanguage.en: 'Ordinario (Over Soundhole - Full Classic Tone)',
        AppLanguage.de: 'Ordinario (Über Schallloch - Klassischer Ton)',
        AppLanguage.fr: 'Ordinario (Au-dessus rosace - Ton classique)',
        AppLanguage.es: 'Ordinario (Sobre la boca - Tono clásico)',
      },
      'Palac + Prsti (Travis Picking)': {
        AppLanguage.en: 'Thumb + Fingers (Travis Picking)',
        AppLanguage.de: 'Daumen + Finger (Travis Picking)',
        AppLanguage.fr: 'Pouce + Doigts (Travis Picking)',
        AppLanguage.es: 'Pulgar + Dedos (Travis Picking)',
      },
      'Prsti (Fingerstyle)': {
        AppLanguage.en: 'Fingers (Fingerstyle)',
        AppLanguage.de: 'Finger (Fingerstyle)',
        AppLanguage.fr: 'Doigts (Fingerstyle)',
        AppLanguage.es: 'Dedos (Fingerstyle)',
      },
      'Scooped (Naglašeni bas i visoki)': {
        AppLanguage.en: 'Scooped (Bass & Treble Boost)',
        AppLanguage.de: 'Scooped (Mittenabsenkung)',
        AppLanguage.fr: 'Creusé (Basses & Aigus accentués)',
        AppLanguage.es: 'Scooped (Bajos y agudos reforzados)',
      },
      'Single-Coil (Brži attack)': {
        AppLanguage.en: 'Single-Coil (Fast Attack)',
        AppLanguage.de: 'Single-Coil (Schneller Attack)',
        AppLanguage.fr: 'Simple bobinage (Attaque rapide)',
        AppLanguage.es: 'Single-Coil (Ataque rápido)',
      },
      'Single-Coil (Izvučen)': {
        AppLanguage.en: 'Single-Coil (Pulled / Up)',
        AppLanguage.de: 'Single-Coil (Herausgezogen)',
        AppLanguage.fr: 'Simple bobinage (Tiré)',
        AppLanguage.es: 'Single-Coil (Extraído)',
      },
      'Sul Tasto (Bliže vratu)': {
        AppLanguage.en: 'Sul Tasto (Near Neck)',
        AppLanguage.de: 'Sul Tasto (Halsnähe)',
        AppLanguage.fr: 'Sul Tasto (Près du manche)',
        AppLanguage.es: 'Sul Tasto (Cerca del mástil)',
      },
      'Sul Tasto (Iznad vrata - topao, nežan ton)': {
        AppLanguage.en: 'Sul Tasto (Over Neck - Warm Tone)',
        AppLanguage.de: 'Sul Tasto (Über dem Hals - Warmer Ton)',
        AppLanguage.fr: 'Sul Tasto (Au-dessus du manche - Ton doux)',
        AppLanguage.es: 'Sul Tasto (Sobre el mástil - Tono cálido)',
      },
      'Trzalica (Flatpicking)': {
        AppLanguage.en: 'Pick (Flatpicking)',
        AppLanguage.de: 'Plektrum (Flatpicking)',
        AppLanguage.fr: 'Médiator (Flatpicking)',
        AppLanguage.es: 'Púa (Flatpicking)',
      },
      'Trzalica (Strumming / Flatpicking)': {
        AppLanguage.en: 'Pick (Strumming / Flatpicking)',
        AppLanguage.de: 'Plektrum (Strumming / Flatpicking)',
        AppLanguage.fr: 'Médiator (Strumming / Flatpicking)',
        AppLanguage.es: 'Púa (Rasgueo / Flatpicking)',
      },
      'Trzalica (Strumming)': {
        AppLanguage.en: 'Pick (Strumming)',
        AppLanguage.de: 'Plektrum (Strumming)',
        AppLanguage.fr: 'Médiator (Strumming)',
        AppLanguage.es: 'Púa (Rasgueo)',
      },
    };

    return map[trimmed]?[targetLang] ?? trimmed;
  }

  String localizeDescription(String desc, [AppLanguage? lang]) {
    final targetLang = lang ?? language;
    if (targetLang == AppLanguage.sr || desc.trim().isEmpty) return desc;

    final trimmed = desc.trim();
    final map = {
      'Tri single-coil magneta, 5-polni prekidač, svetao i dinamičan ton.': {
        AppLanguage.en: 'Three single-coil pickups, 5-way switch, bright and dynamic tone.',
      },
      'Humbucker u bridge poziciji za jači drajv i single-coil magneti za clean.': {
        AppLanguage.en: 'Bridge humbucker for high output and single-coils for sparkling clean.',
      },
      'Prepoznatljiv twang i prodornost, 3-polni prekidač.': {
        AppLanguage.en: 'Iconic telecaster twang and bite with a 3-way pickup selector.',
      },
      'Dva snažna hambakera, masivan sustain i topao ton za blues, rock i metal.': {
        AppLanguage.en: 'Dual humbuckers, massive sustain, and thick warm tone for rock and metal.',
      },
      'Etalon akustičnog Dreadnought zvuka sa dubokim basom, glasnom projekcijom i bogatim harmonicima.': {
        AppLanguage.en: 'The definitive acoustic dreadnought sound with deep bass and rich projection.',
      },
      'Najpopularnija akustična gitara na svetu sa prednjom pločom od smreke i čistom projekcijom.': {
        AppLanguage.en: 'Spruce top acoustic guitar with clear projection and balanced tone.',
      },
      'Topla i prijatna dreadnought akustična gitara, odlična za akorde, pop i rock pratnju.': {
        AppLanguage.en: 'Warm dreadnought acoustic guitar, perfect for chord accompaniment and fingerstyle.',
      },
      'Ozvučena akustična gitara sa čuvenim Takamine TP-4TD 3-pojasnim ekvilajzerom za binu.': {
        AppLanguage.en: 'Electro-acoustic guitar with stage-ready 3-band EQ preamp and tuner.',
      },
      'Industrijski standard za ozvučene akustične, klasične gitare i ukulele sa kristalno prirodnim tonom.': {
        AppLanguage.en: 'Industry standard for acoustic guitars and ukulele with natural acoustic tone.',
      },
      'Kultni britanski jednokanalni lampaš — osnova hard rock i heavy metal tona 80-ih.': {
        AppLanguage.en: 'Iconic British master-volume tube head — foundation of 80s hard rock and metal.',
      },
      'Legendarno čisto pojačalo sa kristalnim Fender reverbom i toplim tonom.': {
        AppLanguage.en: 'Legendary clean tube amp with sparkling chime and lush spring reverb.',
      },
      'Kultni zeleni overdrive koji ističe srednje tonove i prirodno bustuje lampaško pojačalo.': {
        AppLanguage.en: 'Classic green overdrive pedal with rich mid-hump to push tube amps into singing sustain.',
      },
      'Legendarna narandžasta distorzija sa prepoznatljivim oštrim napadom.': {
        AppLanguage.en: 'Legendary distortion pedal with aggressive bite and hard-hitting sustain.',
      },
      'Ikonični vintage fuzz sa masivnim basom i beskonačnim sustainom.': {
        AppLanguage.en: 'Iconic vintage fuzz with massive low-end and singing, violin-like sustain.',
      },
      'Svestrani digitalni dilej sa čistim ponavljanjima i analognim modulacijama.': {
        AppLanguage.en: 'Versatile digital delay with pristine repeats and analog-voiced modes.',
      },
    };

    final match = map[trimmed]?[targetLang];
    if (match != null) return match;

    // If description contains Serbian characters and no translation, fallback smoothly
    if (trimmed.contains('Za ') || trimmed.contains('za ') || trimmed.contains('sa ') || trimmed.contains('ton')) {
      return localizeSubType(trimmed, targetLang);
    }
    return trimmed;
  }

  String localizeWizardTypeTitle(String id, String fallback, [AppLanguage? lang]) {
    final targetLang = lang ?? language;
    if (targetLang == AppLanguage.sr) return fallback;
    switch (id) {
      case 'el_guitar':
        return switch (targetLang) {
          AppLanguage.en => 'Electric Guitar',
          AppLanguage.de => 'E-Gitarre',
          AppLanguage.fr => 'Guitare électrique',
          AppLanguage.es => 'Guitarra eléctrica',
          AppLanguage.sr => fallback,
        };
      case 'acoustic_unplugged':
        return switch (targetLang) {
          AppLanguage.en => 'Acoustic Guitar (Standard)',
          AppLanguage.de => 'Akustikgitarre (Standard)',
          AppLanguage.fr => 'Guitare acoustique (Standard)',
          AppLanguage.es => 'Guitarra acústica (Estándar)',
          AppLanguage.sr => fallback,
        };
      case 'acoustic_electro':
        return switch (targetLang) {
          AppLanguage.en => 'Electro-Acoustic Guitar',
          AppLanguage.de => 'Elektroakustische Gitarre',
          AppLanguage.fr => 'Guitare électro-acoustique',
          AppLanguage.es => 'Guitarra electroacústica',
          AppLanguage.sr => fallback,
        };
      case 'classical_guitar':
        return switch (targetLang) {
          AppLanguage.en => 'Classical Guitar (Nylon Strings)',
          AppLanguage.de => 'Konzertgitarre (Nylonsaiten)',
          AppLanguage.fr => 'Guitare classique (Cordes nylon)',
          AppLanguage.es => 'Guitarra clásica (Cuerdas de nailon)',
          AppLanguage.sr => fallback,
        };
      case 'bass_guitar':
        return switch (targetLang) {
          AppLanguage.en => 'Bass Guitar',
          AppLanguage.de => 'Bassgitarre',
          AppLanguage.fr => 'Guitare basse',
          AppLanguage.es => 'Bajo eléctrico',
          AppLanguage.sr => fallback,
        };
      case 'ukulele_inst':
        return 'Ukulele';
      case 'amp_practice_modeling':
        return switch (targetLang) {
          AppLanguage.en => 'Practice / Modeling Amp',
          AppLanguage.de => 'Übungs- / Modeling-Verstärker',
          AppLanguage.fr => 'Ampli de travail / Modélisation',
          AppLanguage.es => 'Ampli de práctica / Modelado',
          AppLanguage.sr => fallback,
        };
      case 'amp_combo_stage':
        return switch (targetLang) {
          AppLanguage.en => 'Combo Amp (Tube / Solid-State)',
          AppLanguage.de => 'Combo-Verstärker (Röhre / Transistor)',
          AppLanguage.fr => 'Ampli combo (Lampes / Transistors)',
          AppLanguage.es => 'Ampli combo (Válvulas / Transistores)',
          AppLanguage.sr => fallback,
        };
      case 'amp_head_cabinet':
        return switch (targetLang) {
          AppLanguage.en => 'Head + Cabinet (Stack)',
          AppLanguage.de => 'Topteil + Box (Stack)',
          AppLanguage.fr => 'Tête + Baffle (Stack)',
          AppLanguage.es => 'Cabezal + Pantalla (Stack)',
          AppLanguage.sr => fallback,
        };
      case 'amp_acoustic_cat':
        return switch (targetLang) {
          AppLanguage.en => 'Acoustic Amplifier',
          AppLanguage.de => 'Akustikverstärker',
          AppLanguage.fr => 'Amplificateur acoustique',
          AppLanguage.es => 'Amplificador acústico',
          AppLanguage.sr => fallback,
        };
      case 'amp_bass_cat':
        return switch (targetLang) {
          AppLanguage.en => 'Bass Amplifier',
          AppLanguage.de => 'Bassverstärker',
          AppLanguage.fr => 'Amplificateur pour basse',
          AppLanguage.es => 'Amplificador para bajo',
          AppLanguage.sr => fallback,
        };
      case 'pdl_dyn_utility':
        return switch (targetLang) {
          AppLanguage.en => 'EQ, Multi-FX, Wah, Compressor & DI',
          AppLanguage.de => 'EQ, Multi-FX, Wah, Kompressor & DI',
          AppLanguage.fr => 'EQ, Multi-FX, Wah, Compresseur & DI',
          AppLanguage.es => 'EQ, Multi-FX, Wah, Compresor y DI',
          AppLanguage.sr => fallback,
        };
      default:
        return localizeSubType(fallback, targetLang);
    }
  }

  String localizeWizardTypeSubtitle(String id, String fallback, [AppLanguage? lang]) {
    final targetLang = lang ?? language;
    if (targetLang == AppLanguage.sr) return fallback;
    switch (id) {
      case 'el_guitar':
        return switch (targetLang) {
          AppLanguage.en => 'Stratocaster, Telecaster, Les Paul, SG, Superstrat, Semi-Hollow...',
          AppLanguage.de => 'Stratocaster, Telecaster, Les Paul, SG, Superstrat, Halbresonanz...',
          AppLanguage.fr => 'Stratocaster, Telecaster, Les Paul, SG, Superstrat, Demi-caisse...',
          AppLanguage.es => 'Stratocaster, Telecaster, Les Paul, SG, Superstrat, Semihollow...',
          AppLanguage.sr => fallback,
        };
      case 'acoustic_unplugged':
        return switch (targetLang) {
          AppLanguage.en => 'Steel strings without electronics — Dreadnought, Concert, Jumbo, 12-String',
          AppLanguage.de => 'Stahlsaiten ohne Elektronik — Dreadnought, Concert, Jumbo, 12-Saiter',
          AppLanguage.fr => 'Cordes acier sans électronique — Dreadnought, Concert, Jumbo, 12 cordes',
          AppLanguage.es => 'Cuerdas de acero sin electrónica — Dreadnought, Concert, Jumbo, 12 cuerdas',
          AppLanguage.sr => fallback,
        };
      case 'acoustic_electro':
        return switch (targetLang) {
          AppLanguage.en => 'With onboard preamp, piezo pickup, and EQ controls for stage & amp',
          AppLanguage.de => 'Mit eingebautem Vorverstärker, Piezo-Tonabnehmer und EQ für Bühne & Verstärker',
          AppLanguage.fr => 'Avec préampli intégré, micro piézo et égaliseur pour la scène et l\'ampli',
          AppLanguage.es => 'Con preamplificador integrado, pastilla piezo y ecualizador para escenario y ampli',
          AppLanguage.sr => fallback,
        };
      case 'classical_guitar':
        return switch (targetLang) {
          AppLanguage.en => 'Traditional Spanish, concert, or electro-classical / flamenco guitar',
          AppLanguage.de => 'Traditionelle spanische, Konzert- oder Elektro-Klassik / Flamenco-Gitarre',
          AppLanguage.fr => 'Guitare espagnole traditionnelle, de concert ou électro-classique / flamenco',
          AppLanguage.es => 'Guitarra clásica española tradicional, de concierto o electroclásica / flamenco',
          AppLanguage.sr => fallback,
        };
      case 'bass_guitar':
        return switch (targetLang) {
          AppLanguage.en => 'Precision (P-Bass), Jazz (J-Bass), PJ, and modern active 4/5-string bass',
          AppLanguage.de => 'Precision (P-Bass), Jazz (J-Bass), PJ und moderne aktive 4/5-Saiter',
          AppLanguage.fr => 'Precision (P-Bass), Jazz (J-Bass), PJ et basses actives modernes 4/5 cordes',
          AppLanguage.es => 'Precision (P-Bass), Jazz (J-Bass), PJ y bajos activos modernos de 4/5 cuerdas',
          AppLanguage.sr => fallback,
        };
      case 'ukulele_inst':
        return switch (targetLang) {
          AppLanguage.en => 'Soprano, Concert, and Tenor ukulele (acoustic or with preamp)',
          AppLanguage.de => 'Sopran-, Konzert- und Tenor-Ukulele (akustisch oder mit Preamp)',
          AppLanguage.fr => 'Ukulélé soprano, concert et ténor (acoustique ou avec préampli)',
          AppLanguage.es => 'Ukelele soprano, concierto y tenor (acústico o con preamplificador)',
          AppLanguage.sr => fallback,
        };
      case 'amp_practice_modeling':
        return switch (targetLang) {
          AppLanguage.en => 'For home, practice, and recording (Boss Katana, Yamaha THR, Spark, Mustang...)',
          AppLanguage.de => 'Für Zuhause, Üben und Aufnahme (Boss Katana, Yamaha THR, Spark, Mustang...)',
          AppLanguage.fr => 'Pour la maison, l\'entraînement et l\'enregistrement (Boss Katana, Yamaha THR, Spark, Mustang...)',
          AppLanguage.es => 'Para casa, práctica y grabación (Boss Katana, Yamaha THR, Spark, Mustang...)',
          AppLanguage.sr => fallback,
        };
      case 'amp_combo_stage':
        return switch (targetLang) {
          AppLanguage.en => 'Classic 1x12 and 2x12 amps for rehearsals, clubs, and studio',
          AppLanguage.de => 'Klassische 1x12 und 2x12 Verstärker für Proben, Clubs und Studio',
          AppLanguage.fr => 'Amplis classiques 1x12 et 2x12 pour répétitions, clubs et studio',
          AppLanguage.es => 'Amplis clásicos 1x12 y 2x12 para ensayos, clubes y estudio',
          AppLanguage.sr => fallback,
        };
      case 'amp_head_cabinet':
        return switch (targetLang) {
          AppLanguage.en => 'High-power tube heads and 2x12 / 4x12 cabinets for rock and metal',
          AppLanguage.de => 'Leistungsstarke Röhrentopteile und 2x12 / 4x12 Boxen für Rock und Metal',
          AppLanguage.fr => 'Têtes à lampes puissantes et baffles 2x12 / 4x12 pour rock et métal',
          AppLanguage.es => 'Cabezales a válvulas de alta potencia y pantallas 2x12 / 4x12 para rock y metal',
          AppLanguage.sr => fallback,
        };
      case 'amp_acoustic_cat':
        return switch (targetLang) {
          AppLanguage.en => 'For electro-acoustic guitars, classical guitars, and ukulele',
          AppLanguage.de => 'Für elektroakustische Gitarren, Konzertgitarren und Ukulele',
          AppLanguage.fr => 'Pour guitares électro-acoustiques, guitares classiques et ukulélé',
          AppLanguage.es => 'Para guitarras electroacústicas, guitarras clásicas y ukelele',
          AppLanguage.sr => fallback,
        };
      case 'amp_bass_cat':
        return switch (targetLang) {
          AppLanguage.en => 'High-headroom amplifier tuned for low-end bass frequencies',
          AppLanguage.de => 'Leistungsstarker Verstärker abgestimmt auf tiefe Bassfrequenzen',
          AppLanguage.fr => 'Amplificateur à haute réserve conçu pour les basses fréquences',
          AppLanguage.es => 'Amplificador de alta dinámica optimizado para frecuencias bajas de bajo',
          AppLanguage.sr => fallback,
        };
      case 'pdl_dyn_utility':
        return switch (targetLang) {
          AppLanguage.en => 'Graphic EQs, Multi-FX processors, wah, compressors, noise gate & DI preamps',
          AppLanguage.de => 'Grafik-EQs, Multi-FX-Prozessoren, Wah, Kompressoren, Noise Gate & DI-Preamps',
          AppLanguage.fr => 'Égaliseurs, multi-effets, wah, compresseurs, noise gate et préamplis DI',
          AppLanguage.es => 'Ecualizadores, procesadores Multi-FX, wah, compresores, noise gate y preamps DI',
          AppLanguage.sr => fallback,
        };
      default:
        return fallback;
    }
  }

  String localizeWizardSubtypeTitle(String id, String fallback, [AppLanguage? lang]) {
    final targetLang = lang ?? language;
    if (targetLang == AppLanguage.sr) return fallback;

    final map = {
      'strat': 'Stratocaster (SSS / HSS)',
      'tele': 'Telecaster (SS / HH)',
      'lp': 'Les Paul / Single-Cut (HH / P-90)',
      'sg_doublecut': 'SG / Double-Cut (HH / Coil-Split)',
      'superstrat_metal': 'Superstrat / Metal (HSH / HH Floyd Rose)',
      'offset': 'Offset (Jazzmaster / Jaguar)',
      'hollow': 'Semi-Hollow / Hollowbody (ES-335 / Gretsch)',
      'aco_dread': 'Dreadnought / Western',
      'aco_concert': 'Concert / Auditorium (OM / Fingerstyle)',
      'aco_jumbo_12': 'Jumbo & 12-String',
      'eaco_cutaway': 'Electro-Acoustic with 3-Band EQ Preamp',
      'eaco_auditorium': 'Grand Auditorium / Soundhole Preamp',
      'cls_acoustic': 'Standard Classical (Acoustic)',
      'cls_electro': 'Electro-Classical / Flamenco',
      'bass_p_pj': 'Precision Bass (P-Bass / PJ)',
      'bass_jazz': 'Jazz Bass (J-Bass)',
      'bass_modern': 'Active / Humbucker Bass',
      'uke_aco': 'Acoustic Ukulele (Soprano / Concert / Tenor)',
      'uke_elec': 'Electro-Acoustic Ukulele (With Preamp)',
      'prac_boss_yamaha': 'Boss, Roland & Yamaha',
      'prac_spark_fender': 'Fender, Positive Grid & Line 6',
      'prac_marshall_blackstar': 'Marshall MG, Blackstar, Orange, Peavey, Laney & Sqoe',
      'prac_modelers': 'Digital Modelers & Amp-in-a-Box',
      'combo_fender': 'Fender (Clean / Blues / Tweed)',
      'combo_vox': 'Vox (British Chime)',
      'combo_marshall_orange': 'Marshall, Orange & Blackstar',
      'combo_roland': 'Roland (Stereo Solid-State)',
      'stack_marshall': 'Marshall & Orange (British Stack)',
      'stack_high_gain': 'Mesa/Boogie, Peavey, EVH, Soldano & ENGL',
      'aco_fishman_boss': 'Fishman & Boss Acoustic',
      'aco_marshall_fender': 'Marshall & Fender Acoustic',
      'bass_ampeg_fender': 'Ampeg & Fender Bass',
      'bass_markbass_darkglass': 'Markbass & Darkglass',
      'util_eq': 'Equalizers (Graphic EQ)',
      'util_multifx': 'Multi-FX Processors',
    };

    return map[id] ?? fallback;
  }

  String localizeWizardSubtypeSubtitle(String id, String fallback, [AppLanguage? lang]) {
    final targetLang = lang ?? language;
    if (targetLang == AppLanguage.sr) return fallback;

    final map = {
      'strat': 'Fender, Squier, Yamaha Pacifica, PRS Silver Sky, Harley Benton, Tagima, Cort',
      'tele': 'Fender, Squier, Harley Benton TE-20HH and all Telecaster variants',
      'lp': 'Gibson, Epiphone, Kramer Assault, ESP LTD, Harley Benton, Sqoe',
      'sg_doublecut': 'Gibson SG, PRS Custom 24, Yamaha Revstar & double cutaway',
      'superstrat_metal': 'Ibanez RG/GIO, Jackson Dinky/JS22, Schecter, Charvel, 7-String',
      'offset': 'Fender Jazzmaster, Jaguar, Mustang for indie, surf & grunge',
      'hollow': 'Gibson ES-335, Gretsch Electromatic, Rickenbacker',
      'aco_dread': 'Martin D-28, Yamaha FG800/F310, Fender CD-60S',
      'aco_concert': 'Martin 000-18, Yamaha FS800, Taylor Academy',
      'aco_jumbo_12': 'Gibson J-45 / SJ-200, Guild / Takamine 12-String',
      'eaco_cutaway': 'Takamine GD30CE, Yamaha APX600/FGX, Fender CD-60SCE, Ibanez',
      'eaco_auditorium': 'Taylor 214ce/114ce (ES2), Martin GPC-11E / D-X2E',
      'cls_acoustic': 'Yamaha C40 / CG, Córdoba C5, Alhambra 1C/4P',
      'cls_electro': 'Yamaha NTX1/NCX1, Córdoba Stage / GK Studio',
      'bass_p_pj': 'Fender P-Bass, Squier Classic Vibe, Yamaha BB (PJ)',
      'bass_jazz': 'Fender Jazz Bass, Sire Marcus Miller V7, Harley Benton JB-75',
      'bass_modern': 'Music Man StingRay, Ibanez SR Soundgear, Thunderbird',
      'uke_aco': 'Kala KA-15S, Flight NUS310, Ortega Tenor',
      'uke_elec': 'Kala KA-TE EQ, Fender Fullerton Ukulele',
      'prac_boss_yamaha': 'Boss Katana 50/100/Mini, Roland CUBE 20GX, Yamaha THR10/THR30II',
      'prac_spark_fender': 'Fender Mustang/Champion/Frontman, Spark 40/MINI, Line 6 Spider V',
      'prac_marshall_blackstar': 'Marshall MG15/30, Blackstar ID:Core/Debut, Orange Crush, Peavey Rage, Laney, Sqoe',
      'prac_modelers': 'Line 6 Helix/HX Stomp, Neural DSP Quad Cortex, IK TONEX, Strymon Iridium',
      'combo_fender': 'Twin Reverb, Hot Rod Deluxe, Blues Jr, Princeton, Bassman',
      'combo_vox': 'Vox AC30 Custom, Vox AC15 Top Boost',
      'combo_marshall_orange': 'Marshall DSL40CR, Orange Crush/Rocker, Blackstar HT',
      'combo_roland': 'Roland JC-120 Jazz Chorus',
      'stack_marshall': 'JCM800, JCM900, Silver Jubilee, 1959 Plexi, Orange Tiny Terror',
      'stack_high_gain': 'Dual Rectifier, Peavey 6505, EVH 5150 III, Soldano SLO-100, ENGL Powerball',
      'aco_fishman_boss': 'Fishman Loudbox Mini/Artist, Boss Acoustic Singer',
      'aco_marshall_fender': 'Marshall AS50D, Fender Acoustasonic / Acoustic Junior',
      'bass_ampeg_fender': 'Ampeg SVT / Rocket Bass, Fender Rumble 40/100/500',
      'bass_markbass_darkglass': 'Little Mark IV, Darkglass Microtubes, Aguilar Tone Hammer',
      'util_eq': 'Boss GE-7 (7-Band), MXR 10-Band Graphic EQ',
      'util_multifx': 'Cuvave Cube Baby, NUX MG-300, Zoom G1X Four, Line 6 POD Express, Valeton GP',
    };

    return map[id] ?? fallback;
  }

  String get sharePresetTooltip {
    switch (language) {
      case AppLanguage.en:
        return 'Share rig sheet';
      case AppLanguage.de:
        return 'Rig-Setup teilen';
      case AppLanguage.fr:
        return 'Partager le preset';
      case AppLanguage.es:
        return 'Compartir preset';
      case AppLanguage.sr:
        return 'Podeli podešavanja';
    }
  }

  String get presetCopiedFeedback {
    switch (language) {
      case AppLanguage.en:
        return 'Rig preset copied to clipboard — ready to share!';
      case AppLanguage.de:
        return 'Rig-Preset in die Zwischenablage kopiert — bereit zum Teilen!';
      case AppLanguage.fr:
        return 'Preset copié dans le presse-papiers — prêt à partager !';
      case AppLanguage.es:
        return 'Preset copiado al portapapeles — ¡listo para compartir!';
      case AppLanguage.sr:
        return 'Podešavanja tona kopirana u clipboard — spremno za deljenje!';
    }
  }

  // --- TWEAK & SAVE + LIČNE BELEŠKE ---

  String get tweakHint {
    switch (language) {
      case AppLanguage.en:
        return 'Tap any knob or pedal LED to fine-tune';
      case AppLanguage.de:
        return 'Tippe auf einen Regler oder Pedal-LED zum Feinabstimmen';
      case AppLanguage.fr:
        return 'Touchez un potard ou la LED pour ajuster';
      case AppLanguage.es:
        return 'Toca cualquier perilla o LED para ajustar';
      case AppLanguage.sr:
        return 'Dodirni bilo koji potenciometar ili LED za fino podešavanje';
    }
  }

  String get personalNoteTitle {
    switch (language) {
      case AppLanguage.en:
        return 'PERSONAL NOTE';
      case AppLanguage.de:
        return 'PERSÖNLICHE NOTIZ';
      case AppLanguage.fr:
        return 'NOTE PERSONNELLE';
      case AppLanguage.es:
        return 'NOTA PERSONAL';
      case AppLanguage.sr:
        return 'LIČNA BELEŠKA';
    }
  }

  String get addPersonalNotePlaceholder {
    switch (language) {
      case AppLanguage.en:
        return 'Add a note (e.g. Capo 2nd fret, play on neck pickup)...';
      case AppLanguage.de:
        return 'Notiz hinzufügen (z. B. Kapo 2. Bund, Neck-Pickup)...';
      case AppLanguage.fr:
        return 'Ajouter une note (ex. Capo 2e case, micro manche)...';
      case AppLanguage.es:
        return 'Añadir una nota (ej. Cejilla traste 2, pastilla mástil)...';
      case AppLanguage.sr:
        return 'Dodaj belešku (npr. kapodaster 2. prag, neck pickup)...';
    }
  }

  String get editPersonalNoteTitle {
    switch (language) {
      case AppLanguage.en:
        return 'Personal Note';
      case AppLanguage.de:
        return 'Persönliche Notiz';
      case AppLanguage.fr:
        return 'Note personnelle';
      case AppLanguage.es:
        return 'Nota personal';
      case AppLanguage.sr:
        return 'Lična beleška';
    }
  }

  String get presetChangesSavedFeedback {
    switch (language) {
      case AppLanguage.en:
        return 'Changes saved to preset';
      case AppLanguage.de:
        return 'Änderungen im Preset gespeichert';
      case AppLanguage.fr:
        return 'Modifications enregistrées';
      case AppLanguage.es:
        return 'Cambios guardados en el preset';
      case AppLanguage.sr:
        return 'Izmene sačuvane u presetu';
    }
  }

  String get applyBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Apply';
      case AppLanguage.de:
        return 'Übernehmen';
      case AppLanguage.fr:
        return 'Appliquer';
      case AppLanguage.es:
        return 'Aplicar';
      case AppLanguage.sr:
        return 'Primeni';
    }
  }

  // --- BACKUP & RESTORE (JSON) ---

  String get backupRestoreTitle {
    switch (language) {
      case AppLanguage.en:
        return 'BACKUP & RESTORE';
      case AppLanguage.de:
        return 'BACKUP & WIEDERHERSTELLUNG';
      case AppLanguage.fr:
        return 'SAUVEGARDE & RESTAURATION';
      case AppLanguage.es:
        return 'COPIA Y RESTAURACIÓN';
      case AppLanguage.sr:
        return 'BACKUP & RESTORE';
    }
  }

  String backupSummary(int gearCount, int presetCount) {
    switch (language) {
      case AppLanguage.en:
        return '$gearCount gear items • $presetCount saved presets';
      case AppLanguage.de:
        return '$gearCount Geräte • $presetCount gespeicherte Presets';
      case AppLanguage.fr:
        return '$gearCount équipements • $presetCount presets enregistrés';
      case AppLanguage.es:
        return '$gearCount equipos • $presetCount presets guardados';
      case AppLanguage.sr:
        return '$gearCount uređaja • $presetCount sačuvanih preseta';
    }
  }

  String get exportJsonBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Export JSON';
      case AppLanguage.de:
        return 'JSON exportieren';
      case AppLanguage.fr:
        return 'Exporter JSON';
      case AppLanguage.es:
        return 'Exportar JSON';
      case AppLanguage.sr:
        return 'Export JSON';
    }
  }

  String get importJsonBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Import JSON';
      case AppLanguage.de:
        return 'JSON importieren';
      case AppLanguage.fr:
        return 'Importer JSON';
      case AppLanguage.es:
        return 'Importar JSON';
      case AppLanguage.sr:
        return 'Import JSON';
    }
  }

  String get backupCopiedFeedback {
    switch (language) {
      case AppLanguage.en:
        return 'Backup JSON copied to clipboard!';
      case AppLanguage.de:
        return 'Backup-JSON in die Zwischenablage kopiert!';
      case AppLanguage.fr:
        return 'Sauvegarde JSON copiée dans le presse-papiers !';
      case AppLanguage.es:
        return '¡Backup JSON copiado al portapapeles!';
      case AppLanguage.sr:
        return 'Backup JSON kopiran u clipboard!';
    }
  }

  String get importBackupDialogTitle {
    switch (language) {
      case AppLanguage.en:
        return 'Import Backup (JSON)';
      case AppLanguage.de:
        return 'Backup importieren (JSON)';
      case AppLanguage.fr:
        return 'Importer une sauvegarde (JSON)';
      case AppLanguage.es:
        return 'Importar copia (JSON)';
      case AppLanguage.sr:
        return 'Uvoz backup-a (JSON)';
    }
  }

  String get pasteFromClipboardBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Paste from clipboard';
      case AppLanguage.de:
        return 'Aus Zwischenablage einfügen';
      case AppLanguage.fr:
        return 'Coller du presse-papiers';
      case AppLanguage.es:
        return 'Pegar del portapapeles';
      case AppLanguage.sr:
        return 'Nalepi iz clipboard-a';
    }
  }

  String get importMergeBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Merge';
      case AppLanguage.de:
        return 'Zusammenführen';
      case AppLanguage.fr:
        return 'Fusionner';
      case AppLanguage.es:
        return 'Combinar';
      case AppLanguage.sr:
        return 'Spoji';
    }
  }

  String get importReplaceBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Replace All';
      case AppLanguage.de:
        return 'Alles ersetzen';
      case AppLanguage.fr:
        return 'Tout remplacer';
      case AppLanguage.es:
        return 'Reemplazar todo';
      case AppLanguage.sr:
        return 'Zameni sve';
    }
  }

  String get invalidBackupJsonError {
    switch (language) {
      case AppLanguage.en:
        return 'Invalid RigMaster backup JSON.';
      case AppLanguage.de:
        return 'Ungültiges RigMaster-Backup-JSON.';
      case AppLanguage.fr:
        return 'JSON de sauvegarde RigMaster invalide.';
      case AppLanguage.es:
        return 'JSON de copia de RigMaster inválido.';
      case AppLanguage.sr:
        return 'Neispravan RigMaster backup JSON.';
    }
  }

  String backupRestoredFeedback(int gearCount, int presetCount) {
    switch (language) {
      case AppLanguage.en:
        return 'Restored $gearCount gear items and $presetCount presets!';
      case AppLanguage.de:
        return '$gearCount Geräte und $presetCount Presets wiederhergestellt!';
      case AppLanguage.fr:
        return '$gearCount équipements et $presetCount presets restaurés !';
      case AppLanguage.es:
        return '¡$gearCount equipos y $presetCount presets restaurados!';
      case AppLanguage.sr:
        return 'Učitano $gearCount uređaja i $presetCount preseta!';
    }
  }

  // --- SETLISTS & GIG MODE ---

  String get savedTonesSegment {
    switch (language) {
      case AppLanguage.en:
        return 'Saved Tones';
      case AppLanguage.de:
        return 'Gespeicherte Töne';
      case AppLanguage.fr:
        return 'Sons enregistrés';
      case AppLanguage.es:
        return 'Tonos guardados';
      case AppLanguage.sr:
        return 'Sačuvani tonovi';
    }
  }

  String get setlistsSegment {
    switch (language) {
      case AppLanguage.en:
        return 'Setlists';
      case AppLanguage.de:
        return 'Setlists';
      case AppLanguage.fr:
        return 'Setlists';
      case AppLanguage.es:
        return 'Setlists';
      case AppLanguage.sr:
        return 'Setliste';
    }
  }

  String get newSetlistBtn {
    switch (language) {
      case AppLanguage.en:
        return 'New Setlist';
      case AppLanguage.de:
        return 'Neue Setlist';
      case AppLanguage.fr:
        return 'Nouvelle setlist';
      case AppLanguage.es:
        return 'Nueva setlist';
      case AppLanguage.sr:
        return 'Nova setlista';
    }
  }

  String get editSetlistTitle {
    switch (language) {
      case AppLanguage.en:
        return 'Edit Setlist';
      case AppLanguage.de:
        return 'Setlist bearbeiten';
      case AppLanguage.fr:
        return 'Modifier la setlist';
      case AppLanguage.es:
        return 'Editar setlist';
      case AppLanguage.sr:
        return 'Izmeni setlistu';
    }
  }

  String get setlistNameLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Setlist name (e.g. Friday Rehearsal, Club Gig)';
      case AppLanguage.de:
        return 'Setlist-Name (z. B. Probe Freitag, Club-Gig)';
      case AppLanguage.fr:
        return 'Nom de la setlist (ex. Répète vendredi, Concert)';
      case AppLanguage.es:
        return 'Nombre de la setlist (ej. Ensayo viernes, Concierto)';
      case AppLanguage.sr:
        return 'Naziv setliste (npr. Proba petak, Svirka klub)';
    }
  }

  String get setlistNotesLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Venue / notes (optional)';
      case AppLanguage.de:
        return 'Ort / Notizen (optional)';
      case AppLanguage.fr:
        return 'Lieu / notes (optionnel)';
      case AppLanguage.es:
        return 'Lugar / notas (opcional)';
      case AppLanguage.sr:
        return 'Mesto / napomene (opciono)';
    }
  }

  String get setlistSelectSongsLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Select & order songs';
      case AppLanguage.de:
        return 'Songs auswählen & sortieren';
      case AppLanguage.fr:
        return 'Sélectionner et ordonner les morceaux';
      case AppLanguage.es:
        return 'Seleccionar y ordenar canciones';
      case AppLanguage.sr:
        return 'Izaberi i poredaj pesme';
    }
  }

  String get noSetlistsYet {
    switch (language) {
      case AppLanguage.en:
        return 'No setlists yet. Group your saved songs for rehearsal or live gigs and launch Gig Mode!';
      case AppLanguage.de:
        return 'Noch keine Setlists. Gruppiere deine gespeicherten Songs für Proben oder Gigs und starte den Gig-Modus!';
      case AppLanguage.fr:
        return 'Aucune setlist pour le moment. Regroupez vos morceaux pour les répétitions ou concerts et lancez le Mode Scène !';
      case AppLanguage.es:
        return 'Aún no hay setlists. Agrupa tus canciones guardadas para ensayos o conciertos y abre el Modo Directo.';
      case AppLanguage.sr:
        return 'Još nemaš setliste. Grupiši sačuvane pesme za probu ili svirku i pokreni Gig Mode!';
    }
  }

  String get needSavedPresetsForSetlist {
    switch (language) {
      case AppLanguage.en:
        return 'Save at least one song preset first to build a setlist.';
      case AppLanguage.de:
        return 'Speichere zuerst mindestens einen Song-Preset, um eine Setlist zu erstellen.';
      case AppLanguage.fr:
        return 'Enregistrez d’abord au moins un preset de morceau pour créer une setlist.';
      case AppLanguage.es:
        return 'Guarda al menos un preset de canción primero para crear una setlist.';
      case AppLanguage.sr:
        return 'Sačuvaj bar jednu pesmu da bi napravio setlistu.';
    }
  }

  String setlistSongCount(int count) {
    switch (language) {
      case AppLanguage.en:
        return count == 1 ? '1 song' : '$count songs';
      case AppLanguage.de:
        return count == 1 ? '1 Song' : '$count Songs';
      case AppLanguage.fr:
        return count == 1 ? '1 morceau' : '$count morceaux';
      case AppLanguage.es:
        return count == 1 ? '1 canción' : '$count canciones';
      case AppLanguage.sr:
        if (count == 1) return '1 pesma';
        if (count >= 2 && count <= 4) return '$count pesme';
        return '$count pesama';
    }
  }

  String get launchGigModeBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Gig Mode';
      case AppLanguage.de:
        return 'Gig-Modus';
      case AppLanguage.fr:
        return 'Mode Scène';
      case AppLanguage.es:
        return 'Modo Directo';
      case AppLanguage.sr:
        return 'Gig Mode';
    }
  }

  String get gigModeTitle {
    switch (language) {
      case AppLanguage.en:
        return 'Gig Mode';
      case AppLanguage.de:
        return 'Gig-Modus';
      case AppLanguage.fr:
        return 'Mode Scène';
      case AppLanguage.es:
        return 'Modo Directo';
      case AppLanguage.sr:
        return 'Gig Mode';
    }
  }

  String get gigModePrevSong {
    switch (language) {
      case AppLanguage.en:
        return 'Previous';
      case AppLanguage.de:
        return 'Zurück';
      case AppLanguage.fr:
        return 'Précédent';
      case AppLanguage.es:
        return 'Anterior';
      case AppLanguage.sr:
        return 'Prethodna';
    }
  }

  String get gigModeNextSong {
    switch (language) {
      case AppLanguage.en:
        return 'Next';
      case AppLanguage.de:
        return 'Weiter';
      case AppLanguage.fr:
        return 'Suivant';
      case AppLanguage.es:
        return 'Siguiente';
      case AppLanguage.sr:
        return 'Sledeća';
    }
  }

  String get gigModeNextUpLabel {
    switch (language) {
      case AppLanguage.en:
        return 'NEXT UP';
      case AppLanguage.de:
        return 'ALS NÄCHSTES';
      case AppLanguage.fr:
        return 'À SUIVRE';
      case AppLanguage.es:
        return 'SIGUIENTE';
      case AppLanguage.sr:
        return 'SLEDEĆA';
    }
  }

  String get gigModeEndOfSet {
    switch (language) {
      case AppLanguage.en:
        return 'End of setlist';
      case AppLanguage.de:
        return 'Ende der Setlist';
      case AppLanguage.fr:
        return 'Fin de la setlist';
      case AppLanguage.es:
        return 'Fin de la setlist';
      case AppLanguage.sr:
        return 'Kraj setliste';
    }
  }

  String get gigModeOpenFullRig {
    switch (language) {
      case AppLanguage.en:
        return 'Full Knobs';
      case AppLanguage.de:
        return 'Alle Regler';
      case AppLanguage.fr:
        return 'Tous les réglages';
      case AppLanguage.es:
        return 'Controles completos';
      case AppLanguage.sr:
        return 'Svi potenciometri';
    }
  }

  String get deleteSetlistTitle {
    switch (language) {
      case AppLanguage.en:
        return 'Delete setlist?';
      case AppLanguage.de:
        return 'Setlist löschen?';
      case AppLanguage.fr:
        return 'Supprimer la setlist ?';
      case AppLanguage.es:
        return '¿Eliminar setlist?';
      case AppLanguage.sr:
        return 'Obrisati setlistu?';
    }
  }

  String deleteSetlistMessage(String name) {
    switch (language) {
      case AppLanguage.en:
        return 'Setlist "$name" will be removed. Your saved song presets remain untouched.';
      case AppLanguage.de:
        return 'Die Setlist "$name" wird entfernt. Deine gespeicherten Song-Presets bleiben erhalten.';
      case AppLanguage.fr:
        return 'La setlist "$name" sera supprimée. Vos presets de morceaux restent intacts.';
      case AppLanguage.es:
        return 'La setlist "$name" se eliminará. Tus presets guardados permanecerán intactos.';
      case AppLanguage.sr:
        return 'Setlista "$name" biće obrisana. Tvoji sačuvani preseti pesama ostaju sačuvani.';
    }
  }

  // --- VISUAL RIG CARD SHARE ---

  String get shareAsTextOption {
    switch (language) {
      case AppLanguage.en:
        return 'Share as Text';
      case AppLanguage.de:
        return 'Als Text teilen';
      case AppLanguage.fr:
        return 'Partager en texte';
      case AppLanguage.es:
        return 'Compartir como texto';
      case AppLanguage.sr:
        return 'Podeli kao tekst';
    }
  }

  String get shareAsRigCardOption {
    switch (language) {
      case AppLanguage.en:
        return 'Share Rig Card (Image)';
      case AppLanguage.de:
        return 'Rig-Karte teilen (Bild)';
      case AppLanguage.fr:
        return 'Partager Carte Rig (Image)';
      case AppLanguage.es:
        return 'Compartir Tarjeta Rig (Imagen)';
      case AppLanguage.sr:
        return 'Podeli Rig Karticu (Slika)';
    }
  }

  String get rigCardPreviewTitle {
    switch (language) {
      case AppLanguage.en:
        return 'Rig Card Preview';
      case AppLanguage.de:
        return 'Rig-Karten-Vorschau';
      case AppLanguage.fr:
        return 'Aperçu de la Carte Rig';
      case AppLanguage.es:
        return 'Vista previa de Tarjeta Rig';
      case AppLanguage.sr:
        return 'Pregled Rig Kartice';
    }
  }

  String get shareImageNowBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Share PNG Image';
      case AppLanguage.de:
        return 'PNG-Bild teilen';
      case AppLanguage.fr:
        return 'Partager l’image PNG';
      case AppLanguage.es:
        return 'Compartir imagen PNG';
      case AppLanguage.sr:
        return 'Podeli PNG sliku';
    }
  }

  String get rigCardFooterCaption {
    switch (language) {
      case AppLanguage.en:
        return 'Dialed with RigMaster';
      case AppLanguage.de:
        return 'Eingestellt mit RigMaster';
      case AppLanguage.fr:
        return 'Réglé avec RigMaster';
      case AppLanguage.es:
        return 'Ajustado con RigMaster';
      case AppLanguage.sr:
        return 'Podešeno u RigMaster aplikaciji';
    }
  }

  // --- REGIONAL STORE PARTNERS & SHOP LINKS ---

  String get upgradeToneCardTitle {
    switch (language) {
      case AppLanguage.en:
        return 'Complete Your Tone';
      case AppLanguage.de:
        return 'Perfektioniere deinen Sound';
      case AppLanguage.fr:
        return 'Complétez votre son';
      case AppLanguage.es:
        return 'Completa tu tono';
      case AppLanguage.sr:
        return 'Upotpuni svoj ton';
    }
  }

  String upgradeToneCardSubtitle(String storeName) {
    switch (language) {
      case AppLanguage.en:
        return 'Want an even closer tone for this song? Check matching guitars, amps & pedals at $storeName.';
      case AppLanguage.de:
        return 'Noch näher am Original-Sound? Passende Gitarren, Amps & Pedale bei $storeName ansehen.';
      case AppLanguage.fr:
        return 'Envie d’un son encore plus fidèle ? Voir guitares, amplis et pédales adaptés chez $storeName.';
      case AppLanguage.es:
        return '¿Quieres un tono aún más fiel? Mira guitarras, amplis y pedales recomendados en $storeName.';
      case AppLanguage.sr:
        return 'Želiš još verniji ton za ovu pesmu? Pogledaj preporučene gitare, pojačala i pedale u $storeName.';
    }
  }

  String viewInStoreBtn(String storeName) {
    switch (language) {
      case AppLanguage.en:
        return 'View at $storeName';
      case AppLanguage.de:
        return 'Bei $storeName ansehen';
      case AppLanguage.fr:
        return 'Voir chez $storeName';
      case AppLanguage.es:
        return 'Ver en $storeName';
      case AppLanguage.sr:
        return 'Pogledaj u $storeName';
    }
  }

  String get checkPriceShortLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Check price';
      case AppLanguage.de:
        return 'Preis prüfen';
      case AppLanguage.fr:
        return 'Voir le prix';
      case AppLanguage.es:
        return 'Ver precio';
      case AppLanguage.sr:
        return 'Pogledaj cenu';
    }
  }

  String couponCopiedFeedback(String code) {
    switch (language) {
      case AppLanguage.en:
        return 'Coupon code "$code" copied!';
      case AppLanguage.de:
        return 'Gutscheincode "$code" kopiert!';
      case AppLanguage.fr:
        return 'Code promo "$code" copié !';
      case AppLanguage.es:
        return '¡Código "$code" copiado!';
      case AppLanguage.sr:
        return 'Kupon kod "$code" je kopiran!';
    }
  }

  String get storePartnerRegionTitle {
    switch (language) {
      case AppLanguage.en:
        return 'Music Store Region';
      case AppLanguage.de:
        return 'Musikgeschäft-Region';
      case AppLanguage.fr:
        return 'Région du magasin';
      case AppLanguage.es:
        return 'Región de tienda';
      case AppLanguage.sr:
        return 'Tržište prodavnice opreme';
    }
  }

  String storePartnerActiveLabel(String storeName) {
    switch (language) {
      case AppLanguage.en:
        return 'Active store: $storeName';
      case AppLanguage.de:
        return 'Aktiver Shop: $storeName';
      case AppLanguage.fr:
        return 'Magasin actif : $storeName';
      case AppLanguage.es:
        return 'Tienda activa: $storeName';
      case AppLanguage.sr:
        return 'Aktivna prodavnica: $storeName';
    }
  }

  String get marketAutoLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Auto';
      case AppLanguage.de:
        return 'Auto';
      case AppLanguage.fr:
        return 'Auto';
      case AppLanguage.es:
        return 'Auto';
      case AppLanguage.sr:
        return 'Auto';
    }
  }

  // --- GEAR AVAILABILITY & PER-QUERY SELECTION ---

  String get gearDisabledBadge {
    switch (language) {
      case AppLanguage.en:
        return 'Disabled';
      case AppLanguage.de:
        return 'Deaktiviert';
      case AppLanguage.fr:
        return 'Désactivé';
      case AppLanguage.es:
        return 'Desactivado';
      case AppLanguage.sr:
        return 'Isključeno';
    }
  }

  String get gearDisableTooltip {
    switch (language) {
      case AppLanguage.en:
        return 'Temporarily disable';
      case AppLanguage.de:
        return 'Vorübergehend deaktivieren';
      case AppLanguage.fr:
        return 'Désactiver temporairement';
      case AppLanguage.es:
        return 'Desactivar temporalmente';
      case AppLanguage.sr:
        return 'Privremeno isključi';
    }
  }

  String get gearEnableBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Enable';
      case AppLanguage.de:
        return 'Aktivieren';
      case AppLanguage.fr:
        return 'Activer';
      case AppLanguage.es:
        return 'Activar';
      case AppLanguage.sr:
        return 'Uključi';
    }
  }

  String get disableGearDialogTitle {
    switch (language) {
      case AppLanguage.en:
        return 'Temporarily disable gear';
      case AppLanguage.de:
        return 'Equipment vorübergehend deaktivieren';
      case AppLanguage.fr:
        return 'Désactiver temporairement';
      case AppLanguage.es:
        return 'Desactivar equipo temporalmente';
      case AppLanguage.sr:
        return 'Privremeno isključi opremu';
    }
  }

  String disableGearDialogMessage(String gearName) {
    switch (language) {
      case AppLanguage.en:
        return '"$gearName" won\'t be included when dialing tones until you enable it again.';
      case AppLanguage.de:
        return '„$gearName“ wird beim Einstellen von Sounds nicht berücksichtigt, bis es wieder aktiviert wird.';
      case AppLanguage.fr:
        return '« $gearName » ne sera pas inclus dans les réglages tant qu’il ne sera pas réactivé.';
      case AppLanguage.es:
        return '"$gearName" no se incluirá al generar tonos hasta que lo vuelvas a activar.';
      case AppLanguage.sr:
        return '„$gearName“ neće biti uključena u predloge tona dok je ponovo ne uključiš.';
    }
  }

  String get gearUnavailableNoteLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Note (optional)';
      case AppLanguage.de:
        return 'Notiz (optional)';
      case AppLanguage.fr:
        return 'Note (facultatif)';
      case AppLanguage.es:
        return 'Nota (opcional)';
      case AppLanguage.sr:
        return 'Napomena (opciono)';
    }
  }

  String get gearUnavailableNoteHint {
    switch (language) {
      case AppLanguage.en:
        return 'e.g. In for repair, lent to a friend...';
      case AppLanguage.de:
        return 'z. B. In Reparatur, verliehen...';
      case AppLanguage.fr:
        return 'ex. En réparation, prêté à un ami...';
      case AppLanguage.es:
        return 'ej. En reparación, prestado a un amigo...';
      case AppLanguage.sr:
        return 'npr. Na popravci, pozajmio Marku...';
    }
  }

  String get disableGearConfirmBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Disable';
      case AppLanguage.de:
        return 'Deaktivieren';
      case AppLanguage.fr:
        return 'Désactiver';
      case AppLanguage.es:
        return 'Desactivar';
      case AppLanguage.sr:
        return 'Isključi';
    }
  }

  String get editNoteTooltip {
    switch (language) {
      case AppLanguage.en:
        return 'Edit note';
      case AppLanguage.de:
        return 'Notiz bearbeiten';
      case AppLanguage.fr:
        return 'Modifier la note';
      case AppLanguage.es:
        return 'Editar nota';
      case AppLanguage.sr:
        return 'Izmeni napomenu';
    }
  }

  String get gearAvailableForDialerLabel {
    switch (language) {
      case AppLanguage.en:
        return 'Available for tone dialing';
      case AppLanguage.de:
        return 'Für Ton-Finder verfügbar';
      case AppLanguage.fr:
        return 'Disponible pour le générateur';
      case AppLanguage.es:
        return 'Disponible para generar tonos';
      case AppLanguage.sr:
        return 'Dostupno za predlog tona';
    }
  }

  String get gearAvailableForDialerSubtitle {
    switch (language) {
      case AppLanguage.en:
        return 'Disabled gear is excluded from tone queries';
      case AppLanguage.de:
        return 'Deaktiviertes Equipment wird bei Anfragen ausgeschlossen';
      case AppLanguage.fr:
        return 'Le matériel désactivé est exclu des requêtes';
      case AppLanguage.es:
        return 'El equipo desactivado se excluye de las consultas';
      case AppLanguage.sr:
        return 'Isključena oprema se ne šalje u upitu za ton';
    }
  }

  String gearDisabledCountLabel(int count) {
    switch (language) {
      case AppLanguage.en:
        return '$count disabled';
      case AppLanguage.de:
        return '$count deaktiviert';
      case AppLanguage.fr:
        return '$count désactivé(s)';
      case AppLanguage.es:
        return '$count desactivado(s)';
      case AppLanguage.sr:
        return '$count isključeno';
    }
  }

  String get allGearDisabledWarning {
    switch (language) {
      case AppLanguage.en:
        return 'All your gear is currently disabled. Re-enable items in "My Gear".';
      case AppLanguage.de:
        return 'Dein gesamtes Equipment ist deaktiviert. Aktiviere es wieder unter „Mein Equipment“.';
      case AppLanguage.fr:
        return 'Tout votre matériel est désactivé. Réactivez-le dans « Mon matériel ».';
      case AppLanguage.es:
        return 'Todo tu equipo está desactivado. Reactívalo en "Mi equipo".';
      case AppLanguage.sr:
        return 'Sva oprema je trenutno isključena. Uključi opremu u "Moja oprema".';
    }
  }

  String get needSelectedGuitarAndAmpError {
    switch (language) {
      case AppLanguage.en:
        return 'Select at least one active guitar and one amp (or an acoustic instrument) for this query.';
      case AppLanguage.de:
        return 'Wähle mindestens eine aktive Gitarre und einen Verstärker (oder ein Akustikinstrument) für diese Anfrage.';
      case AppLanguage.fr:
        return 'Sélectionnez au moins une guitare et un ampli actifs (ou un instrument acoustique) pour cette requête.';
      case AppLanguage.es:
        return 'Selecciona al menos una guitarra y un amplificador activos (o un instrumento acústico) para esta consulta.';
      case AppLanguage.sr:
        return 'Izaberi bar jednu aktivnu gitaru i jedno pojačalo (ili akustični instrument) za ovaj upit.';
    }
  }

  String queryGearAllActiveLabel(int count) {
    switch (language) {
      case AppLanguage.en:
        return 'All active gear ($count)';
      case AppLanguage.de:
        return 'Gesamtes aktives Equipment ($count)';
      case AppLanguage.fr:
        return 'Tout le matériel actif ($count)';
      case AppLanguage.es:
        return 'Todo el equipo activo ($count)';
      case AppLanguage.sr:
        return 'Sva aktivna oprema ($count)';
    }
  }

  String queryGearCustomLabel(int selected, int total) {
    switch (language) {
      case AppLanguage.en:
        return 'For this query: $selected of $total';
      case AppLanguage.de:
        return 'Für diese Anfrage: $selected von $total';
      case AppLanguage.fr:
        return 'Pour cette requête : $selected sur $total';
      case AppLanguage.es:
        return 'Para esta consulta: $selected de $total';
      case AppLanguage.sr:
        return 'Za ovaj upit: $selected od $total';
    }
  }

  String get queryGearChooseBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Choose';
      case AppLanguage.de:
        return 'Wählen';
      case AppLanguage.fr:
        return 'Choisir';
      case AppLanguage.es:
        return 'Elegir';
      case AppLanguage.sr:
        return 'Izaberi';
    }
  }

  String get queryGearResetBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Reset';
      case AppLanguage.de:
        return 'Reset';
      case AppLanguage.fr:
        return 'Réinit.';
      case AppLanguage.es:
        return 'Reset';
      case AppLanguage.sr:
        return 'Reset';
    }
  }

  String get queryGearPickerTitle {
    switch (language) {
      case AppLanguage.en:
        return 'Gear for this query';
      case AppLanguage.de:
        return 'Equipment für diese Anfrage';
      case AppLanguage.fr:
        return 'Matériel pour cette requête';
      case AppLanguage.es:
        return 'Equipo para esta consulta';
      case AppLanguage.sr:
        return 'Oprema za ovaj upit';
    }
  }

  String get queryGearPickerSubtitle {
    switch (language) {
      case AppLanguage.en:
        return 'Pick what you have with you right now. Does not change your "My Gear" settings.';
      case AppLanguage.de:
        return 'Wähle aus, was du gerade dabei hast. Ändert nicht deine Einstellungen unter „Mein Equipment“.';
      case AppLanguage.fr:
        return 'Choisissez ce que vous avez sous la main. Ne modifie pas vos réglages dans « Mon matériel ».';
      case AppLanguage.es:
        return 'Elige lo que tienes a mano ahora mismo. No cambia tu configuración en "Mi equipo".';
      case AppLanguage.sr:
        return 'Izaberi šta trenutno imaš pri ruci. Ne menja tvoja podešavanja u "Moja oprema".';
    }
  }

  String get selectAllBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Select all';
      case AppLanguage.de:
        return 'Alle wählen';
      case AppLanguage.fr:
        return 'Tout choisir';
      case AppLanguage.es:
        return 'Elegir todo';
      case AppLanguage.sr:
        return 'Izaberi sve';
    }
  }

  String applySelectionBtn(int selected, int total) {
    switch (language) {
      case AppLanguage.en:
        return 'Apply selection ($selected/$total)';
      case AppLanguage.de:
        return 'Auswahl anwenden ($selected/$total)';
      case AppLanguage.fr:
        return 'Appliquer ($selected/$total)';
      case AppLanguage.es:
        return 'Aplicar selección ($selected/$total)';
      case AppLanguage.sr:
        return 'Primeni izbor ($selected/$total)';
    }
  }

  String disabledInMyGearTitle(int count) {
    switch (language) {
      case AppLanguage.en:
        return 'Disabled in "My Gear" ($count)';
      case AppLanguage.de:
        return 'In „Mein Equipment“ deaktiviert ($count)';
      case AppLanguage.fr:
        return 'Désactivé dans « Mon matériel » ($count)';
      case AppLanguage.es:
        return 'Desactivado en "Mi equipo" ($count)';
      case AppLanguage.sr:
        return 'Isključeno u "Moja oprema" ($count)';
    }
  }

  String get disabledInMyGearHint {
    switch (language) {
      case AppLanguage.en:
        return 'Temporarily disabled gear can only be re-enabled in "My Gear".';
      case AppLanguage.de:
        return 'Vorübergehend deaktiviertes Equipment kann nur unter „Mein Equipment“ wieder aktiviert werden.';
      case AppLanguage.fr:
        return 'Le matériel désactivé temporairement ne peut être réactivé que dans « Mon matériel ».';
      case AppLanguage.es:
        return 'El equipo desactivado temporalmente solo puede reactivarse en "Mi equipo".';
      case AppLanguage.sr:
        return 'Privremeno isključenu opremu možeš ponovo uključiti samo u "Moja oprema".';
    }
  }

  String get manageInMyGearBtn {
    switch (language) {
      case AppLanguage.en:
        return 'Open My Gear';
      case AppLanguage.de:
        return 'Mein Equipment öffnen';
      case AppLanguage.fr:
        return 'Ouvrir Mon matériel';
      case AppLanguage.es:
        return 'Abrir Mi equipo';
      case AppLanguage.sr:
        return 'Otvori Moja oprema';
    }
  }

  String get enterSongOrArtistError {
    switch (language) {
      case AppLanguage.en:
        return 'Enter a song title, artist, or desired tone style.';
      case AppLanguage.de:
        return 'Gib einen Songtitel, Künstler oder gewünschten Sound-Stil ein.';
      case AppLanguage.fr:
        return 'Saisissez un titre de chanson, un artiste ou un style de son.';
      case AppLanguage.es:
        return 'Introduce el nombre de una canción, artista o estilo de tono.';
      case AppLanguage.sr:
        return 'Unesi naziv pesme, izvođača ili željeni stil zvuka.';
    }
  }

  String get enterBrandAndModelError {
    switch (language) {
      case AppLanguage.en:
        return 'Enter a brand and model name (e.g. Kramer Assault FR).';
      case AppLanguage.de:
        return 'Gib Marke und Modell ein (z.B. Kramer Assault FR).';
      case AppLanguage.fr:
        return 'Saisissez une marque et un modèle (ex. Kramer Assault FR).';
      case AppLanguage.es:
        return 'Introduce una marca y un modelo (ej. Kramer Assault FR).';
      case AppLanguage.sr:
        return 'Unesi naziv marke i modela (npr. Kramer Assault FR).';
    }
  }

  String get enterBrandOrModelForAiHint {
    switch (language) {
      case AppLanguage.en:
        return 'Enter a brand or model name (e.g. Musima Euro Classic or Kramer Assault) and tap AI Identify.';
      case AppLanguage.de:
        return 'Gib eine Marke oder ein Modell ein (z.B. Musima Euro Classic oder Kramer Assault) und tippe auf KI-Erkennung.';
      case AppLanguage.fr:
        return 'Saisissez une marque ou un modèle (ex. Musima Euro Classic ou Kramer Assault), puis appuyez sur Identifier par IA.';
      case AppLanguage.es:
        return 'Introduce una marca o modelo (ej. Musima Euro Classic o Kramer Assault) y pulsa Identificar con IA.';
      case AppLanguage.sr:
        return 'Upiši naziv marke ili modela (npr. Musima Euro Classic ili Kramer Assault) pa klikni na AI Prepoznaj.';
    }
  }

  String gearAddedNotification(String gearName) {
    switch (language) {
      case AppLanguage.en:
        return '$gearName was successfully added to your gear!';
      case AppLanguage.de:
        return '$gearName wurde erfolgreich zu deinem Equipment hinzugefügt!';
      case AppLanguage.fr:
        return '$gearName a bien été ajouté à votre matériel !';
      case AppLanguage.es:
        return '¡$gearName se añadió correctamente a tu equipo!';
      case AppLanguage.sr:
        return '$gearName je uspešno dodat u opremu!';
    }
  }
}
