#!/usr/bin/env python3
"""
KalayDesk — Full RustDesk Open-Source Rebranding & UI Theme Script
Applies:
  1. Custom app name, Windows service/tray names, and metadata (Runner.rc, main.cpp, build.rs)
  2. Complete user-facing 'RustDesk' -> 'KalayDesk' text cleanup (src/lang/*.rs + flutter/lib/**/*.dart)
  3. All 16 application, header, SVG, PNG, and Windows ICO logo assets
  4. KalayDesk Dark Anthracite (#121418 / #1C1E24) + Coral-Red (#1D72F2) UI theme overhaul,
     custom sidebar brand header, and removal of RustDesk pricing promo links.
"""

from __future__ import annotations

import argparse
import os
import re
import shutil
from pathlib import Path


def replace_in_file(path: Path, patterns: list[tuple[str, str]]) -> bool:
    if not path.is_file():
        return False
    original = path.read_text(encoding="utf-8", errors="ignore")
    updated = original
    for pattern, repl in patterns:
        updated = re.sub(pattern, lambda _m, r=repl: r, updated, flags=re.DOTALL)
    if updated != original:
        path.write_text(updated, encoding="utf-8")
        print(f"[UPDATED] {path}")
        return True
    return False


def copy_if_target_dir_exists(src: Path, dst: Path) -> bool:
    if not src.is_file() or not dst.parent.is_dir():
        return False
    shutil.copy2(src, dst)
    print(f"[ICON]    {dst}")
    return True


def rebrand_lang_files(rustdesk_dir: Path, app_name: str) -> None:
    """Replace user-facing 'RustDesk' text in all translation values (preserves URLs)."""
    lang_dir = rustdesk_dir / "src" / "lang"
    if not lang_dir.is_dir():
        return
    count = 0
    for rs_file in sorted(lang_dir.glob("*.rs")):
        if rs_file.name == "mod.rs":
            continue
        original = rs_file.read_text(encoding="utf-8", errors="ignore")
        lines = original.splitlines(keepends=True)
        changed = False
        new_lines = []
        for line in lines:
            if '", "' in line and "RustDesk" in line and "http" not in line.lower():
                key_part, sep, val_part = line.partition('", "')
                new_val = val_part.replace("RustDesk", app_name)
                if new_val != val_part:
                    line = key_part + sep + new_val
                    changed = True
            new_lines.append(line)
        if changed:
            rs_file.write_text("".join(new_lines), encoding="utf-8")
            count += 1
    print(f"[LANG]    Updated {count} language files in {lang_dir}")


def rebrand_flutter_ui_strings(rustdesk_dir: Path, app_name: str) -> None:
    """Safely replace user-facing 'RustDesk' string literals in Flutter Dart UI files."""
    lib_dir = rustdesk_dir / "flutter" / "lib"
    if not lib_dir.is_dir():
        return
    count = 0
    # Only touch literal UI display strings (never imports, URLs, or package/class identifiers)
    literal_replacements = [
        ("'RustDesk Remote Desktop'", f"'{app_name} Remote Desktop'"),
        ('"RustDesk Remote Desktop"', f'"{app_name} Remote Desktop"'),
        ("'RustDesk'", f"'{app_name}'"),
        ('"RustDesk"', f'"{app_name}"'),
    ]
    for dart_file in sorted(lib_dir.rglob("*.dart")):
        original = dart_file.read_text(encoding="utf-8", errors="ignore")
        if "RustDesk" not in original:
            continue
        lines = original.splitlines(keepends=True)
        changed = False
        new_lines = []
        for line in lines:
            stripped = line.strip()
            if (
                stripped.startswith("import ")
                or stripped.startswith("export ")
                or "http" in line.lower()
                or "rustdesk.com" in line.lower()
            ):
                new_lines.append(line)
                continue
            updated_line = line
            for old, new in literal_replacements:
                if old in updated_line:
                    updated_line = updated_line.replace(old, new)
            if updated_line != line:
                changed = True
            new_lines.append(updated_line)
        if changed:
            dart_file.write_text("".join(new_lines), encoding="utf-8")
            count += 1
    print(f"[DART]    Updated user-facing strings in {count} Flutter UI files")


