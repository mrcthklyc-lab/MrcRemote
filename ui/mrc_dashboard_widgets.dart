import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/desktop/pages/desktop_setting_page.dart';
import 'package:flutter_hbb/desktop/widgets/mrc_license.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

class MrcSidebar extends StatelessWidget {
  const MrcSidebar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF15171D) : const Color(0xFFF8F9FB);
    final borderColor =
        isDark ? const Color(0xFF252934) : const Color(0xFFE4E7EE);
    final primaryText = isDark ? Colors.white : const Color(0xFF14161A);
    final subText =
        isDark ? const Color(0xFF8E96A8) : const Color(0xFF646C7C);
    final tr = mrcIsTr();
    final lic = MrcLicenseManager.current();

    return Container(
      width: 228,
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(right: BorderSide(color: borderColor, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Brand Lockup
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 20, 16, 16),
            child: Row(
              children: [
                loadIcon(34),
                const SizedBox(width: 10),
                Expanded(
                  child: RichText(
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                      children: [
                        TextSpan(
                            text: 'M', style: TextStyle(color: primaryText)),
                        const TextSpan(
                            text: 'R',
                            style: TextStyle(color: Color(0xFFE5484D))),
                        TextSpan(
                            text: 'C', style: TextStyle(color: primaryText)),
                        TextSpan(
                          text: ' Remote',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: primaryText.withOpacity(0.88),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Navigation Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                _SidebarNavItem(
                  icon: Icons.home_rounded,
                  label: tr ? 'Ana Sayfa' : 'Home',
                  active: true,
                  onTap: () {},
                ),
                const SizedBox(height: 4),
                _SidebarNavItem(
                  icon: Icons.hub_outlined,
                  label: tr ? 'Ağ' : 'Network',
                  onTap: () =>
                      DesktopSettingPage.switch2page(SettingsTabKey.network),
                ),
                const SizedBox(height: 4),
                _SidebarNavItem(
                  icon: Icons.shield_outlined,
                  label: tr ? 'Güvenlik' : 'Security',
                  onTap: () =>
                      DesktopSettingPage.switch2page(SettingsTabKey.safety),
                ),
                const SizedBox(height: 4),
                _SidebarNavItem(
                  icon: Icons.monitor_outlined,
                  label: tr ? 'Görünüm' : 'Display',
                  onTap: () =>
                      DesktopSettingPage.switch2page(SettingsTabKey.display),
                ),
                const SizedBox(height: 4),
                _SidebarNavItem(
                  icon: Icons.settings_outlined,
                  label: tr ? 'Ayarlar' : 'Settings',
                  onTap: () =>
                      DesktopSettingPage.switch2page(SettingsTabKey.general),
                ),
                const SizedBox(height: 4),
                _SidebarNavItem(
                  icon: Icons.info_outline_rounded,
                  label: tr ? 'Hakkında' : 'About',
                  onTap: () =>
                      DesktopSettingPage.switch2page(SettingsTabKey.about),
                ),
              ],
            ),
          ),

          // License Status Card + Theme/Language Switches + Signature Footer
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Pro / Trial Badge Card
                Obx(() {
                  final isPro = MrcLicenseManager.proVersionRx.value || lic.isPro;
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => showMrcUpgradeDialog(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: isPro
                            ? const Color(0xFF22C55E).withOpacity(0.12)
                            : const Color(0xFFE5484D).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isPro
                              ? const Color(0xFF22C55E).withOpacity(0.45)
                              : const Color(0xFFE5484D).withOpacity(0.5),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isPro
                                ? Icons.verified_rounded
                                : Icons.workspace_premium_rounded,
                            size: 17,
                            color: isPro
                                ? const Color(0xFF22C55E)
                                : const Color(0xFFE5484D),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isPro
                                      ? 'MrcRemote Pro'
                                      : (tr
                                          ? 'Ücretsiz (15 dk)'
                                          : 'Free Trial (15m)'),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: primaryText,
                                  ),
                                ),
                                Text(
                                  isPro
                                      ? (tr ? 'Lisans Aktif' : 'License Active')
                                      : (tr
                                          ? 'Lisansla Yükselt →'
                                          : 'Upgrade to Pro →'),
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: isPro
                                        ? const Color(0xFF22C55E)
                                        : const Color(0xFFE5484D),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),

                // Theme + Language Toggle Row
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(9),
                        onTap: () {
                          MyTheme.changeDarkMode(
                              isDark ? ThemeMode.light : ThemeMode.dark);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1E212B)
                                : const Color(0xFFECEFF4),
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: borderColor),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isDark
                                    ? Icons.light_mode_outlined
                                    : Icons.dark_mode_outlined,
                                size: 15,
                                color: const Color(0xFFE5484D),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isDark
                                    ? (tr ? 'Açık' : 'Light')
                                    : (tr ? 'Koyu' : 'Dark'),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: primaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      borderRadius: BorderRadius.circular(9),
                      onTap: () async {
                        final nextLang = tr ? 'en' : 'tr';
                        await bind.mainSetLocalOption(
                            key: 'lang', value: nextLang);
                        Get.forceAppUpdate();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E212B)
                              : const Color(0xFFECEFF4),
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: borderColor),
                        ),
                        child: Text(
                          tr ? 'TR' : 'EN',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFE5484D),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr
                            ? 'Bir MRC Software teknolojisi'
                            : 'An MRC Software technology',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: subText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tr
                            ? 'RustDesk açık kaynak altyapısı ile'
                            : 'Powered by open-source RustDesk',
                        style: TextStyle(
                          fontSize: 10,
                          color: subText.withOpacity(0.65),
                        ),
                      ),
                    ],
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

class _SidebarNavItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SidebarNavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  @override
  State<_SidebarNavItem> createState() => _SidebarNavItemState();
}

