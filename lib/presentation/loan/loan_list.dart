
import 'package:e_Collect/core/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../data/customer_list_bloc/customer_list_bloc.dart';
import 'integrated_loan_detail.dart';

//THE LOAN CUSTOMER LISTING PAGE 1 OF 2....
class LoanList extends StatefulWidget {
  final String eCollectMerchantName;
  final String eCollectBranchId;
  final String eCollectAgentMerchantID;
  final String eCollectToken;
  final String eCollectAgentID;
  final String eCollectAgentOriginID;
  final String eCollectAgentMobNum;
  final String eCollectAgentEmail;
  final String eCollectAgentBranchCode;
  final List<String> eCollectLoanListingUrl;
  const LoanList(
      {super.key,
      required this.eCollectBranchId,
      required this.eCollectAgentID,
      required this.eCollectLoanListingUrl,
      required this.eCollectMerchantName,
      required this.eCollectAgentOriginID,
      required this.eCollectAgentMobNum,
      required this.eCollectAgentEmail,
      required this.eCollectAgentBranchCode,
      required this.eCollectAgentMerchantID,
      required this.eCollectToken});

  @override
  State<LoanList> createState() => _LoanListState();
}

class _LoanListState extends State<LoanList> {
  //IntegratedLoanListResponse? _integratedLoanListResponse;
  // List<CustomerData>? _filteredList;
  // bool? showShadowAcc = false;
  // bool? showShadowLoan = true;
  final TextEditingController searchController = TextEditingController();
  String? _branchId;
  String? _loanListingUrl;
  String? _loanDetailUrl;
  String? _agentId;
  bool iscustListDialog = false;
  bool iscustDetailDialog = false;
  void loadSharedPrefs(BuildContext context) {
    for (var x in widget.eCollectLoanListingUrl) {
      if (x.contains(ConditionVariables.getLoanCustUnderAgent.name)) _loanListingUrl = x;
      if (x.contains(ConditionVariables.getLoanAccountHolder.name)) {
        _loanDetailUrl = x;
      } else {
       // _loanDetailUrl = "https://mftctest.digicob.in/getLoanAccountHolder";
        _loanDetailUrl = loanDetailUrl;
      }
    }
    _branchId = widget.eCollectBranchId;
    _agentId = widget.eCollectAgentID;
    fetchIntegratedLoans();
  }

  Future<void> fetchIntegratedLoans() async =>
      context.read<CustomerListBloc>().add(LoanCustomerListFetchEvent(
          _loanListingUrl!, _agentId!, _branchId!, "", ""));

  void fetchIntegratedLoanDetails(String accNo) {
    context.read<CustomerListBloc>().add(LoanDetailListFetchEvent(
        _loanDetailUrl!, "", _branchId.toString(), "", "", accNo));
  }

  @override
  void initState() {
    loadSharedPrefs(context);
    super.initState();
  }


  void filterList(String filterValue) {
    context
        .read<CustomerListBloc>()
        .add(LoanCustomerListFilterEvent(filterValue));
  }

  AppBar buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      automaticallyImplyLeading: false,
      centerTitle: true,
      toolbarHeight: 50,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Loan List",
            style: TextStyle(
              color: home1,
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactMeta(
      String label,
      String? value,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 8.5,
            fontWeight: FontWeight.w500,
            color: Color(0xFF9A9FA8),
          ),
        ),

        const SizedBox(height: 2),

