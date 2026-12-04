import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../models/gear_item.dart';
import '../theme.dart';

/// Stilizovana vektorska silueta za vrste i podtipove instrumenata, pojačala i pedala
/// u Koraku 1 i Koraku 2 čarobnjaka (Wizard-a).
class GearSilhouetteIcon extends StatelessWidget {
  const GearSilhouetteIcon({
    super.key,
    required this.id,
    this.category,
    this.size = 48,
    this.showContainer = true,
  });

  /// ID vrste (`GearWizardType.id`) ili podtipa (`GearWizardSubtype.id`).
  final String id;
  final GearCategory? category;
  final double size;
  final bool showContainer;

  Color _accentForId() {
    // Specifične boje po tipu za bolju vizuelnu prepoznatljivost
    if (id.startsWith('aco') ||
        id.startsWith('acoustic_unplugged') ||
        id.startsWith('cls_acoustic') ||
        id == 'classical_guitar' ||
        id == 'uke_aco' ||
        id == 'ukulele_inst') {
      return const Color(0xFFFBBF24); // Topla boja drveta / smreke
    }
    if (id.startsWith('eaco') ||
        id == 'acoustic_electro' ||
        id == 'cls_electro' ||
        id == 'uke_elec') {
      return const Color(0xFF2DD4BF); // Tirkizno-zlatna za ozvučene akustične
    }
    if (id.startsWith('bass_') || id == 'bass_guitar') {
      return const Color(0xFF38BDF8); // Duboka plavo-cijan za bas
    }
    if (id == 'lp' || id == 'hollow') {
      return const Color(0xFFFB923C); // Sunburst narandžasto-zlatna
    }
    if (id == 'sg_doublecut') {
      return const Color(0xFFF43F5E); // Cherry crvena za SG
    }
    if (id == 'superstrat_metal') {
      return const Color(0xFFA855F7); // Ljubičasto-cijan za Metal Superstrat
    }
    if (id.startsWith('amp_acoustic') || id.startsWith('aco_fishman') || id.startsWith('aco_marshall')) {
      return const Color(0xFF34D399); // Prirodna akustična zeleno-zlatna
    }
    if (id.startsWith('pdl_mod') || id.startsWith('mod_') || id.startsWith('pdl_delay') || id.startsWith('time_')) {
      return RigColors.fxBlue;
    }
    if (id.startsWith('pdl_od') || id.startsWith('od_')) {
      return RigColors.ledGreen;
    }

    switch (category) {
      case GearCategory.guitar:
        return RigColors.guitarCyan;
      case GearCategory.amp:
        return RigColors.ampGold;
      case GearCategory.pedal:
        return RigColors.pedalCrimson;
      case null:
        return RigColors.amberLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accentForId();
    final painterWidget = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GearSilhouettePainter(
          id: id,
          accent: accent,
        ),
      ),
    );

    if (!showContainer) return painterWidget;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.16),
            RigColors.bgSurface,
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.26),
        border: Border.all(
          color: accent.withValues(alpha: 0.38),
          width: 1.1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(size * 0.06),
        child: CustomPaint(
          painter: _GearSilhouettePainter(
            id: id,
            accent: accent,
          ),
        ),
      ),
    );
  }
}

class _GearSilhouettePainter extends CustomPainter {
  _GearSilhouettePainter({
    required this.id,
    required this.accent,
  });

  final String id;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    // Normalizovan koordinatni sistem 48x48
    canvas.scale(size.width / 48.0, size.height / 48.0);

    final fillPaint = Paint()
      ..color = accent.withValues(alpha: 0.24)
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final detailPaint = Paint()
      ..color = RigColors.textPrimary.withValues(alpha: 0.88)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round;

