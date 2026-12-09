import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/payment_voice_service.dart';
import '../../core/utils.dart';
import '../../data/e_collect_bloc/authentication_bloc/authentication_bloc.dart';
import '../../data/storage/shared_pref_helper.dart';
import '../../presentation/profile/widgets/contact_us_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../splash_screen/splash_screen.dart';

class ProfileData{
  String? userId;
  String? agentCode;
  String? agentName;
  String? mobileNumber;
  String? email;
  String? role;
  String? merchantName;
  String? merchantId;
  String? branchName;
  String? branchCode;
  String? commissionRate;
  String? eCollectFcmToken;
  String? bearerToken;
  bool? isActive;
  bool? isVerified;
  bool? isIntegrated;
  List<String>? enabledProducts;
  ProfileData({required this.userId, required this.agentCode, required this.agentName, required this.mobileNumber,
    required this.email,
    required this.role,
    required this.merchantName,
    required this.merchantId,
    required this.branchName,
    required this.branchCode,
    required this.commissionRate,
    required this.eCollectFcmToken,
    required this.isActive,
    required this.isVerified,
    required this.isIntegrated,
    required this.enabledProducts,
    required this.bearerToken
  });
}
class ProfileHomePage extends StatefulWidget {
  final ProfileData profileData;

  const ProfileHomePage({
    super.key,
    required this.profileData,
  });

  @override
  State<ProfileHomePage> createState() => _ProfileHomePageState();
}
class _ProfileHomePageState extends State<ProfileHomePage> {
  // ============================================================
  // COLORS & VARIABLES
  // ============================================================

  final TtsService _ttsService = TtsService();

  int amount = 3130;

  static const Color primary = Color(0xFFEA307B);
  //static const Color navy = Color(0xFF111827);
  static const Color navySoft = Color(0xFF1F2937);
  static const Color background = Color(0xFFF5F6F8);
  static const Color surface = Colors.white;
  static const Color textDark = Color(0xFF111827);
  static const Color textMedium = Color(0xFF667085);
  static const Color textLight = Color(0xFF98A2B3);
  static const Color border = Color(0xFFE4E7EC);
  static const Color success = Color(0xFF12B76A);
  static const Color blue = Color(0xFF2563EB);
  static const Color purple = Color(0xFF7C3AED);
  static const Color danger = Color(0xFFDC2626);

  // ============================================================
  // VOICE
  // ============================================================

  Future<void> _testVoice() async {
    final words = amountToWords(amount);

    await _ttsService.speak(
      'Payment of $words rupees has been successfully collected from Rahul.',
    );
  }

  // ============================================================
  // BUILD
  // Layout: top bar -> dark identity card -> services -> details
  // card (takes all remaining height, rows share it evenly) -> actions.
  // Fixed 10-12px gaps everywhere, no scrolling, no empty space.
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final products = widget.profileData.enabledProducts ?? <String>[];

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(),
              const SizedBox(height: 10),

              _buildIdentityCard(),
              const SizedBox(height: 12),

              _sectionLabel("ENABLED SERVICES  ${products.length}"),
              const SizedBox(height: 6),
              _buildServices(),
              const SizedBox(height: 12),

