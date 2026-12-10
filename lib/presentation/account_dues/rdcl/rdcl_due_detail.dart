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
import '../../../domain/model/e_collect/transaction_report/transaction_ok_report.dart';
import '../../merchant/history/ecollect_transaction_detail.dart';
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
  String? customerName;
  bool iscustListDialog = false;
  String? selectedCashReason;


  @override
  void initState() {

    super.initState();
    context.read<RdclDuelistBloc>().add(RdclDueListFetchEvent(widget.rdclDetailModel.baseUrl!,
        "", widget.rdclDetailModel.eCollectAgentBranchCode!, widget.rdclDetailModel.customerAccountNumber!, "", '0', '0'));
  }

  TextStyle _labelTextStyle() => const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: black);

  TextStyle valueTextStyle() => const TextStyle(fontWeight: FontWeight.w500, fontSize: 16, color: black87);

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
      barrierColor: Colors.black54,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(30),
        ),
      ),
      builder: (sheetContext) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFFF8F9FC),
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(30),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 12,
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag indicator
                Container(
                  height: 5,
                  width: 42,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 16),

                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Choose Payment",
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF17213B),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 20,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFFEAECF2),
                        foregroundColor: const Color(0xFF45516B),
                        padding: const EdgeInsets.all(7),
                        minimumSize: const Size(34, 34),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // Section title
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "SELECT PAYMENT METHOD",
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: Color(0xFF7B8499),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // QR PAYMENT
                _fintechPaymentOption(
                  icon: Icons.qr_code_rounded,
                  title: "Pay via QR Code",
                  subtitle: "Generate QR for instant payment",
                  iconColor: const Color(0xFF6845C5),
                  iconBackground: const Color(0xFFEDE9FF),
                  onTap: () async {
                    selectedMethod = "QR";

                    context.read<PaymentBloc>().add(
                      QrPaymentEvent(
                        QrPaymentRequestModel(
                          agentDetails: AgentDetails(
                            agentName: widget.rdclDetailModel
                                .eCollectMerchantName!,
                            agentId: widget.rdclDetailModel
                                .eCollectAgentId!,
                            agentOrginId: widget.rdclDetailModel
                                .eCollectAgentOriginId!,
                            agentPhone: widget.rdclDetailModel
                                .eCollectAgentNumber!,
                            agentEmail: widget.rdclDetailModel
                                .eCollectAgentEmail!,
                            agentBranch: int.parse(
                              widget.rdclDetailModel
                                  .eCollectAgentBranchCode!,
                            ),
                          ),
                          customerDetails: CustomerDetails(
                            customerName: customerName!,
                            customerPhone: widget.rdclDetailModel
                                .eCollectAgentNumber!,
                            customerAccno: widget.rdclDetailModel
                                .customerAccountNumber!,
                            customerId: widget.rdclDetailModel.custId!,
                            customerEmail: widget.rdclDetailModel
                                .eCollectAgentEmail!,
                          ),
                          collectionType: widget.rdclDetailModel
                              .eCollectCollectionType!,
                          amount: double.parse(amountController.text),
                          note: 'Payment for Order',
                          qrSource: 'MOB',
                          source: 'COLLECTION',
                          merchantId: int.parse(
                            widget.rdclDetailModel
                                .eCollectAgentMerchantID!,
                          ),
                        ),
                        widget.rdclDetailModel.eCollectToken!,
                      ),
                    );
                  },
                ),

                const SizedBox(height: 8),

                // CASH PAYMENT
                _fintechPaymentOption(
                  icon: Icons.account_balance_wallet_rounded,
                  title: "Cash Payment",
                  subtitle: "Record cash received from customer",
                  iconColor: const Color(0xFF159B69),
                  iconBackground: const Color(0xFFE1F8EF),
                  onTap: () {
                    selectedMethod = "CASH";

                    Navigator.pop(sheetContext);

                    paymentConfirmation(
                      context,
                      customerName!,
                      widget.rdclDetailModel.customerAccountNumber!,
                      widget.rdclDetailModel.custId!,
                      "",
                      amountController.text,
                    );
                  },
                ),

                const SizedBox(height: 8),

                // PAYMENT LINK
                _fintechPaymentOption(
                  icon: Icons.link_rounded,
                  title: "Send Payment Link",
                  subtitle: "Share payment link with customer",
                  iconColor: const Color(0xFF2478D4),
                  iconBackground: const Color(0xFFE3F1FF),
                  onTap: () {
                    Navigator.pop(sheetContext);

                    context.read<PaymentBloc>().add(
                      LinkPaymentEvent(
                        QrPaymentRequestModel(
                          agentDetails: AgentDetails(
                            agentName: widget.rdclDetailModel
                                .eCollectMerchantName!,
                            agentId: widget.rdclDetailModel
                                .eCollectAgentId!,
                            agentOrginId: widget.rdclDetailModel
                                .eCollectAgentOriginId!,
                            agentPhone: widget.rdclDetailModel
                                .eCollectAgentNumber!,
                            agentEmail: widget.rdclDetailModel
                                .eCollectAgentEmail!,
                            agentBranch: int.parse(
                              widget.rdclDetailModel
                                  .eCollectAgentBranchCode!,
                            ),
                          ),
                          customerDetails: CustomerDetails(
                            customerName: customerName!,
                            customerPhone: widget.rdclDetailModel
                                .eCollectAgentNumber!,
                            customerAccno: widget.rdclDetailModel
                                .customerAccountNumber!,
                            customerId: widget.rdclDetailModel.custId!,
                            customerEmail: widget.rdclDetailModel
                                .eCollectAgentEmail!,
                          ),
                          collectionType: widget.rdclDetailModel
                              .eCollectCollectionType!,
                          amount: double.parse(amountController.text),
                          note: 'Payment for Order',
                          qrSource: 'MOB',
                          source: 'COLLECTION',
                          merchantId: int.parse(
                            widget.rdclDetailModel
                                .eCollectAgentMerchantID!,
                          ),
                        ),
                        widget.rdclDetailModel.eCollectToken!,
                      ),
                    );
                  },
                ),

                const SizedBox(height: 18),

                // Security footer
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.lock_rounded,
                      size: 13,
                      color: Color(0xFF929BAE),
                    ),
                    SizedBox(width: 6),
                    Text(
                      "Secure payment processing",
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF929BAE),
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





  Widget _fintechPaymentOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
    required Color iconBackground,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: const Color(0xFFE9ECF3),
            ),
          ),
          child: Row(
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 22,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF202A43),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF8992A5),
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: Color(0xFF9AA2B2),
              ),
            ],
          ),
        ),
      ),
    );
  }


/*  void _proceedButtonClick() {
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
                                customerName: customerName!,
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
                        customerName!,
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
                                customerName: customerName!,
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
  }*/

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
      })
  {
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
    context.read<PaymentTransactionBloc>().add(GetTransactionByMerchant(
        widget.rdclDetailModel.eCollectAgentMerchantID!,
        widget.rdclDetailModel.eCollectAgentId!,
        widget.rdclDetailModel.eCollectToken!));
  }
