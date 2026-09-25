import 'package:e_Collect/presentation/qr_code/widgets/generate_qr_code_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/alerts.dart';
import '../../../core/colors.dart';
import '../../../core/utils.dart';
import '../../../data/e_collect_bloc/payment_bloc/payment_bloc.dart';
import '../../../data/e_collect_bloc/transaction_bloc/transaction_bloc.dart';
import '../../../data/rdcl_duelist_bloc/rdcl_duelist_bloc.dart';
import '../../../domain/model/e_collect/payment/qr_request_model/qr_request_model.dart';
import '../../paymentlink_request_ui.dart';

class RdclDetailModel{
  String? customerNumber;
  String? baseUrl;
  String? customeName;
  String? custId;
  String? customerAccountNumber;
  String? eCollectAgentNumber;
  String? eCollectMerchantName;
  String? eCollectAgentEmail;
  String? eCollectCollectionType;
  String? eCollectAgentBranchCode;
  String? eCollectAgentMerchantID;
  String? eCollectAgentOriginId;
  String? eCollectAgentId;
  String? eCollectToken;

   RdclDetailModel({
    required this.customerNumber,
    required this.baseUrl,
     required this.customerAccountNumber,
     required this.custId,
    required this.eCollectAgentNumber, required this.eCollectMerchantName, required this.eCollectAgentEmail,
    required this.eCollectCollectionType, required this.eCollectAgentBranchCode , required this.eCollectAgentMerchantID,
    required this.eCollectAgentOriginId,
    required this.eCollectAgentId,
    required this.eCollectToken,
});
}

class RdclDueDetail extends StatefulWidget {
  final RdclDetailModel rdclDetailModel;


  const RdclDueDetail(
      {super.key,
      required this.rdclDetailModel});

  @override
  State<RdclDueDetail> createState() => _RdclDueDetailState();
}

class _RdclDueDetailState extends State<RdclDueDetail> {
  TextEditingController amountController = TextEditingController();
  double? duemAount;
  bool isChecked = false;
  String? selectedMethod;
  String? paymentOrderID;

  @override
  void initState() {

    super.initState();
    context.read<RdclDuelistBloc>().add(RdclDueListFetchEvent(widget.rdclDetailModel.baseUrl!,
        "", widget.rdclDetailModel.eCollectAgentBranchCode!, widget.rdclDetailModel.customerAccountNumber!, "", '0', '0'));
  }

