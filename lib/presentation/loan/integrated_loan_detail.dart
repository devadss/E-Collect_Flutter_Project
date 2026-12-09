import 'package:e_Collect/core/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:location_finder/location_finder.dart';
import 'package:palette_generator_master/palette_generator_master.dart';
import '../../core/alerts.dart';
import '../../core/constants.dart';
import '../../core/utils.dart' as utl;
import '../../data/e_collect_bloc/payment_bloc/payment_bloc.dart';
import '../../data/e_collect_bloc/transaction_bloc/transaction_bloc.dart';
import '../../domain/model/e_collect/payment/qr_request_model/qr_request_model.dart';
import '../../domain/model/e_collect/transaction_report/transaction_ok_report.dart';
import '../merchant/history/ecollect_transaction_detail.dart';
import '../paymentlink_request_ui.dart';
import '../qr_code/widgets/generate_qr_code_page.dart';
import '../reminder_page/reminder_page.dart';
//THE LOAN CUSTOMER DETAILS PAGE 2 OF 2....
class IntegratedLoanDetailModel{
  final String loanDate;
  final String name;
  final String custNo;
  final String loanAmount;
  final String loanNumber;
  final String loanType;
  final String loanPeriod;
  final String loanInterest;
  final double principalAmountReceived;
  final double principalAmountBalance;
  final double principalAmountOverdue;
  final double principalAmountReceipt;
  final double interestAmountReceived;
  final double interestAmountBalance;
  final double interestAmountOverdue;
  final double interestAmountReceipt;
  final double penalInterestAmountReceived;
  final double penalInterestAmountBalance;
  final double penalInterestAmountOverdue;
  final double penalInterestAmountReceipt;
  IntegratedLoanDetailModel({
    required this.loanDate,
    required this.name,
    required this.custNo,
    required this.loanAmount,
    required this.loanNumber,
    required this.loanType,
    required this.loanPeriod,
    required this.loanInterest,
    required this.principalAmountReceived,
    required this.principalAmountBalance,
    required this.principalAmountOverdue,
    required this.principalAmountReceipt,
    required this.interestAmountReceived,
    required this.interestAmountBalance,
    required this.interestAmountOverdue,
    required this.interestAmountReceipt,
    required this.penalInterestAmountReceived,
    required this.penalInterestAmountBalance,
    required this.penalInterestAmountOverdue,
    required this.penalInterestAmountReceipt,
});
}

class EcollectMerchantModelData{
  final String? eCollectMerchantName;
  final String? eCollectAgentId;
  final String? eCollectAgentOriginId;
  final String? eCollectAgentNumber;
  final String? eCollectAgentEmail;
  final String? eCollectAgentBranchCode;
  final String? eCollectAgentMerchantID;
  final String? eCollectCollectionType;
  final String? eCollectToken;

  EcollectMerchantModelData({
    required this.eCollectMerchantName,
    required this.eCollectAgentId,
    required this.eCollectAgentOriginId,
    required this.eCollectAgentNumber,
    required this.eCollectAgentEmail,
    required this.eCollectAgentBranchCode,
    required this.eCollectAgentMerchantID,
    required this.eCollectCollectionType,
    required this.eCollectToken,

});

}

class IntegratedLoanDetail extends StatefulWidget {
  final IntegratedLoanDetailModel integratedLoanDetailModel;
  final EcollectMerchantModelData ecollectMerchantModelData;
  const IntegratedLoanDetail(
      {super.key,
      required this.integratedLoanDetailModel, required this.ecollectMerchantModelData});

  @override
  State<IntegratedLoanDetail> createState() => _IntegratedLoanDetailState();
}


class _IntegratedLoanDetailState extends State<IntegratedLoanDetail> {
  String? paymentSessionId;
  String selectedMethod = "";
  String? paymentOrderID;
  String agentLocation = "Fetching location ....";
  bool visitCompleteStatus = false;
  final TextEditingController editAmountController =
  TextEditingController();

  Color? dominantColor;

  // ============================================================
  // LIFECYCLE
  // ============================================================
  String formatAmount(String value) {
    final amount = double.tryParse(value.replaceAll(',', '')) ?? 0;
    return NumberFormat('#,##,##0.##', 'en_IN').format(amount);
  }
  Future<void> getLocation() async {
    final LocationDetails? details = await LocationFinder.init();

    if (details != null) {
      //print('Location: ${details.toString()}');
      setState(() {
        agentLocation = details.address.toString();
      });

      // Use the fields available on LocationDetails
     // print(details);
    } else {
      showToast(message: "Could not fetch location or permission denied.", color: orange);
     // print('Could not fetch location or permission denied.');
    }
  }
  @override
  void initState() {
    super.initState();

    editAmountController.addListener(validateInput);
    getLocation();
    resetCollectionAmount();

    //createColorPallet("assets/images/person.png");
  }

  @override
  void dispose() {
    editAmountController.removeListener(validateInput);
    editAmountController.dispose();
    super.dispose();
  }

  // ============================================================
  // AMOUNT HELPERS
  // ============================================================

  double get totalOutstanding {
    return widget.integratedLoanDetailModel.principalAmountBalance +
        widget.integratedLoanDetailModel.interestAmountBalance +
        widget.integratedLoanDetailModel.penalInterestAmountBalance;
  }

  String get formattedOutstanding {
    return totalOutstanding.toStringAsFixed(2);
  }

  void resetCollectionAmount() {
    editAmountController.text = formattedOutstanding;

    editAmountController.selection =
        TextSelection.fromPosition(
          TextPosition(
            offset: editAmountController.text.length,
          ),
        );
  }

  void validateInput() {
    final text = editAmountController.text.trim();

    if (text.isEmpty) {
      return;
    }

    final value = double.tryParse(text);

    if (value == null) {
      return;
    }

    if (value > totalOutstanding) {
      editAmountController.text =
          totalOutstanding.toStringAsFixed(2);

      editAmountController.selection =
          TextSelection.fromPosition(
            TextPosition(
              offset: editAmountController.text.length,
            ),
          );
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // ========================================================
        // PAYMENT BLOC
        // ========================================================

        BlocListener<PaymentBloc, PaymentState>(
          listener: (BuildContext context, PaymentState state) {
            if (state is QrPaymentLoaderState) {
              utl.showProgressDialog(context);
            }

            // ----------------------------------------------------
            // QR / LINK SUCCESS
            // ----------------------------------------------------

            if (state is QrPaymentSuccessState) {
              paymentOrderID = state
                  .qrPaymentSuccess
                  .paymentResponseSuccess
                  .orderId;

              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }

              final paymentUrl = state
                  .qrPaymentSuccess
                  .paymentResponseSuccess
                  .paymentUrl;

              if (selectedMethod == "Link") {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PaymentLinkRequestUi(
                      customerMobileNumber: "",
                      paymentLink: paymentUrl,
                    ),
                  ),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => NewQrCodePage(
                      paymentSessionId: paymentUrl,
                      amount: editAmountController.text,
                      custName:
                      widget.integratedLoanDetailModel.name,
                      custPhone: "",
                      custId:
                      widget.integratedLoanDetailModel.custNo,
                     agentID: widget.ecollectMerchantModelData.eCollectAgentId!,
                      orderID: paymentOrderID!,
                      merchantID: widget
                          .ecollectMerchantModelData
                          .eCollectAgentMerchantID!,
                      token: widget
                          .ecollectMerchantModelData
                          .eCollectToken!,
                    ),
                  ),
                );
              }
            }

            // ----------------------------------------------------
            // QR / LINK FAILURE
            // ----------------------------------------------------

            else if (state is QrPaymentFailState) {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }

