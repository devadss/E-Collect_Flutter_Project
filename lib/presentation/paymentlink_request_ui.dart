import 'package:e_Collect/core/colors.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';


class PaymentLinkRequestUi extends StatefulWidget {
  final String customerMobileNumber;
  final String paymentLink;

  const PaymentLinkRequestUi({
    super.key,
    required this.customerMobileNumber,
    required this.paymentLink,
  });

  @override
  State<PaymentLinkRequestUi> createState() =>
      _PaymentLinkRequestUiState();
}

class _PaymentLinkRequestUiState extends State<PaymentLinkRequestUi> {
  final TextEditingController phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();

    phoneController.text =
        widget.customerMobileNumber.replaceAll("+91", "");
  }

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------

  bool get _hasValidMobile {
    final value = phoneController.text.trim();
    return RegExp(r'^[6-9]\d{9}$').hasMatch(value);
  }

  String get _maskedMobile {
    final value = phoneController.text.trim();

    if (value.length != 10) {
      return value;
    }

    return "${value.substring(0, 2)}XXXXXX${value.substring(8)}";
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  Future<void> _sharePaymentLink(String channel) async {
    FocusScope.of(context).unfocus();

    if (!_hasValidMobile) {
      _showMessage("Please enter a valid 10-digit mobile number.");
      return;
    }

    final message =
        "Payment request from e-Collect\n\n"
        "Please use the secure payment link below to complete your payment:\n\n"
        "${widget.paymentLink}";

    try {
      await Share.share(message);

      if (mounted) {
        _showMessage("Payment link ready to share via $channel.");
      }
    } catch (e) {
      if (mounted) {
        _showMessage("Unable to share the payment link.");
      }
    }
  }

  // ------------------------------------------------------------
  // Build
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final Color primary = home1;

    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),

      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleSpacing: 4,

        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: Color(0xff172033),
          ),
        ),

        title: const Text(
          "Payment Request",
          style: TextStyle(
            color: Color(0xff172033),
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // ------------------------------------------------------
                    // PAGE HEADER
                    // ------------------------------------------------------

                    const Text(
                      "Send Payment Link",
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        color: Color(0xff111827),
                        letterSpacing: -0.7,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      "Create a secure payment request for your customer.",
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w400,
                      ),
                    ),

                    const SizedBox(height: 22),

                    // ------------------------------------------------------
                    // PAYMENT STATUS CARD
                    // ------------------------------------------------------

                    _paymentStatusCard(primary),

                    const SizedBox(height: 20),

                    // ------------------------------------------------------
                    // CUSTOMER SECTION
                    // ------------------------------------------------------

                    _sectionTitle(
                      title: "CUSTOMER DETAILS",
                      icon: Icons.person_outline_rounded,
                    ),

                    const SizedBox(height: 9),

                    _customerCard(primary),

                    const SizedBox(height: 22),

                    // ------------------------------------------------------
                    // PAYMENT LINK SECTION
                    // ------------------------------------------------------

                    _sectionTitle(
                      title: "PAYMENT LINK",
                      icon: Icons.link_rounded,
                    ),

                    const SizedBox(height: 9),

                    _paymentLinkCard(primary),

                    const SizedBox(height: 22),

                    // ------------------------------------------------------
                    // DELIVERY SECTION
                    // ------------------------------------------------------

                    _sectionTitle(
                      title: "SHARE PAYMENT LINK",
                      icon: Icons.send_outlined,
                    ),

                    const SizedBox(height: 9),

                    _channelCard(
                      icon: Icons.chat_rounded,
                      title: "WhatsApp",
                      subtitle: "Share securely through WhatsApp",
                      iconColor: const Color(0xff128C7E),
                      onTap: () => _sharePaymentLink("WhatsApp"),
                    ),

                    const SizedBox(height: 10),

                    _channelCard(
                      icon: Icons.sms_outlined,
                      title: "SMS",
                      subtitle: "Send the payment link by SMS",
                      iconColor: primary,
                      onTap: () => _sharePaymentLink("SMS"),
                    ),

                    const SizedBox(height: 22),

                    // ------------------------------------------------------
                    // SECURITY / TRUST
                    // ------------------------------------------------------

                    _securityCard(primary),

                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),

            // ------------------------------------------------------------
            // BOTTOM ACTION
            // ------------------------------------------------------------

            _bottomAction(primary),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // PAYMENT STATUS CARD
  // ============================================================

  Widget _paymentStatusCard(Color primary) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xffE6EAF0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [

          // Status icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: primary.withAlpha(15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.verified_outlined,
              color: primary,
              size: 25,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Row(
                  children: [
                    const Text(
                      "Payment Link",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xff182033),
                      ),
                    ),

                    const SizedBox(width: 8),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xffEAF8F1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        "READY",
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                          color: Color(0xff16845B),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 5),

                Text(
                  "Secure payment request generated",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),

          Icon(
            Icons.check_circle_rounded,
            color: primary,
            size: 22,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CUSTOMER CARD
  // ============================================================

  Widget _customerCard(Color primary) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xffE5E9EF),
        ),
      ),
      child: Column(
        children: [

          Row(
            children: [

              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xffF1F4F8),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  Icons.phone_iphone_rounded,
                  color: primary,
                  size: 21,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      "Mobile Number",
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      _maskedMobile.isEmpty
                          ? "Enter mobile number"
                          : "+91 $_maskedMobile",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xff172033),
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.lock_outline_rounded,
                size: 17,
                color: Color(0xff8A94A6),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Container(
            height: 58,
            decoration: BoxDecoration(
              color: const Color(0xffF8F9FB),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: const Color(0xffE4E8EE),
              ),
            ),
            child: Row(
              children: [

                const SizedBox(width: 14),

                const Text(
                  "+91",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xff303A4D),
                  ),
                ),

                const SizedBox(width: 12),

                Container(
                  width: 1,
                  height: 25,
                  color: const Color(0xffD9DEE6),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,

                    onChanged: (_) {
                      setState(() {});
                    },

                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xff172033),
                      letterSpacing: 0.5,
                    ),

                    decoration: const InputDecoration(
                      hintText: "Enter mobile number",
                      hintStyle: TextStyle(
                        color: Color(0xff9AA3B2),
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                      border: InputBorder.none,
                      counterText: "",
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),

                if (_hasValidMobile)
                  const Padding(
                    padding: EdgeInsets.only(right: 14),
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 19,
                      color: Color(0xff16845B),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 9),

          Row(
            children: [
              Icon(
                Icons.shield_outlined,
                size: 14,
                color: Colors.grey.shade500,
              ),

              const SizedBox(width: 5),

              Text(
                "Customer information is securely handled",
                style: TextStyle(
                  fontSize: 10.5,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PAYMENT LINK CARD
  // ============================================================

  Widget _paymentLinkCard(Color primary) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xffE5E9EF),
        ),
      ),
      child: Row(
        children: [

          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: primary.withAlpha(13),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              Icons.link_rounded,
              color: primary,
              size: 21,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const Text(
                  "Secure Payment URL",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xff172033),
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  widget.paymentLink,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: const Color(0xffF0F8F4),
              borderRadius: BorderRadius.circular(7),
            ),
            child: const Text(
              "SECURE",
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
                color: Color(0xff16845B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SHARE CHANNEL CARD
  // ============================================================

  Widget _channelCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xffE5E9EF),
            ),
          ),
          child: Row(
            children: [

              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: iconColor.withAlpha(16),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 21,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xff172033),
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                width: 31,
                height: 31,
                decoration: BoxDecoration(
                  color: const Color(0xffF4F6F8),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: Color(0xff6B7280),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SECURITY CARD
  // ============================================================

  Widget _securityCard(Color primary) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xffF8FAFC),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: const Color(0xffE5E9EF),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Container(
            width: 35,
            height: 35,
            decoration: BoxDecoration(
              color: primary.withAlpha(12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              Icons.security_rounded,
              color: primary,
              size: 18,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const Text(
                  "Secure payment experience",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xff303A4D),
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  "Your customer will be redirected to a secure "
                      "payment page to complete the transaction.",
                  style: TextStyle(
                    fontSize: 10.5,
                    height: 1.4,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SECTION TITLE
  // ============================================================

  Widget _sectionTitle({
    required String title,
    required IconData icon,
  }) {
    return Row(
      children: [

        Icon(
          icon,
          size: 15,
          color: const Color(0xff687386),
        ),

        const SizedBox(width: 6),

        Text(
          title,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
            color: Color(0xff687386),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // BOTTOM ACTION
  // ============================================================

  Widget _bottomAction(Color primary) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Colors.grey.shade200,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () => _sharePaymentLink("payment channel"),
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                Icon(
                  Icons.send_rounded,
                  size: 18,
                ),

                SizedBox(width: 9),

                Text(
                  "SEND PAYMENT LINK",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
// class PaymentLinkRequestUi extends StatefulWidget {
//   final String customerMobileNumber;
//   final String paymentLink;
//
//   const PaymentLinkRequestUi({
//     super.key,
//     required this.customerMobileNumber,
//     required this.paymentLink,
//   });
//
//   @override
//   State<PaymentLinkRequestUi> createState() =>
//       _PaymentLinkRequestUiState();
// }
//
// class _PaymentLinkRequestUiState extends State<PaymentLinkRequestUi> {
//   final TextEditingController phoneController = TextEditingController();
//
//   @override
//   void initState() {
//     super.initState();
//     phoneController.text =
//         widget.customerMobileNumber.replaceAll("+91", "");
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xffF6F8FC),
//       appBar: AppBar(
//         backgroundColor: home1,
//         elevation: 0,
//         centerTitle: false,
//         titleSpacing: 20,
//         title: const Text(
//           "Send Payment Link",
//           style: TextStyle(
//             color: Colors.white,
//             fontSize: 19,
//             fontWeight: FontWeight.w700,
//           ),
//         ),
//       ),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // ------------------------------------------------------------
//               // Header
//               // ------------------------------------------------------------
//               const Text(
//                 "Send a payment request",
//                 style: TextStyle(
//                   fontSize: 26,
//                   fontWeight: FontWeight.w800,
//                   color: Color(0xff111827),
//                   letterSpacing: -0.5,
//                 ),
//               ),
//
//               const SizedBox(height: 8),
//
//               Text(
//                 "Enter your customer's mobile number to share the payment link.",
//                 style: TextStyle(
//                   fontSize: 14,
//                   height: 1.5,
//                   color: Colors.grey.shade600,
//                 ),
//               ),
//
//               const SizedBox(height: 28),
//
//               // ------------------------------------------------------------
//               // Payment Link Preview
//               // ------------------------------------------------------------
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(18),
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: [
//                       home1,
//                       home1.withAlpha(220),
//                     ],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),
//                   borderRadius: BorderRadius.circular(22),
//                   boxShadow: [
//                     BoxShadow(
//                       color: home1.withAlpha(35),
//                       blurRadius: 20,
//                       offset: const Offset(0, 8),
//                     ),
//                   ],
//                 ),
//                 child: Row(
//                   children: [
//                     Container(
//                       width: 46,
//                       height: 46,
//                       decoration: BoxDecoration(
//                         color: Colors.white.withAlpha(35),
//                         borderRadius: BorderRadius.circular(14),
//                       ),
//                       child: const Icon(
//                         Icons.link_rounded,
//                         color: Colors.white,
//                         size: 24,
//                       ),
//                     ),
//
//                     const SizedBox(width: 14),
//
//                     const Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             "Payment link ready",
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontSize: 14,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                           SizedBox(height: 4),
//                           Text(
//                             "Your customer can pay securely",
//                             style: TextStyle(
//                               color: Colors.white70,
//                               fontSize: 12,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//
//                     const Icon(
//                       Icons.check_circle_rounded,
//                       color: Colors.white,
//                       size: 22,
//                     ),
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 28),
//
//               // ------------------------------------------------------------
//               // Phone Number Label
//               // ------------------------------------------------------------
//               const Text(
//                 "CUSTOMER MOBILE NUMBER",
//                 style: TextStyle(
//                   fontSize: 11,
//                   fontWeight: FontWeight.w800,
//                   letterSpacing: 1,
//                   color: Color(0xff6B7280),
//                 ),
//               ),
//
//               const SizedBox(height: 10),
//
//               // ------------------------------------------------------------
//               // Phone Number Field
//               // ------------------------------------------------------------
//               Container(
//                 height: 62,
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(17),
//                   border: Border.all(
//                     color: Colors.grey.shade200,
//                     width: 1,
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withAlpha(8),
//                       blurRadius: 15,
//                       offset: const Offset(0, 5),
//                     ),
//                   ],
//                 ),
//                 child: Row(
//                   children: [
//                     const SizedBox(width: 16),
//
//                     Container(
//                       width: 40,
//                       height: 40,
//                       decoration: BoxDecoration(
//                         color: home1.withAlpha(15),
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Icon(
//                         Icons.phone_iphone_rounded,
//                         color: home1,
//                         size: 21,
//                       ),
//                     ),
//
//                     const SizedBox(width: 12),
//
//                     Container(
//                       height: 28,
//                       width: 1,
//                       color: Colors.grey.shade200,
//                     ),
//
//                     const SizedBox(width: 12),
//
//                     Expanded(
//                       child: TextField(
//                         controller: phoneController,
//                         keyboardType: TextInputType.phone,
//                         maxLength: 10,
//                         style: const TextStyle(
//                           fontSize: 17,
//                           fontWeight: FontWeight.w600,
//                           color: Color(0xff111827),
//                           letterSpacing: 0.5,
//                         ),
//                         decoration: const InputDecoration(
//                           hintText: "Enter mobile number",
//                           hintStyle: TextStyle(
//                             color: Color(0xff9CA3AF),
//                             fontSize: 15,
//                             fontWeight: FontWeight.w400,
//                           ),
//                           counterText: "",
//                           border: InputBorder.none,
//                           contentPadding: EdgeInsets.zero,
//                         ),
//                       ),
//                     ),
//
//                     const SizedBox(width: 12),
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 10),
//
//               Row(
//                 children: [
//                   Icon(
//                     Icons.lock_outline_rounded,
//                     size: 14,
//                     color: Colors.grey.shade500,
//                   ),
//                   const SizedBox(width: 5),
//                   Text(
//                     "Your customer's number is kept secure",
//                     style: TextStyle(
//                       fontSize: 11,
//                       color: Colors.grey.shade500,
//                     ),
//                   ),
//                 ],
//               ),
//
//               const SizedBox(height: 30),
//
//               // ------------------------------------------------------------
//               // Send Via
//               // ------------------------------------------------------------
//               const Text(
//                 "SEND VIA",
//                 style: TextStyle(
//                   fontSize: 11,
//                   fontWeight: FontWeight.w800,
//                   letterSpacing: 1,
//                   color: Color(0xff6B7280),
//                 ),
//               ),
//
//               const SizedBox(height: 12),
//
//               // ------------------------------------------------------------
//               // WhatsApp
//               // ------------------------------------------------------------
//               _sendOption(
//                 icon: Icons.chat_rounded,
//                 title: "WhatsApp",
//                 subtitle: "Instant delivery",
//                 color: const Color(0xff25D366),
//                 onTap: () {
//                   phoneController.text.isNotEmpty ?
//                   Share.share(
//                     "Here is your payment link: ${widget.paymentLink}",
//                   ):
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(content: Text("Enter mobile number"))
//                       )
//
//                   ;
//                 },
//               ),
//
//               const SizedBox(height: 12),
//
//               // ------------------------------------------------------------
//               // SMS
//               // ------------------------------------------------------------
//               _sendOption(
//                 icon: Icons.sms_rounded,
//                 title: "SMS",
//                 subtitle: "Send as a text message",
//                 color: home1,
//                 onTap: () {
//                   phoneController.text.isNotEmpty?
//                   Share.share(
//                     "Here is your payment link: ${widget.paymentLink}",
//                   ):
//                   ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(content: Text("Enter mobile number"))
//                   );
//                 },
//               ),
//
//               const SizedBox(height: 30),
//
//               // ------------------------------------------------------------
//               // Security Info
//               // ------------------------------------------------------------
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(15),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(16),
//                   border: Border.all(
//                     color: Colors.grey.shade200,
//                   ),
//                 ),
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Icon(
//                       Icons.verified_user_outlined,
//                       color: home1,
//                       size: 20,
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: Text(
//                         "The payment link is secure and can be opened on any device.",
//                         style: TextStyle(
//                           color: Colors.grey.shade600,
//                           fontSize: 12,
//                           height: 1.4,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 20),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _sendOption({
//   required IconData icon,
//   required String title,
//   required String subtitle,
//   required Color color,
//   required VoidCallback onTap,
//   }) {
//   return Material(
//   color: Colors.white,
//   borderRadius: BorderRadius.circular(18),
//   child: InkWell(
//   onTap: onTap,
//   borderRadius: BorderRadius.circular(18),
//   child: Container(
//   padding: const EdgeInsets.symmetric(
//   horizontal: 15,
//   vertical: 14,
//   ),
//   decoration: BoxDecoration(
//   borderRadius: BorderRadius.circular(18),
//   border: Border.all(
//   color: Colors.grey.shade200,
//   ),
//   ),
//   child: Row(
//   children: [
//   Container(
//   width: 46,
//   height: 46,
//   decoration: BoxDecoration(
//   color: color.withAlpha(18),
//   borderRadius: BorderRadius.circular(14),
//   ),
//   child: Icon(
//   icon,
//   color: color,
//   size: 23,
//   ),
//   ),
//
//   const SizedBox(width: 14),
//
//   Expanded(
//   child: Column(
//   crossAxisAlignment: CrossAxisAlignment.start,
//   children: [
//   Text(
//   title,
//   style: const TextStyle(
//   fontSize: 15,
//   fontWeight: FontWeight.w700,
//   color: Color(0xff111827),
//   ),
//   ),
//   const SizedBox(height: 3),
//   Text(
//   subtitle,
//   style: TextStyle(
//   fontSize: 12,
//   color: Colors.grey.shade500,
//   ),
//   ),
//   ],
//   ),
//   ),
//
//   Container(
//   width: 34,
//   height: 34,
//   decoration: BoxDecoration(
//   color: const Color(0xffF5F6F8),
//   borderRadius: BorderRadius.circular(10),
//   ),
//   child: const Icon(
//   Icons.arrow_forward_ios_rounded,
//   size: 14,
//   color: Color(0xff6B7280),
//   ),
//   ),
//   ],
//   ),
//   ),
//   ),
//   );
//   }
//
//
// // Widget build(BuildContext context) {
//   //   return Scaffold(
//   //     backgroundColor: const Color(0xffF7F8FA),
//   //     appBar: AppBar(
//   //       elevation: 0,
//   //       backgroundColor: home1.withAlpha(200),
//   //       centerTitle: true,
//   //       title: const Text(
//   //         "Send Payment Link",
//   //         style: TextStyle(
//   //           color: Colors.white,
//   //           fontWeight: FontWeight.w600,
//   //           fontSize: 20,
//   //         ),
//   //       ),
//   //     ),
//   //     body: Padding(
//   //       padding: const EdgeInsets.all(20),
//   //       child: Column(
//   //         children: [
//   //           const SizedBox(height: 20),
//   //
//   //           /// Title
//   //           const Text(
//   //             "Enter Customer Number",
//   //             style: TextStyle(
//   //               fontSize: 20,
//   //               fontWeight: FontWeight.w700,
//   //             ),
//   //           ),
//   //
//   //           const SizedBox(height: 8),
//   //
//   //           const Text(
//   //             "We’ll send the payment link via SMS or WhatsApp",
//   //             textAlign: TextAlign.center,
//   //             style: TextStyle(color: Colors.grey),
//   //           ),
//   //
//   //           const SizedBox(height: 30),
//   //
//   //           /// Phone Field Card
//   //           Container(
//   //             height:50 ,
//   //             padding: const EdgeInsets.symmetric(horizontal: 16),
//   //             decoration: BoxDecoration(
//   //               color: Colors.white,
//   //               borderRadius: BorderRadius.circular(16),
//   //               boxShadow: [
//   //                 BoxShadow(
//   //                   color: Colors.black.withValues(alpha: 0.05),
//   //                   blurRadius: 10,
//   //                   offset: const Offset(0, 4),
//   //                 ),
//   //               ],
//   //             ),
//   //             child:
//   //           /*  TextField(
//   //               controller: phoneController,
//   //               keyboardType: TextInputType.phone,
//   //               maxLength: 10,
//   //               style: const TextStyle(fontSize: 16),
//   //               decoration:  InputDecoration(
//   //                 counterText: "",
//   //                 border: InputBorder.none,
//   //                 icon: Icon(Icons.phone_iphone_rounded, color: home1.withAlpha(150),),
//   //                 hintText: "Mobile number",
//   //               ),
//   //             ),*/
//   //             TextField(
//   //               controller: phoneController,
//   //               decoration: InputDecoration(
//   //                 hintText: "Mobile number",
//   //                 border: OutlineInputBorder(
//   //                   borderRadius: BorderRadius.circular(12),
//   //                 ),
//   //
//   //                 prefixIcon: Row(
//   //                   mainAxisSize: MainAxisSize.min,
//   //                   children: [
//   //                     const SizedBox(width: 10),
//   //
//   //                     /// Icon
//   //                     const Icon(Icons.phone_iphone),
//   //
//   //                     /// Divider (this is the line you want)
//   //                     Container(
//   //                       height: 25,
//   //                       width: 1,
//   //                       color: Colors.grey,
//   //                       margin: const EdgeInsets.symmetric(horizontal: 10),
//   //                     ),
//   //                   ],
//   //                 ),
//   //               ),
//   //             )
//   //           ),
//   //
//   //           const SizedBox(height: 30),
//   //
//   //           /// SMS Button
//   //           SizedBox(
//   //             width: double.infinity,
//   //             height: 55,
//   //             child: ElevatedButton(
//   //               onPressed: () {
//   //                 Share.share("Here is your payment link: ${widget.paymentLink}");
//   //               },
//   //               style: ElevatedButton.styleFrom(
//   //                 backgroundColor: home1,
//   //                 foregroundColor: Colors.white,
//   //                 elevation: 2,
//   //                 shape: RoundedRectangleBorder(
//   //                   borderRadius: BorderRadius.circular(18),
//   //                 ),
//   //               ),
//   //               child: const Text(
//   //                 "Send via SMS",
//   //                 style: TextStyle(
//   //                   fontSize: 16,
//   //                   fontWeight: FontWeight.w600,
//   //                 ),
//   //               ),
//   //             ),
//   //           ),
//   //
//   //           const SizedBox(height: 20),
//   //
//   //           /// OR Divider
//   //           Row(
//   //             children: [
//   //               Expanded(child: Divider(color: Colors.grey.shade300)),
//   //               const Padding(
//   //                 padding: EdgeInsets.symmetric(horizontal: 10),
//   //                 child: Text(
//   //                   "OR",
//   //                   style: TextStyle(
//   //                     color: Colors.grey,
//   //                     fontWeight: FontWeight.w600,
//   //                   ),
//   //                 ),
//   //               ),
//   //               Expanded(child: Divider(color: Colors.grey.shade300)),
//   //             ],
//   //           ),
//   //
//   //           const SizedBox(height: 20),
//   //
//   //           /// WhatsApp Button
//   //           SizedBox(
//   //             width: double.infinity,
//   //             height: 55,
//   //             child: ElevatedButton.icon(
//   //               onPressed: () {
//   //                 Share.share("Here is your payment link: ${widget.paymentLink}");
//   //               },
//   //               icon: const Icon(Icons.message),
//   //               label: const Text(
//   //                 "Send via WhatsApp",
//   //                 style: TextStyle(
//   //
//   //                   fontSize: 16,
//   //                   fontWeight: FontWeight.w600,
//   //                 ),
//   //               ),
//   //               style: ElevatedButton.styleFrom(
//   //                 backgroundColor: const Color(0xff25D366),
//   //                 foregroundColor: Colors.white,
//   //                 elevation: 2,
//   //                 shape: RoundedRectangleBorder(
//   //                   borderRadius: BorderRadius.circular(18),
//   //                 ),
//   //               ),
//   //             ),
//   //           ),
//   //
//   //           const Spacer(),
//   //
//   //           /// Footer Hint
//   //           const Text(
//   //             "Make sure the number is active on WhatsApp for instant delivery",
//   //             textAlign: TextAlign.center,
//   //             style: TextStyle(
//   //               color: Colors.grey,
//   //               fontSize: 12,
//   //             ),
//   //           ),
//   //
//   //           const SizedBox(height: 10),
//   //         ],
//   //       ),
//   //     ),
//   //   );
//   // }
// }