    final detailFill = Paint()
      ..color = RigColors.textPrimary.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    switch (id) {
      // =======================================================================
      // 1. INSTRUMENTI (KORAK 1 i KORAK 2)
      // =======================================================================
      case 'el_guitar':
      case 'strat':
        _drawRotatedGuitar(canvas, () {
          _drawStratBody(canvas, fillPaint, strokePaint, detailPaint, detailFill);
        });
      case 'tele':
        _drawRotatedGuitar(canvas, () {
          _drawTeleBody(canvas, fillPaint, strokePaint, detailPaint, detailFill);
        });
      case 'lp':
        _drawRotatedGuitar(canvas, () {
          _drawLesPaulBody(canvas, fillPaint, strokePaint, detailPaint, detailFill);
        });
      case 'sg_doublecut':
        _drawRotatedGuitar(canvas, () {
          _drawSgBody(canvas, fillPaint, strokePaint, detailPaint, detailFill);
        });
      case 'superstrat_metal':
        _drawRotatedGuitar(canvas, () {
          _drawSuperstratBody(canvas, fillPaint, strokePaint, detailPaint, detailFill);
        });
      case 'offset':
        _drawRotatedGuitar(canvas, () {
          _drawOffsetBody(canvas, fillPaint, strokePaint, detailPaint, detailFill);
        });
      case 'hollow':
        _drawRotatedGuitar(canvas, () {
          _drawHollowBody(canvas, fillPaint, strokePaint, detailPaint, detailFill);
        });
      case 'acoustic_unplugged':
      case 'aco_dread':
        _drawRotatedGuitar(canvas, () {
          _drawAcousticDreadnought(canvas, fillPaint, strokePaint, detailPaint, detailFill, cutaway: false, hasEq: false);
        });
      case 'aco_concert':
        _drawRotatedGuitar(canvas, () {
          _drawAcousticConcert(canvas, fillPaint, strokePaint, detailPaint, detailFill, cutaway: false, hasEq: false);
        });
      case 'aco_jumbo_12':
        _drawRotatedGuitar(canvas, () {
          _drawAcousticJumbo12(canvas, fillPaint, strokePaint, detailPaint, detailFill);
        });
      case 'acoustic_electro':
      case 'eaco_cutaway':
        _drawRotatedGuitar(canvas, () {
          _drawAcousticDreadnought(canvas, fillPaint, strokePaint, detailPaint, detailFill, cutaway: true, hasEq: true);
        });
      case 'eaco_auditorium':
        _drawRotatedGuitar(canvas, () {
          _drawAcousticConcert(canvas, fillPaint, strokePaint, detailPaint, detailFill, cutaway: true, hasEq: true);
        });
      case 'classical_guitar':
      case 'cls_acoustic':
        _drawRotatedGuitar(canvas, () {
          _drawClassicalGuitar(canvas, fillPaint, strokePaint, detailPaint, detailFill, cutaway: false, hasEq: false);
        });
      case 'cls_electro':
        _drawRotatedGuitar(canvas, () {
          _drawClassicalGuitar(canvas, fillPaint, strokePaint, detailPaint, detailFill, cutaway: true, hasEq: true);
        });
      case 'bass_guitar':
      case 'bass_p_pj':
        _drawRotatedGuitar(canvas, () {
          _drawPrecisionBass(canvas, fillPaint, strokePaint, detailPaint, detailFill);
        });
      case 'bass_jazz':
        _drawRotatedGuitar(canvas, () {
          _drawJazzBass(canvas, fillPaint, strokePaint, detailPaint, detailFill);
        });
      case 'bass_modern':
        _drawRotatedGuitar(canvas, () {
          _drawModernBass(canvas, fillPaint, strokePaint, detailPaint, detailFill);
        });
      case 'ukulele_inst':
      case 'uke_aco':
        _drawRotatedGuitar(canvas, () {
          _drawUkulele(canvas, fillPaint, strokePaint, detailPaint, detailFill, hasEq: false);
        });
      case 'uke_elec':
        _drawRotatedGuitar(canvas, () {
          _drawUkulele(canvas, fillPaint, strokePaint, detailPaint, detailFill, hasEq: true);
        });

      // =======================================================================
      // 2. POJAČALA (KORAK 1 i KORAK 2)
      // =======================================================================
      case 'amp_practice_modeling':
      case 'prac_boss_yamaha':
      case 'prac_marshall_blackstar':
        _drawPracticeAmp(canvas, fillPaint, strokePaint, detailPaint, detailFill, wirelessWave: false);
      case 'prac_spark_fender':
      case 'prac_modelers':
        _drawPracticeAmp(canvas, fillPaint, strokePaint, detailPaint, detailFill, wirelessWave: true);
      case 'amp_combo_stage':
      case 'combo_fender':
        _drawComboAmp(canvas, fillPaint, strokePaint, detailPaint, detailFill, style: 'fender');
      case 'combo_vox':
        _drawComboAmp(canvas, fillPaint, strokePaint, detailPaint, detailFill, style: 'vox');
      case 'combo_marshall_orange':
        _drawComboAmp(canvas, fillPaint, strokePaint, detailPaint, detailFill, style: 'marshall');
      case 'combo_roland':
        _drawComboAmp(canvas, fillPaint, strokePaint, detailPaint, detailFill, style: 'stereo');
      case 'amp_head_cabinet':
      case 'stack_marshall':
        _drawStackAmp(canvas, fillPaint, strokePaint, detailPaint, detailFill, highGain: false);
      case 'stack_high_gain':
        _drawStackAmp(canvas, fillPaint, strokePaint, detailPaint, detailFill, highGain: true);
      case 'amp_acoustic_cat':
      case 'aco_fishman_boss':
      case 'aco_marshall_fender':
        _drawAcousticAmp(canvas, fillPaint, strokePaint, detailPaint, detailFill);
      case 'amp_bass_cat':
      case 'bass_ampeg_fender':
        _drawBassAmp(canvas, fillPaint, strokePaint, detailPaint, detailFill, yellowCones: false);
      case 'bass_markbass_aguilar':
        _drawBassAmp(canvas, fillPaint, strokePaint, detailPaint, detailFill, yellowCones: true);

      // =======================================================================
      // 3. PEDALE (KORAK 1 i KORAK 2)
      // =======================================================================
      case 'pdl_od_boost':
      case 'od_screamer':
        _drawStompboxPedal(canvas, fillPaint, strokePaint, detailPaint, detailFill, mode: 'overdrive');
      case 'od_transparent':
        _drawStompboxPedal(canvas, fillPaint, strokePaint, detailPaint, detailFill, mode: 'transparent');
      case 'od_booster':
        _drawStompboxPedal(canvas, fillPaint, strokePaint, detailPaint, detailFill, mode: 'boost');
      case 'pdl_distortion':
      case 'dist_classic':
        _drawStompboxPedal(canvas, fillPaint, strokePaint, detailPaint, detailFill, mode: 'distortion');
      case 'dist_metal':
        _drawStompboxPedal(canvas, fillPaint, strokePaint, detailPaint, detailFill, mode: 'metal');
      case 'pdl_fuzz_cat':
      case 'fuzz_all':
        _drawStompboxPedal(canvas, fillPaint, strokePaint, detailPaint, detailFill, mode: 'fuzz');
      case 'pdl_modulation':
      case 'mod_chorus_sub':
      case 'mod_phase_flange_trem':
        _drawStompboxPedal(canvas, fillPaint, strokePaint, detailPaint, detailFill, mode: 'modulation');
      case 'pdl_delay_reverb':
      case 'time_delay':
      case 'time_reverb':
        _drawStompboxPedal(canvas, fillPaint, strokePaint, detailPaint, detailFill, mode: 'delay');
      case 'pdl_dyn_utility':
      case 'util_wah_pitch':
        _drawWahPedal(canvas, fillPaint, strokePaint, detailPaint, detailFill);
      case 'util_comp_gate':
      case 'util_eq':
        _drawStompboxPedal(canvas, fillPaint, strokePaint, detailPaint, detailFill, mode: 'compressor');
      case 'util_di_preamp':
      case 'util_multifx':
        _drawDiPreampPedal(canvas, fillPaint, strokePaint, detailPaint, detailFill);
      default:
        _drawRotatedGuitar(canvas, () {
          _drawStratBody(canvas, fillPaint, strokePaint, detailPaint, detailFill);
        });
    }

