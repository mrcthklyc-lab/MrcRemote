import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:get/get.dart';

const int kMrcFreeSessionMinutes = 15;
const String _kMrcLicenseKeyOption = 'mrc-license-key';
const String _kMrcAccountEmailOption = 'mrc-account-email';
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
  final String? accountEmail;

  const MrcLicenseInfo({
    required this.isPro,
    this.key,
    this.expiresAt,
    this.accountEmail,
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
  static final RxString accountEmailRx = ''.obs;

  static String _computeSignature(String payload) {
    final input = '$payload:$_kMrcKeySalt';
    int h = 0x811c9dc5;
    for (int i = 0; i < input.length; i++) {
      h ^= input.codeUnitAt(i);
      h = (h * 0x01000193) & 0xFFFFFFFF;
    }
    return h.toRadixString(16).toUpperCase().padLeft(8, '0');
  }

  static String currentEmail() {
    try {
      final email = bind.mainGetLocalOption(key: _kMrcAccountEmailOption).trim();
      accountEmailRx.value = email;
      return email;
    } catch (_) {
      return '';
    }
  }

  static Future<void> signInLocal(String email) async {
    final clean = email.trim().toLowerCase();
    await bind.mainSetLocalOption(key: _kMrcAccountEmailOption, value: clean);
    accountEmailRx.value = clean;
  }

  static Future<void> signOutLocal() async {
    await bind.mainSetLocalOption(key: _kMrcAccountEmailOption, value: '');
    accountEmailRx.value = '';
  }

  static MrcLicenseInfo validateKey(String rawKey) {
    final email = currentEmail();
    final key = rawKey.trim().toUpperCase();
    final parts = key.split('-');
    if (parts.length != 4 || parts[0] != 'MRC' || parts[1] != 'PRO') {
      return MrcLicenseInfo(isPro: false, accountEmail: email);
    }
    final dateStr = parts[2];
    final sig = parts[3];
    if (dateStr.length != 8 || int.tryParse(dateStr) == null) {
      return MrcLicenseInfo(isPro: false, accountEmail: email);
    }
    final expectedSig = _computeSignature('MRC-PRO-$dateStr');
    if (sig != expectedSig) {
      return MrcLicenseInfo(isPro: false, accountEmail: email);
    }
    final year = int.parse(dateStr.substring(0, 4));
    final month = int.parse(dateStr.substring(4, 6));
    final day = int.parse(dateStr.substring(6, 8));
    final expiry = DateTime(year, month, day, 23, 59, 59);
    if (DateTime.now().isAfter(expiry)) {
      return MrcLicenseInfo(
          isPro: false, key: key, expiresAt: expiry, accountEmail: email);
    }
    return MrcLicenseInfo(
        isPro: true, key: key, expiresAt: expiry, accountEmail: email);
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
      await bind.mainSetLocalOption(
          key: _kMrcLicenseKeyOption, value: info.key!);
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
  final emailCtrl = TextEditingController(text: MrcLicenseManager.currentEmail());
  final passCtrl = TextEditingController();
  final keyCtrl = TextEditingController();

  int activeTab = 0; // 0 = Plans (Subscription), 1 = Member Account
  int selectedPlan = 1; // 0 = Monthly, 1 = Yearly (recommended)
  bool showKeyBox = false;
  bool isRegisterMode = false;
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
          Widget buildPlanCard({
            required int index,
            required String title,
            required String price,
            required String subPrice,
            required String features,
            String? badge,
          }) {
            final selected = selectedPlan == index;
            return Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() {
                  selectedPlan = index;
                  statusMsg = null;
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: selected
                        ? (isDark
                            ? const Color(0xFF241A20)
                            : const Color(0xFFFFF5F5))
                        : cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? const Color(0xFFE5484D) : border,
                      width: selected ? 1.8 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            selected
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 17,
                            color: selected ? const Color(0xFFE5484D) : sub,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              title,
                              style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: fg),
                            ),
                          ),
                          if (badge != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE5484D),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                badge,
                                style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        price,
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: selected ? const Color(0xFFE5484D) : fg),
                      ),
                      Text(subPrice, style: TextStyle(fontSize: 11.5, color: sub)),
                      const SizedBox(height: 10),
                      Text(features,
                          style: TextStyle(
                              fontSize: 11.5, height: 1.5, color: sub)),
                    ],
                  ),
                ),
              ),
            );
          }

          return AlertDialog(
            backgroundColor: bg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: border),
            ),
            titlePadding: const EdgeInsets.fromLTRB(22, 18, 16, 8),
            contentPadding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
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
                        tr ? 'MrcRemote Pro Üyelik' : 'MrcRemote Pro Membership',
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: fg),
                      ),
                      Text(
                        tr
                            ? 'MRC Software Abonelik & Hesap Yönetimi'
                            : 'MRC Software Subscription & Account',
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
              width: 540,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Segmented Tab Switch: Plans | Account
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => setState(() {
                                activeTab = 0;
                                statusMsg = null;
                              }),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: activeTab == 0
                                      ? const Color(0xFFE5484D)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  tr ? 'Abonelik Planları' : 'Subscription Plans',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: activeTab == 0 ? Colors.white : sub,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => setState(() {
                                activeTab = 1;
                                statusMsg = null;
                              }),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: activeTab == 1
                                      ? const Color(0xFFE5484D)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  tr ? 'Üye Girişi / Hesap' : 'Member Account',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: activeTab == 1 ? Colors.white : sub,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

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
                                    ? '15 dakikalık ücretsiz deneme oturumu sona erdi. Kesintisiz bağlantı için MrcRemote Pro üyeliğine geçin.'
                                    : 'Your 15-minute free trial session ended. Upgrade to MrcRemote Pro for unlimited access.',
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
                                    ? 'MrcRemote Pro Üyeliğiniz Aktif — Geçerlilik: ${currentInfo.formattedExpiry}'
                                    : 'MrcRemote Pro Membership Active — Valid until: ${currentInfo.formattedExpiry}',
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

                    if (activeTab == 0) ...[
                      // Selectable Subscription Plan Cards
                      Row(
                        children: [
                          buildPlanCard(
                            index: 0,
                            title: tr ? 'Aylık Üyelik' : 'Monthly Plan',
                            price: tr ? '599 TL' : '\$15',
                            subPrice: tr ? '+ KDV / ay' : 'per month',
                            features: tr
                                ? '• Sınırsız oturum süresi\n• Otomatik yenileme, istediğin zaman iptal\n• Öncelikli destek'
                                : '• Unlimited session duration\n• Auto-renews, cancel anytime\n• Priority support',
                          ),
                          const SizedBox(width: 12),
                          buildPlanCard(
                            index: 1,
                            title: tr ? 'Yıllık Üyelik' : 'Yearly Plan',
                            price: tr ? '5.750 TL' : '\$144',
                            subPrice: tr
                                ? '+ KDV / yıl (aylık 479 TL)'
                                : 'per year (\$12 / mo)',
                            badge: tr ? '%20 İndirim' : 'Save 20%',
                            features: tr
                                ? '• Sınırsız oturum süresi\n• 2+ ay ücretsiz avantajı\n• Tüm Pro güncellemeler'
                                : '• Unlimited session duration\n• 2+ months free value\n• All Pro updates included',
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Continue with Selected Plan CTA
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE5484D),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                        label: Text(
                          selectedPlan == 1
                              ? (tr
                                  ? 'Yıllık Üyelikle Devam Et (5.750 TL + KDV)'
                                  : 'Continue with Yearly Plan (\$144/yr)')
                              : (tr
                                  ? 'Aylık Üyelikle Devam Et (599 TL + KDV)'
                                  : 'Continue with Monthly Plan (\$15/mo)'),
                          style: const TextStyle(
                              fontSize: 13.5, fontWeight: FontWeight.w700),
                        ),
                        onPressed: () {
                          final email = MrcLicenseManager.currentEmail();
                          setState(() {
                            if (email.isEmpty) {
                              activeTab = 1;
                              statusIsError = false;
                              statusMsg = tr
                                  ? 'Ödemeye geçmek için önce MRC Software hesabınıza giriş yapın veya kayıt olun.'
                                  : 'Sign in or create an MRC Software account to continue with your subscription.';
                            } else {
                              statusIsError = false;
                              statusMsg = tr
                                  ? 'Hesap: $email — Online ödeme altyapısı (PayTR / LemonSqueezy) bağlandığında abonelik buradan otomatik açılacak.'
                                  : 'Account: $email — Online checkout will launch here once payment gateway is connected.';
                            }
                          });
                        },
                      ),

                      const SizedBox(height: 10),
                      // Optional Invite/Activation Code toggle
                      InkWell(
                        onTap: () => setState(() => showKeyBox = !showKeyBox),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                tr
                                    ? 'Aktivasyon kodun var mı?'
                                    : 'Have an activation code?',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: sub,
                                    fontWeight: FontWeight.w600),
                              ),
                              Icon(
                                showKeyBox
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: sub,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (showKeyBox) ...[
                        const SizedBox(height: 8),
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
                            const SizedBox(width: 8),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFE5484D),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 13),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(9)),
                              ),
                              onPressed: () async {
                                final res = await MrcLicenseManager.activate(
                                    keyCtrl.text);
                                setState(() {
                                  if (res.isPro) {
                                    statusIsError = false;
                                    statusMsg = tr
                                        ? 'Üyelik aktifleştirildi! (${res.formattedExpiry} tarihine kadar geçerli)'
                                        : 'Membership activated! (Valid until ${res.formattedExpiry})';
                                  } else {
                                    statusIsError = true;
                                    statusMsg = tr
                                        ? 'Geçersiz veya süresi dolmuş aktivasyon kodu.'
                                        : 'Invalid or expired activation code.';
                                  }
                                });
                              },
                              child: Text(
                                tr ? 'Aktifleştir' : 'Activate',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ] else ...[
                      // Member Account Tab (Sign In / Register)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              isRegisterMode
                                  ? (tr
                                      ? 'Yeni MRC Software Hesabı Oluştur'
                                      : 'Create MRC Software Account')
                                  : (tr
                                      ? 'MRC Software Hesabına Giriş Yap'
                                      : 'Sign In to MRC Software'),
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: fg),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: emailCtrl,
                              decoration: InputDecoration(
                                labelText: tr ? 'E-posta Adresi' : 'Email Address',
                                prefixIcon:
                                    const Icon(Icons.email_outlined, size: 18),
                                isDense: true,
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(9)),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: passCtrl,
                              obscureText: true,
                              decoration: InputDecoration(
                                labelText: tr ? 'Parola' : 'Password',
                                prefixIcon:
                                    const Icon(Icons.lock_outline, size: 18),
                                isDense: true,
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(9)),
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFE5484D),
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(9)),
                              ),
                              onPressed: () async {
                                final em = emailCtrl.text.trim();
                                if (!em.contains('@') || em.length < 5) {
                                  setState(() {
                                    statusIsError = true;
                                    statusMsg = tr
                                        ? 'Lütfen geçerli bir e-posta adresi girin.'
                                        : 'Please enter a valid email address.';
                                  });
                                  return;
                                }
                                if (passCtrl.text.length < 6) {
                                  setState(() {
                                    statusIsError = true;
                                    statusMsg = tr
                                        ? 'Parola en az 6 karakter olmalıdır.'
                                        : 'Password must be at least 6 characters.';
                                  });
                                  return;
                                }
                                await MrcLicenseManager.signInLocal(em);
                                setState(() {
                                  statusIsError = false;
                                  statusMsg = tr
                                      ? '$em olarak giriş yapıldı.'
                                      : 'Signed in as $em.';
                                });
                              },
                              child: Text(
                                isRegisterMode
                                    ? (tr ? 'Kayıt Ol' : 'Create Account')
                                    : (tr ? 'Giriş Yap' : 'Sign In'),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TextButton(
                                  onPressed: () => setState(
                                      () => isRegisterMode = !isRegisterMode),
                                  child: Text(
                                    isRegisterMode
                                        ? (tr
                                            ? 'Zaten hesabın var mı? Giriş Yap'
                                            : 'Already have an account? Sign In')
                                        : (tr
                                            ? 'Hesabın yok mu? Kayıt Ol'
                                            : 'Need an account? Sign Up'),
                                    style: TextStyle(fontSize: 12, color: sub),
                                  ),
                                ),
                                if (MrcLicenseManager.currentEmail().isNotEmpty)
                                  TextButton(
                                    onPressed: () async {
                                      await MrcLicenseManager.signOutLocal();
                                      emailCtrl.clear();
                                      passCtrl.clear();
                                      setState(() {
                                        statusIsError = false;
                                        statusMsg = tr
                                            ? 'Oturum kapatıldı.'
                                            : 'Signed out.';
                                      });
                                    },
                                    child: Text(
                                      tr ? 'Çıkış Yap' : 'Sign Out',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFFE5484D)),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],

                    if (statusMsg != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(
                          color: (statusIsError
                                  ? const Color(0xFFE5484D)
                                  : const Color(0xFF22C55E))
                              .withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          statusMsg!,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: statusIsError
                                ? const Color(0xFFE5484D)
                                : const Color(0xFF22C55E),
                          ),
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