def apply_kalaydesk_ui_theme(rustdesk_dir: Path, assets_dir: Path, app_name: str, company: str = "Kalaytech") -> None:
    """Apply KalayDesk Dark Anthracite + Coral-Red (#1D72F2) theme and clean brand header."""
    # 1. flutter/lib/common.dart: palette, dark default theme, and custom brand header
    common_dart = rustdesk_dir / "flutter" / "lib" / "common.dart"
    custom_logo_widget = """Widget loadLogo() => Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final primaryText = isDark ? Colors.white : const Color(0xFF061A3A);
        final subText = isDark ? const Color(0xFFA1A1AA) : const Color(0xFF566B85);
        return Container(
          margin: const EdgeInsets.fromLTRB(14, 16, 14, 12),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF111114) : const Color(0xFFF4F7FB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? const Color(0xFF27272A) : const Color(0xFFE2E9F3),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              loadIcon(34),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  'KalayDesk',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                    color: primaryText,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );"""

    replace_in_file(
        common_dart,
        [
            # Signature KalayDesk Coral-Red accent & refined anthracite dark palette
            (r"static const Color accent = Color\(0xFF0071FF\);",
             "static const Color accent = Color(0xFF1D72F2);"),
            (r"static const Color accent50 = Color\(0x770071FF\);",
             "static const Color accent50 = Color(0x771D72F2);"),
            (r"static const Color accent80 = Color\(0xAA0071FF\);",
             "static const Color accent80 = Color(0xAA3B8BF5);"),
            (r"static const Color canvasColor = Color\(0xFF212121\);",
             "static const Color canvasColor = Color(0xFF0D0D10);"),
            (r"static const Color idColor = Color\(0xFF00B6F0\);",
             "static const Color idColor = Color(0xFF3B8BF5);"),
            (r"static const Color button = Color\(0xFF2C8CFF\);",
             "static const Color button = Color(0xFF1D72F2);"),
            (r"scaffoldBackgroundColor: Colors\.white,",
             "scaffoldBackgroundColor: Color(0xFFF4F7FB),"),
            (r"scaffoldBackgroundColor: Color\(0xFF18191E\),",
             "scaffoldBackgroundColor: Color(0xFF000000),"),
            (r"dialogBackgroundColor: Color\(0xFF18191E\),",
             "dialogBackgroundColor: Color(0xFF111114),"),
            (r"cardColor: Color\(0xFF24252B\),",
             "cardColor: Color(0xFF111114),"),
            (r"primary: Colors\.blue, secondary: accent,",
             "primary: accent, secondary: accent,"),
            # Default to sleek Dark Mode when user has not explicitly picked a theme yet
            (r"return ThemeMode\.system;",
             "return ThemeMode.dark;"),
            # Custom branded KalayDesk sidebar header
            (r"Widget loadLogo\(\) => const _Logo\(\);",
             custom_logo_widget),
        ],
    )

    # 2. Copy custom KalayDesk Bento Dashboard + Licensing widgets
    for fname in ("mrc_license.dart", "mrc_dashboard_widgets.dart"):
        ui_widget_src = assets_dir.parent / "ui" / fname
        ui_widget_dst = rustdesk_dir / "flutter" / "lib" / "desktop" / "widgets" / fname
        if ui_widget_src.is_file() and ui_widget_dst.parent.is_dir():
            shutil.copy2(ui_widget_src, ui_widget_dst)
            print(f"[UI]      {ui_widget_dst}")

    # 3. flutter/lib/desktop/pages/desktop_home_page.dart: MrcTopBar + MrcIconRail (Screenshot 4 layout)
    home_dart = rustdesk_dir / "flutter" / "lib" / "desktop" / "pages" / "desktop_home_page.dart"
    replace_in_file(
        home_dart,
        [
            (r"import '\.\./widgets/button\.dart';",
             "import '../widgets/button.dart';\nimport '../widgets/mrc_dashboard_widgets.dart';"),
            (r"const borderColor = Color\(0xFF2F65BA\);",
             "const borderColor = Color(0xFF1D72F2);"),
            (r"return _buildBlock\(\s*child:\s*Row\(\s*crossAxisAlignment:\s*CrossAxisAlignment\.start,\s*children:\s*\[\s*buildLeftPane\(context\),\s*if \(!isIncomingOnly\) const VerticalDivider\(width:\s*1\),\s*if \(!isIncomingOnly\) Expanded\(child:\s*buildRightPane\(context\)\),\s*\],\s*\)\);",
             "return _buildBlock(\n        child: isIncomingOnly\n            ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [buildLeftPane(context)])\n            : Column(\n                children: [\n                  const MrcTopBar(),\n                  Expanded(\n                    child: Row(\n                      crossAxisAlignment: CrossAxisAlignment.start,\n                      children: [\n                        const MrcIconRail(),\n                        Expanded(child: buildRightPane(context)),\n                      ],\n                    ),\n                  ),\n                ],\n              ));"),
        ],
    )

    # 4. flutter/lib/desktop/pages/connection_page.dart: Screenshot 4 Two-Column Pro Dashboard
    conn_dart = rustdesk_dir / "flutter" / "lib" / "desktop" / "pages" / "connection_page.dart"
    bento_build_method = """  @override
  Widget build(BuildContext context) {
    final isOutgoingOnly = bind.isOutgoingOnly();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF111114) : Colors.white;
    final cardBorder =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE2E9F3);
    final titleColor = isDark ? Colors.white : const Color(0xFF061A3A);
    final subColor =
        isDark ? const Color(0xFFA1A1AA) : const Color(0xFF566B85);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!isOutgoingOnly) ...[
            MrcLeftInfoColumn(statusWidget: OnlineStatusWidget()),
            const SizedBox(width: 16),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Right Hero Card: Control Remote Desktop (subtle crimson ambient glow)
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: cardBorder),
                    gradient: isDark
                        ? const RadialGradient(
                            center: Alignment(0.1, 0.8),
                            radius: 1.4,
                            colors: [
                              Color(0xFF061A3A),
                              Color(0xFF111114),
                            ],
                          )
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1D72F2)
                                  .withOpacity(isDark ? 0.16 : 0.10),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF1D72F2).withOpacity(0.3),
                              ),
                            ),
                            child: const Icon(
                              Icons.connected_tv_rounded,
                              size: 24,
                              color: Color(0xFF1D72F2),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _buildRemoteIDTextField(context),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),
                const MrcTelemetryStrip(),
                const SizedBox(height: 12),

                // Bottom Right Card: Saved Devices + Recent Devices / Peer Tabs
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    mrcText('Cihazlar & Son Bağlantılar', 'Devices & Recent Sessions'),
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: titleColor,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    mrcText(
                                        'Kayıtlı bilgisayarlarınız ve yakın zamanda bağlandığınız cihazlar',
                                        'Your saved computers and recently connected devices'),
                                    style: TextStyle(fontSize: 11.5, color: subColor),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const MrcSavedDevicesBar(),
                        const SizedBox(height: 10),
                        Expanded(child: PeerTabPage()),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }"""

    replace_in_file(
        conn_dart,
        [
            (r"import '\.\./\.\./desktop/widgets/material_mod_popup_menu\.dart' as mod_menu;",
             "import '../../desktop/widgets/material_mod_popup_menu.dart' as mod_menu;\nimport '../widgets/mrc_license.dart';\nimport '../widgets/mrc_dashboard_widgets.dart';"),
            (r"if \(!isIncomingOnly\) setupServerWidget\(\),",
             "// setupServerWidget hidden for KalayDesk"),
            (r"  @override\s*Widget build\(BuildContext context\) \{\s*final isOutgoingOnly = bind\.isOutgoingOnly\(\);\s*return Column\(.*?OnlineStatusWidget\(\)\s*\],\s*\);\s*\}",
             bento_build_method),
        ],
    )

    # 5b. flutter/lib/common/widgets/peers_view.dart: Replace sad-face empty state with clean modern KalayDesk empty state
    peers_view_dart = rustdesk_dir / "flutter" / "lib" / "common" / "widgets" / "peers_view.dart"
    modern_empty_state = """                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1D72F2).withOpacity(0.10),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.devices_rounded,
                    color: Color(0xFF1D72F2),
                    size: 32,
                  ),
                ).paddingOnly(bottom: 12),
                Text(
                  mrcText(
                    'Henüz kayıtlı oturum bulunmuyor',
                    'No recent sessions yet',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).textTheme.titleLarge?.color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  mrcText(
                    'Yukarıdan bir cihaz ID\'si girerek bağlanın veya sık kullandığınız bilgisayarları kaydedin.',
                    'Enter a remote device ID above to connect, or save your frequent computers.',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).tabBarTheme.labelColor?.withOpacity(0.75),
                  ),
                ),"""
    replace_in_file(
        peers_view_dart,
        [
            (r"import 'package:flutter/material\.dart';",
             "import 'package:flutter/material.dart';\nimport 'package:flutter_hbb/desktop/widgets/mrc_license.dart';"),
            (r"                Icon\(\s*Icons\.sentiment_very_dissatisfied_rounded,.*?color: Theme\.of\(context\)\.tabBarTheme\.labelColor,\s*\),\s*\),",
             modern_empty_state),
        ],
    )

    # 5. flutter/lib/desktop/pages/remote_page.dart: 15-minute free trial session limiter
    remote_dart = rustdesk_dir / "flutter" / "lib" / "desktop" / "pages" / "remote_page.dart"
    trial_init_hook = """  Timer? _pointerLockCenterDebounceTimer;
  Timer? _mrcTrialWarnTimer;
  Timer? _mrcTrialEndTimer;"""
    trial_start_hook = """    _ffi.canvasModel.initializeEdgeScrollFallback(this);
    if (!MrcLicenseManager.isPro()) {
      _mrcTrialWarnTimer = Timer(const Duration(minutes: kMrcFreeSessionMinutes - 2), () {
        if (mounted && !MrcLicenseManager.isPro()) {
          showToast(mrcText(
            'Ücretsiz oturumun bitmesine 2 dakika kaldı.',
            '2 minutes remaining in your free trial session.',
          ));
        }
      });
      _mrcTrialEndTimer = Timer(const Duration(minutes: kMrcFreeSessionMinutes), () {
        if (mounted && !MrcLicenseManager.isPro()) {
          _ffi.close();
          if (widget.tabController != null) {
            widget.tabController!.closeBy(widget.id);
          }
          Future.delayed(const Duration(milliseconds: 250), () {
            final ctx = Get.context;
            if (ctx != null) {
              showMrcUpgradeDialog(ctx, reasonExpired: true);
            }
          });
        }
      });
    }"""
    replace_in_file(
        remote_dart,
        [
            (r"import 'package:flutter/material\.dart';",
             "import 'package:flutter/material.dart';\nimport 'package:flutter_hbb/desktop/widgets/mrc_license.dart';"),
            (r"  Timer\? _pointerLockCenterDebounceTimer;",
             trial_init_hook),
            (r"    _ffi\.canvasModel\.initializeEdgeScrollFallback\(this\);",
             trial_start_hook),
            (r"_pointerLockCenterDebounceTimer\?\.cancel\(\);",
             "_pointerLockCenterDebounceTimer?.cancel();\n    _mrcTrialWarnTimer?.cancel();\n    _mrcTrialEndTimer?.cancel();"),
        ],
    )
    setting_dart = rustdesk_dir / "flutter" / "lib" / "desktop" / "pages" / "desktop_setting_page.dart"
    replace_in_file(
        setting_dart,
        [
            # Remove Account (Hesap) & Printer (Yazıcı) tabs from Settings completely
            (r"if \(!bind\.isDisableAccount\(\)\)\s*SettingsTabKey\.account,",
             "// Account tab hidden for KalayDesk"),
            (r"if \(isWindows &&\s*!bind\.isDisableSettings\(\) &&\s*bind\.mainGetBuildinOption\(key:\s*kOptionHideRemotePrinterSetting\) != 'Y'\)\s*SettingsTabKey\.printer,",
             "// Printer tab hidden for KalayDesk"),
            # Replace Network icon in Settings with modern globe icon
            (r"Icons\.link_outlined,\s*Icons\.link",
             "Icons.language_rounded, Icons.language_rounded"),
            (r"Icons\.enhanced_encryption_outlined,\s*Icons\.enhanced_encryption",
             "Icons.shield_outlined, Icons.shield_rounded"),
            # Modernize Settings cards with sleek rounded borders matching KalayDesk Pro Dashboard
            (r"color:\s*Theme\.of\(context\)\.cardColor,\s*borderRadius:\s*BorderRadius\.circular\(6\)",
             "color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF27272A) : const Color(0xFFE2E9F3))"),
            # Remove rustdesk.com Privacy Statement & Website links from About page
            (r"InkWell\(\s*onTap:\s*\(\)\s*\{\s*launchUrlString\('https://rustdesk\.com/privacy\.html'\);\s*\},.*?marginSymmetric\(vertical:\s*4\.0\)\),",
             "const SizedBox.shrink(),"),
            (r"InkWell\(\s*onTap:\s*\(\)\s*\{\s*launchUrlString\('https://rustdesk\.com'\);\s*\},.*?marginSymmetric\(vertical:\s*4\.0\)\),",
             "const SizedBox.shrink(),"),
            # Replace blue About box (#2c8cff) with dark anthracite + coral-red bordered card
            (r"decoration:\s*const BoxDecoration\(color:\s*Color\(0xFF2c8cff\)\),",
             "decoration: BoxDecoration(color: const Color(0xFF111114), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFF1D72F2), width: 1.5)),"),
            # Replace Purslane Tech Pte. Ltd. copyright and default slogan
            (r"Purslane Tech Pte\. Ltd\.",
             f"{company}"),
            (r"translate\('Slogan_tip'\)",
             f"'{company} — Dijital Çözümler & Yazılım'"),
        ],
    )