class _SidebarNavItemState extends State<_SidebarNavItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBg = isDark
        ? const Color(0xFFE5484D).withOpacity(0.15)
        : const Color(0xFFE5484D).withOpacity(0.10);
    final hoverBg =
        isDark ? const Color(0xFF1F222C) : const Color(0xFFECEFF4);
    final textColor = widget.active
        ? const Color(0xFFE5484D)
        : (isDark ? const Color(0xFFD2D6E0) : const Color(0xFF2C313C));

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: widget.active
                ? activeBg
                : (_hover ? hoverBg : Colors.transparent),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(widget.icon, size: 18, color: textColor),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight:
                        widget.active ? FontWeight.w700 : FontWeight.w500,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MrcBentoMiddleRow extends StatelessWidget {
  final Widget statusWidget;

  const MrcBentoMiddleRow({Key? key, required this.statusWidget})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1A1D24) : Colors.white;
    final cardBorder =
        isDark ? const Color(0xFF282C38) : const Color(0xFFE4E7EE);
    final fieldBg =
        isDark ? const Color(0xFF12141A) : const Color(0xFFF3F5F8);
    final titleColor = isDark ? Colors.white : const Color(0xFF14161A);
    final subColor =
        isDark ? const Color(0xFF8E96A8) : const Color(0xFF646C7C);
    final tr = mrcIsTr();

    return ChangeNotifierProvider.value(
      value: gFFI.serverModel,
      child: Consumer<ServerModel>(
        builder: (context, model, _) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Card: Your Desktop (ID & Permanent Password)
              Expanded(
                flex: 11,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.desktop_windows_rounded,
                              size: 18, color: Color(0xFFE5484D)),
                          const SizedBox(width: 8),
                          Text(
                            tr ? 'Sizin Masaüstünüz' : 'Your Desktop',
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
                            ? 'Bu ID ve belirlediğiniz parola ile cihazınıza erişilebilir.'
                            : 'Your desktop can be accessed with this ID and your password.',
                        style: TextStyle(fontSize: 11.5, color: subColor),
                      ),
                      const SizedBox(height: 12),

                      // ID Row
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: fieldBg,
                          borderRadius: BorderRadius.circular(10),
                          border: const Border(
                            left: BorderSide(
                                color: Color(0xFFE5484D), width: 3),
                          ),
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
                                  const SizedBox(height: 2),
                                  SelectableText(
                                    model.serverId.text,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.0,
                                      color: titleColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: tr ? 'Kimliği Kopyala' : 'Copy ID',
                              icon: Icon(Icons.copy_rounded,
                                  size: 18, color: subColor),
                              onPressed: () {
                                Clipboard.setData(ClipboardData(
                                    text: model.serverId.text));
                                showToast(translate('Copied'));
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Permanent Password Row
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: fieldBg,
                          borderRadius: BorderRadius.circular(10),
                          border: const Border(
                            left: BorderSide(
                                color: Color(0xFFE5484D), width: 3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                      tr
                                          ? 'Erişim Parolası'
                                          : 'Access Password',
                                      style: TextStyle(
                                          fontSize: 11, color: subColor)),
                                  const SizedBox(height: 3),
                                  Text(
                                    model.verificationMethod ==
                                            'use-permanent-password'
                                        ? (tr
                                            ? '••••••••  (Kalıcı parola aktif)'
                                            : '••••••••  (Permanent password set)')
                                        : (tr
                                            ? 'Kendi parolanızı belirleyin'
                                            : 'Set your own password'),
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: titleColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFE5484D),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              icon: const Icon(Icons.lock_outline_rounded,
                                  size: 15),
                              label: Text(
                                tr ? 'Parola Belirle' : 'Set Password',
                                style: const TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                              onPressed: () =>
                                  _showMrcSetPasswordDialog(context),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 14),

              // Right Card: Quick Actions & System Status
              Expanded(
                flex: 9,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.bolt_rounded,
                              size: 19, color: Color(0xFFE5484D)),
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
                            : 'Quick access to everyday controls.',
                        style: TextStyle(fontSize: 11.5, color: subColor),
                      ),
                      const SizedBox(height: 12),
                      _QuickActionButton(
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
                      _QuickActionButton(
                        icon: Icons.workspace_premium_rounded,
                        label: tr
                            ? 'Lisans / MrcRemote Pro'
                            : 'License / MrcRemote Pro',
                        isDark: isDark,
                        onTap: () => showMrcUpgradeDialog(context),
                      ),
                      const SizedBox(height: 8),
                      _QuickActionButton(
                        icon: Icons.hub_outlined,
                        label: tr ? 'Ağ & Sunucu Ayarları' : 'Network Settings',
                        isDark: isDark,
                        onTap: () => DesktopSettingPage.switch2page(
                            SettingsTabKey.network),
                      ),
                      const SizedBox(height: 8),
                      _QuickActionButton(
                        icon: Icons.shield_outlined,
                        label: tr ? 'Güvenlik / Erişim' : 'Security / Access',
                        isDark: isDark,
                        onTap: () => DesktopSettingPage.switch2page(
                            SettingsTabKey.safety),
                      ),
                      const SizedBox(height: 12),
                      Divider(height: 1, color: cardBorder),
                      const SizedBox(height: 6),
                      statusWidget,
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? const Color(0xFF222631) : const Color(0xFFF3F5F8);
    final border =
        isDark ? const Color(0xFF2F3443) : const Color(0xFFE0E4EC);
    final fg = isDark ? Colors.white : const Color(0xFF1A1D24);

    return InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: const Color(0xFFE5484D)),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                size: 16, color: fg.withOpacity(0.4)),
          ],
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
