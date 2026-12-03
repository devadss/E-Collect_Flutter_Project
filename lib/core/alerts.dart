import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../presentation/merchant/pages/payment_link_page.dart';
import 'colors.dart' hide home1;

void showToast({required String message, required Color color}) {
  Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: color,
      textColor: Colors.white,
      fontSize: 16.0);
}

Future<dynamic> showAlertDialog(
    String message,
    BuildContext context,
    ) {
  return showDialog(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 38),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Alert icon
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: home1.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.info_outline_rounded,
                  size: 19,
                  color: home1,
                ),
              ),

              const SizedBox(height: 9),

              // Title
              const Text(
                "Please note",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                ),
              ),

              const SizedBox(height: 5),

              // Message
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: textSecondary,
                  height: 1.35,
                ),
              ),

              const SizedBox(height: 12),

              // OK button
              SizedBox(
                width: double.infinity,
                height: 34,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: home1,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  child: const Text(
                    "OK",
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}


// Future<dynamic> showAlertDialog(
//     String message,
//     BuildContext context,
//     )
// {
//   return showDialog(
//     context: context,
//     barrierColor: Colors.black.withValues(alpha: 0.45),
//     builder: (dialogContext) {
//       return Dialog(
//         backgroundColor: Colors.white,
//         insetPadding: const EdgeInsets.symmetric(horizontal: 28),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(17),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               // Alert icon
//               Container(
//                 width: 42,
//                 height: 42,
//                 decoration: BoxDecoration(
//                   color: home1.withValues(alpha: 0.07),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 alignment: Alignment.center,
//                 child: Icon(
//                   Icons.info_outline_rounded,
//                   size: 21,
//                   color: home1,
//                 ),
//               ),
//
//               const SizedBox(height: 11),
//
//               const Text(
//                 "Please note",
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontSize: 15,
//                   fontWeight: FontWeight.w800,
//                   color: textPrimary,
//                 ),
//               ),
//
//               const SizedBox(height: 6),
//
//               Text(
//                 message,
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(
//                   fontSize: 10.5,
//                   fontWeight: FontWeight.w500,
//                   color: textSecondary,
//                   height: 1.4,
//                 ),
//               ),
//
//               const SizedBox(height: 15),
//
//               SizedBox(
//                 width: double.infinity,
//                 height: 40,
//                 child: ElevatedButton(
//                   onPressed: () {
//                     Navigator.of(dialogContext).pop();
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: home1,
//                     foregroundColor: Colors.white,
//                     elevation: 0,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                   ),
//                   child: const Text(
//                     "OK",
//                     style: TextStyle(
//                       fontSize: 10.5,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     },
//   );
// }


Future<void> showAlert(
    String title, String message, BuildContext context)
async {
  return showDialog<void>(
    context: context,
    barrierDismissible: false, // user must tap button!
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: ListBody(
            children: <Widget>[
              Text(message),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('OK'),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      );
    },
  );
}
