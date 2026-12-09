import 'package:e_Collect/presentation/daily_deposit/daily_deposit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/utils.dart';
import '../../../data/storage/shared_pref_helper.dart';
import '../../account_dues/rd_dues/rd_cust_list_page.dart';
import '../../account_dues/rdcl/rdcl_customer _list.dart';
import '../../home/e_collect_homepage.dart';
import '../../loan/loan_list.dart';
import '../../loan/non_integrated/non_integrated_loan_page.dart';
import '../../profile/profile_home_page.dart';
import '../history/ecollect_transaction_report.dart';
import '../pages/all-groups.dart';
import '../pages/group_home_page.dart';
import '../pages/payment_link_page.dart' hide home1;
import '../pages/settlement_page.dart';

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});
  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  String integrationStatus = "";
  String branCode = "";
  String eCollectBranchID = "";
  String eCollectAgentID = "";
  String eCollectUserRole = "";
  String eCollectUserToken = "";
  String eCollectUserName = "";
  String eCollectMerchantId = "";
  String eCollectMerchantNumber = "";
  String eCollectMerchantEmail = "";
  String eCollectMerchantRegName = "";
  String eCollectBranchName = "";
  String eCollectCommRate = "";
  String fcmToken = "";
  String eCollectUserID = "";
  final String USER_TYPE_RDCL = "RDCL";
  final String USER_TYPE_RD = "RD";
  final String USER_TYPE_DD = "SB";
  final String USER_TYPE_LOAN = "LOAN";
  final String USER_TYPE_GROUP = "GROUP";
  List<String> type = [];
  List<String> eCollectUrlList = [];
  int currentIndex = 0;
  bool isLoading = true;
  bool eCollectActiveStatus = false;
  bool eCollectVerifyStatus = false;

  @override
  void initState() {
    super.initState();
    getSharedData();
  }

  Future<void> getSharedData() async {
    final integrationStatus = await SharedPref.shared.getECollectMerchantIntegrationStatus();
    final branCode = await SharedPref.shared.getECollectMerchantBranchCode();
    final type = await SharedPref.shared.getECollectTypeList();
    final result = await Future.wait([
      SharedPref.shared.getECollectExternalBranchCode(),
      SharedPref.shared.getExternalAgentID(),
      SharedPref.shared.getECollectUrlList(),
      SharedPref.shared.getECollectUserToken(),
      SharedPref.shared.getECollectMerchantName(),
      SharedPref.shared.getECollectMerchantID(),
      SharedPref.shared.getECollectUserNumber(),
      SharedPref.shared.getFcmToken(),
      SharedPref.shared.getECollectUserID(),
      SharedPref.shared.getECollectUserEmail(),
      SharedPref.shared.getECollectMerchantRegName(),
      SharedPref.shared.getECollectBranchName(),
      SharedPref.shared.getECollectUserRole(),
      SharedPref.shared.getECollectCommRate(),
      SharedPref.shared.getECollectActiveStatus(),
      SharedPref.shared.getECollectVerifyStatus(),
      SharedPref.shared.getECollectMerchantIntegrationStatus(),
    ]);
    eCollectBranchID = result[0] as String;
    eCollectAgentID = result[1] as String;
    eCollectUrlList = result[2] as List<String>;
    eCollectUserToken = result[3] as String;
    eCollectUserName = result[4] as String;
    eCollectMerchantId = result[5] as String;
    eCollectMerchantNumber = result[6] as String;
    fcmToken = result[7] as String;
    eCollectUserID = result[8] as String;
    eCollectMerchantEmail = result[9] as String;
    eCollectMerchantRegName = result[10] as String;
    eCollectBranchName = result[11] as String;
    eCollectUserRole = result[12] as String;
    eCollectCommRate = result[13] as String;
    eCollectActiveStatus = result[14] as bool;
    eCollectVerifyStatus = result[15] as bool;
    if (!mounted) return;
    print("type : $type");
    print("agent ID : $eCollectUserID");
    setState(() {
      this.integrationStatus = integrationStatus;
      this.branCode = branCode;
      this.type = type;
      isLoading = false;
    });
  }

  // Future<void> getSharedData() async {
  //   try {
  //       integrationStatus = getSharedDataBlocRequest(context).eCollectMerchantIntegrationStatus;
  //       branCode = getSharedDataBlocRequest(context).eCollectMerchantBranchCode;
  //       type = getSharedDataBlocRequest(context).getECollectTypeList;
  //       eCollectBranchID = getSharedDataBlocRequest(context).getECollectExternalBranchCode;
  //       eCollectAgentID = getSharedDataBlocRequest(context).getExternalAgentID;
  //       eCollectUrlList = getSharedDataBlocRequest(context).getECollectUrlList;
  //       eCollectUserToken = getSharedDataBlocRequest(context).getECollectUserToken;
  //       eCollectUserName = getSharedDataBlocRequest(context).getECollectMerchantName;
  //       eCollectMerchantId = getSharedDataBlocRequest(context).getECollectMerchantID;
  //       eCollectMerchantId = getSharedDataBlocRequest(context).getECollectMerchantID;
  //       eCollectMerchantNumber = getSharedDataBlocRequest(context).getECollectUserNumber;
  //       fcmToken = getSharedDataBlocRequest(context).getFcmToken;
  //       eCollectUserID = getSharedDataBlocRequest(context).getECollectUserID;
  //       eCollectMerchantEmail = getSharedDataBlocRequest(context).getECollectUserEmail;
  //       eCollectMerchantRegName = getSharedDataBlocRequest(context).getECollectMerchantRegName;
  //       eCollectBranchName = getSharedDataBlocRequest(context).getECollectBranchName;
  //       eCollectUserRole = getSharedDataBlocRequest(context).getECollectUserRole;
  //       eCollectCommRate = getSharedDataBlocRequest(context).getECollectCommRate;
  //       eCollectActiveStatus = getSharedDataBlocRequest(context).getECollectActiveStatus;
  //       eCollectVerifyStatus = getSharedDataBlocRequest(context).getECollectVerifyStatus;
  //      if (!mounted) return;
  //     setState(() {
  //       isLoading = false;
  //     });
  //   } catch (e) {
  //     debugPrint('Error loading shared data: $e');
  //
  //     if (!mounted) return;
  //
  //     setState(() {
  //       isLoading = false;
  //     });
  //   }
  // }
  //
  // Future<void> getSharedData() async {
  //   try {
  //
  //     final sharedModel =
  //     await getSharedDataBlocRequest(context);
  //
  //     integrationStatus =
  //         sharedModel.eCollectMerchantIntegrationStatus;
  //
  //     branCode =
  //         sharedModel.eCollectMerchantBranchCode;
  //
  //     type = sharedModel.getECollectTypeList;
  //
  //     eCollectBranchID =
  //         sharedModel.getECollectExternalBranchCode;
  //
  //     eCollectAgentID =
  //         sharedModel.getExternalAgentID;
  //
  //     eCollectUrlList =
  //         sharedModel.getECollectUrlList;
  //
  //     eCollectUserToken =
  //         sharedModel.getECollectUserToken;
  //
  //     eCollectUserName =
  //         sharedModel.getECollectMerchantName;
  //
  //     eCollectMerchantId =
  //         sharedModel.getECollectMerchantID;
  //
  //     eCollectMerchantNumber =
  //         sharedModel.getECollectUserNumber;
  //
  //     fcmToken = sharedModel.getFcmToken;
  //
  //     eCollectUserID = sharedModel.getECollectUserID;
  //
  //     eCollectMerchantEmail =
  //         sharedModel.getECollectUserEmail;
  //
  //     eCollectMerchantRegName =
  //         sharedModel.getECollectMerchantRegName;
  //
  //     eCollectBranchName =
  //         sharedModel.getECollectBranchName;
  //
  //     eCollectUserRole =
  //         sharedModel.getECollectUserRole;
  //
  //     eCollectCommRate =
  //         sharedModel.getECollectCommRate;
  //
  //     eCollectActiveStatus =
  //         sharedModel.getECollectActiveStatus;
  //
  //     eCollectVerifyStatus =
  //         sharedModel.getECollectVerifyStatus;
  //
  //   } catch (e) {
  //     debugPrint('Error loading shared data: $e');
  //
  //   } finally {
  //     if (!mounted) return;
  //
  //     setState(() {
  //       isLoading = false;
  //     });
  //   }
  // }
  // ---------------------------------------------------------------------------
  // CHECK USER TYPE
  // ---------------------------------------------------------------------------
  bool hasType(String userType) {
    return type.contains(userType);
  }

  // ---------------------------------------------------------------------------
  // DYNAMIC NAVIGATION ITEMS
  // ---------------------------------------------------------------------------
  List<NavItem> get navItems {
    final List<NavItem> items = [];
    if (hasType(USER_TYPE_GROUP)) {
      items.add(
        NavItem(
          label: 'Home',
          icon: Icons.home,
          page: const GroupHomePageUI(),
        ),
      );
    } else {
      items.add(
        NavItem(
          label: 'Home',
          icon: Icons.home,
          page:
          ECollectHomepage(
            eCollectUserName: eCollectUserName,
            eCollectMerchantID: eCollectMerchantId,
            eCollectAgentID: eCollectUserID,
            eCollectToken: eCollectUserToken,
            type: type,
          ),
        ),
      );
    }
    // -------------------------------------------------------------------------
    // RD
    // -------------------------------------------------------------------------

    if (hasType(USER_TYPE_RD)) {
      //For testing purpose of daily deposit i have navigated to daily-deposit page.
      items.add(
        NavItem(
          label: 'RD Dues',
          icon: Icons.event_repeat,
          page: RdDueDetailPage(
            eCollectBranchID: eCollectBranchID,
            eCollectAgentID: eCollectUserID,
            eCollectUserToken: eCollectUserToken,
            eCollectUrlList: eCollectUrlList,
            eCollectMerchantID: eCollectMerchantId,
            eCollectMerchantName: eCollectUserName,
            eCollectAgentNumber: eCollectMerchantNumber,
            eCollectAgentEmail: eCollectMerchantEmail,
            eCollectExternalAgentId: eCollectAgentID, eCollectBranchName: eCollectBranchName,
          ),
        ),

      );
    }

    if(hasType(USER_TYPE_DD)){
      items.add(  NavItem(
          label: 'DD',
          icon: Icons.add_chart,
          page:
          DailyDeposit(eCollectMerchantModel:
          EcollectMerchantModel(
              eCollectMerchantName: eCollectUserName,
              eCollectUserToken: eCollectUserToken,
              eCollectAgentNumber: eCollectMerchantNumber,
              eCollectAgentEmail: eCollectMerchantEmail,
              eCollectCollectionType: "",
              eCollectAgentBranchCode: branCode,
              eCollectAgentMerchantID: eCollectMerchantId,
              eCollectExternalAgentId: eCollectAgentID,
              eCollectAgentId: eCollectUserID),
            eCollectUrlList: eCollectUrlList, defaultBranchName: eCollectBranchName, defaultBranchID: eCollectBranchID,)

      ),);
    }

    if (hasType(USER_TYPE_LOAN)) {
      integrationStatus == "Y"
          ? items.add(
              NavItem(
                label: 'Loan-List',
                icon: Icons.account_balance,
                page: LoanList(
                  eCollectBranchId: eCollectBranchID,
                  eCollectAgentID: eCollectUserID,
                  eCollectLoanListingUrl: eCollectUrlList,
                  eCollectMerchantName: eCollectUserName,
                  eCollectAgentOriginID: eCollectAgentID,
                  eCollectAgentMobNum: eCollectMerchantNumber,
                  eCollectAgentEmail: eCollectMerchantEmail,
                  eCollectAgentBranchCode: eCollectBranchID,
                  eCollectAgentMerchantID: eCollectMerchantId,
                  eCollectToken: eCollectUserToken, eCollectBranchName: eCollectBranchName,
                ),
              ),
            )
          : items.add(
              NavItem(
                  label: 'Loan-List',
                  icon: Icons.account_balance,
                  page: NonIntegratedLoanPage(
                    endPoint: eCollectUrlList,
                    branchCode: eCollectBranchID,
                    agentID: eCollectAgentID,
                    eCollectMerchantName: eCollectUserName,
                    eCollectAgentMerchantID: eCollectMerchantId,
                    eCollectToken: eCollectUserToken,
                    eCollectAgentID: eCollectUserID,
                    eCollectAgentOriginID: eCollectAgentID,
                    eCollectAgentMobNum: eCollectMerchantNumber,
                    eCollectAgentEmail: eCollectMerchantEmail,
                    eCollectBranchCode: eCollectBranchID,
                  )),
            );
    }

    // -------------------------------------------------------------------------
    // RDCL
    // -------------------------------------------------------------------------

    if (hasType(USER_TYPE_RDCL)) {
      items.add(
        NavItem(
          label: 'Due-List',
          icon: Icons.receipt,
          page: RdclDueListBocPage(
            rdclListModel: RdclListModel(
                branchid: eCollectBranchID,
                agentPhoneNumber: eCollectMerchantNumber,
                agentIdValue: eCollectAgentID,
                eCollectMerchantName: eCollectUserName,
                eCollectAgentEmail: eCollectMerchantEmail,
                eCollectAgentBranchCode: branCode,
                eCollectAgentMerchantID: eCollectMerchantId,
                eCollectAgentOriginId: eCollectUserID,
                eCollectAgentId: eCollectUserID,
                eCollectToken: eCollectUserToken,
                eCollectUrlList: eCollectUrlList),
          ),
        ),
      );
    }

    // -------------------------------------------------------------------------
    // GROUP
    // -------------------------------------------------------------------------

    if (hasType(USER_TYPE_GROUP)) {
      items.add(
        NavItem(
          label: 'Groups',
          icon: Icons.safety_divider,
          page: AllGroupsPage(),
        ),
      );

      items.add(
        NavItem(
          label: 'TranHistory',
          icon: Icons.send_time_extension_outlined,
          page: const PaymentLinkHomePageMerchant(),
        ),
      );

      items.add(
        NavItem(
          label: 'Settlement',
          icon: Icons.settings_backup_restore,
          page: const SettlementPage(),
        ),
      );
    }

    // -------------------------------------------------------------------------
    // COMMON TRANSACTION HISTORY
    // -------------------------------------------------------------------------

    items.add(
      NavItem(
        label: 'Tran-History',
        icon: Icons.list_alt,
        page: EcollectTransactionReport(
          eCollectMerchantID: eCollectMerchantId,
          eCollectAgentID: eCollectUserID,
          eCollectMerchantName: eCollectUserName,
          eCollectToken: eCollectUserToken,
        ),
      ),
    );

    // -------------------------------------------------------------------------
    // COMMON PROFILE
    // -------------------------------------------------------------------------
    items.add(
      NavItem(
        label: 'Profile',
        icon: Icons.person,
        page: ProfileHomePage(
          profileData: ProfileData(
              userId: eCollectUserID,
              agentCode: eCollectAgentID,
              agentName: eCollectUserName,
              mobileNumber: eCollectMerchantNumber,
              email: eCollectMerchantEmail,
              role: eCollectUserRole,
              merchantName: eCollectMerchantRegName,
              merchantId: eCollectMerchantId,
              branchName: eCollectBranchName,
              branchCode: eCollectBranchID,
              commissionRate: eCollectCommRate,
              eCollectFcmToken: fcmToken,
              isActive: eCollectActiveStatus,
              isVerified: eCollectVerifyStatus,
              isIntegrated: integrationStatus == "Y" ? true : false,
              enabledProducts: type,
              bearerToken: eCollectUserToken),
        ),
      ),
    );
    return items;
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final items = navItems;

    if (items.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text('Unable to load navigation'),
        ),
      );
    }

    // -------------------------------------------------------------------------
    // SAFETY
    //
    // If the type changes and the number of pages changes, prevent an invalid
    // index.
    // -------------------------------------------------------------------------

    if (currentIndex >= items.length) {
      currentIndex = 0;
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final shouldExit = await _showExitConfirmationDialog(context);

        if (shouldExit && mounted) {
          SystemNavigator.pop();
        }
      },

        child: Scaffold(
          // -----------------------------------------------------------------------
          // CURRENT PAGE
          // -----------------------------------------------------------------------
          body: items[currentIndex].page,
          // -----------------------------------------------------------------------
          // BOTTOM NAVIGATION
          // -----------------------------------------------------------------------
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: const Border(
                top: BorderSide(
                  color: Color(0xFFEDEDED),
                  width: 0.8,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 68,
                child: Row(
                  children: List.generate(
                    items.length,
                        (index) {
                      final item = items[index];
                      final isSelected = currentIndex == index;

                      return Expanded(
                        child: InkWell(
                          onTap: () {
                            if (index < 0 || index >= items.length) return;

                            setState(() {
                              currentIndex = index;
                            });
                          },
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOut,
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? const Color(0xFFFFE6F0)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Icon(
                                    item.icon,
                                    size: 22,
                                    color: isSelected
                                        ? const Color(0xFFEA307B)
                                        : const Color(0xFF8A8F98),
                                  ),
                                ),

                                const SizedBox(height: 3),

                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 200),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? const Color(0xFFEA307B)
                                        : const Color(0xFF8A8F98),
                                  ),
                                  child: Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                )
              ),
            ),
          ),

        ),

    );
  }
}