              showAlertDialog(
                state.qrPaymentFail.paymentFailResponse.message,
                context,
              );
            }

            // ----------------------------------------------------
            // CASH SUCCESS
            // ----------------------------------------------------

            else if (state is CashPaymentSuccessState) {
              paymentOrderID = state
                  .cashPaymentSuccess
                  .cashPaymentSuccessResponse
                  .transactionId;

              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }

              _showSuccessMessage(
                state.cashPaymentSuccess
                    .cashPaymentSuccessResponse
                    .message,
              );
            }

            // ----------------------------------------------------
            // CASH FAILURE
            // ----------------------------------------------------

            else if (state is CashPaymentFailState) {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }

              showAlertDialog(
                state.cashPaymentFail.payemtError,
                context,
              );
            }
          },
        ),
        // ========================================================
        // TRANSACTION BLOC
        // ========================================================
        BlocListener<PaymentTransactionBloc, TransactionState>(
          listener: (
              BuildContext context,
              TransactionState state,
              ) {
            if (state is TransactionReportSuccessState) {
              final rawData = state
                  .transactionSuccessModel
                  .transactionOkReport
                  .data;

              for (var orderid in rawData) {
                if (paymentOrderID != null &&
                    orderid.paymentGatewayTransactionId
                        .contains(paymentOrderID!)) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          EcollectTransactionDetail(
                            paymentTransaction:
                            PaymentTransaction(
                              id: orderid.id,
                              orderId: orderid.orderId,
                              transactionId:
                              orderid.transactionId,
                              paymentGatewayTransactionId:
                              orderid
                                  .paymentGatewayTransactionId,
                              amount: orderid.amount,
                              currency: orderid.currency,
                              description:
                              orderid.description,
                              customerName:
                              orderid.customerName,
                              customerEmail:
                              orderid.customerEmail,
                              customerPhone:
                              orderid.customerPhone,
                              paymentMode:
                              orderid.paymentMode,
                              paymentChannel:
                              orderid.paymentChannel,
                              status: orderid.status,
                              responseCode:
                              orderid.responseCode,
                              responseMessage:
                              orderid.responseMessage,
                              createdAt:
                              orderid.createdAt,
                              completedAt:
                              orderid.completedAt,
                              merchantId:
                              orderid.merchantId,
                              merchantName:
                              orderid.merchantName, collectionType: orderid.collectionType,
                            ),
                          ),
                    ),
                  );

                  break;
                }
              }
            }
          },
        ),
      ],

      child: Scaffold(
        backgroundColor: const Color(0xFFF7F8FA),

        // ========================================================
        // APP BAR
        // ========================================================

        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          centerTitle: false,
          titleSpacing: 20,
          title: const Text(
            "Loan Details",
            style: TextStyle(
              color: Color(0xFF172033),
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          iconTheme: const IconThemeData(
            color: Color(0xFF172033),
          ),
        ),

        // ========================================================
        // BODY
        // ========================================================

        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              16,
              18,
              16,
              40,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // CUSTOMER
                _buildCustomerHeader(),

                const SizedBox(height: 16),

                // OUTSTANDING
                _buildOutstandingCard(),

                const SizedBox(height: 16),

                // BREAKDOWN
                _buildPaymentBreakdown(),

                const SizedBox(height: 24),

                // LOAN INFORMATION TITLE
                _buildSectionTitle(
                  title: "Loan Information",
                  subtitle:
                  "Account and repayment details",
                ),

                const SizedBox(height: 12),

                // LOAN INFORMATION
                _buildLoanInformation(),
                const SizedBox(height: 12),
                widget.ecollectMerchantModelData.eCollectAgentNumber != uatAccountMobileNumber?
                customerVisitWidget():SizedBox.shrink(),
                const SizedBox(height: 26),

                // COLLECTION TITLE
                _buildSectionTitle(
                  title: "Collect Payment",
                  subtitle:
                  "Choose a collection method",
                ),

                const SizedBox(height: 12),

                // QR
                _buildPaymentMethod(
                  icon: Icons.qr_code_2_rounded,
                  title: "QR Payment",
                  subtitle:
                  "Customer scans and pays",
                  isPrimary: true,
                  onTap: () {
                    _showAmountSheet(
                      title: "QR Payment",
                      buttonText:
                      "Generate Payment QR",
                      method: "QR",
                    );
                  },
                ),

                const SizedBox(height: 10),

                // LINK
                _buildPaymentMethod(
                  icon: Icons.link_rounded,
                  title: "Payment Link",
                  subtitle:
                  "Send a secure payment link",
                  onTap: () {
                    _showAmountSheet(
                      title: "Payment Link",
                      buttonText:
                      "Send Payment Link",
                      method: "Link",
                    );
                  },
                ),

                const SizedBox(height: 10),

                // CASH
                _buildPaymentMethod(
                  icon: Icons.payments_outlined,
                  title: "Cash Collection",
                  subtitle:
                  "Record cash received",
                  isCash: true,
                  onTap: () {
                    _showAmountSheet(
                      title: "Cash Collection",
                      buttonText: "Continue",
                      method: "Cash",
                    );
                  },
                ),

               // const SizedBox(height: 20),
               // _buildBottomReminder()
                // LOCATION
             //   _buildLocationButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomReminder() {
    return Container(
      margin: EdgeInsets.fromLTRB(0, 0, 0, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: home1.withValues(alpha: 0.6)),

      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: (){
              Navigator.push(context, MaterialPageRoute(builder: (context)=>
                  ReminderPage(reminderData:
                  ReminderData(customerName: widget.integratedLoanDetailModel.name,
                      customerId: widget.integratedLoanDetailModel.loanNumber,
                      customerPendingAmount: widget.integratedLoanDetailModel.loanAmount, customerMobileNumber:""),

                  )));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: home1,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.notifications,
                  size: 20,
                  color: home1,
                ),
                const SizedBox(width: 9),
                const Text(
                  "Set Reminder",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }

  Column customerVisitWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        const Text(
          'Customer Visit',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF111827),
            letterSpacing: -0.2,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          'Verify the customer visit before completing.',
          style: TextStyle(
            fontSize: 12.5,
            color: Colors.grey.shade600,
          ),
        ),

        const SizedBox(height: 18),

        // Customer Mobile
        Text(
          'CUSTOMER MOBILE NUMBER',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: Colors.grey.shade600,
            letterSpacing: 0.7,
          ),
        ),

        const SizedBox(height: 8),

        TextField(
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            hintText: 'Enter mobile number',
            hintStyle: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade400,
            ),
            prefixIcon: Icon(
              Icons.phone_outlined,
              size: 20,
              color: Colors.grey.shade600,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: Colors.grey.shade200,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: Colors.grey.shade200,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFF1B8A5A),
                width: 1.3,
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Visit Verification
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.grey.shade200,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  // Location Icon
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.location_on_outlined,
                      size: 21,
                      color: Color(0xFF168A57),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Visit location',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'GPS location captured',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Status
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: visitCompleteStatus
                          ? const Color(0xFFF0FDF4)
                          : const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          visitCompleteStatus
                              ? Icons.check_circle
                              : Icons.schedule,
                          size: 13,
                          color: visitCompleteStatus
                              ? const Color(0xFF168A57)
                              : const Color(0xFFEA8A15),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          visitCompleteStatus
                              ? 'Verified'
                              : 'Pending',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: visitCompleteStatus
                                ? const Color(0xFF168A57)
                                : const Color(0xFFB96B08),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Location Details
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Row(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.my_location_outlined,
                      size: 15,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        agentLocation.toString().isEmpty
                            ? 'Please wait, location is being fetched...'
                            : agentLocation.toString(),
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.35,
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Information Note
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline,
              size: 15,
              color: Colors.grey.shade500,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                'Your current location will be securely recorded '
                    'as proof of the customer visit.',
                style: TextStyle(
                  fontSize: 11,
                  height: 1.4,
                  color: Colors.grey.shade500,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Complete Visit Button
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              setState(() {
                visitCompleteStatus = true;
              });
            },
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: visitCompleteStatus
                  ? const Color(0xFF168A57)
                  : const Color(0xFF111827),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  visitCompleteStatus
                      ? Icons.check_circle_outline
                      : Icons.arrow_forward_rounded,
                  size: 19,
                ),
                const SizedBox(width: 8),
                Text(
                  visitCompleteStatus
                      ? 'Visit Completed'
                      : 'Complete Visit',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }


  Widget _buildCustomerHeader() {
    final loan = widget.integratedLoanDetailModel;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE7E9EF),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top identity section
          Row(
            children: [
              // Small identity icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFEA307B),
                      Color(0xFF470952),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: Colors.white,
                  size: 23,
                ),
              ),

              const SizedBox(width: 12),

              // Name + account number
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loan.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF171A24),
                        letterSpacing: -0.2,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Row(
                      children: [
                        const Icon(
                          Icons.credit_card_outlined,
                          size: 13,
                          color: Color(0xFF8A91A0),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            loan.custNo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF737B8C),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Active indicator
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FAF4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 7,
                      color: Color(0xFF19A463),
                    ),
                    SizedBox(width: 5),
                    Text(
                      "Active",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF16834F),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Divider
          Container(
            height: 1,
            color: const Color(0xFFF0F1F4),
          ),

          const SizedBox(height: 14),

          // Account information
          Row(
            children: [
              Expanded(
                child: _buildHeaderInfo(
                  label: "CUSTOMER ID",
                  value: loan.custNo,
                ),
              ),

              Container(
                width: 1,
                height: 32,
                color: const Color(0xFFE9EBF0),
              ),

              Expanded(
                child: _buildHeaderInfo(
                  label: "ACCOUNT STATUS",
                  value: "Active",
                  valueColor: const Color(0xFF16834F),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderInfo({
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
              color: Color(0xFF9299A8),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: valueColor ?? const Color(0xFF303746),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutstandingCard() {
    final loan = widget.integratedLoanDetailModel;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE7E9EF),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 13),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF5E8),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 19,
                    color: Color(0xFFE39A27),
                  ),
                ),

                const SizedBox(width: 10),

                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Outstanding Balance",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF171A24),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        "Remaining loan balance",
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF8B92A1),
                        ),
                      ),
                    ],
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7E8),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.circle,
                        size: 5,
                        color: Color(0xFFE39A27),
                      ),
                      SizedBox(width: 4),
                      Text(
                        "Due",
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFD28717),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(
            height: 1,
            thickness: 1,
            color: Color(0xFFF0F1F4),
          ),

          // Main amount
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 13, 16, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Expanded(
                  child: Text(
                    "TOTAL OUTSTANDING",
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                      color: Color(0xFF9299A8),
                    ),
                  ),
                ),

                Text(
                  "₹ ${formatAmount(totalOutstanding.toStringAsFixed(2))}",
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.7,
                    color: Color(0xFF171A24),
                  ),
                ),
              ],
            ),
          ),

          // Breakdown
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 11,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFFFAFAFC),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildCompactAmount(
                    "Principal",
                    formatAmount(
                      loan.principalAmountBalance.toStringAsFixed(2),
                    ),
                  ),
                ),

                _buildVerticalDivider(),

                Expanded(
                  child: _buildCompactAmount(
                    "Interest",
                    formatAmount(
                      loan.interestAmountBalance.toStringAsFixed(2),
                    ),
                  ),
                ),

                _buildVerticalDivider(),

                Expanded(
                  child: _buildCompactAmount(
                    "Penalty",
                    formatAmount(
                      loan.penalInterestAmountBalance.toStringAsFixed(2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactAmount(
      String label,
      String value,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w500,
            color: Color(0xFF8B92A1),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          "₹ $value",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Color(0xFF303746),
          ),
        ),
      ],
    );
  }


 // Widget _buildOutstandingMiniItem( String label, String value, { bool isWarning = false, }) { return Column( mainAxisSize: MainAxisSize.min, children: [ Text( label, style: const TextStyle( fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF8A93A5), ), ), const SizedBox(height: 5), Text( value, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: TextStyle( fontSize: 13, fontWeight: FontWeight.w700, color: isWarning ? const Color(0xFFD48816) : const Color(0xFF30394A), ), ), ], ); }

  Widget _buildVerticalDivider() {
    return Container(
      height: 28,
      width: 1,
      margin:
      const EdgeInsets.symmetric(horizontal: 10),
      color:
      Colors.white.withValues(alpha: 0.12),
    );
  }

  // ============================================================
  // PAYMENT BREAKDOWN
  // ============================================================
  Widget _buildPaymentBreakdown() {
    final loan = widget.integratedLoanDetailModel;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE7E9EF),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: home1.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.receipt_long_outlined,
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
                      "Payment Breakdown",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF171A24),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      "Received and remaining amounts",
                      style: TextStyle(
                        fontSize: 10,
                        color: Color(0xFF8B92A1),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 17),

          // Column headings
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FC),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    "COMPONENT",
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                      color: Color(0xFF9299A8),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    "RECEIVED",
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                      color: Color(0xFF9299A8),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    "OUTSTANDING",
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                      color: Color(0xFF9299A8),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // Principal
          _buildPaymentRow(
            title: "Principal",
            icon: Icons.payments_outlined,
            received: formatAmount(
              loan.principalAmountReceived.toString(),
            ),
            outstanding: formatAmount(
              loan.principalAmountBalance.toString(),
            ),
          ),

          _buildPaymentDivider(),

          // Interest
          _buildPaymentRow(
            title: "Interest",
            icon: Icons.percent_rounded,
            received: formatAmount(
              loan.interestAmountReceived.toString(),
            ),
            outstanding: formatAmount(
              loan.interestAmountBalance.toString(),
            ),
          ),

          _buildPaymentDivider(),

          // Penal Interest
          _buildPaymentRow(
            title: "Penal Interest",
            icon: Icons.warning_amber_rounded,
            received: formatAmount(
              loan.penalInterestAmountReceived.toString(),
            ),
            outstanding: formatAmount(
              loan.penalInterestAmountBalance.toString(),
            ),
            isWarning: true,
          ),
        ],
      ),
    );
  }
  Widget _buildPaymentRow({
    required String title,
    required IconData icon,
    required String received,
    required String outstanding,
    bool isWarning = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 4,
        vertical: 11,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 17,
                  color: isWarning
                      ? const Color(0xFFE39A27)
                      : const Color(0xFF697386),
                ),

                const SizedBox(width: 8),

                Flexible(
                  child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF303746),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Text(
              "₹ $received",
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF4B5565),
              ),
            ),
          ),

          Expanded(
            child: Text(
              "₹ $outstanding",
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isWarning
                    ? const Color(0xFFD28717)
                    : const Color(0xFF171A24),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 4),
      child: Divider(
        height: 1,
        thickness: 1,
        color: Color(0xFFF0F1F4),
      ),
    );
  }

  Widget _buildSectionTitle({
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF172033),
          ),
        ),

        const SizedBox(height: 3),

        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF8A94A6),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // LOAN INFORMATION
  // ============================================================
  Widget _buildLoanInformation() {
    final loan = widget.integratedLoanDetailModel;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE7E9EF),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: home1.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.description_outlined,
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
                        "Loan Information",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF171A24),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        "Details of this loan",
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF8B92A1),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(
            height: 1,
            thickness: 1,
            color: Color(0xFFF0F1F4),
          ),

          // Loan Amount
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 15),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "LOAN AMOUNT",
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: Color(0xFF9299A8),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Sanctioned amount",
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF8B92A1),
                        ),
                      ),
                    ],
                  ),
                ),

                Text(
                  "₹ ${formatAmount(loan.loanAmount)}",
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: Color(0xFF171A24),
                  ),
                ),
              ],
            ),
          ),

          // Information area
          Container(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 15),
            decoration: const BoxDecoration(
              color: Color(0xFFFAFAFC),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildLoanInfoItem(
                        label: "Loan Number",
                        value: loan.loanNumber,
                      ),
                    ),
                    const SizedBox(width: 30),
                    Expanded(
                      child: _buildLoanInfoItem(
                        label: "Loan Type",
                        value: loan.loanType,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: _buildLoanInfoItem(
                        label: "Loan Date",
                        value: loan.loanDate,
                      ),
                    ),
                    const SizedBox(width: 30),
                    Expanded(
                      child: _buildLoanInfoItem(
                        label: "Loan Period",
                        value: loan.loanPeriod,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: _buildLoanInfoItem(
                        label: "Interest Rate",
                        value: loan.loanInterest,
                      ),
                    ),
                    const Expanded(
                      child: SizedBox(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoanInfoItem({
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 8,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: Color(0xFF9299A8),
          ),
        ),

        const SizedBox(height: 4),

        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF303746),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethod({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isPrimary = false,
    bool isCash = false,
  }) {
    final Color accentColor = isCash
        ? const Color(0xFFE18A00)
        : home1;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            color: isPrimary
                ? home1.withValues(alpha: 0.045)
                : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isPrimary
                  ? home1.withValues(alpha: 0.55)
                  : const Color(0xFFE5E8EE),
              width: isPrimary ? 1.2 : 1,
            ),
          ),
          child: Row(
            children: [
              // Payment icon
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isPrimary
                      ? home1.withValues(alpha: 0.10)
                      : isCash
                      ? const Color(0xFFFFF5E8)
                      : const Color(0xFFF1F4FA),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  size: 21,
                  color: accentColor,
                ),
              ),

              const SizedBox(width: 12),

              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF171A24),
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF7D8696),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              // Selection indicator
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isPrimary
                      ? home1
                      : Colors.transparent,
                  border: Border.all(
                    color: isPrimary
                        ? home1
                        : const Color(0xFFC9CED8),
                    width: 1.5,
                  ),
                ),
                child: isPrimary
                    ? const Icon(
                  Icons.check_rounded,
                  size: 14,
                  color: Colors.white,
                )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // AMOUNT SHEET
  // ============================================================
  void _showAmountSheet({
    required String title,
    required String buttonText,
    required String method,
  }) {
    resetCollectionAmount();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(
              20,
              10,
              20,
              20,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(22),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD9DEE7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 18),

                // Header
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF172033),
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            "Enter the amount to collect",
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF7A8496),
                            ),
                          ),
                        ],
                      ),
                    ),

                    InkWell(
                      onTap: () {
                        Navigator.pop(sheetContext);
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: Color(0xFF697386),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Amount input
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 18,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFE4E7EC),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "AMOUNT TO COLLECT",
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: Color(0xFF8A93A3),
                        ),
                      ),

                      const SizedBox(height: 8),

                      IntrinsicWidth(
                        child: TextField(
                          inputFormatters: [
                            FilteringTextInputFormatter.deny(
                              RegExp(r'^0'),
                            ),
                          ],
                          controller: editAmountController,
                          autofocus: true,
                          textAlign: TextAlign.center,
                          keyboardType:
                          const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF172033),
                          ),
                          decoration: const InputDecoration(
                            prefixText: "₹ ",
                            prefixStyle: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                              color: home1,
                            ),
                            hintText: "0.00",
                            hintStyle: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFC5CBD5),
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Outstanding reference
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F8FA),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 17,
                        color: Color(0xFF7A8496),
                      ),

                      const SizedBox(width: 8),

                      const Expanded(
                        child: Text(
                          "Outstanding amount",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF697386),
                          ),
                        ),
                      ),

                      Text(
                        "₹ ${formatAmount(formattedOutstanding)}",
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF172033),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Divider
                const Divider(
                  height: 1,
                  color: Color(0xFFE8EBF0),
                ),

                const SizedBox(height: 16),

                // Continue button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      final amount = double.tryParse(
                        editAmountController.text.trim(),
                      );

                      if (amount == null || amount <= 0) {
                        showAlertDialog(
                          "Please enter a valid collection amount.",
                          context,
                        );
                        return;
                      }

                      if (amount > totalOutstanding) {
                        showAlertDialog(
                          "Collection amount cannot exceed the outstanding amount.",
                          context,
                        );
                        return;
                      }

                      Navigator.pop(sheetContext);

                      if (method == "QR") {
                        _processQrPayment();
                      } else if (method == "Link") {
                        _processLinkPayment();
                      } else {
                        paymentConfirmation(
                          context,
                          widget
                              .ecollectMerchantModelData
                              .eCollectMerchantName!,
                          widget
                              .integratedLoanDetailModel
                              .loanNumber,
                          widget
                              .integratedLoanDetailModel
                              .custNo,
                          editAmountController.text,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: home1,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      buttonText,
                      style: const TextStyle(
                        fontSize: 13,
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


  // ============================================================
  // PAYMENT REQUEST
  // ============================================================

  QrPaymentRequestModel _createPaymentRequest({
    required String collectionType,
  })
  {
    final merchant =
        widget.ecollectMerchantModelData;

    final loan =
        widget.integratedLoanDetailModel;

    return QrPaymentRequestModel(
      agentDetails: AgentDetails(
        agentName:
        merchant.eCollectMerchantName!,
        agentId:
        merchant.eCollectAgentId!,
        agentOrginId:
        merchant.eCollectAgentOriginId!,
        agentPhone:
        merchant.eCollectAgentNumber!,
        agentEmail:
        merchant.eCollectAgentEmail!,
        agentBranch: int.parse(
          merchant.eCollectAgentBranchCode!,
        ),
      ),

      customerDetails: CustomerDetails(
        customerName: loan.name,
        customerPhone:
        merchant.eCollectAgentNumber!,
        customerAccno: loan.loanNumber,
        customerId: loan.custNo,
        customerEmail:
        merchant.eCollectAgentEmail!,
      ),

      collectionType: collectionType,

      amount: double.parse(
        editAmountController.text,
      ),

      note: "Payment for Order",

      qrSource: "MOB",

      source: "COLLECTION",

      merchantId: int.parse(
        merchant.eCollectAgentMerchantID!,
      ),
    );
  }

  // ============================================================
  // QR PAYMENT
  // ============================================================

  void _processQrPayment() {
    setState(() {
      selectedMethod = "QR";
    });

    final merchant =
        widget.ecollectMerchantModelData;

    context.read<PaymentBloc>().add(
      QrPaymentEvent(
        _createPaymentRequest(
          collectionType: "LOAN",
        ),
        merchant.eCollectToken!,
      ),
    );
  }

  // ============================================================
  // LINK PAYMENT
  // ============================================================

  void _processLinkPayment() {
    setState(() {
      selectedMethod = "Link";
    });

    final merchant =
        widget.ecollectMerchantModelData;

    context.read<PaymentBloc>().add(
      LinkPaymentEvent(
        _createPaymentRequest(
          collectionType:
          merchant.eCollectCollectionType!,
        ),
        merchant.eCollectToken!,
      ),
    );
  }

  // ============================================================
  // CASH CONFIRMATION
  // ============================================================

  Future<bool> paymentConfirmation(
      BuildContext context,
      String name,
      String accNo,
      String custId,
      String amt,
      ) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
              BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0F0),
                    borderRadius:
                    BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.payments_outlined,
                    color: Color(0xFFD64545),
                    size: 32,
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  "Confirm Cash Collection",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: home1,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  "Please verify the amount before recording this cash collection.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF697386),
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 20),

                Container(
                  width: double.infinity,
                  padding:
                  const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color:
                    const Color(0xFFF7F8FA),
                    borderRadius:
                    BorderRadius.circular(12),
                    border: Border.all(
                      color:
                      const Color(0xFFE2E6ED),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "COLLECTION AMOUNT",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight:
                          FontWeight.w700,
                          color:
                          Color(0xFF8A94A6),
                          letterSpacing: 0.6,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        "₹ ${double.tryParse(amt)?.toStringAsFixed(2) ?? amt}",
                        style:
                        const TextStyle(
                          fontSize: 25,
                          fontWeight:
                          FontWeight.w800,
                          color:
                          Color(0xFF172033),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                Row(
                  children: [
                    Expanded(
                      child:
                      OutlinedButton(
                        onPressed: () {
                          Navigator.pop(
                            dialogContext,
                            false,
                          );
                        },
                        style:
                        OutlinedButton
                            .styleFrom(
                          minimumSize:
                          const Size.fromHeight(
                              48),
                          side:
                          const BorderSide(
                            color:
                            home1,
                          ),
                          shape:
                          RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius
                                .circular(11),
                          ),
                        ),
                        child:
                        const Text(
                          "Cancel",
                          style:
                          TextStyle(
                            color:
                            home1,
                            fontWeight:
                            FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            selectedMethod =
                            "Cash";
                          });

                          Navigator.pop(
                            dialogContext,
                          );

                          _processCashPayment();
                        },
                        style:
                        ElevatedButton
                            .styleFrom(
                          backgroundColor:
                          home1,
                          foregroundColor:
                          Colors.white,
                          elevation: 0,
                          minimumSize:
                          const Size.fromHeight(
                              48),
                          shape:
                          RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius
                                .circular(11),
                          ),
                        ),
                        child:
                        const Text(
                          "Confirm",
                          style:
                          TextStyle(
                            fontWeight:
                            FontWeight.w700,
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
    ) ??
        false;
  }

  // ============================================================
  // CASH PAYMENT
  // ============================================================

  void _processCashPayment() {
    final merchant =
        widget.ecollectMerchantModelData;

    context.read<PaymentBloc>().add(
      CashPaymentEvent(
        _createPaymentRequest(
          collectionType:
          merchant.eCollectCollectionType!,
        ),
        merchant.eCollectToken!,
      ),
    );
  }

  // ============================================================
  // SUCCESS DIALOG
  // ============================================================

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
                         "₹ ${editAmountController.text}",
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
                                foregroundColor:
                                const Color(0xFF3157D5),
                                minimumSize:
                                const Size.fromHeight(48),
                                side: const BorderSide(
                                  color: Color(0xFFD5DAE3),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(12),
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
                                backgroundColor:
                                const Color(0xFF3157D5),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                minimumSize:
                                const Size.fromHeight(48),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(12),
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
                    color: valueColor ??
                        const Color(0xFF172033),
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


  // ============================================================
  // DATE / TIME
  // ============================================================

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

  // ============================================================
  // TRANSACTION HISTORY
  // ============================================================

  void getHistoryData(String? message) {
    debugPrint(
      "Printing: ${message ?? ''}",
    );

    context.read<PaymentTransactionBloc>().add(
      GetTransactionByMerchant(
        widget
            .ecollectMerchantModelData
            .eCollectAgentMerchantID!,
        widget.ecollectMerchantModelData.eCollectAgentId!,
        widget
            .ecollectMerchantModelData
            .eCollectToken!,
      ),
    );
  }

  // ============================================================
  // COLOR PALETTE
  // ============================================================

  Future<void> createColorPallet(
      String imageStr,
      ) async {
    final ImageProvider imageProvider =
    AssetImage(imageStr);

    final PaletteGeneratorMaster
    paletteGenerator =
    await PaletteGeneratorMaster
        .fromImageProvider(
      imageProvider,
      maximumColorCount: 16,
      generateHarmony: true,
    );

    if (!mounted) return;

    setState(() {
      dominantColor =
          paletteGenerator
              .dominantColor
              ?.color;
    });

    if (utl.printStatementStatus) {
      debugPrint(
        "dominantColor = $dominantColor",
      );
    }
  }
}
/*class _IntegratedLoanDetailState extends State<IntegratedLoanDetail> {
  String? paymentSessionId;
  String selectedMethod = "";
  TextEditingController editAmountController = TextEditingController();
  Color? dominantColor;
  String? paymentOrderID;
  @override
  void initState() {
    super.initState();
    loadSharedPrefs();
    createColorPallet("assets/images/person.png");
    editAmountController.text = (widget.integratedLoanDetailModel.principalAmountBalance +
            widget.integratedLoanDetailModel.interestAmountBalance +
            widget.integratedLoanDetailModel.penalInterestAmountBalance)
        .toString();
  }

  void validateInput() {
    if (editAmountController.text.isEmpty) return;
    final value = double.parse(editAmountController.text);
    if (value > int.parse(widget.integratedLoanDetailModel.loanAmount)) {
      editAmountController.text = widget.integratedLoanDetailModel.loanAmount.toString();
      editAmountController.selection = TextSelection.fromPosition(
          TextPosition(offset: editAmountController.text.length));
    }
  }

  @override
  void dispose() {
    editAmountController.dispose();
    editAmountController.removeListener(validateInput);
    super.dispose();
  }

   void loadSharedPrefs()  {
    editAmountController.addListener(validateInput);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: AppBar(
          title: const Text(
            textAlign: TextAlign.center,
            "LOAN DETAILS",
            style: TextStyle(color: home1, fontWeight: FontWeight.w700),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              _buildHeaderCard(),
              const SizedBox(height: 20),
              _buildLoanDetailsCard(),
              const SizedBox(height: 24),

              // Modern Card Container for Amount Sections
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildModernAmountSection(
                      title: "Principal Amount",
                      received: widget.integratedLoanDetailModel.principalAmountReceived.toString(),
                      balance: widget.integratedLoanDetailModel.principalAmountBalance.toString(),
                      overdue: widget.integratedLoanDetailModel.principalAmountOverdue.toString(),
                      current: widget.integratedLoanDetailModel.principalAmountReceipt.toString(),
                      icon: Icons.account_balance_wallet_rounded,
                      color: const Color(0xFF4361EE),
                    ),
                    _buildSectionDivider(),
                    _buildModernAmountSection(
                      title: "Interest",
                      received: widget.integratedLoanDetailModel.interestAmountReceived.toString(),
                      balance: widget.integratedLoanDetailModel.interestAmountBalance.toString(),
                      overdue: widget.integratedLoanDetailModel.interestAmountOverdue.toString(),
                      current: widget.integratedLoanDetailModel.interestAmountReceipt.toString(),
                      icon: Icons.trending_up_rounded,
                      color: const Color(0xFFE76F51),
                    ),
                    _buildSectionDivider(),
                    _buildModernAmountSection(
                      title: "Penal Interest",
                      received: widget.integratedLoanDetailModel.penalInterestAmountReceived.toString(),
                      balance: widget.integratedLoanDetailModel.penalInterestAmountBalance.toString(),
                      overdue: widget.integratedLoanDetailModel.penalInterestAmountOverdue.toString(),
                      current: widget.integratedLoanDetailModel.penalInterestAmountReceipt.toString(),
                      icon: Icons.warning_amber_rounded,
                      color: const Color(0xFFE63946),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Modern Button Row
              Row(
                children: [
                  Expanded(
                    child: _buildModernButton(
                      text: "QR",
                      icon: Icons.qr_code,
                      onPressed: () {
                        showModalBottomSheet(
                          isScrollControlled: true,
                          context: context,
                          builder: (BuildContext context) {
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom:
                                    MediaQuery.of(context).viewInsets.bottom,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(30),
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          "QR Amount",
                                          style: TextStyle(
                                            color: Color(0xFF4361EE),
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () {
                                            Navigator.pop(context);
                                            editAmountController.text =
                                                widget.integratedLoanDetailModel.loanAmount.toString();
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade100,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.close,
                                              size: 20,
                                              color: Color(0xFF64748B),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),
                                    TextField(
                                      keyboardType: TextInputType.number,
                                      controller: editAmountController,
                                      decoration: InputDecoration(
                                        prefixIcon: const Icon(
                                          Icons.currency_rupee,
                                          color: Color(0xFF4361EE),
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          borderSide: BorderSide(
                                              color: Colors.grey.shade300),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          borderSide: BorderSide(
                                              color: Colors.grey.shade300),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          borderSide: const BorderSide(
                                              color: Color(0xFF4361EE),
                                              width: 2),
                                        ),
                                        labelText: "Enter collection amount",
                                        labelStyle: TextStyle(
                                            color: Colors.grey.shade600),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: () {
                                          setState(() {
                                            selectedMethod = "QR";
                                          });
                                          context.read<PaymentBloc>().add(QrPaymentEvent(
                                              QrPaymentRequestModel(
                                                  agentDetails: AgentDetails(
                                                      agentName:
                                                          widget.ecollectMerchantModelData.eCollectMerchantName!,
                                                      agentId: widget.ecollectMerchantModelData.eCollectAgentId!,
                                                      agentOrginId:
                                                      widget.ecollectMerchantModelData.eCollectAgentOriginId!,
                                                      agentPhone:
                                                      widget.ecollectMerchantModelData.eCollectAgentNumber!,
                                                      agentEmail:
                                                      widget.ecollectMerchantModelData.eCollectAgentEmail!,
                                                      agentBranch: int.parse(
                                                          widget.ecollectMerchantModelData.eCollectAgentBranchCode!)),
                                                  customerDetails: CustomerDetails(
                                                      customerName: widget.integratedLoanDetailModel.name,
                                                      customerPhone:
                                                      widget.ecollectMerchantModelData.eCollectAgentNumber!,
                                                      customerAccno:
                                                          widget.integratedLoanDetailModel.loanNumber,
                                                      customerId: widget.integratedLoanDetailModel.custNo,
                                                      customerEmail:
                                                      widget.ecollectMerchantModelData. eCollectAgentEmail!),
                                                  collectionType: "LOAN",
                                                  amount: double.parse(
                                                      editAmountController
                                                          .text),
                                                  note: 'Payment for Order',
                                                  qrSource: 'MOB',
                                                  source: 'COLLECTION',
                                                  merchantId: int.parse(
                                                      widget.ecollectMerchantModelData.eCollectAgentMerchantID!)),
                                              widget.ecollectMerchantModelData.eCollectToken!));

                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: home1,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 14),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(16),
                                          ),
                                        ),
                                        child: const Text(
                                          "Generate Payment QR",
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                      isOutlined: false,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildModernButton(
                      text: "Link",
                      icon: Icons.link,
                      onPressed: () {
                        showModalBottomSheet(
                          isScrollControlled: true,
                          context: context,
                          builder: (BuildContext context) {
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom:
                                    MediaQuery.of(context).viewInsets.bottom,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(30),
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          "Link Amount",
                                          style: TextStyle(
                                            color: Color(0xFF4361EE),
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () {
                                            Navigator.pop(context);
                                            editAmountController.text =
                                                widget.integratedLoanDetailModel.loanAmount.toString();
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade100,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.close,
                                              size: 20,
                                              color: Color(0xFF64748B),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),
                                    TextField(
                                      keyboardType: TextInputType.number,
                                      controller: editAmountController,
                                      decoration: InputDecoration(
                                        prefixIcon: const Icon(
                                          Icons.currency_rupee,
                                          color: Color(0xFF4361EE),
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          borderSide: BorderSide(
                                              color: Colors.grey.shade300),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          borderSide: BorderSide(
                                              color: Colors.grey.shade300),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          borderSide: const BorderSide(
                                              color: Color(0xFF4361EE),
                                              width: 2),
                                        ),
                                        labelText: "Enter collection amount",
                                        labelStyle: TextStyle(
                                            color: Colors.grey.shade600),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: () {
                                          setState(() {
                                            selectedMethod = "Link";
                                          });
                                          context.read<PaymentBloc>().add(LinkPaymentEvent(
                                              QrPaymentRequestModel(
                                                  agentDetails: AgentDetails(
                                                      agentName:
                                                      widget.ecollectMerchantModelData.eCollectMerchantName!,
                                                      agentId:widget.ecollectMerchantModelData. eCollectAgentId!,
                                                      agentOrginId:
                                                      widget.ecollectMerchantModelData.eCollectAgentOriginId!,
                                                      agentPhone:
                                                      widget.ecollectMerchantModelData.eCollectAgentNumber!,
                                                      agentEmail:
                                                      widget.ecollectMerchantModelData.eCollectAgentEmail!,
                                                      agentBranch: int.parse(
                                                          widget.ecollectMerchantModelData.eCollectAgentBranchCode!)),
                                                  customerDetails: CustomerDetails(
                                                      customerName: widget.integratedLoanDetailModel.name,
                                                      customerPhone:
                                                      widget.ecollectMerchantModelData. eCollectAgentNumber!,
                                                      customerAccno:
                                                          widget.integratedLoanDetailModel.loanNumber,
                                                      customerId: widget.integratedLoanDetailModel.custNo,
                                                      customerEmail:
                                                      widget.ecollectMerchantModelData.eCollectAgentEmail!),
                                                  collectionType:
                                                  widget.ecollectMerchantModelData.eCollectCollectionType!,
                                                  amount: double.parse(
                                                      editAmountController
                                                          .text),
                                                  note: 'Payment for Order',
                                                  qrSource: 'MOB',
                                                  source: 'COLLECTION',
                                                  merchantId: int.parse(
                                                      widget.ecollectMerchantModelData. eCollectAgentMerchantID!)),
                                              widget.ecollectMerchantModelData.eCollectToken!));
                                          //merchantId:1)));
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: home1,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 14),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(16),
                                          ),
                                        ),
                                        child: const Text(
                                          "Send Payment Link",
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                      isOutlined: false,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildModernButton(
                      text: "Cash",
                      icon: Icons.money_rounded,
                      onPressed: () {
                        showModalBottomSheet(
                          isScrollControlled: true,
                          context: context,
                          builder: (BuildContext context) {
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom:
                                    MediaQuery.of(context).viewInsets.bottom,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(30),
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          "Collection Amount",
                                          style: TextStyle(
                                            color: Color(0xFF4361EE),
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () {
                                            Navigator.pop(context);
                                            editAmountController.text =
                                                widget.integratedLoanDetailModel.loanAmount.toString();
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade100,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.close,
                                              size: 20,
                                              color: Color(0xFF64748B),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),
                                    TextField(
                                      keyboardType: TextInputType.number,
                                      controller: editAmountController,
                                      decoration: InputDecoration(
                                        prefixIcon: const Icon(
                                          Icons.currency_rupee,
                                          color: Color(0xFF4361EE),
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          borderSide: BorderSide(
                                              color: Colors.grey.shade300),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          borderSide: BorderSide(
                                              color: Colors.grey.shade300),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          borderSide: const BorderSide(
                                              color: Color(0xFF4361EE),
                                              width: 2),
                                        ),
                                        labelText: "Enter collection amount",
                                        labelStyle: TextStyle(
                                            color: Colors.grey.shade600),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                          paymentConfirmation(
                                            context,
                                            widget.ecollectMerchantModelData.eCollectMerchantName!,
                                            widget.integratedLoanDetailModel.loanNumber,
                                            widget.integratedLoanDetailModel.custNo,
                                            editAmountController.text,
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: home1,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 14),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(16),
                                          ),
                                        ),
                                        child: const Text(
                                          "Confirm Collection",
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                      isOutlined: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
              ),
              MultiBlocListener(
                listeners: [
                  BlocListener<PaymentBloc, PaymentState>(
                    listener: (BuildContext context, PaymentState state) {
                      if (state is QrPaymentLoaderState) {
                        utl.showProgressDialog(context);
                      }
                      if (state is QrPaymentSuccessState) {
                        paymentOrderID = state.qrPaymentSuccess.paymentResponseSuccess.orderId;
                        Navigator.pop(context);

                        selectedMethod == "Link"
                            ? Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (BuildContext context) =>
                                    PaymentLinkRequestUi(
                                      customerMobileNumber: "",
                                      paymentLink: state.qrPaymentSuccess
                                          .paymentResponseSuccess.paymentUrl,
                                    )))
                            : Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => NewQrCodePage(
                              paymentSessionId: state.qrPaymentSuccess
                                  .paymentResponseSuccess.paymentUrl,
                              amount: editAmountController.text,
                              custName: "",
                              custPhone: "custNumber",
                              custId: "CustId", orderID: paymentOrderID!, merchantID:
                              widget.ecollectMerchantModelData.eCollectAgentMerchantID!,
                              token: widget.ecollectMerchantModelData.eCollectToken!,
                            ),
                          ),
                        );
                      } else if (state is QrPaymentFailState) {
                        Navigator.pop(context);
                        showAlertDialog(
                            state.qrPaymentFail.paymentFailResponse.message,
                            context);
                        // print(state.qrPaymentFail.paymentFailResponse.message);
                      } else if (state is CashPaymentSuccessState) {
                        paymentOrderID = state.cashPaymentSuccess.cashPaymentSuccessResponse.transactionId;
                        Navigator.pop(context);
                      _showSuccessMessage(state.cashPaymentSuccess.cashPaymentSuccessResponse.message);
                        // print(state.cashPaymentSuccess.cashPaymentSuccessResponse.message);
                      } else if (state is CashPaymentFailState) {
                        Navigator.pop(context);
                        Navigator.pop(context);
                        showAlertDialog(state.cashPaymentFail.payemtError, context);
                        //print(state.cashPaymentFail.payemtError);
                      }
                    },
                    child: SizedBox(),
                  ),

                  BlocListener<PaymentTransactionBloc, TransactionState>
                    (listener: (BuildContext context, TransactionState state) {
                    if (state is TransactionReportSuccessState) {
                      final rawData = state.transactionSuccessModel.transactionOkReport.data;

                      for (var orderid in rawData){
                        if(orderid.paymentGatewayTransactionId.contains(paymentOrderID!)){

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EcollectTransactionDetail(
                                paymentTransaction: PaymentTransaction(
                                  id: orderid.id,
                                  orderId: orderid.orderId,
                                  transactionId: orderid.transactionId,
                                  paymentGatewayTransactionId:
                                  orderid.paymentGatewayTransactionId,
                                  amount: orderid.amount,
                                  currency: orderid.currency,
                                  description: orderid.description,
                                  customerName: orderid.customerName,
                                  customerEmail: orderid.customerEmail,
                                  customerPhone: orderid.customerPhone,
                                  paymentMode: orderid.paymentMode,
                                  paymentChannel: orderid.paymentChannel,
                                  status: orderid.status,
                                  responseCode: orderid.responseCode,
                                  responseMessage: orderid.responseMessage,
                                  createdAt: orderid.createdAt,
                                  completedAt: orderid.completedAt,
                                  merchantId: orderid.merchantId,
                                  merchantName: orderid.merchantName,
                                ),
                              ),
                            ),
                          );
                        }
                      }
                    }
                  },)
                ],
                child: Text("")
              ),
            ],
          ),
        ));
  }

  Widget _buildSectionDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Divider(
        height: 1,
        thickness: 1,
        color: Colors.grey.shade100,
      ),
    );
  }

  Widget _buildModernAmountSection({
    required String title,
    required String received,
    required String balance,
    required String overdue,
    required String current,
    required IconData icon,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  size: 19,
                  color: color,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 2 x 2 Grid
          Row(
            children: [
              Expanded(
                child: _buildAmountItem(
                  label: "Received",
                  value: received,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildAmountItem(
                  label: "Balance",
                  value: balance,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: _buildAmountItem(
                  label: "Overdue",
                  value: overdue,
                  isOverdue: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildAmountItem(
                  label: "Current Receipt",
                  value: current,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAmountItem({
    required String label,
    required String value,
    bool isOverdue = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: isOverdue
            ? const Color(0xFFE63946).withValues(alpha: 0.05)
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isOverdue
              ? const Color(0xFFE63946).withValues(alpha: 0.12)
              : Colors.grey.shade100,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: isOverdue ? const Color(0xFFE63946) : Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isOverdue ? const Color(0xFFE63946) : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _modernCardDecoration() {
    return BoxDecoration(
      // color: dominantColor?.withAlpha(150),
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.black12,
          blurRadius: 3,
          offset: const Offset(0, 2),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.02),
          blurRadius: 20,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }


  Future<void> createColorPallet(String imageStr) async {
    final ImageProvider imageProvider = AssetImage(imageStr);
    final PaletteGeneratorMaster paletteGenerator =
        await PaletteGeneratorMaster.fromImageProvider(
      imageProvider,
      maximumColorCount: 16,
      generateHarmony: true, // Generate color harmony
    );
    setState(() {
      dominantColor = paletteGenerator.dominantColor?.color;
    });
    if (utl.printStatementStatus) {
      print("dominantColor = $dominantColor");
    }

    //final Color? vibrantColor = paletteGenerator.vibrantColor?.color;
    // final Color? mutedColor = paletteGenerator.mutedColor?.color;
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _modernCardDecoration(),
      child: Row(
        children: [
          // Modern Avatar with gradient background
          LongPressImagePreview(
            imageProvider: AssetImage("assets/images/ecollect_white.png"),
            child: Container(
              decoration: BoxDecoration(
                //  color: dominantColor,
                color: Colors.white,
                borderRadius: BorderRadius.circular(100),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(5.0),
                child: CircleAvatar(
                  radius: 40,
                  backgroundImage: AssetImage("assets/images/ecollect_white.png"),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.integratedLoanDetailModel.name,
                        style: const TextStyle(
                          overflow: TextOverflow.ellipsis,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                          letterSpacing: -0.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    *//* Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha:0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            size: 12,
                            color: const Color(0xFF10B981),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "Active",
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF10B981),
                            ),
                          ),
                        ],
                      ),
                    ),*//*
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4361EE).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.badge_rounded,
                        size: 14,
                        color: Color(0xFF4361EE),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "Customer ID: ${widget.integratedLoanDetailModel.custNo}",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
                Divider(
                  color: Colors.grey.shade200,
                ),
                Row(
                  children: [
                    InkWell(
                      onTap: () {
                        utl.openGoogleMaps(
                            9.992079734802246, 76.27655792236328);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 12,
                              color: Colors.blue,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "View Customer Location",
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoanDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Loan Details",
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: home2,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.8,
            children: [
              _buildDetailItem(
                Icons.date_range,
                "Loan Date",
                widget.integratedLoanDetailModel.loanDate,
              ),
              _buildDetailItem(
                Icons.currency_rupee,
                "Loan Amount",
                widget.integratedLoanDetailModel.loanAmount,
              ),
              _buildDetailItem(
                Icons.numbers,
                "Loan Number",
                widget.integratedLoanDetailModel.loanNumber,
              ),
              _buildDetailItem(
                Icons.account_balance_wallet,
                "Loan Type",
                widget.integratedLoanDetailModel.loanType,
              ),
              _buildDetailItem(
                Icons.schedule,
                "Loan Period",
                widget.integratedLoanDetailModel.loanPeriod,
              ),
              _buildDetailItem(
                Icons.percent,
                "Interest",
                widget.integratedLoanDetailModel.loanInterest,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(
    IconData icon,
    String label,
    String value,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFFEA307B).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              icon,
              size: 17,
              color: const Color(0xFFEA307B),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.black54,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernButton({
    required String text,
    required IconData icon,
    required VoidCallback onPressed,
    required bool isOutlined,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isOutlined ? Colors.white : home1,
        foregroundColor: isOutlined ? home1 : Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: isOutlined ? BorderSide(color: home1) : BorderSide.none,
        ),
        elevation: isOutlined ? 0 : 2,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(
          color: Colors.black12,
          blurRadius: 3,
          offset: Offset(0, 2),
        ),
      ],
    );
  }

  Future<bool> paymentConfirmation(
    BuildContext context,
    String name,
    String accNo,
    String custId,
    String amt,
  ) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false, // Prevent closing by tapping outside
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Animated icon
                TweenAnimationBuilder(
                  duration: const Duration(milliseconds: 500),
                  tween: Tween<double>(begin: 0, end: 1),
                  builder: (context, value, child) {
                    return Transform.scale(scale: value, child: child);
                  },
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                Text(
                  "Payment Confirmation",
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "Do you wish to proceed with the payment ?",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 25),
                Row(
                  children: [
                    // Cancel button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context, false); // 🚫 User said NO
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: home1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: white,
                        ),
                        child: Text(
                          "No",
                          style: GoogleFonts.poppins(
                            color: home1,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),

                    // Confirm button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            selectedMethod = "Cash";
                          });
                          Navigator.pop(context);
                          context.read<PaymentBloc>().add(CashPaymentEvent(
                              QrPaymentRequestModel(
                                  agentDetails: AgentDetails(
                                      agentName: widget.ecollectMerchantModelData.eCollectMerchantName!,
                                      agentId: widget.ecollectMerchantModelData.eCollectAgentId!,
                                      agentOrginId: widget.ecollectMerchantModelData.eCollectAgentOriginId!,
                                      agentPhone: widget.ecollectMerchantModelData.eCollectAgentNumber!,
                                      agentEmail: widget.ecollectMerchantModelData.eCollectAgentEmail!,
                                      agentBranch:
                                          int.parse(widget.ecollectMerchantModelData.eCollectAgentBranchCode!)),
                                  customerDetails: CustomerDetails(
                                      customerName: widget.integratedLoanDetailModel.name,
                                      customerPhone: widget.ecollectMerchantModelData.eCollectAgentNumber!,
                                      customerAccno: widget.integratedLoanDetailModel.loanNumber,
                                      customerId: widget.integratedLoanDetailModel.custNo,
                                      customerEmail: widget.ecollectMerchantModelData.eCollectAgentEmail!),
                                  collectionType:widget.ecollectMerchantModelData. eCollectCollectionType!,
                                  amount:
                                      double.parse(editAmountController.text),
                                  note: 'Payment for Order',
                                  qrSource: 'MOB',
                                  source: 'COLLECTION',
                                  merchantId:
                                      int.parse(widget.ecollectMerchantModelData.eCollectAgentMerchantID!)),
                              widget.ecollectMerchantModelData.eCollectToken!));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        child: Text(
                          "Yes",
                          style: GoogleFonts.poppins(
                            color: white,
                            fontWeight: FontWeight.w500,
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
    ).then((value) => value ?? false); // default to false if dismissed
  }


  AlertDialog linkShareAlert(BuildContext context, bool status, String msg) {
    return AlertDialog(
      icon: status == true
          ? const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 30,
            )
          : const Icon(
              Icons.error,
              color: Colors.red,
              size: 30,
            ),
      alignment: Alignment.center,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10))),
      title: Center(
          child: status == true ? const Text("Success") : const Text("Error")),
      backgroundColor: Colors.white,
      content: SizedBox(
        height: 120,
        child: Column(
          children: [
            Text(
              msg,
              style: const TextStyle(
                  fontWeight: FontWeight.w300,
                  color: Colors.black,
                  fontSize: 15),
            ),
            const SizedBox(
              height: 30,
            ),
            ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: home1,
                    foregroundColor: Colors.white,
                    shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)))),
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text(" OK "))
          ],
        ),
      ),
    );
  }

  //==============================================================================
  void _showSuccessMessage(String? message) {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 500,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    children: [
                      SizedBox(
                        width: 90,
                        height: 70,
                        child: Image.asset(
                          'assets/images/ecollect_white.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Transaction Successful',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        message ??
                            'Your transaction has been completed successfully.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.grey.shade200,
                      ),
                    ),
                    child: Column(
                      children: [
                        _buildDetailRow(
                          'Transaction Status',
                          'Successful',
                          valueColor: Colors.green,
                        ),
                        const Divider(height: 20),
                        _buildDetailRow(
                          'Transaction Date',
                          _getCurrentDate(),
                        ),
                        const Divider(height: 20),
                        _buildDetailRow(
                          'Order ID',
                          paymentOrderID!,
                        ),
                        const Divider(height: 20),
                        _buildDetailRow(
                          'Transaction Time',
                          _getCurrentTime(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            getHistoryData(message);
                          },
                          icon: const Icon(
                            Icons.print_outlined,
                            size: 20,
                          ),
                          label: const Text(
                            'Print',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            side: BorderSide(
                              color: Colors.grey.shade400,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {

                            if (!mounted) return;
                            Navigator.of(context).pop();
                          },
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'OK',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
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
        );
      },
    );
  }
  Widget _buildDetailRow(
      String title,
      String value, {
        Color? valueColor,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: valueColor ?? Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );}
  String _getCurrentDate() {
    final now = DateTime.now();

    return '${now.day.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/'
        '${now.year}';
  }
  String _getCurrentTime() {
    final now = DateTime.now();

    return '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}';
  }
  void getHistoryData(String? message) {
    debugPrint('Printing: ${message ?? ''}');
    context.read<PaymentTransactionBloc>().add(GetTransactionByMerchant(widget.ecollectMerchantModelData.eCollectAgentMerchantID!,widget.ecollectMerchantModelData. eCollectToken!));
  }
//===============================================================================


}*/


/*  void _showSuccessMessage(String? message) {
    if (!mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          insetPadding:
          const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),
          child: Padding(
            padding:
            const EdgeInsets.fromLTRB(
              22,
              26,
              22,
              22,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF8F0),
                    borderRadius:
                    BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Color(0xFF159957),
                    size: 38,
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  "Transaction Successful",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF172033),
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  message ??
                      "Your transaction has been completed successfully.",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF697386),
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 22),

                Container(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color:
                    const Color(0xFFF7F8FA),
                    borderRadius:
                    BorderRadius.circular(12),
                    border: Border.all(
                      color:
                      const Color(0xFFE2E6ED),
                    ),
                  ),
                  child: Column(
                    children: [
                      _buildDetailRow(
                        "Transaction Status",
                        "Successful",
                        valueColor:
                        const Color(0xFF159957),
                      ),

                      const Divider(height: 18),

                      _buildDetailRow(
                        "Transaction Date",
                        _getCurrentDate(),
                      ),

                      const Divider(height: 18),

                      _buildDetailRow(
                        "Order ID",
                        paymentOrderID ?? "-",
                      ),

                      const Divider(height: 18),

                      _buildDetailRow(
                        "Transaction Time",
                        _getCurrentTime(),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          getHistoryData(message);
                        },
                        icon: const Icon(
                          Icons.print_outlined,
                          size: 18,
                        ),
                        label: const Text(
                          "Print",
                          style: TextStyle(
                            fontWeight:
                            FontWeight.w600,
                          ),
                        ),
                        style:
                        OutlinedButton.styleFrom(
                          minimumSize:
                          const Size.fromHeight(
                              48),
                          side: const BorderSide(
                            color:
                            Color(0xFFD5DAE3),
                          ),
                          shape:
                          RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(
                                10),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(
                            dialogContext,
                          ).pop();
                        },
                        style:
                        ElevatedButton.styleFrom(
                          backgroundColor:
                          const Color(
                              0xFF3157D5),
                          foregroundColor:
                          Colors.white,
                          elevation: 0,
                          minimumSize:
                          const Size.fromHeight(
                              48),
                          shape:
                          RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(
                                10),
                          ),
                        ),
                        child: const Text(
                          "Done",
                          style: TextStyle(
                            fontWeight:
                            FontWeight.w700,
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
  }*/

// ============================================================
// DETAIL ROW
// ============================================================

/*  Widget _buildDetailRow(
      String title,
      String value, {
        Color? valueColor,
      })
  {
    return Padding(
      padding:
      const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF697386),
              ),
            ),
          ),

          const SizedBox(width: 16),

          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: valueColor ??
                    const Color(0xFF172033),
              ),
            ),
          ),
        ],
      ),
    );
  }*/


// ============================================================
// OUTSTANDING CARD
// ============================================================
// ============================================================
// CUSTOMER HEADER
// ============================================================

// Widget _buildCustomerHeader() {
//   final loan = widget.integratedLoanDetailModel;
//
//   return Container(
//     width: double.infinity,
//     padding: const EdgeInsets.all(20),
//     decoration: BoxDecoration(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(20),
//       border: Border.all(
//         color: const Color(0xFFE9ECF2),
//       ),
//       boxShadow: [
//         BoxShadow(
//           color: Colors.black.withValues(alpha: 0.03),
//           blurRadius: 16,
//           offset: const Offset(0, 5),
//         ),
//       ],
//     ),
//     child: Column(
//       children: [
//         Row(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             // Avatar
//             Container(
//               width: 58,
//               height: 58,
//               decoration: BoxDecoration(
//                 color: home1.withValues(alpha: 0.3),
//                 borderRadius: BorderRadius.circular(17),
//               ),
//               child: const Icon(
//                 Icons.person_rounded,
//                 color: home1,
//                 size: 30,
//               ),
//             ),
//
//             const SizedBox(width: 14),
//
//             // Customer details
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     loan.name,
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                     style: const TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.w700,
//                       color: Color(0xFF172033),
//                       letterSpacing: -0.2,
//                     ),
//                   ),
//
//                   const SizedBox(height: 5),
//
//                   Row(
//                     children: [
//                       const Icon(
//                         Icons.badge_outlined,
//                         size: 14,
//                         color: Color(0xFF8A93A5),
//                       ),
//                       const SizedBox(width: 5),
//                       Flexible(
//                         child: Text(
//                           loan.custNo,
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                           style: const TextStyle(
//                             fontSize: 12,
//                             color: Color(0xFF697386),
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//
//             const SizedBox(width: 10),
//
//             // Status
//             Container(
//               padding: const EdgeInsets.symmetric(
//                 horizontal: 10,
//                 vertical: 7,
//               ),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFEAF8F0),
//                 borderRadius: BorderRadius.circular(20),
//                 border: Border.all(
//                   color: const Color(0xFFD4F0DF),
//                 ),
//               ),
//               child: const Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(
//                     Icons.check_circle_rounded,
//                     size: 14,
//                     color: Color(0xFF159957),
//                   ),
//                   SizedBox(width: 5),
//                   Text(
//                     "Active",
//                     style: TextStyle(
//                       fontSize: 10,
//                       fontWeight: FontWeight.w700,
//                       color: Color(0xFF159957),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//
//         const SizedBox(height: 18),
//
//         // Customer ID strip
//         Container(
//           width: double.infinity,
//           padding: const EdgeInsets.symmetric(
//             horizontal: 13,
//             vertical: 11,
//           ),
//           decoration: BoxDecoration(
//             color: const Color(0xFFF8F9FC),
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: Row(
//             children: [
//               const Text(
//                 "CUSTOMER ID",
//                 style: TextStyle(
//                   fontSize: 9,
//                   fontWeight: FontWeight.w700,
//                   letterSpacing: 0.7,
//                   color: Color(0xFF8A93A5),
//                 ),
//               ),
//               const Spacer(),
//               Flexible(
//                 child: Text(
//                   loan.custNo,
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: const TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w700,
//                     color: Color(0xFF30394A),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     ),
//   );
// }
/* Widget _buildOutstandingCard() {
    final loan = widget.integratedLoanDetailModel;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE9ECF2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4E5),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 20,
                  color: Color(0xFFE59A23),
                ),
              ),

              const SizedBox(width: 11),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Total Outstanding",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF172033),
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      "Current amount payable",
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF8A93A5),
                      ),
                    ),
                  ],
                ),
              ),

              // Due indicator
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4E5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 6,
                      color: Color(0xFFE59A23),
                    ),
                    SizedBox(width: 5),
                    Text(
                      "Due",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFD48816),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Outstanding amount
          Text(
            "₹ ${formatAmount(totalOutstanding.toStringAsFixed(2))}",
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
              color: Color(0xFF172033),
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            "Total amount remaining on this loan",
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFF8A93A5),
            ),
          ),

          const SizedBox(height: 20),

          // Breakdown
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FC),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildOutstandingMiniItem(
                    "Principal",
                    formatAmount(
                      loan.principalAmountBalance
                          .toStringAsFixed(2),
                    ),
                  ),
                ),

                _buildVerticalDivider(),

                Expanded(
                  child: _buildOutstandingMiniItem(
                    "Interest",
                    formatAmount(
                      loan.interestAmountBalance
                          .toStringAsFixed(2),
                    ),
                  ),
                ),

                _buildVerticalDivider(),

                Expanded(
                  child: _buildOutstandingMiniItem(
                    "Penal",
                    formatAmount(
                      loan.penalInterestAmountBalance
                          .toStringAsFixed(2),
                    ),

                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }*/
/* Widget _buildOutstandingCard() {
    final loan = widget.integratedLoanDetailModel;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE8EAF0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF5E8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 20,
                  color: Color(0xFFE39A27),
                ),
              ),

              const SizedBox(width: 11),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Outstanding Balance",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF171A24),
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      "Remaining balance on this loan",
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF8B92A1),
                      ),
                    ),
                  ],
                ),
              ),

              // Due status
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7E8),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 6,
                      color: Color(0xFFE39A27),
                    ),
                    SizedBox(width: 5),
                    Text(
                      "Due",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFD28717),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Amount
          Text(
            "₹ ${formatAmount(totalOutstanding.toStringAsFixed(2))}",
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
              color: Color(0xFF171A24),
            ),
          ),

          const SizedBox(height: 4),

          const Text(
            "Total outstanding amount",
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Color(0xFF8B92A1),
            ),
          ),

          const SizedBox(height: 20),

          // Breakdown
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 13,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFFAFAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFF0F1F4),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildOutstandingMiniItem(
                    "Principal",
                    formatAmount(
                      loan.principalAmountBalance
                          .toStringAsFixed(2),
                    ),
                  ),
                ),

                _buildVerticalDivider(),

                Expanded(
                  child: _buildOutstandingMiniItem(
                    "Interest",
                    formatAmount(
                      loan.interestAmountBalance
                          .toStringAsFixed(2),
                    ),
                  ),
                ),

                _buildVerticalDivider(),

                Expanded(
                  child: _buildOutstandingMiniItem(
                    "Penalty",
                    formatAmount(
                      loan.penalInterestAmountBalance
                          .toStringAsFixed(2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }*/
/*  void _showAmountSheet({
    required String title,
    required String buttonText,
    required String method,
  })
  {
    resetCollectionAmount();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext)
                .viewInsets
                .bottom,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(
              20,
              12,
              20,
              24,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(22),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD9DEE7),
                      borderRadius:
                      BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF172033),
                        ),
                      ),
                    ),

                    IconButton(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                      },
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Color(0xFF697386),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 4),

                const Text(
                  "Enter the amount you want to collect",
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF7A8496),
                  ),
                ),

                const SizedBox(height: 18),

                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F8FA),
                    borderRadius:
                    BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFE1E5EB),
                    ),
                  ),
                  child: TextField(
                    controller:
                    editAmountController,
                    keyboardType:
                    const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF172033),
                    ),
                    decoration:
                    const InputDecoration(
                      prefixIcon: Icon(
                        Icons.currency_rupee_rounded,
                        color: home1,
                      ),
                      hintText: "0.00",
                      border: InputBorder.none,
                      contentPadding:
                      EdgeInsets.symmetric(
                        vertical: 17,
                        horizontal: 10,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Outstanding amount",
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF7A8496),
                      ),
                    ),

                    Text(
                      "₹ ${formatAmount(formattedOutstanding)}",
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: home1,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      final amount =
                      double.tryParse(
                        editAmountController
                            .text
                            .trim(),
                      );

                      if (amount == null ||
                          amount <= 0) {
                        showAlertDialog(
                          "Please enter a valid collection amount.",
                          context,
                        );
                        return;
                      }

                      if (amount >
                          totalOutstanding) {
                        showAlertDialog(
                          "Collection amount cannot exceed the outstanding amount.",
                          context,
                        );
                        return;
                      }

                      Navigator.pop(sheetContext);

                      if (method == "QR") {
                        _processQrPayment();
                      } else if (method == "Link") {
                        _processLinkPayment();
                      } else {
                        paymentConfirmation(
                          context,
                          widget
                              .ecollectMerchantModelData
                              .eCollectMerchantName!,
                          widget
                              .integratedLoanDetailModel
                              .loanNumber,
                          widget
                              .integratedLoanDetailModel
                              .custNo,
                          editAmountController.text,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                      home1,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape:
                      RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(13),
                      ),
                    ),
                    child: Text(
                      buttonText,
                      style: const TextStyle(
                        fontSize: 14,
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
  }*/

/*  Widget _buildPaymentBreakdown() {
    final loan = widget.integratedLoanDetailModel;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE9ECF2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: home1.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 20,
                  color: home1,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Payment Breakdown",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF172033),
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      "Received & outstanding amounts",
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF8A93A5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Principal
          _buildPaymentGroup(
            title: "Principal",
            icon: Icons.payments_outlined,
            receivedLabel: "Received",
            receivedValue:
            formatAmount(loan.principalAmountReceived.toString()),
            balanceLabel: "Outstanding",
            balanceValue:
            formatAmount(loan.principalAmountBalance.toString()),
          ),

          const SizedBox(height: 12),

          // Interest
          _buildPaymentGroup(
            title: "Interest",
            icon: Icons.percent_rounded,
            receivedLabel: "Received",
            receivedValue:
            formatAmount(loan.interestAmountReceived.toString()),
            balanceLabel: "Outstanding",
            balanceValue:
            formatAmount(loan.interestAmountBalance.toString()),
          ),

          const SizedBox(height: 12),

          // Penal Interest
          _buildPaymentGroup(
            title: "Penal Interest",
            icon: Icons.warning_amber_rounded,
            receivedLabel: "Received",
            receivedValue:
            formatAmount(loan.penalInterestAmountReceived.toString()),
            balanceLabel: "Outstanding",
            balanceValue:
            formatAmount(loan.penalInterestAmountBalance.toString()),
            isWarning: true,
          ),
        ],
      ),
    );
  }*/

// Widget _buildPaymentGroup({
//   required String title,
//   required IconData icon,
//   required String receivedLabel,
//   required String receivedValue,
//   required String balanceLabel,
//   required String balanceValue,
//   bool isWarning = false,
// })
// {
//   final accentColor = isWarning
//       ? const Color(0xFFE59A23)
//       : const Color(0xFF4169E1);
//
//   final backgroundColor = isWarning
//       ? const Color(0xFFFFF8EC)
//       : const Color(0xFFF8F9FC);
//
//   return Container(
//     padding: const EdgeInsets.all(15),
//     decoration: BoxDecoration(
//       color: backgroundColor,
//       borderRadius: BorderRadius.circular(15),
//       border: Border.all(
//         color: isWarning
//             ? const Color(0xFFF7E5C2)
//             : const Color(0xFFEEF0F5),
//       ),
//     ),
//     child: Column(
//       children: [
//         Row(
//           children: [
//             Container(
//               height: 32,
//               width: 32,
//               decoration: BoxDecoration(
//                 color: isWarning
//                     ? const Color(0xFFFFEBC7)
//                     : const Color(0xFFEAF0FF),
//                 borderRadius: BorderRadius.circular(9),
//               ),
//               child: Icon(
//                 icon,
//                 size: 17,
//                 color: accentColor,
//               ),
//             ),
//             const SizedBox(width: 10),
//             Text(
//               title,
//               style: const TextStyle(
//                 fontSize: 13,
//                 fontWeight: FontWeight.w700,
//                 color: Color(0xFF30394A),
//               ),
//             ),
//           ],
//         ),
//
//         const SizedBox(height: 14),
//
//         Row(
//           children: [
//             Expanded(
//               child: _buildAmountItem(
//                 label: receivedLabel,
//                 value: receivedValue,
//               ),
//             ),
//             Container(
//               height: 32,
//               width: 1,
//               color: const Color(0xFFE1E4EA),
//             ),
//             Expanded(
//               child: _buildAmountItem(
//                 label: balanceLabel,
//                 value: balanceValue,
//                 isBalance: true,
//                 isWarning: isWarning,
//               ),
//             ),
//           ],
//         ),
//       ],
//     ),
//   );
// }

// Widget _buildAmountItem({
//   required String label,
//   required String value,
//   bool isBalance = false,
//   bool isWarning = false,
// }) {
//   return Padding(
//     padding: EdgeInsets.only(
//       left: isBalance ? 15 : 0,
//       right: isBalance ? 0 : 15,
//     ),
//     child: Column(
//       crossAxisAlignment:
//       isBalance ? CrossAxisAlignment.end : CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: const TextStyle(
//             fontSize: 11,
//             fontWeight: FontWeight.w500,
//             color: Color(0xFF8A93A5),
//           ),
//         ),
//         const SizedBox(height: 5),
//         Text(
//           value,
//           style: TextStyle(
//             fontSize: 15,
//             fontWeight: FontWeight.w700,
//             color: isWarning
//                 ? const Color(0xFFD48816)
//                 : isBalance
//                 ? const Color(0xFF172033)
//                 : const Color(0xFF263247),
//           ),
//         ),
//       ],
//     ),
//   );
// }

/*  Widget _buildPaymentBreakdown() {
    final loan = widget.integratedLoanDetailModel;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE7EAF0),
        ),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const Text(
            "Payment Breakdown",
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF172033),
            ),
          ),

          const SizedBox(height: 15),

          _buildFinancialRow(
            "Principal Received",
            formatAmount(loan.principalAmountReceived.toString()),
          ),

          _buildFinancialRow(
            "Principal Balance",
            formatAmount(loan.principalAmountBalance.toString()),
            isImportant: true,
          ),

          const Divider(height: 22),

          _buildFinancialRow(
            "Interest Received",
            formatAmount(loan.interestAmountReceived
                .toString()),
          ),

          _buildFinancialRow(
            "Interest Balance",
            formatAmount(loan.interestAmountBalance
                .toString()),
            isImportant: true,
          ),

          const Divider(height: 22),

          _buildFinancialRow(
            "Penal Interest Received",
            formatAmount(loan.penalInterestAmountReceived
                .toString()),
          ),

          _buildFinancialRow(
            "Penal Interest Balance",
            formatAmount(loan.penalInterestAmountBalance
                .toString()),
            isImportant: true,
            isWarning: true,
          ),
        ],
      ),
    );
  }*/

// Widget _buildFinancialRow(
//     String title,
//     String value, {
//       bool isImportant = false,
//       bool isWarning = false,
//     })
// {
//   return Padding(
//     padding:
//     const EdgeInsets.symmetric(vertical: 6),
//     child: Row(
//       children: [
//         Expanded(
//           child: Text(
//             title,
//             style: TextStyle(
//               fontSize: 12,
//               color: isWarning
//                   ? const Color(0xFFD64545)
//                   : const Color(0xFF697386),
//               fontWeight: isImportant
//                   ? FontWeight.w600
//                   : FontWeight.w400,
//             ),
//           ),
//         ),
//
//         Text(
//           "₹ $value",
//           style: TextStyle(
//             fontSize: 13,
//             color: isWarning
//                 ? const Color(0xFFD64545)
//                 : const Color(0xFF172033),
//             fontWeight: isImportant
//                 ? FontWeight.w700
//                 : FontWeight.w500,
//           ),
//         ),
//       ],
//     ),
//   );
// }

// ============================================================
// SECTION TITLE
// ============================================================
/*  Widget _buildLoanInformation() {
    final loan = widget.integratedLoanDetailModel;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE9ECF2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: home1.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  size: 20,
                  color: home1,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Loan Information",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF172033),
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      "Details of your loan",
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF8A93A5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Loan amount highlight
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F9FF),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: home1.withValues(alpha: 0.1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "LOAN AMOUNT",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: Color(0xFF8A93A5),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "₹ ${formatAmount(loan.loanAmount)}",
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF172033),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Information grid
          Row(
            children: [
              Expanded(
                child: _buildLoanInfoItem(
                  icon: Icons.confirmation_number_outlined,
                  label: "Loan Number",
                  value: loan.loanNumber,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildLoanInfoItem(
                  icon: Icons.category_outlined,
                  label: "Loan Type",
                  value: loan.loanType,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildLoanInfoItem(
                  icon: Icons.calendar_today_outlined,
                  label: "Loan Date",
                  value: loan.loanDate,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildLoanInfoItem(
                  icon: Icons.schedule_outlined,
                  label: "Loan Period",
                  value: loan.loanPeriod,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildLoanInfoItem(
                  icon: Icons.percent_outlined,
                  label: "Interest Rate",
                  value: loan.loanInterest,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: SizedBox(),
              ),
            ],
          ),
        ],
      ),
    );
  }*/
/*
  Widget _buildLoanInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FC),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: const Color(0xFFEEF0F5),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 17,
            color: const Color(0xFF7B8495),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF8A93A5),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF30394A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }*/
/*  Widget _buildLoanInformation() {
    final loan =
        widget.integratedLoanDetailModel;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE7EAF0),
        ),
      ),
      child: Column(
        children: [
          _buildInfoRow(
            "Loan Number",
            loan.loanNumber,
          ),

          _buildInfoRow(
            "Loan Type",
            loan.loanType,
          ),

          _buildInfoRow(
            "Loan Date",
            loan.loanDate,
          ),

          _buildInfoRow(
            "Loan Amount",
            "₹ ${formatAmount(loan.loanAmount)}",
          ),

          _buildInfoRow(
            "Loan Period",
            loan.loanPeriod,
          ),

          _buildInfoRow(
            "Interest Rate",
            loan.loanInterest,
          ),
        ],
      ),
    );
  }*/

// Widget _buildInfoRow(
//     String title,
//     String value,
//     )
// {
//   return Padding(
//     padding:
//     const EdgeInsets.symmetric(vertical: 9),
//     child: Row(
//       children: [
//         Expanded(
//           child: Text(
//             title,
//             style: const TextStyle(
//               fontSize: 12,
//               color: Color(0xFF7A8496),
//             ),
//           ),
//         ),
//
//         Flexible(
//           child: Text(
//             value,
//             textAlign: TextAlign.right,
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//             style: const TextStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
//               color: Color(0xFF172033),
//             ),
//           ),
//         ),
//       ],
//     ),
//   );
// }

// ============================================================
// PAYMENT METHOD
// ============================================================
// Widget _buildPaymentMethod({
//   required IconData icon,
//   required String title,
//   required String subtitle,
//   required VoidCallback onTap,
//   bool isPrimary = false,
//   bool isCash = false,
// }) {
//   return Material(
//     color: Colors.transparent,
//     child: InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(14),
//       child: Container(
//         padding: const EdgeInsets.all(15),
//         decoration: BoxDecoration(
//           color: isPrimary
//               ? home1.withValues(alpha: 0.3)
//               : Colors.white,
//           borderRadius: BorderRadius.circular(14),
//           border: Border.all(
//             color: isPrimary
//                 ? home1
//                 : const Color(0xFFE2E6ED),
//           ),
//         ),
//         child: Row(
//           children: [
//             Container(
//               width: 44,
//               height: 44,
//               decoration: BoxDecoration(
//                 color: isPrimary
//                     ?  home1
//                     .withValues(alpha: 0.12)
//                     : isCash
//                     ? const Color(0xFFFFF4E5)
//                     : const Color(0xFFEAF0FF),
//                 borderRadius:
//                 BorderRadius.circular(11),
//               ),
//               child: Icon(
//                 icon,
//                 color: isPrimary
//                     ? Colors.white
//                     : isCash
//                     ? const Color(0xFFE18A00)
//                     : const Color(0xFF3157D5),
//                 size: 23,
//               ),
//             ),
//
//             const SizedBox(width: 13),
//
//             Expanded(
//               child: Column(
//                 crossAxisAlignment:
//                 CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     title,
//                     style: TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w700,
//                       color: isPrimary
//                           ? Colors.black
//                           : const Color(0xFF172033),
//                     ),
//                   ),
//
//                   const SizedBox(height: 4),
//
//                   Text(
//                     subtitle,
//                     style: TextStyle(
//                       fontSize: 11,
//                       color: isPrimary
//                           ? Colors.black.withValues(
//                         alpha: 0.70,
//                       )
//                           : const Color(0xFF7A8496),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             Icon(
//               Icons.arrow_forward_ios_rounded,
//               size: 15,
//               color: isPrimary
//                   ? Colors.white
//                   : const Color(0xFF9AA3B2),
//             ),
//           ],
//         ),
//       ),
//     ),
//   );
// }

// ============================================================
// LOCATION
// ============================================================

/* Widget _buildLocationButton() {
    return InkWell(
      onTap: () {
        utl.openGoogleMaps(
          9.992079734802246,
          76.27655792236328,
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFE1E5EB),
          ),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 20,
              color: Color(0xFF3157D5),
            ),

            SizedBox(width: 10),

            Expanded(
              child: Text(
                "View Customer Location",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF172033),
                ),
              ),
            ),

            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: Color(0xFF9AA3B2),
            ),
          ],
        ),
      ),
    );
  }*/
