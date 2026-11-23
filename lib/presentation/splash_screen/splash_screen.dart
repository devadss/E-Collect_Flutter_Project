import 'dart:async';
import 'package:e_Collect/data/e_collect_bloc/authentication_bloc/authentication_bloc.dart';
import 'package:e_Collect/data/e_collect_bloc/shared_data_bloc/shared_data_bloc.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/colors.dart';
import 'package:flutter/material.dart';
import '../../core/utils.dart';
import '../../data/storage/shared_pref_helper.dart';
import '../auth/authetication_page/google_pin_code_page.dart';
import '../auth/login/mobile_number_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool loggedInUser = false;
  String fcmToken = "";
  String ecollectTokenValue = "";
  String ecollectRefreshToken = "";
  String eCollectMobNumber = "";
  bool _animationsCompleted = false;


  @override
  void initState() {
    getSharedData();
 context.read<SharedDataBloc>().add(EventSharedData());
    super.initState();
  }

  void showInSnackBar(String value, String color) {
    var snackBar = SnackBar(
      content: Text(
        value,
        style: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.w700, fontSize: 17),
      ),
      backgroundColor: color == "RED" ? Colors.red : Colors.green,
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  void _navigateAfterAnimations(Widget page) {
    if (_animationsCompleted) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (context) => page));
        }
      });
    }
  }

  Future<void> getDeviceToken() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    await messaging.requestPermission();

    var fcmToken = await messaging.getToken();
  //  print("FCM Token: $fcmToken");
  }

  Future<void> getSharedData() async {
    final results = await Future.wait([
      SharedPref.shared.getECollectLoginStatus(),
      SharedPref.shared.getFcmToken(),
      SharedPref.shared.getECollectUserToken(),
      SharedPref.shared.getECollectRefreshToken(),
      SharedPref.shared.getECollectUserNumber(),
    ]);

    final lgStatus = results[0] as bool;
    fcmToken = results[1] as String;
    ecollectTokenValue = results[2] as String;
    ecollectRefreshToken = results[3] as String;
    eCollectMobNumber = results[4] as String;

    if (fcmToken.isEmpty) {
      getDeviceToken();
    }
    if (!mounted) return;

    setState(() {
      loggedInUser = lgStatus;
    });

    if (loggedInUser) {
      validateECollectToken();
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const MobileNumberVerificationPage(),
        ),
      );
    }
    checkForUpdate();
  }

  void validateECollectToken() {
    context.read<AuthenticationBloc>().add(TokenVerificationEvent(ecollectTokenValue, eCollectMobNumber));
  }

  void _onAnimationsComplete() {
    if (!_animationsCompleted) {
      setState(() {
        _animationsCompleted = true;
      });

      // Trigger navigation based on login status
      if (loggedInUser) {
        if (fcmToken.isNotEmpty) {
          if (printStatementStatus) {
            //  print("Gpin page from _onAnimationsComplete");
          }

          _navigateAfterAnimations(const GooglePinCodePage());
        }
      } else {
        _navigateAfterAnimations(const MobileNumberVerificationPage());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // =========================================================
          // CLEAN FINTECH BACKGROUND
          // =========================================================
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white,
                  Color(0xFFFBFDFC),
                  Color(0xFFF8FBFA),
                ],
              ),
            ),
          ),

          // =========================================================
          // SUBTLE TOP FINTECH GLOW
          // =========================================================
          Positioned(
            top: -180,
            right: -140,
            child: Container(
              width: 420,
              height: 420,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: home1.withValues(alpha: 0.035),
              ),
            ),
          ),

          // =========================================================
          // SUBTLE BOTTOM GLOW
          // =========================================================
          Positioned(
            bottom: -200,
            left: -160,
            child: Container(
              width: 430,
              height: 430,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blue.withValues(alpha: 0.025),
              ),
            ),
          ),

          // =========================================================
          // DECORATIVE FINTECH DOTS
          // =========================================================
          Positioned(
            top: 105,
            left: 35,
            child: _FloatingParticle(
              color: home1.withValues(alpha: 0.14),
              size: 8,
              delay: 0,
            ),
          ),

          Positioned(
            top: 150,
            left: 58,
            child: _FloatingParticle(
              color: home1.withValues(alpha: 0.07),
              size: 5,
              delay: 0.5,
            ),
          ),

          Positioned(
            top: 135,
            right: 42,
            child: _FloatingParticle(
              color: Colors.blue.withValues(alpha: 0.10),
              size: 7,
              delay: 1,
            ),
          ),

          Positioned(
            bottom: 190,
            right: 45,
            child: _FloatingParticle(
              color: home1.withValues(alpha: 0.08),
              size: 9,
              delay: 1.5,
            ),
          ),

          // =========================================================
          // MAIN CONTENT
          // =========================================================
          SafeArea(
            child: BlocListener<AuthenticationBloc, AuthenticationState>(
              listener: (BuildContext context, AuthenticationState state) {
                if (state is TokenVerificationSuccessState) {
                //  print("TOKEN SUCCESS");

                  var data = state.tokenVerificationSuccessModel
                      .tokenValidationSuccessResponse;

                  data.isValid == true
                      ? Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                      const GooglePinCodePage(),
                    ),
                  )
                  //  :
                  // data.message.contains("Token is invalid or expired") ?
                  // context.read<AuthenticationBloc>().add(
                  //   TokenRegenerationEvent(
                  //     ecollectTokenValue,
                  //     ecollectRefreshToken,
                  //     eCollectMobNumber,
                  //   ),
                  // )
                      :
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                      const MobileNumberVerificationPage(),
                    ),
                  );
                }

                if (state is TokenRegenerationSuccessState) {
                  SharedPref.shared.setECollectToken(
                    state
                        .tokenRegenerationSuccessModel
                        .eCollectTokenGenSuccess
                        .token,
                  );

                  SharedPref.shared.setECollectRefreshToken(
                    state
                        .tokenRegenerationSuccessModel
                        .eCollectTokenGenSuccess
                        .refreshToken,
                  );
                }
                else if (state is TokenVerificationFailureState) {
               //   print("TOKEN FAIL");
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                      const MobileNumberVerificationPage(),
                    ),
                  );
                  // context.read<AuthenticationBloc>().add(
                  //   TokenRegenerationEvent(
                  //     ecollectTokenValue,
                  //     ecollectRefreshToken,
                  //     eCollectMobNumber,
                  //   ),
                  // );
                }
              },

              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // =================================================
                      // LOGO
                      // =================================================
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(
                          begin: 0.82,
                          end: 1.0,
                        ),
                        duration: const Duration(milliseconds: 1000),
                        curve: Curves.easeOutBack,
                        builder: (context, scale, child) {
                          return TweenAnimationBuilder<double>(
                            tween: Tween<double>(
                              begin: 0.0,
                              end: 1.0,
                            ),
                            duration: const Duration(milliseconds: 850),
                            curve: Curves.easeOut,
                            builder: (context, opacity, child) {
                              return Opacity(
                                opacity: opacity,
                                child: Transform.scale(
                                  scale: scale,
                                  child: child,
                                ),
                              );
                            },
                            child: child,
                          );
                        },
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // -------------------------------------------------------
                            // Soft Glow Behind Logo
                            // -------------------------------------------------------
                            TweenAnimationBuilder<double>(
                              tween: Tween<double>(
                                begin: 0.7,
                                end: 1.0,
                              ),
                              duration: const Duration(milliseconds: 1200),
                              curve: Curves.easeInOut,
                              builder: (context, glowScale, child) {
                                return Transform.scale(
                                  scale: glowScale,
                                  child: Container(
                                    width: 190,
                                    height: 190,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          home1.withValues(alpha: 0.09),
                                          home1.withValues(alpha: 0.035),
                                          Colors.transparent,
                                        ],
                                        stops: const [
                                          0.0,
                                          0.5,
                                          1.0,
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),

                            // -------------------------------------------------------
                            // Transparent Logo
                            // -------------------------------------------------------
                            Image.asset(
                              "assets/images/ecollect_trans_bg.png",
                              width: 215,
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 52),

                      // =================================================
                      // APP TAGLINE
                      // =================================================
                      SizedBox(
                        width: double.infinity,
                        child: Center(
                          child: _TypingText(
                            text: "SMART PAYMENT SOLUTION",
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.9,
                              color: Color(0xFF263238),
                            ),
                            onComplete: _onAnimationsComplete,
                          ),
                        ),
                      ),

                      const SizedBox(height: 13),

                      // =================================================
                      // SUBTITLE
                      // =================================================
                      Text(
                        "Simple. Secure. Seamless.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.5,
                          color: Colors.grey.shade500,
                        ),
                      ),

                      const SizedBox(height: 25),

                      // =================================================
                      // SECURITY INDICATOR
                      // =================================================
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: home1.withValues(alpha: 0.055),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: home1.withValues(alpha: 0.10),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: home1,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "SECURE PAYMENT PLATFORM",
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 38),

                      // =================================================
                      // LOADING
                      // =================================================
                      SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            home1,
                          ),
                        ),
                      ),

                      const SizedBox(height: 13),

                      Text(
                        "Initializing securely",
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.35,
                          color: Colors.grey.shade400,
                        ),
                      ),

                      const SizedBox(height: 22),

                      // =================================================
                      // VERSION
                      // =================================================
                      Text(
                        "Version 1.1.1",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // =========================================================
          // BOTTOM BRANDING
          // =========================================================
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 1,
                  color: home1.withValues(alpha: 0.25),
                ),
                const SizedBox(height: 9),
                Text(
                  "POWERED BY e-COLLECT",
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.3,
                    color: Colors.grey.shade400,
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

// Custom Clippers (kept from original code)
class TopWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height * 0.75);
    path.quadraticBezierTo(
        size.width * 0.25, size.height, size.width * 0.5, size.height * 0.75);
    path.quadraticBezierTo(
        size.width * 0.75, size.height * 0.5, size.width, size.height * 0.75);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class BottomWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, size.height * 0.25);
    path.quadraticBezierTo(
        size.width * 0.25, 0, size.width * 0.5, size.height * 0.25);
    path.quadraticBezierTo(
        size.width * 0.75, size.height * 0.5, size.width, size.height * 0.25);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

