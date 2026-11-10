import 'package:e_Collect/data/e_collect_bloc/daily_deposit_bloc/daily_deposit_bloc.dart';
import 'package:e_Collect/domain/model/daily_deposit/daily_deposit_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/colors.dart';
import '../../core/utils.dart';
import '../../data/e_collect_bloc/payment_bloc/payment_bloc.dart';
import '../../domain/model/e_collect/payment/qr_request_model/qr_request_model.dart';
import '../merchant/pages/payment_link_page.dart' show textPrimary, textSecondary;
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
class DailyDeposit extends StatefulWidget {
  final EcollectMerchantModel ecollectMerchantModel;

  const DailyDeposit({super.key, required this.ecollectMerchantModel});

  @override
  State<DailyDeposit> createState() => _DailyDepositState();
}

class _DailyDepositState extends State<DailyDeposit> {
  bool _isProgressShowing = false;
  final TextEditingController searchController = TextEditingController();
  final Map<String, TextEditingController> _amountControllers = {};
  final Map<String, String> _selectedPaymentMethods = {};

  @override
  void initState() {
    context.read<DailyDepositBloc>().add(DailyEventDeposit(DailyDepositRequest(
        agentID: '1032',
        branchID: '01',
        pageNumber: 0,
        pageSize: 0,
        accountNumber: '',
        customerName: '')));
    searchController.addListener(_onSearchChanged);
    super.initState();
  }
  TextEditingController _getAmountController(String accountNumber) {
    return _amountControllers.putIfAbsent(
      accountNumber,
          () => TextEditingController(),
    );
  }