Future<bool> _showExitConfirmationDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 35,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // =========================================================
                // FINTECH HEADER
                // =========================================================
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(
                    22,
                    18,
                    22,
                    18,
                  ),
                  decoration: BoxDecoration(
                    color: home1.withValues(alpha: 0.045),
                    border: Border(
                      bottom: BorderSide(
                        color: home1.withValues(alpha: 0.07),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: home1.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 20,
                          color: home1,
                        ),
                      ),

                      const SizedBox(width: 11),

                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "e-Collect",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF263238),
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              "Secure Payment Platform",
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF9CA3AF),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Secure indicator
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: home1.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.lock_outline_rounded,
                              size: 10,
                              color: home1,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "SECURE",
                              style: TextStyle(
                                fontSize: 7.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: home1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // =========================================================
                // CONTENT
                // =========================================================
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    24,
                    27,
                    24,
                    21,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // ===================================================
                      // EXIT ICON
                      // ===================================================
                      Container(
                        height: 64,
                        width: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFFFF4F7),
                          border: Border.all(
                            color: const Color(0xFFFDE0E8),
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.logout_rounded,
                          size: 28,
                          color: Color(0xFFEA307B),
                        ),
                      ),

                      const SizedBox(height: 19),

                      // ===================================================
                      // TITLE
                      // ===================================================
                      const Text(
                        'Exit e-Collect?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: Color(0xFF111827),
                        ),
                      ),

                      const SizedBox(height: 9),

                      // ===================================================
                      // DESCRIPTION
                      // ===================================================
                      const Text(
                        'Are you sure you want to exit the application?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.5,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF6B7280),
                        ),
                      ),

                      const SizedBox(height: 23),

                      // ===================================================
                      // EXIT BUTTON
                      // ===================================================
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(dialogContext).pop(true);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEA307B),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Exit Application',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.1,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      // ===================================================
                      // CANCEL BUTTON
                      // ===================================================
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: TextButton(
                          onPressed: () {
                            Navigator.of(dialogContext).pop(false);
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF6B7280),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 4),

                      // ===================================================
                      // FOOTER
                      // ===================================================
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            size: 12,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            "Your session remains secure",
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade400,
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

  return result ?? false;
}

