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
      ValueNotifier<AppLanguage>(AppLanguage.sr);

  AppLanguage get language => currentLanguage.value;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCode = prefs.getString(_prefKey);
    if (savedCode != null) {
      for (final l in AppLanguage.values) {
        if (l.code == savedCode) {
          currentLanguage.value = l;
          break;
        }
      }
    }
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
  String get addGuitarAndAmpFirst {
    switch (language) {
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
}
