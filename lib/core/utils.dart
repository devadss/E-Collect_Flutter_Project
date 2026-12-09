 import 'dart:async';
import 'dart:io';

import 'package:e_Collect/domain/model/shared/shared_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/e_collect_bloc/shared_data_bloc/shared_data_bloc.dart';
import 'colors.dart';

const bool printStatementStatus = true;

class NavItem{

  final String label;
  final IconData icon;
  final Widget page;
  NavItem({required this.label, required this.icon, required this.page});
}

 String amountToWords(int amount) {
   if (amount == 0) {
     return 'zero';
   }

   const ones = [
     '',
     'one',
     'two',
     'three',
     'four',
     'five',
     'six',
     'seven',
     'eight',
     'nine',
   ];

   const teens = [
     'ten',
     'eleven',
     'twelve',
     'thirteen',
     'fourteen',
     'fifteen',
     'sixteen',
     'seventeen',
     'eighteen',
     'nineteen',
   ];

   const tens = [
     '',
     '',
     'twenty',
     'thirty',
     'forty',
     'fifty',
     'sixty',
     'seventy',
     'eighty',
     'ninety',
   ];

   String convertBelowThousand(int number) {
     String result = '';

     if (number >= 100) {
       result += '${ones[number ~/ 100]} hundred';
       number %= 100;

       if (number > 0) {
         result += ' ';
       }
     }

     if (number >= 20) {
       result += tens[number ~/ 10];
       number %= 10;

       if (number > 0) {
         result += ' ${ones[number]}';
       }
     } else if (number >= 10) {
       result += teens[number - 10];
     } else if (number > 0) {
       result += ones[number];
     }

     return result;
   }

   String result = '';

   if (amount >= 100000) {
     result += '${convertBelowThousand(amount ~/ 100000)} lakh';
     amount %= 100000;

     if (amount > 0) {
       result += ' ';
     }
   }

   if (amount >= 1000) {
     result += '${convertBelowThousand(amount ~/ 1000)} thousand';
     amount %= 1000;

     if (amount > 0) {
       result += ' ';
     }
   }

   if (amount > 0) {
     result += convertBelowThousand(amount);
   }

   return result;
 }

 Future<void> checkForUpdate() async {
   if (!Platform.isAndroid) {
     return;
   }

   try {
     final AppUpdateInfo updateInfo =
     await InAppUpdate.checkForUpdate();

     if (updateInfo.updateAvailability ==
         UpdateAvailability.updateAvailable) {
       await InAppUpdate.performImmediateUpdate();
       // Or:
       // await InAppUpdate.startFlexibleUpdate();
     }
   } catch (e) {
   //  print('Update check failed: $e');
   }
 }
 Column noCustomerListUi() {
   return Column(
     crossAxisAlignment: CrossAxisAlignment.center,
     mainAxisAlignment: MainAxisAlignment.center,
     children: [
       Center(
         child: Container(
           height: 76,
           width: 76,
           decoration: BoxDecoration(
             color: const Color(0xFFFCE8EF),
             shape: BoxShape.circle,
           ),
           child: Icon(
             Icons.people_outline_rounded,
             size: 36,
             color: Color(0xFFE83278),
           ),
         ),
       ),

       const SizedBox(height: 18),

       const Text(
         "Unable to load data",
         style: TextStyle(
           fontSize: 18,
           fontWeight: FontWeight.w700,
           color: Color(0xFF252B3A),
         ),
       ),

       const SizedBox(height: 8),

       const Padding(
         padding: EdgeInsets.symmetric(horizontal: 30),
         child: Text(
"No customer records found. There are currently no customers listed under the selected branch",
           textAlign: TextAlign.center,
           style: TextStyle(
             fontSize: 13,
             height: 1.5,
             color: Color(0xFF87909F),
           ),
         ),
       ),

       const SizedBox(height: 20),

     ],
   );
 }
