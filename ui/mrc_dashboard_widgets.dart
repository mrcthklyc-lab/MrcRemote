import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/desktop/pages/desktop_setting_page.dart';
import 'package:flutter_hbb/desktop/widgets/mrc_license.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:flutter_hbb/models/state_model.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

/// Top header bar matching MrcRemote's sleek Pro Dashboard design.
class MrcTopBar extends StatelessWidget {
  const MrcTopBar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barBg = isDark ? const Color(0xFF12141A) : Colors.white;
    final border =
        isDark ? const Color(0xFF232732) : const Color(0xFFE4E7EE);
    final fg = isDark ? Colors.white : const Color(0xFF14161A);
    final sub = isDark ? const Color(0xFF8E96A8) : const Color(0xFF646C7C);
    final tr = mrcIsTr();
    final lic = MrcLicenseManager.current();

    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: barBg,
        border: Border(bottom: BorderSide(color: border, width: 1)),
      ),
      child: Row(
        children: [
          // Brand Icon + Uniform-color "MRC Remote" title (no red R)
          ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: Image.asset(
              'assets/icon.png',
              width: 28,
              height: 28,
              filterQuality: FilterQuality.high,
              errorBuilder: (_, __, ___) => loadIcon(28),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'MRC Remote',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
              color: fg,
            ),
          ),
          const Spacer(),

          // License Status Pill
          Obx(() {
            final isPro = MrcLicenseManager.proVersionRx.value || lic.isPro;
            return InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => showMrcUpgradeDialog(context),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1C1F28)
                      : const Color(0xFFF3F5F8),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isPro
                        ? const Color(0xFF22C55E).withOpacity(0.5)
                        : const Color(0xFFE5484D).withOpacity(0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isPro
                          ? Icons.verified_rounded
                          : Icons.workspace_premium_outlined,
                      size: 15,
                      color: isPro
                          ? const Color(0xFF22C55E)
                          : const Color(0xFFE5484D),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isPro
                          ? 'MrcRemote Pro'
                          : (tr ? 'Ücretsiz (15 dk)' : 'Free Trial (15m)'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                    if (!isPro) ...[
                      const SizedBox(width: 8),
                      Text(
                        tr ? 'Lisansa Yükselt →' : 'Upgrade →',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFE5484D),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
          const SizedBox(width: 10),

          // Live Ready Status Pill
          Obx(() {
            final ready = stateGlobal.svcStatus.value == SvcStatus.ready;
            final dotColor =
                ready ? const Color(0xFF22C55E) : const Color(0xFFF59E0B);
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: dotColor.withOpacity(isDark ? 0.14 : 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: dotColor.withOpacity(0.35)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    ready
                        ? (tr ? 'Hazır' : 'Ready')
                        : (tr ? 'Bağlanıyor' : 'Connecting'),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: ready ? const Color(0xFF4ADE80) : dotColor,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(width: 8),

          // Quick Settings Icon
          IconButton(
            tooltip: tr ? 'Ayarlar' : 'Settings',
            icon: Icon(Icons.settings_outlined, size: 19, color: sub),
            onPressed: () =>
                DesktopSettingPage.switch2page(SettingsTabKey.general),
          ),
        ],
      ),
    );
  }
}

/// Narrow 80px left navigation icon rail (Screenshot 4 layout).
class MrcIconRail extends StatelessWidget {
  const MrcIconRail({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final railBg = isDark ? const Color(0xFF14161D) : const Color(0xFFF7F8FA);
    final border =
        isDark ? const Color(0xFF232732) : const Color(0xFFE4E7EE);
    final fg = isDark ? Colors.white : const Color(0xFF14161A);
    final sub = isDark ? const Color(0xFF8E96A8) : const Color(0xFF646C7C);
    final tr = mrcIsTr();

    return Container(
      width: 84,
      decoration: BoxDecoration(
        color: railBg,
        border: Border(right: BorderSide(color: border, width: 1)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          _RailNavItem(
            icon: Icons.home_outlined,
            label: tr ? 'Ana Sayfa' : 'Home',
            active: true,
            onTap: () {},
          ),
          _RailNavItem(
            icon: Icons.language_rounded,
            label: tr ? 'Ağ' : 'Network',
            onTap: () =>
                DesktopSettingPage.switch2page(SettingsTabKey.network),
          ),
          _RailNavItem(
            icon: Icons.shield_outlined,
            label: tr ? 'Güvenlik' : 'Security',
            onTap: () =>
                DesktopSettingPage.switch2page(SettingsTabKey.safety),
          ),
          _RailNavItem(
            icon: Icons.monitor_outlined,
            label: tr ? 'Görünüm' : 'Display',
            onTap: () =>
                DesktopSettingPage.switch2page(SettingsTabKey.display),
          ),
          _RailNavItem(
            icon: Icons.settings_outlined,
            label: tr ? 'Ayarlar' : 'Settings',
            onTap: () =>
                DesktopSettingPage.switch2page(SettingsTabKey.general),
          ),
          _RailNavItem(
            icon: Icons.info_outline_rounded,
            label: tr ? 'Hakkında' : 'About',
            onTap: () =>
                DesktopSettingPage.switch2page(SettingsTabKey.about),
          ),
          const Spacer(),

          // Compact Theme + Language Switcher
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => MyTheme.changeDarkMode(
                      isDark ? ThemeMode.light : ThemeMode.dark),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1D202A)
                          : const Color(0xFFECEFF4),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isDark
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                          size: 13,
                          color: const Color(0xFFE5484D),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isDark
                              ? (tr ? 'Açık' : 'Light')
                              : (tr ? 'Koyu' : 'Dark'),
                          style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: fg),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () async {
                    final nextLang = tr ? 'en' : 'tr';
                    await bind.mainSetLocalOption(key: 'lang', value: nextLang);
                    Get.forceAppUpdate();
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1D202A)
                          : const Color(0xFFECEFF4),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: border),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      tr ? 'TR' : 'EN',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFE5484D),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 0, 6, 10),
            child: Text(
              tr
                  ? 'Bir MRC Software\nteknolojisi'
                  : 'An MRC Software\ntechnology',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 9,
                height: 1.25,
                color: sub.withOpacity(0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RailNavItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _RailNavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  @override
  State<_RailNavItem> createState() => _RailNavItemState();
}

class _RailNavItemState extends State<_RailNavItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBg = isDark
        ? const Color(0xFFE5484D).withOpacity(0.14)
        : const Color(0xFFE5484D).withOpacity(0.10);
    final hoverBg =
        isDark ? const Color(0xFF1D202A) : const Color(0xFFECEFF4);
    final color = widget.active
        ? const Color(0xFFE5484D)
        : (isDark ? const Color(0xFFB4BAC8) : const Color(0xFF3E4554));

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: InkWell(
        onTap: widget.onTap,
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: widget.active
                ? activeBg
                : (_hover ? hoverBg : Colors.transparent),
            border: widget.active
                ? const Border(
                    left: BorderSide(color: Color(0xFFE5484D), width: 3),
                  )
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 20, color: color),
              const SizedBox(height: 5),
              Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight:
                      widget.active ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Unified Left Info & Quick Actions Column (Screenshot 4 layout).
class MrcLeftInfoColumn extends StatelessWidget {
  final Widget statusWidget;

  const MrcLeftInfoColumn({Key? key, required this.statusWidget})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF161820) : Colors.white;
    final cardBorder =
        isDark ? const Color(0xFF242834) : const Color(0xFFE4E7EE);
    final innerBg =
        isDark ? const Color(0xFF1C1F29) : const Color(0xFFF3F5F8);
    final titleColor = isDark ? Colors.white : const Color(0xFF14161A);
    final subColor =
        isDark ? const Color(0xFF8E96A8) : const Color(0xFF646C7C);
    final tr = mrcIsTr();

    return ChangeNotifierProvider.value(
      value: gFFI.serverModel,
      child: Consumer<ServerModel>(
        builder: (context, model, _) {
          return Container(
            width: 328,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cardBorder),
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Section 1: Your Desktop
                  Row(
                    children: [
                      const Icon(Icons.desktop_windows_rounded,
                          size: 17, color: Color(0xFFE5484D)),
                      const SizedBox(width: 8),
                      Text(
                        tr ? 'Sizin Masaüstünüz' : 'Your Desktop',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr
                        ? 'Bu ID ve belirlediğiniz parola ile cihazınıza erişilebilir.'
                        : 'Your desktop can be accessed with this ID and password.',
                    style: TextStyle(fontSize: 11.5, color: subColor),
                  ),
                  const SizedBox(height: 14),

                  // ID Box
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: innerBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: cardBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(tr ? 'Kimlik (ID)' : 'Device ID',
                                  style: TextStyle(
                                      fontSize: 11, color: subColor)),
                              const SizedBox(height: 4),
                              SelectableText(
                                model.serverId.text,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.0,
                                  color: titleColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF252936)
                                : const Color(0xFFE5E9F0),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: IconButton(
                            tooltip: tr ? 'Kimliği Kopyala' : 'Copy ID',
                            icon: Icon(Icons.copy_rounded,
                                size: 17, color: titleColor.withOpacity(0.85)),
                            onPressed: () {
                              Clipboard.setData(
                                  ClipboardData(text: model.serverId.text));
                              showToast(translate('Copied'));
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Permanent Password Box
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 11),
                    decoration: BoxDecoration(
                      color: innerBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: cardBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  tr ? 'Erişim Parolası' : 'Access Password',
                                  style: TextStyle(
                                      fontSize: 11, color: subColor)),
                              const SizedBox(height: 3),
                              Text(
                                model.verificationMethod ==
                                        'use-permanent-password'
                                    ? (tr
                                        ? '•••••••• (Aktif)'
                                        : '•••••••• (Active)')
                                    : (tr
                                        ? 'Kendi parolanızı belirleyin'
                                        : 'Set your own password'),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: titleColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE5484D),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 11, vertical: 9),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                          icon:
                              const Icon(Icons.lock_outline_rounded, size: 14),
                          label: Text(
                            tr ? 'Parola Belirle' : 'Set Password',
                            style: const TextStyle(
                                fontSize: 11.5, fontWeight: FontWeight.w700),
                          ),
                          onPressed: () => _showMrcSetPasswordDialog(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Green Connection Status Banner
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF22C55E)
                          .withOpacity(isDark ? 0.12 : 0.10),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFF22C55E).withOpacity(0.32),
                      ),
                    ),
                    child: statusWidget,
                  ),

                  const SizedBox(height: 18),
                  Divider(height: 1, color: cardBorder),
                  const SizedBox(height: 16),

                  // Section 2: Quick Actions
                  Row(
                    children: [
                      const Icon(Icons.bolt_rounded,
                          size: 18, color: Color(0xFFE5484D)),
                      const SizedBox(width: 6),
                      Text(
                        tr ? 'Hızlı İşlemler' : 'Quick Actions',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    tr
                        ? 'Sık kullanılan işlemlere tek tıkla erişin.'
                        : 'One-click access to everyday tools.',
                    style: TextStyle(fontSize: 11.5, color: subColor),
                  ),
                  const SizedBox(height: 12),

                  _ProActionRow(
                    icon: Icons.copy_rounded,
                    label: tr ? 'Kimliği Kopyala' : 'Copy Device ID',
                    isDark: isDark,
                    onTap: () {
                      Clipboard.setData(
                          ClipboardData(text: model.serverId.text));
                      showToast(translate('Copied'));
                    },
                  ),
                  const SizedBox(height: 8),
                  _ProActionRow(
                    icon: Icons.workspace_premium_outlined,
                    label: tr
                        ? 'Lisans / MrcRemote Pro'
                        : 'License / MrcRemote Pro',
                    isDark: isDark,
                    onTap: () => showMrcUpgradeDialog(context),
                  ),
                  const SizedBox(height: 8),
                  _ProActionRow(
                    icon: Icons.language_rounded,
                    label: tr ? 'Ağ & Sunucu Ayarları' : 'Network Settings',
                    isDark: isDark,
                    onTap: () => DesktopSettingPage.switch2page(
                        SettingsTabKey.network),
                  ),
                  const SizedBox(height: 8),
                  _ProActionRow(
                    icon: Icons.shield_outlined,
                    label: tr ? 'Güvenlik / Erişim' : 'Security / Access',
                    isDark: isDark,
                    onTap: () =>
                        DesktopSettingPage.switch2page(SettingsTabKey.safety),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProActionRow extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isDark;
  final VoidCallback onTap;

  const _ProActionRow({
    required this.icon,
    required this.label,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_ProActionRow> createState() => _ProActionRowState();
}

class _ProActionRowState extends State<_ProActionRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final border = _hover
        ? const Color(0xFFE5484D).withOpacity(0.55)
        : (widget.isDark ? const Color(0xFF282D3B) : const Color(0xFFE0E4EC));
    final fg = widget.isDark ? Colors.white : const Color(0xFF1A1D24);

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: border),
            gradient: widget.isDark
                ? LinearGradient(
                    colors: [
                      const Color(0xFF1E212B),
                      _hover
                          ? const Color(0xFF2C1E24)
                          : const Color(0xFF241D24),
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  )
                : null,
            color: widget.isDark ? null : const Color(0xFFF5F6FA),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5484D).withOpacity(0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(widget.icon,
                    size: 16, color: const Color(0xFFE5484D)),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  widget.label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  size: 17, color: fg.withOpacity(0.45)),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _showMrcSetPasswordDialog(BuildContext context) async {
  final passCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();
  bool obscure = true;
  String? errorText;
  final tr = mrcIsTr();

  await showDialog(
    context: context,
    builder: (ctx) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      final bg = isDark ? const Color(0xFF1A1D24) : Colors.white;
      final fg = isDark ? Colors.white : const Color(0xFF14161A);
      return StatefulBuilder(
        builder: (ctx, setState) {
          return AlertDialog(
            backgroundColor: bg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            title: Row(
              children: [
                const Icon(Icons.lock_outline_rounded,
                    color: Color(0xFFE5484D), size: 20),
                const SizedBox(width: 8),
                Text(
                  tr ? 'Erişim Parolası Belirle' : 'Set Access Password',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700, color: fg),
                ),
              ],
            ),
            content: SizedBox(
              width: 340,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: passCtrl,
                    obscureText: obscure,
                    decoration: InputDecoration(
                      labelText: tr ? 'Yeni Parola' : 'New Password',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                      suffixIcon: IconButton(
                        icon: Icon(obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined),
                        onPressed: () => setState(() => obscure = !obscure),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: confirmCtrl,
                    obscureText: obscure,
                    decoration: InputDecoration(
                      labelText: tr ? 'Parolayı Onayla' : 'Confirm Password',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        errorText!,
                        style: const TextStyle(
                            color: Color(0xFFE5484D), fontSize: 12),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(tr ? 'İptal' : 'Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE5484D),
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  final p1 = passCtrl.text.trim();
                  final p2 = confirmCtrl.text.trim();
                  if (p1.length < 6) {
                    setState(() => errorText = tr
                        ? 'Parola en az 6 karakter olmalı.'
                        : 'Password must be at least 6 characters.');
                    return;
                  }
                  if (p1 != p2) {
                    setState(() => errorText = tr
                        ? 'Parolalar eşleşmiyor.'
                        : 'Passwords do not match.');
                    return;
                  }
                  await bind.mainSetOption(
                      key: 'verification-method',
                      value: 'use-permanent-password');
                  final ok = await bind.mainSetPermanentPasswordWithResult(
                      password: p1);
                  gFFI.serverModel.updatePasswordModel();
                  if (ctx.mounted) Navigator.of(ctx).pop();
                  showToast(ok
                      ? (tr ? 'Parola kaydedildi' : 'Password saved')
                      : translate('Failed'));
                },
                child: Text(tr ? 'Kaydet' : 'Save'),
              ),
            ],
          );
        },
      );
    },
  );
}
