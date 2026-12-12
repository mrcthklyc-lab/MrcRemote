import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/desktop/pages/desktop_setting_page.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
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

    return Container(
      width: 224,
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(right: BorderSide(color: borderColor, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Brand Lockup
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 20, 16, 18),
            child: Row(
              children: [
                loadIcon(34),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RichText(
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                          ),
                          children: [
                            TextSpan(
                                text: 'M',
                                style: TextStyle(color: primaryText)),
                            const TextSpan(
                                text: 'R',
                                style: TextStyle(color: Color(0xFFE5484D))),
                            TextSpan(
                                text: 'C',
                                style: TextStyle(color: primaryText)),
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
                    ],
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
                  label: 'Ana Sayfa',
                  active: true,
                  onTap: () {},
                ),
                const SizedBox(height: 4),
                _SidebarNavItem(
                  icon: Icons.hub_outlined,
                  label: 'Ağ',
                  onTap: () =>
                      DesktopSettingPage.switch2page(SettingsTabKey.network),
                ),
                const SizedBox(height: 4),
                _SidebarNavItem(
                  icon: Icons.shield_outlined,
                  label: 'Güvenlik',
                  onTap: () =>
                      DesktopSettingPage.switch2page(SettingsTabKey.safety),
                ),
                const SizedBox(height: 4),
                _SidebarNavItem(
                  icon: Icons.monitor_outlined,
                  label: 'Görünüm',
                  onTap: () =>
                      DesktopSettingPage.switch2page(SettingsTabKey.display),
                ),
                const SizedBox(height: 4),
                _SidebarNavItem(
                  icon: Icons.settings_outlined,
                  label: 'Ayarlar',
                  onTap: () =>
                      DesktopSettingPage.switch2page(SettingsTabKey.general),
                ),
                const SizedBox(height: 4),
                _SidebarNavItem(
                  icon: Icons.info_outline_rounded,
                  label: 'Hakkında',
                  onTap: () =>
                      DesktopSettingPage.switch2page(SettingsTabKey.about),
                ),
              ],
            ),
          ),

          // Theme Toggle + Brand Footer
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    MyTheme.changeDarkMode(
                        isDark ? ThemeMode.light : ThemeMode.dark);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1E212B)
                          : const Color(0xFFECEFF4),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isDark
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                          size: 16,
                          color: const Color(0xFFE5484D),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isDark ? 'Açık Tema' : 'Koyu Tema',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: primaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    'MRC Software',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: subText,
                    ),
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

    return ChangeNotifierProvider.value(
      value: gFFI.serverModel,
      child: Consumer<ServerModel>(
        builder: (context, model, _) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Card: Your Desktop (ID & Password)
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
                            'Sizin Masaüstünüz',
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
                        'Bu ID ve parola ile cihazınıza güvenli erişim sağlanabilir.',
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
                                  Text('Kimlik (ID)',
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
                              tooltip: 'Kimliği Kopyala',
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

                      // Password Row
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
                                  Text('Tek Kullanımlık Parola',
                                      style: TextStyle(
                                          fontSize: 11, color: subColor)),
                                  const SizedBox(height: 2),
                                  SelectableText(
                                    model.serverPasswd.text,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.6,
                                      color: titleColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Parolayı Kopyala',
                              icon: Icon(Icons.copy_rounded,
                                  size: 17, color: subColor),
                              onPressed: () {
                                Clipboard.setData(ClipboardData(
                                    text: model.serverPasswd.text));
                                showToast(translate('Copied'));
                              },
                            ),
                            IconButton(
                              tooltip: translate('Refresh Password'),
                              icon: Icon(Icons.refresh_rounded,
                                  size: 18, color: subColor),
                              onPressed: () =>
                                  bind.mainUpdateTemporaryPassword(),
                            ),
                            IconButton(
                              tooltip: translate('Change Password'),
                              icon: Icon(Icons.edit_outlined,
                                  size: 17, color: subColor),
                              onPressed: () =>
                                  DesktopSettingPage.switch2page(
                                      SettingsTabKey.safety),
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
                            'Hızlı İşlemler',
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
                        'Sık kullanılan işlemlere tek tıkla erişin.',
                        style: TextStyle(fontSize: 11.5, color: subColor),
                      ),
                      const SizedBox(height: 12),
                      _QuickActionButton(
                        icon: Icons.share_outlined,
                        label: 'ID ve Parolayı Kopyala',
                        isDark: isDark,
                        onTap: () {
                          final txt =
                              'MrcRemote ID: ${model.serverId.text} | Parola: ${model.serverPasswd.text}';
                          Clipboard.setData(ClipboardData(text: txt));
                          showToast(translate('Copied'));
                        },
                      ),
                      const SizedBox(height: 8),
                      _QuickActionButton(
                        icon: Icons.hub_outlined,
                        label: 'Ağ & Sunucu Ayarları',
                        isDark: isDark,
                        onTap: () => DesktopSettingPage.switch2page(
                            SettingsTabKey.network),
                      ),
                      const SizedBox(height: 8),
                      _QuickActionButton(
                        icon: Icons.shield_outlined,
                        label: 'Güvenlik / Erişim',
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