void showInSnackBar(String value, BuildContext context) {
  var snackBar = SnackBar(
    content: Text(
      value,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 17,
        fontWeight: FontWeight.w700,
      ),
    ),
    backgroundColor: Colors.red,
  );
  ScaffoldMessenger.of(context).showSnackBar(snackBar);
}


 void showProgressDialog(
     BuildContext context, {
       String title = "Please wait...",
       String message = "Processing your request",
     }) {
   showDialog(
     context: context,
     barrierDismissible: false,
     barrierColor: Colors.black.withValues(alpha: 0.45),
     builder: (_) {
       return Dialog(
         backgroundColor: Colors.transparent,
         elevation: 0,
         insetPadding: const EdgeInsets.symmetric(horizontal: 28),
         child: Container(
           decoration: BoxDecoration(
             color: Colors.white,
             borderRadius: BorderRadius.circular(18),
             boxShadow: [
               BoxShadow(
                 color: Colors.black.withValues(alpha: 0.10),
                 blurRadius: 24,
                 offset: const Offset(0, 8),
               ),
             ],
           ),
           child: ClipRRect(
             borderRadius: BorderRadius.circular(18),
             child: Column(
               mainAxisSize: MainAxisSize.min,
               children: [

                 // FINTECH HEADER
                 Container(
                   width: double.infinity,
                   padding: const EdgeInsets.symmetric(
                     horizontal: 18,
                     vertical: 13,
                   ),
                   decoration: BoxDecoration(
                     gradient: LinearGradient(
                       colors: [
                         home1,
                         home1.withValues(alpha: 0.88),
                       ],
                     ),
                   ),
                   child: Row(
                     children: [
                       Container(
                         width: 34,
                         height: 34,
                         padding: const EdgeInsets.all(7),
                         decoration: BoxDecoration(
                           color: Colors.white.withValues(alpha: 0.15),
                           borderRadius: BorderRadius.circular(9),
                         ),
                         child: Image.asset(
                           "assets/images/ecollect_white.png",
                           fit: BoxFit.contain,
                         ),
                       ),

                       const SizedBox(width: 10),

                       const Expanded(
                         child: Column(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             Text(
                               "e-Collect",
                               style: TextStyle(
                                 color: Colors.white,
                                 fontSize: 14,
                                 fontWeight: FontWeight.w700,
                               ),
                             ),
                             SizedBox(height: 1),
                             Text(
                               "Secure Payment Platform",
                               style: TextStyle(
                                 color: Colors.white70,
                                 fontSize: 9,
                               ),
                             ),
                           ],
                         ),
                       ),

                       Icon(
                         Icons.verified_user_outlined,
                         color: Colors.white70,
                         size: 18,
                       ),
                     ],
                   ),
                 ),

                 // CONTENT
                 Padding(
                   padding: const EdgeInsets.fromLTRB(
                     20, 22, 20, 18,
                   ),
                   child: Column(
                     mainAxisSize: MainAxisSize.min,
                     children: [

                       // COMPACT PROCESSING ANIMATION
                       SizedBox(
                         width: 58,
                         height: 58,
                         child: Stack(
                           alignment: Alignment.center,
                           children: [
                             Container(
                               width: 58,
                               height: 58,
                               decoration: BoxDecoration(
                                 shape: BoxShape.circle,
                                 color: home1.withValues(alpha: 0.07),
                               ),
                             ),

                             SizedBox(
                               width: 38,
                               height: 38,
                               child: CircularProgressIndicator(
                                 strokeWidth: 2.7,
                                 color: home1,
                               ),
                             ),

                             Icon(
                               Icons.lock_outline_rounded,
                               size: 15,
                               color: home1,
                             ),
                           ],
                         ),
                       ),

                       const SizedBox(height: 16),

                       // TITLE
                       Text(
                         title,
                         textAlign: TextAlign.center,
                         style: const TextStyle(
                           fontSize: 15,
                           fontWeight: FontWeight.w700,
                           color: Color(0xFF263238),
                         ),
                       ),

                       const SizedBox(height: 5),

                       // MESSAGE
                       Text(
                         message,
                         textAlign: TextAlign.center,
                         style: TextStyle(
                           fontSize: 11.5,
                           height: 1.4,
                           color: Colors.grey.shade600,
                         ),
                       ),

                       const SizedBox(height: 16),

                       // SECURE STATUS
                       Container(
                         padding: const EdgeInsets.symmetric(
                           horizontal: 11,
                           vertical: 7,
                         ),
                         decoration: BoxDecoration(
                           color: home1.withValues(alpha: 0.06),
                           borderRadius: BorderRadius.circular(8),
                         ),
                         child: Row(
                           mainAxisSize: MainAxisSize.min,
                           children: [
                             Container(
                               width: 6,
                               height: 6,
                               decoration: BoxDecoration(
                                 color: home1,
                                 shape: BoxShape.circle,
                               ),
                             ),
                             const SizedBox(width: 7),
                             Text(
                               "SECURELY PROCESSING",
                               style: TextStyle(
                                 fontSize: 9,
                                 fontWeight: FontWeight.w700,
                                 letterSpacing: 0.5,
                                 color: home1,
                               ),
                             ),
                           ],
                         ),
                       ),

                       const SizedBox(height: 13),

                       // SECURITY NOTE
                       Row(
                         mainAxisAlignment: MainAxisAlignment.center,
                         children: [
                           Icon(
                             Icons.shield_outlined,
                             size: 12,
                             color: Colors.grey.shade400,
                           ),
                           const SizedBox(width: 5),
                           Text(
                             "Please don't close the app",
                             style: TextStyle(
                               fontSize: 9.5,
                               color: Colors.grey.shade500,
                             ),
                           ),
                         ],
                       ),
                     ],
                   ),
                 ),
               ],
             ),
           ),
         ),
       );
     },
   );
 }

 // void showProgressDialog(
 //     BuildContext context, {
 //       String title = "Please wait...",
 //       String message = "Processing your request",
 //     })
 // {
 //   showDialog(
 //     context: context,
 //     barrierDismissible: false,
 //     barrierColor: Colors.black.withValues(alpha: 0.45),
 //     builder: (_) {
 //       return Dialog(
 //         backgroundColor: Colors.transparent,
 //         elevation: 0,
 //         insetPadding: const EdgeInsets.symmetric(horizontal: 32),
 //         child: Container(
 //           decoration: BoxDecoration(
 //             color: Colors.white,
 //             borderRadius: BorderRadius.circular(24),
 //             boxShadow: [
 //               BoxShadow(
 //                 color: Colors.black.withValues(alpha: 0.12),
 //                 blurRadius: 35,
 //                 offset: const Offset(0, 15),
 //               ),
 //             ],
 //           ),
 //           child: ClipRRect(
 //             borderRadius: BorderRadius.circular(24),
 //             child: Column(
 //               mainAxisSize: MainAxisSize.min,
 //               children: [
 //                 // =====================================================
 //                 // FINTECH BRAND HEADER
 //                 // =====================================================
 //                 Container(
 //                   width: double.infinity,
 //                   padding: const EdgeInsets.symmetric(
 //                     vertical: 18,
 //                     horizontal: 20,
 //                   ),
 //                   decoration: BoxDecoration(
 //                     gradient: LinearGradient(
 //                       begin: Alignment.topLeft,
 //                       end: Alignment.bottomRight,
 //                       colors: [
 //                         home1,
 //                         home1.withValues(alpha: 0.88),
 //                       ],
 //                     ),
 //                   ),
 //                   child: Row(
 //                     children: [
 //                       Container(
 //                         width: 38,
 //                         height: 38,
 //                         padding: const EdgeInsets.all(8),
 //                         decoration: BoxDecoration(
 //                           color: Colors.white.withValues(alpha: 0.16),
 //                           borderRadius: BorderRadius.circular(11),
 //                           border: Border.all(
 //                             color: Colors.white.withValues(alpha: 0.18),
 //                           ),
 //                         ),
 //                         child: Image.asset(
 //                           "assets/images/ecollect_white.png",
 //                           fit: BoxFit.contain,
 //                         ),
 //                       ),
 //
 //                       const SizedBox(width: 12),
 //
 //                       const Expanded(
 //                         child: Column(
 //                           crossAxisAlignment: CrossAxisAlignment.start,
 //                           children: [
 //                             Text(
 //                               "e-Collect",
 //                               style: TextStyle(
 //                                 color: Colors.white,
 //                                 fontSize: 15,
 //                                 fontWeight: FontWeight.w700,
 //                                 letterSpacing: 0.2,
 //                               ),
 //                             ),
 //                             SizedBox(height: 2),
 //                             Text(
 //                               "Secure Payment Platform",
 //                               style: TextStyle(
 //                                 color: Colors.white70,
 //                                 fontSize: 10,
 //                                 fontWeight: FontWeight.w500,
 //                               ),
 //                             ),
 //                           ],
 //                         ),
 //                       ),
 //                     ],
 //                   ),
 //                 ),
 //
 //                 // =====================================================
 //                 // CONTENT
 //                 // =====================================================
 //                 Padding(
 //                   padding: const EdgeInsets.fromLTRB(
 //                     26,
 //                     28,
 //                     26,
 //                     24,
 //                   ),
 //                   child: Column(
 //                     children: [
 //                       // =================================================
 //                       // PROCESSING ANIMATION
 //                       // =================================================
 //                       Stack(
 //                         alignment: Alignment.center,
 //                         children: [
 //                           Container(
 //                             width: 76,
 //                             height: 76,
 //                             decoration: BoxDecoration(
 //                               shape: BoxShape.circle,
 //                               color: home1.withValues(alpha: 0.06),
 //                             ),
 //                           ),
 //
 //                           Container(
 //                             width: 58,
 //                             height: 58,
 //                             decoration: BoxDecoration(
 //                               shape: BoxShape.circle,
 //                               color: Colors.white,
 //                               border: Border.all(
 //                                 color: home1.withValues(alpha: 0.12),
 //                                 width: 1,
 //                               ),
 //                               boxShadow: [
 //                                 BoxShadow(
 //                                   color: home1.withValues(alpha: 0.08),
 //                                   blurRadius: 12,
 //                                   spreadRadius: 1,
 //                                 ),
 //                               ],
 //                             ),
 //                           ),
 //
 //                           const SizedBox(
 //                             width: 32,
 //                             height: 32,
 //                             child: CircularProgressIndicator(
 //                               strokeWidth: 2.8,
 //                               color: home1,
 //                             ),
 //                           ),
 //
 //                           Icon(
 //                             Icons.lock_outline_rounded,
 //                             size: 14,
 //                             color: home1,
 //                           ),
 //                         ],
 //                       ),
 //
 //                       const SizedBox(height: 24),
 //
 //                       // =================================================
 //                       // TITLE
 //                       // =================================================
 //                       Text(
 //                         title,
 //                         style: const TextStyle(
 //                           fontSize: 17,
 //                           fontWeight: FontWeight.w700,
 //                           color: Color(0xFF263238),
 //                           letterSpacing: 0.1,
 //                         ),
 //                         textAlign: TextAlign.center,
 //                       ),
 //
 //                       const SizedBox(height: 8),
 //
 //                       // =================================================
 //                       // MESSAGE
 //                       // =================================================
 //                       Text(
 //                         message,
 //                         style: TextStyle(
 //                           fontSize: 13,
 //                           height: 1.4,
 //                           fontWeight: FontWeight.w400,
 //                           color: Colors.grey.shade600,
 //                         ),
 //                         textAlign: TextAlign.center,
 //                       ),
 //
 //                       const SizedBox(height: 22),
 //
 //                       // =================================================
 //                       // SECURE PROCESSING INDICATOR
 //                       // =================================================
 //                       Container(
 //                         padding: const EdgeInsets.symmetric(
 //                           horizontal: 12,
 //                           vertical: 8,
 //                         ),
 //                         decoration: BoxDecoration(
 //                           color: home1.withValues(alpha: 0.055),
 //                           borderRadius: BorderRadius.circular(20),
 //                         ),
 //                         child: Row(
 //                           mainAxisSize: MainAxisSize.min,
 //                           children: [
 //                             Container(
 //                               width: 6,
 //                               height: 6,
 //                               decoration: BoxDecoration(
 //                                 shape: BoxShape.circle,
 //                                 color: home1,
 //                               ),
 //                             ),
 //                             const SizedBox(width: 7),
 //                             Text(
 //                               "SECURELY PROCESSING",
 //                               style: TextStyle(
 //                                 fontSize: 9,
 //                                 fontWeight: FontWeight.w700,
 //                                 letterSpacing: 0.9,
 //                                 color: Colors.grey.shade600,
 //                               ),
 //                             ),
 //                           ],
 //                         ),
 //                       ),
 //
 //                       const SizedBox(height: 18),
 //
 //                       // =================================================
 //                       // SECURITY NOTE
 //                       // =================================================
 //                       Row(
 //                         mainAxisAlignment: MainAxisAlignment.center,
 //                         children: [
 //                           Icon(
 //                             Icons.verified_user_outlined,
 //                             size: 13,
 //                             color: Colors.grey.shade400,
 //                           ),
 //                           const SizedBox(width: 5),
 //                           Text(
 //                             "Please don't close the app",
 //                             style: TextStyle(
 //                               fontSize: 10,
 //                               color: Colors.grey.shade400,
 //                               fontWeight: FontWeight.w500,
 //                             ),
 //                           ),
 //                         ],
 //                       ),
 //                     ],
 //                   ),
 //                 ),
 //               ],
 //             ),
 //           ),
 //         ),
 //       );
 //     },
 //   );
 // }