  TextStyle _labelTextStyle() =>
      const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: black);

  TextStyle valueTextStyle() => const TextStyle(
      fontWeight: FontWeight.w500, fontSize: 16, color: black87);

  Widget _buildPaymentOptionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    Color? iconColor,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        icon: Icon(icon, size: 22, color: iconColor ?? white),
        label: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: home1,
          foregroundColor: white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  void _proceedButtonClick() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 24,
              right: 24,
              top: 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag indicator
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),

                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Payment Options",
                      style: _labelTextStyle().copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: () => Navigator.pop(context),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.grey[100],
                        padding: const EdgeInsets.all(8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Amount card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        home1.withValues(alpha: 0.1),
                        home1.withValues(alpha: 0.05)
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: home1.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Total Amount",
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Rs. ${amountController.text}",
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: home1,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: home1.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.currency_rupee_rounded,
                          color: home1,
                          size: 30,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Payment options
                _buildPaymentOptionButton(
                  icon: Icons.qr_code_scanner,
                  label: "Pay via QR Code",
                  onPressed: () async {
                    selectedMethod = "QR";
                    context.read<PaymentBloc>().add(QrPaymentEvent(
                        QrPaymentRequestModel(
                            agentDetails: AgentDetails(
                                agentName: widget.rdclDetailModel.eCollectMerchantName!,
                                agentId: widget.rdclDetailModel.eCollectAgentId!,
                                agentOrginId: widget.rdclDetailModel.eCollectAgentOriginId!,
                                agentPhone: widget.rdclDetailModel.eCollectAgentNumber!,
                                agentEmail: widget.rdclDetailModel.eCollectAgentEmail!,
                                agentBranch:
                                    int.parse(widget.rdclDetailModel.eCollectAgentBranchCode!)),
                            customerDetails: CustomerDetails(
                                customerName: widget.rdclDetailModel.customeName!,
                                customerPhone: widget.rdclDetailModel.eCollectAgentNumber!,
                                customerAccno: widget.rdclDetailModel.customerAccountNumber!,
                                customerId: widget.rdclDetailModel.custId!,
                                customerEmail: widget.rdclDetailModel.eCollectAgentEmail!),
                            collectionType: widget.rdclDetailModel.eCollectCollectionType!,
                            amount: double.parse(amountController.text),
                            note: 'Payment for Order',
                            qrSource: 'MOB',
                            source: 'COLLECTION',
                            merchantId: int.parse(widget.rdclDetailModel.eCollectAgentMerchantID!)), widget.rdclDetailModel.eCollectToken!));
                  },
                ),
                const SizedBox(height: 12),

                _buildPaymentOptionButton(
                  icon: Icons.currency_rupee_rounded,
                  label: "Cash Payment",
                  onPressed: () {
                    selectedMethod = "CASH";
                    Navigator.pop(context);
                    paymentConfirmation(
                        context,
                        widget.rdclDetailModel.customeName!,
                        widget.rdclDetailModel.customerAccountNumber!,
                        widget.rdclDetailModel.custId!,
                        "",
                        amountController.text);
                  },
                ),

                const SizedBox(height: 12),
                _buildPaymentOptionButton(
                  icon: Icons.link,
                  label: "Send Payment Link",
                  onPressed: () {
                    Navigator.pop(context);
                    context.read<PaymentBloc>().add(LinkPaymentEvent(
                        QrPaymentRequestModel(
                            agentDetails: AgentDetails(
                                agentName: widget.rdclDetailModel.eCollectMerchantName!,
                                agentId: widget.rdclDetailModel.eCollectAgentId!,
                                agentOrginId: widget.rdclDetailModel.eCollectAgentOriginId!,
                                agentPhone: widget.rdclDetailModel.eCollectAgentNumber!,
                                agentEmail: widget.rdclDetailModel.eCollectAgentEmail!,
                                agentBranch:
                                    int.parse(widget.rdclDetailModel.eCollectAgentBranchCode!)),
                            customerDetails: CustomerDetails(
                                customerName: widget.rdclDetailModel.customeName!,
                                customerPhone: widget.rdclDetailModel.eCollectAgentNumber!,
                                customerAccno: widget.rdclDetailModel.customerAccountNumber!,
                                customerId: widget.rdclDetailModel.custId!,
                                customerEmail: widget.rdclDetailModel.eCollectAgentEmail!),
                            collectionType: widget.rdclDetailModel.eCollectCollectionType!,
                            amount: double.parse(amountController.text),
                            note: 'Payment for Order',
                            qrSource: 'MOB',
                            source: 'COLLECTION',
                            merchantId: int.parse(widget.rdclDetailModel.eCollectAgentMerchantID!)), widget.rdclDetailModel.eCollectToken!));
                    // merchantId: 1)));
                  },
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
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
      }) {return Padding(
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
    context.read<PaymentTransactionBloc>().add(GetTransactionByMerchant(widget.rdclDetailModel.eCollectAgentMerchantID!,
        widget.rdclDetailModel.eCollectToken!));
  }
//===============================================================================



  Future<void> paymentConfirmation(
    BuildContext context,
    String name,
    String accNo,
    String custId,
    String email,
    String amt,
  ) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: white,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Animated icon
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.payment,
                    color: Colors.red,
                    size: 45,
                  ),
                ),
                const SizedBox(height: 20),

                Text(
                  "Confirm Payment",
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      _buildConfirmationRow("Customer", name),
                      const SizedBox(height: 10),
                      _buildConfirmationRow("Amount", "Rs. $amt",
                          isAmount: true),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                Text(
                  "Do you wish to proceed with the payment?",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Colors.grey[600],
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),

                Row(
                  children: [
                    // Cancel button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: BorderSide(color: home1.withValues(alpha: 0.3)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          backgroundColor: Colors.transparent,
                        ),
                        child: Text(
                          "No, Cancel",
                          style: GoogleFonts.poppins(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Confirm button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          context.read<PaymentBloc>().add(CashPaymentEvent(
                              QrPaymentRequestModel(
                                  agentDetails: AgentDetails(
                                      agentName: widget.rdclDetailModel.eCollectMerchantName!,
                                      agentId: widget.rdclDetailModel.eCollectAgentId!,
                                      agentOrginId: widget.rdclDetailModel.eCollectAgentOriginId!,
                                      agentPhone: widget.rdclDetailModel.eCollectAgentNumber!,
                                      agentEmail: widget.rdclDetailModel.eCollectAgentEmail!,
                                      agentBranch:
                                          int.parse(widget.rdclDetailModel.eCollectAgentBranchCode!)),
                                  customerDetails: CustomerDetails(
                                      customerName: widget.rdclDetailModel.customeName!,
                                      customerPhone: widget.rdclDetailModel.eCollectAgentNumber!,
                                      customerAccno: widget.rdclDetailModel.customerAccountNumber!,
                                      customerId: widget.rdclDetailModel.custId!,
                                      customerEmail: widget.rdclDetailModel.eCollectAgentEmail!),
                                  collectionType: widget.rdclDetailModel.eCollectCollectionType!,
                                  amount: double.parse(amountController.text),
                                  note: 'Payment for Order',
                                  qrSource: 'MOB',
                                  source: 'COLLECTION',
                                  merchantId:
                                      int.parse(widget.rdclDetailModel.eCollectAgentMerchantID!)),widget.rdclDetailModel. eCollectToken!));
                          // merchantId: 1)));
                          // getCashTrans(
                          //   token: token,
                          //   customerName: name,
                          //   custPhoneNumber: customerNumber,
                          //   custAcNumber: accNo,
                          //   custId: custId,
                          //   custEmail: email,
                          //   phoneNumber: agentMobile,
                          //   entityId: agentId,
                          //   note: "Payment For Agent $agentName",
                          //   amount: amt,
                          // );
                          Navigator.pop(context, true);
                          Navigator.pop(context, true);
                          showProgressDialog(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          "Yes, Pay",
                          style: GoogleFonts.poppins(
                            color: white,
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
        );
      },
    );
  }

  Widget _buildConfirmationRow(String label, String value,
      {bool isAmount = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          value,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            color: isAmount ? Colors.red : Colors.grey[800],
            fontSize: 14,
            fontWeight: isAmount ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
        // ),
      ],
    );
  }



  Future<void> _showBottomBar(BuildContext context) async {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                "Enter Payment Amount",
                style: GoogleFonts.poppins(
                  color: home1,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Maximum due: Rs. ${duemAount?.toStringAsFixed(2)}",
                style: GoogleFonts.poppins(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: home1.withValues(alpha: 0.2)),
                ),
                child: TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  style: GoogleFonts.poppins(
                    color: home1,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    prefixText: 'Rs. ',
                    prefixStyle: GoogleFonts.poppins(
                      color: Colors.grey[400],
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 20,
                    ),
                  ),
                  onChanged: (value) {
                    int enteredAmount = int.tryParse(value) ?? 0;
                    double? maxDueAmount = duemAount?.toDouble();

                    if (enteredAmount > maxDueAmount!) {
                      setState(() {
                        amountController.text = duemAount.toString();
                      });
                    }
                  },
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: home1.withValues(alpha: 0.3)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        "Cancel",
                        style: GoogleFonts.poppins(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        amountController.text.toString().isNotEmpty
                            ? _proceedButtonClick()
                            : Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: home1,
                        foregroundColor: white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        "Proceed",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => {
              Navigator.pop(context)
          },
        ),
        centerTitle: true,
        title: const Text(
          "Account Details",
          style: TextStyle(
            color: home1,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        children: [
          // Customer Info Card
      Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: BlocBuilder<RdclDuelistBloc, RdclDuelistState>(
        builder: (context, state) {
          if (state is RdclDueListLoaderState) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is !RdclDueListSuccessState) {
            return Center(child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Opacity(
                    opacity: 0.2,
                    child: Image.asset("assets/images/no_data.png")),
                 Row(
                   children: [
                     Icon(Icons.warning_amber),
                     Text(textAlign: TextAlign.center,"No Details Found for the Account Number: ${widget.rdclDetailModel.customerAccountNumber}",
                     style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.grey),),
                   ],
                 )
              ],
            )

            );
          }

          final list = state
              .rdclDulistSuccess
              .rdclduesListSuccessModel
              .rdclDuesList1
              ?.data;

          if (list == null || list.isEmpty) {
            return Center(child: const Text("No Details Found"));
          }

          final item = list.first;

          duemAount = item.dueAmount;

          final totalInstallments =
              int.tryParse(item.totalInstallment?.toString() ?? '0') ?? 0;

          final paidInstallments =
              int.tryParse(item.paidInstallments?.toString() ?? '0') ?? 0;

          final dueInstallments =
              int.tryParse(item.dueInstallments?.toString() ?? '0') ?? 0;

          final paidAmount =
              double.tryParse(item.paidAmount?.toString() ?? '0') ?? 0;

          final progress = totalInstallments > 0
              ? (paidInstallments / totalInstallments).clamp(0.0, 1.0)
              : 0.0;

          final currency = NumberFormat.currency(
            locale: 'en_IN',
            symbol: '₹',
            decimalDigits: 2,
          );

          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFFE5E7EB),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.035),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(18),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // ==================================================
                    // HEADER
                    // ==================================================
                    Row(
                      children: [

                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: home1.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Icon(
                            Icons.account_balance_outlined,
                            color: home1,
                            size: 20,
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [

                              Text(
                                "RDCL ACCOUNT",
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.0,
                                  color: home1,
                                ),
                              ),

                              const SizedBox(height: 4),

                              Text(
                                item.name?.trim() ?? "",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF171A1F),
                                ),
                              ),
                            ],
                          ),
                        ),

                        Icon(
                          Icons.chevron_right_rounded,
                          size: 22,
                          color: Colors.grey.shade400,
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ==================================================
                    // ACCOUNT / OPEN DATE
                    // ==================================================
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Expanded(
                          child: _financialColumn(
                            label: "ACCOUNT NUMBER",
                            value: item.accNo ?? "",
                            valueSize: 17,
                          ),
                        ),

                        const SizedBox(width: 20),

                        _financialColumn(
                          label: "OPEN DATE",
                          value: _formatDate(item.openDate.toString()),
                          alignEnd: true,
                          valueSize: 13,
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    _divider(),

                    const SizedBox(height: 18),

                    // ==================================================
                    // DUE AMOUNT
                    // ==================================================
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [

                              _label("AMOUNT DUE"),

                              const SizedBox(height: 5),

                              Text(
                                currency.format(item.dueAmount),
                                style: const TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF171A1F),
                                ),
                              ),
                            ],
                          ),
                        ),

                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [

                            Checkbox(
                              value: isChecked,
                              onChanged: (value) {
                                setState(() {
                                  isChecked = value ?? false;
                                });

                                if (isChecked) {
                                  _showBottomBar(context);
                                } else {
                                  Navigator.of(context).pop();
                                }
                              },
                              activeColor: home1,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5),
                              ),
                              visualDensity: VisualDensity.compact,
                            ),

                            Text(
                              "Select",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    _divider(),

                    const SizedBox(height: 17),

                    // ==================================================
                    // MONEY SUMMARY
                    // ==================================================
                    Row(
                      children: [

                        Expanded(
                          child: _financialColumn(
                            label: "PAID AMOUNT",
                            value: currency.format(paidAmount),
                            valueSize: 14,
                          ),
                        ),

                        Container(
                          width: 1,
                          height: 34,
                          color: const Color(0xFFEDEFF2),
                        ),

                        Expanded(
                          child: _financialColumn(
                            label: "INSTALLMENT AMOUNT",
                            value: currency.format(item.installAmt),
                            alignEnd: true,
                            valueSize: 14,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 17),

                    _divider(),

                    const SizedBox(height: 17),

                    // ==================================================
                    // INSTALLMENT SUMMARY
                    // ==================================================
                    Row(
                      children: [

                        Expanded(
                          child: _financialColumn(
                            label: "TOTAL INST.",
                            value: "$totalInstallments",
                            valueSize: 14,
                          ),
                        ),

                        Expanded(
                          child: _financialColumn(
                            label: "PAID INST.",
                            value: "$paidInstallments",
                            valueSize: 14,
                            alignCenter: true,
                          ),
                        ),

                        Expanded(
                          child: _financialColumn(
                            label: "DUE INST.",
                            value: "$dueInstallments",
                            valueSize: 14,
                            alignEnd: true,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    // ==================================================
                    // PROGRESS
                    // ==================================================
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 5,
                        backgroundColor: const Color(0xFFEEF0F2),
                        valueColor:
                        AlwaysStoppedAnimation<Color>(home1),
                      ),
                    ),

                    const SizedBox(height: 7),

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [

                        Text(
                          "${(progress * 100).toStringAsFixed(1)}% paid",
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade500,
                          ),
                        ),

                        Text(
                          "$dueInstallments installments remaining",
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 17),

                    _divider(),

                    const SizedBox(height: 14),

                    // ==================================================
                    // ACCOUNT METADATA
                    // ==================================================
                    Row(
                      children: [

                        Expanded(
                          child: _financialColumn(
                            label: "CUSTOMER ID",
                            value: item.custId?.toString() ?? "-",
                            valueSize: 12,
                          ),
                        ),

                        _financialColumn(
                          label: "BRANCH CODE",
                          value: item.brCode?.toString() ?? "-",
                          valueSize: 12,
                          alignEnd: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),


          BlocListener<PaymentBloc, PaymentState>(
            listener: (BuildContext context, PaymentState state) {
              if (state is QrPaymentLoaderState) {
                showProgressDialog(context);
              }
              if (state is QrPaymentSuccessState) {
                Navigator.pop(context);
                paymentOrderID = state.qrPaymentSuccess.paymentResponseSuccess.orderId;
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
                    :


                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => NewQrCodePage(
                      paymentSessionId: state.qrPaymentSuccess
                          .paymentResponseSuccess.paymentUrl,
                      amount: amountController.text,
                      custName: widget.rdclDetailModel.customeName!,
                      custPhone: "custNumber",
                      custId: widget.rdclDetailModel.custId!, orderID: paymentOrderID!,
                      merchantID: widget.rdclDetailModel.eCollectAgentMerchantID!, token: widget.rdclDetailModel.eCollectToken!,
                    ),
                  ),
                );
              } else if (state is QrPaymentFailState) {
                Navigator.pop(context);
                Navigator.pop(context);
                showAlertDialog(
                    state.qrPaymentFail.paymentFailResponse.message, context);
                //print(state.qrPaymentFail.paymentFailResponse.message);
              } else if (state is CashPaymentSuccessState) {
                Navigator.pop(context);
                Navigator.pop(context);
                paymentOrderID = state.cashPaymentSuccess.cashPaymentSuccessResponse.transactionId;
                _showSuccessMessage(state.cashPaymentSuccess.cashPaymentSuccessResponse.message);
                // showAlert(
                //     state.cashPaymentSuccess.cashPaymentSuccessResponse
                //         .status ==
                //         "Y"
                //         ? "SUCCESS"
                //         : "FAILED",
                //     state.cashPaymentSuccess.cashPaymentSuccessResponse.message,
                //     context);
              } else if (state is CashPaymentFailState) {
                Navigator.pop(context);
              }
            },
            child: SizedBox(),
          ),

        ],
      ),
    );
  }


  Widget _label(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 9,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.9,
        color: Colors.grey.shade500,
      ),
    );
  }

  Widget _financialColumn({
    required String label,
    required String value,
    double valueSize = 14,
    bool alignEnd = false,
    bool alignCenter = false,
  }) {
    CrossAxisAlignment alignment;

    if (alignEnd) {
      alignment = CrossAxisAlignment.end;
    } else if (alignCenter) {
      alignment = CrossAxisAlignment.center;
    } else {
      alignment = CrossAxisAlignment.start;
    }

    return Column(
      crossAxisAlignment: alignment,
      children: [
        _label(label),
        const SizedBox(height: 5),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: valueSize,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF30363D),
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return Container(
      height: 1,
      color: const Color(0xFFEDEFF2),
    );
  }

  Widget _financialLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 9,
        fontWeight: FontWeight.w800,
        letterSpacing: 1,
        color: Colors.grey.shade500,
      ),
    );
  }

  Widget _summaryMetric({
    required String label,
    required String value,
    bool alignEnd = false,
  }) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
            color: Colors.grey.shade500,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF30363D),
          ),
        ),
      ],
    );
  }
  String _formatDate(String? date) {
    if (date == null || date.isEmpty) return "-";

    try {
      final parsed = DateTime.parse(date);

      const months = [
        "Jan",
        "Feb",
        "Mar",
        "Apr",
        "May",
        "Jun",
        "Jul",
        "Aug",
        "Sep",
        "Oct",
        "Nov",
        "Dec",
      ];

      return "${parsed.day} ${months[parsed.month - 1]} ${parsed.year}";
    } catch (_) {
      return date;
    }
  }

}

