import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/i18n_service.dart';
import '../services/tone_engine_service.dart';
import '../theme.dart';

/// Prikazuje moderan bottom sheet sa dva taba: "Pomoć i uputstvo" i "O aplikaciji"
/// uključujući verziju, "Powered by MATE" i link na sajt https://antonijevic.rs.
Future<void> showAboutHelpSheet(
  BuildContext context, {
  int initialTab = 0,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: RigColors.bgSurface,
    barrierColor: Colors.black87,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (context) => _AboutHelpSheet(initialTab: initialTab),
  );
}

class _AboutHelpSheet extends StatefulWidget {
  const _AboutHelpSheet({this.initialTab = 0});

  final int initialTab;

  @override
  State<_AboutHelpSheet> createState() => _AboutHelpSheetState();
}

class _AboutHelpSheetState extends State<_AboutHelpSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  static const _websiteUrl = 'https://antonijevic.rs';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _openWebsite() async {
    final uri = Uri.parse(_websiteUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final i18n = I18nService.instance;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final maxSheetHeight = MediaQuery.of(context).size.height * 0.88;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxSheetHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          // Handle linija za swipe
          Container(
            width: 42,
            height: 4.5,
            decoration: BoxDecoration(
              color: RigColors.border,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 12),

          // Tab Bar (Pomoć | O aplikaciji)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: RigColors.bgPrimary,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: RigColors.border),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: RigColors.amber.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: RigColors.amber.withValues(alpha: 0.5)),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: RigColors.amber,
                unselectedLabelColor: RigColors.textSecondary,
                labelStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                dividerColor: Colors.transparent,
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(LucideIcons.circleHelp, size: 16),
                        const SizedBox(width: 6),
                        Text(i18n.helpGuide),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(LucideIcons.info, size: 16),
                        const SizedBox(width: 6),
                        Text(i18n.aboutApp),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Tab View sadržaj
          Flexible(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildHelpTab(i18n, bottomInset),
                _buildAboutTab(i18n, bottomInset),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpTab(I18nService i18n, double bottomInset) {
    return ListView(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
      children: [
        _HelpStepCard(
          icon: LucideIcons.guitar,
          iconColor: RigColors.guitarCyan,
          title: i18n.helpStep1Title,
          description: i18n.helpStep1Body,
        ),
        const SizedBox(height: 12),
        _HelpStepCard(
          icon: LucideIcons.disc,
          iconColor: RigColors.amber,
          title: i18n.helpStep2Title,
          description: i18n.helpStep2Body,
        ),
        const SizedBox(height: 12),
        _HelpStepCard(
          icon: LucideIcons.speaker,
          iconColor: RigColors.ampGold,
          title: i18n.helpStep3Title,
          description: i18n.helpStep3Body,
        ),
        const SizedBox(height: 12),
        _HelpStepCard(
          icon: LucideIcons.slidersHorizontal,
          iconColor: RigColors.pedalCrimson,
          title: i18n.helpStep4Title,
          description: i18n.helpStep4Body,
        ),
        const SizedBox(height: 12),
        _HelpStepCard(
          icon: LucideIcons.cpu,
          iconColor: RigColors.amberLight,
          title: i18n.helpStep5Title,
          description: i18n.helpStep5Body,
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: RigColors.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              i18n.close,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: RigColors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAboutTab(I18nService i18n, double bottomInset) {
    return ListView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + bottomInset),
      children: [
        // Zaglavlje: Ikona + Naziv + Tagline
        Center(
          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    'assets/icon/icon.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'RigMaster',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: RigColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'GUITAR TONE DIALER',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: RigColors.amber,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Info kartice
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: RigColors.bgCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: RigColors.border),
          ),
          child: Column(
            children: [
              // Red verzije
              _InfoRow(
                icon: LucideIcons.tag,
                label: i18n.versionLabel.toUpperCase(),
                child: FutureBuilder<PackageInfo>(
                  future: PackageInfo.fromPlatform(),
                  builder: (context, snapshot) {
                    final info = snapshot.data;
                    final text = info == null
                        ? '1.0.0'
                        : '${info.version}+${info.buildNumber}';
                    return Text(
                      text,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: RigColors.textPrimary,
                      ),
                    );
                  },
                ),
              ),
              const Divider(height: 1, color: RigColors.borderSubtle),

              // AI Engine red
              _InfoRow(
                icon: LucideIcons.cpu,
                label: 'AI ENGINE',
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: RigColors.amber.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: RigColors.amber.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    ToneEngineService.compactProviderLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: RigColors.amber,
                    ),
                  ),
                ),
              ),
              const Divider(height: 1, color: RigColors.borderSubtle),

              // Powered by MATE & Sajt link
              _InfoRow(
                icon: LucideIcons.sparkles,
                label: i18n.poweredBy.toUpperCase(),
                child: InkWell(
                  onTap: _openWebsite,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6366F1).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: const Color(0xFF818CF8).withValues(alpha: 0.4),
                            ),
                          ),
                          child: const Text(
                            'MATE',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFA5B4FC),
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Image.asset(
                          'assets/icon/ant-biocode.png',
                          height: 18,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          LucideIcons.externalLink,
                          size: 13,
                          color: RigColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Divider(height: 1, color: RigColors.borderSubtle),

              // Veb sajt red
              _InfoRow(
                icon: LucideIcons.globe,
                label: i18n.website.toUpperCase(),
                child: InkWell(
                  onTap: _openWebsite,
                  borderRadius: BorderRadius.circular(6),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'antonijevic.rs',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: RigColors.amber,
                            decoration: TextDecoration.underline,
                            decorationColor: RigColors.amber,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          LucideIcons.arrowUpRight,
                          size: 14,
                          color: RigColors.amber,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Garancija privatnosti
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: RigColors.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: RigColors.borderSubtle),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                LucideIcons.shieldCheck,
                color: Color(0xFF10B981),
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  i18n.privacyGuarantee,
                  style: const TextStyle(
                    fontSize: 12,
                    color: RigColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Dugme za zatvaranje
        SizedBox(
          width: double.infinity,
          height: 50,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: RigColors.amber,
              foregroundColor: const Color(0xFF111318),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              i18n.close,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HelpStepCard extends StatelessWidget {
  const _HelpStepCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RigColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RigColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: RigColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: RigColors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.child,
  });

  final IconData icon;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Icon(icon, size: 16, color: RigColors.textMuted),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: RigColors.textMuted,
              letterSpacing: 0.6,
            ),
          ),
          const Spacer(),
          child,
        ],
      ),
    );
  }
}