        Text(
          value?.isNotEmpty == true ? value! : "—",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Color(0xFF454A53),
          ),
        ),
      ],
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFE5E8ED),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.025),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: TextField(
                  controller: searchController,
                  onChanged: filterList,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF20242C),
                  ),
                  cursorColor: home1,
                  decoration: InputDecoration(
                    hintText: "Search account number",
                    hintStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF9AA1AE),
                    ),
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(left: 4),
                      child: Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: Color(0xFF737B89),
                      ),
                    ),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        searchController.clear();

                      filterList(""); // Clear search if you have a controller.
                      },
                      icon: const Icon(
                        Icons.send,
                        size: 19,
                        color: Color(0xFF737B89),
                      ),
                      tooltip: "Filter",
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
            ),
            BlocConsumer<CustomerListBloc, CustomerListState>(
              builder: (BuildContext context, CustomerListState state) {
                if (state is LoanCustomerListSuccessState) {
                  var data = state.loanCustomerListSuccessModel
                      .loanCustomerListSuccessModel.data;
                  return
                  Expanded(
                  child: ListView.builder(
                    itemCount: data.length,
                    padding: const EdgeInsets.only(
                      top: 4,
                      bottom: 16,
                    ),
                    itemBuilder: (BuildContext context, int index) {
                      final customer = data[index];

                      final String customerName =
                      customer.custName.toString().trim().isNotEmpty == true
                          ? customer.custName.toString().trim()
                          : "Unknown Customer";

                      final String initial =
                      customerName.isNotEmpty
                          ? customerName.substring(0, 1).toUpperCase()
                          : "?";

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        child: Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            splashColor: home1.withValues(alpha: 0.04),
                            highlightColor: home1.withValues(alpha: 0.02),

                            // Card tap = details
                            onTap: () {
                              fetchIntegratedLoanDetails(
                                customer.lnGlobalAccNo.toString(),
                              );
                            },

                            child: Container(
                              padding: const EdgeInsets.all(13),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color(0xFFE8E9ED),
                                ),
                              ),
                              child: Column(
                                children: [

                                  // =====================================================
                                  // CUSTOMER ROW
                                  // =====================================================

                                  Row(
                                    children: [

                                      // Avatar
                                      Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: home1.withValues(alpha: 0.08),
                                          borderRadius: BorderRadius.circular(11),
                                        ),
                                        alignment: Alignment.center,
                                        child: customer.custName == null
                                            ? _buildSkeleton(
                                          width: 17,
                                          height: 17,
                                        )
                                            : Text(
                                          initial,
                                          style: TextStyle(
                                            color: home1,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),

                                      const SizedBox(width: 10),

                                      // Customer
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [

                                            customer.custName == null
                                                ? _buildSkeleton(
                                              width: 120,
                                              height: 14,
                                            )
                                                : Text(
                                              customerName,
                                              maxLines: 1,
                                              overflow:
                                              TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 13.5,
                                                fontWeight:
                                                FontWeight.w700,
                                                color:
                                                Color(0xFF181A20),
                                              ),
                                            ),

                                            const SizedBox(height: 3),

                                            Text(
                                              customer.schName ?? "Loan",
                                              maxLines: 1,
                                              overflow:
                                              TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w500,
                                                color: Color(0xFF8A909B),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      const SizedBox(width: 8),

                                      // Active
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEAF8F1),
                                          borderRadius:
                                          BorderRadius.circular(20),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [

                                            Icon(
                                              Icons.circle,
                                              size: 5,
                                              color: Color(0xFF159957),
                                            ),

                                            SizedBox(width: 4),

                                            Text(
                                              "Active",
                                              style: TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF159957),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 10),

                                  // =====================================================
                                  // LOAN ACCOUNT
                                  // =====================================================

                                  Row(
                                    children: [

                                      const Icon(
                                        Icons.account_balance_outlined,
                                        size: 14,
                                        color: Color(0xFF858B96),
                                      ),

                                      const SizedBox(width: 6),

                                      const Text(
                                        "Loan A/C",
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF9298A3),
                                        ),
                                      ),

                                      const SizedBox(width: 7),

                                      Expanded(
                                        child: Text(
                                          customer.lnGlobalAccNo ?? "—",
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF3C414A),
                                            letterSpacing: 0.1,
                                          ),
                                        ),
                                      ),

                                      const Icon(
                                        Icons.arrow_forward_ios_rounded,
                                        size: 10,
                                        color: Color(0xFFA0A5AE),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 10),

                                  // =====================================================
                                  // METADATA
                                  // =====================================================

                                  Container(
                                    height: 1,
                                    color: const Color(0xFFF0F1F3),
                                  ),

                                  const SizedBox(height: 9),

                                  Row(
                                    children: [

                                      // Customer ID
                                      Expanded(
                                        child: _buildCompactMeta(
                                          "Customer ID",
                                          customer.custId,
                                        ),
                                      ),

                                      Container(
                                        width: 1,
                                        height: 22,
                                        color: const Color(0xFFE6E8EC),
                                      ),

                                      // Scheme
                                      Expanded(
                                        child: Padding(
                                          padding:
                                          const EdgeInsets.only(left: 12),
                                          child: _buildCompactMeta(
                                            "Scheme",
                                            customer.schCode,
                                          ),
                                        ),
                                      ),

                                      Container(
                                        width: 1,
                                        height: 22,
                                        color: const Color(0xFFE6E8EC),
                                      ),

                                      // Type
                                      Expanded(
                                        child: Padding(
                                          padding:
                                          const EdgeInsets.only(left: 12),
                                          child: _buildCompactMeta(
                                            "Type",
                                            "Loan",
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 10),


// =====================================================
// COLLECT ACTION
// =====================================================

                          Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                          Material(
                          color: Colors.transparent,
                          child: InkWell(
                          borderRadius: BorderRadius.circular(9),
                          onTap: () {
                            fetchIntegratedLoanDetails(
                              customer.lnGlobalAccNo.toString(),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: home1.withValues(alpha: 0.07),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.payments_outlined,
                                  size: 14,
                                  color: home1,
                                ),

                                const SizedBox(width: 6),

                                Text(
                                  "Collect Payment",
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: home1,
                                  ),
                                ),

                                const SizedBox(width: 5),

                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 14,
                                  color: home1,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      ],
                      ),


                      ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  );


                }
                else if (state is LoanCustomerListFilteredState) {
                  final data =
                      state.loanCustomerListSuccessModel.loanCustomerListSuccessModel.data;

                  return Expanded(
                    child: ListView.builder(
                      itemCount: data.length,
                      padding: const EdgeInsets.only(
                        top: 4,
                        bottom: 16,
                      ),
                      itemBuilder: (BuildContext context, int index) {
                        final customer = data[index];

                        final String customerName =
                        customer.custName?.toString().trim().isNotEmpty == true
                            ? customer.custName.toString().trim()
                            : "Unknown Customer";

                        final String initial =
                        customerName.isNotEmpty
                            ? customerName.substring(0, 1).toUpperCase()
                            : "?";

                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          child: Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              splashColor: home1.withValues(alpha: 0.04),
                              highlightColor: home1.withValues(alpha: 0.02),

                              // Card tap = details
                              onTap: () {
                                fetchIntegratedLoanDetails(
                                  customer.lnGlobalAccNo.toString(),
                                );
                              },

                              child: Container(
                                padding: const EdgeInsets.all(13),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: const Color(0xFFE8E9ED),
                                  ),
                                ),
                                child: Column(
                                  children: [

                                    // =====================================================
                                    // CUSTOMER ROW
                                    // =====================================================

                                    Row(
                                      children: [

                                        // Avatar
                                        Container(
                                          width: 38,
                                          height: 38,
                                          decoration: BoxDecoration(
                                            color: home1.withValues(alpha: 0.08),
                                            borderRadius: BorderRadius.circular(11),
                                          ),
                                          alignment: Alignment.center,
                                          child: customer.custName == null
                                              ? _buildSkeleton(
                                            width: 17,
                                            height: 17,
                                          )
                                              : Text(
                                            initial,
                                            style: TextStyle(
                                              color: home1,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),

                                        const SizedBox(width: 10),

                                        // Customer
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                            children: [

                                              customer.custName == null
                                                  ? _buildSkeleton(
                                                width: 120,
                                                height: 14,
                                              )
                                                  : Text(
                                                customerName,
                                                maxLines: 1,
                                                overflow:
                                                TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight:
                                                  FontWeight.w700,
                                                  color:
                                                  Color(0xFF181A20),
                                                ),
                                              ),

                                              const SizedBox(height: 3),

                                              Text(
                                                customer.schName ?? "Loan",
                                                maxLines: 1,
                                                overflow:
                                                TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w500,
                                                  color: Color(0xFF8A909B),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        const SizedBox(width: 8),

                                        // Active
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFEAF8F1),
                                            borderRadius:
                                            BorderRadius.circular(20),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [

                                              Icon(
                                                Icons.circle,
                                                size: 5,
                                                color: Color(0xFF159957),
                                              ),

                                              SizedBox(width: 4),

                                              Text(
                                                "Active",
                                                style: TextStyle(
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFF159957),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 10),

                                    // =====================================================
                                    // LOAN ACCOUNT
                                    // =====================================================

                                    Row(
                                      children: [

                                        const Icon(
                                          Icons.account_balance_outlined,
                                          size: 14,
                                          color: Color(0xFF858B96),
                                        ),

                                        const SizedBox(width: 6),

                                        const Text(
                                          "Loan A/C",
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF9298A3),
                                          ),
                                        ),

                                        const SizedBox(width: 7),

                                        Expanded(
                                          child: Text(
                                            customer.lnGlobalAccNo ?? "—",
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF3C414A),
                                              letterSpacing: 0.1,
                                            ),
                                          ),
                                        ),

                                        const Icon(
                                          Icons.arrow_forward_ios_rounded,
                                          size: 10,
                                          color: Color(0xFFA0A5AE),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 10),

                                    // =====================================================
                                    // METADATA
                                    // =====================================================

                                    Container(
                                      height: 1,
                                      color: const Color(0xFFF0F1F3),
                                    ),

                                    const SizedBox(height: 9),

                                    Row(
                                      children: [

                                        // Customer ID
                                        Expanded(
                                          child: _buildCompactMeta(
                                            "Customer ID",
                                            customer.custId,
                                          ),
                                        ),

                                        Container(
                                          width: 1,
                                          height: 22,
                                          color: const Color(0xFFE6E8EC),
                                        ),

                                        // Scheme
                                        Expanded(
                                          child: Padding(
                                            padding:
                                            const EdgeInsets.only(left: 12),
                                            child: _buildCompactMeta(
                                              "Scheme",
                                              customer.schCode,
                                            ),
                                          ),
                                        ),

                                        Container(
                                          width: 1,
                                          height: 22,
                                          color: const Color(0xFFE6E8EC),
                                        ),

                                        // Type
                                        Expanded(
                                          child: Padding(
                                            padding:
                                            const EdgeInsets.only(left: 12),
                                            child: _buildCompactMeta(
                                              "Type",
                                              "Loan",
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 10),


// =====================================================
// COLLECT ACTION
// =====================================================

                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            borderRadius: BorderRadius.circular(9),
                                            onTap: () {
                                              fetchIntegratedLoanDetails(
                                                customer.lnGlobalAccNo.toString(),
                                              );
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 7,
                                              ),
                                              decoration: BoxDecoration(
                                                color: home1.withValues(alpha: 0.07),
                                                borderRadius: BorderRadius.circular(9),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.payments_outlined,
                                                    size: 14,
                                                    color: home1,
                                                  ),

                                                  const SizedBox(width: 6),

                                                  Text(
                                                    "Collect Payment",
                                                    style: TextStyle(
                                                      fontSize: 10.5,
                                                      fontWeight: FontWeight.w700,
                                                      color: home1,
                                                    ),
                                                  ),

                                                  const SizedBox(width: 5),

                                                  Icon(
                                                    Icons.arrow_forward_rounded,
                                                    size: 14,
                                                    color: home1,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),


                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }
                else if (state is LoanCustomerListFailState) {
                  return Text("Error fetching data");
                }
                return Text("");
              },
              listener: (BuildContext context, CustomerListState state) async {
                if (state is LoanCustomerListLoaderState) {
                  if (iscustListDialog == false) {
                    showProgressDialog(context);
                    iscustListDialog = true;
                  }
                  //print("LoanCustomerListLoaderState");
                }
                  if (state is LoanCustomerListSuccessState) {
                    if (iscustListDialog == true) {
                      Navigator.pop(context);
                      iscustListDialog = false;

                    }
                   // print("LoanCustomerListSuccessState");
                  }else if(state is LoanCustomerListFailState){
                    if (iscustListDialog == true) {
                      Navigator.pop(context);
                      iscustListDialog = false;
                    }
                    print("LoanCustomerListFailState");
                  }


                  if(state is LoanDetailListLoaderState){
                    if(iscustDetailDialog == false){
                      showProgressDialog(context);
                      iscustDetailDialog = true;
                    }
                  }

                if (state is LoanDetailListSuccessState){
                  if(iscustDetailDialog == true){
                   Navigator.pop(context);
                    iscustDetailDialog = false;
                  }
                  searchController.clear();

                  filterList(""); // Clear search if you have a controller.
                  final data = state.loanDetailListSuccessModel.loanDetailListSuccessModel;
                  await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => IntegratedLoanDetail(
                                integratedLoanDetailModel:
                                    IntegratedLoanDetailModel(
                                        loanDate:
                                            data.loanDate.toString() ?? "",
                                        name: data.name ?? "",
                                        custNo: data.custNo ?? "",
                                        loanAmount:
                                            data.loanAmount.toString() ?? "",
                                        loanNumber: data.acno.toString() ?? "",
                                        loanType:
                                            data.loanType.toString() ?? "",
                                        loanPeriod:
                                            data.loanPeriod.toString() ?? "",
                                        loanInterest:
                                            data.interestRate.toString() ?? "",
                                        principalAmountReceived: data
                                            .receiptDetails[0].totalReceived,
                                        principalAmountBalance:
                                            data.receiptDetails[0].balance,
                                        principalAmountOverdue:
                                            data.receiptDetails[0].overdue,
                                        principalAmountReceipt: data
                                            .receiptDetails[0].currentReceipt,
                                        interestAmountReceived: data
                                            .receiptDetails[1].totalReceived,
                                        interestAmountBalance:
                                            data.receiptDetails[1].balance,
                                        interestAmountOverdue:
                                            data.receiptDetails[1].overdue,
                                        interestAmountReceipt: data
                                            .receiptDetails[1].currentReceipt,
                                        penalInterestAmountReceived: data
                                            .receiptDetails[2].totalReceived,
                                        penalInterestAmountBalance:
                                            data.receiptDetails[2].balance,
                                        penalInterestAmountOverdue:
                                            data.receiptDetails[2].overdue,
                                        penalInterestAmountReceipt: data
                                            .receiptDetails[2].currentReceipt),
                                ecollectMerchantModelData:
                                    EcollectMerchantModelData(
                                        eCollectMerchantName:
                                            widget.eCollectMerchantName,
                                        eCollectAgentId: widget.eCollectAgentID,
                                        eCollectAgentOriginId:
                                            widget.eCollectAgentOriginID,
                                        eCollectAgentNumber:
                                            widget.eCollectAgentMobNum,
                                        eCollectAgentEmail:
                                            widget.eCollectAgentEmail,
                                        eCollectAgentBranchCode:
                                            widget.eCollectAgentBranchCode,
                                        eCollectAgentMerchantID:
                                            widget.eCollectAgentMerchantID,
                                        eCollectCollectionType: "LOAN",
                                        eCollectToken: widget.eCollectToken),
                              )));
                  fetchIntegratedLoans();
                }else if(state is LoanDetailListFailState){
                  if(iscustDetailDialog == true){
                    Navigator.pop(context);
                    iscustDetailDialog = false;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error fetching data")));
                  }
                }
              },
            )
          ],
        ),
      ),
    );
  }
}

Widget _buildSkeleton({double width = 100, double height = 12}) {
  return Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: Colors.grey.shade300,
      borderRadius: BorderRadius.circular(6),
    ),
  );
}
// Widget _buildMetricDivider() {
//   return Container(
//     width: 1,
//     height: 28,
//     margin: const EdgeInsets.symmetric(horizontal: 6),
//     color: const Color(0xFFE1E4EA),
//   );
// }

// Widget _buildModernMetric({
//   required String label,
//   required String? value,
//   required IconData icon,
// })
// {
//   if (value == null) {
//     return _buildSkeleton(width: 60, height: 32);
//   }
//
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Row(
//         children: [
//           Icon(icon, size: 12, color: home1.withValues(alpha: 0.6)),
//           const SizedBox(width: 4),
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 10,
//               fontWeight: FontWeight.w500,
//               color: Colors.grey.shade500,
//               letterSpacing: 0.5,
//             ),
//           ),
//         ],
//       ),
//       const SizedBox(height: 6),
//       Container(
//         padding: EdgeInsets.all(5),
//         decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(10),
//             color: home2.withValues(alpha: 0.03)),
//         child: Text(
//           textAlign: TextAlign.center,
//           value,
//           style: TextStyle(
//             fontSize: 11,
//             fontWeight: FontWeight.w600,
//             color: Colors.grey.shade900,
//             letterSpacing: 0.9,
//           ),
//           overflow: TextOverflow.ellipsis,
//           maxLines: 1,
//         ),
//       ),
//     ],
//   );
// }
// Widget _buildFintechInfo({
//   required String label,
//   required String? value,
// })
// {
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Text(
//         label,
//         style: const TextStyle(
//           fontSize: 10,
//           fontWeight: FontWeight.w500,
//           color: Color(0xFF9299A7),
//         ),
//       ),
//       const SizedBox(height: 4),
//       Text(
//         value ?? "—",
//         maxLines: 1,
//         overflow: TextOverflow.ellipsis,
//         style: const TextStyle(
//           fontSize: 12,
//           fontWeight: FontWeight.w700,
//           color: Color(0xFF303641),
//         ),
//       ),
//     ],
//   );
// }