  void _onSearchChanged(){
    context.read<DailyDepositBloc>().add(DailyDepositSearchFilter(searchController.text));
  }
  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: buildAppBar(),
        body: Column(
          children: [
            _buildSearchField(),
            BlocConsumer<DailyDepositBloc, DailyDepositState>(
                builder: (BuildContext context, DailyDepositState state) {
              if (state is DailyDepositSuccessState) {

                var response = state.dailyDepositOkModel.dailyDepositSuccess.customerList;
                return Expanded(
                  child: ListView.builder(
                    itemCount: response.totalCount,
                    itemBuilder: (BuildContext context, int index) {
                      return
                        Container(
                        width: double.infinity,
                        margin: const EdgeInsets.all(10),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: home1.withValues(alpha:0.12),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: home1.withValues(alpha: 0.06),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  height: 45,
                                  width: 45,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        home1,
                                        home1.withValues(alpha: 0.7),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Text(
                                    response.data[index].customerName[0]
                                        .toUpperCase(),
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        response.data[index].customerName,
                                        style: const TextStyle(
                                          color: Color(0xFF172033),
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.account_balance_wallet_outlined,
                                            size: 14,
                                            color: Colors.grey.shade600,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            response.data[index].schemeName
                                                .toUpperCase(),
                                            style: TextStyle(
                                              color: Colors.grey.shade600,
                                              fontSize: 11,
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
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F8EF),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    "ACTIVE",
                                    style: TextStyle(
                                      color: Color(0xFF159957),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Divider(
                              color: Colors.grey.shade200,
                              height: 1,
                            ),
                            const SizedBox(height: 5),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "ACCOUNT NUMBER",
                                      style: TextStyle(
                                        color: Colors.blue.shade500,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      response.data[index].accountNumber,
                                      style: TextStyle(
                                        color: Color(0xFF172033),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: home1.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 15,
                                    color: home1,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),

// PAYMENT COLLECTION SECTION
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7FA),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: home1.withValues(alpha: 0.12),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [

                                  // SECTION TITLE
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.payments_outlined,
                                        color: home1,
                                        size: 19,
                                      ),
                                      const SizedBox(width: 8),
                                      const Text(
                                        "Collect Payment",
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF172033),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 14),

                                  // AMOUNT INPUT
                                  const Text(
                                    "COLLECTION AMOUNT",
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.7,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),

                                  const SizedBox(height: 7),

                                  TextField(
                                    controller: _getAmountController(
                                      response.data[index].accountNumber,
                                    ),
                                    keyboardType: const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: "Enter amount",
                                      prefixIcon: const Icon(
                                        Icons.currency_rupee,
                                        size: 20,
                                      ),
                                      filled: true,
                                      fillColor: Colors.white,
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 13,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                          color: home1.withValues(alpha: 0.15),
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                          color: home1.withValues(alpha: 0.15),
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                          color: home1,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 16),

                                  // PAYMENT METHOD
                                  const Text(
                                    "PAYMENT METHOD",
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.7,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),

                                  const SizedBox(height: 9),

                                  Row(
                                    children: [
                                      _paymentMethodOption(
                                        accountNumber: response.data[index].accountNumber,
                                        title: "QR",
                                        icon: Icons.qr_code_2_rounded,
                                      ),

                                      const SizedBox(width: 8),

                                      _paymentMethodOption(
                                        accountNumber: response.data[index].accountNumber,
                                        title: "Cash",
                                        icon: Icons.payments_outlined,
                                      ),

                                      const SizedBox(width: 8),

                                      _paymentMethodOption(
                                        accountNumber: response.data[index].accountNumber,
                                        title: "Link",
                                        icon: Icons.link_rounded,
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 16),

                                  // SUBMIT BUTTON
                                  SizedBox(
                                    width: double.infinity,
                                    height: 46,
                                    child: ElevatedButton.icon(
                                      onPressed: () {
                                        final accountNumber =
                                            response.data[index].accountNumber;

                                        final amount = _getAmountController(
                                          accountNumber,
                                        ).text.trim();

                                        final method =
                                        _selectedPaymentMethods[accountNumber];

                                        if (amount.isEmpty ||
                                            double.tryParse(amount) == null ||
                                            double.parse(amount) <= 0) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text("Please enter a valid amount"),
                                            ),
                                          );
                                          return;
                                        }

                                        if (method == null) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text("Please select a payment method"),
                                            ),
                                          );
                                          return;
                                        }

                                        _submitCollection(
                                          customer: response.data[index],
                                          amount: amount,
                                          method: method,
                                        );
                                      },
                                      icon: const Icon(
                                        Icons.send_rounded,
                                        size: 17,
                                      ),
                                      label: const Text(
                                        "Submit Collection",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: home1,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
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

              return SizedBox();
            }, listener: (BuildContext context, DailyDepositState state) {
              if (state is DailyDepositLoaderState) {
                _isProgressShowing = true;
                showProgressDialog(context);
              }
              if (state is DailyDepositSuccessState) {
                if (_isProgressShowing)
                  {
                    _isProgressShowing = false;
                    Navigator.pop(context);
                  }
              }
            }),
          ],
        ));
  }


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
    required dynamic customer,
    required String amount,
    required String method,
  })
  {
    switch (method) {
      case "QR":
      // Call your existing QR payment function.
      // Pass customer and amount.

        break;

      case "Cash":
      // Call your existing cash collection function.

        break;

      case "Link":
      // Call your existing payment link function.

        break;
    }
  }

  Widget _paymentMethodOption({
    required String accountNumber,
    required String title,
    required IconData icon,
  })
  {
    final isSelected =
        _selectedPaymentMethods[accountNumber] == title;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          setState(() {
            _selectedPaymentMethods[accountNumber] = title;
          });
          switch(title){
            case "QR":
              _createQrPayment();

            case "Cash":
              _showCashConfirmation();

            case "Link":
              _createLinkPayment();
          }
          print(title);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(
            vertical: 11,
            horizontal: 4,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? home1.withValues(alpha: 0.10)
                : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected
                  ? home1
                  : Colors.grey.withValues(alpha: 0.25),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 22,
                color: isSelected
                    ? home1
                    : Colors.grey.shade600,
              ),
              const SizedBox(height: 5),
              Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? home1
                      : Colors.grey.shade700,
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  size: 12,
                  color: home1,
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _createQrPayment() {
    context.read<PaymentBloc>().add(
      QrPaymentEvent(
        _buildPaymentRequest(),
        widget.ecollectMerchantModel.eCollectUserToken!,
      ),
    );
  }
  void _createLinkPayment() {
    context.read<PaymentBloc>().add(
      LinkPaymentEvent(
        _buildPaymentRequest(),
        widget.ecollectMerchantModel.eCollectUserToken!,
      ),
    );
  }
  void _createCashPayment() {
    context.read<PaymentBloc>().add(
      CashPaymentEvent(
        _buildPaymentRequest(),
        widget.ecollectMerchantModel.eCollectUserToken!,
      ),
    );
  }
  QrPaymentRequestModel _buildPaymentRequest() {
    return QrPaymentRequestModel(
      agentDetails: AgentDetails(
        agentName: widget.ecollectMerchantModel.eCollectMerchantName!,
        agentId: widget.ecollectMerchantModel.eCollectAgentId!,
        agentOrginId: widget.ecollectMerchantModel.eCollectExternalAgentId!,
        agentPhone: widget.ecollectMerchantModel.eCollectAgentNumber!,
        agentEmail: widget.ecollectMerchantModel.eCollectAgentEmail!,
        agentBranch: int.parse(
          widget.ecollectMerchantModel.eCollectAgentBranchCode!,
        ),
      ),
      customerDetails: CustomerDetails(
        customerName: "widget.rdDetailsModel.custName!",
        customerPhone: widget.ecollectMerchantModel.eCollectAgentNumber!,
        customerAccno: "widget.rdDetailsModel.accNo!",
        customerId: "",
        customerEmail: widget.ecollectMerchantModel.eCollectAgentEmail!,
      ),
      collectionType: widget.ecollectMerchantModel.eCollectCollectionType!,
      amount: double.parse(_amountControllers.values.toString()),
      note: 'Payment for Order',
      qrSource: 'MOB',
      source: 'COLLECTION',
      merchantId: int.parse(
        widget.ecollectMerchantModel.eCollectAgentMerchantID!,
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
                        "formattedAmount",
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
                              "customerName",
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
                              "maskedAccount",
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
