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
}
