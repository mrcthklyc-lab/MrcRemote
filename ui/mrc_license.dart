import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:get/get.dart';

const int kMrcFreeSessionMinutes = 15;
const String _kMrcLicenseKeyOption = 'mrc-license-key';
const String _kMrcKeySalt = 'MRC-SOFTWARE-REMOTE-PRO-2026';

/// Returns true when the active app or system language is Turkish.
bool mrcIsTr() {
  try {
    final lang = bind.mainGetLocalOption(key: 'lang').trim().toLowerCase();
    if (lang.isNotEmpty) {
      return lang.startsWith('tr');
    }
  } catch (_) {}
  final sysLang = PlatformDispatcher.instance.locale.languageCode.toLowerCase();
  return sysLang == 'tr';
}

/// Bilingual helper: Turkish when TR is active, English otherwise.
String mrcText(String tr, String en) => mrcIsTr() ? tr : en;

class MrcLicenseInfo {
  final bool isPro;
  final String? key;
  final DateTime? expiresAt;

  const MrcLicenseInfo({
    required this.isPro,
    this.key,
    this.expiresAt,
  });

  String get formattedExpiry {
    if (expiresAt == null) return '';
    final y = expiresAt!.year.toString().padLeft(4, '0');
    final m = expiresAt!.month.toString().padLeft(2, '0');
    final d = expiresAt!.day.toString().padLeft(2, '0');
    return '$d.$m.$y';
  }
}

class MrcLicenseManager {
  static final RxBool proVersionRx = false.obs;

  static String _computeSignature(String payload) {
    // Pure-Dart deterministic 32-bit FNV-1a keyed hash (matches scripts/keygen.py)
    final input = '$payload:$_kMrcKeySalt';
    int h = 0x811c9dc5;
    for (int i = 0; i < input.length; i++) {
      h ^= input.codeUnitAt(i);
      h = (h * 0x01000193) & 0xFFFFFFFF;
    }
    return h.toRadixString(16).toUpperCase().padLeft(8, '0');
  }

  static MrcLicenseInfo validateKey(String rawKey) {
    final key = rawKey.trim().toUpperCase();
    final parts = key.split('-');
    // Expected format: MRC-PRO-YYYYMMDD-XXXXXXXX
    if (parts.length != 4 || parts[0] != 'MRC' || parts[1] != 'PRO') {
      return const MrcLicenseInfo(isPro: false);
    }
    final dateStr = parts[2];
    final sig = parts[3];
    if (dateStr.length != 8 || int.tryParse(dateStr) == null) {
      return const MrcLicenseInfo(isPro: false);
    }
    final expectedSig = _computeSignature('MRC-PRO-$dateStr');
    if (sig != expectedSig) {
      return const MrcLicenseInfo(isPro: false);
    }
    final year = int.parse(dateStr.substring(0, 4));
    final month = int.parse(dateStr.substring(4, 6));
    final day = int.parse(dateStr.substring(6, 8));
    final expiry = DateTime(year, month, day, 23, 59, 59);
    if (DateTime.now().isAfter(expiry)) {
      return MrcLicenseInfo(isPro: false, key: key, expiresAt: expiry);
    }
    return MrcLicenseInfo(isPro: true, key: key, expiresAt: expiry);
  }

  static MrcLicenseInfo current() {
    try {
      final saved = bind.mainGetLocalOption(key: _kMrcLicenseKeyOption);
      final info = validateKey(saved);
      proVersionRx.value = info.isPro;
      return info;
    } catch (_) {
      return const MrcLicenseInfo(isPro: false);
    }
  }

  static bool isPro() => current().isPro;

  static Future<MrcLicenseInfo> activate(String rawKey) async {
    final info = validateKey(rawKey);
    if (info.isPro && info.key != null) {
      await bind.mainSetLocalOption(key: _kMrcLicenseKeyOption, value: info.key!);
      proVersionRx.value = true;
    }
    return info;
  }

  static Future<void> deactivate() async {
    await bind.mainSetLocalOption(key: _kMrcLicenseKeyOption, value: '');
    proVersionRx.value = false;
  }
}

