import 'package:e_Collect/core/colors.dart';
import 'package:flutter/material.dart';
import 'complete_loan_list/non_integrated_all_list.dart';
import 'non_integrated_loan_due_list/non_integrated_loan_due.dart';

class NonIntegratedLoanPage extends StatefulWidget {
  final List<String> endPoint;
  final String branchCode;
  final String agentID;
  final String eCollectMerchantName;
  final String eCollectAgentMerchantID;
  final String eCollectToken;
  final String eCollectAgentID;
  final String eCollectAgentOriginID;
  final String eCollectAgentMobNum;
  final String eCollectAgentEmail;
  final String eCollectBranchCode;
  const NonIntegratedLoanPage(
      {super.key,
      required this.endPoint,
      required this.branchCode,
      required this.agentID,
      required this.eCollectMerchantName,
      required this.eCollectAgentMerchantID,
      required this.eCollectToken,
      required this.eCollectAgentID,
      required this.eCollectAgentOriginID,
      required this.eCollectAgentMobNum,
      required this.eCollectAgentEmail,
      required this.eCollectBranchCode});

  @override
  State<NonIntegratedLoanPage> createState() => _NonIntegratedLoanPageState();
}

class _NonIntegratedLoanPageState extends State<NonIntegratedLoanPage> {
  String? endPointValue;
  String? endPointValueTwo;

  @override
  void initState() {
    super.initState();

    for (var x in widget.endPoint) {
      if (x.contains("api/Account/get-all")) {
        endPointValue = x;
      }
      if (x.contains("api/Account/agent-due-list")) {
        endPointValueTwo = x;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: const Color(0xFFF8F9FC),
            elevation: 0,
            scrolledUnderElevation: 0,

            title: Text(
              "LOANS",
              style: TextStyle(
                color: const Color(0xFF172033),
                fontWeight: FontWeight.w700,
                fontSize: 20,
                letterSpacing: 0.3,
              ),
            ),

            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(70),
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                padding: const EdgeInsets.all(4),

                decoration: BoxDecoration(
                  color: const Color(0xFFEDEFF3),
                  borderRadius: BorderRadius.circular(14),
                ),

                child: TabBar(
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,

                  indicator: BoxDecoration(
                    color: const Color(0xFF172033),
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),

                  labelColor: Colors.white,
                  unselectedLabelColor: const Color(0xFF687080),

                  labelStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),

                  unselectedLabelStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),

                  splashFactory: NoSplash.splashFactory,

                  overlayColor: WidgetStateProperty.all(
                    Colors.transparent,
                  ),

                  tabs: const [
                    Tab(
                      height: 48,
                      icon: Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 19,
                      ),
                      text: "Loan List",
                    ),
                    Tab(
                      height: 48,
                      icon: Icon(
                        Icons.payments_outlined,
                        size: 19,
                      ),
                      text: "Loan Due",
                    ),
                  ],
                ),
              ),
            ),
          ),
            // appBar: AppBar(
            //   backgroundColor: Colors.grey.shade100,
            //   title: Text(
            //     "LOANS",
            //     style: TextStyle(color: home1, fontWeight: FontWeight.w700),
            //   ),
            //   bottom:
            //   TabBar(
            //       dividerColor: grey, tabs: [
            //     Tab(
            //       icon: Icon(Icons.payments_outlined),
            //       text: "Loan List",
            //     ),
            //     Tab(
            //       icon: Icon(Icons.payments_rounded),
            //       text: "Loan Due List",
            //     ),
            //   ]),
            // ),
          body: TabBarView(children: [
            NonIntegratedAllLoansScreen(
              endPoint: endPointValue!,
              branchCode: widget.branchCode,
              agentID: widget.agentID,
              eCollectMerchantName: widget.eCollectMerchantName,
              eCollectAgentMerchantID: widget.eCollectAgentMerchantID,
              eCollectToken: widget.eCollectToken,
              eCollectAgentID: widget.agentID,
              eCollectAgentOriginID: widget.eCollectAgentID,
              eCollectAgentMobNum: widget.eCollectAgentMobNum,
              eCollectAgentEmail: widget.eCollectAgentEmail,
              eCollectAgentBranchCode: widget.eCollectBranchCode,
            ),
            NonIntegratedLoanDuePaymentsScreen(
              baseUrl: endPointValueTwo!,
              agentCode: widget.agentID,
              branchCode: widget.branchCode,
              productType: '',
              pageNo: 1,
              pageSize: 100,
              agentRouteCode: widget.agentID,
              eCollectMerchantName: widget.eCollectMerchantName,
              eCollectAgentMerchantID: widget.eCollectAgentMerchantID,
              eCollectToken: widget.eCollectToken,
              eCollectAgentID: widget.eCollectAgentMerchantID,
              eCollectAgentOriginID: widget.eCollectAgentMerchantID,
              eCollectAgentMobNum: widget.eCollectAgentMobNum,
              eCollectAgentEmail: widget.eCollectAgentEmail,
              eCollectAgentBranchCode: widget.eCollectBranchCode,
            )
          ]),
        ));
  }
}