              // Takes all remaining height. Rows inside share it evenly.
              Expanded(child: _buildDetailsCard()),
              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: _buildActionCard(
                      icon: Icons.support_agent_rounded,
                      title: "Support",
                      color: blue,
                      onTap: () =>
                          handleProfileItemClick(context, "Contact Us"),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildActionCard(
                      icon: Icons.logout_rounded,
                      title: "Log out",
                      color: danger,
                      onTap: () => handleProfileItemClick(context, "Logout"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Center(
                child: _text(
                  "e-Collect  \u2022  Version 1.1.5",
                  size: 9.5,
                  color: textLight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // COMMON WIDGETS
  // ============================================================

  Widget _text(
      String value, {
        double size = 12,
        Color color = textDark,
        FontWeight weight = FontWeight.w500,
        double letterSpacing = 0,
        int? maxLines,
        TextOverflow? overflow,
        TextAlign? textAlign,
      }) {
    return Text(
      value,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
      style: GoogleFonts.inter(
        fontSize: size,
        color: color,
        fontWeight: weight,
        letterSpacing: letterSpacing,
      ),
    );
  }

  Widget _sectionLabel(String value) {
    return _text(
      value,
      size: 9,
      color: textLight,
      weight: FontWeight.w800,
      letterSpacing: 1,
    );
  }

  Widget _fintechCard({
    required Widget child,
    EdgeInsets padding = EdgeInsets.zero,
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: child,
    );
  }

  Widget _iconBox(
      IconData icon, {
        Color color = navySoft,
        double size = 20,
        double boxSize = 42,
        Color? backgroundColor,
      }) {
    return Container(
      width: boxSize,
      height: boxSize,
      decoration: BoxDecoration(
        color: backgroundColor ?? color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, size: size, color: color),
    );
  }

  // ============================================================
  // TOP BAR
  // ============================================================

  Widget _buildTopBar() {
    return Row(
      children: [
        Expanded(
          child: Text(
            "Profile",
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: textDark,
            ),
          ),
        ),
        const Icon(Icons.person_outline_rounded, size: 22, color: textDark),
      ],
    );
  }

  // ============================================================
  // IDENTITY CARD (DARK FINTECH STYLE)
  // ============================================================

  Widget _buildIdentityCard() {
    final profile = widget.profileData;
    final isActive = profile.isActive == true;
    final isVerified = profile.isVerified == true;

    return _fintechCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    _getInitials(profile.agentName ?? ""),
                    style: const TextStyle(
                      color: primary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            profile.agentName?.trim().isNotEmpty == true
                                ? profile.agentName!.trim()
                                : "Agent",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: textDark,
                            ),
                          ),
                        ),
                        if (isVerified) ...[
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.verified_rounded,
                            color: blue,
                            size: 16,
                          ),
                        ],
                      ],
                    ),
                    _text(
                      profile.role?.trim().isNotEmpty == true
                          ? profile.role!.trim()
                          : "Collection Agent",
                      size: 10.5,
                      color: textLight,
                    ),
                  ],
                ),
              ),
              if (isActive)
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: success,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      _text(
                        "Active",
                        size: 10,
                        color: success,
                        weight: FontWeight.w600,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFEEF0F3)),
            ),
            child: Row(
              children: [
                Expanded(child: _miniInfo("AGENT CODE", profile.agentCode)),
                Container(width: 1, height: 26, color: border),
                const SizedBox(width: 14),
                Expanded(
                  child: _miniInfo("AGENT ID", profile.userId?.toString()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniInfo(String label, String? value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _text(
          label,
          size: 7.5,
          color: textLight,
          weight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
        const SizedBox(height: 3),
        _text(
          value?.trim().isNotEmpty == true ? value!.trim() : "\u2014",
          size: 12,
          weight: FontWeight.w700,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  // ============================================================
  // STATUS INDICATOR
  // ============================================================

  Widget _statusIndicator(bool active) {
    final color = active ? success : textLight;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          _text(
            active ? "Integrated" : "Not integrated",
            size: 9.5,
            color: color,
            weight: FontWeight.w700,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ENABLED SERVICES (COMPACT CHIPS)
  // ============================================================

  Widget _buildServices() {
    final products = widget.profileData.enabledProducts ?? <String>[];

    const config = {
      "RD": ("Recurring Deposit", Icons.savings_outlined, blue),
      "SB": ("Daily Deposit", Icons.money_outlined, Colors.green),
      "RDCL": ("Rdcl Collection", Icons.payments_outlined, primary),
      "LOAN": (
      "Loan Collection",
      Icons.account_balance_wallet_outlined,
      purple,
      ),
    };

    final items = products.where(config.containsKey).toList();
    if (items.isEmpty) return _emptyServicesCard();

    final chipWidth = (MediaQuery.of(context).size.width - 32 - 8) / 2;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((p) {
        final item = config[p]!;

        return SizedBox(
          width: chipWidth,
          child: _fintechCard(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                _iconBox(item.$2, color: item.$3, boxSize: 30, size: 16),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p,
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: textDark,
                        ),
                      ),
                      _text(
                        item.$1,
                        size: 9,
                        color: textLight,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _emptyServicesCard() {
    return _fintechCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          const Icon(Icons.grid_view_rounded, color: textLight, size: 20),
          const SizedBox(width: 12),
          _text(
            "No services enabled",
            size: 12,
            color: textMedium,
            weight: FontWeight.w600,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DETAILS CARD (MERCHANT + ACCOUNT, ONE LIST)
  // Rows are Expanded, so they share the remaining height evenly
  // and the card always fills the screen with no outside gap.
  // ============================================================

  Widget _buildDetailsCard() {
    final p = widget.profileData;
    final integrated = p.isIntegrated == true;

    final rows = <Widget>[
      _detailRow(Icons.storefront_outlined, "Merchant", p.merchantName),
      _detailRow(Icons.tag_rounded, "Merchant ID", p.merchantId?.toString()),
      _detailRow(
        Icons.sync_alt_rounded,
        "Integration",
        null,
        trailing: _statusIndicator(integrated),
      ),
      _detailRow(Icons.phone_outlined, "Mobile", p.mobileNumber),
      _detailRow(Icons.mail_outline_rounded, "Email", p.email),
      _detailRow(Icons.account_balance_outlined, "Branch", p.branchName),
      _detailRow(Icons.pin_outlined, "Branch Code", p.branchCode?.toString()),
    ];

    return _fintechCard(
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 11, 10, 9),
            child: Row(
              children: [
                Expanded(
                  child: _sectionLabel("MERCHANT & ACCOUNT DETAILS"),
                ),
                InkWell(
                  onTap: _testVoice,
                  borderRadius: BorderRadius.circular(20),
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(
                      Icons.more_horiz_rounded,
                      size: 18,
                      color: textMedium,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: border),

          // Rows share the remaining height evenly
          for (int i = 0; i < rows.length; i++) ...[
            Expanded(child: rows[i]),
            if (i != rows.length - 1)
              Divider(
                height: 1,
                indent: 14,
                endIndent: 14,
                color: border.withValues(alpha: 0.6),
              ),
          ],
        ],
      ),
    );
  }

  Widget _detailRow(
      IconData icon,
      String label,
      String? value, {
        Widget? trailing,
      })
  {
    final displayValue =
    value?.trim().isNotEmpty == true ? value!.trim() : "\u2014";

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Icon(icon, size: 16, color: textMedium),
          const SizedBox(width: 10),
          _text(label, size: 11, color: textLight),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: trailing ??
                  _text(
                    displayValue,
                    size: 11.5,
                    weight: FontWeight.w600,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ACTION BUTTON (COMPACT)
  // ============================================================

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              _text(title, size: 12.5, weight: FontWeight.w700, color: color),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // INITIALS
  // ============================================================

  String _getInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();

    if (parts.isEmpty) return "U";
    if (parts.length == 1) return parts.first[0].toUpperCase();

    return "${parts.first[0]}${parts.last[0]}".toUpperCase();
  }

  // ============================================================
  // LOGOUT DIALOG
  // ============================================================

  // Future<void> showLogoutDialog(BuildContext context) {
  //   return showDialog(
  //     context: context,
  //     barrierDismissible: true,
  //     barrierColor: Colors.black.withValues(alpha: 0.50),
  //     builder: (dialogContext) {
  //       return Dialog(
  //         backgroundColor: Colors.transparent,
  //         elevation: 0,
  //         insetPadding: const EdgeInsets.symmetric(horizontal: 24),
  //         child: _fintechCard(
  //           padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
  //           child: Column(
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //               _iconBox(
  //                 Icons.logout_rounded,
  //                 color: danger,
  //                 boxSize: 52,
  //                 size: 24,
  //                 backgroundColor: danger.withValues(alpha: 0.08),
  //               ),
  //               const SizedBox(height: 17),
  //               Text(
  //                 "Log out?",
  //                 style: GoogleFonts.poppins(
  //                   color: textDark,
  //                   fontSize: 19,
  //                   fontWeight: FontWeight.w700,
  //                 ),
  //               ),
  //               const SizedBox(height: 7),
  //               _text(
  //                 "Are you sure you want to log out of your account?",
  //                 size: 12,
  //                 color: textMedium,
  //               ),
  //               const SizedBox(height: 20),
  //               Container(
  //                 padding: const EdgeInsets.symmetric(
  //                   horizontal: 13,
  //                   vertical: 11,
  //                 ),
  //                 decoration: BoxDecoration(
  //                   color: const Color(0xFFF8F9FB),
  //                   borderRadius: BorderRadius.circular(11),
  //                   border: Border.all(color: border),
  //                 ),
  //                 child: Row(
  //                   children: [
  //                     const Icon(
  //                       Icons.lock_outline_rounded,
  //                       color: navySoft,
  //                       size: 17,
  //                     ),
  //                     const SizedBox(width: 9),
  //                     Expanded(
  //                       child: _text(
  //                         "Your account remains secure. You'll need to sign in again to continue.",
  //                         size: 10.5,
  //                         color: textMedium,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //               const SizedBox(height: 20),
  //               Row(
  //                 children: [
  //                   Expanded(
  //                     child: SizedBox(
  //                       height: 45,
  //                       child: OutlinedButton(
  //                         onPressed: () => Navigator.pop(dialogContext),
  //                         style: OutlinedButton.styleFrom(
  //                           foregroundColor: textDark,
  //                           side: const BorderSide(color: border),
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(11),
  //                           ),
  //                         ),
  //                         child: _text(
  //                           "Cancel",
  //                           size: 13,
  //                           weight: FontWeight.w600,
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                   const SizedBox(width: 10),
  //                   Expanded(
  //                     child: SizedBox(
  //                       height: 45,
  //                       child: ElevatedButton(
  //                         onPressed: () => performLogout(dialogContext),
  //                         style: ElevatedButton.styleFrom(
  //                           backgroundColor: danger,
  //                           foregroundColor: Colors.white,
  //                           elevation: 0,
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(11),
  //                           ),
  //                         ),
  //                         child: _text(
  //                           "Log out",
  //                           size: 13,
  //                           color: Colors.white,
  //                           weight: FontWeight.w700,
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ],
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  Future<void> showLogoutDialog(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.50),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 32),
          child: _fintechCard(
            padding: const EdgeInsets.fromLTRB(20, 19, 20, 17),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                // LOGOUT ICON
                _iconBox(
                  Icons.logout_rounded,
                  color: danger,
                  boxSize: 46,
                  size: 21,
                  backgroundColor: danger.withValues(alpha: 0.08),
                ),

                const SizedBox(height: 13),

                // TITLE
                Text(
                  "Log out?",
                  style: GoogleFonts.poppins(
                    color: textDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 5),

                // DESCRIPTION
                _text(
                  "Are you sure you want to log out?",
                  size: 11.5,
                  color: textMedium,
                ),

                const SizedBox(height: 15),

                // SECURITY INFORMATION
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F8FA),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.shield_outlined,
                        color: navySoft,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _text(
                          "Your account remains secure. Sign in again to continue.",
                          size: 10,
                          color: textMedium,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ACTION BUTTONS
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: OutlinedButton(
                          onPressed: () =>
                              Navigator.pop(dialogContext),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: textDark,
                            side: BorderSide(color: border),
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                          child: _text(
                            "Cancel",
                            size: 12,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 9),

                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () =>
                              performLogout(dialogContext),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: danger,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                          child: _text(
                            "Log out",
                            size: 12,
                            color: Colors.white,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // PERFORM LOGOUT
  // ============================================================

  Future<void> performLogout(BuildContext context) async {
    context.read<AuthenticationBloc>().add(
      FcmUnregisterEvent(
        widget.profileData.agentCode!,
        widget.profileData.mobileNumber!,
        "",
        "",
        widget.profileData.eCollectFcmToken.toString(),
        widget.profileData.bearerToken!,
      ),
    );

    await SharedPref.shared.clearAll();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const SplashScreen()),
          (route) => false,
    );
  }

  // ============================================================
  // PROFILE ACTIONS
  // ============================================================

  void handleProfileItemClick(BuildContext context, String label) {
    switch (label) {
      case "Logout":
        showLogoutDialog(context);
        break;

      case "Contact Us":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ContactUsPage()),
        );
        break;
    }
  }
}
// class _ProfileHomePageState extends State<ProfileHomePage> {
//   // ============================================================
//   // COLORS & VARIABLES
//   // ============================================================
//
//   final TtsService _ttsService = TtsService();
//
//   int amount = 3130;
//
//   static const Color primary = Color(0xFFEA307B);
//   static const Color navy = Color(0xFF111827);
//   static const Color navySoft = Color(0xFF1F2937);
//   static const Color background = Color(0xFFF5F6F8);
//   static const Color surface = Colors.white;
//   static const Color textDark = Color(0xFF111827);
//   static const Color textMedium = Color(0xFF667085);
//   static const Color textLight = Color(0xFF98A2B3);
//   static const Color border = Color(0xFFE4E7EC);
//   static const Color success = Color(0xFF12B76A);
//   static const Color blue = Color(0xFF2563EB);
//   static const Color purple = Color(0xFF7C3AED);
//   static const Color danger = Color(0xFFDC2626);
//
//   // ============================================================
//   // VOICE
//   // ============================================================
//
//   Future<void> _testVoice() async {
//     final words = amountToWords(amount);
//
//     await _ttsService.speak(
//       'Payment of $words rupees has been successfully collected from Rahul.',
//     );
//   }
//
//   // ============================================================
//   // BUILD
//   // ============================================================
//
//   @override
//   Widget build(BuildContext context) {
//     final products = widget.profileData.enabledProducts ?? <String>[];
//
//     return Scaffold(
//       backgroundColor: background,
//       body: SafeArea(
//         child: CustomScrollView(
//           physics: const BouncingScrollPhysics(),
//           slivers: [
//             SliverToBoxAdapter(child: _buildTopBar()),
//             SliverToBoxAdapter(child: _buildIdentityCard()),
//
//             SliverPadding(
//               padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
//               sliver: SliverList(
//                 delegate: SliverChildListDelegate([
//                   _sectionLabel("BUSINESS"),
//                   const SizedBox(height: 9),
//                   _buildMerchantCard(),
//
//                   const SizedBox(height: 22),
//
//                   _sectionLabel("ENABLED SERVICES ${products.length}"),
//                   const SizedBox(height: 9),
//                   _buildServices(),
//
//                   const SizedBox(height: 22),
//
//                   _sectionLabel("ACCOUNT"),
//                   const SizedBox(height: 9),
//                   _buildAccountCard(),
//
//                   const SizedBox(height: 22),
//
//                   _sectionLabel("SUPPORT"),
//                   const SizedBox(height: 9),
//
//                   _buildActionCard(
//                     icon: Icons.support_agent_rounded,
//                     title: "Contact Support",
//                     subtitle: "Get help with your account",
//                     color: blue,
//                     onTap: () => handleProfileItemClick(
//                       context,
//                       "Contact Us",
//                     ),
//                   ),
//
//                   const SizedBox(height: 10),
//
//                   _buildActionCard(
//                     icon: Icons.logout_rounded,
//                     title: "Log out",
//                     subtitle: "End your current session",
//                     color: danger,
//                     onTap: () => handleProfileItemClick(
//                       context,
//                       "Logout",
//                     ),
//                   ),
//
//                   const SizedBox(height: 25),
//
//                   Column(
//                     children: [
//                       _text(
//                         "e-Collect",
//                         size: 9,
//                         color: textLight,
//                         weight: FontWeight.w800,
//                         letterSpacing: 1.2,
//                       ),
//                       const SizedBox(height: 4),
//                       _text(
//                         "Version 1.1.3",
//                         size: 10,
//                         color: textLight,
//                       ),
//                     ],
//                   ),
//
//                   const SizedBox(height: 8),
//                 ]),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // ============================================================
//   // COMMON TEXT WIDGET
//   // ============================================================
//
//   Widget _text(
//       String value, {
//         double size = 12,
//         Color color = textDark,
//         FontWeight weight = FontWeight.w500,
//         double letterSpacing = 0,
//         int? maxLines,
//         TextOverflow? overflow,
//       }) {
//     return Text(
//       value,
//       maxLines: maxLines,
//       overflow: overflow,
//       style: GoogleFonts.inter(
//         fontSize: size,
//         color: color,
//         fontWeight: weight,
//         letterSpacing: letterSpacing,
//       ),
//     );
//   }
//
//   Widget _smallLabel(String value) {
//     return _text(
//       value,
//       size: 8,
//       color: textLight,
//       weight: FontWeight.w700,
//       letterSpacing: 0.7,
//     );
//   }
//
//   Widget _sectionLabel(String value) {
//     return _text(
//       value,
//       size: 9,
//       color: textLight,
//       weight: FontWeight.w800,
//       letterSpacing: 1,
//     );
//   }
//
//   // ============================================================
//   // COMMON CARD
//   // ============================================================
//
//   Widget _fintechCard({
//     required Widget child,
//     EdgeInsets padding = EdgeInsets.zero,
//   }) {
//     return Container(
//       padding: padding,
//       decoration: BoxDecoration(
//         color: surface,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: border),
//       ),
//       child: child,
//     );
//   }
//
//   Widget _iconBox(
//       IconData icon, {
//         Color color = navySoft,
//         double size = 20,
//         double boxSize = 42,
//         Color? backgroundColor,
//       }) {
//     return Container(
//       width: boxSize,
//       height: boxSize,
//       decoration: BoxDecoration(
//         color: backgroundColor ?? color.withValues(alpha: 0.07),
//         borderRadius: BorderRadius.circular(11),
//       ),
//       child: Icon(icon, size: size, color: color),
//     );
//   }
//
//   // ============================================================
//   // TOP BAR
//   // ============================================================
//
//   Widget _buildTopBar() {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
//       child: Row(
//         children: [
//           Expanded(
//             child: Text(
//               "Profile",
//               style: GoogleFonts.poppins(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w700,
//                 color: textDark,
//                 letterSpacing: -0.4,
//               ),
//             ),
//           ),
//           const Icon(
//             Icons.person_outline_rounded,
//             size: 23,
//             color: textDark,
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ============================================================
//   // IDENTITY CARD
//   // ============================================================
//   Widget _buildIdentityCard() {
//     final profile = widget.profileData;
//     final isActive = profile.isActive == true;
//     final isVerified = profile.isVerified == true;
//
//     return Container(
//       margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Profile header
//           Row(
//             children: [
//               Container(
//                 width: 48,
//                 height: 48,
//                 decoration: BoxDecoration(
//                   color: primary.withValues(alpha: 0.08),
//                   shape: BoxShape.circle,
//                 ),
//                 child: Center(
//                   child: Text(
//                     _getInitials(profile.agentName ?? ""),
//                     style: const TextStyle(
//                       color: primary,
//                       fontSize: 17,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                 ),
//               ),
//
//               const SizedBox(width: 13),
//
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       profile.agentName?.trim().isNotEmpty == true
//                           ? profile.agentName!.trim()
//                           : "Agent",
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: GoogleFonts.poppins(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w600,
//                         color: textDark,
//                       ),
//                     ),
//                     const SizedBox(height: 2),
//                     _text(
//                       profile.role?.trim().isNotEmpty == true
//                           ? profile.role!.trim()
//                           : "Collection Agent",
//                       size: 11,
//                       color: textLight,
//                       weight: FontWeight.w500,
//                     ),
//                   ],
//                 ),
//               ),
//
//               if (isVerified)
//                 const Icon(
//                   Icons.verified_rounded,
//                   color: blue,
//                   size: 20,
//                 ),
//             ],
//           ),
//
//           const SizedBox(height: 10),
//
//           // Agent details
//           _buildProfileDetail("Agent Code", profile.agentCode),
//           const SizedBox(height: 5),
//           Divider(color: border.withValues(alpha: 0.6), height: 1),
//           const SizedBox(height: 5),
//           _buildProfileDetail("Agent ID", profile.userId),
//
//           const SizedBox(height: 10),
//           Divider(color: border.withValues(alpha: 0.6), height: 1),
//
//
//           // Status
//           Row(
//             children: [
//               if (isActive) ...[
//                 Container(
//                   width: 7,
//                   height: 7,
//                   decoration: const BoxDecoration(
//                     color: success,
//                     shape: BoxShape.circle,
//                   ),
//                 ),
//                 const SizedBox(width: 6),
//                 _text(
//                   "Active",
//                   size: 11,
//                   color: textDark,
//                   weight: FontWeight.w500,
//                 ),
//               ],
//
//               if (isActive && isVerified)
//                 const SizedBox(width: 16),
//
//               if (isVerified) ...[
//                 const Icon(
//                   Icons.verified_outlined,
//                   size: 14,
//                   color: blue,
//                 ),
//                 const SizedBox(width: 4),
//                 _text(
//                   "Verified",
//                   size: 11,
//                   color: textDark,
//                   weight: FontWeight.w500,
//                 ),
//               ],
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//   Widget _buildProfileDetail(String label, dynamic value) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         _text(
//           label,
//           size: 11,
//           color: textLight,
//           weight: FontWeight.w500,
//         ),
//         const SizedBox(width: 12),
//         Flexible(
//           child: Text(
//             value?.toString().trim().isNotEmpty == true
//                 ? value.toString().trim()
//                 : "--",
//             textAlign: TextAlign.end,
//             overflow: TextOverflow.ellipsis,
//             style: GoogleFonts.poppins(
//               fontSize: 12,
//               fontWeight: FontWeight.w500,
//               color: textDark,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//   // Widget _buildProfileDetail(String label, dynamic value) {
//   //   return Row(
//   //     children: [
//   //       Expanded(
//   //         child: _text(
//   //           label,
//   //           size: 12,
//   //           color: textLight,
//   //           weight: FontWeight.w500,
//   //         ),
//   //       ),
//   //       Flexible(
//   //         child: Text(
//   //           value?.toString().trim().isNotEmpty == true
//   //               ? value.toString()
//   //               : "--",
//   //           textAlign: TextAlign.end,
//   //           overflow: TextOverflow.ellipsis,
//   //           style: GoogleFonts.poppins(
//   //             fontSize: 12,
//   //             fontWeight: FontWeight.w600,
//   //             color: textDark,
//   //           ),
//   //         ),
//   //       ),
//   //     ],
//   //   );
//   // }
//   // Widget _buildIdentityCard() {
//   //   final profile = widget.profileData;
//   //   final isActive = profile.isActive == true;
//   //   final isVerified = profile.isVerified == true;
//   //
//   //   return Container(
//   //     margin: const EdgeInsets.fromLTRB(18, 14, 18, 0),
//   //     child: _fintechCard(
//   //       padding: const EdgeInsets.all(16),
//   //       child: Column(
//   //         children: [
//   //           Row(
//   //             children: [
//   //               Container(
//   //                 width: 52,
//   //                 height: 52,
//   //                 decoration: BoxDecoration(
//   //                   color: primary.withValues(alpha: 0.08),
//   //                   borderRadius: BorderRadius.circular(14),
//   //                   border: Border.all(
//   //                     color: primary.withValues(alpha: 0.12),
//   //                   ),
//   //                 ),
//   //                 child: Center(
//   //                   child: Text(
//   //                     _getInitials(profile.agentName ?? ""),
//   //                     style: const TextStyle(
//   //                       color: primary,
//   //                       fontSize: 18,
//   //                       fontWeight: FontWeight.w800,
//   //                     ),
//   //                   ),
//   //                 ),
//   //               ),
//   //
//   //               const SizedBox(width: 13),
//   //
//   //               Expanded(
//   //                 child: Column(
//   //                   crossAxisAlignment: CrossAxisAlignment.start,
//   //                   children: [
//   //                     Text(
//   //                       profile.agentName?.trim().isNotEmpty == true
//   //                           ? profile.agentName!.trim()
//   //                           : "Agent",
//   //                       maxLines: 1,
//   //                       overflow: TextOverflow.ellipsis,
//   //                       style: GoogleFonts.poppins(
//   //                         color: textDark,
//   //                         fontSize: 17,
//   //                         fontWeight: FontWeight.w700,
//   //                       ),
//   //                     ),
//   //                     const SizedBox(height: 3),
//   //                     _text(
//   //                       profile.role?.trim().isNotEmpty == true
//   //                           ? profile.role!.trim().toUpperCase()
//   //                           : "COLLECTION AGENT",
//   //                       size: 9,
//   //                       color: textLight,
//   //                       weight: FontWeight.w700,
//   //                       letterSpacing: 0.7,
//   //                     ),
//   //                   ],
//   //                 ),
//   //               ),
//   //
//   //               if (isVerified)
//   //                 _iconBox(
//   //                   Icons.verified_rounded,
//   //                   color: blue,
//   //                   boxSize: 30,
//   //                   size: 17,
//   //                 ),
//   //             ],
//   //           ),
//   //
//   //           const SizedBox(height: 16),
//   //
//   //           Container(
//   //             padding: const EdgeInsets.symmetric(
//   //               horizontal: 12,
//   //               vertical: 11,
//   //             ),
//   //             decoration: BoxDecoration(
//   //               color: const Color(0xFFF8F9FB),
//   //               borderRadius: BorderRadius.circular(11),
//   //               border: Border.all(color: const Color(0xFFEEF0F3)),
//   //             ),
//   //             child: Row(
//   //               children: [
//   //                 Expanded(
//   //                   child: _miniInfo("AGENT CODE", profile.agentCode),
//   //                 ),
//   //                 Container(width: 1, height: 28, color: border),
//   //                 const SizedBox(width: 14),
//   //                 Expanded(
//   //                   child: _miniInfo("AGENT ID", profile.userId),
//   //                 ),
//   //               ],
//   //             ),
//   //           ),
//   //
//   //           const SizedBox(height: 13),
//   //
//   //           Row(
//   //             children: [
//   //               if (isActive)
//   //                 _lightStatusBadge("ACTIVE", success, Icons.circle),
//   //
//   //               if (isActive && isVerified)
//   //                 const SizedBox(width: 7),
//   //
//   //               if (isVerified)
//   //                 _lightStatusBadge(
//   //                   "VERIFIED",
//   //                   blue,
//   //                   Icons.verified_rounded,
//   //                 ),
//   //
//   //               const Spacer(),
//   //
//   //               _text(
//   //                 "AGENT PROFILE",
//   //                 size: 7.5,
//   //                 color: textLight,
//   //                 weight: FontWeight.w700,
//   //                 letterSpacing: 0.8,
//   //               ),
//   //             ],
//   //           ),
//   //         ],
//   //       ),
//   //     ),
//   //   );
//   // }
//
//   // ============================================================
//   // STATUS BADGE
//   // ============================================================
//
//   Widget _lightStatusBadge(
//       String label,
//       Color color,
//       IconData icon,
//       ) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
//       decoration: BoxDecoration(
//         color: color.withValues(alpha: 0.07),
//         borderRadius: BorderRadius.circular(7),
//         border: Border.all(
//           color: color.withValues(alpha: 0.12),
//         ),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 8, color: color),
//           const SizedBox(width: 5),
//           _text(
//             label,
//             size: 8,
//             color: color,
//             weight: FontWeight.w800,
//             letterSpacing: 0.5,
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ============================================================
//   // MERCHANT CARD
//   // ============================================================
//   Widget _buildMerchantCard() {
//     final profile = widget.profileData;
//     final integrated = profile.isIntegrated == true;
//
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               const Icon(
//                 Icons.account_balance_outlined,
//                 size: 21,
//                 color: textMedium,
//               ),
//               const SizedBox(width: 5),
//
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _text(
//                       "Merchant",
//                       size: 11,
//                       color: textLight,
//                       weight: FontWeight.w500,
//                     ),
//                     const SizedBox(height: 2),
//                     Text(
//                       profile.merchantName?.trim().isNotEmpty == true
//                           ? profile.merchantName!.trim()
//                           : "—",
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: GoogleFonts.poppins(
//                         fontSize: 14,
//                         fontWeight: FontWeight.w600,
//                         color: textDark,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//
//               Container(
//                 width: 7,
//                 height: 7,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: integrated ? success : textLight,
//                 ),
//               ),
//               const SizedBox(width: 6),
//               _text(
//                 integrated ? "Integrated" : "Not integrated",
//                 size: 10,
//                 color: integrated ? success : textLight,
//                 weight: FontWeight.w500,
//               ),
//             ],
//           ),
//
//           const SizedBox(height: 5),
//
//           Divider(
//             height: 1,
//             color: border.withValues(alpha: 0.6),
//           ),
//
//           const SizedBox(height: 5),
//
//           _buildProfileDetail("Merchant ID", profile.merchantId),
//
//           const SizedBox(height: 5),
//
//           Divider(
//             height: 1,
//             color: border.withValues(alpha: 0.6),
//           ),
//
//           const SizedBox(height: 5),
//
//           _buildProfileDetail(
//             "Integration Status",
//             integrated ? "Active" : "Inactive",
//           ),
//         ],
//       ),
//     );
//   }
//   // Widget _buildMerchantCard() {
//   //   final profile = widget.profileData;
//   //   final integrated = profile.isIntegrated == true;
//   //
//   //   return _fintechCard(
//   //     padding: const EdgeInsets.all(16),
//   //     child: Column(
//   //       children: [
//   //         Row(
//   //           children: [
//   //             _iconBox(Icons.account_balance_rounded),
//   //             const SizedBox(width: 12),
//   //
//   //             Expanded(
//   //               child: Column(
//   //                 crossAxisAlignment: CrossAxisAlignment.start,
//   //                 children: [
//   //                   _smallLabel("MERCHANT"),
//   //                   const SizedBox(height: 3),
//   //                   _text(
//   //                     profile.merchantName ?? "—",
//   //                     size: 14,
//   //                     weight: FontWeight.w700,
//   //                     maxLines: 1,
//   //                     overflow: TextOverflow.ellipsis,
//   //                   ),
//   //                 ],
//   //               ),
//   //             ),
//   //
//   //             _statusIndicator(integrated),
//   //           ],
//   //         ),
//   //
//   //         const SizedBox(height: 15),
//   //         const Divider(height: 1, color: border),
//   //         const SizedBox(height: 14),
//   //
//   //         Row(
//   //           children: [
//   //             Expanded(
//   //               child: _miniInfo("MERCHANT ID", profile.merchantId),
//   //             ),
//   //             Container(width: 1, height: 30, color: border),
//   //             const SizedBox(width: 18),
//   //             Expanded(
//   //               child: _miniInfo(
//   //                 "INTEGRATION",
//   //                 integrated ? "Active" : "Inactive",
//   //                 valueColor: integrated ? success : textMedium,
//   //               ),
//   //             ),
//   //           ],
//   //         ),
//   //       ],
//   //     ),
//   //   );
//   // }
//
//   Widget _statusIndicator(bool active) {
//     final color = active ? success : textLight;
//
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
//       decoration: BoxDecoration(
//         color: color.withValues(alpha: 0.08),
//         borderRadius: BorderRadius.circular(7),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(
//             width: 5,
//             height: 5,
//             decoration: BoxDecoration(
//               color: color,
//               shape: BoxShape.circle,
//             ),
//           ),
//           const SizedBox(width: 5),
//           _text(
//             active ? "LIVE" : "OFF",
//             size: 8,
//             color: color,
//             weight: FontWeight.w800,
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ============================================================
//   // ENABLED SERVICES
//   // ============================================================
//
//   Widget _buildServices() {
//     final products = widget.profileData.enabledProducts ?? <String>[];
//     final services = _buildServiceList(products);
//
//     if (services.isEmpty) return _emptyServicesCard();
//
//     return SizedBox(
//       height: 168,
//       child: ListView.separated(
//         scrollDirection: Axis.horizontal,
//         physics: const BouncingScrollPhysics(),
//         padding: const EdgeInsets.only(right: 4),
//         itemCount: services.length,
//         separatorBuilder: (_, __) => const SizedBox(width: 12),
//         itemBuilder: (_, index) => services[index],
//       ),
//     );
//   }
//
//   List<Widget> _buildServiceList(List<String> products) {
//     const config = {
//       "RD": ("Recurring Deposit", Icons.savings_outlined, blue),
//       "SB": ("Daily Deposit", Icons.money_outlined, Colors.green),
//       "RDCL": ("RD Collection", Icons.payments_outlined, primary),
//       "LOAN": (
//       "Loan Collection",
//       Icons.account_balance_wallet_outlined,
//       purple,
//       ),
//     };
//
//     return products.where(config.containsKey).map((product) {
//       final item = config[product]!;
//
//       return _serviceCard(
//         title: product,
//         subtitle: item.$1,
//         icon: item.$2,
//         color: item.$3,
//         serviceCount: 1,
//       );
//     }).toList();
//   }
//
//   Widget _serviceCard({
//     required String title,
//     required String subtitle,
//     required IconData icon,
//     required Color color,
//     required int serviceCount,
//   }) {
//     return SizedBox(
//       width: 175,
//       child: _fintechCard(
//         child: Stack(
//           children: [
//             Positioned(
//               top: -30,
//               right: -30,
//               child: Container(
//                 width: 90,
//                 height: 90,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: color.withValues(alpha: 0.055),
//                 ),
//               ),
//             ),
//
//             Padding(
//               padding: const EdgeInsets.all(15),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       _iconBox(
//                         icon,
//                         color: color,
//                         boxSize: 43,
//                         size: 21,
//                         backgroundColor: color.withValues(alpha: 0.10),
//                       ),
//                       const Spacer(),
//                       _iconBox(
//                         Icons.arrow_forward_rounded,
//                         color: color,
//                         boxSize: 28,
//                         size: 15,
//                         backgroundColor: color.withValues(alpha: 0.07),
//                       ),
//                     ],
//                   ),
//
//                   const Spacer(),
//
//                   Text(
//                     title,
//                     style: GoogleFonts.poppins(
//                       fontSize: 16,
//                       fontWeight: FontWeight.w800,
//                       color: textDark,
//                     ),
//                   ),
//
//                   const SizedBox(height: 2),
//
//                   _text(
//                     subtitle,
//                     size: 10.5,
//                     color: textLight,
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//
//                   const SizedBox(height: 11),
//
//                   Row(
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 8,
//                           vertical: 4,
//                         ),
//                         decoration: BoxDecoration(
//                           color: color.withValues(alpha: 0.08),
//                           borderRadius: BorderRadius.circular(7),
//                         ),
//                         child: _text(
//                           "$serviceCount services",
//                           size: 9,
//                           color: color,
//                           weight: FontWeight.w700,
//                         ),
//                       ),
//                       const Spacer(),
//                       _text(
//                         "View",
//                         size: 9.5,
//                         color: textLight,
//                         weight: FontWeight.w700,
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _emptyServicesCard() {
//     return _fintechCard(
//       padding: const EdgeInsets.all(20),
//       child: Row(
//         children: [
//           const Icon(Icons.grid_view_rounded, color: textLight, size: 22),
//           const SizedBox(width: 12),
//           _text(
//             "No services enabled",
//             size: 12,
//             color: textMedium,
//             weight: FontWeight.w600,
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ============================================================
//   // ACCOUNT CARD
//   // ============================================================
//   Widget _buildAccountCard() {
//     final profile = widget.profileData;
//
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Header
//           Row(
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       "Account information",
//                       style: GoogleFonts.poppins(
//                         fontSize: 15,
//                         fontWeight: FontWeight.w600,
//                         color: textDark,
//                       ),
//                     ),
//                     _text(
//                       "Your registered account details",
//                       size: 10,
//                       color: textLight,
//                     ),
//                   ],
//                 ),
//               ),
//
//               InkWell(
//                 onTap: _testVoice,
//                 borderRadius: BorderRadius.circular(20),
//                 child: const Padding(
//                   padding: EdgeInsets.all(5),
//                   child: Icon(
//                     Icons.more_horiz_rounded,
//                     size: 21,
//                     color: textMedium,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//
//           const SizedBox(height: 20),
//
//           // Contact details
//           _accountSectionTitle("CONTACT DETAILS"),
//
//           const SizedBox(height: 10),
//
//           Row(
//             children: [
//               Expanded(
//                 child: _accountInfo(
//                   icon: Icons.phone_outlined,
//                   label: "Mobile",
//                   value: profile.mobileNumber,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: _accountInfo(
//                   icon: Icons.mail_outline_rounded,
//                   label: "Email",
//                   value: profile.email,
//                 ),
//               ),
//             ],
//           ),
//
//           const SizedBox(height: 18),
//
//           Divider(
//             height: 1,
//             color: border.withValues(alpha: 0.6),
//           ),
//
//           const SizedBox(height: 18),
//
//           // Work details
//           _accountSectionTitle("WORK DETAILS"),
//
//           const SizedBox(height: 10),
//
//           Row(
//             children: [
//               Expanded(
//                 child: _accountInfo(
//                   icon: Icons.work_outline_rounded,
//                   label: "Role",
//                   value: profile.role,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: _accountInfo(
//                   icon: Icons.badge_outlined,
//                   label: "Agent ID",
//                   value: profile.userId,
//                 ),
//               ),
//             ],
//           ),
//
//           const SizedBox(height: 14),
//
//           Row(
//             children: [
//               Expanded(
//                 child: _accountInfo(
//                   icon: Icons.account_balance_outlined,
//                   label: "Branch",
//                   value: profile.branchName,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: _accountInfo(
//                   icon: Icons.tag_rounded,
//                   label: "Branch Code",
//                   value: profile.branchCode,
//                 ),
//               ),
//             ],
//           ),
//
//           const SizedBox(height: 14),
//
//           _accountInfo(
//             icon: Icons.numbers_rounded,
//             label: "Agent Code",
//             value: profile.agentCode,
//           ),
//         ],
//       ),
//     );
//   }
//   // Widget _buildAccountCard() {
//   //   final profile = widget.profileData;
//   //
//   //   return _fintechCard(
//   //     padding: const EdgeInsets.fromLTRB(15, 15, 15, 14),
//   //     child: Column(
//   //       crossAxisAlignment: CrossAxisAlignment.start,
//   //       children: [
//   //         Row(
//   //           children: [
//   //             _iconBox(Icons.account_circle_outlined),
//   //             const SizedBox(width: 11),
//   //
//   //             Expanded(
//   //               child: Column(
//   //                 crossAxisAlignment: CrossAxisAlignment.start,
//   //                 children: [
//   //                   Text(
//   //                     "Account information",
//   //                     style: GoogleFonts.poppins(
//   //                       fontSize: 14,
//   //                       fontWeight: FontWeight.w700,
//   //                       color: textDark,
//   //                     ),
//   //                   ),
//   //                   _text(
//   //                     "Your registered account details",
//   //                     size: 9.5,
//   //                     color: textLight,
//   //                   ),
//   //                 ],
//   //               ),
//   //             ),
//   //
//   //             InkWell(
//   //               onTap: _testVoice,
//   //               borderRadius: BorderRadius.circular(20),
//   //               child: _iconBox(
//   //                 Icons.more_horiz_rounded,
//   //                 color: textMedium,
//   //                 boxSize: 30,
//   //                 size: 17,
//   //                 backgroundColor: const Color(0xFFF7F8FA),
//   //               ),
//   //             ),
//   //           ],
//   //         ),
//   //
//   //         const SizedBox(height: 16),
//   //
//   //         _accountSectionTitle("CONTACT DETAILS"),
//   //         const SizedBox(height: 8),
//   //
//   //         Row(
//   //           children: [
//   //             Expanded(
//   //               child: _accountInfo(
//   //                 icon: Icons.phone_outlined,
//   //                 label: "Mobile",
//   //                 value: profile.mobileNumber,
//   //               ),
//   //             ),
//   //             const SizedBox(width: 10),
//   //             Expanded(
//   //               child: _accountInfo(
//   //                 icon: Icons.mail_outline_rounded,
//   //                 label: "Email",
//   //                 value: profile.email,
//   //               ),
//   //             ),
//   //           ],
//   //         ),
//   //
//   //         const SizedBox(height: 12),
//   //
//   //         _accountSectionTitle("WORK DETAILS"),
//   //         const SizedBox(height: 8),
//   //
//   //         Row(
//   //           children: [
//   //             Expanded(
//   //               child: _accountInfo(
//   //                 icon: Icons.work_outline_rounded,
//   //                 label: "Role",
//   //                 value: profile.role,
//   //               ),
//   //             ),
//   //             const SizedBox(width: 10),
//   //             Expanded(
//   //               child: _accountInfo(
//   //                 icon: Icons.badge_outlined,
//   //                 label: "Agent ID",
//   //                 value: profile.userId,
//   //               ),
//   //             ),
//   //           ],
//   //         ),
//   //
//   //         const SizedBox(height: 10),
//   //
//   //         Row(
//   //           children: [
//   //             Expanded(
//   //               child: _accountInfo(
//   //                 icon: Icons.account_balance_outlined,
//   //                 label: "Branch",
//   //                 value: profile.branchName,
//   //               ),
//   //             ),
//   //             const SizedBox(width: 10),
//   //             Expanded(
//   //               child: _accountInfo(
//   //                 icon: Icons.tag_rounded,
//   //                 label: "Branch Code",
//   //                 value: profile.branchCode,
//   //               ),
//   //             ),
//   //           ],
//   //         ),
//   //
//   //         const SizedBox(height: 10),
//   //
//   //         _accountInfo(
//   //           icon: Icons.numbers_rounded,
//   //           label: "Agent Code",
//   //           value: profile.agentCode,
//   //           highlighted: true,
//   //         ),
//   //       ],
//   //     ),
//   //   );
//   // }
//
//   Widget _accountSectionTitle(String title) {
//     return _text(
//       title,
//       size: 8,
//       color: textLight,
//       weight: FontWeight.w800,
//       letterSpacing: 0.8,
//     );
//   }
//
//   // ============================================================
//   // ACCOUNT INFORMATION ITEM
//   // ============================================================
//
//   Widget _accountInfo({
//     required IconData icon,
//     required String label,
//     required String? value,
//     bool highlighted = false,
//   }) {
//     final displayValue = value?.trim().isNotEmpty == true
//         ? value!.trim()
//         : "—";
//
//     return Container(
//       constraints: const BoxConstraints(minHeight: 58),
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
//       decoration: BoxDecoration(
//         color: highlighted
//             ? navy.withValues(alpha: 0.035)
//             : const Color(0xFFF9FAFB),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(
//           color: highlighted
//               ? navy.withValues(alpha: 0.08)
//               : const Color(0xFFF0F1F3),
//         ),
//       ),
//       child: Row(
//         children: [
//           _iconBox(
//             icon,
//             color: highlighted ? navySoft : textMedium,
//             boxSize: 31,
//             size: 15,
//             backgroundColor: highlighted
//                 ? navy.withValues(alpha: 0.08)
//                 : Colors.white,
//           ),
//
//           const SizedBox(width: 9),
//
//           Expanded(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _text(
//                   label.toUpperCase(),
//                   size: 7,
//                   color: textLight,
//                   weight: FontWeight.w800,
//                   letterSpacing: 0.55,
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//
//                 const SizedBox(height: 3),
//
//                 _text(
//                   displayValue,
//                   size: 10.5,
//                   weight: FontWeight.w600,
//                   maxLines: highlighted ? 1 : 2,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ============================================================
//   // MINI INFORMATION
//   // ============================================================
//
//   Widget _miniInfo(
//       String label,
//       String? value, {
//         Color valueColor = textDark,
//       }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _text(
//           label,
//           size: 7.5,
//           color: textLight,
//           weight: FontWeight.w700,
//           letterSpacing: 0.5,
//         ),
//         const SizedBox(height: 4),
//         _text(
//           value?.trim().isNotEmpty == true ? value!.trim() : "—",
//           size: 11,
//           color: valueColor,
//           weight: FontWeight.w700,
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//         ),
//       ],
//     );
//   }
//
//   // ============================================================
//   // ACTION CARD
//   // ============================================================
//
//   Widget _buildActionCard({
//     required IconData icon,
//     required String title,
//     required String subtitle,
//     required Color color,
//     required VoidCallback onTap,
//   }) {
//     return Material(
//       color: surface,
//       borderRadius: BorderRadius.circular(13),
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(13),
//         child: Container(
//           constraints: const BoxConstraints(minHeight: 64),
//           padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(13),
//             border: Border.all(color: border),
//           ),
//           child: Row(
//             children: [
//               _iconBox(
//                 icon,
//                 color: color,
//                 boxSize: 38,
//                 size: 19,
//               ),
//
//               const SizedBox(width: 11),
//
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _text(title, size: 12.5, weight: FontWeight.w700),
//                     const SizedBox(height: 2),
//                     _text(subtitle, size: 9.5, color: textLight),
//                   ],
//                 ),
//               ),
//
//               Icon(
//                 Icons.arrow_forward_ios_rounded,
//                 size: 12,
//                 color: Colors.grey.shade400,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ============================================================
//   // INITIALS
//   // ============================================================
//
//   String _getInitials(String name) {
//     final parts = name.trim().split(RegExp(r'\s+'))
//         .where((e) => e.isNotEmpty)
//         .toList();
//
//     if (parts.isEmpty) return "U";
//     if (parts.length == 1) return parts.first[0].toUpperCase();
//
//     return "${parts.first[0]}${parts.last[0]}".toUpperCase();
//   }
//
//   // ============================================================
//   // LOGOUT DIALOG
//   // ============================================================
//
//   Future<void> showLogoutDialog(BuildContext context) {
//     return showDialog(
//       context: context,
//       barrierDismissible: true,
//       barrierColor: Colors.black.withValues(alpha: 0.50),
//       builder: (dialogContext) {
//         return Dialog(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           insetPadding: const EdgeInsets.symmetric(horizontal: 24),
//           child: _fintechCard(
//             padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 _iconBox(
//                   Icons.logout_rounded,
//                   color: danger,
//                   boxSize: 52,
//                   size: 24,
//                   backgroundColor: danger.withValues(alpha: 0.08),
//                 ),
//
//                 const SizedBox(height: 17),
//
//                 Text(
//                   "Log out?",
//                   style: GoogleFonts.poppins(
//                     color: textDark,
//                     fontSize: 19,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//
//                 const SizedBox(height: 7),
//
//                 _text(
//                   "Are you sure you want to log out of your account?",
//                   size: 12,
//                   color: textMedium,
//                 ),
//
//                 const SizedBox(height: 20),
//
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 13,
//                     vertical: 11,
//                   ),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFFF8F9FB),
//                     borderRadius: BorderRadius.circular(11),
//                     border: Border.all(color: border),
//                   ),
//                   child: Row(
//                     children: [
//                       const Icon(
//                         Icons.lock_outline_rounded,
//                         color: navySoft,
//                         size: 17,
//                       ),
//                       const SizedBox(width: 9),
//                       Expanded(
//                         child: _text(
//                           "Your account remains secure. You'll need to sign in again to continue.",
//                           size: 10.5,
//                           color: textMedium,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 const SizedBox(height: 20),
//
//                 Row(
//                   children: [
//                     Expanded(
//                       child: SizedBox(
//                         height: 45,
//                         child: OutlinedButton(
//                           onPressed: () => Navigator.pop(dialogContext),
//                           style: OutlinedButton.styleFrom(
//                             foregroundColor: textDark,
//                             side: const BorderSide(color: border),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(11),
//                             ),
//                           ),
//                           child: _text(
//                             "Cancel",
//                             size: 13,
//                             weight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ),
//
//                     const SizedBox(width: 10),
//
//                     Expanded(
//                       child: SizedBox(
//                         height: 45,
//                         child: ElevatedButton(
//                           onPressed: () => performLogout(dialogContext),
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: danger,
//                             foregroundColor: Colors.white,
//                             elevation: 0,
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(11),
//                             ),
//                           ),
//                           child: _text(
//                             "Log out",
//                             size: 13,
//                             color: Colors.white,
//                             weight: FontWeight.w700,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   // ============================================================
//   // PERFORM LOGOUT
//   // ============================================================
//
//   Future<void> performLogout(BuildContext context) async {
//     context.read<AuthenticationBloc>().add(
//       FcmUnregisterEvent(
//         widget.profileData.agentCode!,
//         widget.profileData.mobileNumber!,
//         "",
//         "",
//         widget.profileData.eCollectFcmToken.toString(),
//         widget.profileData.bearerToken!,
//       ),
//     );
//
//     await SharedPref.shared.clearAll();
//
//     if (!context.mounted) return;
//
//     Navigator.pushAndRemoveUntil(
//       context,
//       MaterialPageRoute(builder: (_) => const SplashScreen()),
//           (route) => false,
//     );
//   }
//
//   // ============================================================
//   // PROFILE ACTIONS
//   // ============================================================
//
//   void handleProfileItemClick(BuildContext context, String label) {
//     switch (label) {
//       case "Logout":
//         showLogoutDialog(context);
//         break;
//
//       case "Contact Us":
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (_) => const ContactUsPage()),
//         );
//         break;
//     }
//   }
// }