String extractOtp(List<TextEditingController> otpController){
  var otpValue = "";
  var otp = otpController.map((x)=>  x.value.text);
  for(var x in otp){
    otpValue += x;
  }

  if(otpValue.length !=4 && otpValue.isNotEmpty){
    return "Enter 4 digit Otp";
  }else if(otpValue.isEmpty){
    return "Empty fields not allowed";
  }else{
    return otpValue;
  }

}



void showNotification(BuildContext context , String content, Color color, Color txtColor){
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(content, style: TextStyle(color: txtColor, fontWeight: FontWeight.w700),), backgroundColor: color));
}

AppBar ptpBucketAppbar(String appBarName) {
  return AppBar(
    centerTitle: true,
    title:  Text(
      appBarName,

      style: TextStyle(
          color: home1, fontSize: 23, fontWeight: FontWeight.w700),
    ),
    backgroundColor: Colors.white,
  );
}

Future<void> openGoogleMaps(double latitude , double longitude) async {
  final googleMapUri = Uri.parse("https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude&travelmode=driving");
  if(await canLaunchUrl(googleMapUri)){
    launchUrl(googleMapUri,mode: LaunchMode.externalApplication);
  }else{
    throw 'Could not open Google Maps';
  }
}

 class EcollectMerchantModel {
   final String? eCollectMerchantName;
   final String? eCollectUserToken;
   final String? eCollectAgentNumber;
   final String? eCollectAgentEmail;
   final String? eCollectCollectionType;
   final String? eCollectAgentBranchCode;
   final String? eCollectAgentMerchantID;
   final String? eCollectExternalAgentId;
   final String? eCollectAgentId;

   EcollectMerchantModel({
     required this.eCollectMerchantName,
     required this.eCollectUserToken,
     required this.eCollectAgentNumber,
     required this.eCollectAgentEmail,
     required this.eCollectCollectionType,
     required this.eCollectAgentBranchCode,
     required this.eCollectAgentMerchantID,
     required this.eCollectExternalAgentId,
     required this.eCollectAgentId,
   });
 }

 Future<SharedModel> getSharedDataBlocRequest(
     BuildContext context) async {

   final bloc = context.read<SharedDataBloc>();

   if (bloc.state is SharedDataSuccessState) {
     return (bloc.state as SharedDataSuccessState).sharedModel;
   }

   final completer = Completer<SharedModel>();

   final subscription = bloc.stream.listen((state) {
     if (state is SharedDataSuccessState) {
       completer.complete(state.sharedModel);
     }
   });

   bloc.add(EventSharedData());

   try {
     return await completer.future.timeout(
       const Duration(seconds: 15),
     );
   } finally {
     await subscription.cancel();
   }
 }
 // SharedModel getSharedDataBlocRequest(BuildContext context){
 //  late SharedDataSuccessState data;
 //   context.read<SharedDataBloc>().add(EventSharedData());
 //   SharedDataState state = context.read<SharedDataBloc>().state;
 //   if(state is SharedDataSuccessState) data = state;
 //   return data.sharedModel;
 // }


