
import 'package:e_Collect/core/constants.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/colors.dart';


class ContactUsPage extends StatefulWidget {
  const ContactUsPage({super.key});

  @override
  State<ContactUsPage> createState() => _ContactUsPageState();
}

class _ContactUsPageState extends State<ContactUsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8FC),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: home1,
            size: 19,
          ),
        ),
        title: Text(
          "Support",
          style: GoogleFonts.poppins(
            color: home1,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------------------------------------------------------
              // HERO / SUPPORT HEADER
              // ---------------------------------------------------------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      home1,
                      Color(0xFF243B70),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: home1.withValues(alpha: 0.18),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.10),
                            ),
                          ),
                          child: const Icon(
                            Icons.support_agent_rounded,
                            color: Colors.white,
                            size: 25,
                          ),
                        ),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF35D07F)
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF35D07F),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "Support online",
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    Text(
                      "How can we help?",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      "We're here to help with your payments, "
                          "transactions and account.",
                      style: GoogleFonts.poppins(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 11.5,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ---------------------------------------------------------
              // SECTION TITLE
              // ---------------------------------------------------------
              Text(
                "Contact support",
                style: GoogleFonts.poppins(
                  color: home1,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                "Choose an option to get in touch with us.",
                style: GoogleFonts.poppins(
                  color: Colors.grey[600],
                  fontSize: 11.5,
                ),
              ),

              const SizedBox(height: 16),

              // ---------------------------------------------------------
              // PHONE CARD
              // ---------------------------------------------------------
              _buildContactTile(
                icon: Icons.phone_rounded,
                title: "Call support",
                value: "7597 182 222",
                subtitle: "Mon – Fri  •  9:00 AM – 6:00 PM",
                iconColor: const Color(0xFF2563EB),
                buttonText: "Call",
                onTap: _handlePhoneTap,
              ),

              const SizedBox(height: 12),

              // ---------------------------------------------------------
              // EMAIL CARD
              // ---------------------------------------------------------
              _buildContactTile(
                icon: Icons.mail_rounded,
                title: "Email support",
                value: "support@adsslimited.com",
                subtitle: "Typically replies within 24 hours",
                iconColor: const Color(0xFFEA307B),
                buttonText: "Email",
                onTap: _handleEmailTap,
              ),

              const SizedBox(height: 24),

              // ---------------------------------------------------------
              // QUICK HELP
              // ---------------------------------------------------------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFE8EBF2),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.025),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F4FA),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.flash_on_rounded,
                            color: home1,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            "For faster assistance",
                            style: GoogleFonts.poppins(
                              color: home1,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    _buildInfoRow(
                      Icons.phone_android_rounded,
                      "Keep your registered mobile number ready",
                    ),

                    const SizedBox(height: 10),

                    _buildInfoRow(
                      Icons.receipt_long_rounded,
                      "Keep your transaction or reference ID handy",
                    ),

                    const SizedBox(height: 10),

                    _buildInfoRow(
                      Icons.account_balance_wallet_outlined,
                      "Mention the payment or account issue clearly",
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // ---------------------------------------------------------
              // SECURITY NOTICE
              // ---------------------------------------------------------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF8F4),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFFD7EEE3),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDDF3E8),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.verified_user_outlined,
                        color: Color(0xFF17864B),
                        size: 18,
                      ),
                    ),

                    const SizedBox(width: 11),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Your security matters",
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF176B42),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            "Never share your OTP, PIN, password or "
                                "card details with anyone.",
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF52806A),
                              fontSize: 10.5,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ---------------------------------------------------------
              // LEGAL LINKS
              // ---------------------------------------------------------
              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        final uri = Uri.parse(terms);

                        if (await canLaunchUrl(uri)) {
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      },
                      child: Text(
                        "Terms & Conditions",
                        style: GoogleFonts.poppins(
                          color: home1,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        "•",
                        style: GoogleFonts.poppins(
                          color: Colors.grey[400],
                          fontSize: 10,
                        ),
                      ),
                    ),

                    GestureDetector(
                      onTap: () async {
                        final uri = Uri.parse(privacy);

                        if (await canLaunchUrl(uri)) {
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      },
                      child: Text(
                        "Privacy Policy",
                        style: GoogleFonts.poppins(
                          color: home1,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              Center(
                child: Text(
                  "Secure support for your e-Collect account",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Colors.grey[500],
                    fontSize: 9.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------
  // CONTACT TILE
  // -------------------------------------------------------------------

  Widget _buildContactTile({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    required Color iconColor,
    required String buttonText,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFE7EAF1),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 21,
                ),
              ),

              const SizedBox(width: 13),

              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        color: Colors.grey[600],
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: home1,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: Colors.grey[500],
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Action button
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: home1,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      buttonText,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 13,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------
  // INFORMATION ROW
  // -------------------------------------------------------------------

  Widget _buildInfoRow(
      IconData icon,
      String text,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: home1.withValues(alpha: 0.65),
          size: 17,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              color: Colors.grey[600],
              fontSize: 10.5,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------
  // PHONE
  // -------------------------------------------------------------------

  Future<void> _handlePhoneTap() async {
    const phoneNumber = 'tel:7597182222';
    final uri = Uri.parse(phoneNumber);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      _showErrorSnackBar("Could not launch phone app");
    }
  }

  // -------------------------------------------------------------------
  // EMAIL
  // -------------------------------------------------------------------

  Future<void> _handleEmailTap() async {
    const email = 'mailto:support@adsslimited.com';
    final uri = Uri.parse(email);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      _showErrorSnackBar("Could not launch email app");
    }
  }

  // -------------------------------------------------------------------
  // ERROR
  // -------------------------------------------------------------------

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(
            fontSize: 12,
          ),
        ),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}


// class ContactUsPage extends StatefulWidget {
//   const ContactUsPage({super.key});
//
//   @override
//   State<ContactUsPage> createState() => _ContactUsPageState();
// }
//
// class _ContactUsPageState extends State<ContactUsPage> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8F9FC),
//       appBar: AppBar(
//         backgroundColor: const Color(0xFFF8F9FC),
//         elevation: 0,
//         scrolledUnderElevation: 0,
//         leading: IconButton(
//           onPressed: () => Navigator.pop(context),
//           icon: const Icon(
//             Icons.arrow_back_ios_new_rounded,
//             color: home1,
//             size: 20,
//           ),
//         ),
//         title: Text(
//           "Contact Us",
//           style: GoogleFonts.poppins(
//             color: home1,
//             fontSize: 18,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         centerTitle: false,
//       ),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Header
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   color: home1,
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Row(
//                   children: [
//                     Container(
//                       width: 48,
//                       height: 48,
//                       decoration: BoxDecoration(
//                         color: Colors.white.withValues(alpha: 0.12),
//                         borderRadius: BorderRadius.circular(14),
//                       ),
//                       child: const Icon(
//                         Icons.support_agent_rounded,
//                         color: Colors.white,
//                         size: 26,
//                       ),
//                     ),
//                     const SizedBox(width: 14),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             "We're here to help",
//                             style: GoogleFonts.poppins(
//                               color: Colors.white,
//                               fontSize: 17,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                           const SizedBox(height: 3),
//                           Text(
//                             "Our support team is ready to assist you.",
//                             style: GoogleFonts.poppins(
//                               color: Colors.white.withValues(alpha: 0.72),
//                               fontSize: 11,
//                               height: 1.4,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 28),
//
//               Text(
//                 "Get in touch",
//                 style: GoogleFonts.poppins(
//                   color: home1,
//                   fontSize: 17,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//
//               const SizedBox(height: 6),
//
//               Text(
//                 "Choose how you'd like to reach our support team.",
//                 style: GoogleFonts.poppins(
//                   color: Colors.grey[600],
//                   fontSize: 12,
//                 ),
//               ),
//
//               const SizedBox(height: 16),
//
//               // Phone
//               _buildContactTile(
//                 icon: Icons.phone_outlined,
//                 title: "Call us",
//                 value: "7597182222",
//                 subtitle: "Mon – Fri • 9:00 AM – 6:00 PM",
//                 iconColor: const Color(0xFF2563EB),
//                 onTap: _handlePhoneTap,
//               ),
//
//               const SizedBox(height: 12),
//
//               // Email
//               _buildContactTile(
//                 icon: Icons.mail_outline_rounded,
//                 title: "Email us",
//                 value: "support@adsslimited.com",
//                 subtitle: "We usually reply within 24 hours",
//                 iconColor: const Color(0xFFEA307B),
//                 onTap: _handleEmailTap,
//               ),
//
//               const SizedBox(height: 28),
//
//               // Support information
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(18),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(18),
//                   border: Border.all(
//                     color: const Color(0xFFE8EAF0),
//                   ),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Container(
//                           width: 36,
//                           height: 36,
//                           decoration: BoxDecoration(
//                             color: const Color(0xFFF3F4F8),
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           child: const Icon(
//                             Icons.info_outline_rounded,
//                             color: home1,
//                             size: 20,
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Text(
//                           "Before contacting us",
//                           style: GoogleFonts.poppins(
//                             color: home1,
//                             fontSize: 14,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 14),
//                     Text(
//                       "For faster assistance, please keep your registered "
//                           "mobile number and relevant transaction details ready.",
//                       style: GoogleFonts.poppins(
//                         color: Colors.grey[600],
//                         fontSize: 11.5,
//                         height: 1.6,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 32),
//
//               // Legal
//               Center(
//                 child: Wrap(
//                   alignment: WrapAlignment.center,
//                   children: [
//                     GestureDetector(
//                       onTap: () async {
//                         final uri = Uri.parse(terms);
//
//                         if (await canLaunchUrl(uri)) {
//                           await launchUrl(uri);
//                         }
//                       },
//                       child: Text(
//                         "Terms & Conditions",
//                         style: GoogleFonts.poppins(
//                           color: home1,
//                           fontSize: 11.5,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ),
//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 10),
//                       child: Text(
//                         "•",
//                         style: GoogleFonts.poppins(
//                           color: Colors.grey[400],
//                           fontSize: 11,
//                         ),
//                       ),
//                     ),
//                     GestureDetector(
//                       onTap: () async {
//                         final uri = Uri.parse(privacy);
//
//                         if (await canLaunchUrl(uri)) {
//                           await launchUrl(uri);
//                         }
//                       },
//                       child: Text(
//                         "Privacy Policy",
//                         style: GoogleFonts.poppins(
//                           color: home1,
//                           fontSize: 11.5,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 12),
//
//               Center(
//                 child: Text(
//                   "Your security and privacy are important to us.",
//                   textAlign: TextAlign.center,
//                   style: GoogleFonts.poppins(
//                     color: Colors.grey[500],
//                     fontSize: 10.5,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildContactTile({
//     required IconData icon,
//     required String title,
//     required String value,
//     required String subtitle,
//     required Color iconColor,
//     required VoidCallback onTap,
//   }) {
//     return Material(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(18),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(18),
//         onTap: onTap,
//         child: Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(18),
//             border: Border.all(
//               color: const Color(0xFFE8EAF0),
//             ),
//           ),
//           child: Row(
//             children: [
//               // Icon
//               Container(
//                 width: 46,
//                 height: 46,
//                 decoration: BoxDecoration(
//                   color: iconColor.withValues(alpha: 0.08),
//                   borderRadius: BorderRadius.circular(14),
//                 ),
//                 child: Icon(
//                   icon,
//                   color: iconColor,
//                   size: 22,
//                 ),
//               ),
//
//               const SizedBox(width: 14),
//
//               // Content
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       title,
//                       style: GoogleFonts.poppins(
//                         color: home1,
//                         fontSize: 12,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                     const SizedBox(height: 3),
//                     Text(
//                       value,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: GoogleFonts.poppins(
//                         color: home1,
//                         fontSize: 14,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     const SizedBox(height: 3),
//                     Text(
//                       subtitle,
//                       style: GoogleFonts.poppins(
//                         color: Colors.grey[500],
//                         fontSize: 10,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//
//               const SizedBox(width: 8),
//
//               // Arrow
//               Container(
//                 width: 32,
//                 height: 32,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFF5F6F9),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const Icon(
//                   Icons.arrow_forward_ios_rounded,
//                   color: home1,
//                   size: 13,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Future<void> _handlePhoneTap() async {
//     const phoneNumber = 'tel:7597182222';
//     final uri = Uri.parse(phoneNumber);
//
//     if (await canLaunchUrl(uri)) {
//       await launchUrl(uri);
//     } else {
//       _showErrorSnackBar("Could not launch phone app");
//     }
//   }
//
//   Future<void> _handleEmailTap() async {
//     const email = 'mailto:support@adsslimited.com';
//     final uri = Uri.parse(email);
//
//     if (await canLaunchUrl(uri)) {
//       await launchUrl(uri);
//     } else {
//       _showErrorSnackBar("Could not launch email app");
//     }
//   }
//
//   void _showErrorSnackBar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(
//           message,
//           style: GoogleFonts.poppins(),
//         ),
//         backgroundColor: Colors.redAccent,
//         behavior: SnackBarBehavior.floating,
//         margin: const EdgeInsets.all(16),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//       ),
//     );
//   }
// }

