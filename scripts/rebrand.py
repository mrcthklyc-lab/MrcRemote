#!/usr/bin/env python3
"""
MrcRemote — RustDesk Open-Source Rebranding Script
Applies custom application name, Windows metadata, icons, and optional
self-hosted server configuration to a fresh rustdesk/rustdesk checkout.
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
        updated = re.sub(pattern, repl, updated)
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

    # 1. Core Rust config (APP_NAME + optional default server/key)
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

    # 2. Windows Runner.rc metadata (File Properties -> Details)
    runner_rc = rustdesk_dir / "flutter" / "windows" / "runner" / "Runner.rc"
    replace_in_file(
        runner_rc,
        [
            (r'VALUE "CompanyName",\s*"[^"]*"', f'VALUE "CompanyName", "{company}\\0"'),
            (r'VALUE "FileDescription",\s*"[^"]*"', f'VALUE "FileDescription", "{app_name} Remote Desktop\\0"'),
            (r'VALUE "InternalName",\s*"[^"]*"', f'VALUE "InternalName", "{app_slug}\\0"'),
            (r'VALUE "LegalCopyright",\s*"[^"]*"', f'VALUE "LegalCopyright", "Copyright (C) {company}\\0"'),
            (r'VALUE "OriginalFilename",\s*"[^"]*"', f'VALUE "OriginalFilename", "{app_name}.exe\\0"'),
            (r'VALUE "ProductName",\s*"[^"]*"', f'VALUE "ProductName", "{app_name}\\0"'),
        ],
    )

    # 3. Windows Flutter main.cpp window title
    main_cpp = rustdesk_dir / "flutter" / "windows" / "runner" / "main.cpp"
    replace_in_file(
        main_cpp,
        [
            (r'L"RustDesk"', f'L"{app_name}"'),
            (r'"RustDesk"', f'"{app_name}"'),
        ],
    )

    # 4. Windows manifest / build.rs metadata if present
    build_rs = rustdesk_dir / "build.rs"
    replace_in_file(
        build_rs,
        [
            (r'set\("ProductName",\s*"RustDesk"\)', f'set("ProductName", "{app_name}")'),
            (r'set\("FileDescription",\s*"RustDesk"\)', f'set("FileDescription", "{app_name} Remote Desktop")'),
            (r'set\("CompanyName",\s*"[^"]*"\)', f'set("CompanyName", "{company}")'),
        ],
    )

    # 5. Replace application & tray icons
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