/* void showProgressDialog(
     BuildContext context, {
       String title = "Please wait...",
       String message = "Processing your request",
     })
 {
   showDialog(
     context: context,
     barrierDismissible: false,
     barrierColor: Colors.black54,
     builder: (_) {
       return Dialog(
         backgroundColor: Colors.white,
         elevation: 8,
         shape: RoundedRectangleBorder(
           borderRadius: BorderRadius.circular(20),
         ),
         child: Padding(
           padding: const EdgeInsets.symmetric(
             horizontal: 24,
             vertical: 28,
           ),
           child: Column(
             mainAxisSize: MainAxisSize.min,
             children: [
               Image.asset(
                 "assets/images/ecollect_white.png",
                 height: 55,
                 fit: BoxFit.contain,
               ),

               const SizedBox(height: 24),

               const SizedBox(
                 width: 32,
                 height: 32,
                 child: CircularProgressIndicator(
                   strokeWidth: 3,
                   color: home1,
                 ),
               ),

               const SizedBox(height: 18),

               Text(
                 title,
                 style: const TextStyle(
                   fontSize: 16,
                   fontWeight: FontWeight.w600,
                   color: Colors.black87,
                 ),
                 textAlign: TextAlign.center,
               ),

               const SizedBox(height: 6),

               Text(
                 message,
                 style: TextStyle(
                   fontSize: 13,
                   color: Colors.grey.shade600,
                 ),
                 textAlign: TextAlign.center,
               ),
             ],
           ),
         ),
       );
     },
   );
 }

 void printLog(msg) => print(msg);*/
 /*class HomeVariablesModel{
  int todaysCount;
  String? userName;
  String? entityId;
  String? token;
  String? cashCollectionType;
  String? userType;
  String? corpCode;
  String? agentOriginId;
  String? mobNum;
  String? subAgentID;
  String? customerRdUrl;
  bool forceLogout;
  int selectedTabIndex;
  bool isFilterApplied;
  String currentFilterPeriod; // Track current filter period
  String currentFromDate; // Track current from date
  String currentToDate; // Track current to date
  int currentBannerIndex;
  HomeVariablesModel({
    required this.todaysCount,
    required this.userName,
    required this.entityId,
    required this.token,
    required this.cashCollectionType,
    required this.userType,
    required this.corpCode,
    required this.agentOriginId,
    required this.mobNum,
    required this.subAgentID,
    required this.customerRdUrl,
    required this.forceLogout,
    required this.selectedTabIndex,
    required this.isFilterApplied,
    required this.currentFilterPeriod,
    required this.currentFromDate,
    required this.currentToDate,
    required this.currentBannerIndex,

});

}*/
 /*class LoanRequestModel {
  final String? customerName;
  final String? accountNo;
  final String? status;
  final String? scheme;
  final String? agent;
  final String? corpCode;
  final int? page;
  final int? pageSize;
  LoanRequestModel(
      {required this.customerName,
        required  this.accountNo,
        required   this.status,
        required   this.scheme,
        required   this.agent,
        required  this.corpCode,
        required    this.page,
        required   this.pageSize});
}*/
 /*class TransactionHistoryModel {
  final String paymentStatus;
  final double amount;
  final String dat;
  final String accountNumber;
  final String transactionType;
  final String transferId;
  final String agentName;
  final String agentPhone;
  final String customerName;
  final String customerId;
  final String customerNumber;
  final String corpCode;
  final String tnxType;
  final String paymentMode;

  TransactionHistoryModel(
      {required this.paymentStatus,
      required this.amount,
      required this.dat,
      required this.accountNumber,
      required this.transactionType,
      required this.transferId,
      required this.agentName,
      required this.agentPhone,
      required this.customerName,
      required this.customerId,
      required this.customerNumber,
      required this.corpCode,
      required this.tnxType,
      required this.paymentMode});
}*/
 // class LoanDetailsModel {
 //   final String customerName;
 //   final String customerPhoneNumber;
 //   final String loanNumber;
 //   final String loanStatus;
 //   final num emiAmount;
 //   final num loanTerm;
 //   final num loanAmount;
 //   final String scheme;
 //   final String paymentDate;
 //   final String collectionFrequency;
 //   final String email;
 //   final double dueAmount;
 //   final String dueDate;
 //   final String assignedAgent;
 //   final String custId;
 //   final String createdAt;
 //
 //   LoanDetailsModel({
 //     required this.customerName,
 //     required this.customerPhoneNumber,
 //     required this.loanNumber,
 //     required this.loanStatus,
 //     required this.dueAmount,
 //     required this.emiAmount,
 //     required this.loanTerm,
 //     required this.loanAmount,
 //     required this.scheme,
 //     required this.paymentDate,
 //     required this.collectionFrequency,
 //     required this.email,
 //     required this.custId,
 //     required this.dueDate,
 //     required this.assignedAgent,
 //     required this.createdAt,
 //   });
 // }

 // class OtpPageData {
 //   final String subAgentmobNum;
 //   final String parentAgentMobNum;
 //   final String userName;
 //   final String password;
 //   final String tokenStatus;
 //   final String loggedInUserType;
 //   OtpPageData(
 //       {required this.subAgentmobNum,
 //       required this.parentAgentMobNum,
 //       required this.userName,
 //       required this.password,
 //       required this.tokenStatus,
 //       required this.loggedInUserType});
 // }
 // void isRunningLiveBaseUrl(bool status, String mobile) async {
 //   if(mobile.startsWith("+91")){
 //     if (status==true && mobile != null && mobile != uatTestMobileNumber){
 //       if(printStatementStatus){
 //         // print("STATUS :$status");
 //         // print("mobile :$mobile");
 //         // print("returning live url");
 //       }
 //
 //      // baseUrl = "https://adsspay.aanvinsolutions.com:8444/";
 //       baseUrl ="https://adsspayweb.digicob.in/";
 //
 //     }else{
 //       baseUrl ="https://adsspayweb.digicob.in/";
 //       if(printStatementStatus){
 //      //   print("returning UAT url");
 //       }
 //     }
 //   }else{
 //     if (status==true && "+91$mobile" != null && "+91$mobile" != uatTestMobileNumber){
 //       if(printStatementStatus){
 //         // print("STATUS :$status");
 //         // print("mobile :$mobile");
 //         // print("returning live url");
 //       }
 //
 //      // baseUrl = "https://adsspay.aanvinsolutions.com:8444/";
 //       baseUrl ="https://adsspayweb.digicob.in/";
 //
 //     }else{
 //       baseUrl ="https://adsspayweb.digicob.in/";
 //       if(printStatementStatus){
 //        // print("returning UAT url");
 //       }
 //     }
 //   }
 //
 // }

 // void isRunningLiveDopBaseUrl(bool status, String mobile) async {
 //   if(mobile.startsWith("+91")){
 //     if (status== true && "+91$mobile" != null && "+91$mobile" != uatTestMobileNumber){
 //      // dopBaseUrl =  "https://mydop.in/api/fetch/vendor/urls/";
 //       dopBaseUrl =  "https://devops.mydop.in/api/fetch/vendor/urls/";
 //
 //     }else{
 //       dopBaseUrl =  "https://devops.mydop.in/api/fetch/vendor/urls/";
 //     }
 //   }else{
 //     if (status== true && "+91$mobile"!= null && "+91$mobile" != uatTestMobileNumber){
 //       //dopBaseUrl =  "https://mydop.in/api/fetch/vendor/urls/";
 //       dopBaseUrl =  "https://devops.mydop.in/api/fetch/vendor/urls/";
 //     }else{
 //       dopBaseUrl =  "https://devops.mydop.in/api/fetch/vendor/urls/";
 //     }
 //   }
 //
 // }


 // Uint8List padPKCS7(Uint8List input) {
 //   final padLength = 16 - (input.length % 16);
 //   final output = Uint8List(input.length + padLength)..setAll(0, input);
 //   for (var i = input.length; i < output.length; i++) {
 //     output[i] = padLength;
 //   }
 //   return output;
 // }

 // Future<void> resetInitialData() async {
 //
 //   SharedPref.shared.setEmail("");
 //   SharedPref.shared.setCorpCode("");
 //   SharedPref.shared.setBranchCode("");
 //   SharedPref.shared.setMpinValue("");
 //   await SharedPref.shared.setAgentId('');
 //   await SharedPref.shared.setParentAgentMobNum('');
 //   await SharedPref.shared.setSubAgentMobNum('');
 //   await SharedPref.shared.setAgentOriginId('');
 //   await SharedPref.shared.setSubAgentCode('');
 //   await SharedPref.shared.setSubAgentCodeNew('');
 //   await SharedPref.shared.setSubAgentId('');
 //   SharedPref.shared.setRdclCustomerVendorUrl('');
 //   SharedPref.shared.setDueListRdclUrl('');
 //   SharedPref.shared.setCustomerRdUrl('');
 //   SharedPref.shared.setDueListRdUrl('');
 //   SharedPref.shared.setCustomerLoanUrl('');
 //   SharedPref.shared.setDueListLoanUrl('');
 //   SharedPref.shared.setLoanAccountHolderUrl('');
 //   SharedPref.shared.setUserType('');
 //
 // }
 /*
String getBankNameFromCorpCode(String corpCode) {
  //print("getBankNameFromCorpCode $corpCode");
  // Map corpcode to bank name
  final Map<String, String> corpCodeToBankName = {
    "BNKKRMR": "KURUMATHUR SERVICE CO OPERATIVE BANK LTD",
    "BNKPDVR": "PIDAVOOR SCB",
    "BNKKNPRM": "Kannapuram SCB",
    "BNKTRK": "Thrikkakkara SCB",
    "BNKKVRY": "KOOVERY SERVICE CO OPERATIVE BANK LTD",
    "BNKKPM": "Kaipamangalam SCB",
    "BNKKPMF": "Kaipamangalam Fisherman SCB",
    "BNKPRK": "Peringottukara SCB",
    "BNKPYPL": "POOYAPALLY SCB",
    "BNKVLMK": "VELIMUKKU SCB",
    "BNKPLKL": "PALLICKAL SCB",
    "BNKCRKT": "CHERUKALATHUR SCB",
    "BNKCLNR": "CHELANNUR SERVICE CO OPERATIVE BANK",
    "BNKPPNS": "Pappinissery Rural Bank",
    "BNKELYR": "ELAYAVOOR SERVICE CO OPERATIVE BANK LTD",
    "BNKKTM": "KOTTAYAM SERVICE CO OPERATIVE BANK LTD",
    "BNKAVN": "Avinissery SCB",
    "BNKDMDM": "DHARMADAM SERVICE CO OPERATIVE BANK LTD",
    "BNKPTVM": "PATTUVAM SERVICE CO OPERATIVE BANK",
    "BNKKUTGM": "KUTTUMUGHAM SERVICE CO OPERATIVE BANK LTD",
    "BNKERKT": "ERAMAM KUTTUR SERVICE CO OPERATIVE BANK LTD",
    "BNKKDKD": "KODAKKAD SERVICE CO OPERATIVE BANK LTD",
    "BNKPMP": "PMP SERVICE CO OPERATIVE BANK",
    "BNKSKMB": "SRI KAMBILAYA MUTUAL NIDHI LIMITED",
    "BNKTSSCB": "Thuravoor South SCB",
    "BNKVBGR": "VIBGYOR NIDHI LIMITED",
    "BNKPPL": "PERUMPILLY SCB",
    "BNKKTRM": "KAITHARAM SCB",
    "BNKKZPL": "KUZHUPPILLY SCB",
    "BNKNABL": "NAYARAMBALAM SCB",
    "BNKELR": "ELOOR SCB",
    "BNKERYD": "ERIYAD SCB",
    "BNKPYVR": "PAYYAVOOR SCB",
    "BNKVDKRA": "VADAKKEKKARA SCB",
    "BNKPRVR": "PARAVUR SCB",
    "BNKVLLR": "Velloor Service Co Operative Bank",
    "BNKMANK": "Manakunnam SCB",
    "BNKAZKD": "AZHIKODE SCB",
    "BNKTHRNL": "Thirunaloor SCB",
    "BNKVDYR": "VADAYAR",
    "BNKKDKPL": "KADAKKARAPALLY SCB",
    "BNKUCMSA": "URBAN CARE MULTI STATE AGRO CSL",
    "BNKKKYR": "KOKKAYAR SCB",
    "BNKMFF": "MILK FARMERS AND FISHERIES",
    "BNKCORDL": "Cordial Gramin Development Foundation",
    "BNKCHLVR": "CHELAVUR SCB",
    "BNKVRND": "VARANAD SCB",
    "BNKVBGRK": "VIBGYOR NIDHI LIMITED KOOTTILANGADI",
    "BNKKNKRA": "KUNNUKARA SCB",
    "BNKEDVNKD": "EDAVANAKKAD",
    "BNKKRDM": "KARTHEDOM SCB",
    "BNKAROOR": "AROOR SCB",
    "BNKGMSA": "Gramin Multi State Agro Co Operative Society Ltd",
    "BNKICCSL": "Indian Cooperative Credit Society Limited",
    "BNKNNDR": "Neendoor scb",
    "BNKCOB": "Co operative bhavan",
    "BNKCHMG": "Chathamangalam SCB",
    "BNKCXTX": "COXTAX",
    "BNKORNTL": "ORIENTAL AGRO MULTISTATE CO OP SOCIETY",
    "BNKTSRA": "Thushara Nidhi",
    "BNKPRTR": "PURATHUR SCB",
    "BNKCLBT": "CLUB T",
    "BNKPNP": "Pearls N Petals",
    "BNKVLKD": "Vellarkkad SCB",
    "BNKMDS": "Medi Soft",
    "BNKPLSCB": "Pulakode service cooperative Bank",
    "BNKMNCHL": "MEENACHIL MSCS",
    "BNKOMSRY": "Omassery SCB",
    "BNKPTKL": "Pothukal SCB",
    "BNKFPMC": "FAPMCO MSCS",
    "BNKVND": "VENAD",
  };

  // Return the bank name if found, otherwise return a default value
  return corpCodeToBankName[corpCode] ?? "Unknown Bank";
}
*/
 // void checkForUpdate() async {
 //   try {
 //     AppUpdateInfo updateInfo = await InAppUpdate.checkForUpdate();
 //     if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
 //       InAppUpdate.performImmediateUpdate(); // or .startFlexibleUpdate()
 //     }
 //   } catch (e) {
 //     print("Update check failed: $e");
 //   }
 // }

 // void showProgressDialog(BuildContext context) {
 //   showDialog(
 //     context: context,
 //     barrierDismissible: false,
 //     barrierColor: Colors.black54,
 //     builder: (context) {
 //       return Dialog(
 //         backgroundColor: Colors.white,
 //         elevation: 8,
 //         shape: RoundedRectangleBorder(
 //           borderRadius: BorderRadius.circular(20),
 //         ),
 //         child: Padding(
 //           padding: const EdgeInsets.symmetric(
 //             horizontal: 24,
 //             vertical: 28,
 //           ),
 //           child: Column(
 //             mainAxisSize: MainAxisSize.min,
 //             children: [
 //               Image.asset(
 //                 "assets/images/ecollect_white.png",
 //                 height: 55,
 //                 fit: BoxFit.contain,
 //               ),
 //
 //               const SizedBox(height: 24),
 //
 //               const SizedBox(
 //                 width: 32,
 //                 height: 32,
 //                 child: CircularProgressIndicator(
 //                   strokeWidth: 3,
 //                   color: home1,
 //                 ),
 //               ),
 //
 //               const SizedBox(height: 18),
 //
 //               const Text(
 //                 "Please wait...",
 //                 style: TextStyle(
 //                   fontSize: 16,
 //                   fontWeight: FontWeight.w600,
 //                   color: Colors.black87,
 //                 ),
 //               ),
 //
 //               const SizedBox(height: 6),
 //
 //               Text(
 //                 "Processing your request",
 //                 style: TextStyle(
 //                   fontSize: 13,
 //                   color: Colors.grey.shade600,
 //                 ),
 //               ),
 //             ],
 //           ),
 //         ),
 //       );
 //     },
 //   );
 // }
 /*
class TransactionSuccessDialog extends StatelessWidget {
  final CashTranscation success;
  final VoidCallback onViewReceipt;

  const TransactionSuccessDialog({
    super.key,
    required this.success,
    required this.onViewReceipt,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha:0.2),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Icon
            _buildHeader(context),
            const SizedBox(height: 24),

            // Transaction Details
            _buildTransactionDetails(),
            const SizedBox(height: 32),

            // Action Buttons
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.green.withValues(alpha:0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_circle_rounded,
            color: Colors.green,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            "Transaction Completed",
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.green,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionDetails() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDetailItem(
          label: "Status",
          value: success.status ?? 'N/A',
          valueColor: _getStatusColor(success.status),
        ),
        const SizedBox(height: 12),
        _buildDetailItem(
          label: "Transaction ID",
          value: success.transactionId ?? 'N/A',
          isImportant: true,
        ),
        const SizedBox(height: 12),
        _buildDetailItem(
          label: "Message",
          value: success.message ?? 'N/A',
        ),
      ],
    );
  }

  Widget _buildDetailItem({
    required String label,
    required String value,
    Color? valueColor,
    bool isImportant = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.grey,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isImportant ? FontWeight.w600 : FontWeight.w400,
            color: valueColor ?? Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);},

            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              "CLOSE",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: onViewReceipt,
            style: ElevatedButton.styleFrom(
              backgroundColor: home1,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              "VIEW RECEIPT",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'success':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
*/