//===============================================================================


  Future<void> paymentConfirmation(
      BuildContext pageContext,
      String name,
      String accNo,
      String custId,
      String email,
      String amt,
      ) async {
    // Capture these while the page context is valid.
    final paymentBloc = pageContext.read<PaymentBloc>();

   await showDialog<bool>(
      context: pageContext,
      useRootNavigator: false,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FC),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Close button
                Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                    onTap: () => Navigator.of(dialogContext).pop(false),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Color(0xFFEAECF2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: Color(0xFF737D91),
                      ),
                    ),
                  ),
                ),

                // Payment icon
                Container(
                  height: 58,
                  width: 58,
                  decoration: BoxDecoration(
                    color: home1.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_rounded,
                    color: home1,
                    size: 29,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  "Confirm Payment",
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF17213B),
                  ),
                ),

                const SizedBox(height: 4),

                const Text(
                  "Please review the payment details",
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF8992A5),
                  ),
                ),

                const SizedBox(height: 18),

                // Payment details card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F1F7),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: const Color(0xFFE5E7EF),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "PAYMENT DETAILS",
                        style: TextStyle(
                          color: Color(0xFF8992A5),
                          fontSize: 9,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Customer",
                            style: TextStyle(
                              color: Color(0xFF737D91),
                              fontSize: 11,
                            ),
                          ),
                          Flexible(
                            child: Text(
                              name,
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                color: Color(0xFF202A43),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      const Divider(
                        color: Color(0xFFDDE1EB),
                        height: 1,
                      ),

                      const SizedBox(height: 8),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Total Amount",
                            style: TextStyle(
                              color: Color(0xFF737D91),
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            "₹ $amt",
                            style: const TextStyle(
                              color: home1,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 17),

                const Text(
                  "Do you wish to proceed with the payment?",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF737D91),
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 20),

                // Action buttons
                Row(
                  children: [
                    // Cancel button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(dialogContext).pop(false);
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          side: const BorderSide(
                            color: Color(0xFFDDE1EB),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          "Cancel",
                          style: TextStyle(
                            color: Color(0xFF68738A),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    // Confirm payment button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          paymentBloc.add(
                            CashPaymentEvent(
                              QrPaymentRequestModel(
                                agentDetails: AgentDetails(
                                  agentName: widget.rdclDetailModel
                                      .eCollectMerchantName!,
                                  agentId: widget.rdclDetailModel
                                      .eCollectAgentId!,
                                  agentOrginId: widget.rdclDetailModel
                                      .eCollectAgentOriginId!,
                                  agentPhone: widget.rdclDetailModel
                                      .eCollectAgentNumber!,
                                  agentEmail: widget.rdclDetailModel
                                      .eCollectAgentEmail!,
                                  agentBranch: int.parse(
                                    widget.rdclDetailModel
                                        .eCollectAgentBranchCode!,
                                  ),
                                ),
                                customerDetails: CustomerDetails(
                                  customerName: customerName!,
                                  customerPhone: widget.rdclDetailModel
                                      .eCollectAgentNumber!,
                                  customerAccno: widget.rdclDetailModel
                                      .customerAccountNumber!,
                                  customerId:
                                  widget.rdclDetailModel.custId!,
                                  customerEmail: widget.rdclDetailModel
                                      .eCollectAgentEmail!,
                                ),
                                collectionType: widget.rdclDetailModel
                                    .eCollectCollectionType!,
                                amount: double.parse(
                                  amountController.text,
                                ),
                                note: 'Payment for Order',
                                qrSource: 'MOB',
                                source: 'COLLECTION',
                                merchantId: int.parse(
                                  widget.rdclDetailModel
                                      .eCollectAgentMerchantID!,
                                ),
                              ),
                              widget.rdclDetailModel.eCollectToken!,
                            ),
                          );

                          // Close confirmation dialog.
                          Navigator.of(dialogContext).pop(true);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: home1,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          "Confirm & Pay",
                          style: TextStyle(
                            fontSize: 13,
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
        );
      },
    );

  }

  // Future<void> paymentConfirmation(
  //     BuildContext pageContext,
  //     String name,
  //     String accNo,
  //     String custId,
  //     String email,
  //     String amt,
  //     ) {
  //   // Get PaymentBloc before opening the dialog
  //   final paymentBloc = pageContext.read<PaymentBloc>();
  //
  //   return showDialog(
  //     context: pageContext,
  //     barrierDismissible: false,
  //     builder: (dialogContext) {
  //       return Dialog(
  //         backgroundColor: Colors.transparent,
  //         elevation: 0,
  //         insetPadding: const EdgeInsets.symmetric(horizontal: 28),
  //         child: Container(
  //           padding: const EdgeInsets.all(20),
  //           decoration: BoxDecoration(
  //             color: const Color(0xFFF8F9FC),
  //             borderRadius: BorderRadius.circular(24),
  //           ),
  //           child: Column(
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //
  //               // Close button
  //               Align(
  //                 alignment: Alignment.centerRight,
  //                 child: InkWell(
  //                   onTap: () => Navigator.pop(dialogContext),
  //                   borderRadius: BorderRadius.circular(20),
  //                   child: Container(
  //                     padding: const EdgeInsets.all(6),
  //                     decoration: const BoxDecoration(
  //                       color: Color(0xFFEAECF2),
  //                       shape: BoxShape.circle,
  //                     ),
  //                     child: const Icon(
  //                       Icons.close_rounded,
  //                       size: 18,
  //                       color: Color(0xFF737D91),
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //
  //               // Payment icon
  //               Container(
  //                 height: 58,
  //                 width: 58,
  //                 decoration: BoxDecoration(
  //                   color: home1.withValues(alpha: 0.1),
  //                   borderRadius: BorderRadius.circular(18),
  //                 ),
  //                 child: const Icon(
  //                   Icons.account_balance_wallet_rounded,
  //                   color: home1,
  //                   size: 29,
  //                 ),
  //               ),
  //
  //               const SizedBox(height: 12),
  //
  //               // Title
  //               const Text(
  //                 "Confirm Payment",
  //                 style: TextStyle(
  //                   fontSize: 19,
  //                   fontWeight: FontWeight.w800,
  //                   color: Color(0xFF17213B),
  //                 ),
  //               ),
  //
  //               const SizedBox(height: 4),
  //
  //               const Text(
  //                 "Please review the payment details",
  //                 style: TextStyle(
  //                   fontSize: 11,
  //                   color: Color(0xFF8992A5),
  //                 ),
  //               ),
  //
  //               const SizedBox(height: 18),
  //
  //               // Payment details card
  //               Container(
  //                 width: double.infinity,
  //                 padding: const EdgeInsets.symmetric(
  //                   horizontal: 13,
  //                   vertical: 11,
  //                 ),
  //                 decoration: BoxDecoration(
  //                   color: const Color(0xFFF0F1F7),
  //                   borderRadius: BorderRadius.circular(13),
  //                   border: Border.all(
  //                     color: const Color(0xFFE5E7EF),
  //                   ),
  //                 ),
  //                 child: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   children: [
  //
  //                     const Text(
  //                       "PAYMENT DETAILS",
  //                       style: TextStyle(
  //                         color: Color(0xFF8992A5),
  //                         fontSize: 9,
  //                         letterSpacing: 0.8,
  //                         fontWeight: FontWeight.w700,
  //                       ),
  //                     ),
  //
  //                     const SizedBox(height: 8),
  //
  //                     Row(
  //                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                       children: [
  //                         const Text(
  //                           "Customer",
  //                           style: TextStyle(
  //                             color: Color(0xFF737D91),
  //                             fontSize: 11,
  //                           ),
  //                         ),
  //                         Flexible(
  //                           child: Text(
  //                             name,
  //                             textAlign: TextAlign.right,
  //                             style: const TextStyle(
  //                               color: Color(0xFF202A43),
  //                               fontSize: 12,
  //                               fontWeight: FontWeight.w600,
  //                             ),
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //
  //                     const SizedBox(height: 8),
  //
  //                     const Divider(
  //                       color: Color(0xFFDDE1EB),
  //                       height: 1,
  //                     ),
  //
  //                     const SizedBox(height: 8),
  //
  //                     Row(
  //                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                       children: [
  //                         const Text(
  //                           "Total Amount",
  //                           style: TextStyle(
  //                             color: Color(0xFF737D91),
  //                             fontSize: 11,
  //                           ),
  //                         ),
  //                         Text(
  //                           "₹ $amt",
  //                           style: const TextStyle(
  //                             color: home1,
  //                             fontSize: 18,
  //                             fontWeight: FontWeight.w800,
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //
  //               const SizedBox(height: 17),
  //
  //               const Text(
  //                 "Do you wish to proceed with the payment?",
  //                 textAlign: TextAlign.center,
  //                 style: TextStyle(
  //                   color: Color(0xFF737D91),
  //                   fontSize: 12,
  //                 ),
  //               ),
  //
  //               const SizedBox(height: 20),
  //
  //               // Action buttons
  //               Row(
  //                 children: [
  //
  //                   // Cancel button
  //                   Expanded(
  //                     child: OutlinedButton(
  //                       onPressed: () {
  //                         Navigator.pop(dialogContext);
  //                       },
  //                       style: OutlinedButton.styleFrom(
  //                         padding: const EdgeInsets.symmetric(
  //                           vertical: 13,
  //                         ),
  //                         side: const BorderSide(
  //                           color: Color(0xFFDDE1EB),
  //                         ),
  //                         shape: RoundedRectangleBorder(
  //                           borderRadius: BorderRadius.circular(12),
  //                         ),
  //                       ),
  //                       child: const Text(
  //                         "Cancel",
  //                         style: TextStyle(
  //                           color: Color(0xFF68738A),
  //                           fontSize: 13,
  //                           fontWeight: FontWeight.w600,
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //
  //                   const SizedBox(width: 10),
  //
  //                   // Confirm payment button
  //                   Expanded(
  //                     child: ElevatedButton(
  //                       onPressed: () {
  //
  //                         // Dispatch payment event
  //                         paymentBloc.add(
  //                           CashPaymentEvent(
  //                             QrPaymentRequestModel(
  //                               agentDetails: AgentDetails(
  //                                 agentName: widget.rdclDetailModel
  //                                     .eCollectMerchantName!,
  //                                 agentId: widget.rdclDetailModel
  //                                     .eCollectAgentId!,
  //                                 agentOrginId: widget.rdclDetailModel
  //                                     .eCollectAgentOriginId!,
  //                                 agentPhone: widget.rdclDetailModel
  //                                     .eCollectAgentNumber!,
  //                                 agentEmail: widget.rdclDetailModel
  //                                     .eCollectAgentEmail!,
  //                                 agentBranch: int.parse(
  //                                   widget.rdclDetailModel
  //                                       .eCollectAgentBranchCode!,
  //                                 ),
  //                               ),
  //                               customerDetails: CustomerDetails(
  //                                 customerName: customerName!,
  //                                 customerPhone: widget.rdclDetailModel
  //                                     .eCollectAgentNumber!,
  //                                 customerAccno: widget.rdclDetailModel
  //                                     .customerAccountNumber!,
  //                                 customerId: widget.rdclDetailModel
  //                                     .custId!,
  //                                 customerEmail: widget.rdclDetailModel
  //                                     .eCollectAgentEmail!,
  //                               ),
  //                               collectionType: widget.rdclDetailModel
  //                                   .eCollectCollectionType!,
  //                               amount: double.parse(
  //                                 amountController.text,
  //                               ),
  //                               note: 'Payment for Order',
  //                               qrSource: 'MOB',
  //                               source: 'COLLECTION',
  //                               merchantId: int.parse(
  //                                 widget.rdclDetailModel
  //                                     .eCollectAgentMerchantID!,
  //                               ),
  //                             ),
  //                             widget.rdclDetailModel.eCollectToken!,
  //                           ),
  //                         );
  //
  //                         // Close confirmation dialog
  //                         // Close RDCL Due Detail page
  //                         Navigator.of(pageContext).pop(true);
  //                       },
  //                       style: ElevatedButton.styleFrom(
  //                         backgroundColor: home1,
  //                         foregroundColor: Colors.white,
  //                         elevation: 0,
  //                         padding: const EdgeInsets.symmetric(
  //                           vertical: 13,
  //                         ),
  //                         shape: RoundedRectangleBorder(
  //                           borderRadius: BorderRadius.circular(12),
  //                         ),
  //                       ),
  //                       child: const Text(
  //                         "Confirm & Pay",
  //                         style: TextStyle(
  //                           fontSize: 13,
  //                           fontWeight: FontWeight.w700,
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ],
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }


  // Future<void> paymentConfirmation(
  //   BuildContext context,
  //   String name,
  //   String accNo,
  //   String custId,
  //   String email,
  //   String amt,
  // )
  // {
  //   return showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (BuildContext context) {
  //       return Dialog(
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(32),
  //         ),
  //         elevation: 0,
  //         backgroundColor: Colors.transparent,
  //         child: Container(
  //           padding: const EdgeInsets.all(28),
  //           decoration: BoxDecoration(
  //             color: white,
  //             borderRadius: BorderRadius.circular(32),
  //             boxShadow: [
  //               BoxShadow(
  //                 color: Colors.black.withValues(alpha: 0.1),
  //                 blurRadius: 30,
  //                 offset: const Offset(0, 10),
  //               ),
  //             ],
  //           ),
  //           child: Column(
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //               // Animated icon
  //               Container(
  //                 width: 90,
  //                 height: 90,
  //                 decoration: BoxDecoration(
  //                   color: Colors.red.withValues(alpha: 0.1),
  //                   shape: BoxShape.circle,
  //                 ),
  //                 child: const Icon(
  //                   Icons.payment,
  //                   color: Colors.red,
  //                   size: 45,
  //                 ),
  //               ),
  //               const SizedBox(height: 20),
  //
  //               Text(
  //                 "Confirm Payment",
  //                 style: GoogleFonts.poppins(
  //                   fontSize: 24,
  //                   fontWeight: FontWeight.w700,
  //                   color: Colors.grey[800],
  //                 ),
  //               ),
  //               const SizedBox(height: 12),
  //
  //               Container(
  //                 padding: const EdgeInsets.all(16),
  //                 decoration: BoxDecoration(
  //                   color: Colors.grey[50],
  //                   borderRadius: BorderRadius.circular(20),
  //                 ),
  //                 child: Column(
  //                   children: [
  //                     _buildConfirmationRow("Customer", name),
  //                     const SizedBox(height: 10),
  //                     _buildConfirmationRow("Amount", "Rs. $amt",
  //                         isAmount: true),
  //                   ],
  //                 ),
  //               ),
  //               const SizedBox(height: 24),
  //
  //               Text(
  //                 "Do you wish to proceed with the payment?",
  //                 textAlign: TextAlign.center,
  //                 style: GoogleFonts.poppins(
  //                   color: Colors.grey[600],
  //                   fontSize: 15,
  //                   height: 1.5,
  //                 ),
  //               ),
  //               const SizedBox(height: 28),
  //
  //               Row(
  //                 children: [
  //                   // Cancel button
  //                   Expanded(
  //                     child: OutlinedButton(
  //                       onPressed: () => Navigator.pop(context),
  //                       style: OutlinedButton.styleFrom(
  //                         padding: const EdgeInsets.symmetric(vertical: 16),
  //                         side: BorderSide(color: home1.withValues(alpha: 0.3)),
  //                         shape: RoundedRectangleBorder(
  //                           borderRadius: BorderRadius.circular(16),
  //                         ),
  //                         backgroundColor: Colors.transparent,
  //                       ),
  //                       child: Text(
  //                         "No, Cancel",
  //                         style: GoogleFonts.poppins(
  //                           color: Colors.grey[600],
  //                           fontWeight: FontWeight.w600,
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                   const SizedBox(width: 12),
  //
  //                   // Confirm button
  //                   Expanded(
  //                     child: ElevatedButton(
  //                       onPressed: () {
  //                         context.read<PaymentBloc>().add(CashPaymentEvent(
  //                             QrPaymentRequestModel(
  //                                 agentDetails: AgentDetails(
  //                                     agentName: widget.rdclDetailModel.eCollectMerchantName!,
  //                                     agentId: widget.rdclDetailModel.eCollectAgentId!,
  //                                     agentOrginId: widget.rdclDetailModel.eCollectAgentOriginId!,
  //                                     agentPhone: widget.rdclDetailModel.eCollectAgentNumber!,
  //                                     agentEmail: widget.rdclDetailModel.eCollectAgentEmail!,
  //                                     agentBranch:
  //                                         int.parse(widget.rdclDetailModel.eCollectAgentBranchCode!)),
  //                                 customerDetails: CustomerDetails(
  //                                     customerName: customerName!,
  //                                     customerPhone: widget.rdclDetailModel.eCollectAgentNumber!,
  //                                     customerAccno: widget.rdclDetailModel.customerAccountNumber!,
  //                                     customerId: widget.rdclDetailModel.custId!,
  //                                     customerEmail: widget.rdclDetailModel.eCollectAgentEmail!),
  //                                 collectionType: widget.rdclDetailModel.eCollectCollectionType!,
  //                                 amount: double.parse(amountController.text),
  //                                 note: 'Payment for Order',
  //                                 qrSource: 'MOB',
  //                                 source: 'COLLECTION',
  //                                 merchantId:
  //                                     int.parse(widget.rdclDetailModel.eCollectAgentMerchantID!)),widget.rdclDetailModel. eCollectToken!));
  //                         // merchantId: 1)));
  //                         // getCashTrans(
  //                         //   token: token,
  //                         //   customerName: name,
  //                         //   custPhoneNumber: customerNumber,
  //                         //   custAcNumber: accNo,
  //                         //   custId: custId,
  //                         //   custEmail: email,
  //                         //   phoneNumber: agentMobile,
  //                         //   entityId: agentId,
  //                         //   note: "Payment For Agent $agentName",
  //                         //   amount: amt,
  //                         // );
  //                         Navigator.pop(context, true);
  //                         Navigator.pop(context, true);
  //                         showProgressDialog(context);
  //                       },
  //                       style: ElevatedButton.styleFrom(
  //                         backgroundColor: Colors.red,
  //                         padding: const EdgeInsets.symmetric(vertical: 16),
  //                         shape: RoundedRectangleBorder(
  //                           borderRadius: BorderRadius.circular(16),
  //                         ),
  //                         elevation: 0,
  //                       ),
  //                       child: Text(
  //                         "Yes, Pay",
  //                         style: GoogleFonts.poppins(
  //                           color: white,
  //                           fontWeight: FontWeight.w600,
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ],
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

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
    final pageContext = context;
    amountController.clear();

    await showModalBottomSheet<void>(
      context: pageContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final maxDue = duemAount?.toDouble() ?? 0.0;
        bool showOtherPaymentOptions = false;

        return StatefulBuilder(
          builder: (context, setSheetState) {
            final enteredAmount =
                double.tryParse(amountController.text) ?? 0;

            final isValid =
                enteredAmount > 0 && enteredAmount <= maxDue;

            // Reuse the same request model for QR and Link.
            QrPaymentRequestModel buildPaymentRequest() {
              return QrPaymentRequestModel(
                agentDetails: AgentDetails(
                  agentName: widget.rdclDetailModel
                      .eCollectMerchantName!,
                  agentId: widget.rdclDetailModel
                      .eCollectAgentId!,
                  agentOrginId: widget.rdclDetailModel
                      .eCollectAgentOriginId!,
                  agentPhone: widget.rdclDetailModel
                      .eCollectAgentNumber!,
                  agentEmail: widget.rdclDetailModel
                      .eCollectAgentEmail!,
                  agentBranch: int.parse(
                    widget.rdclDetailModel
                        .eCollectAgentBranchCode!,
                  ),
                ),
                customerDetails: CustomerDetails(
                  customerName: customerName!,
                  customerPhone: widget.rdclDetailModel
                      .eCollectAgentNumber!,
                  customerAccno: widget.rdclDetailModel
                      .customerAccountNumber!,
                  customerId: widget.rdclDetailModel.custId!,
                  customerEmail: widget.rdclDetailModel
                      .eCollectAgentEmail!,
                ),
                collectionType: widget.rdclDetailModel
                    .eCollectCollectionType!,
                amount: double.parse(amountController.text),
                note: 'Payment for Order',
                qrSource: 'MOB',
                source: 'COLLECTION',
                merchantId: int.parse(
                  widget.rdclDetailModel
                      .eCollectAgentMerchantID!,
                ),
              );
            }

            return Container(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 9,
                bottom: MediaQuery.of(context).viewInsets.bottom + 12,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(22),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Drag indicator
                    Center(
                      child: Container(
                        width: 32,
                        height: 3,
                        decoration: BoxDecoration(
                          color: const Color(0xFFDDE1E8),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Header
                    const Center(
                      child: Text(
                        "Make a Payment",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF172B4D),
                        ),
                      ),
                    ),

                    const SizedBox(height: 2),

                    const Center(
                      child: Text(
                        "Enter amount and select payment method",
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF8792A5),
                        ),
                      ),
                    ),

                    const SizedBox(height: 13),

                    // Outstanding amount
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1F6),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "OUTSTANDING AMOUNT",
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF9D456A),
                            ),
                          ),
                          Text(
                            "₹ ${maxDue.toStringAsFixed(2)}",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFD91D68),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 13),

                    // Payment amount heading
                    const Text(
                      "PAYMENT AMOUNT",
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: Color(0xFF64748B),
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Amount input
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAFBFD),
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: const Color(0xFFEA307B),
                          width: 1.1,
                        ),
                      ),
                      child: TextField(
                        controller: amountController,
                        keyboardType:
                        const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF172B4D),
                        ),
                        decoration: const InputDecoration(
                          prefixText: "₹ ",
                          prefixStyle: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFEA307B),
                          ),
                          hintText: "0.00",
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                        ),
                        onChanged: (_) {
                          setSheetState(() {});
                        },
                      ),
                    ),

                    if (enteredAmount > maxDue)
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          "Amount cannot exceed outstanding balance",
                          style: TextStyle(
                            fontSize: 9,
                            color: Colors.red,
                          ),
                        ),
                      ),

                    const SizedBox(height: 12),

                    // Quick select
                    const Text(
                      "QUICK SELECT",
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF64748B),
                      ),
                    ),

                    const SizedBox(height: 7),

                    Row(
                      children: [
                        Expanded(
                          child: _quickAmountButton(
                            "₹500",
                            500,
                            maxDue,
                            setSheetState,
                            amountController,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: _quickAmountButton(
                            "₹2,500",
                            2500,
                            maxDue,
                            setSheetState,
                            amountController,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: _quickAmountButton(
                            "Full Due",
                            maxDue,
                            maxDue,
                            setSheetState,
                            amountController,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Payment methods heading
                    const Text(
                      "SELECT PAYMENT METHOD",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: Color(0xFF64748B),
                      ),
                    ),

                    const SizedBox(height: 10),

                    if (isValid) ...[
                      // =================================
                      // PRIMARY QR PAYMENT OPTION
                      // =================================
                      InkWell(
                        onTap: () {
                          selectedMethod = "QR";

                          pageContext.read<PaymentBloc>().add(
                            QrPaymentEvent(
                              buildPaymentRequest(),
                              widget.rdclDetailModel.eCollectToken!,
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(13),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: 17,
                            horizontal: 12,
                          ),
                          decoration: BoxDecoration(
                            color: home1.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              color: home1
                                  .withOpacity(0.3),
                            ),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.qr_code_rounded,
                                size: 34,
                                color: home1,
                              ),
                              const SizedBox(height: 7),
                              const Text(
                                "QR Payment",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: home1,
                                ),
                              ),
                              const SizedBox(height: 3),
                              const Text(
                                "Generate QR and collect payment",
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 7),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: home1,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  "PREFERRED PAYMENT METHOD",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 8,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // =================================
                      // OTHER PAYMENT OPTIONS BUTTON
                      // =================================
                      OutlinedButton(
                        onPressed: () {
                          setSheetState(() {
                            showOtherPaymentOptions =
                            !showOtherPaymentOptions;
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF64748B),
                          side: const BorderSide(
                            color: Color(0xFFDDE1E8),
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              showOtherPaymentOptions
                                  ? "Hide Other Payment Options"
                                  : "Other Payment Options",
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Icon(
                              showOtherPaymentOptions
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                            ),
                          ],
                        ),
                      ),

                      // =================================
                      // CASH AND PAYMENT LINK
                      // =================================
                      if (showOtherPaymentOptions) ...[
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            // CASH
                            _compactPaymentOption(
                              icon: Icons.account_balance_wallet_rounded,
                              title: "Cash",
                              iconColor: const Color(0xFF159B69),
                              backgroundColor: const Color(0xFFE1F8EF),
                              onTap: () async {
                                final reason =
                                await _showCashReasonDialog(
                                  sheetContext,
                                );

                                // User cancelled reason dialog
                                if (reason == null) return;

                                selectedMethod = "CASH";
                                selectedCashReason = reason;

                                if (!pageContext.mounted) return;

                                Navigator.pop(sheetContext);

                                paymentConfirmation(
                                  pageContext,
                                  customerName!,
                                  widget.rdclDetailModel
                                      .customerAccountNumber!,
                                  widget.rdclDetailModel.custId!,
                                  "",
                                  amountController.text,
                                );
                              },
                            ),

                            const SizedBox(width: 10),

                            // PAYMENT LINK
                            _compactPaymentOption(
                              icon: Icons.link_rounded,
                              title: "Payment Link",
                              iconColor: const Color(0xFF2478D4),
                              backgroundColor: const Color(0xFFE3F1FF),
                              onTap: () {
                                selectedMethod = "LINK";

                                pageContext.read<PaymentBloc>().add(
                                  LinkPaymentEvent(
                                    buildPaymentRequest(),
                                    widget.rdclDetailModel.eCollectToken!,
                                  ),
                                );

                                Navigator.pop(sheetContext);
                              },
                            ),
                          ],
                        ),
                      ],
                    ] else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F5F8),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Text(
                          "Enter a valid payment amount to continue.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF8792A5),
                          ),
                        ),
                      ),

                    const SizedBox(height: 12),

                    // Security footer
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          color: Color(0xFF16A36A),
                          size: 12,
                        ),
                        SizedBox(width: 4),
                        Text(
                          "Secure payment processing",
                          style: TextStyle(
                            fontSize: 9,
                            color: Color(0xFF8792A5),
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
      },
    );
  }



  Future<String?> _showCashReasonDialog(BuildContext context) async {
    return showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      height: 44,
                      width: 44,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFFCE7F3),
                            Color(0xFFF3E8FF),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.payments_rounded,
                        color: Color(0xFFE82071),
                        size: 23,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Cash Collection",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF172B4D),
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            "Payment mode selection",
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF8792A5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                const Text(
                  "Why are you collecting cash?",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF344054),
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  "Please select a reason to continue with cash collection.",
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.5,
                    color: Color(0xFF8792A5),
                  ),
                ),

                const SizedBox(height: 16),

                _cashReasonTile(
                  dialogContext,
                  "Customer doesn't have UPI facility",
                  "NO_UPI",
                  Icons.account_balance_wallet_outlined,
                ),

                _cashReasonTile(
                  dialogContext,
                  "Customer prefers cash",
                  "CUSTOMER_PREFERENCE",
                  Icons.person_outline_rounded,
                ),

                _cashReasonTile(
                  dialogContext,
                  "QR / Technical issue",
                  "TECHNICAL_ISSUE",
                  Icons.qr_code_scanner_rounded,
                ),

                _cashReasonTile(
                  dialogContext,
                  "Other",
                  "OTHER",
                  Icons.more_horiz_rounded,
                ),

                const SizedBox(height: 10),

                // Cancel button
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      foregroundColor: const Color(0xFF64748B),
                    ),
                    child: const Text(
                      "Cancel",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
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

  Widget _cashReasonTile(
      BuildContext context,
      String title,
      String value,
      IconData icon,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Material(
        color: const Color(0xFFF8F9FC),
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: () {
            Navigator.pop(context, value);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 13,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: const Color(0xFFEAECF0),
                width: 0.8,
              ),
            ),
            child: Row(
              children: [
                Container(
                  height: 36,
                  width: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCE7F3),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: const Color(0xFFE82071),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF344054),
                    ),
                  ),
                ),

                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: Color(0xFF98A2B3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  // Future<void> _showBottomBar(BuildContext context) async {
  //
  //   final pageContext = context;   // <-- add this line
  //   amountController.clear();
  //
  //   await showModalBottomSheet<void>(
  //     context: context,
  //     isScrollControlled: true,
  //     backgroundColor: Colors.transparent,
  //     builder: (sheetContext) {
  //       final maxDue = duemAount?.toDouble() ?? 0.0;
  //
  //       return StatefulBuilder(
  //         builder: (context, setSheetState) {
  //           final enteredAmount =
  //               double.tryParse(amountController.text) ?? 0;
  //
  //           final isValid =
  //               enteredAmount > 0 && enteredAmount <= maxDue;
  //
  //           return Container(
  //             padding: EdgeInsets.only(
  //               left: 16,
  //               right: 16,
  //               top: 9,
  //               bottom: MediaQuery.of(context).viewInsets.bottom + 12,
  //             ),
  //             decoration: const BoxDecoration(
  //               color: Colors.white,
  //               borderRadius: BorderRadius.vertical(
  //                 top: Radius.circular(22),
  //               ),
  //             ),
  //             child: SingleChildScrollView(
  //               child: Column(
  //                 mainAxisSize: MainAxisSize.min,
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   // Drag indicator
  //                   Center(
  //                     child: Container(
  //                       width: 32,
  //                       height: 3,
  //                       decoration: BoxDecoration(
  //                         color: const Color(0xFFDDE1E8),
  //                         borderRadius: BorderRadius.circular(10),
  //                       ),
  //                     ),
  //                   ),
  //
  //                   const SizedBox(height: 12),
  //
  //                   // Header
  //                   const Center(
  //                     child: Text(
  //                       "Make a Payment",
  //                       style: TextStyle(
  //                         fontSize: 16,
  //                         fontWeight: FontWeight.w800,
  //                         color: Color(0xFF172B4D),
  //                       ),
  //                     ),
  //                   ),
  //
  //                   const SizedBox(height: 2),
  //
  //                   const Center(
  //                     child: Text(
  //                       "Enter amount and select payment method",
  //                       style: TextStyle(
  //                         fontSize: 10,
  //                         color: Color(0xFF8792A5),
  //                       ),
  //                     ),
  //                   ),
  //
  //                   const SizedBox(height: 13),
  //
  //                   // Outstanding amount
  //                   Container(
  //                     width: double.infinity,
  //                     padding: const EdgeInsets.symmetric(
  //                       horizontal: 13,
  //                       vertical: 9,
  //                     ),
  //                     decoration: BoxDecoration(
  //                       color: const Color(0xFFFFF1F6),
  //                       borderRadius: BorderRadius.circular(11),
  //                     ),
  //                     child: Row(
  //                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                       children: [
  //                         const Text(
  //                           "OUTSTANDING AMOUNT",
  //                           style: TextStyle(
  //                             fontSize: 9,
  //                             fontWeight: FontWeight.w700,
  //                             color: Color(0xFF9D456A),
  //                           ),
  //                         ),
  //                         Text(
  //                           "₹ ${maxDue.toStringAsFixed(2)}",
  //                           style: const TextStyle(
  //                             fontSize: 18,
  //                             fontWeight: FontWeight.w800,
  //                             color: Color(0xFFD91D68),
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //
  //                   const SizedBox(height: 13),
  //
  //                   // Payment amount
  //                   const Text(
  //                     "PAYMENT AMOUNT",
  //                     style: TextStyle(
  //                       fontSize: 9,
  //                       fontWeight: FontWeight.w800,
  //                       letterSpacing: 0.5,
  //                       color: Color(0xFF64748B),
  //                     ),
  //                   ),
  //
  //                   const SizedBox(height: 6),
  //
  //                   Container(
  //                     decoration: BoxDecoration(
  //                       color: const Color(0xFFFAFBFD),
  //                       borderRadius: BorderRadius.circular(11),
  //                       border: Border.all(
  //                         color: const Color(0xFFEA307B),
  //                         width: 1.1,
  //                       ),
  //                     ),
  //                     child: TextField(
  //                       controller: amountController,
  //                       keyboardType:
  //                       const TextInputType.numberWithOptions(
  //                         decimal: true,
  //                       ),
  //                       textAlign: TextAlign.center,
  //                       style: const TextStyle(
  //                         fontSize: 21,
  //                         fontWeight: FontWeight.w800,
  //                         color: Color(0xFF172B4D),
  //                       ),
  //                       decoration: const InputDecoration(
  //                         prefixText: "₹ ",
  //                         prefixStyle: TextStyle(
  //                           fontSize: 19,
  //                           fontWeight: FontWeight.w700,
  //                           color: Color(0xFFEA307B),
  //                         ),
  //                         hintText: "0.00",
  //                         border: InputBorder.none,
  //                         contentPadding: EdgeInsets.symmetric(
  //                           horizontal: 12,
  //                           vertical: 9,
  //                         ),
  //                       ),
  //                       onChanged: (_) => setSheetState(() {}),
  //                     ),
  //                   ),
  //
  //                   if (enteredAmount > maxDue)
  //                     const Padding(
  //                       padding: EdgeInsets.only(top: 4),
  //                       child: Text(
  //                         "Amount cannot exceed outstanding balance",
  //                         style: TextStyle(
  //                           fontSize: 9,
  //                           color: Colors.red,
  //                         ),
  //                       ),
  //                     ),
  //
  //                   const SizedBox(height: 12),
  //
  //                   // Quick select
  //                   const Text(
  //                     "QUICK SELECT",
  //                     style: TextStyle(
  //                       fontSize: 9,
  //                       fontWeight: FontWeight.w800,
  //                       color: Color(0xFF64748B),
  //                     ),
  //                   ),
  //
  //                   const SizedBox(height: 7),
  //
  //                   Row(
  //                     children: [
  //                       Expanded(
  //                         child: _quickAmountButton(
  //                           "₹500",
  //                           500,
  //                           maxDue,
  //                           setSheetState,
  //                           amountController,
  //                         ),
  //                       ),
  //                       const SizedBox(width: 7),
  //                       Expanded(
  //                         child: _quickAmountButton(
  //                           "₹2,500",
  //                           2500,
  //                           maxDue,
  //                           setSheetState,
  //                           amountController,
  //                         ),
  //                       ),
  //                       const SizedBox(width: 7),
  //                       Expanded(
  //                         child: _quickAmountButton(
  //                           "Full Due",
  //                           maxDue,
  //                           maxDue,
  //                           setSheetState,
  //                           amountController,
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //
  //                   const SizedBox(height: 16),
  //
  //                   // Payment methods heading
  //                   const Text(
  //                     "SELECT PAYMENT METHOD",
  //                     style: TextStyle(
  //                       fontSize: 10,
  //                       fontWeight: FontWeight.w800,
  //                       letterSpacing: 0.6,
  //                       color: Color(0xFF64748B),
  //                     ),
  //                   ),
  //
  //                   const SizedBox(height: 10),
  //
  //                   // Horizontal payment options
  //                   if (isValid)
  //                     Row(
  //                       children: [
  //                         // QR PAYMENT
  //                         _compactPaymentOption(
  //                           icon: Icons.qr_code_rounded,
  //                           title: "QR Code",
  //                           iconColor: const Color(0xFF6845C5),
  //                           backgroundColor: const Color(0xFFEDE9FF),
  //                           onTap: () {
  //                             selectedMethod = "QR";
  //
  //                             context.read<PaymentBloc>().add(
  //                               QrPaymentEvent(
  //                                 QrPaymentRequestModel(
  //                                   agentDetails: AgentDetails(
  //                                     agentName: widget.rdclDetailModel
  //                                         .eCollectMerchantName!,
  //                                     agentId: widget.rdclDetailModel
  //                                         .eCollectAgentId!,
  //                                     agentOrginId: widget.rdclDetailModel
  //                                         .eCollectAgentOriginId!,
  //                                     agentPhone: widget.rdclDetailModel
  //                                         .eCollectAgentNumber!,
  //                                     agentEmail: widget.rdclDetailModel
  //                                         .eCollectAgentEmail!,
  //                                     agentBranch: int.parse(
  //                                       widget.rdclDetailModel
  //                                           .eCollectAgentBranchCode!,
  //                                     ),
  //                                   ),
  //                                   customerDetails: CustomerDetails(
  //                                     customerName: customerName!,
  //                                     customerPhone: widget.rdclDetailModel
  //                                         .eCollectAgentNumber!,
  //                                     customerAccno: widget.rdclDetailModel
  //                                         .customerAccountNumber!,
  //                                     customerId:
  //                                     widget.rdclDetailModel.custId!,
  //                                     customerEmail: widget.rdclDetailModel
  //                                         .eCollectAgentEmail!,
  //                                   ),
  //                                   collectionType: widget.rdclDetailModel
  //                                       .eCollectCollectionType!,
  //                                   amount: double.parse(
  //                                       amountController.text),
  //                                   note: 'Payment for Order',
  //                                   qrSource: 'MOB',
  //                                   source: 'COLLECTION',
  //                                   merchantId: int.parse(
  //                                     widget.rdclDetailModel
  //                                         .eCollectAgentMerchantID!,
  //                                   ),
  //                                 ),
  //                                 widget.rdclDetailModel.eCollectToken!,
  //                               ),
  //                             );
  //                           },
  //                         ),
  //
  //                         const SizedBox(width: 8),
  //
  //                         // CASH PAYMENT
  //                         _compactPaymentOption(
  //                           icon: Icons.account_balance_wallet_rounded,
  //                           title: "Cash",
  //                           iconColor: const Color(0xFF159B69),
  //                           backgroundColor: const Color(0xFFE1F8EF),
  //                           onTap: () {
  //                             selectedMethod = "CASH";
  //
  //                             Navigator.pop(sheetContext);
  //
  //                             paymentConfirmation(
  //                               pageContext,
  //                               customerName!,
  //                               widget.rdclDetailModel
  //                                   .customerAccountNumber!,
  //                               widget.rdclDetailModel.custId!,
  //                               "",
  //                               amountController.text,
  //                             );
  //                           },
  //                         ),
  //
  //                         const SizedBox(width: 8),
  //
  //                         // PAYMENT LINK
  //                         _compactPaymentOption(
  //                           icon: Icons.link_rounded,
  //                           title: "Payment Link",
  //                           iconColor: const Color(0xFF2478D4),
  //                           backgroundColor: const Color(0xFFE3F1FF),
  //                           onTap: () {
  //                             Navigator.pop(sheetContext);
  //
  //                             context.read<PaymentBloc>().add(
  //                               LinkPaymentEvent(
  //                                 QrPaymentRequestModel(
  //                                   agentDetails: AgentDetails(
  //                                     agentName: widget.rdclDetailModel
  //                                         .eCollectMerchantName!,
  //                                     agentId: widget.rdclDetailModel
  //                                         .eCollectAgentId!,
  //                                     agentOrginId: widget.rdclDetailModel
  //                                         .eCollectAgentOriginId!,
  //                                     agentPhone: widget.rdclDetailModel
  //                                         .eCollectAgentNumber!,
  //                                     agentEmail: widget.rdclDetailModel
  //                                         .eCollectAgentEmail!,
  //                                     agentBranch: int.parse(
  //                                       widget.rdclDetailModel
  //                                           .eCollectAgentBranchCode!,
  //                                     ),
  //                                   ),
  //                                   customerDetails: CustomerDetails(
  //                                     customerName: customerName!,
  //                                     customerPhone: widget.rdclDetailModel
  //                                         .eCollectAgentNumber!,
  //                                     customerAccno: widget.rdclDetailModel
  //                                         .customerAccountNumber!,
  //                                     customerId:
  //                                     widget.rdclDetailModel.custId!,
  //                                     customerEmail: widget.rdclDetailModel
  //                                         .eCollectAgentEmail!,
  //                                   ),
  //                                   collectionType: widget.rdclDetailModel
  //                                       .eCollectCollectionType!,
  //                                   amount: double.parse(
  //                                       amountController.text),
  //                                   note: 'Payment for Order',
  //                                   qrSource: 'MOB',
  //                                   source: 'COLLECTION',
  //                                   merchantId: int.parse(
  //                                     widget.rdclDetailModel
  //                                         .eCollectAgentMerchantID!,
  //                                   ),
  //                                 ),
  //                                 widget.rdclDetailModel.eCollectToken!,
  //                               ),
  //                             );
  //                           },
  //                         ),
  //                       ],
  //                     )
  //                   else
  //                     Container(
  //                       width: double.infinity,
  //                       padding: const EdgeInsets.symmetric(
  //                         horizontal: 12,
  //                         vertical: 11,
  //                       ),
  //                       decoration: BoxDecoration(
  //                         color: const Color(0xFFF4F5F8),
  //                         borderRadius: BorderRadius.circular(11),
  //                       ),
  //                       child: const Text(
  //                         "Enter a valid payment amount to continue.",
  //                         textAlign: TextAlign.center,
  //                         style: TextStyle(
  //                           fontSize: 11,
  //                           color: Color(0xFF8792A5),
  //                         ),
  //                       ),
  //                     ),
  //
  //                   const SizedBox(height: 12),
  //
  //                   // Security footer
  //                   const Row(
  //                     mainAxisAlignment: MainAxisAlignment.center,
  //                     children: [
  //                       Icon(
  //                         Icons.shield_outlined,
  //                         color: Color(0xFF16A36A),
  //                         size: 12,
  //                       ),
  //                       SizedBox(width: 4),
  //                       Text(
  //                         "Secure payment processing",
  //                         style: TextStyle(
  //                           fontSize: 9,
  //                           color: Color(0xFF8792A5),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           );
  //         },
  //       );
  //     },
  //   );
  // }


  Widget _compactPaymentOption({
    required IconData icon,
    required String title,
    required Color iconColor,
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: 13,
            horizontal: 3,
          ),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: iconColor.withOpacity(0.15),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: iconColor,
                size: 24,
              ),
              const SizedBox(height: 7),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: iconColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _quickAmountButton(
      String label,
      double amount,
      double maxDue,
      StateSetter setSheetState,
      TextEditingController controller,
      ) {
    final valid = amount > 0 && amount <= maxDue;

    return OutlinedButton(
      onPressed: valid
          ? () {
        controller.text = amount.toStringAsFixed(2);
        setSheetState(() {});
      }
          : null,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 11),
        foregroundColor: const Color(0xFFEA307B),
        side: const BorderSide(color: Color(0xFFF0B6CE)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(9),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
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
                  merchantName: order.merchantName, collectionType: order.collectionType,
                ),
              ),
            ),
          );

          break;
        }
      }
    }
  }

  @override

  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF172B4D),
            size: 19,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          "Account Details",
          style: TextStyle(
            color: Color(0xFF172B4D),
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<PaymentBloc, PaymentState>(
            listener: (context, state) {
              if (state is QrPaymentLoaderState) {
                showProgressDialog(context);
              }

              if (state is QrPaymentSuccessState) {
                Navigator.pop(context);

                paymentOrderID =
                    state.qrPaymentSuccess.paymentResponseSuccess.orderId;

                if (selectedMethod == "Link") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PaymentLinkRequestUi(
                        customerMobileNumber: "",
                        paymentLink: state.qrPaymentSuccess
                            .paymentResponseSuccess.paymentUrl,
                      ),
                    ),
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NewQrCodePage(
                        paymentSessionId: state.qrPaymentSuccess
                            .paymentResponseSuccess.paymentUrl,
                        amount: amountController.text,
                        custName: customerName!,
                        custPhone: "custNumber",
                        custId: widget.rdclDetailModel.custId!,
                        orderID: paymentOrderID!,
                        merchantID:
                        widget.rdclDetailModel.eCollectAgentMerchantID!,
                        agentID: widget.rdclDetailModel.eCollectAgentId!,
                        token: widget.rdclDetailModel.eCollectToken!,
                      ),
                    ),
                  );
                }
              } else if (state is QrPaymentFailState) {
                Navigator.pop(context);
                Navigator.pop(context);
                showAlertDialog(
                  state.qrPaymentFail.paymentFailResponse.message,
                  context,
                );
              } else if (state is CashPaymentSuccessState) {
               // Navigator.pop(context);
                Navigator.pop(context);

                paymentOrderID = state.cashPaymentSuccess
                    .cashPaymentSuccessResponse.transactionId;

                _showSuccessMessage(
                  state.cashPaymentSuccess.cashPaymentSuccessResponse.message,
                );
              } else if (state is CashPaymentFailState) {
                Navigator.pop(context);
              }
            },
          ),
          BlocListener<PaymentTransactionBloc, TransactionState>(
            listener: _handleTransactionState,
          ),
        ],
        child: BlocConsumer<RdclDuelistBloc, RdclDuelistState>(builder: (context , state){
          {
            // if (state is RdclDueListLoaderState) {
            //   return const Center(child: CircularProgressIndicator());
            // }

            if (state is! RdclDueListSuccessState) {
              return _emptyState();
            }

            final list = state.rdclDulistSuccess
                .rdclduesListSuccessModel.rdclDuesList1?.data;

            if (list == null || list.isEmpty) {
              return _emptyState();
            }

            final item = list.first;

            customerName = item.name;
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

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // COMPACT ACCOUNT HEADER WITH DUE AMOUNT

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFEA307B),
                          Color(0xFFD91D68),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFEA307B)
                              .withValues(alpha: 0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              height: 34,
                              width: 34,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: const Icon(
                                Icons.account_balance_rounded,
                                color: Colors.white,
                                size: 19,
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "RDCL ACCOUNT",
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.8,
                                      color: Colors.white.withValues(alpha: 0.8),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    item.name?.trim() ?? "",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.verified_user_outlined,
                              color: Colors.white70,
                              size: 18,
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),
                        Container(
                          height: 1,
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                        const SizedBox(height: 10),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "ACCOUNT NUMBER",
                                    style: TextStyle(
                                      fontSize: 8,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.6,
                                      color: Colors.white.withValues(alpha: 0.75),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.accNo ?? "",
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  "OPEN DATE",
                                  style: TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white.withValues(alpha: 0.75),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatDate(item.openDate.toString()),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 11),

                        // DUE AMOUNT INTEGRATED INTO HEADER
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "TOTAL AMOUNT DUE",
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                            Text(
                              currency.format(item.dueAmount),
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isChecked
                          ? const Color(0xFFFFE5EF)
                          : const Color(0xFFFFF5F8),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isChecked
                            ? const Color(0xFFEA307B)
                            : const Color(0xFFF3B5CC),
                        width: isChecked ? 1.5 : 1,
                      ),
                    ),
                    child: InkWell(
                      onTap: () {
                        final selected = !isChecked;

                        setState(() {
                          isChecked = selected;
                        });

                        if (selected) {
                          _showBottomBar(context);
                        } else {
                          Navigator.of(context).pop();
                        }
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Row(
                        children: [
                          Container(
                            height: 34,
                            width: 34,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEA307B).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Icon(
                              isChecked
                                  ? Icons.check_circle_rounded
                                  : Icons.touch_app_rounded,
                              color: const Color(0xFFEA307B),
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isChecked
                                      ? "Account Selected"
                                      : "Select Account for Payment",
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFFB91C5C),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isChecked
                                      ? "This account is ready for payment"
                                      : "Tap here to proceed with payment",
                                  style: const TextStyle(
                                    fontSize: 9,
                                    color: Color(0xFF8B5268),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            isChecked
                                ? Icons.check_circle
                                : Icons.arrow_forward_ios_rounded,
                            color: const Color(0xFFEA307B),
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 13),

                  const Text(
                    "Installment Overview",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF172B4D),
                    ),
                  ),

                  const SizedBox(height: 9),

                  Row(
                    children: [
                      Expanded(
                        child: _statCard(
                          title: "TOTAL",
                          value: "$totalInstallments",
                          subtitle: "Installments",
                          icon: Icons.calendar_month_rounded,
                          color: const Color(0xFF4776D0),
                          background: const Color(0xFFEEF3FF),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _statCard(
                          title: "PAID",
                          value: "$paidInstallments",
                          subtitle: "Installments",
                          icon: Icons.check_circle_outline_rounded,
                          color: const Color(0xFF16A36A),
                          background: const Color(0xFFEAF8F1),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _statCard(
                          title: "DUE",
                          value: "$dueInstallments",
                          subtitle: "Installments",
                          icon: Icons.pending_actions_rounded,
                          color: const Color(0xFFEA307B),
                          background: const Color(0xFFFFEDF4),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 11),

                  // PAYMENT PROGRESS

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE9EDF4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Payment Progress",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF172B4D),
                          ),
                        ),
                        const SizedBox(height: 9),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              "${(progress * 100).toStringAsFixed(1)}%",
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFEA307B),
                              ),
                            ),
                            Text(
                              "$paidInstallments of $totalInstallments paid",
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor: const Color(0xFFF0F1F5),
                            valueColor:
                            const AlwaysStoppedAnimation<Color>(
                              Color(0xFFEA307B),
                            ),
                          ),
                        ),
                        const SizedBox(height: 11),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _progressInfo(
                              "Paid Amount",
                              currency.format(paidAmount),
                              const Color(0xFF16A36A),
                            ),
                            _progressInfo(
                              "Installment",
                              currency.format(item.installAmt),
                              const Color(0xFF4776D0),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ACCOUNT INFORMATION


                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: const Color(0xFFE9EDF4)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF172B4D).withValues(alpha: 0.035),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              height: 30,
                              width: 30,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFEAF2),
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: const Icon(
                                Icons.badge_outlined,
                                color: Color(0xFFEA307B),
                                size: 17,
                              ),
                            ),
                            const SizedBox(width: 9),
                            const Expanded(
                              child: Text(
                                "Customer Information",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF172B4D),
                                ),
                              ),
                            ),
                            const Text(
                              "ACCOUNT DETAILS",
                              style: TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: _detailTile(
                                icon: Icons.person_outline_rounded,
                                label: "CUSTOMER ID",
                                value: item.custId?.toString() ?? "-",
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: _detailTile(
                                icon: Icons.account_tree_outlined,
                                label: "BRANCH CODE",
                                value: item.brCode?.toString() ?? "-",
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

// Add this helper method inside your State class.



                ],
              ),
            );
          }
        },
            listener: (context, state){
if (state is RdclDueListLoaderState) {
  if(iscustListDialog == false){
    showProgressDialog(context);
    iscustListDialog= true;
  }

}
else if(state is RdclDueListSuccessState){
  if(iscustListDialog == true){
    Navigator.pop(context);
    iscustListDialog= false;
  }
}

else if(state is RdclDueListFailState){
if(iscustListDialog == true){
Navigator.pop(context);
iscustListDialog= false;
}
}

        })

      ),
    );
  }


  Widget _detailTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FC),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: const Color(0xFFEDF0F5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 16,
            color: const Color(0xFFEA307B),
          ),
          const SizedBox(height: 7),
          Text(
            label,
            style: const TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: Color(0xFF172B4D),
            ),
          ),
        ],
      ),
    );
  }

