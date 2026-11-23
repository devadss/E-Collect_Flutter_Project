
import 'package:e_Collect/core/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../data/customer_list_bloc/customer_list_bloc.dart';
import '../../data/e_collect_bloc/branch_bloc/branch_bloc.dart';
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
  final String eCollectBranchName;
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
      required this.eCollectToken, required this.eCollectBranchName});

  @override
  State<LoanList> createState() => _LoanListState();
}

class _LoanListState extends State<LoanList> {
  final TextEditingController searchController = TextEditingController();
  String? _branchId;
  String? _loanListingUrl;
  String? _loanDetailUrl;
  String? _agentId;
  bool iscustListDialog = false;
  bool iscustDetailDialog = false;
  String? _branchListUrl;
  String branchDefaultID ="";
  String branchNameListData = "";

  void branchListInitStateCall(){
    _branchListUrl = widget.eCollectLoanListingUrl.where((url) =>
        url.contains(ConditionVariables.BranchList.name))
        .first;
    branchDefaultID = widget.eCollectBranchId.toString();
    branchNameListData= "$branchDefaultID ${widget.eCollectBranchName}";
  }


  void loadSharedPrefs(BuildContext context) {
    for (var x in widget.eCollectLoanListingUrl) {
      if (x.contains(ConditionVariables.getLoanCustUnderAgent.name)) _loanListingUrl = x;
      if (x.contains(ConditionVariables.getLoanAccountHolder.name)) {
        _loanDetailUrl = x;
      } else {
        _loanDetailUrl = loanDetailUrl;
      }
    }
    _branchId = widget.eCollectBranchId;
    _agentId = widget.eCollectAgentID;
    fetchIntegratedLoans();
  }
  SizedBox branchSelectionUi(BuildContext context) {
    return SizedBox(
      child: InkWell(
        onTap: () async {
          final branchBloc = context.read<BranchBloc>();
          branchBloc.add(BranchListEvent(_branchListUrl.toString()));
          String? tempSelectedId = branchDefaultID;
          String searchQuery = '';

          const primaryColor = Color(0xFFE82071);
          showModalBottomSheet<Map<String, String>>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (sheetContext) {
              return StatefulBuilder(
                builder: (context, setModalState) {
                  return BlocBuilder<BranchBloc, BranchState>(
                    bloc: branchBloc,
                    builder: (context, state) {
                      if (state is BranchListSuccessState) {
                        final allBranches = state
                            .branchListOkModel
                            .branchSuccessResponse
                            .data;
                        final filteredBranches = allBranches.where((branch) {
                          final query = searchQuery.trim().toLowerCase();
                          return branch.branchName
                              .toString()
                              .toLowerCase()
                              .contains(query) ||
                              (branch.branchCode ?? '')
                                  .toLowerCase()
                                  .contains(query);
                        }).toList();

                        return Container(
                          height: MediaQuery.of(context).size.height * 0.75,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(26),
                            ),
                          ),
                          child: SafeArea(
                            top: false,
                            child: Column(
                              children: [
                                // Drag Handle
                                const SizedBox(height: 12),
                                Container(
                                  height: 4,
                                  width: 40,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade300,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),

                                // Header
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    20, 22, 20, 16,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(11),
                                        decoration: BoxDecoration(
                                          color: primaryColor.withValues(alpha: 0.09),
                                          borderRadius: BorderRadius.circular(13),
                                        ),
                                        child: const Icon(
                                          Icons.account_balance_outlined,
                                          color: primaryColor,
                                          size: 23,
                                        ),
                                      ),
                                      const SizedBox(width: 12),

                                      const Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Select Branch",
                                              style: TextStyle(
                                                fontSize: 19,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF20212B),
                                              ),
                                            ),
                                            SizedBox(height: 3),
                                            Text(
                                              "Choose the branch for collection",
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFF8A8D98),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      IconButton(
                                        onPressed: () {
                                          Navigator.pop(sheetContext);
                                        },
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Search Field
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  child: TextField(
                                    onChanged: (value) {
                                      setModalState(() {
                                        searchQuery = value;
                                      });
                                    },
                                    decoration: InputDecoration(
                                      hintText: "Search branch...",
                                      hintStyle: TextStyle(
                                        color: Colors.grey.shade400,
                                        fontSize: 14,
                                      ),
                                      prefixIcon: const Icon(
                                        Icons.search_rounded,
                                        color: primaryColor,
                                      ),
                                      filled: true,
                                      fillColor: const Color(0xFFF6F7F9),
                                      contentPadding:
                                      const EdgeInsets.symmetric(vertical: 15),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(13),
                                        borderSide: BorderSide.none,
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(13),
                                        borderSide: BorderSide(
                                          color: Colors.grey.shade100,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(13),
                                        borderSide: const BorderSide(
                                          color: primaryColor,
                                          width: 1.2,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 20),

                                // Branch Count
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  child: Row(
                                    children: [
                                      const Text(
                                        "AVAILABLE BRANCHES",
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1,
                                          color: Color(0xFF9295A0),
                                        ),
                                      ),
                                      const Spacer(),
                                      Container(
                                       padding: EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(10),
                                          color: home1.withValues(alpha: 0.1)
                                        ),
                                        child: Text(
                                          "${filteredBranches.length} branches",
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: home1,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 10),

                                // Branch List
                                Expanded(
                                  child: filteredBranches.isEmpty
                                      ? const Center(
                                    child: Text(
                                      "No branches found",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 14,
                                      ),
                                    ),
                                  )
                                      : ListView.separated(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 5,
                                    ),
                                    itemCount: filteredBranches.length,
                                    separatorBuilder: (_, __) =>
                                    const SizedBox(height: 10),
                                    itemBuilder: (context, index) {
                                      final branch = filteredBranches[index];

                                      final isSelected = branch.branchCode == tempSelectedId;

                                      return InkWell(
                                        borderRadius: BorderRadius.circular(14),
                                        onTap: () {
                                          setModalState(() {
                                            tempSelectedId = branch.branchCode;
                                          });
                                        //  print("tempSelectedId $tempSelectedId");
                                        },
                                        child: AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 200,
                                          ),
                                          padding: const EdgeInsets.all(14),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? primaryColor.withValues(alpha: 0.055)
                                                : Colors.white,
                                            borderRadius:
                                            BorderRadius.circular(14),
                                            border: Border.all(
                                              color: isSelected
                                                  ? primaryColor
                                                  : const Color(0xFFEEEEF1),
                                              width: isSelected ? 1.3 : 1,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              // Branch Icon
                                              Container(
                                                  height: 44,
                                                  width: 44,
                                                  decoration: BoxDecoration(
                                                    color: isSelected
                                                        ? primaryColor
                                                        .withValues(alpha: 0.12)
                                                        : const Color(0xFFF3F4F7),
                                                    borderRadius:
                                                    BorderRadius.circular(12),
                                                  ),
                                                  child:
                                                  Center(child: Text(state.branchListOkModel.branchSuccessResponse.data[index].branchCode,
                                                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17,
                                                      color: isSelected
                                                          ? primaryColor
                                                          : Colors.black,
                                                    ),))

                                              ),

                                              const SizedBox(width: 13),

                                              // Branch Details
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      branch.branchName.toString(),
                                                      style: const TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                        FontWeight.w700,
                                                        color: Color(0xFF252631),
                                                      ),
                                                    ),
                                                   const SizedBox(height: 5),

                                                    Text(
                                                      branch.branchAddress.trim().isEmpty ? 'No branch information is currently available':
                                                      branch.branchAddress,
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        color: Color(0xFF9295A0),
                                                      ),
                                                    ),

                                                  ],
                                                ),
                                              ),

                                              // Selection Indicator
                                              Icon(
                                                isSelected
                                                    ? Icons.check_circle_rounded
                                                    : Icons.radio_button_off,
                                                color: isSelected
                                                    ? primaryColor
                                                    : Colors.grey.shade300,
                                                size: 22,
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),

                                // Bottom Confirmation Button
                                Container(
                                  padding: const EdgeInsets.fromLTRB(
                                    20, 15, 20, 20,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border(
                                      top: BorderSide(
                                        color: Colors.grey.shade100,
                                      ),
                                    ),
                                  ),
                                  child: SizedBox(
                                    width: double.infinity,
                                    height: 52,
                                    child: ElevatedButton(
                                      onPressed: tempSelectedId == null
                                          ? null
                                          : () {
                                        final selectedBranch = allBranches
                                            .where(
                                              (branch) =>
                                          branch.branchCode ==
                                              tempSelectedId,
                                        )
                                            .firstOrNull;

                                        if (selectedBranch == null) {
                                          return;
                                        }


                                        setState(() {
                                          branchNameListData = "${selectedBranch.branchCode} ${selectedBranch.branchName}";
                                          branchDefaultID = selectedBranch.branchCode;
                                          _branchId = branchDefaultID;
                                        });
                                        fetchIntegratedLoans();
                                        Navigator.pop(
                                          sheetContext,
                                          {
                                            'id': selectedBranch.branchCode ?? '',
                                            'name':
                                            selectedBranch.branchName ?? '',
                                          },
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: primaryColor,
                                        disabledBackgroundColor:
                                        Colors.grey.shade300,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(13),
                                        ),
                                      ),
                                      child: const Text(
                                        "Confirm Branch",
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return const SizedBox();
                    },
                  );
                },
              );
            },
          );

        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          margin: EdgeInsets.fromLTRB(10, 0, 10, 0),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.grey.shade200,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  color: Color(0xFF3979D8),
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "COLLECTING FROM",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      branchNameListData,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF202124),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Currently selected branch",
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.grey.shade600,
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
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
    branchListInitStateCall();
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
            branchSelectionUi(context),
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
                  return
                    Expanded(child: noCustomerListUi());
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
                   // print("LoanCustomerListFailState");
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