def rebrand(
    rustdesk_dir: Path,
    assets_dir: Path,
    app_name: str,
    company: str,
    rendezvous_server: str = "",
    rs_pub_key: str = "",
) -> None:
    app_slug = re.sub(r"[^a-zA-Z0-9_-]+", "", app_name).lower() or "kalaydesk"
    print(f"=== Rebranding RustDesk at {rustdesk_dir} -> {app_name} ({app_slug}) ===")

    # 1. Core Rust config (APP_NAME, ORG, optional server/key)
    config_rs = rustdesk_dir / "libs" / "hbb_common" / "src" / "config.rs"
    config_patterns: list[tuple[str, str]] = [
        (r'pub static ref APP_NAME:\s*RwLock<String>\s*=\s*RwLock::new\("RustDesk"\.to_owned\(\)\);',
         f'pub static ref APP_NAME: RwLock<String> = RwLock::new("{app_name}".to_owned());'),
        (r'pub const APP_NAME:\s*&str\s*=\s*"RustDesk";',
         f'pub const APP_NAME: &str = "{app_name}";'),
        (r'pub const ORG:\s*&str\s*=\s*"RustDesk";',
         f'pub const ORG: &str = "{company}";'),
    ]
    if rendezvous_server:
        config_patterns.append(
            (r'pub const RENDEZVOUS_SERVERS:\s*&\[&str\]\s*=\s*&\[[^\]]*\];',
             f'pub const RENDEZVOUS_SERVERS: &[&str] = &["{rendezvous_server}"];')
        )
    if rs_pub_key:
        config_patterns.append(
            (r'pub const RS_PUB_KEY:\s*&str\s*=\s*"[^"]*";',
             f'pub const RS_PUB_KEY: &str = "{rs_pub_key}";')
        )
    replace_in_file(config_rs, config_patterns)

    # 2. Windows Service & System Tray display names / descriptions
    for rel in [
        "src/platform/windows.rs",
        "src/tray.rs",
        "src/server/service.rs",
    ]:
        replace_in_file(
            rustdesk_dir / rel,
            [
                (r'"RustDesk Service"', f'"{app_name} Service"'),
                (r'"RustDesk Tray"', f'"{app_name} Tray"'),
                (r'"RustDesk"', f'"{app_name}"'),
            ],
        )

    # 3. Translation / UI language files + Flutter Dart user-facing strings
    rebrand_lang_files(rustdesk_dir, app_name)
    rebrand_flutter_ui_strings(rustdesk_dir, app_name)

    # 4. KalayDesk UI theme overhaul (Dark Anthracite + Coral-Red + Bento Dashboard + About)
    apply_kalaydesk_ui_theme(rustdesk_dir, assets_dir, app_name, company)

    # 5. Windows Runner.rc metadata (File Properties -> Details)
    # Note: upstream Runner.rc already appends `"\0"` after each quoted value.
    runner_rc = rustdesk_dir / "flutter" / "windows" / "runner" / "Runner.rc"
    replace_in_file(
        runner_rc,
        [
            (r'VALUE "CompanyName",\s*"[^"]*"', f'VALUE "CompanyName", "{company}"'),
            (r'VALUE "FileDescription",\s*"[^"]*"', f'VALUE "FileDescription", "{app_name} Remote Desktop"'),
            (r'VALUE "InternalName",\s*"[^"]*"', f'VALUE "InternalName", "{app_slug}"'),
            (r'VALUE "LegalCopyright",\s*"[^"]*"', f'VALUE "LegalCopyright", "Copyright (C) {company}"'),
            (r'VALUE "OriginalFilename",\s*"[^"]*"', f'VALUE "OriginalFilename", "{app_name}.exe"'),
            (r'VALUE "ProductName",\s*"[^"]*"', f'VALUE "ProductName", "{app_name}"'),
        ],
    )

    # 6. Windows Flutter main.cpp window title
    main_cpp = rustdesk_dir / "flutter" / "windows" / "runner" / "main.cpp"
    replace_in_file(
        main_cpp,
        [
            (r'L"RustDesk"', f'L"{app_name}"'),
            (r'"RustDesk"', f'"{app_name}"'),
        ],
    )

    # 7. build.rs Windows resource metadata
    build_rs = rustdesk_dir / "build.rs"
    replace_in_file(
        build_rs,
        [
            (r'set\("ProductName",\s*"RustDesk"\)', f'set("ProductName", "{app_name}")'),
            (r'set\("FileDescription",\s*"RustDesk"\)', f'set("FileDescription", "{app_name} Remote Desktop")'),
            (r'set\("CompanyName",\s*"[^"]*"\)', f'set("CompanyName", "{company}")'),
        ],
    )

    # 8. Replace ALL application, header, SVG & tray icons across res/ and flutter/
    ico_src = assets_dir / "icon.ico"
    svg_src = assets_dir / "icon.svg"
    png_512 = assets_dir / "icon.png"
    png_256 = assets_dir / "icon_256x256.png"
    png_128 = assets_dir / "icon_128x128.png"
    png_64 = assets_dir / "icon_64x64.png"
    png_32 = assets_dir / "icon_32x32.png"

    icon_targets = [
        (ico_src, rustdesk_dir / "res" / "icon.ico"),
        (ico_src, rustdesk_dir / "res" / "tray-icon.ico"),
        (ico_src, rustdesk_dir / "flutter" / "windows" / "runner" / "resources" / "app_icon.ico"),
        (ico_src, rustdesk_dir / "flutter" / "assets" / "tray_icon.ico"),
        (svg_src, rustdesk_dir / "flutter" / "assets" / "icon.svg"),
        (svg_src, rustdesk_dir / "res" / "logo.svg"),
        (svg_src, rustdesk_dir / "res" / "logo-header.svg"),
        (svg_src, rustdesk_dir / "res" / "scalable.svg"),
        (png_512, rustdesk_dir / "res" / "icon.png"),
        (png_512, rustdesk_dir / "res" / "mac-icon.png"),
        (png_512, rustdesk_dir / "flutter" / "assets" / "icon.png"),
        (png_256, rustdesk_dir / "res" / "128x128@2x.png"),
        (png_128, rustdesk_dir / "res" / "128x128.png"),
        (png_64, rustdesk_dir / "res" / "64x64.png"),
        (png_32, rustdesk_dir / "res" / "32x32.png"),
        (png_32, rustdesk_dir / "flutter" / "assets" / "tray_icon.png"),
    ]
    for src, dst in icon_targets:
        copy_if_target_dir_exists(src, dst)

    print("=== Rebranding completed successfully ===")


def main() -> None:
    parser = argparse.ArgumentParser(description="Rebrand RustDesk source tree")
    parser.add_argument("--rustdesk-dir", required=True, help="Path to cloned rustdesk/rustdesk repo")
    parser.add_argument("--assets-dir", required=True, help="Path to KalayDesk assets folder")
    parser.add_argument("--app-name", default=os.environ.get("APP_NAME", "KalayDesk"))
    parser.add_argument("--company", default=os.environ.get("COMPANY_NAME", "Kalaytech"))
    parser.add_argument("--rendezvous-server", default=os.environ.get("RENDEZVOUS_SERVER", ""))
    parser.add_argument("--rs-pub-key", default=os.environ.get("RS_PUB_KEY", ""))
    args = parser.parse_args()

    rebrand(
        rustdesk_dir=Path(args.rustdesk_dir).resolve(),
        assets_dir=Path(args.assets_dir).resolve(),
        app_name=args.app_name,
        company=args.company,
        rendezvous_server=args.rendezvous_server.strip(),
        rs_pub_key=args.rs_pub_key.strip(),
    )


if __name__ == "__main__":
    main()