// Custom Animated Widgets
class _FloatingParticle extends StatefulWidget {
  final Color color;
  final double size;
  final double delay;

  const _FloatingParticle({
    required this.color,
    required this.size,
    required this.delay,
  });

  @override
  __FloatingParticleState createState() => __FloatingParticleState();
}

class __FloatingParticleState extends State<_FloatingParticle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: -10, end: 10).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _controller.reverse();
        } else if (status == AnimationStatus.dismissed) {
          _controller.forward();
        }
      });

    Future.delayed(
      Duration(milliseconds: (widget.delay * 500).round()),
      () {
        if (mounted) _controller.forward();
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _animation.value),
          child: Opacity(
            opacity: 0.6,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: widget.color,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TypingText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final VoidCallback onComplete;

  const _TypingText({
    required this.text,
    required this.style,
    required this.onComplete,
  });

  @override
  __TypingTextState createState() => __TypingTextState();
}

class __TypingTextState extends State<_TypingText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<int> _animation;
  String _displayText = "";

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: Duration(
        milliseconds: widget.text.length * 100,
      ),
      vsync: this,
    );

    _animation = IntTween(
      begin: 0,
      end: widget.text.length,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.linear,
      ),
    );

    _animation.addListener(() {
      if (mounted) {
        setState(() {
          _displayText =
              widget.text.substring(0, _animation.value);
        });
      }
    });

    _animation.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onComplete();
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Text(
        _displayText,
        textAlign: TextAlign.center,
        style: widget.style,
      ),
    );
  }
}

