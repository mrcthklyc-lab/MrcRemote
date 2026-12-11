#!/usr/bin/env python3
"""
MrcRemote — Full RustDesk Open-Source Rebranding Script
Updates app name, Windows service & tray strings, UI language strings,
Windows executable metadata, icons, and optional self-hosted server config.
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
        updated = re.sub(pattern, lambda _m, r=repl: r, updated)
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
    """Replace user-facing 'RustDesk' text in translation values (keeps URLs intact)."""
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
            # Only replace inside the translated value (second quoted string on a tuple line)
            # and never corrupt URLs like https://rustdesk.com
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


def rebrand(
    rustdesk_dir: Path,
    assets_dir: Path,
    app_name: str,
    company: str,
    rendezvous_server: str = "",
    rs_pub_key: str = "",
) -> None:
    app_slug = re.sub(r"[^a-zA-Z0-9_-]+", "", app_name).lower() or "mrcremote"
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

    # 3. Translation / UI language files (Turkish, English, etc.)
    rebrand_lang_files(rustdesk_dir, app_name)

    # 4. Windows Runner.rc metadata (File Properties -> Details)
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

    # 5. Windows Flutter main.cpp window title
    main_cpp = rustdesk_dir / "flutter" / "windows" / "runner" / "main.cpp"
    replace_in_file(
        main_cpp,
        [
            (r'L"RustDesk"', f'L"{app_name}"'),
            (r'"RustDesk"', f'"{app_name}"'),
        ],
    )

    # 6. build.rs Windows resource metadata
    build_rs = rustdesk_dir / "build.rs"
    replace_in_file(
        build_rs,
        [
            (r'set\("ProductName",\s*"RustDesk"\)', f'set("ProductName", "{app_name}")'),
            (r'set\("FileDescription",\s*"RustDesk"\)', f'set("FileDescription", "{app_name} Remote Desktop")'),
            (r'set\("CompanyName",\s*"[^"]*"\)', f'set("CompanyName", "{company}")'),
        ],
    )

    # 7. Replace application & tray icons
    ico_src = assets_dir / "icon.ico"
    png_512 = assets_dir / "icon.png"
    png_128 = assets_dir / "icon_128x128.png"
    png_32 = assets_dir / "icon_32x32.png"

    icon_targets = [
        (ico_src, rustdesk_dir / "res" / "icon.ico"),
        (ico_src, rustdesk_dir / "res" / "tray-icon.ico"),
        (ico_src, rustdesk_dir / "flutter" / "windows" / "runner" / "resources" / "app_icon.ico"),
        (ico_src, rustdesk_dir / "flutter" / "assets" / "tray_icon.ico"),
        (png_512, rustdesk_dir / "flutter" / "assets" / "icon.png"),
        (png_128, rustdesk_dir / "res" / "128x128.png"),
        (png_32, rustdesk_dir / "res" / "32x32.png"),
        (png_32, rustdesk_dir / "flutter" / "assets" / "tray_icon.png"),
    ]
    for src, dst in icon_targets:
        copy_if_target_dir_exists(src, dst)

    print("=== Rebranding completed successfully ===")


def main() -> None:
    parser = argparse.ArgumentParser(description="Rebrand RustDesk source tree")
    parser.add_argument("--rustdesk-dir", required=True, help="Path to cloned rustdesk/rustdesk repo")
    parser.add_argument("--assets-dir", required=True, help="Path to MrcRemote assets folder")
    parser.add_argument("--app-name", default=os.environ.get("APP_NAME", "MrcRemote"))
    parser.add_argument("--company", default=os.environ.get("COMPANY_NAME", "MrcRemote"))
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