Future<void> showMrcUpgradeDialog(
  BuildContext context, {
  bool reasonExpired = false,
}) async {
  final keyCtrl = TextEditingController();
  String? statusMsg;
  bool statusIsError = false;
  final currentInfo = MrcLicenseManager.current();

  await showDialog(
    context: context,
    barrierDismissible: true,
    builder: (ctx) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      final bg = isDark ? const Color(0xFF151820) : Colors.white;
      final cardBg = isDark ? const Color(0xFF1D212B) : const Color(0xFFF6F7FA);
      final border =
          isDark ? const Color(0xFF2B3040) : const Color(0xFFE2E6EE);
      final fg = isDark ? Colors.white : const Color(0xFF14161A);
      final sub = isDark ? const Color(0xFF949CB0) : const Color(0xFF5D6575);
      final tr = mrcIsTr();

      return StatefulBuilder(
        builder: (ctx, setState) {
          return AlertDialog(
            backgroundColor: bg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: border),
            ),
            titlePadding: const EdgeInsets.fromLTRB(22, 20, 16, 8),
            contentPadding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5484D).withOpacity(0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.workspace_premium_rounded,
                      color: Color(0xFFE5484D), size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MrcRemote Pro',
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: fg),
                      ),
                      Text(
                        tr
                            ? 'MRC Software Lisanslı Sürüm'
                            : 'MRC Software Licensed Edition',
                        style: TextStyle(fontSize: 12, color: sub),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close_rounded, size: 20, color: sub),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
            content: SizedBox(
              width: 520,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (reasonExpired) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5484D).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: const Color(0xFFE5484D).withOpacity(0.5)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.timer_off_outlined,
                                color: Color(0xFFE5484D), size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                tr
                                    ? '15 dakikalık ücretsiz deneme oturumu sona erdi. Kesintisiz ve sınırsız bağlantı için MrcRemote Pro lisansına geçin.'
                                    : 'Your 15-minute free trial session has ended. Upgrade to MrcRemote Pro for unlimited remote sessions.',
                                style: TextStyle(
                                    fontSize: 12.5,
                                    color: fg,
                                    fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    if (currentInfo.isPro) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF22C55E).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: const Color(0xFF22C55E).withOpacity(0.5)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.verified_rounded,
                                color: Color(0xFF22C55E), size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                tr
                                    ? 'MrcRemote Pro Lisansınız Aktif — Geçerlilik: ${currentInfo.formattedExpiry}'
                                    : 'MrcRemote Pro License Active — Valid until: ${currentInfo.formattedExpiry}',
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: fg),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Pricing Cards Row
                    Row(
                      children: [
                        // Monthly Plan
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tr ? 'Aylık Lisans' : 'Monthly License',
                                  style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: fg),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  tr ? '599 TL' : '\$15',
                                  style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: fg),
                                ),
                                Text(
                                  tr ? '+ KDV / ay' : 'per month',
                                  style: TextStyle(fontSize: 11.5, color: sub),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  tr
                                      ? '• Sınırsız oturum süresi\n• Yüksek hızlı bağlantı\n• Öncelikli destek'
                                      : '• Unlimited session time\n• High-speed remote access\n• Priority support',
                                  style: TextStyle(
                                      fontSize: 11.5,
                                      height: 1.5,
                                      color: sub),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Yearly Plan (Highlighted, 20% off)
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: const Color(0xFFE5484D), width: 1.6),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      tr ? 'Yıllık Lisans' : 'Yearly License',
                                      style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: fg),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE5484D),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        tr ? '%20 İndirim' : 'Save 20%',
                                        style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  tr ? '5.750 TL' : '\$144',
                                  style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFFE5484D)),
                                ),
                                Text(
                                  tr
                                      ? '+ KDV / yıl (aylık 479 TL)'
                                      : 'per year (\$12 / mo)',
                                  style: TextStyle(fontSize: 11.5, color: sub),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  tr
                                      ? '• Sınırsız oturum süresi\n• 2+ ay ücretsiz avantajı\n• Tüm Pro güncellemeler'
                                      : '• Unlimited session time\n• 2+ months free value\n• All Pro updates included',
                                  style: TextStyle(
                                      fontSize: 11.5,
                                      height: 1.5,
                                      color: sub),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    Text(
                      tr ? 'Lisans Anahtarını Gir' : 'Enter License Key',
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: fg),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: keyCtrl,
                            decoration: InputDecoration(
                              hintText: 'MRC-PRO-YYYYMMDD-XXXXXXXX',
                              isDense: true,
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(9)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE5484D),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9)),
                          ),
                          onPressed: () async {
                            final res =
                                await MrcLicenseManager.activate(keyCtrl.text);
                            setState(() {
                              if (res.isPro) {
                                statusIsError = false;
                                statusMsg = tr
                                    ? 'Lisans aktifleştirildi! (${res.formattedExpiry} tarihine kadar geçerli)'
                                    : 'License activated! (Valid until ${res.formattedExpiry})';
                              } else {
                                statusIsError = true;
                                statusMsg = tr
                                    ? 'Geçersiz veya süresi dolmuş lisans anahtarı.'
                                    : 'Invalid or expired license key.';
                              }
                            });
                          },
                          child: Text(
                            tr ? 'Aktifleştir' : 'Activate',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    if (statusMsg != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        statusMsg!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: statusIsError
                              ? const Color(0xFFE5484D)
                              : const Color(0xFF22C55E),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