/*    Padding(
            padding: const EdgeInsets.all(16),
            child: BlocBuilder<RdclDuelistBloc, RdclDuelistState>(
              builder: (BuildContext context, RdclDuelistState state) {
                if (state is RdclDueListLoaderState) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is RdclDueListSuccessState) {
                  final list = state.rdclDulistSuccess.rdclduesListSuccessModel
                      .rdclDuesList1?.data;

                  if (list == null || list.isEmpty) {

                    return const SizedBox.shrink();
                  }
                  //
                  // final data = list
                  //     .where((item) => item.custId.toString() == widget.custAcNumber.toString())
                  //     .toList();
                  //
                  // if (data.isEmpty) {
                  //
                  //   return const SizedBox.shrink();
                  // }
                  //
                  // print((data));

                  final item = list.first;
                  duemAount = item.dueAmount;

                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: home1.withValues(alpha: 0.08),
                          spreadRadius: 0,
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildInfoRow(
                          icon: Icons.person_outline,
                          iconColor: Colors.blue,
                          label: "Customer Name",
                          value: item.name ?? "",
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(height: 1),
                        ),
                        _buildInfoRow(
                          icon: Icons.account_balance_outlined,
                          iconColor: Colors.green,
                          label: "Account Number",
                          value: item.accNo ?? "",
                        ),
                      ],
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),

          // Due Details Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: BlocBuilder<RdclDuelistBloc, RdclDuelistState>(
              builder: (BuildContext context, RdclDuelistState state) {
                if (state is RdclDueListSuccessState) {
                  final list = state.rdclDulistSuccess.rdclduesListSuccessModel
                      .rdclDuesList1?.data;

                  if (list == null || list.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  // final data = list
                  //     .where((item) => item.custId == widget.custAcNumber)
                  //     .toList();
                  //
                  // if (data.isEmpty) {
                  //   return const SizedBox.shrink();
                  // }

                  final item = list.first;

                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: home1.withValues(alpha: 0.08),
                          spreadRadius: 0,
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Due Amount with Checkbox
                        Row(
                          children: [
                            _buildDetailIcon(
                              icon: Icons.payment,
                              color: Colors.red,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Due Amount",
                                    style: GoogleFonts.poppins(
                                      color: Colors.grey[600],
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    "Rs. ${item.dueAmount.toStringAsFixed(2)}",
                                    style: GoogleFonts.poppins(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: home1.withValues(alpha: 0.3)),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Checkbox(
                                value: isChecked,
                                onChanged: (bool? value) {
                                  setState(() {
                                    isChecked = value ?? false;
                                  });

                                  if (isChecked) {
                                    _showBottomBar(context);
                                  } else {
                                    Navigator.of(context).pop();
                                  }
                                },
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                activeColor: home1,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Grid of Details
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 2.2,
                          children: [
                            _buildDetailGridItem(
                              icon: Icons.payment,
                              iconColor: Colors.blueGrey,
                              label: "Installment",
                              value:
                                  "Rs. ${item.installAmt.toStringAsFixed(2)}",
                            ),
                            _buildDetailGridItem(
                              icon: Icons.credit_card,
                              iconColor: Colors.green,
                              label: "Loan Type",
                              value: "RDCL",
                            ),
                            _buildDetailGridItem(
                              icon: Icons.payments_outlined,
                              iconColor: Colors.orange,
                              label: "Total Inst.",
                              value: item.totalInstallment,
                            ),
                            _buildDetailGridItem(
                              icon: Icons.payments_outlined,
                              iconColor: Colors.purple,
                              label: "Paid Inst.",
                              value: item.paidInstallments,
                            ),
                            _buildDetailGridItem(
                              icon: Icons.payments_sharp,
                              iconColor: Colors.teal,
                              label: "Due Inst.",
                              value: item.dueInstallments,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),*/

/*  Widget _buildInfoRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  color: Colors.grey[600],
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: home2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailIcon({
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }

  Widget _buildDetailGridItem({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 16),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    color: Colors.grey[600],
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey[800],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }*/