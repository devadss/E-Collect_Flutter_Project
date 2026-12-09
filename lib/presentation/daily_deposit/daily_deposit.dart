import 'package:e_Collect/core/alerts.dart';
import 'package:e_Collect/data/e_collect_bloc/daily_deposit_bloc/daily_deposit_bloc.dart';
import 'package:e_Collect/domain/model/daily_deposit/daily_deposit_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/colors.dart';
import '../../core/constants.dart';
import '../../core/utils.dart';
import '../../data/e_collect_bloc/branch_bloc/branch_bloc.dart';
import '../../data/e_collect_bloc/payment_bloc/payment_bloc.dart';
import '../../data/e_collect_bloc/transaction_bloc/transaction_bloc.dart';
import '../../domain/model/daily_deposit/daily_deposit_success.dart';
import '../../domain/model/e_collect/payment/qr_request_model/qr_request_model.dart';
import '../../domain/model/e_collect/transaction_report/transaction_ok_report.dart';
import '../merchant/history/ecollect_transaction_detail.dart';
import '../merchant/pages/payment_link_page.dart'
    show textPrimary, textSecondary;
import '../paymentlink_request_ui.dart';
import '../qr_code/widgets/generate_qr_code_page.dart';

class DailyDeposit extends StatefulWidget {
  final List<String> eCollectUrlList;
  final String defaultBranchName;
  final String defaultBranchID;
  final EcollectMerchantModel eCollectMerchantModel;
  const DailyDeposit(
      {super.key,
      required this.eCollectMerchantModel,
      required this.eCollectUrlList, required this.defaultBranchName, required this.defaultBranchID});

  @override
  State<DailyDeposit> createState() => _DailyDepositState();
}

class _DailyDepositState extends State<DailyDeposit> {
  bool _isProgressShowing = false;
  final TextEditingController searchController = TextEditingController();
  final Map<String, TextEditingController> _amountControllers = {};
  final Map<String, String> _selectedPaymentMethods = {};
  String? paymentOrderID;
  String? accountNumber;
  String? custName;
  String? amountValue;
  String? custID;
  String? _ddListingUrl;
  String selectedMethod = "";
  final String paymentCollectionType = "SB";
  String? _branchListUrl;
  String branchDefaultID ="";
  String branchNameListData = "";

void dailyDepositApiCall(String? branchID){
  context.read<DailyDepositBloc>().add(DailyEventDeposit(
      dailyDepositRequest: DailyDepositRequest(
          agentID: widget.eCollectMerchantModel.eCollectAgentId.toString(),
          branchID: branchID.toString(),
          pageNumber: 0,
          pageSize: 0,
          accountNumber: '',
          customerName: ''),
      baseUrlValue: _ddListingUrl.toString()));
}

 void branchListInitStateCall(){
   _branchListUrl = widget.eCollectUrlList.where((url) =>
       url.contains(ConditionVariables.BranchList.name))
       .first;
   print("_branchListUrl $_branchListUrl");
   branchDefaultID = widget.eCollectMerchantModel.eCollectAgentBranchCode.toString();
   branchNameListData= "$branchDefaultID ${widget.defaultBranchName}";
 }

  @override
  void initState() {

    _ddListingUrl = widget.eCollectUrlList.where((url) =>
            url.contains(ConditionVariables.getSBCustomerunderAgentList.name))
        .first;



    dailyDepositApiCall(widget.eCollectMerchantModel.eCollectAgentBranchCode.toString());
    searchController.addListener(_onSearchChanged);
    branchListInitStateCall();
    super.initState();
  }

  TextEditingController _getAmountController(String accountNumber) {
    amountValue = _amountControllers
        .putIfAbsent(
          accountNumber,
          () => TextEditingController(),
        )
        .text;
    return _amountControllers.putIfAbsent(
      accountNumber,
      () => TextEditingController(),
    );
  }


  void _onSearchChanged() => context
      .read<DailyDepositBloc>()
      .add(DailyDepositSearchFilter(searchController.text));