// COMPACT INSTALLMENT CARD

  Widget _statCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE9EDF4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 24,
            width: 24,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 13),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: Color(0xFF172B4D),
            ),
          ),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 8,
              color: Color(0xFF94A3B8),
            ),
          ),
        ],
      ),
    );
  }

  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     backgroundColor: const Color(0xFFF4F6FA),
  //
  //     appBar: AppBar(
  //       backgroundColor: Colors.white,
  //       elevation: 0,
  //       surfaceTintColor: Colors.transparent,
  //       leading: IconButton(
  //         icon: const Icon(
  //           Icons.arrow_back_ios_new_rounded,
  //           color: Color(0xFF172B4D),
  //           size: 19,
  //         ),
  //         onPressed: () => Navigator.pop(context),
  //       ),
  //       centerTitle: true,
  //       title: const Text(
  //         "Account Details",
  //         style: TextStyle(
  //           color: Color(0xFF172B4D),
  //           fontSize: 18,
  //           fontWeight: FontWeight.w700,
  //         ),
  //       ),
  //     ),
  //
  //     body: MultiBlocListener(
  //       listeners: [
  //         BlocListener<PaymentBloc, PaymentState>(
  //           listener: (context, state) {
  //             if (state is QrPaymentLoaderState) {
  //               showProgressDialog(context);
  //             }
  //
  //             if (state is QrPaymentSuccessState) {
  //               Navigator.pop(context);
  //
  //               paymentOrderID = state.qrPaymentSuccess
  //                   .paymentResponseSuccess.orderId;
  //
  //               if (selectedMethod == "Link") {
  //                 Navigator.push(
  //                   context,
  //                   MaterialPageRoute(
  //                     builder: (context) => PaymentLinkRequestUi(
  //                       customerMobileNumber: "",
  //                       paymentLink: state.qrPaymentSuccess
  //                           .paymentResponseSuccess.paymentUrl,
  //                     ),
  //                   ),
  //                 );
  //               } else {
  //                 Navigator.push(
  //                   context,
  //                   MaterialPageRoute(
  //                     builder: (context) => NewQrCodePage(
  //                       paymentSessionId: state.qrPaymentSuccess
  //                           .paymentResponseSuccess.paymentUrl,
  //                       amount: amountController.text,
  //                       custName: customerName!,
  //                       custPhone: "custNumber",
  //                       custId: widget.rdclDetailModel.custId!,
  //                       orderID: paymentOrderID!,
  //                       merchantID:
  //                       widget.rdclDetailModel.eCollectAgentMerchantID!,
  //                       token: widget.rdclDetailModel.eCollectToken!,
  //                     ),
  //                   ),
  //                 );
  //               }
  //             } else if (state is QrPaymentFailState) {
  //               Navigator.pop(context);
  //               Navigator.pop(context);
  //
  //               showAlertDialog(
  //                 state.qrPaymentFail.paymentFailResponse.message,
  //                 context,
  //               );
  //             } else if (state is CashPaymentSuccessState) {
  //               Navigator.pop(context);
  //               Navigator.pop(context);
  //
  //               paymentOrderID = state.cashPaymentSuccess
  //                   .cashPaymentSuccessResponse.transactionId;
  //
  //               _showSuccessMessage(
  //                 state.cashPaymentSuccess
  //                     .cashPaymentSuccessResponse.message,
  //               );
  //             } else if (state is CashPaymentFailState) {
  //               Navigator.pop(context);
  //             }
  //           },
  //         ),
  //       ],
  //
  //       child: BlocBuilder<RdclDuelistBloc, RdclDuelistState>(
  //         builder: (context, state) {
  //
  //           if (state is RdclDueListLoaderState) {
  //             return const Center(
  //               child: CircularProgressIndicator(),
  //             );
  //           }
  //
  //           if (state is! RdclDueListSuccessState) {
  //             return _emptyState();
  //           }
  //
  //           final list = state
  //               .rdclDulistSuccess
  //               .rdclduesListSuccessModel
  //               .rdclDuesList1
  //               ?.data;
  //
  //           if (list == null || list.isEmpty) {
  //             return _emptyState();
  //           }
  //
  //           final item = list.first;
  //
  //           customerName = item.name;
  //           duemAount = item.dueAmount;
  //
  //           final totalInstallments =
  //               int.tryParse(item.totalInstallment?.toString() ?? '0') ?? 0;
  //
  //           final paidInstallments =
  //               int.tryParse(item.paidInstallments?.toString() ?? '0') ?? 0;
  //
  //           final dueInstallments =
  //               int.tryParse(item.dueInstallments?.toString() ?? '0') ?? 0;
  //
  //           final paidAmount =
  //               double.tryParse(item.paidAmount?.toString() ?? '0') ?? 0;
  //
  //           final progress = totalInstallments > 0
  //               ? (paidInstallments / totalInstallments).clamp(0.0, 1.0)
  //               : 0.0;
  //
  //           final currency = NumberFormat.currency(
  //             locale: 'en_IN',
  //             symbol: '₹',
  //             decimalDigits: 2,
  //           );
  //
  //           return SingleChildScrollView(
  //             physics: const BouncingScrollPhysics(),
  //             padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
  //
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //
  //                 // ==========================================
  //                 // ACCOUNT HEADER - GRADIENT CARD
  //                 // ==========================================
  //
  //                 Container(
  //                   width: double.infinity,
  //                   padding: const EdgeInsets.all(19),
  //                   decoration: BoxDecoration(
  //                     gradient: const LinearGradient(
  //                       colors: [
  //                         Color(0xFFEA307B),
  //                         Color(0xFFD91D68),
  //                       ],
  //                       begin: Alignment.topLeft,
  //                       end: Alignment.bottomRight,
  //                     ),
  //                     borderRadius: BorderRadius.circular(20),
  //                     boxShadow: [
  //                       BoxShadow(
  //                         color: const Color(0xFFEA307B)
  //                             .withValues(alpha: 0.20),
  //                         blurRadius: 18,
  //                         offset: const Offset(0, 7),
  //                       ),
  //                     ],
  //                   ),
  //
  //                   child: Column(
  //                     crossAxisAlignment: CrossAxisAlignment.start,
  //                     children: [
  //
  //                       Row(
  //                         children: [
  //                           Container(
  //                             height: 42,
  //                             width: 42,
  //                             decoration: BoxDecoration(
  //                               color: Colors.white.withValues(alpha: 0.18),
  //                               borderRadius: BorderRadius.circular(12),
  //                             ),
  //                             child: const Icon(
  //                               Icons.account_balance_rounded,
  //                               color: Colors.white,
  //                               size: 22,
  //                             ),
  //                           ),
  //
  //                           const SizedBox(width: 12),
  //
  //                           Expanded(
  //                             child: Column(
  //                               crossAxisAlignment:
  //                               CrossAxisAlignment.start,
  //                               children: [
  //                                 Text(
  //                                   "RDCL ACCOUNT",
  //                                   style: TextStyle(
  //                                     fontSize: 10,
  //                                     fontWeight: FontWeight.w800,
  //                                     letterSpacing: 1.2,
  //                                     color: Colors.white.withValues(
  //                                       alpha: 0.8,
  //                                     ),
  //                                   ),
  //                                 ),
  //
  //                                 const SizedBox(height: 4),
  //
  //                                 Text(
  //                                   item.name?.trim() ?? "",
  //                                   maxLines: 1,
  //                                   overflow: TextOverflow.ellipsis,
  //                                   style: const TextStyle(
  //                                     fontSize: 16,
  //                                     fontWeight: FontWeight.w700,
  //                                     color: Colors.white,
  //                                   ),
  //                                 ),
  //                               ],
  //                             ),
  //                           ),
  //
  //                           const Icon(
  //                             Icons.verified_user_outlined,
  //                             color: Colors.white70,
  //                             size: 21,
  //                           ),
  //                         ],
  //                       ),
  //
  //                       const SizedBox(height: 22),
  //
  //                       Container(
  //                         height: 1,
  //                         color: Colors.white.withValues(alpha: 0.25),
  //                       ),
  //
  //                       const SizedBox(height: 11),
  //
  //                       Row(
  //                         crossAxisAlignment: CrossAxisAlignment.start,
  //                         children: [
  //
  //                           Expanded(
  //                             child: Column(
  //                               crossAxisAlignment:
  //                               CrossAxisAlignment.start,
  //                               children: [
  //                                 Text(
  //                                   "ACCOUNT NUMBER",
  //                                   style: TextStyle(
  //                                     fontSize: 9,
  //                                     fontWeight: FontWeight.w700,
  //                                     letterSpacing: 0.8,
  //                                     color: Colors.white.withValues(
  //                                       alpha: 0.75,
  //                                     ),
  //                                   ),
  //                                 ),
  //
  //                                 const SizedBox(height: 6),
  //
  //                                 Text(
  //                                   item.accNo ?? "",
  //                                   style: const TextStyle(
  //                                     fontSize: 17,
  //                                     fontWeight: FontWeight.w800,
  //                                     letterSpacing: 0.5,
  //                                     color: Colors.white,
  //                                   ),
  //                                 ),
  //                               ],
  //                             ),
  //                           ),
  //
  //                           const SizedBox(width: 10),
  //
  //                           Column(
  //                             crossAxisAlignment: CrossAxisAlignment.end,
  //                             children: [
  //                               Text(
  //                                 "OPEN DATE",
  //                                 style: TextStyle(
  //                                   fontSize: 9,
  //                                   fontWeight: FontWeight.w700,
  //                                   letterSpacing: 0.8,
  //                                   color: Colors.white.withValues(
  //                                     alpha: 0.75,
  //                                   ),
  //                                 ),
  //                               ),
  //
  //                               const SizedBox(height: 7),
  //
  //                               Text(
  //                                 _formatDate(item.openDate.toString()),
  //                                 style: const TextStyle(
  //                                   fontSize: 12,
  //                                   fontWeight: FontWeight.w700,
  //                                   color: Colors.white,
  //                                 ),
  //                               ),
  //                             ],
  //                           ),
  //                         ],
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //
  //                 const SizedBox(height: 17),
  //
  //                 // ==========================================
  //                 // AMOUNT DUE CARD
  //                 // ==========================================
  //
  //                 Container(
  //                   width: double.infinity,
  //                   padding: const EdgeInsets.all(18),
  //                   decoration: BoxDecoration(
  //                     color: Colors.white,
  //                     borderRadius: BorderRadius.circular(18),
  //                     border: Border.all(
  //                       color: const Color(0xFFE9EDF4),
  //                     ),
  //                     boxShadow: [
  //                       BoxShadow(
  //                         color: const Color(0xFF172B4D)
  //                             .withValues(alpha: 0.035),
  //                         blurRadius: 12,
  //                         offset: const Offset(0, 4),
  //                       ),
  //                     ],
  //                   ),
  //
  //                   child: Column(
  //                     crossAxisAlignment: CrossAxisAlignment.start,
  //                     children: [
  //
  //                       Row(
  //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                         children: [
  //                           const Text(
  //                             "TOTAL AMOUNT DUE",
  //                             style: TextStyle(
  //                               fontSize: 10,
  //                               fontWeight: FontWeight.w800,
  //                               letterSpacing: 0.8,
  //                               color: Color(0xFF64748B),
  //                             ),
  //                           ),
  //
  //                           Container(
  //                             padding: const EdgeInsets.symmetric(
  //                               horizontal: 9,
  //                               vertical: 5,
  //                             ),
  //                             decoration: BoxDecoration(
  //                               color: const Color(0xFFFFF3E5),
  //                               borderRadius: BorderRadius.circular(20),
  //                             ),
  //                             child: const Row(
  //                               children: [
  //                                 Icon(
  //                                   Icons.access_time_rounded,
  //                                   color: Color(0xFFDF8A25),
  //                                   size: 12,
  //                                 ),
  //                                 SizedBox(width: 4),
  //                                 Text(
  //                                   "Payment Pending",
  //                                   style: TextStyle(
  //                                     color: Color(0xFFDF8A25),
  //                                     fontSize: 9,
  //                                     fontWeight: FontWeight.w700,
  //                                   ),
  //                                 ),
  //                               ],
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //
  //                       const SizedBox(height: 8),
  //
  //                       Text(
  //                         currency.format(item.dueAmount),
  //                         style: const TextStyle(
  //                           fontSize: 29,
  //                           fontWeight: FontWeight.w800,
  //                           color: Color(0xFF172B4D),
  //                           letterSpacing: -0.6,
  //                         ),
  //                       ),
  //
  //                       const SizedBox(height: 15),
  //
  //                       Container(
  //                         height: 1,
  //                         color: const Color(0xFFEDEFF2),
  //                       ),
  //
  //                       const SizedBox(height: 12),
  //
  //                       InkWell(
  //                         onTap: () {
  //                           if (!isChecked) {
  //                             setState(() {
  //                               isChecked = true;
  //                             });
  //                             _showBottomBar(context);
  //                           } else {
  //                             setState(() {
  //                               isChecked = false;
  //                             });
  //                             Navigator.of(context).pop();
  //                           }
  //                         },
  //
  //                         borderRadius: BorderRadius.circular(10),
  //
  //                         child: Row(
  //                           children: [
  //
  //                             SizedBox(
  //                               width: 22,
  //                               height: 22,
  //                               child: Checkbox(
  //                                 value: isChecked,
  //                                 onChanged: (value) {
  //                                   setState(() {
  //                                     isChecked = value ?? false;
  //                                   });
  //
  //                                   if (isChecked) {
  //                                     _showBottomBar(context);
  //                                   } else {
  //                                     Navigator.of(context).pop();
  //                                   }
  //                                 },
  //                                 activeColor: const Color(0xFFEA307B),
  //                                 shape: RoundedRectangleBorder(
  //                                   borderRadius: BorderRadius.circular(5),
  //                                 ),
  //                                 visualDensity: VisualDensity.compact,
  //                               ),
  //                             ),
  //
  //                             const SizedBox(width: 8),
  //
  //                             const Text(
  //                               "Select this account",
  //                               style: TextStyle(
  //                                 fontSize: 12,
  //                                 fontWeight: FontWeight.w700,
  //                                 color: Color(0xFF334155),
  //                               ),
  //                             ),
  //
  //                             const Spacer(),
  //
  //                             Icon(
  //                               Icons.arrow_forward_rounded,
  //                               color: isChecked
  //                                   ? const Color(0xFFEA307B)
  //                                   : const Color(0xFF94A3B8),
  //                               size: 17,
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //
  //                 const SizedBox(height: 14),
  //
  //                 // ==========================================
  //                 // INSTALLMENT STATISTICS
  //                 // ==========================================
  //
  //                 const Text(
  //                   "Installment Overview",
  //                   style: TextStyle(
  //                     fontSize: 15,
  //                     fontWeight: FontWeight.w800,
  //                     color: Color(0xFF172B4D),
  //                   ),
  //                 ),
  //
  //                 const SizedBox(height: 12),
  //
  //                 Row(
  //                   children: [
  //
  //                     Expanded(
  //                       child: _statCard(
  //                         title: "TOTAL",
  //                         value: "$totalInstallments",
  //                         subtitle: "Installments",
  //                         icon: Icons.calendar_month_rounded,
  //                         color: const Color(0xFF4776D0),
  //                         background: const Color(0xFFEEF3FF),
  //                       ),
  //                     ),
  //
  //                     const SizedBox(width: 9),
  //
  //                     Expanded(
  //                       child: _statCard(
  //                         title: "PAID",
  //                         value: "$paidInstallments",
  //                         subtitle: "Installments",
  //                         icon: Icons.check_circle_outline_rounded,
  //                         color: const Color(0xFF16A36A),
  //                         background: const Color(0xFFEAF8F1),
  //                       ),
  //                     ),
  //
  //                     const SizedBox(width: 9),
  //
  //                     Expanded(
  //                       child: _statCard(
  //                         title: "DUE",
  //                         value: "$dueInstallments",
  //                         subtitle: "Installments",
  //                         icon: Icons.pending_actions_rounded,
  //                         color: const Color(0xFFEA307B),
  //                         background: const Color(0xFFFFEDF4),
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //
  //                 const SizedBox(height: 12),
  //
  //                 // ==========================================
  //                 // PAYMENT PROGRESS
  //                 // ==========================================
  //
  //                 Container(
  //                   width: double.infinity,
  //                   padding: const EdgeInsets.all(18),
  //                   decoration: BoxDecoration(
  //                     color: Colors.white,
  //                     borderRadius: BorderRadius.circular(18),
  //                     border: Border.all(
  //                       color: const Color(0xFFE9EDF4),
  //                     ),
  //                     boxShadow: [
  //                       BoxShadow(
  //                         color: const Color(0xFF172B4D)
  //                             .withValues(alpha: 0.03),
  //                         blurRadius: 10,
  //                         offset: const Offset(0, 3),
  //                       ),
  //                     ],
  //                   ),
  //
  //                   child: Column(
  //                     crossAxisAlignment: CrossAxisAlignment.start,
  //                     children: [
  //
  //                       const Text(
  //                         "Payment Progress",
  //                         style: TextStyle(
  //                           fontSize: 14,
  //                           fontWeight: FontWeight.w800,
  //                           color: Color(0xFF172B4D),
  //                         ),
  //                       ),
  //
  //                       const SizedBox(height: 15),
  //
  //                       Row(
  //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                         crossAxisAlignment: CrossAxisAlignment.end,
  //                         children: [
  //
  //                           Text(
  //                             "${(progress * 100).toStringAsFixed(1)}%",
  //                             style: const TextStyle(
  //                               fontSize: 27,
  //                               fontWeight: FontWeight.w800,
  //                               color: Color(0xFFEA307B),
  //                             ),
  //                           ),
  //
  //                           Text(
  //                             "$paidInstallments of $totalInstallments paid",
  //                             style: const TextStyle(
  //                               fontSize: 10,
  //                               fontWeight: FontWeight.w600,
  //                               color: Color(0xFF64748B),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //
  //                       const SizedBox(height: 12),
  //
  //                       ClipRRect(
  //                         borderRadius: BorderRadius.circular(20),
  //                         child: LinearProgressIndicator(
  //                           value: progress,
  //                           minHeight: 9,
  //                           backgroundColor: const Color(0xFFF0F1F5),
  //                           valueColor:
  //                           const AlwaysStoppedAnimation<Color>(
  //                             Color(0xFFEA307B),
  //                           ),
  //                         ),
  //                       ),
  //
  //                       const SizedBox(height: 16),
  //
  //                       Row(
  //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                         children: [
  //
  //                           _progressInfo(
  //                             "Paid Amount",
  //                             currency.format(paidAmount),
  //                             const Color(0xFF16A36A),
  //                           ),
  //
  //                           _progressInfo(
  //                             "Installment",
  //                             currency.format(item.installAmt),
  //                             const Color(0xFF4776D0),
  //                           ),
  //                         ],
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //
  //                 const SizedBox(height: 18),
  //
  //                 // ==========================================
  //                 // CUSTOMER INFORMATION
  //                 // ==========================================
  //
  //                 Container(
  //                   width: double.infinity,
  //                   padding: const EdgeInsets.all(18),
  //                   decoration: BoxDecoration(
  //                     color: Colors.white,
  //                     borderRadius: BorderRadius.circular(18),
  //                     border: Border.all(
  //                       color: const Color(0xFFE9EDF4),
  //                     ),
  //                   ),
  //
  //                   child: Column(
  //                     crossAxisAlignment: CrossAxisAlignment.start,
  //                     children: [
  //
  //                       const Row(
  //                         children: [
  //                           Icon(
  //                             Icons.person_outline_rounded,
  //                             color: Color(0xFFEA307B),
  //                             size: 19,
  //                           ),
  //                           SizedBox(width: 8),
  //                           Text(
  //                             "Account Information",
  //                             style: TextStyle(
  //                               fontSize: 14,
  //                               fontWeight: FontWeight.w800,
  //                               color: Color(0xFF172B4D),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //
  //                       const SizedBox(height: 17),
  //
  //                       _infoRow(
  //                         "Customer ID",
  //                         item.custId?.toString() ?? "-",
  //                       ),
  //
  //                       const SizedBox(height: 13),
  //
  //                       _divider(),
  //
  //                       const SizedBox(height: 13),
  //
  //                       _infoRow(
  //                         "Branch Code",
  //                         item.brCode?.toString() ?? "-",
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           );
  //         },
  //       ),
  //     ),
  //   );
  // }
  //
  //
  // Widget _statCard({
  //   required String title,
  //   required String value,
  //   required String subtitle,
  //   required IconData icon,
  //   required Color color,
  //   required Color background,
  // }) {
  //   return Container(
  //     padding: const EdgeInsets.symmetric(
  //       horizontal: 8,
  //       vertical: 10,
  //     ),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(15),
  //       border: Border.all(
  //         color: const Color(0xFFE9EDF4),
  //       ),
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Container(
  //           height: 25,
  //           width: 25,
  //           decoration: BoxDecoration(
  //             color: background,
  //             borderRadius: BorderRadius.circular(9),
  //           ),
  //           child: Icon(
  //             icon,
  //             color: color,
  //             size: 14,
  //           ),
  //         ),
  //
  //         const SizedBox(height: 12),
  //
  //         Text(
  //           title,
  //           style: TextStyle(
  //             fontSize: 8,
  //             fontWeight: FontWeight.w800,
  //             letterSpacing: 0.5,
  //             color: color,
  //           ),
  //         ),
  //
  //         const SizedBox(height: 3),
  //
  //         Text(
  //           value,
  //           style: const TextStyle(
  //             fontSize: 19,
  //             fontWeight: FontWeight.w800,
  //             color: Color(0xFF172B4D),
  //           ),
  //         ),
  //
  //         const SizedBox(height: 2),
  //
  //         Text(
  //           subtitle,
  //           maxLines: 1,
  //           overflow: TextOverflow.ellipsis,
  //           style: const TextStyle(
  //             fontSize: 8,
  //             color: Color(0xFF94A3B8),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _progressInfo(
      String label,
      String value,
      Color color,
      ) {
    return Flexible(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 7,
                width: 7,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 5),

          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: Color(0xFF172B4D),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF172B4D),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Minimal visual
            Container(
              height: 112,
              width: 112,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3F7),
                borderRadius: BorderRadius.circular(32),
              ),
              child: const Icon(
                Icons.manage_search_rounded,
                size: 55,
                color: Color(0xFFEA307B),
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              "Nothing here yet",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.8,
                color: Color(0xFF172B4D),
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              "We couldn't find any details for this account.\nPlease check the account number and try again.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.7,
                color: Color(0xFF8A94A6),
              ),
            ),

            const SizedBox(height: 26),

            // Subtle account reference
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F6F8),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.account_circle_outlined,
                    size: 15,
                    color: Color(0xFF8491A5),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    widget.rdclDetailModel.customerAccountNumber!,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF526078),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget _emptyState() {
  //   return Center(
  //     child: Padding(
  //       padding: const EdgeInsets.all(25),
  //       child: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           Image.asset(
  //             "assets/images/no_data.png",
  //             height: 125,
  //             opacity: const AlwaysStoppedAnimation(0.3),
  //           ),
  //           const SizedBox(height: 15),
  //           const Icon(
  //             Icons.warning_amber_rounded,
  //             size: 25,
  //             color: Color(0xFFEA307B),
  //           ),
  //           const SizedBox(height: 8),
  //           const Text(
  //             "No Details Found",
  //             style: TextStyle(
  //               fontSize: 15,
  //               fontWeight: FontWeight.w700,
  //               color: Color(0xFF172B4D),
  //             ),
  //           ),
  //           const SizedBox(height: 6),
  //           Text(
  //             "Account Number: ${widget.rdclDetailModel.customerAccountNumber}",
  //             textAlign: TextAlign.center,
  //             style: const TextStyle(
  //               fontSize: 11,
  //               color: Color(0xFF64748B),
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // Widget _label(String text) {
  //   return Text(
  //     text,
  //     style: TextStyle(
  //       fontSize: 9,
  //       fontWeight: FontWeight.w800,
  //       letterSpacing: 0.9,
  //       color: Colors.grey.shade500,
  //     ),
  //   );
  // }

  // Widget _financialColumn({
  //   required String label,
  //   required String value,
  //   double valueSize = 14,
  //   bool alignEnd = false,
  //   bool alignCenter = false,
  // })
  // {
  //   CrossAxisAlignment alignment;
  //
  //   if (alignEnd) {
  //     alignment = CrossAxisAlignment.end;
  //   } else if (alignCenter) {
  //     alignment = CrossAxisAlignment.center;
  //   } else {
  //     alignment = CrossAxisAlignment.start;
  //   }
  //
  //   return Column(
  //     crossAxisAlignment: alignment,
  //     children: [
  //       _label(label),
  //       const SizedBox(height: 5),
  //       Text(
  //         value,
  //         maxLines: 2,
  //         overflow: TextOverflow.ellipsis,
  //         style: TextStyle(
  //           fontSize: valueSize,
  //           fontWeight: FontWeight.w700,
  //           color: const Color(0xFF30363D),
  //         ),
  //       ),
  //     ],
  //   );
  // }

  Widget _divider() {
    return Container(
      height: 1,
      color: const Color(0xFFEDEFF2),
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


/*  Widget _financialLabel(String text) {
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
  }*/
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