class _FadeInText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final VoidCallback onComplete;

  const _FadeInText({
    required this.text,
    required this.style,
    required this.onComplete,
  });

  @override
  __FadeInTextState createState() => __FadeInTextState();
}

class __FadeInTextState extends State<_FadeInText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onComplete();
        }
      });

    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: Text(
        widget.text,
        style: widget.style,
      ),
    );
  }
}


// @override
// Widget build(BuildContext context) {
//   return Scaffold(
//     backgroundColor: Colors.white,
//     body: Stack(
//       children: [
//         // ---------------------------------------------------------
//         // Premium White Fintech Background
//         // ---------------------------------------------------------
//         Container(
//           width: double.infinity,
//           height: double.infinity,
//           decoration: const BoxDecoration(
//             color: Colors.white,
//             gradient: LinearGradient(
//               begin: Alignment.topCenter,
//               end: Alignment.bottomCenter,
//               colors: [
//                 Colors.white,
//                 Color(0xFFF9FCFB),
//                 Colors.white,
//               ],
//             ),
//           ),
//         ),
//
//         // ---------------------------------------------------------
//         // Soft Fintech Background Accent - Top Right
//         // ---------------------------------------------------------
//         Positioned(
//           top: -120,
//           right: -100,
//           child: Container(
//             width: 300,
//             height: 300,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               color: home1.withValues(alpha: 0.055),
//             ),
//           ),
//         ),
//
//         // ---------------------------------------------------------
//         // Soft Fintech Background Accent - Bottom Left
//         // ---------------------------------------------------------
//         Positioned(
//           bottom: -150,
//           left: -120,
//           child: Container(
//             width: 340,
//             height: 340,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               color: Colors.blue.withValues(alpha: 0.035),
//             ),
//           ),
//         ),
//
//         // ---------------------------------------------------------
//         // Small Floating Fintech Elements
//         // ---------------------------------------------------------
//         Positioned(
//           top: 100,
//           left: 28,
//           child: _FloatingParticle(
//             color: home1.withValues(alpha: 0.12),
//             size: 12,
//             delay: 0,
//           ),
//         ),
//
//         Positioned(
//           top: 180,
//           right: 35,
//           child: _FloatingParticle(
//             color: Colors.blue.withValues(alpha: 0.10),
//             size: 18,
//             delay: 0.5,
//           ),
//         ),
//
//         Positioned(
//           bottom: 180,
//           left: 45,
//           child: _FloatingParticle(
//             color: orange.withValues(alpha: 0.10),
//             size: 10,
//             delay: 1,
//           ),
//         ),
//
//         Positioned(
//           bottom: 120,
//           right: 50,
//           child: _FloatingParticle(
//             color: home1.withValues(alpha: 0.08),
//             size: 14,
//             delay: 1.5,
//           ),
//         ),
//
//         // ---------------------------------------------------------
//         // Main Content
//         // ---------------------------------------------------------
//         SafeArea(
//           child: BlocListener<AuthenticationBloc, AuthenticationState>(
//             listener: (BuildContext context, AuthenticationState state) {
//               // if (state is TokenVerificationSuccessState) {
//               //   var data = state.tokenVerificationSuccessModel
//               //       .tokenValidationSuccessResponse;
//               //
//               //   data.isValid == true
//               //       ?
//               //   Navigator.pushReplacement(
//               //     context,
//               //     MaterialPageRoute(
//               //       builder: (context) =>
//               //       const GooglePinCodePage(),
//               //     ),
//               //   )
//               //       : Navigator.pushReplacement(
//               //     context,
//               //     MaterialPageRoute(
//               //       builder: (context) =>
//               //       const MobileNumberVerificationPage(),
//               //     ),
//               //   );
//               // }
//
//               if (state is TokenRegenerationSuccessState) {
//                 SharedPref.shared.setECollectToken(
//                   state
//                       .tokenRegenerationSuccessModel
//                       .eCollectTokenGenSuccess
//                       .token,
//                 );
//
//                 SharedPref.shared.setECollectRefreshToken(
//                   state
//                       .tokenRegenerationSuccessModel
//                       .eCollectTokenGenSuccess
//                       .refreshToken,
//                 );
//               } else if (state is TokenVerificationFailureState) {
//                 context.read<AuthenticationBloc>().add(
//                   TokenRegenerationEvent(
//                     ecollectTokenValue,
//                     ecollectRefreshToken,
//                     eCollectMobNumber,
//                   ),
//                 );
//               }
//             },
//
//             // -------------------------------------------------------
//             // Center Content
//             // -------------------------------------------------------
//             child: Center(
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 30),
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     // -------------------------------------------------
//                     // Logo
//                     // -------------------------------------------------
//                     TweenAnimationBuilder<double>(
//                       tween: Tween<double>(
//                         begin: 0.85,
//                         end: 1.0,
//                       ),
//                       duration: const Duration(milliseconds: 900),
//                       curve: Curves.easeOutBack,
//                       builder: (context, scale, child) {
//                         return Transform.scale(
//                           scale: scale,
//                           child: child,
//                         );
//                       },
//                       child: Image.asset(
//                         "assets/images/ecollect_trans_bg.png",
//                         width: 220,
//                         fit: BoxFit.contain,
//                       ),
//                     ),
//
//                     const SizedBox(height: 48),
//
//                     // -------------------------------------------------
//                     // App Tagline
//                     // -------------------------------------------------
//                     _TypingText(
//
//                       text: "SMART PAYMENT SOLUTION",
//                       style: const TextStyle(
//                         fontSize: 22,
//                         fontWeight: FontWeight.w700,
//                         letterSpacing: 1.1,
//                         color: Color(0xFF263238),
//                       ),
//                       onComplete: _onAnimationsComplete,
//                     ),
//
//                     const SizedBox(height: 12),
//
//                     // -------------------------------------------------
//                     // Small Description
//                     // -------------------------------------------------
//                     Text(
//                       "Simple. Secure. Smart.",
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.w500,
//                         letterSpacing: 0.4,
//                         color: Colors.grey.shade500,
//                       ),
//                     ),
//
//                     const SizedBox(height: 18),
//
//                     // -------------------------------------------------
//                     // Version
//                     // -------------------------------------------------
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 12,
//                         vertical: 6,
//                       ),
//                       decoration: BoxDecoration(
//                         color: home1.withValues(alpha: 0.07),
//                         borderRadius: BorderRadius.circular(20),
//                         border: Border.all(
//                           color: home1.withValues(alpha: 0.10),
//                         ),
//                       ),
//                       child: Text(
//                         "Version 1.0.9",
//                         style: TextStyle(
//                           color: Colors.grey.shade600,
//                           fontSize: 11,
//                           fontWeight: FontWeight.w600,
//                           letterSpacing: 0.5,
//                         ),
//                       ),
//                     ),
//
//                     const SizedBox(height: 42),
//
//                     // -------------------------------------------------
//                     // Loading Indicator
//                     // -------------------------------------------------
//                     SizedBox(
//                       width: 34,
//                       height: 34,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2.5,
//                         valueColor: AlwaysStoppedAnimation<Color>(
//                           home1,
//                         ),
//                       ),
//                     ),
//
//                     const SizedBox(height: 14),
//
//                     Text(
//                       "Initializing securely...",
//                       style: TextStyle(
//                         fontSize: 11,
//                         fontWeight: FontWeight.w500,
//                         color: Colors.grey.shade400,
//                         letterSpacing: 0.3,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//
//         // ---------------------------------------------------------
//         // Bottom Branding
//         // ---------------------------------------------------------
//         Positioned(
//           bottom: 25,
//           left: 0,
//           right: 0,
//           child: Column(
//             children: [
//               Text(
//                 "POWERED BY",
//                 style: TextStyle(
//                   fontSize: 8,
//                   fontWeight: FontWeight.w600,
//                   letterSpacing: 1.5,
//                   color: Colors.grey.shade400,
//                 ),
//               ),
//               const SizedBox(height: 5),
//               Text(
//                 "e-Collect",
//                 style: TextStyle(
//                   fontSize: 12,
//                   fontWeight: FontWeight.w700,
//                   color: Colors.grey.shade500,
//                   letterSpacing: 0.5,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     ),
//   );
// }