// final result = await Future.wait([
//   SharedPref.shared.getECollectMerchantIntegrationStatus(),
//   SharedPref.shared.getECollectMerchantBranchCode(),
//   SharedPref.shared.getECollectTypeList(),
//   SharedPref.shared.getECollectExternalBranchCode(),
//   SharedPref.shared.getExternalAgentID(),
//   SharedPref.shared.getECollectUrlList(),
//   SharedPref.shared.getECollectUserToken(),
//   SharedPref.shared.getECollectMerchantName(),
//   SharedPref.shared.getECollectMerchantID(),
//   SharedPref.shared.getECollectUserNumber(),
//   SharedPref.shared.getFcmToken(),
//   SharedPref.shared.getECollectUserID(),
//   SharedPref.shared.getECollectUserEmail(),
//   SharedPref.shared.getECollectMerchantRegName(),
//   SharedPref.shared.getECollectBranchName(),
//   SharedPref.shared.getECollectUserRole(),
//   SharedPref.shared.getECollectCommRate(),
//   SharedPref.shared.getECollectActiveStatus(),
//   SharedPref.shared.getECollectVerifyStatus(),
// ]);
// // Assign values
// Future<bool> _showExitConfirmationDialog(BuildContext context) async {
//   final result = await showDialog<bool>(
//     context: context,
//     barrierDismissible: true,
//     barrierColor: Colors.black.withValues(alpha: 0.45),
//     builder: (dialogContext) {
//       return Dialog(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         insetPadding: const EdgeInsets.symmetric(horizontal: 28),
//         child: Container(
//           padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(28),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withValues(alpha: 0.12),
//                 blurRadius: 30,
//                 offset: const Offset(0, 12),
//               ),
//             ],
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               // -------------------------------------------------------------
//               // ICON
//               // -------------------------------------------------------------
//
//               Container(
//                 height: 58,
//                 width: 58,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFFFF1F6),
//                   borderRadius: BorderRadius.circular(18),
//                 ),
//                 child: const Icon(
//                   Icons.logout_rounded,
//                   size: 27,
//                   color: Color(0xFFEA307B),
//                 ),
//               ),
//
//               const SizedBox(height: 20),
//
//               // -------------------------------------------------------------
//               // TITLE
//               // -------------------------------------------------------------
//
//               const Text(
//                 'Exit e-Collect?',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontSize: 21,
//                   fontWeight: FontWeight.w700,
//                   letterSpacing: -0.3,
//                   color: Color(0xFF111827),
//                 ),
//               ),
//
//               const SizedBox(height: 8),
//
//               // -------------------------------------------------------------
//               // DESCRIPTION
//               // -------------------------------------------------------------
//
//               const Text(
//                 'Are you sure you want to exit the application?',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontSize: 14,
//                   height: 1.5,
//                   fontWeight: FontWeight.w400,
//                   color: Color(0xFF6B7280),
//                 ),
//               ),
//
//               const SizedBox(height: 24),
//
//               // -------------------------------------------------------------
//               // EXIT BUTTON
//               // -------------------------------------------------------------
//
//               SizedBox(
//                 width: double.infinity,
//                 height: 50,
//                 child: ElevatedButton(
//                   onPressed: () {
//                     Navigator.of(dialogContext).pop(true);
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFFEA307B),
//                     foregroundColor: Colors.white,
//                     elevation: 0,
//                     shadowColor: Colors.transparent,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(15),
//                     ),
//                   ),
//                   child: const Text(
//                     'Exit',
//                     style: TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ),
//
//               const SizedBox(height: 8),
//
//               // -------------------------------------------------------------
//               // CANCEL BUTTON
//               // -------------------------------------------------------------
//
//               SizedBox(
//                 width: double.infinity,
//                 height: 48,
//                 child: TextButton(
//                   onPressed: () {
//                     Navigator.of(dialogContext).pop(false);
//                   },
//                   style: TextButton.styleFrom(
//                     foregroundColor: const Color(0xFF6B7280),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(15),
//                     ),
//                   ),
//                   child: const Text(
//                     'Cancel',
//                     style: TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w600,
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
//
//   return result ?? false;
// }
// ---------------------------------------------------------------------------
// GET SHARED DATA
// ---------------------------------------------------------------------------