  @override
  void dispose() {
    searchController.dispose();
    _amountControllers.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: buildAppBar(),
      body: Column(
        children: [
          branchSelectionUi(context),
          _buildSearchField(),


          buildBlocConsumer(),
          MultiBlocListener(
            listeners: [
              BlocListener<PaymentBloc, PaymentState>(
                listener: _handlePaymentState,
              ),
              BlocListener<PaymentTransactionBloc, TransactionState>(
                listener: _handleTransactionState,
              ),
            ],
            child: SizedBox(),
          ),
        ],
      ),
    );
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
                                              print("tempSelectedId $tempSelectedId");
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
                                                              : Colors.black,),))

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

                                            dailyDepositApiCall(tempSelectedId);
                                            setState(() {
                                              branchNameListData = "${selectedBranch.branchCode} ${selectedBranch.branchName}";
                                              branchDefaultID = selectedBranch.branchCode;
                                            });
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
                      color: home1.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.account_balance,
                      color: home1,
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

  void _handlePaymentState(
    BuildContext context,
    PaymentState state,
  ) {
    if (state is QrPaymentLoaderState) {
      showProgressDialog(context);
    }

    if (state is QrPaymentSuccessState) {
      paymentOrderID = state.qrPaymentSuccess.paymentResponseSuccess.orderId;

      Navigator.pop(context);

      final paymentUrl =
          state.qrPaymentSuccess.paymentResponseSuccess.paymentUrl;

      if (selectedMethod == "Link") {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PaymentLinkRequestUi(
              customerMobileNumber: "",
              paymentLink: paymentUrl,
            ),
          ),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NewQrCodePage(
              paymentSessionId: paymentUrl,
              amount: amountValue.toString(),
              custName: custName.toString(),
              custPhone: "",
              custId: custID.toString(),
              orderID: paymentOrderID!,
              merchantID: widget.eCollectMerchantModel.eCollectAgentMerchantID!,
             agentID: widget.eCollectMerchantModel.eCollectAgentId!,
              token: widget.eCollectMerchantModel.eCollectUserToken!,
            ),
          ),
        );
      }
    }

    if (state is QrPaymentFailState) {
      Navigator.pop(context);

      showAlertDialog(
        state.qrPaymentFail.paymentFailResponse.message,
        context,
      );
    }

    if (state is CashPaymentSuccessState) {
      paymentOrderID =
          state.cashPaymentSuccess.cashPaymentSuccessResponse.transactionId;

      Navigator.pop(context);
      //context.read<PaymentTransactionBloc>().add(GetTransactionByMerchant(widget.ecollectMerchantModel.eCollectAgentMerchantID!, widget.ecollectMerchantModel.eCollectUserToken!));

      _showSuccessMessage(
          state.cashPaymentSuccess.cashPaymentSuccessResponse.message);
    }

    if (state is CashPaymentFailState) {
      Navigator.pop(context);
    }
  }

  void _handleTransactionState(
    BuildContext context,
    TransactionState state,
  ) {
    if (state is TransactionReportSuccessState) {
      final rawData = state.transactionSuccessModel.transactionOkReport.data;

      for (final order in rawData) {
        if (order.paymentGatewayTransactionId.contains(
          paymentOrderID ?? "",
        )) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EcollectTransactionDetail(
                paymentTransaction: PaymentTransaction(
                  id: order.id,
                  orderId: order.orderId,
                  transactionId: order.transactionId,
                  paymentGatewayTransactionId:
                      order.paymentGatewayTransactionId,
                  amount: order.amount,
                  currency: order.currency,
                  description: order.description,
                  customerName: order.customerName,
                  customerEmail: order.customerEmail,
                  customerPhone: order.customerPhone,
                  paymentMode: order.paymentMode,
                  paymentChannel: order.paymentChannel,
                  status: order.status,
                  responseCode: order.responseCode,
                  responseMessage: order.responseMessage,
                  createdAt: order.createdAt,
                  completedAt: order.completedAt,
                  merchantId: order.merchantId,
                  merchantName: order.merchantName,
                  collectionType: order.collectionType,
                ),
              ),
            ),
          );

          break;
        }
      }
    }
  }

  void _showSuccessMessage(String? message) {
    if (!mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // =========================
                // SUCCESS HEADER
                // =========================

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(
                    24,
                    28,
                    24,
                    24,
                  ),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFFEA307B),
                        Color(0xFF470952),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        "Payment Successful",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "Collection has been completed successfully",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),

                // =========================
                // RECEIPT BODY
                // =========================

                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    22,
                    22,
                    22,
                    20,
                  ),
                  child: Column(
                    children: [
                      // Amount
                      const Text(
                        "AMOUNT COLLECTED",
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.1,
                          color: Color(0xFF8A92A3),
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        "₹ ${_getAmountController(accountNumber!).text}",
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF172033),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF8F0),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              size: 14,
                              color: Color(0xFF159957),
                            ),
                            SizedBox(width: 5),
                            Text(
                              "Paid Successfully",
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF159957),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      // =========================
                      // RECEIPT DETAILS
                      // =========================

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FC),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            _buildReceiptRow(
                              "Transaction ID",
                              paymentOrderID ?? "-",
                            ),
                            _buildReceiptDivider(),
                            _buildReceiptRow(
                              "Payment Method",
                              "QR Payment",
                            ),
                            _buildReceiptDivider(),
                            _buildReceiptRow(
                              "Transaction Date",
                              _getCurrentDate(),
                            ),
                            _buildReceiptDivider(),
                            _buildReceiptRow(
                              "Transaction Time",
                              _getCurrentTime(),
                            ),
                            _buildReceiptDivider(),
                            _buildReceiptRow(
                              "Status",
                              "Successful",
                              valueColor: const Color(0xFF159957),
                              showCheck: true,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // =========================
                      // RECEIPT CUT / DIVIDER
                      // =========================

                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 16,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                return Row(
                                  children: List.generate(
                                    (constraints.maxWidth / 8).floor(),
                                    (index) => Expanded(
                                      child: Container(
                                        height: 1,
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 2,
                                        ),
                                        color: const Color(0xFFDDE1E9),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          Container(
                            width: 8,
                            height: 16,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // =========================
                      // ACTIONS
                      // =========================

                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                getHistoryData(message);
                              },
                              icon: const Icon(
                                Icons.receipt_long_outlined,
                                size: 18,
                              ),
                              label: const Text(
                                "Receipt",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF3157D5),
                                minimumSize: const Size.fromHeight(48),
                                side: const BorderSide(
                                  color: Color(0xFFD5DAE3),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.of(dialogContext).pop();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF3157D5),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                minimumSize: const Size.fromHeight(48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                "Done",
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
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
        );
      },
    );
  }

  Widget _buildReceiptRow(
    String label,
    String value, {
    Color? valueColor,
    bool showCheck = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF7A8292),
            ),
          ),
        ),
        const SizedBox(width: 15),
        Flexible(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showCheck) ...[
                const Icon(
                  Icons.check_circle_rounded,
                  size: 14,
                  color: Color(0xFF159957),
                ),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? const Color(0xFF172033),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReceiptDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Divider(
        height: 1,
        thickness: 1,
        color: Color(0xFFE7EAF0),
      ),
    );
  }

  String _getCurrentDate() {
    final now = DateTime.now();

    return "${now.day.toString().padLeft(2, '0')}/"
        "${now.month.toString().padLeft(2, '0')}/"
        "${now.year}";
  }

  String _getCurrentTime() {
    final now = DateTime.now();

    return "${now.hour.toString().padLeft(2, '0')}:"
        "${now.minute.toString().padLeft(2, '0')}";
  }

  void getHistoryData(String? message) {
    debugPrint(
      "Printing: ${message ?? ''}",
    );

    context.read<PaymentTransactionBloc>().add(
          GetTransactionByMerchant(
            widget.eCollectMerchantModel.eCollectAgentMerchantID!,
            widget.eCollectMerchantModel.eCollectAgentId!,
            widget.eCollectMerchantModel.eCollectUserToken!,
          ),
        );
  }

  BlocConsumer<DailyDepositBloc, DailyDepositState> buildBlocConsumer() {
    return BlocConsumer<DailyDepositBloc, DailyDepositState>(
        builder: (BuildContext context, DailyDepositState state) {
      if (state is DailyDepositSuccessState) {
        var response =
            state.dailyDepositOkModel.dailyDepositSuccess.customerList;
        return Expanded(
          child: ListView.builder(
            itemCount: response.totalCount,
            itemBuilder: (BuildContext context, int index) {
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: const Color(0xFFE9EAF0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // CUSTOMER HEADER
                    Row(
                      children: [
                        Container(
                          height: 38,
                          width: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: home1.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Text(
                            response.data[index].customerName?[0]
                                    .toUpperCase()
                                    .toString() ??
                                "No name",
                            style: TextStyle(
                              color: home1,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                maxLines: 2,
                                response.data[index].customerName.toString(),
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF172033),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  Icon(
                                    Icons.account_balance_wallet_outlined,
                                    size: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    response.data[index].schemeName
                                            ?.toUpperCase()
                                            .toString() ??
                                        "No scheme",
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF8F0),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            "ACTIVE",
                            style: TextStyle(
                              color: Color(0xFF159957),
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),
                    Divider(color: Colors.grey.shade200, height: 1),
                    const SizedBox(height: 10),

                    // ACCOUNT DETAILS
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "ACCOUNT NUMBER",
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              response.data[index].accountNumber.toString(),
                              style: const TextStyle(
                                color: Color(0xFF172033),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        // InkWell(
                        //   onTap: (){
                        //     Navigator.push(context, MaterialPageRoute(builder: (context)=>
                        //         ReminderPage(reminderData:
                        //         ReminderData(customerName:state.dailyDepositOkModel.
                        //         dailyDepositSuccess.customerList.data[index].customerName,
                        //             customerId: state.dailyDepositOkModel
                        //                 .dailyDepositSuccess.customerList.data[index].accountNumber,
                        //             customerPendingAmount:
                        //             "00.0", customerMobileNumber:""),
                        //
                        //         )));
                        //   },
                        //   child: Icon(
                        //     Icons.notifications,
                        //     size: 17,
                        //     color: home1,
                        //   ),
                        // ),
                      ],
                    ),

                    const SizedBox(height: 13),

                    // PAYMENT COLLECTION
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFEEF0F4)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.payments_outlined,
                                color: home1,
                                size: 16,
                              ),
                              const SizedBox(width: 7),
                              const Text(
                                "Collect Payment",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF172033),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 11),

                          const Text(
                            "COLLECTION AMOUNT",
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                              color: Color(0xFF64748B),
                            ),
                          ),

                          const SizedBox(height: 6),

                          TextField(
                            controller: _getAmountController(
                              response.data[index].accountNumber.toString(),
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'^[1-9]\d*\.?\d*')),
                            ],
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                            decoration: InputDecoration(
                              hintText: "Enter amount",
                              hintStyle: const TextStyle(fontSize: 12),
                              prefixIcon: const Icon(
                                Icons.currency_rupee,
                                size: 17,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE2E5EB),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE2E5EB),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: home1,
                                  width: 1.2,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          const Text(
                            "SELECT PAYMENT METHOD",
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                              //color: Color(0xFF64748B),
                              color: Colors.black,
                            ),
                          ),

                          const SizedBox(height: 7),

                          Row(
                            children: [
                              _paymentMethodOption(
                                accountNumber: response
                                    .data[index].accountNumber
                                    .toString(),
                                title: "QR",
                                icon: Icons.qr_code_2_rounded,
                              ),
                              const SizedBox(width: 6),
                              _paymentMethodOption(
                                accountNumber: response
                                    .data[index].accountNumber
                                    .toString(),
                                title: "Cash",
                                icon: Icons.payments_outlined,
                              ),
                              const SizedBox(width: 6),
                              _paymentMethodOption(
                                accountNumber: response
                                    .data[index].accountNumber
                                    .toString(),
                                title: "Link",
                                icon: Icons.link_rounded,
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // SUBMIT BUTTON
                          SizedBox(
                            width: double.infinity,
                            height: 38,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                final accountNumber = response
                                    .data[index].accountNumber
                                    .toString();
                                final amount =
                                    _getAmountController(accountNumber)
                                        .text
                                        .trim();
                                final method =
                                    _selectedPaymentMethods[accountNumber];

                                if (amount.isEmpty ||
                                    double.tryParse(amount) == null ||
                                    double.parse(amount) <= 0) {
                                  showToast(
                                      message: "Please enter a valid amount",
                                      color: Colors.red);
                                  return;
                                }

                                if (method == null) {
                                  showToast(
                                      message: "Please select a payment method",
                                      color: Colors.red);
                                  return;
                                }

                                _submitCollection(
                                  customer: response.data[index],
                                  amount: amount,
                                  method: method,
                                );
                              },
                              icon: const Icon(Icons.arrow_forward_rounded,
                                  size: 15),
                              label: const Text(
                                "Submit Collection",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: home1,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      }
      else if(state is DailyDepositFailureState){
        return Expanded(child: noCustomerListUi());
      }

      return SizedBox();
    }, listener: (BuildContext context, DailyDepositState state) {
      if (state is DailyDepositLoaderState) {
        _isProgressShowing = true;
        showProgressDialog(context);
      }
      if (state is DailyDepositSuccessState) {
        if (_isProgressShowing) {
          _isProgressShowing = false;
          Navigator.pop(context);
        }
      }
      else if(state is DailyDepositFailureState){
        if (_isProgressShowing) {
          _isProgressShowing = false;
          Navigator.pop(context);
        }
      }
    });
  }

//The search by name and account number field....
  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
      child: TextField(
        controller: searchController,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: Color(0xFF252932),
        ),
        cursorColor: home1,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: "Search by customer name or account",
          hintStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF9AA0AA),
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 12, right: 8),
            child: Icon(
              Icons.search_rounded,
              size: 19,
              color: home1.withValues(alpha: 0.65),
            ),
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 44,
            minHeight: 44,
          ),
          suffixIcon: searchController.text.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: IconButton(
                    splashRadius: 18,
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 17,
                      color: Color(0xFF737985),
                    ),
                    onPressed: () {
                      searchController.clear();
                      setState(() {});
                    },
                  ),
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFE5E7EB),
              width: 1,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFE5E7EB),
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: home1.withValues(alpha: 0.45),
              width: 1.2,
            ),
          ),
        ),
      ),
    );
  }

  void _submitCollection({
    required Data customer,
    required String amount,
    required String method,
  })
  {
    switch (method) {
      case "QR":
        selectedMethod = "QR";
        custName = customer.customerName.toString();
        custID = customer.customerID.toString();
        accountNumber = customer.accountNumber.toString();
        _createQrPayment(
            customerName: customer.customerName.toString(),
            customerAccNo: customer.accountNumber.toString(),
            customerID: customer.customerID.toString());
        break;

      case "Cash":
        selectedMethod = "Cash";
        custName = customer.customerName.toString();
        custID = customer.customerID.toString();
        accountNumber = customer.accountNumber.toString();
        _showCashConfirmation();
        break;

      case "Link":
        selectedMethod = "Link";
        custName = customer.customerName.toString();
        custID = customer.customerID.toString();
        accountNumber = customer.accountNumber.toString();
        _createLinkPayment();
        break;
    }
  }

  //This shows the payment collection types ( QR , CASH , LINK )....
  Widget _paymentMethodOption({
    required String accountNumber,
    required String title,
    required IconData icon,
  })
  {
    final isSelected = _selectedPaymentMethods[accountNumber] == title;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          setState(() {
            _selectedPaymentMethods[accountNumber] = title;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(
            vertical: 9,
            horizontal: 4,
          ),
          decoration: BoxDecoration(
            color: isSelected ? home1.withValues(alpha: 0.07) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? home1 : const Color(0xFFE5E7EB),
              width: isSelected ? 1.2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 19,
                color: isSelected ? home1 : const Color(0xFF64748B),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? home1 : const Color(0xFF475569),
                ),
              ),
              const SizedBox(height: 3),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 150),
                child: isSelected
                    ? Icon(
                        Icons.check_circle_rounded,
                        key: const ValueKey('selected'),
                        size: 11,
                        color: home1,
                      )
                    : const SizedBox(
                        key: ValueKey('unselected'),
                        height: 11,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _createQrPayment({
    required String customerName,
    required String customerAccNo,
    required String customerID,
  }) {
    context.read<PaymentBloc>().add(
          QrPaymentEvent(
            QrPaymentRequestModel(
              agentDetails: AgentDetails(
                agentName: widget.eCollectMerchantModel.eCollectMerchantName!,
                agentId: widget.eCollectMerchantModel.eCollectAgentId!,
                agentOrginId:
                    widget.eCollectMerchantModel.eCollectExternalAgentId!,
                agentPhone: widget.eCollectMerchantModel.eCollectAgentNumber!,
                agentEmail: widget.eCollectMerchantModel.eCollectAgentEmail!,
                agentBranch: int.parse(
                  widget.eCollectMerchantModel.eCollectAgentBranchCode!,
                ),
              ),
              customerDetails: CustomerDetails(
                customerName: customerName,
                customerPhone:
                    widget.eCollectMerchantModel.eCollectAgentNumber!,
                customerAccno: customerAccNo,
                customerId: customerID,
                customerEmail: widget.eCollectMerchantModel.eCollectAgentEmail!,
              ),
              collectionType: paymentCollectionType,
              amount: double.parse(_getAmountController(customerAccNo).text),
              note: 'Payment for Order',
              qrSource: 'MOB',
              source: 'COLLECTION',
              merchantId: int.parse(
                widget.eCollectMerchantModel.eCollectAgentMerchantID!,
              ),
            ),
            widget.eCollectMerchantModel.eCollectUserToken!,
          ),
        );
  }

  void _createLinkPayment() {
    context.read<PaymentBloc>().add(
          LinkPaymentEvent(
            _buildPaymentRequest(),
            widget.eCollectMerchantModel.eCollectUserToken!,
          ),
        );
  }

  void _createCashPayment() {
    context.read<PaymentBloc>().add(
          CashPaymentEvent(
            _buildPaymentRequest(),
            widget.eCollectMerchantModel.eCollectUserToken!,
          ),
        );
  }

  QrPaymentRequestModel _buildPaymentRequest() {
    return QrPaymentRequestModel(
      agentDetails: AgentDetails(
        agentName: widget.eCollectMerchantModel.eCollectMerchantName!,
        agentId: widget.eCollectMerchantModel.eCollectAgentId!,
        agentOrginId: widget.eCollectMerchantModel.eCollectExternalAgentId!,
        agentPhone: widget.eCollectMerchantModel.eCollectAgentNumber!,
        agentEmail: widget.eCollectMerchantModel.eCollectAgentEmail!,
        agentBranch: int.parse(
          widget.eCollectMerchantModel.eCollectAgentBranchCode!,
        ),
      ),
      customerDetails: CustomerDetails(
        customerName: custName.toString(),
        customerPhone: widget.eCollectMerchantModel.eCollectAgentNumber!,
        customerAccno: accountNumber.toString(),
        customerId: custID.toString(),
        customerEmail: widget.eCollectMerchantModel.eCollectAgentEmail!,
      ),
      collectionType: paymentCollectionType,
      amount: double.parse(amountValue.toString()),
      note: 'Payment for Order',
      qrSource: 'MOB',
      source: 'COLLECTION',
      merchantId: int.parse(
        widget.eCollectMerchantModel.eCollectAgentMerchantID!,
      ),
    );
  }

  void _showCashConfirmation() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: home1.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.payments_outlined,
                        size: 18,
                        color: home1,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        "Cash collection",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                        ),
                      ),
                    ),
                    Material(
                      color: const Color(0xFFF5F6F8),
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => Navigator.pop(dialogContext),
                        child: const SizedBox(
                          width: 30,
                          height: 30,
                          child: Icon(
                            Icons.close_rounded,
                            size: 16,
                            color: Color(0xFF697386),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Amount
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFE8EAEE),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "CASH AMOUNT",
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: Color(0xFF969CA7),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        amountValue.toString(),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 13),

                // Customer details
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: const Color(0xFFE8EAEE),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: home1.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "customerName",
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: home1,
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              custName.toString(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              accountNumber.toString(),
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w500,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7E6),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: const Text(
                          "CASH",
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFB77900),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 11),

                // Confirmation message
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 14,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        "Confirm that you have received this amount in cash from the customer.",
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade600,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                // Actions
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          style: TextButton.styleFrom(
                            foregroundColor: textSecondary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: const BorderSide(
                                color: Color(0xFFE2E4E8),
                              ),
                            ),
                          ),
                          child: const Text(
                            "Cancel",
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(dialogContext);
                            //   selectedMethod = "Cash";
                            _createCashPayment();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: home1,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_rounded,
                                size: 16,
                              ),
                              SizedBox(width: 5),
                              Text(
                                "Confirm Collection",
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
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
        );
      },
    );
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
          Text(
            "Daily-Deposit",
            style: TextStyle(
              color: home1,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