    canvas.restore();
  }

  void _drawRotatedGuitar(Canvas canvas, VoidCallback drawFn) {
    canvas.save();
    canvas.translate(24, 24);
    canvas.rotate(34 * math.pi / 180);
    drawFn();
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // POMOĆNE METODE ZA VRAT I GLAVU GITARE
  // ---------------------------------------------------------------------------
  void _drawNeckAndHeadstock(
    Canvas canvas,
    Paint strokePaint,
    Paint detailPaint, {
    double neckTop = -15.5,
    double neckBottom = 2.0,
    double neckWidth = 3.2,
    String headStyle = 'fender6', // fender6, tele, gibson3x3, pointed, slotted, bass4, uke
  }) {
    final halfW = neckWidth / 2;
    final neckRect = Rect.fromLTRB(-halfW, neckTop, halfW, neckBottom);
    canvas.drawRect(
      neckRect,
      Paint()
        ..color = RigColors.bgElevated
        ..style = PaintingStyle.fill,
    );
    canvas.drawRect(neckRect, strokePaint..strokeWidth = 1.4);

    // Glava (Headstock)
    final headPath = Path();
    if (headStyle == 'fender6' || headStyle == 'tele') {
      final bulge = headStyle == 'fender6' ? 3.2 : 2.1;
      headPath.moveTo(-halfW, neckTop);
      headPath.lineTo(-halfW - bulge, neckTop - 4.5);
      headPath.quadraticBezierTo(-halfW - bulge, neckTop - 7.5, 0, neckTop - 7.2);
      headPath.lineTo(halfW, neckTop - 5.5);
      headPath.lineTo(halfW, neckTop);
      headPath.close();
    } else if (headStyle == 'pointed') {
      headPath.moveTo(-halfW, neckTop);
      headPath.lineTo(-halfW - 2.6, neckTop - 6.5);
      headPath.lineTo(halfW + 0.8, neckTop - 8.2);
      headPath.lineTo(halfW, neckTop);
      headPath.close();
    } else if (headStyle == 'bass4') {
      headPath.moveTo(-halfW, neckTop);
      headPath.lineTo(-halfW - 3.6, neckTop - 5.0);
      headPath.quadraticBezierTo(-halfW - 3.4, neckTop - 8.5, 0.5, neckTop - 8.0);
      headPath.lineTo(halfW, neckTop - 5.5);
      headPath.lineTo(halfW, neckTop);
      headPath.close();
      // 4 čivije sa leve strane
      for (var i = 0; i < 4; i++) {
        final py = neckTop - 2.0 - i * 1.45;
        canvas.drawCircle(Offset(-halfW - 4.2, py), 0.75, detailPaint);
      }
    } else if (headStyle == 'slotted') {
      // Klasična glava sa dva proreza
      final hRect = RRect.fromRectAndRadius(
        Rect.fromLTRB(-halfW - 1.3, neckTop - 6.8, halfW + 1.3, neckTop),
        const Radius.circular(1.4),
      );
      canvas.drawRRect(hRect, strokePaint);
      // Dva vertikalna proreza
      canvas.drawLine(Offset(-1.0, neckTop - 5.5), Offset(-1.0, neckTop - 1.2), detailPaint);
      canvas.drawLine(Offset(1.0, neckTop - 5.5), Offset(1.0, neckTop - 1.2), detailPaint);
      return;
    } else {
      // 3x3 (Gibson / Acoustic / Ukulele)
      final w = headStyle == 'uke' ? halfW + 1.0 : halfW + 1.5;
      final h = headStyle == 'uke' ? 5.2 : 6.4;
      headPath.moveTo(-halfW, neckTop);
      headPath.lineTo(-w, neckTop - 1.2);
      headPath.lineTo(-w, neckTop - h);
      headPath.quadraticBezierTo(0, neckTop - h + 0.7, w, neckTop - h);
      headPath.lineTo(w, neckTop - 1.2);
      headPath.lineTo(halfW, neckTop);
      headPath.close();
    }

    canvas.drawPath(
      headPath,
      Paint()
        ..color = accent.withValues(alpha: 0.3)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(headPath, strokePaint);
  }

  // ---------------------------------------------------------------------------
  // 1. STRATOCASTER (SSS / HSS)
  // ---------------------------------------------------------------------------
  void _drawStratBody(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill,
  ) {
    _drawNeckAndHeadstock(canvas, strokePaint, detailPaint, headStyle: 'fender6');

    final body = Path()
      ..moveTo(-2.0, 0.5)
      // Levi (gornji) duži rog
      ..cubicTo(-4.5, 0.5, -5.5, -4.2, -7.8, -3.8)
      ..cubicTo(-10.2, -3.2, -9.8, 2.5, -6.8, 6.8)
      // Struk levo i donji luk
      ..cubicTo(-5.2, 9.0, -12.0, 11.2, -11.5, 16.2)
      ..cubicTo(-11.0, 20.5, -5.0, 21.8, 0.0, 21.8)
      ..cubicTo(5.0, 21.8, 11.0, 20.5, 11.5, 16.2)
      // Struk desno i desni (donji) kraći rog
      ..cubicTo(12.0, 11.2, 5.2, 9.0, 6.8, 6.8)
      ..cubicTo(9.2, 3.8, 9.5, -1.2, 7.2, -1.6)
      ..cubicTo(5.2, -1.8, 4.2, 1.5, 2.0, 0.5)
      ..close();

    canvas.drawPath(body, fillPaint);
    canvas.drawPath(body, strokePaint);

    // 3 Single-Coil magneta (donji blago zakošen)
    canvas.drawLine(const Offset(-3.2, 5.5), const Offset(3.2, 5.5), detailPaint);
    canvas.drawLine(const Offset(-3.2, 9.2), const Offset(3.2, 9.2), detailPaint);
    canvas.drawLine(const Offset(-3.2, 12.5), const Offset(3.2, 13.6), detailPaint);

    // Tremolo kobilica
    canvas.drawRect(const Rect.fromLTWH(-3.6, 16.0, 7.2, 2.2), detailFill);
  }

  // ---------------------------------------------------------------------------
  // 2. TELECASTER (SS)
  // ---------------------------------------------------------------------------
  void _drawTeleBody(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill,
  ) {
    _drawNeckAndHeadstock(canvas, strokePaint, detailPaint, headStyle: 'tele');

    final body = Path()
      ..moveTo(-2.0, 1.0)
      // Zaobljeno levo rame (bez izreza)
      ..cubicTo(-7.5, -0.5, -10.8, 1.8, -9.8, 6.2)
      ..cubicTo(-8.8, 8.8, -6.5, 9.5, -7.8, 11.5)
      ..cubicTo(-11.5, 13.5, -11.5, 20.2, -4.5, 21.5)
      ..lineTo(4.5, 21.5)
      ..cubicTo(11.5, 20.2, 11.5, 13.5, 7.8, 11.5)
      // Desni Tele izrez (Cutaway)
      ..cubicTo(6.5, 9.5, 9.8, 5.5, 8.5, 2.0)
      ..cubicTo(7.5, 0.2, 5.2, 3.8, 2.0, 2.2)
      ..close();

    canvas.drawPath(body, fillPaint);
    canvas.drawPath(body, strokePaint);

    // Neck lipstick magnet
    canvas.drawLine(const Offset(-2.8, 6.0), const Offset(2.8, 6.0), detailPaint);
    // Ashtray kobilica sa kosim magnetom
    canvas.drawRect(const Rect.fromLTWH(-3.6, 13.0, 7.2, 4.8), detailPaint);
    canvas.drawLine(const Offset(-2.5, 14.2), const Offset(2.5, 15.6), detailPaint);
    // Metalna pločica sa 2 potenciometra desno
    canvas.drawLine(const Offset(6.2, 11.5), const Offset(6.2, 17.5), detailPaint);
  }

  // ---------------------------------------------------------------------------
  // 3. LES PAUL / SINGLE-CUT (HH)
  // ---------------------------------------------------------------------------
  void _drawLesPaulBody(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill,
  ) {
    _drawNeckAndHeadstock(canvas, strokePaint, detailPaint, headStyle: 'gibson3x3');

    final body = Path()
      ..moveTo(-2.0, 2.0)
      ..cubicTo(-6.8, 0.8, -9.8, 3.2, -9.0, 6.8)
      ..cubicTo(-8.2, 9.2, -5.8, 9.8, -7.2, 11.8)
      // Širok zaobljen donji Les Paul kuk
      ..cubicTo(-12.2, 14.2, -12.2, 21.2, 0.0, 21.8)
      ..cubicTo(12.2, 21.2, 12.2, 14.2, 7.2, 11.8)
      // Oštar Single-Cut rog desno
      ..cubicTo(5.8, 9.8, 9.2, 6.5, 8.8, 3.8)
      ..cubicTo(8.4, 2.4, 5.5, 5.2, 2.0, 3.5)
      ..close();

    canvas.drawPath(body, fillPaint);
    canvas.drawPath(body, strokePaint);

    // 2 Humbucker pravougaonika
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-3.5, 5.2, 7.0, 2.8), const Radius.circular(0.8)),
      detailPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-3.5, 10.2, 7.0, 2.8), const Radius.circular(0.8)),
      detailPaint,
    );
    // Tune-o-matic + Stopbar
    canvas.drawLine(const Offset(-3.8, 15.2), const Offset(3.8, 15.2), detailPaint);
    canvas.drawLine(const Offset(-3.5, 17.5), const Offset(3.5, 17.5), detailPaint);

    // 4 potenciometra dole desno
    canvas.drawCircle(const Offset(5.8, 15.8), 0.7, detailFill);
    canvas.drawCircle(const Offset(8.0, 15.0), 0.7, detailFill);
    canvas.drawCircle(const Offset(5.8, 18.2), 0.7, detailFill);
    canvas.drawCircle(const Offset(8.0, 17.4), 0.7, detailFill);
  }

  // ---------------------------------------------------------------------------
  // 4. SG / DOUBLE-CUT (HH)
  // ---------------------------------------------------------------------------
  void _drawSgBody(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill,
  ) {
    _drawNeckAndHeadstock(canvas, strokePaint, detailPaint, headStyle: 'gibson3x3');

    final body = Path()
      ..moveTo(-2.0, 2.2)
      // Levi šiljati "đavolji" rog
      ..cubicTo(-4.8, 3.0, -7.2, -1.2, -9.2, -1.5)
      ..cubicTo(-10.2, 1.5, -8.5, 6.2, -6.5, 8.8)
      ..cubicTo(-11.5, 11.8, -11.8, 19.5, -5.5, 21.2)
      ..lineTo(5.5, 21.2)
      ..cubicTo(11.8, 19.5, 11.5, 11.8, 6.5, 8.8)
      // Desni šiljati rog
      ..cubicTo(8.5, 6.2, 10.2, 1.5, 9.2, -1.5)
      ..cubicTo(7.2, -1.2, 4.8, 3.0, 2.0, 2.2)
      ..close();

    canvas.drawPath(body, fillPaint);
    canvas.drawPath(body, strokePaint);

    // 2 Humbuckera + kobilica
    canvas.drawRect(const Rect.fromLTWH(-3.4, 5.2, 6.8, 2.6), detailPaint);
    canvas.drawRect(const Rect.fromLTWH(-3.4, 10.0, 6.8, 2.6), detailPaint);
    canvas.drawLine(const Offset(-3.8, 15.0), const Offset(3.8, 15.0), detailPaint);
    canvas.drawLine(const Offset(-3.4, 17.4), const Offset(3.4, 17.4), detailPaint);
  }

  // ---------------------------------------------------------------------------
  // 5. SUPERSTRAT / METAL (HSH + FLOYD ROSE)
  // ---------------------------------------------------------------------------
  void _drawSuperstratBody(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill,
  ) {
    _drawNeckAndHeadstock(canvas, strokePaint, detailPaint, headStyle: 'pointed');

    final body = Path()
      ..moveTo(-2.0, 1.2)
      // Oštar dugi levi rog
      ..cubicTo(-5.0, 1.5, -7.5, -3.5, -9.8, -4.5)
      ..cubicTo(-10.5, -0.5, -8.2, 4.8, -6.2, 7.5)
      ..cubicTo(-11.2, 10.8, -12.0, 18.8, -6.5, 21.5)
      ..lineTo(6.5, 21.5)
      ..cubicTo(12.0, 18.8, 11.2, 10.8, 6.2, 7.5)
      // Oštar desni rog
      ..cubicTo(8.2, 4.8, 10.2, 0.5, 9.2, -2.5)
      ..cubicTo(7.2, -1.5, 5.0, 2.2, 2.0, 1.2)
      ..close();

    canvas.drawPath(body, fillPaint);
    canvas.drawPath(body, strokePaint);

    // H-S-H magneti + Floyd Rose tremolo
    canvas.drawRect(const Rect.fromLTWH(-3.5, 4.5, 7.0, 2.4), detailPaint);
    canvas.drawLine(const Offset(-3.2, 8.8), const Offset(3.2, 8.8), detailPaint);
    canvas.drawRect(const Rect.fromLTWH(-3.5, 10.5, 7.0, 2.4), detailPaint);
    // Floyd Rose blok
    canvas.drawRect(const Rect.fromLTWH(-4.0, 15.0, 8.0, 3.6), detailFill);
  }

  // ---------------------------------------------------------------------------
  // 6. OFFSET (JAZZMASTER / JAGUAR)
  // ---------------------------------------------------------------------------
  void _drawOffsetBody(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill,
  ) {
    _drawNeckAndHeadstock(canvas, strokePaint, detailPaint, headStyle: 'fender6');

    // Asimetrično (Offset) telo - leva strana viša, desna niža
    final body = Path()
      ..moveTo(-2.0, 0.5)
      ..cubicTo(-5.0, 0.0, -6.5, -3.8, -8.8, -3.2)
      ..cubicTo(-10.8, -2.0, -9.5, 3.5, -6.5, 5.8)
      ..cubicTo(-11.8, 8.5, -12.2, 16.5, -5.5, 19.8)
      ..cubicTo(-1.0, 21.5, 8.5, 23.0, 11.5, 18.2)
      ..cubicTo(12.5, 13.5, 5.8, 11.2, 7.0, 8.5)
      ..cubicTo(9.5, 5.2, 9.8, 0.2, 7.5, -0.5)
      ..cubicTo(5.5, -0.8, 4.2, 2.2, 2.0, 1.2)
      ..close();

    canvas.drawPath(body, fillPaint);
    canvas.drawPath(body, strokePaint);

    // Široki Jazzmaster soapbar magneti + floating vibrato
    canvas.drawRect(const Rect.fromLTWH(-3.8, 5.5, 7.6, 2.4), detailPaint);
    canvas.drawRect(const Rect.fromLTWH(-3.8, 10.2, 7.6, 2.4), detailPaint);
    canvas.drawCircle(const Offset(0, 18.2), 1.6, detailPaint);
  }

  // ---------------------------------------------------------------------------
  // 7. POLUAKUSTIČNA / HOLLOWBODY (ES-335 SA F-OTVORIMA)
  // ---------------------------------------------------------------------------
  void _drawHollowBody(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill,
  ) {
    _drawNeckAndHeadstock(canvas, strokePaint, detailPaint, headStyle: 'gibson3x3');

    final body = Path()
      ..moveTo(-2.0, 1.5)
      // Zaobljene "Mickey Mouse" uši
      ..cubicTo(-5.5, 1.5, -7.8, -1.8, -10.2, -0.2)
      ..cubicTo(-12.2, 1.5, -10.5, 6.2, -7.5, 8.2)
      ..cubicTo(-13.2, 11.0, -13.5, 20.5, 0.0, 21.8)
      ..cubicTo(13.5, 20.5, 13.2, 11.0, 7.5, 8.2)
      ..cubicTo(10.5, 6.2, 12.2, 1.5, 10.2, -0.2)
      ..cubicTo(7.8, -1.8, 5.5, 1.5, 2.0, 1.5)
      ..close();

    canvas.drawPath(body, fillPaint);
    canvas.drawPath(body, strokePaint);

    // Dva "f" otvora sa leve i desne strane
    final fLeft = Path()
      ..moveTo(-6.2, 9.5)
      ..cubicTo(-8.2, 11.5, -6.0, 15.5, -8.0, 17.5);
    final fRight = Path()
      ..moveTo(6.2, 9.5)
      ..cubicTo(8.2, 11.5, 6.0, 15.5, 8.0, 17.5);
    canvas.drawPath(fLeft, detailPaint);
    canvas.drawPath(fRight, detailPaint);
    canvas.drawLine(const Offset(-8.2, 13.5), const Offset(-5.8, 13.5), detailPaint);
    canvas.drawLine(const Offset(5.8, 13.5), const Offset(8.2, 13.5), detailPaint);

    // 2 Humbuckera u sredini
    canvas.drawRect(const Rect.fromLTWH(-3.0, 5.5, 6.0, 2.4), detailPaint);
    canvas.drawRect(const Rect.fromLTWH(-3.0, 10.5, 6.0, 2.4), detailPaint);
  }

  // ---------------------------------------------------------------------------
  // 8. AKUSTIČNA GITARA - DREADNOUGHT (OBIČNA ILI OZVUČENA)
  // ---------------------------------------------------------------------------
  void _drawAcousticDreadnought(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill, {
    required bool cutaway,
    required bool hasEq,
  }) {
    _drawNeckAndHeadstock(canvas, strokePaint, detailPaint, headStyle: 'gibson3x3');

    final body = Path()
      ..moveTo(-2.0, 0.5)
      // Široka Dreadnought ramena
      ..cubicTo(-9.5, 0.5, -10.8, 3.5, -10.2, 7.2)
      ..cubicTo(-9.5, 9.5, -8.5, 10.2, -9.8, 12.2)
      ..cubicTo(-12.8, 15.2, -12.5, 21.5, 0.0, 21.8)
      ..cubicTo(12.5, 21.5, 12.8, 15.2, 9.8, 12.2);

    if (cutaway) {
      body
        ..cubicTo(8.5, 10.2, 10.2, 7.2, 9.5, 4.5)
        ..cubicTo(8.8, 2.8, 5.5, 5.8, 2.0, 3.2);
    } else {
      body
        ..cubicTo(8.5, 10.2, 9.5, 9.5, 10.2, 7.2)
        ..cubicTo(10.8, 3.5, 9.5, 0.5, 2.0, 0.5);
    }
    body.close();

    canvas.drawPath(body, fillPaint);
    canvas.drawPath(body, strokePaint);

    // Zvučni otvor (Soundhole) + rozeta
    canvas.drawCircle(
      const Offset(0, 7.2),
      3.4,
      Paint()
        ..color = RigColors.bgPrimary
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(const Offset(0, 7.2), 3.4, strokePaint);
    canvas.drawCircle(const Offset(0, 7.2), 4.4, detailPaint..strokeWidth = 0.9);

    // Akustična kobilica (Bridge)
    canvas.drawRect(const Rect.fromLTWH(-4.5, 14.8, 9.0, 2.2), detailFill);

    if (hasEq) {
      _drawElectroBadge(canvas);
    }
  }

  // ---------------------------------------------------------------------------
  // 9. AKUSTIČNA CONCERT / AUDITORIUM (OM)
  // ---------------------------------------------------------------------------
  void _drawAcousticConcert(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill, {
    required bool cutaway,
    required bool hasEq,
  }) {
    _drawNeckAndHeadstock(canvas, strokePaint, detailPaint, headStyle: 'gibson3x3');

    final body = Path()
      ..moveTo(-2.0, 1.0)
      ..cubicTo(-8.2, 1.0, -9.5, 4.2, -8.5, 7.0)
      // Uži struk (peščani sat)
      ..cubicTo(-7.2, 9.0, -6.0, 9.8, -7.8, 11.8)
      ..cubicTo(-12.2, 14.5, -12.0, 21.2, 0.0, 21.6)
      ..cubicTo(12.0, 21.2, 12.2, 14.5, 7.8, 11.8);

    if (cutaway) {
      body
        ..cubicTo(6.0, 9.8, 9.2, 6.8, 8.6, 4.2)
        ..cubicTo(8.0, 2.6, 5.2, 5.5, 2.0, 3.2);
    } else {
      body
        ..cubicTo(6.0, 9.8, 7.2, 9.0, 8.5, 7.0)
        ..cubicTo(9.5, 4.2, 8.2, 1.0, 2.0, 1.0);
    }
    body.close();

    canvas.drawPath(body, fillPaint);
    canvas.drawPath(body, strokePaint);

    canvas.drawCircle(
      const Offset(0, 7.2),
      3.2,
      Paint()
        ..color = RigColors.bgPrimary
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(const Offset(0, 7.2), 3.2, strokePaint);
    canvas.drawRect(const Rect.fromLTWH(-4.0, 14.8, 8.0, 2.0), detailFill);

    if (hasEq) {
      _drawElectroBadge(canvas);
    }
  }

  // ---------------------------------------------------------------------------
  // 10. AKUSTIČNA JUMBO / 12-STRING
  // ---------------------------------------------------------------------------
  void _drawAcousticJumbo12(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill,
  ) {
    _drawNeckAndHeadstock(
      canvas,
      strokePaint,
      detailPaint,
      headStyle: 'gibson3x3',
      neckWidth: 3.6,
    );

    final body = Path()
      ..moveTo(-2.2, 1.2)
      ..cubicTo(-9.0, 1.0, -10.2, 4.2, -9.0, 7.2)
      ..cubicTo(-7.5, 9.2, -6.2, 9.8, -8.5, 11.8)
      // Izuzetno širok zaobljen Jumbo donji deo
      ..cubicTo(-14.0, 14.5, -13.8, 21.8, 0.0, 22.0)
      ..cubicTo(13.8, 21.8, 14.0, 14.5, 8.5, 11.8)
      ..cubicTo(6.2, 9.8, 7.5, 9.2, 9.0, 7.2)
      ..cubicTo(10.2, 4.2, 9.0, 1.0, 2.2, 1.2)
      ..close();

    canvas.drawPath(body, fillPaint);
    canvas.drawPath(body, strokePaint);

    canvas.drawCircle(
      const Offset(0, 7.2),
      3.3,
      Paint()
        ..color = RigColors.bgPrimary
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(const Offset(0, 7.2), 3.3, strokePaint);

    // "Mustache" Jumbo kobilica
    final bridge = Path()
      ..moveTo(-5.8, 15.5)
      ..quadraticBezierTo(-3.0, 14.0, 0, 15.2)
      ..quadraticBezierTo(3.0, 14.0, 5.8, 15.5)
      ..quadraticBezierTo(3.0, 16.8, 0, 15.8)
      ..quadraticBezierTo(-3.0, 16.8, -5.8, 15.5);
    canvas.drawPath(bridge, detailFill);
  }

  // ---------------------------------------------------------------------------
  // 11. KLASIČNA GITARA (NAJLONSKE ŽICE - AKUSTIČNA ILI OZVUČENA)
  // ---------------------------------------------------------------------------
  void _drawClassicalGuitar(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill, {
    required bool cutaway,
    required bool hasEq,
  }) {
    // Širi vrat i klasična glava sa prorezima (Slotted headstock)
    _drawNeckAndHeadstock(
      canvas,
      strokePaint,
      detailPaint,
      neckWidth: 3.8,
      headStyle: 'slotted',
    );

    final body = Path()
      ..moveTo(-2.2, 1.0)
      ..cubicTo(-8.5, 1.2, -9.8, 4.5, -8.6, 7.2)
      ..cubicTo(-7.4, 9.2, -6.5, 10.0, -8.0, 11.8)
      ..cubicTo(-12.0, 14.5, -11.8, 21.2, 0.0, 21.6)
      ..cubicTo(11.8, 21.2, 12.0, 14.5, 8.0, 11.8);

    if (cutaway) {
      body
        ..cubicTo(6.5, 10.0, 9.2, 7.0, 8.6, 4.4)
        ..cubicTo(8.0, 2.8, 5.2, 5.5, 2.2, 3.2);
    } else {
      body
        ..cubicTo(6.5, 10.0, 7.4, 9.2, 8.6, 7.2)
        ..cubicTo(9.8, 4.5, 8.5, 1.2, 2.2, 1.0);
    }
    body.close();

    canvas.drawPath(body, fillPaint);
    canvas.drawPath(body, strokePaint);

    // Zvučni otvor sa dekorativnom španskom rozetom
    canvas.drawCircle(
      const Offset(0, 7.2),
      3.3,
      Paint()
        ..color = RigColors.bgPrimary
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(const Offset(0, 7.2), 3.3, strokePaint);
    canvas.drawCircle(
      const Offset(0, 7.2),
      4.6,
      Paint()
        ..color = const Color(0xFFF59E0B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Klasična tie-block kobilica
    canvas.drawRect(const Rect.fromLTWH(-4.8, 14.8, 9.6, 1.8), detailFill);

    if (hasEq) {
      _drawElectroBadge(canvas);
    }
  }

  void _drawElectroBadge(Canvas canvas) {
    // Bočni preamp EQ modul na gornjem levom boku + munja/signal dole
    final eqPaint = Paint()
      ..color = RigColors.guitarCyan
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-10.4, 3.5, 2.4, 4.5), const Radius.circular(0.8)),
      eqPaint,
    );
    // Mali simbol munje / piezo izlaza na telu
    final bolt = Path()
      ..moveTo(5.5, 11.5)
      ..lineTo(3.5, 14.8)
      ..lineTo(5.6, 14.8)
      ..lineTo(4.2, 18.2)
      ..lineTo(7.4, 14.0)
      ..lineTo(5.2, 14.0)
      ..close();
    canvas.drawPath(bolt, eqPaint);
  }

  // ---------------------------------------------------------------------------
  // 12. BAS GITARE (P-BASS, J-BASS, MODERN ACTIVE)
  // ---------------------------------------------------------------------------
  void _drawPrecisionBass(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill,
  ) {
    _drawNeckAndHeadstock(
      canvas,
      strokePaint,
      detailPaint,
      neckTop: -15.5,
      neckWidth: 3.1,
      headStyle: 'bass4',
    );

    final body = Path()
      ..moveTo(-1.8, 1.2)
      ..cubicTo(-4.5, 1.0, -5.8, -3.5, -8.2, -3.0)
      ..cubicTo(-10.2, -2.2, -9.5, 3.2, -6.5, 7.0)
      ..cubicTo(-11.8, 10.5, -11.5, 20.2, 0.0, 21.5)
      ..cubicTo(11.5, 20.2, 11.8, 10.5, 6.5, 7.0)
      ..cubicTo(9.0, 4.2, 9.2, -0.5, 7.0, -1.0)
      ..cubicTo(5.0, -1.2, 4.0, 2.0, 1.8, 1.2)
      ..close();

    canvas.drawPath(body, fillPaint);
    canvas.drawPath(body, strokePaint);

    // Prepoznatljivi Split-Coil P-Bass magnet (dve smaknute polovine!)
    canvas.drawRect(const Rect.fromLTWH(-3.6, 7.2, 3.4, 2.0), detailFill);
    canvas.drawRect(const Rect.fromLTWH(0.2, 9.2, 3.4, 2.0), detailFill);

    // Masivna bas kobilica
    canvas.drawRect(const Rect.fromLTWH(-3.6, 16.2, 7.2, 2.4), detailPaint);
  }

  void _drawJazzBass(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill,
  ) {
    _drawNeckAndHeadstock(
      canvas,
      strokePaint,
      detailPaint,
      neckTop: -15.5,
      neckWidth: 3.0,
      headStyle: 'bass4',
    );

    final body = Path()
      ..moveTo(-1.8, 1.2)
      ..cubicTo(-4.5, 1.0, -6.0, -3.5, -8.4, -2.8)
      ..cubicTo(-10.2, -1.8, -9.2, 3.5, -6.4, 6.5)
      ..cubicTo(-11.8, 9.8, -11.5, 19.5, -3.0, 21.2)
      ..cubicTo(4.0, 22.2, 11.8, 19.8, 11.2, 14.5)
      ..cubicTo(10.8, 10.8, 6.0, 9.2, 6.8, 7.0)
      ..cubicTo(9.0, 4.2, 9.2, -0.5, 7.0, -1.0)
      ..cubicTo(5.0, -1.2, 4.0, 2.0, 1.8, 1.2)
      ..close();

    canvas.drawPath(body, fillPaint);
    canvas.drawPath(body, strokePaint);

    // Dva dugačka J-Bass single-coil magneta
    canvas.drawLine(const Offset(-3.8, 7.2), const Offset(3.8, 7.2), detailPaint..strokeWidth = 1.8);
    canvas.drawLine(const Offset(-4.0, 12.0), const Offset(4.0, 12.0), detailPaint..strokeWidth = 1.8);

    // Kontrolna pločica sa 3 potenciometra desno dole
    canvas.drawLine(const Offset(5.2, 13.5), const Offset(8.2, 18.0), detailPaint..strokeWidth = 1.3);
  }

  void _drawModernBass(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill,
  ) {
    _drawNeckAndHeadstock(
      canvas,
      strokePaint,
      detailPaint,
      neckTop: -15.5,
      neckWidth: 3.2,
      headStyle: 'gibson3x3',
    );

    final body = Path()
      ..moveTo(-1.8, 1.5)
      ..cubicTo(-4.8, 1.2, -6.8, -3.2, -8.8, -2.5)
      ..cubicTo(-10.2, 0.5, -8.5, 5.2, -6.2, 7.8)
      ..cubicTo(-11.2, 11.2, -11.2, 19.8, 0.0, 21.2)
      ..cubicTo(11.2, 19.8, 11.2, 11.2, 6.2, 7.8)
      ..cubicTo(8.5, 5.2, 10.0, 1.0, 8.4, -1.5)
      ..cubicTo(6.4, -1.2, 4.5, 2.2, 1.8, 1.5)
      ..close();

    canvas.drawPath(body, fillPaint);
    canvas.drawPath(body, strokePaint);

    // Veliki Music Man / Soapbar bas humbucker
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-4.2, 9.2, 8.4, 3.8), const Radius.circular(1.2)),
      detailFill,
    );
    // Aktivni EQ potenciometri
    canvas.drawCircle(const Offset(5.5, 15.2), 0.75, detailFill);
    canvas.drawCircle(const Offset(7.4, 16.5), 0.75, detailFill);
    canvas.drawCircle(const Offset(5.2, 17.8), 0.75, detailFill);
  }

  // ---------------------------------------------------------------------------
  // 13. UKULELE (AKUSTIČNI I OZVUČENI)
  // ---------------------------------------------------------------------------
  void _drawUkulele(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill, {
    required bool hasEq,
  }) {
    // Ukulele ima kraći vrat i manje zaobljeno telo
    _drawNeckAndHeadstock(
      canvas,
      strokePaint,
      detailPaint,
      neckTop: -12.0,
      neckBottom: 2.5,
      neckWidth: 3.0,
      headStyle: 'uke',
    );

    // 4 čivije sa strane glave
    canvas.drawCircle(const Offset(-3.8, -15.5), 0.7, detailPaint);
    canvas.drawCircle(const Offset(-3.8, -13.5), 0.7, detailPaint);
    canvas.drawCircle(const Offset(3.8, -15.5), 0.7, detailPaint);
    canvas.drawCircle(const Offset(3.8, -13.5), 0.7, detailPaint);

    final body = Path()
      ..moveTo(-1.8, 2.2)
      ..cubicTo(-7.2, 2.2, -8.2, 5.2, -7.2, 7.8)
      ..cubicTo(-6.0, 9.5, -5.2, 10.2, -6.8, 11.8)
      ..cubicTo(-10.2, 14.2, -10.0, 19.8, 0.0, 20.2)
      ..cubicTo(10.0, 19.8, 10.2, 14.2, 6.8, 11.8)
      ..cubicTo(5.2, 10.2, 6.0, 9.5, 7.2, 7.8)
      ..cubicTo(8.2, 5.2, 7.2, 2.2, 1.8, 2.2)
      ..close();

    canvas.drawPath(body, fillPaint);
    canvas.drawPath(body, strokePaint);

    // Zvučni otvor
    canvas.drawCircle(
      const Offset(0, 7.8),
      2.7,
      Paint()
        ..color = RigColors.bgPrimary
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(const Offset(0, 7.8), 2.7, strokePaint);

    // Mala kobilica
    canvas.drawRect(const Rect.fromLTWH(-3.5, 14.2, 7.0, 1.6), detailFill);

    if (hasEq) {
      _drawElectroBadge(canvas);
    }
  }

  // ===========================================================================
  // 2. POJAČALA (AMPS)
  // ===========================================================================
  void _drawPracticeAmp(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill, {
    required bool wirelessWave,
  }) {
    // Ručka na vrhu
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(18, 10, 12, 3.5), const Radius.circular(1.5)),
      strokePaint,
    );

    // Široko desktop kućište (Yamaha THR / Spark stil)
    final box = RRect.fromRectAndRadius(
      const Rect.fromLTWH(5, 13.5, 38, 25),
      const Radius.circular(4),
    );
    canvas.drawRRect(box, fillPaint);
    canvas.drawRRect(box, strokePaint);

    // Gornja kontrolna tabla sa potenciometrima
    canvas.drawLine(const Offset(6, 19), const Offset(42, 19), detailPaint);
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(Offset(11.0 + i * 6.5, 16.2), 1.1, detailFill);
    }

    // Dva stereo zvučnika unutra
    canvas.drawCircle(const Offset(16.5, 28.5), 6.2, strokePaint);
    canvas.drawCircle(const Offset(16.5, 28.5), 2.0, detailFill);
    canvas.drawCircle(const Offset(31.5, 28.5), 6.2, strokePaint);
    canvas.drawCircle(const Offset(31.5, 28.5), 2.0, detailFill);

    if (wirelessWave) {
      // Bluetooth / Smart talasi iznad pojačala
      final wavePaint = Paint()
        ..color = RigColors.guitarCyan
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(const Rect.fromLTWH(20, 4.5, 8, 5), -math.pi * 0.8, math.pi * 0.6, false, wavePaint);
      canvas.drawArc(const Rect.fromLTWH(18, 2.5, 12, 7), -math.pi * 0.8, math.pi * 0.6, false, wavePaint);
    }
  }

  void _drawComboAmp(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill, {
    required String style,
  }) {
    // Ručka
    canvas.drawLine(const Offset(18, 8.5), const Offset(30, 8.5), strokePaint..strokeWidth = 2.0);
    strokePaint.strokeWidth = 1.7;

    // Kućište Combo pojačala
    final box = RRect.fromRectAndRadius(
      const Rect.fromLTWH(6, 10.5, 36, 30),
      const Radius.circular(3.5),
    );
    canvas.drawRRect(box, fillPaint);
    canvas.drawRRect(box, strokePaint);

    // Kontrolni panel (Silverface / Goldplate)
    canvas.drawRect(
      const Rect.fromLTWH(6.5, 11, 35, 6),
      Paint()
        ..color = accent.withValues(alpha: 0.35)
        ..style = PaintingStyle.fill,
    );
    canvas.drawLine(const Offset(6.5, 17), const Offset(41.5, 17), strokePaint);
    for (var i = 0; i < 6; i++) {
      canvas.drawCircle(Offset(10.5 + i * 5.4, 14), 1.0, detailFill);
    }

    if (style == 'vox') {
      // Prepoznatljiva Vox dijamantska mrežica
      final gridPaint = Paint()
        ..color = accent.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1;
      for (var i = 0; i < 4; i++) {
        canvas.drawLine(Offset(10.0 + i * 7.0, 18.5), Offset(20.0 + i * 5.5, 39.0), gridPaint);
        canvas.drawLine(Offset(38.0 - i * 7.0, 18.5), Offset(28.0 - i * 5.5, 39.0), gridPaint);
      }
    } else if (style == 'stereo') {
      // Roland JC-120 sa dva srebrna konusna zvučnika
      canvas.drawCircle(const Offset(16.5, 28.5), 6.8, strokePaint);
      canvas.drawCircle(const Offset(16.5, 28.5), 2.5, detailFill);
      canvas.drawCircle(const Offset(31.5, 28.5), 6.8, strokePaint);
      canvas.drawCircle(const Offset(31.5, 28.5), 2.5, detailFill);
    } else {
      // 1x12 Combo konus
      canvas.drawCircle(const Offset(24, 28.5), 8.2, strokePaint);
      canvas.drawCircle(const Offset(24, 28.5), 2.8, detailFill);
      if (style == 'fender') {
        canvas.drawLine(const Offset(9, 20.5), const Offset(15, 20.5), detailPaint);
      }
    }
  }

  void _drawStackAmp(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill, {
    required bool highGain,
  }) {
    // 1. GLAVA POJAČALA (Head) na vrhu
    final headRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(9, 5.5, 30, 10.5),
      const Radius.circular(2.2),
    );
    canvas.drawRRect(headRect, fillPaint);
    canvas.drawRRect(headRect, strokePaint);

    // Panel sa potenciometrima na glavi
    canvas.drawLine(const Offset(9.5, 11.5), const Offset(38.5, 11.5), detailPaint);
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(Offset(13.0 + i * 5.5, 13.8), 0.9, detailFill);
    }
    if (highGain) {
      // Metal rešetka na glavi (Mesa / 5150 stil)
      canvas.drawLine(const Offset(12, 8.2), const Offset(36, 8.2), strokePaint);
    }

    // 2. 4x12 KABINET (Cabinet) ispod glave
    final cabRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(7, 18, 34, 25),
      const Radius.circular(2.8),
    );
    canvas.drawRRect(cabRect, fillPaint);
    canvas.drawRRect(cabRect, strokePaint);

    // 4 zvučnika u 2x2 rasporedu
    final centers = [
      const Offset(17.5, 24.8),
      const Offset(30.5, 24.8),
      const Offset(17.5, 36.2),
      const Offset(30.5, 36.2),
    ];
    for (final c in centers) {
      canvas.drawCircle(c, 4.6, strokePaint);
      canvas.drawCircle(c, 1.4, detailFill);
    }
  }

  void _drawAcousticAmp(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill,
  ) {
    // Akustično pojačalo sa duplim drvenim okvirom, wooferom i visokotoncem (tweeterom)
    final outer = RRect.fromRectAndRadius(
      const Rect.fromLTWH(6.5, 9.5, 35, 31),
      const Radius.circular(4.5),
    );
    canvas.drawRRect(outer, fillPaint);
    canvas.drawRRect(outer, strokePaint);

    // Kontrole gore
    canvas.drawLine(const Offset(7, 15.5), const Offset(41, 15.5), detailPaint);
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(Offset(11.5 + i * 6.2, 12.5), 0.95, detailFill);
    }

    // Glavni akustični woofer dole levo + visokotonska horna gore desno
    canvas.drawCircle(const Offset(20.5, 29.0), 7.8, strokePaint);
    canvas.drawCircle(const Offset(20.5, 29.0), 2.6, detailFill);
    canvas.drawCircle(const Offset(33.5, 21.5), 3.0, strokePaint);
    canvas.drawCircle(const Offset(33.5, 21.5), 1.0, detailFill);
  }

  void _drawBassAmp(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill, {
    required bool yellowCones,
  }) {
    // Bas glava gore
    final head = RRect.fromRectAndRadius(
      const Rect.fromLTWH(9.5, 5.5, 29, 9.5),
      const Radius.circular(2.0),
    );
    canvas.drawRRect(head, fillPaint);
    canvas.drawRRect(head, strokePaint);
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(Offset(13.5 + i * 5.2, 10.5), 0.95, detailFill);
    }

    // Visoki Bas Kabinet sa 2x10 / 4x10 membranama i bas-refleks otvorom
    final cab = RRect.fromRectAndRadius(
      const Rect.fromLTWH(8, 16.5, 32, 26.5),
      const Radius.circular(2.8),
    );
    canvas.drawRRect(cab, fillPaint);
    canvas.drawRRect(cab, strokePaint);

    final coneFill = Paint()
      ..color = yellowCones
          ? const Color(0xFFFBBF24).withValues(alpha: 0.75)
          : accent.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;

    final centers = [
      const Offset(18, 24.0),
      const Offset(30, 24.0),
      const Offset(18, 35.0),
      const Offset(30, 35.0),
    ];
    for (final c in centers) {
      canvas.drawCircle(c, 4.5, coneFill);
      canvas.drawCircle(c, 4.5, strokePaint);
      canvas.drawCircle(c, 1.4, detailFill);
    }
  }

  // ===========================================================================
  // 3. EFEKT PEDALE (STOMPBOX, WAH, DI PREAMP)
  // ===========================================================================
  void _drawStompboxPedal(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill, {
    required String mode,
  }) {
    // Ulazni i izlazni džekovi sa strane
    canvas.drawRect(const Rect.fromLTWH(8.5, 19, 3, 4), strokePaint);
    canvas.drawRect(const Rect.fromLTWH(36.5, 19, 3, 4), strokePaint);

    // Kućište pedale
    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(11.5, 6.0, 25.0, 36.0),
      const Radius.circular(3.5),
    );
    canvas.drawRRect(body, fillPaint);
    canvas.drawRRect(body, strokePaint);

    // Status LED lampica
    canvas.drawCircle(
      const Offset(24, 9.2),
      1.2,
      Paint()
        ..color = RigColors.ledRed
        ..style = PaintingStyle.fill,
    );

    // Potenciometri prema tipu pedale
    if (mode == 'boost') {
      // Jedan veliki centralni Boost knob
      canvas.drawCircle(const Offset(24, 17.5), 4.6, strokePaint);
      canvas.drawLine(const Offset(24, 17.5), const Offset(26.5, 14.5), detailPaint);
    } else if (mode == 'metal' || mode == 'delay') {
      // 4 potenciometra u redu
      for (var i = 0; i < 4; i++) {
        canvas.drawCircle(Offset(15.2 + i * 5.8, 14.5), 2.0, strokePaint);
      }
    } else {
      // 3 klasična potenciometra u trougao rasporedu
      canvas.drawCircle(const Offset(17.0, 14.0), 2.4, strokePaint);
      canvas.drawCircle(const Offset(31.0, 14.0), 2.4, strokePaint);
      canvas.drawCircle(const Offset(24.0, 17.2), 2.4, strokePaint);
    }

    // Grafika talasa / karaktera u sredini pedale
    if (mode == 'modulation') {
      final wave = Path()
        ..moveTo(15, 23.5)
        ..sinusoidalTo(33, 23.5);
      canvas.drawPath(wave, detailPaint);
    } else if (mode == 'distortion' || mode == 'metal') {
      // Oštar clipping talas
      final clip = Path()
        ..moveTo(15, 24.5)
        ..lineTo(18, 21.5)
        ..lineTo(22, 21.5)
        ..lineTo(25, 25.5)
        ..lineTo(29, 25.5)
        ..lineTo(32, 22.0);
      canvas.drawPath(clip, detailPaint);
    } else if (mode == 'delay') {
      // Koncentrični eho lukovi
      canvas.drawArc(const Rect.fromLTWH(18, 20.5, 12, 6), 0, math.pi, false, detailPaint);
      canvas.drawArc(const Rect.fromLTWH(20, 22.0, 8, 4), 0, math.pi, false, detailPaint);
    }

    // Nožni prekidač (Footswitch) dole
    if (mode == 'transparent' || mode == 'fuzz' || mode == 'boost') {
      // Okrugli metalni 3PDT prekidač
      canvas.drawCircle(const Offset(24, 34.5), 3.4, strokePaint);
      canvas.drawCircle(const Offset(24, 34.5), 1.5, detailFill);
    } else {
      // Pravougaona Boss-stil papučica
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(14.5, 28.0, 19.0, 11.0), const Radius.circular(2.0)),
        strokePaint,
      );
    }
  }

  void _drawWahPedal(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill,
  ) {
    // Prepoznatljiva Wah / Expression klackalica (šira gore, uža dole)
    final treadle = Path()
      ..moveTo(14.0, 6.0)
      ..lineTo(34.0, 6.0)
      ..lineTo(31.0, 42.0)
      ..lineTo(17.0, 42.0)
      ..close();

    canvas.drawPath(treadle, fillPaint);
    canvas.drawPath(treadle, strokePaint);

    // Gumene poprečne šare protiv klizanja
    for (var i = 0; i < 6; i++) {
      final y = 11.0 + i * 5.0;
      canvas.drawLine(Offset(17.5, y), Offset(30.5, y), detailPaint);
    }

    // Bočna osovina klackalice
    canvas.drawCircle(const Offset(13.5, 26.0), 2.2, detailFill);
    canvas.drawCircle(const Offset(34.5, 26.0), 2.2, detailFill);
  }

  void _drawDiPreampPedal(
    Canvas canvas,
    Paint fillPaint,
    Paint strokePaint,
    Paint detailPaint,
    Paint detailFill,
  ) {
    // Široko Preamp / DI Box kućište (SansAmp / LR Baggs stil)
    final box = RRect.fromRectAndRadius(
      const Rect.fromLTWH(6.5, 10.0, 35.0, 29.0),
      const Radius.circular(3.5),
    );
    canvas.drawRRect(box, fillPaint);
    canvas.drawRRect(box, strokePaint);

    // XLR balansirani izlaz (krug sa 3 pina) gore levo
    canvas.drawCircle(const Offset(13.0, 16.5), 3.4, strokePaint);
    canvas.drawCircle(const Offset(12.0, 16.0), 0.6, detailFill);
    canvas.drawCircle(const Offset(14.0, 16.0), 0.6, detailFill);
    canvas.drawCircle(const Offset(13.0, 17.6), 0.6, detailFill);

    // 4 EQ potenciometra gore desno
    for (var i = 0; i < 4; i++) {
      canvas.drawCircle(Offset(21.5 + i * 5.2, 16.5), 1.8, strokePaint);
    }

    // Dva nožna prekidača dole (Bypass + Drive/Mute)
    canvas.drawCircle(const Offset(16.5, 32.0), 2.6, strokePaint);
    canvas.drawCircle(const Offset(16.5, 32.0), 1.1, detailFill);
    canvas.drawCircle(const Offset(31.5, 32.0), 2.6, strokePaint);
    canvas.drawCircle(const Offset(31.5, 32.0), 1.1, detailFill);
  }

  @override
  bool shouldRepaint(covariant _GearSilhouettePainter oldDelegate) {
    return oldDelegate.id != id || oldDelegate.accent != accent;
  }
}

extension _SinusoidalPath on Path {
  void sinusoidalTo(double endX, double centerY) {
    for (double x = 15; x <= endX; x += 1.0) {
      final t = (x - 15) / (endX - 15) * 2 * math.pi;
      lineTo(x, centerY + math.sin(t) * 2.5);
    }
  }
}