/*Future<void> getSharedData() async {
    final integrationStatus = await SharedPref.shared.getECollectMerchantIntegrationStatus();
    final branCode = await SharedPref.shared.getECollectMerchantBranchCode();
    final type = await SharedPref.shared.getECollectTypeList();
    final result = await Future.wait([
      SharedPref.shared.getECollectExternalBranchCode(),
      SharedPref.shared.getExternalAgentID(),
      SharedPref.shared.getECollectUrlList(),
      SharedPref.shared.getECollectUserToken(),
      SharedPref.shared.getECollectMerchantName(),
      SharedPref.shared.getECollectMerchantID(),
      SharedPref.shared.getECollectUserNumber(),
      SharedPref.shared.getFcmToken(),
      SharedPref.shared.getECollectUserID(),
      SharedPref.shared.getECollectUserEmail(),
      SharedPref.shared.getECollectMerchantRegName(),
      SharedPref.shared.getECollectBranchName(),
      SharedPref.shared.getECollectUserRole(),
      SharedPref.shared.getECollectCommRate(),
      SharedPref.shared.getECollectActiveStatus(),
      SharedPref.shared.getECollectVerifyStatus(),
      SharedPref.shared.getECollectMerchantIntegrationStatus(),
    ]);
    eCollectBranchID = result[0] as String;
    eCollectAgentID = result[1] as String;
    eCollectUrlList = result[2] as List<String>;
    eCollectUserToken = result[3] as String;
    eCollectUserName = result[4] as String;
    eCollectMerchantId = result[5] as String;
    eCollectMerchantNumber = result[6] as String;
    fcmToken = result[7] as String;
    eCollectUserID = result[8] as String;
    eCollectMerchantEmail = result[9] as String;
    eCollectMerchantRegName = result[10] as String;
    eCollectBranchName = result[11] as String;
    eCollectUserRole = result[12] as String;
    eCollectCommRate = result[13] as String;
    eCollectActiveStatus = result[14] as bool;
    eCollectVerifyStatus = result[15] as bool;
    if (!mounted) return;
    setState(() {
      this.integrationStatus = integrationStatus;
      this.branCode = branCode;
      this.type = type;
      isLoading = false;
    });
  }*/

// integrationStatus = result[0] as String;
// branCode = result[1] as String;
// type = result[2] as List<String>;
// eCollectBranchID = result[3] as String;
// eCollectAgentID = result[4] as String;
// eCollectUrlList = result[5] as List<String>;
// eCollectUserToken = result[6] as String;
// eCollectUserName = result[7] as String;
// eCollectMerchantId = result[8] as String;
// eCollectMerchantNumber = result[9] as String;
// fcmToken = result[10] as String;
// eCollectUserID = result[11] as String;
// eCollectMerchantEmail = result[12] as String;
// eCollectMerchantRegName = result[13] as String;
// eCollectBranchName = result[14] as String;
// eCollectUserRole = result[15] as String;
// eCollectCommRate = result[16] as String;
// eCollectActiveStatus = result[17] as bool;
// eCollectVerifyStatus = result[18] as bool;