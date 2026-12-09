import 'dart:async';

import 'package:e_Collect/core/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/colors.dart';
import '../../../data/e_collect_bloc/transaction_bloc/transaction_bloc.dart';
import '../../../domain/model/e_collect/transaction_report/transaction_ok_report.dart';
import 'ecollect_transaction_detail.dart';

class EcollectTransactionReport extends StatefulWidget {
  final String eCollectMerchantID;
  final String eCollectAgentID;
  final String eCollectMerchantName;
  final String eCollectToken;

  const EcollectTransactionReport(
      {super.key,
      required this.eCollectMerchantID,
      required this.eCollectAgentID,
      required this.eCollectMerchantName,
      required this.eCollectToken});

  @override
  State<EcollectTransactionReport> createState() =>
      EcollectTransactionReportState();
}

class EcollectTransactionReportState extends State<EcollectTransactionReport> {
  Timer? _searchDebounce;
  String selectedValue = "This Week";

  //String selectedDateFilter = "All";
  bool showProgress = false;
  String selectedStatusFilter = "All";
  bool sendIconVisibility = false;
  TextEditingController searchNameController = TextEditingController();
  int selectedIndex = 0;

  // ---- NEW: date-range filter state ----
  DateTimeRange? customRange; // used only when selectedValue == "Custom Range"
  final List<String> filterItems = [
    "Today",
    "This Week",
    "This Month",
    "Last Month",
    "Custom Range",
  ];

  final List<String> statusFilters = [
    "All",
    "Success",
    "Pending",
  ];

  // ---- NEW: payment mode / transaction type filter state ----
  String selectedPaymentModeFilter = "All";
  final List<String> paymentModeFilters = [
    "All",
    "RD",
    "Loan",
    "Cash",
    "UPI",
  ];

  // ---- NEW: search text kept in state for filtering ----
  String searchQuery = "";

  void getTransactionReport() {
    if (!mounted) return;
    context.read<PaymentTransactionBloc>().add(GetTransactionByMerchant(
        widget.eCollectMerchantID,
        widget.eCollectAgentID,
        widget.eCollectToken));
  }

  @override
  void initState() {
    super.initState();
    getTransactionReport();
  }

//venad
  @override
  void dispose() {
    _searchDebounce?.cancel();
    searchNameController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------
  // FILTER HELPERS
  // ---------------------------------------------------------------------

  /// Returns the (start, end) DateTime bounds for the currently selected
  /// quick filter, or the custom range the user picked.
  DateTimeRange _resolveDateRange() {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final todayEnd = todayStart
        .add(const Duration(days: 1))
        .subtract(const Duration(milliseconds: 1));
    print("selectedValue $selectedValue");
    setState(() {
      selectedValue = selectedValue;
    });
    switch (selectedValue) {
      case "Today":
        return DateTimeRange(start: todayStart, end: todayEnd);

      case "This Week":
      // Week starts on Monday
        final weekStart = todayStart.subtract(Duration(days: now.weekday - 1));
        final weekEnd = weekStart
            .add(const Duration(days: 7))
            .subtract(const Duration(milliseconds: 1));
        return DateTimeRange(start: weekStart, end: weekEnd);

      case "This Month":
        final monthStart = DateTime(now.year, now.month, 1);
        final monthEnd = DateTime(now.year, now.month + 1, 1)
            .subtract(const Duration(milliseconds: 1));
        return DateTimeRange(start: monthStart, end: monthEnd);

      case "Last Month":
        final lastMonthStart = DateTime(now.year, now.month - 1, 1);
        final lastMonthEnd = DateTime(now.year, now.month, 1)
            .subtract(const Duration(milliseconds: 1));
        return DateTimeRange(start: lastMonthStart, end: lastMonthEnd);

      case "Custom Range":
        if (customRange != null) return customRange!;
        return DateTimeRange(start: todayStart, end: todayEnd);

      default:
        return DateTimeRange(start: todayStart, end: todayEnd);
    }
  }

  /// transaction list coming from the bloc.
  List<dynamic> _applyFilters(List<PaymentTransaction> data) {
    final query = searchQuery.trim().toLowerCase();
    return data.where((transaction) {
      final matchesName = query.isEmpty ||
          transaction.customerName.toString().toLowerCase().contains(query) ||
          transaction.status.toLowerCase().contains(query);

      final matchesPaymentMode = selectedPaymentModeFilter == "All" ||
          transaction.paymentMode.toUpperCase() ==
              selectedPaymentModeFilter.toUpperCase();

      return matchesName && matchesPaymentMode;
    }).toList();
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              height: MediaQuery
                  .of(context)
                  .size
                  .height * 0.86,
              decoration: const BoxDecoration(
                color: Color(0xFFF8F9FB),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
              child: Column(
                children: [
                  // ============================================================
                  // HEADER
                  // ============================================================

                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                    child: Column(
                      children: [
                        // Handle
                        Container(
                          width: 38,
                          height: 4,
                          decoration: BoxDecoration(
                            color: const Color(0xFFD8DCE2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),

                        const SizedBox(height: 22),

                        Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    home1.withValues(alpha: 0.16),
                                    home1.withValues(alpha: 0.06),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Icon(
                                Icons.tune_rounded,
                                color: home1,
                                size: 22,
                              ),
                            ),

                            const SizedBox(width: 13),

                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Filter transactions",
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF111827),
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    "Refine your transaction history",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      color: Color(0xFF7B8491),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            GestureDetector(
                              onTap: () {
                                setSheetState(() {
                                  selectedValue = "This Week";
                                  selectedStatusFilter = "All";
                                  selectedPaymentModeFilter = "All";
                                  customRange = null;
                                });

                                setState(() {
                                  selectedPaymentModeFilter = "All";
                                });

                                context
                                    .read<PaymentTransactionBloc>()
                                    .add(
                                  GetTransactionByMerchant(
                                    widget.eCollectMerchantID,
                                    widget.eCollectAgentID,
                                    widget.eCollectToken,
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFE6E9EE),
                                  ),
                                ),
                                child: const Text(
                                  "Reset",
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF5E6672),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // ============================================================
                  // CONTENT
                  // ============================================================

                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        2,
                        20,
                        24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ======================================================
                          // DATE RANGE
                          // ======================================================

                          _modernFilterTitle(
                            title: "Date range",
                            subtitle: "When did the transaction happen?",
                          ),

                          const SizedBox(height: 12),

                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: filterItems.map((item) {
                              final bool selected =
                                  selectedValue == item;

                              return _modernFilterChip(
                                label: item,
                                selected: selected,
                                onTap: () {
                                  setSheetState(() {
                                    selectedValue = item;
                                    customRange = null;
                                  });
                                },
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: 10),

                          // Custom range
                          GestureDetector(
                            onTap: () async {
                              final now = DateTime.now();

                              final picked =
                              await showDateRangePicker(
                                context: sheetContext,
                                firstDate: DateTime(now.year - 2),
                                lastDate: now,
                                initialDateRange:
                                customRange ??
                                    DateTimeRange(
                                      start: now,
                                      end: now,
                                    ),
                                builder: (context, child) {
                                  return Theme(
                                    data: Theme.of(context).copyWith(
                                      colorScheme:
                                      ColorScheme.light(
                                        primary: home1,
                                      ),
                                    ),
                                    child: child!,
                                  );
                                },
                              );

                              if (picked == null) return;

                              setSheetState(() {
                                selectedValue = "Custom Range";

                                customRange = DateTimeRange(
                                  start: DateTime(
                                    picked.start.year,
                                    picked.start.month,
                                    picked.start.day,
                                  ),
                                  end: DateTime(
                                    picked.end.year,
                                    picked.end.month,
                                    picked.end.day,
                                    23,
                                    59,
                                    59,
                                  ),
                                );
                              });
                            },
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius:
                                BorderRadius.circular(15),
                                border: Border.all(
                                  color: selectedValue ==
                                      "Custom Range"
                                      ? home1.withValues(alpha: 0.45)
                                      : const Color(0xFFE5E8ED),
                                  width: selectedValue ==
                                      "Custom Range"
                                      ? 1.3
                                      : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color:
                                      home1.withValues(alpha: 0.09),
                                      borderRadius:
                                      BorderRadius.circular(11),
                                    ),
                                    child: Icon(
                                      Icons.calendar_today_rounded,
                                      size: 17,
                                      color: home1,
                                    ),
                                  ),

                                  const SizedBox(width: 12),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          selectedValue ==
                                              "Custom Range"
                                              ? "Custom range"
                                              : "Choose custom dates",
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight:
                                            FontWeight.w600,
                                            color:
                                            Color(0xFF202733),
                                          ),
                                        ),

                                        if (selectedValue ==
                                            "Custom Range" &&
                                            customRange != null) ...[
                                          const SizedBox(height: 3),
                                          Text(
                                            "${_formatDate(
                                                customRange!.start)}  —  "
                                                "${_formatDate(
                                                customRange!.end)}",
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight:
                                              FontWeight.w500,
                                              color: home1,
                                            ),
                                          ),
                                        ] else
                                          ...[
                                            const SizedBox(height: 3),
                                            const Text(
                                              "Select a specific transaction period",
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                color:
                                                Color(0xFF8A929D),
                                              ),
                                            ),
                                          ],
                                      ],
                                    ),
                                  ),

                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    size: 22,
                                    color: Color(0xFF9AA1AB),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 28),

                          // ======================================================
                          // STATUS
                          // ======================================================

                          _modernFilterTitle(
                            title: "Transaction status",
                            subtitle: "Filter by payment outcome",
                          ),

                          const SizedBox(height: 12),

                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: statusFilters.map((status) {
                              final bool selected =
                                  selectedStatusFilter == status;

                              return _modernFilterChip(
                                label: status,
                                selected: selected,
                                onTap: () {
                                  setSheetState(() {
                                    selectedStatusFilter = status;
                                  });
                                },
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: 28),

                          // ======================================================
                          // PAYMENT METHOD
                          // ======================================================

                          _modernFilterTitle(
                            title: "Payment method",
                            subtitle: "How was the payment made?",
                          ),

                          const SizedBox(height: 12),

                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children:
                            paymentModeFilters.map((mode) {
                              final bool selected =
                                  selectedPaymentModeFilter ==
                                      mode;

                              return _modernFilterChip(
                                label: mode,
                                selected: selected,
                                onTap: () {
                                  setSheetState(() {
                                    selectedPaymentModeFilter =
                                        mode;
                                  });
                                },
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),

                  // ============================================================
                  // BOTTOM ACTION
                  // ============================================================

                  Container(
                    padding: const EdgeInsets.fromLTRB(
                      20,
                      14,
                      20,
                      18,
                    ),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(22),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x10000000),
                          blurRadius: 18,
                          offset: Offset(0, -5),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      top: false,
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "CURRENT FILTER",
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                    color: Color(0xFF9AA1AB),
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  "$selectedValue  •  "
                                      "$selectedStatusFilter",
                                  maxLines: 1,
                                  overflow:
                                  TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF252B34),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 16),

                          SizedBox(
                            height: 50,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(sheetContext);

                                if (!mounted) return;

                                final range =
                                _resolveDateRange();

                                if (range == null) return;

                                context
                                    .read<PaymentTransactionBloc>()
                                    .add(
                                  GetTransactionByMerchantDateWithStatus(
                                    widget.eCollectMerchantID,
                                    widget.eCollectAgentID,
                                    range.start
                                        .toIso8601String()
                                        .replaceRange(
                                      10,
                                      null,
                                      "",
                                    ),
                                    range.end
                                        .toIso8601String()
                                        .replaceRange(
                                      10,
                                      null,
                                      "",
                                    ),
                                    selectedStatusFilter == "All"
                                        ? ""
                                        : selectedStatusFilter,
                                    widget.eCollectToken,
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                                backgroundColor: home1,
                                foregroundColor: Colors.white,
                                padding:
                                const EdgeInsets.symmetric(
                                  horizontal: 22,
                                ),
                                shape:
                                RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(15),
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_rounded,
                                    size: 18,
                                  ),
                                  SizedBox(width: 7),
                                  Text(
                                    "Apply filters",
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

// ============================================================================
// MODERN SECTION TITLE
// ============================================================================
  Widget _modernFilterTitle({
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
            letterSpacing: -0.25,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Color(0xFF64748B),
            letterSpacing: 0.1,
          ),
        ),
      ],
    );
  }


  Widget _modernFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: selected
              ? home1.withValues(alpha: 0.10)
              : Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: selected
                ? home1.withValues(alpha: 0.55)
                : const Color(0xFFE4E7EC),
            width: selected ? 1.2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              Container(
                width: 17,
                height: 17,
                decoration: BoxDecoration(
                  color: home1,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 11,
                ),
              ),
              const SizedBox(width: 7),
            ],

            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight:
                selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? home1
                    : const Color(0xFF4E5662),
              ),
            ),
          ],
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: buildAppBar(),
      body: Column(
        children: [
          // ─────────────────────────────────────────────
          // SEARCH + FILTER
          // ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: TextField(
                      controller: searchNameController,
                      onChanged: (value) {
                        _searchDebounce?.cancel();

                        _searchDebounce = Timer(
                          const Duration(milliseconds: 300),
                              () {
                            if (!mounted) return;

                            setState(() {
                              searchQuery = value.trim();
                              sendIconVisibility = searchQuery.isNotEmpty;
                            });
                          },
                        );
                      },
                      // onChanged: (value) {
                      //   setState(() {
                      //     searchQuery = value;
                      //     sendIconVisibility = value.trim().isNotEmpty;
                      //   });
                      // },
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: "Search transactions",
                        hintStyle: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 13,
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: Colors.grey.shade500,
                          size: 21,
                        ),
                        suffixIcon: sendIconVisibility
                            ? IconButton(
                          onPressed: () {
                            searchNameController.clear();
                            setState(() {
                              searchQuery = "";
                              sendIconVisibility = false;
                            });
                          },
                          icon: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: Colors.grey.shade500,
                          ),
                        )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 15,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                // Filter button
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: _openFilterSheet,
                  child: Container(
                    height: 50,
                    width: 50,
                    decoration: BoxDecoration(
                      color: home1.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Center(
                          child: Icon(
                            Icons.tune_rounded,
                            color: Colors.white,
                            size: 21,
                          ),
                        ),
                        if (_activeFilterCount() > 0)
                          Positioned(
                            right: -2,
                            top: -4,
                            child: Container(
                              height: 18,
                              width: 18,
                              decoration: BoxDecoration(
                                color: Colors.redAccent,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFF5F7FA),
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  "${_activeFilterCount()}",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ─────────────────────────────────────────────
          // ACTIVE FILTERS
          // ─────────────────────────────────────────────
          SizedBox(
            height: 42,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              children: [
                _filterPill(
                  icon: Icons.calendar_today_rounded,
                  text: selectedValue == "Custom Range" && customRange != null
                      ? "${_formatDate(customRange!.start)} - "
                      "${_formatDate(customRange!.end)}"
                      : selectedValue,
                  selected: true,
                ),
                if (selectedStatusFilter != "All")
                  _filterPill(
                    icon: Icons.check_circle_outline_rounded,
                    text: selectedStatusFilter,
                    selected: true,
                  ),
                if (selectedPaymentModeFilter != "All")
                  _filterPill(
                    icon: Icons.account_balance_wallet_outlined,
                    text: selectedPaymentModeFilter,
                    selected: true,
                  ),
                if (_activeFilterCount() > 0)
                  GestureDetector(
                    onTap: _clearFilters,
                    child: Container(
                      margin: const EdgeInsets.only(left: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.close_rounded,
                            size: 14,
                            color: Colors.grey.shade600,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "Clear",
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 6),


          Expanded(
            child:
            BlocListener<PaymentTransactionBloc, TransactionState>(
              listener: (context, state) {

                if (state is TransactionReportLoaderState) {

                  print("TransactionReportLoaderState");
                  if (!showProgress) {
                    showProgressDialog(context);
                    showProgress = true;
                  }

                } else if (state is TransactionReportSuccessState) {

                  print("TWO");

                  if (showProgress) {
                    Navigator.of(context, rootNavigator: true).pop();
                    showProgress = false;
                  }



                } else if (state is TransactionReportFailureState) {

                  if (showProgress) {
                    Navigator.of(context, rootNavigator: true).pop();
                    showProgress = false;
                  }

                }

              },
              child: BlocBuilder<PaymentTransactionBloc, TransactionState>(
                builder: (context, state) {

                  if (state is TransactionReportSuccessState) {

                    print("THREE");

                    final rawData =
                        state.transactionSuccessModel.transactionOkReport.data;

                    final data = _applyFilters(rawData);

                    if (data.isEmpty) {
                      return _emptyState();
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
                      itemCount: data.length,
                      itemBuilder: (context, index) {
                        return _transactionCard(context, data[index]);
                      },
                    );

                  } else if (state is TransactionReportFailureState) {

                    print(state.transactionFailModel.emptyTransaction);

                    return _emptyState();

                  }

                  return _emptyState();
                },
              ),
            )
          ),
        ],
      ),
    );
  }

// ═════════════════════════════════════════════════════
// MODERN APP BAR
// ═════════════════════════════════════════════════════

  AppBar buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFF5F7FA),
      elevation: 0,
      automaticallyImplyLeading: true,
      titleSpacing: 0,
      title: const Text(
        "Transactions",
        style: TextStyle(
          color: home1,
          fontSize: 23,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
      ),
    );
  }

// ═════════════════════════════════════════════════════
// FILTER COUNT
// ═════════════════════════════════════════════════════

  int _activeFilterCount() {
    int count = 0;

    if (selectedValue != "This Week") count++;
    if (selectedStatusFilter != "All") count++;
    if (selectedPaymentModeFilter != "All") count++;

    return count;
  }

// ═════════════════════════════════════════════════════
// FILTER PILL
// ═════════════════════════════════════════════════════

  Widget _filterPill({
    required IconData icon,
    required String text,
    bool selected = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: selected ? home1.withValues(alpha: 0.10) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: selected ? home1.withValues(alpha: 0.15) : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 14,
            color: selected ? home1 : Colors.grey.shade600,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: selected ? home1 : Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

// ═════════════════════════════════════════════════════
// TRANSACTION CARD
// ═════════════════════════════════════════════════════

  Widget _transactionCard(
      BuildContext context,
      PaymentTransaction transaction,
      ) {
    final String status =
        transaction.status?.toString().toLowerCase().trim() ?? '';

    final bool isPending = status.startsWith("pending");
    final bool isSuccess = status.startsWith("success");

    // Existing business behaviour: PENDING is displayed as Cancelled.
    final String displayStatus = isPending
        ? "Cancelled"
        : (transaction.status?.toString() ?? "Unknown");

    final Color statusColor = isSuccess
        ? const Color(0xFF16A34A)
        : const Color(0xFFDC2626);

    final Color statusBackground = isSuccess
        ? const Color(0xFFF0FDF4)
        : const Color(0xFFFEF2F2);

    final String rawCustomerName =
        transaction.customerName?.toString().trim() ?? '';

    final String customerName =
    rawCustomerName.isEmpty || rawCustomerName == "null"
        ? "Unknown Customer"
        : rawCustomerName;

    final String initial = customerName[0].toUpperCase();

    final String rawOrderId =
        transaction.transactionId?.toString().trim() ?? '';

    final String orderId =
    rawOrderId.isEmpty || rawOrderId == "null"
        ? "N/A"
        : rawOrderId;

    final String paymentMode =
        transaction.collectionType?.toString().toUpperCase() ?? "N/A";

    final String rawChannel =
        transaction.paymentChannel?.toString().trim().toUpperCase() ?? '';

    final String paymentChannel =
    rawChannel == "UNIFIED PAYMENTS INTENT INTERFACE"
        ? "UPI"
        : rawChannel.isEmpty || rawChannel == "NULL"
        ? "N/A"
        : rawChannel;

    final String formattedDate =
    DateFormat('dd MMM yyyy, hh:mm a')
        .format(transaction.createdAt);

    final IconData modeIcon = paymentMode == "LOAN"
        ? Icons.real_estate_agent_outlined
        : paymentMode == "RD"
        ? Icons.savings_outlined
        : Icons.account_balance_wallet_outlined;

    final IconData channelIcon = paymentChannel == "UPI"
        ? Icons.qr_code_rounded
        : Icons.payments_outlined;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: const Color(0xFFE9EAF0),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EcollectTransactionDetail(
                  paymentTransaction: PaymentTransaction(
                    id: transaction.id,
                    orderId: transaction.orderId,
                    transactionId: transaction.transactionId,
                    paymentGatewayTransactionId:
                    transaction.paymentGatewayTransactionId,
                    amount: transaction.amount,
                    currency: transaction.currency,
                    description: transaction.description,
                    customerName: transaction.customerName,
                    customerEmail: transaction.customerEmail,
                    customerPhone: transaction.customerPhone,
                    paymentMode: transaction.collectionType,
                    paymentChannel: paymentChannel,
                    status: isPending
                        ? "Cancelled"
                        : transaction.status,
                    responseCode: transaction.responseCode,
                    responseMessage: transaction.responseMessage,
                    createdAt: transaction.createdAt,
                    completedAt: transaction.completedAt,
                    merchantId: transaction.merchantId,
                    merchantName: transaction.agentName!,
                    collectionType: transaction.collectionType,
                  ),
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // CUSTOMER AND AMOUNT
                Row(
                  children: [
                    Container(
                      height: 34,
                      width: 34,
                      decoration: BoxDecoration(
                        color: home1.withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        initial,
                        style: GoogleFonts.inter(
                          color: home1,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                    const SizedBox(width: 9),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              color: const Color(0xFF18181B),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Customer",
                            style: GoogleFonts.inter(
                              color: const Color(0xFF9A9EA6),
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 6),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "₹ ${transaction.amount}",
                          maxLines: 1,
                          style: GoogleFonts.inter(
                            color: const Color(0xFF18181B),
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          "Amount",
                          style: GoogleFonts.inter(
                            color: const Color(0xFF9A9EA6),
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 9),

                // STATUS AND ORDER ID
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusBackground,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            height: 6,
                            width: 6,
                            decoration: BoxDecoration(
                              color: statusColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            displayStatus,
                            style: GoogleFonts.inter(
                              color: statusColor,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    Flexible(
                      child: Column(  mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            "Transaction ID",
                            style: GoogleFonts.inter(
                              color: const Color(0xFF9A9EA6),
                              fontSize: 9,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            orderId,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: GoogleFonts.inter(
                              color: const Color(0xFF858B96),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 9),

                // DATE AND TIME
                _transactionInfoItem(
                  icon: Icons.schedule_rounded,
                  label: "Date & Time",
                  value: formattedDate,
                ),

                const SizedBox(height: 8),

                // PAYMENT MODE AND CHANNEL
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _transactionInfoItem(
                        icon: modeIcon,
                        label: "Transaction Against",
                        value: paymentMode,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: _transactionInfoItem(
                        icon: channelIcon,
                        label: "Payment Channel",
                        value: paymentChannel,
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
  }


  Widget _transactionInfoItem({
    required IconData icon,
    required String label,
    required String value,
  })
  {
    final bool isUpi = value == "UPI";
    final bool isCash = value == "CASH";

    final Color iconColor = isUpi
        ? home1
        : isCash
        ? Colors.green
        : const Color(0xFF737780);

    final Color iconBackground = isUpi
        ? home1.withValues(alpha: 0.09)
        : isCash
        ? Colors.green.shade50
        : const Color(0xFFF5F6F8);

    return Row(
      children: [
        Container(
          height: 27,
          width: 27,
          decoration: BoxDecoration(
            color: iconBackground,
            borderRadius: BorderRadius.circular(7),
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 14,
            color: iconColor,
          ),
        ),

        const SizedBox(width: 7),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  color: const Color(0xFF9A9EA6),
                  fontSize: 9,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  color: const Color(0xFF3F4248),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

//   Widget _transactionCard(BuildContext context,
//       PaymentTransaction transaction,)
//   {
//     final status = transaction.status.toString().toLowerCase() ?? '';
//
//     final bool isPending = status.startsWith("pending");
//     final bool isSuccess = status.startsWith("success");
//
//     // Keep your existing business behaviour:
//     // PENDING is displayed as Cancelled.
//     final String displayStatus =
//     status == "pending" ? "Cancelled" : (transaction.status.toString() ??
//         "Unknown");
//
//     final Color statusColor = isPending
//         ? const Color(0xFFDC2626)
//         : isSuccess
//         ? const Color(0xFF16A34A)
//         : const Color(0xFFDC2626);
//
//     final Color statusBackground = isPending
//         ? const Color(0xFFFEF2F2)
//         : isSuccess
//         ? const Color(0xFFF0FDF4)
//         : const Color(0xFFFEF2F2);
//
//     final String customerName =
//     transaction.customerName
//         .toString()
//         .trim()
//         .isNotEmpty == true
//         ? transaction.customerName.toString().trim()
//         : "Unknown Customer";
//
//     final String initial = customerName.isNotEmpty
//         ? customerName[0].toUpperCase()
//         : "?";
//
//     final String orderId =
//     transaction.orderId
//         .toString()
//         .trim()
//         .isNotEmpty == true
//         ? transaction.orderId.toString()
//         : "N/A";
//
//     final String paymentMode =
//       //  transaction.paymentMode.toString().toUpperCase() ?? "N/A";
//         transaction.collectionType.toString().toUpperCase() ?? "N/A";
// print(paymentMode);
//     final String paymentChannel =
//         transaction.paymentChannel.toString().trim().toUpperCase() == "UNIFIED PAYMENTS INTENT INTERFACE"?"UPI":
//         transaction.paymentChannel.toString().toUpperCase() ?? "N/A";
//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(18),
//         border: Border.all(
//           color: const Color(0xFFE8E9ED),
//         ),
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(18),
//           onTap: () {
//             print("PASSED PAY MODE : ${transaction.collectionType}");
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (_) =>
//                     EcollectTransactionDetail(
//                       paymentTransaction: PaymentTransaction(
//                         id: transaction.id,
//                         orderId: transaction.orderId,
//                         transactionId: transaction.transactionId,
//                         paymentGatewayTransactionId:
//                         transaction.paymentGatewayTransactionId,
//                         amount: transaction.amount,
//                         currency: transaction.currency,
//                         description: transaction.description,
//                         customerName: transaction.customerName,
//                         customerEmail: transaction.customerEmail,
//                         customerPhone: transaction.customerPhone,
//                         paymentMode: transaction.collectionType,
//                         paymentChannel:
//                         transaction.paymentChannel.toString().trim().toUpperCase() == "UNIFIED PAYMENTS INTENT INTERFACE"?"UPI":
//                         transaction.paymentChannel,
//                         status: transaction.status == "PENDING"
//                             ? "Cancelled"
//                             : transaction.status,
//                         responseCode: transaction.responseCode,
//                         responseMessage: transaction.responseMessage,
//                         createdAt: transaction.createdAt,
//                         completedAt: transaction.completedAt,
//                         merchantId: transaction.merchantId,
//                         merchantName: transaction.merchantName, collectionType: transaction.collectionType,
//                       ),
//                     ),
//               ),
//             );
//           },
//           child: Padding(
//             padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//
//                 // =========================================================
//                 // CUSTOMER + AMOUNT
//                 // =========================================================
//
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//
//                     // Avatar
//                     Container(
//                       width: 42,
//                       height: 42,
//                       decoration: BoxDecoration(
//                         color: home1.withValues(alpha: 0.08),
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       alignment: Alignment.center,
//                       child: Text(
//                         initial,
//                         style: GoogleFonts.inter(
//                           color: home1,
//                           fontSize: 14,
//                           fontWeight: FontWeight.w700,
//                         ),
//                       ),
//                     ),
//
//                     const SizedBox(width: 11),
//
//                     // Customer
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//
//                           Text(
//                             customerName=="null"?"Unknown":customerName,
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis,
//                             style: GoogleFonts.inter(
//                               color: const Color(0xFF18181B),
//                               fontSize: 14,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//
//                           const SizedBox(height: 5),
//
//                           Text(
//                             "Customer",
//                             style: GoogleFonts.inter(
//                               color: const Color(0xFF9A9EA6),
//                               fontSize: 10,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//
//                     const SizedBox(width: 10),
//
//                     // Amount
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.end,
//                       children: [
//
//                         Text(
//                           "₹ ${transaction.amount}",
//                           style: GoogleFonts.inter(
//                             color: const Color(0xFF18181B),
//                             fontSize: 17,
//                             fontWeight: FontWeight.w700,
//                             letterSpacing: -0.3,
//                           ),
//                         ),
//
//                         const SizedBox(height: 5),
//
//                         Text(
//                           "Amount",
//                           style: GoogleFonts.inter(
//                             color: const Color(0xFF9A9EA6),
//                             fontSize: 9.5,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//
//                 const SizedBox(height: 15),
//
//                 // =========================================================
//                 // STATUS
//                 // =========================================================
//
//                 Container(
//                   width: double.infinity,
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 11,
//                     vertical: 9,
//                   ),
//                   decoration: BoxDecoration(
//                     color: statusBackground,
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: Row(
//                     children: [
//
//                       Container(
//                         width: 7,
//                         height: 7,
//                         decoration: BoxDecoration(
//                           color: statusColor,
//                           shape: BoxShape.circle,
//                         ),
//                       ),
//
//                       const SizedBox(width: 8),
//
//                       Text(
//                         displayStatus,
//                         style: GoogleFonts.inter(
//                           color: statusColor,
//                           fontSize: 11,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//
//                       const Spacer(),
//
//                       Icon(
//                         Icons.arrow_forward_ios_rounded,
//                         size: 11,
//                         color: statusColor.withValues(alpha: 0.6),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 const SizedBox(height: 10),
//
//                 // =========================================================
//                 // TRANSACTION DETAILS
//                 // =========================================================
//
//                 Row(
//                   children: [
//
//                     Expanded(
//                       child: _transactionInfoItem(
//                         icon: Icons.receipt_long_outlined,
//                         label: "Transaction ID",
//                         value: "#$orderId",
//                       ),
//                     ),
//
//                     const SizedBox(width: 10),
//
//                     Expanded(
//                       child: _transactionInfoItem(
//                         icon: Icons.schedule_outlined,
//                         label: "Date & Time",
//                         value: DateFormat(
//                           'dd MMM yyyy, hh:mm a',
//                         ).format(transaction.createdAt),
//                       ),
//                     ),
//                   ],
//                 ),
//
//                 const SizedBox(height: 10),
//
//                 // =========================================================
//                 // SEPARATOR
//                 // =========================================================
//
//                 Container(
//                   height: 1,
//                   color: const Color(0xFFF0F1F3),
//                 ),
//
//                 const SizedBox(height: 10),
//
//                 // =========================================================
//                 // PAYMENT INFORMATION
//                 // =========================================================
//
//                 Row(
//                   children: [
//
//                     Expanded(
//                       child: _transactionInfoItem(
//                         icon:
//                         // Icons.real_estate_agent
//                         paymentMode == "LOAN"?
//                             Icons.real_estate_agent_outlined:
//                         paymentMode == "RD"?
//                         Icons.read_more:
//                         Icons.account_balance_wallet_outlined,
//                         label: "Payment Mode",
//                         value: paymentMode,
//                       ),
//                     ),
//
//                     Container(
//                       width: 1,
//                       height: 30,
//                       color: const Color(0xFFE8E9ED),
//                     ),
//
//                     const SizedBox(width: 14),
//
//                     Expanded(
//                       child: _transactionInfoItem(
//                         icon: paymentChannel =="UPI"
//                             || paymentChannel =="UNIFIED PAYMENTS INTENT INTERFACE"
//                             ?
//                              Icons.qr_code:
//
//                         Icons.monetization_on,
//                         label: "Channel",
//                         value: paymentChannel,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _transactionInfoItem({
//     required IconData icon,
//     required String label,
//     required String value,
//   }) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Container(
//           width: 30,
//           height: 30,
//           decoration: BoxDecoration(
//             color:
//             value == "UPI"|| value == "UNIFIED PAYMENTS INTENT INTERFACE"?
//             home1.withValues(alpha: 0.1): value == "CASH"? Colors.green.shade50: const Color(0xFFF6F7F9),
//             borderRadius: BorderRadius.circular(8),
//           ),
//           alignment: Alignment.center,
//           child: Icon(
//             icon,
//             size: 15,
//             color:
//                 value == "UPI"|| value == "UNIFIED PAYMENTS INTENT INTERFACE"?
//                 home1: value == "CASH"? Colors.green: const Color(0xFF737780),
//           ),
//         ),
//
//         const SizedBox(width: 8),
//
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 label,
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//                 style: GoogleFonts.inter(
//                   color: const Color(0xFF9A9EA6),
//                   fontSize: 9.5,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//
//               const SizedBox(height: 3),
//
//               Text(
//                 value,
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//                 style: GoogleFonts.inter(
//                   color: const Color(0xFF3F4248),
//                   fontSize: 10.5,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Premium transaction icon
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: home1.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: home1.withValues(alpha: 0.10),
                  width: 1,
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.receipt_long_rounded,
                  size: 30,
                  color: home1.withValues(alpha: 0.75),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "No transactions yet",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
                color: Color(0xFF171717),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              "There are no transactions matching\n"
                  "your current filters.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade600,
              ),
            ),

            const SizedBox(height: 18),

            // Small fintech-style hint
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.grey.shade200,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.tune_rounded,
                    size: 14,
                    color: Colors.grey.shade500,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "Adjust your filters",
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade600,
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



  void _clearFilters() {
    setState(() {
      selectedValue = "This Week";
      selectedStatusFilter = "All";
      selectedPaymentModeFilter = "All";
      customRange = null;
    });

    context.read<PaymentTransactionBloc>().add(
      GetTransactionByMerchant(
        widget.eCollectMerchantID,
        widget.eCollectAgentID,
        widget.eCollectToken,
      ),
    );
  }


  String _formatDate(DateTime d) {
    return "${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(
        2, '0')}/${d.year}";
  }
}



// ─────────────────────────────────────────────
// TRANSACTIONS
// ─────────────────────────────────────────────
/*  Expanded(
            child: BlocListener<PaymentTransactionBloc, TransactionState>(
              listener: (context, state) {
                if (state is TransactionReportLoaderState) {
                  print("ONE");
                  showProgressDialog(context);
                }

                if (state is TransactionReportSuccessState ||
                    state is TransactionReportFailureState) {
                  print("TWO");
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                }
              },
              child: BlocBuilder<PaymentTransactionBloc, TransactionState>(
                builder: (context, state) {
                  if (state is TransactionReportSuccessState) {
                    print("THREE");
                    final rawData =
                        state.transactionSuccessModel
                            .transactionOkReport.data;

                    final data = _applyFilters(rawData);

                    if (data.isEmpty) {
                      return _emptyState();
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
                      itemCount: data.length,
                      itemBuilder: (context, index) {
                        return _transactionCard(
                          context,
                          data[index],
                        );
                      },
                    );
                  }
else{
                    if (Navigator.of(context).canPop()) {
                      print("FOUR");
                      Navigator.of(context).pop();
                    }
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),*/
// Widget _emptyState() {
//   return Center(
//     child: Padding(
//       padding: const EdgeInsets.all(30),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             height: 76,
//             width: 76,
//             decoration: BoxDecoration(
//               color: home1.withValues(alpha: 0.08),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(
//               Icons.receipt_long_outlined,
//               size: 34,
//               color: home1,
//             ),
//           ),
//           const SizedBox(height: 18),
//           const Text(
//             "No transactions found",
//             style: TextStyle(
//               fontSize: 16,
//               fontWeight: FontWeight.w800,
//             ),
//           ),
//           const SizedBox(height: 7),
//           Text(
//             "Try changing your filters or search.",
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               fontSize: 12,
//               color: Colors.grey.shade500,
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }

// ═════════════════════════════════════════════════════
// CLEAR FILTERS
// ═════════════════════════════════════════════════════
// Widget build(BuildContext context) {
//   return Scaffold(
//     backgroundColor: const Color(0xFFF7F8FA),
//     appBar: buildAppBar(),
//     body: Column(
//       children: [
//         // Search + Filter
//         Padding(
//           padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
//           child: Row(
//             children: [
//               Expanded(
//                 child: Container(
//                   height: 48,
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(14),
//                     border: Border.all(
//                       color: Colors.grey.shade200,
//                     ),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withValues(alpha: 0.03),
//                         blurRadius: 8,
//                         offset: const Offset(0, 2),
//                       ),
//                     ],
//                   ),
//                   child: TextField(
//                     controller: searchNameController,
//                     onChanged: (value) {
//                       setState(() {
//                         sendIconVisibility = value.trim().length > 2;
//                         // live-filter as the user types
//                         searchQuery = value;
//                       });
//                     },
//                     onSubmitted: (_) => _runSearch(),
//                     textInputAction: TextInputAction.search,
//                     decoration: InputDecoration(
//                       hintText: "Search by name",
//                       hintStyle: TextStyle(
//                         color: Colors.grey.shade500,
//                         fontSize: 13,
//                       ),
//                       prefixIcon: Icon(
//                         Icons.search_rounded,
//                         color: home1.withValues(alpha: 0.5),
//                         size: 21,
//                       ),
//                       suffixIcon: sendIconVisibility
//                           ? IconButton(
//                         onPressed: _runSearch,
//                         icon: Icon(
//                           color: home1.withValues(alpha: 0.5),
//                           Icons.arrow_forward_rounded,
//                           size: 20,
//                         ),
//                       )
//                           : null,
//                       border: InputBorder.none,
//                       contentPadding: const EdgeInsets.symmetric(
//                         vertical: 14,
//                         horizontal: 4,
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//
//               const SizedBox(width: 10),
//
//               // Filter Button
//               Container(
//                 height: 48,
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(14),
//                   border: Border.all(
//                     color: home1.withValues(alpha: 0.5),
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: home1.withValues(alpha: 0.1),
//                       blurRadius: 2,
//                       offset: const Offset(0, 2),
//                     ),
//                   ],
//                 ),
//                 child: IconButton(
//                   tooltip: "Filter",
//                   onPressed: _openFilterSheet,
//                   icon: const Icon(
//                     color: home1,
//                     Icons.tune_rounded,
//                     size: 21,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//
//         // Active filter chips (shows what's currently applied)
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.only(left: 16, right: 8),
//                 child: Wrap(
//                   alignment: WrapAlignment.start,
//                   spacing: 8,
//                   runSpacing: 8,
//                   children: [
//                     Chip(
//                       avatar: Icon(Icons.date_range),
//                       label: Text(
//                         selectedValue == "Custom Range" &&
//                             customRange != null
//                             ? "${_formatDate(customRange!.start)} - ${_formatDate(customRange!.end)}"
//                             : selectedValue,
//                         style: const TextStyle(
//                             fontSize: 11, fontWeight: FontWeight.w600),
//                       ),
//                       backgroundColor: Colors.grey.shade100,
//                       visualDensity: VisualDensity.compact,
//                       materialTapTargetSize:
//                       MaterialTapTargetSize.shrinkWrap,
//                     ),
//                     if (selectedStatusFilter != "All")
//                       Chip(
//                         avatar: Icon(Icons.verified_outlined),
//                         label: Text(
//                           selectedStatusFilter,
//                           style: const TextStyle(
//                               fontSize: 11, fontWeight: FontWeight.w600),
//                         ),
//                         backgroundColor: Colors.grey.shade100,
//                         visualDensity: VisualDensity.compact,
//                         materialTapTargetSize:
//                         MaterialTapTargetSize.shrinkWrap,
//                       ),
//                     if (selectedPaymentModeFilter != "All")
//                       Chip(
//                         avatar: Icon(Icons.account_balance_wallet_outlined),
//                         label: Text(
//                           selectedPaymentModeFilter,
//                           style: const TextStyle(
//                               fontSize: 11, fontWeight: FontWeight.w600),
//                         ),
//                         backgroundColor: Colors.grey.shade100,
//                         visualDensity: VisualDensity.compact,
//                         materialTapTargetSize:
//                         MaterialTapTargetSize.shrinkWrap,
//                       ),
//                   ],
//                 ),
//               ),
//             ),
//             (selectedValue != "This Week" ||
//                 selectedStatusFilter != "All" ||
//                 selectedPaymentModeFilter != "All")
//                 ? InkWell(
//               onTap: () {
//                 setState(() {
//                   selectedValue = "This Week";
//                   selectedStatusFilter = "All";
//                   selectedPaymentModeFilter = "All";
//                   customRange = null;
//                 });
//                 context
//                     .read<PaymentTransactionBloc>()
//                     .add(GetTransactionByMerchant(widget.eCollectMerchantID, widget.eCollectToken));
//               },
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 child: Align(
//                   alignment: Alignment.centerRight,
//                   child: Chip(
//                     avatar: Icon(Icons.clear),
//                     label: Text(
//                       "Clear",
//                       style: const TextStyle(
//                           fontSize: 11, fontWeight: FontWeight.w600),
//                     ),
//                     backgroundColor: Colors.grey.shade100,
//                     visualDensity: VisualDensity.compact,
//                     materialTapTargetSize:
//                     MaterialTapTargetSize.shrinkWrap,
//                   ),
//                 ),
//               ),
//             )
//                 : SizedBox.shrink(),
//           ],
//         ),
//
//         const SizedBox(height: 6),
//
//         // Transaction List
//         SizedBox(
//           child: BlocListener<PaymentTransactionBloc, TransactionState>(
//             listener: (BuildContext context, TransactionState state) {
//               print("STATE IS : $state");
//               if (state is TransactionReportLoaderState) {
//                 showProgressDialog(context);
//               }
//
//               if (state is TransactionReportSuccessState) {
//                 if (Navigator.of(context).canPop()) {
//                   Navigator.of(context).pop();
//                 }
//               } else if (state is TransactionReportFailureState) {
//                 if (Navigator.of(context).canPop()) {
//                   Navigator.of(context).pop();
//                 }
//               }
//             },
//             child: SizedBox.shrink(),
//           ),
//         ),
//         Expanded(
//           child: BlocBuilder<PaymentTransactionBloc, TransactionState>(
//             builder: (
//                 BuildContext context,
//                 TransactionState state,
//                 ) {
//               if (state is TransactionReportSuccessState) {
//                 final rawData =
//                     state.transactionSuccessModel.transactionOkReport.data;
//
//                 // apply name + date filters client-side
//                 final data = _applyFilters(rawData);
//
//                 if (data.isEmpty) {
//                   return Center(
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(
//                             Icons.error_outline_outlined,
//                             size: 80,
//                             color: Colors.grey.shade400,
//                           ),
//                           Text(
//                             "No transactions found",
//                             style: TextStyle(
//                                 color: Colors.grey.shade500, fontSize: 13),
//                           ),
//                         ],
//                       ));
//                 }
//
//                 return Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 12),
//                   child: ListView.builder(
//                     padding: const EdgeInsets.only(
//                       top: 4,
//                       bottom: 20,
//                     ),
//                     itemCount: data.length,
//                     itemBuilder: (
//                         BuildContext context,
//                         int index,
//                         ) {
//                       final transaction = data[index];
//
//                       final status = transaction.status.toLowerCase();
//
//                       final bool isPending = status.startsWith("pending");
//
//                       final bool isSuccess = status.startsWith("success");
//
//                       final Color statusColor = isPending
//                           ? Colors.orange
//                           : isSuccess
//                           ? Colors.green
//                           : Colors.red;
//
//                       return InkWell(
//                         borderRadius: BorderRadius.circular(18),
//                         onTap: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (BuildContext context) =>
//                                   EcollectTransactionDetail(
//                                     paymentTransaction: PaymentTransaction(
//                                       id: transaction.id,
//                                       orderId: transaction.orderId,
//                                       transactionId: transaction.transactionId,
//                                       paymentGatewayTransactionId:
//                                       transaction.paymentGatewayTransactionId,
//                                       amount: transaction.amount,
//                                       currency: transaction.currency,
//                                       description: transaction.description,
//                                       customerName: transaction.customerName,
//                                       customerEmail: transaction.customerEmail,
//                                       customerPhone: transaction.customerPhone,
//                                       paymentMode: transaction.paymentMode,
//                                       paymentChannel: transaction.paymentChannel,
//                                       status: transaction.status,
//                                       responseCode: transaction.responseCode,
//                                       responseMessage:
//                                       transaction.responseMessage,
//                                       createdAt: transaction.createdAt,
//                                       completedAt: transaction.completedAt,
//                                       merchantId: transaction.merchantId,
//                                       merchantName: transaction.merchantName,
//                                     ),
//                                   ),
//                             ),
//                           );
//                         },
//                         child: Container(
//                           margin: const EdgeInsets.only(bottom: 10),
//                           padding: const EdgeInsets.all(15),
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(18),
//                             border: Border.all(
//                               color: Colors.grey.shade200,
//                             ),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Colors.black.withValues(alpha: 0.025),
//                                 blurRadius: 8,
//                                 offset: const Offset(0, 3),
//                               ),
//                             ],
//                           ),
//                           child: Column(
//                             children: [
//                               // Top section
//                               Row(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   // Customer avatar
//                                   Container(
//                                     height: 42,
//                                     width: 42,
//                                     decoration: BoxDecoration(
//                                       color: Colors.blueGrey.shade50,
//                                       shape: BoxShape.circle,
//                                     ),
//                                     child: Center(
//                                       child: Text(
//                                         transaction.customerName.isNotEmpty
//                                             ? transaction.customerName[0]
//                                             .toUpperCase()
//                                             : "?",
//                                         style: const TextStyle(
//                                           fontSize: 16,
//                                           color: Colors.grey,
//                                           fontWeight: FontWeight.w700,
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//
//                                   const SizedBox(width: 12),
//
//                                   // Customer details
//                                   Expanded(
//                                     child: Column(
//                                       crossAxisAlignment:
//                                       CrossAxisAlignment.start,
//                                       children: [
//                                         Text(
//                                           transaction.customerName
//                                               .toUpperCase(),
//                                           maxLines: 1,
//                                           overflow: TextOverflow.ellipsis,
//                                           style: const TextStyle(
//                                             fontSize: 14,
//                                             fontWeight: FontWeight.w700,
//                                           ),
//                                         ),
//                                         const SizedBox(height: 4),
//                                         Text(
//                                           transaction.createdAt.toString(),
//                                           maxLines: 1,
//                                           overflow: TextOverflow.ellipsis,
//                                           style: TextStyle(
//                                             color: Colors.grey.shade500,
//                                             fontSize: 11,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//
//                                   const SizedBox(width: 10),
//
//                                   // Amount
//                                   Column(
//                                     crossAxisAlignment:
//                                     CrossAxisAlignment.end,
//                                     children: [
//                                       Text(
//                                         "₹ ${transaction.amount}",
//                                         style: TextStyle(
//                                           fontWeight: FontWeight.w800,
//                                           fontSize: 16,
//                                           color: statusColor,
//                                         ),
//                                       ),
//                                       const SizedBox(height: 4),
//                                       Container(
//                                         padding: const EdgeInsets.symmetric(
//                                           horizontal: 8,
//                                           vertical: 3,
//                                         ),
//                                         decoration: BoxDecoration(
//                                           color: statusColor.withValues(
//                                               alpha: 0.10),
//                                           borderRadius:
//                                           BorderRadius.circular(20),
//                                         ),
//                                         child: Text(
//                                           transaction.status,
//                                           style: TextStyle(
//                                             color: statusColor,
//                                             fontWeight: FontWeight.w700,
//                                             fontSize: 9,
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ],
//                               ),
//
//                               const SizedBox(height: 14),
//
//                               // Divider
//                               Divider(
//                                 height: 1,
//                                 color: Colors.grey.shade100,
//                               ),
//
//                               const SizedBox(height: 12),
//
//                               // Bottom section
//                               Row(
//                                 children: [
//                                   Icon(
//                                       transaction.paymentMode.toUpperCase() == "LOAN"?
//                                       Icons.account_balance:
//                                       Icons.account_balance_wallet_outlined
//                                       ,
//                                       size: 16,
//                                       color:
//                                       transaction.paymentMode.toUpperCase() == "LOAN"?
//                                       Colors.red.shade500:Colors.green.shade500
//                                   ),
//                                   const SizedBox(width: 6),
//                                   Text(
//                                     transaction.paymentMode.toUpperCase(),
//                                     style: TextStyle(
//                                       color: Colors.grey.shade500,
//                                       fontSize: 11,
//                                     ),
//                                   ),
//                                   const Spacer(),
//                                   Container(
//                                     padding: const EdgeInsets.symmetric(
//                                       horizontal: 10,
//                                       vertical: 5,
//                                     ),
//                                     decoration: BoxDecoration(
//                                       color: Colors.grey.shade100,
//                                       borderRadius: BorderRadius.circular(8),
//                                     ),
//                                     child: Text(
//
//                                       // transaction.paymentMode.toUpperCase(),
//                                       transaction.paymentChannel.toUpperCase(),
//                                       style: const TextStyle(
//
//                                         fontSize: 10,
//                                         fontWeight: FontWeight.w700,
//                                       ),
//                                     ),
//                                   ),
//                                   const SizedBox(width: 4),
//                                   Icon(
//                                     Icons.chevron_right_rounded,
//                                     size: 20,
//                                     color: Colors.grey.shade400,
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 );
//               }
//
//               return const SizedBox.shrink();
//             },
//           ),
//         ),
//       ],
//     ),
//   );
// }

  // AppBar buildAppBar() {
  //   return AppBar(
  //     backgroundColor: Colors.white,
  //     elevation: 0,
  //     automaticallyImplyLeading: false,
  //     centerTitle: true,
  //     title: const Text(
  //       "Transaction History",
  //       style: TextStyle(
  //         color: home1,
  //         fontWeight: FontWeight.w700,
  //         fontSize: 24,
  //         letterSpacing: 0.5,
  //       ),
  //     ),
  //   );
  // }



/*  Widget _transactionCard(
      BuildContext context,
      dynamic transaction,
      )
  {
    final status = transaction.status?.toString().toLowerCase() ?? '';

    final bool isPending = status.startsWith("pending");
    final bool isSuccess = status.startsWith("success");

    final Color statusColor = isPending
        ? const Color(0xFFD97706)
        : isSuccess
        ? const Color(0xFF16A34A)
        : const Color(0xFFDC2626);

    final Color statusBackground = isPending
        ? const Color(0xFFFFF7ED)
        : isSuccess
        ? const Color(0xFFF0FDF4)
        : const Color(0xFFFEF2F2);

    final String customerName =
    transaction.customerName?.toString().trim().isNotEmpty == true
        ? transaction.customerName.toString().trim()
        : "Unknown Customer";

    final String initial = customerName.isNotEmpty
        ? customerName[0].toUpperCase()
        : "?";

    final String orderId =
    transaction.orderId?.toString().trim().isNotEmpty == true
        ? transaction.orderId.toString()
        : "N/A";

    final String paymentMode =
        transaction.paymentMode?.toString().toUpperCase() ?? "N/A";

    final String paymentChannel =
        transaction.paymentChannel?.toString().toUpperCase() ?? "N/A";

    final String transactionStatus =
        transaction.status?.toString() ?? "Unknown";

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE7E8EC),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EcollectTransactionDetail(
                  paymentTransaction: PaymentTransaction(
                    id: transaction.id,
                    orderId: transaction.orderId,
                    transactionId: transaction.transactionId,
                    paymentGatewayTransactionId:
                    transaction.paymentGatewayTransactionId,
                    amount: transaction.amount,
                    currency: transaction.currency,
                    description: transaction.description,
                    customerName: transaction.customerName,
                    customerEmail: transaction.customerEmail,
                    customerPhone: transaction.customerPhone,
                    paymentMode: transaction.paymentMode,
                    paymentChannel: transaction.paymentChannel,
                    status: transaction.status == "PENDING"?"Cancelled":transaction.status,
                    responseCode: transaction.responseCode,
                    responseMessage: transaction.responseMessage,
                    createdAt: transaction.createdAt,
                    completedAt: transaction.completedAt,
                    merchantId: transaction.merchantId,
                    merchantName: transaction.merchantName,
                  ),
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                // =========================================================
                // PRIMARY TRANSACTION INFORMATION
                // =========================================================

                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Customer avatar
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: home1.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        initial,
                        style: GoogleFonts.inter(
                          color: home1,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Customer + ID + Date
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Customer name
                          Text(
                            customerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              color: const Color(0xFF18181B),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 7),

                          // Transaction / Order ID
                          Row(
                            children: [
                              const Icon(
                                Icons.receipt_long_outlined,
                                size: 13,
                                color: Color(0xFF8A8F98),
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  "#$orderId",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    color: const Color(0xFF5F636B),
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 5),

                          // Date and time - deliberately separated
                          Row(
                            children: [
                              const Icon(
                                Icons.schedule_outlined,
                                size: 13,
                                color: Color(0xFFA0A4AC),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                DateFormat(
                                  'dd MMM yyyy, hh:mm a',
                                ).format(transaction.createdAt),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.inter(
                                  color: const Color(0xFF8A8F98),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Amount + Status
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "₹${transaction.amount}",
                          style: GoogleFonts.inter(
                            color: const Color(0xFF18181B),
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),

                        const SizedBox(height: 6),

                        // Status
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusBackground,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: statusColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                transactionStatus.toLowerCase()=="pending"?"Cancelled":transactionStatus,
                                style: GoogleFonts.inter(
                                  color: statusColor,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // =========================================================
                // SUBTLE DIVIDER
                // =========================================================

                Container(
                  height: 1,
                  color: const Color(0xFFF0F1F3),
                ),

                const SizedBox(height: 12),

                // =========================================================
                // SECONDARY INFORMATION
                // =========================================================

                Row(
                  children: [
                    // Payment mode
                    Expanded(
                      child: _transactionMeta(
                        paymentMode,
                        Icons.account_balance_wallet_outlined,
                      ),
                    ),

                    Container(
                      width: 1,
                      height: 18,
                      color: const Color(0xFFE8E9ED),
                    ),

                    const SizedBox(width: 12),

                    // Payment channel
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.swap_horiz_rounded,
                            size: 15,
                            color: Color(0xFF8A8F98),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              paymentChannel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                color: const Color(0xFF6F747D),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Arrow
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 12,
                      color: Color(0xFFA5A8AF),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }*/


/*  Widget _transactionCard(
      BuildContext context,
      dynamic transaction,
      )
  {
    final status = transaction.status?.toString().toLowerCase() ?? '';

    final bool isPending = status.startsWith("pending");
    final bool isSuccess = status.startsWith("success");

    final Color statusColor = isPending
        ? const Color(0xFFD97706)
        : isSuccess
        ? const Color(0xFF16A34A)
        : const Color(0xFFDC2626);

    final Color statusBackground = isPending
        ? const Color(0xFFFFF7ED)
        : isSuccess
        ? const Color(0xFFF0FDF4)
        : const Color(0xFFFEF2F2);

    final String customerName =
    transaction.customerName?.toString().trim().isNotEmpty == true
        ? transaction.customerName.toString().trim()
        : "Unknown Customer";

    final String initial = customerName.isNotEmpty
        ? customerName[0].toUpperCase()
        : "?";

    final String orderId =
    transaction.orderId?.toString().trim().isNotEmpty == true
        ? transaction.orderId.toString()
        : "N/A";

    final String paymentMode =
        transaction.paymentMode?.toString().toUpperCase() ?? "N/A";

    final String paymentChannel =
        transaction.paymentChannel?.toString().toUpperCase() ?? "N/A";

    final String transactionStatus =
        transaction.status?.toString() ?? "Unknown";

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE7E8EC),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EcollectTransactionDetail(
                  paymentTransaction: PaymentTransaction(
                    id: transaction.id,
                    orderId: transaction.orderId,
                    transactionId: transaction.transactionId,
                    paymentGatewayTransactionId:
                    transaction.paymentGatewayTransactionId,
                    amount: transaction.amount,
                    currency: transaction.currency,
                    description: transaction.description,
                    customerName: transaction.customerName,
                    customerEmail: transaction.customerEmail,
                    customerPhone: transaction.customerPhone,
                    paymentMode: transaction.paymentMode,
                    paymentChannel: transaction.paymentChannel,
                    status: transaction.status,
                    responseCode: transaction.responseCode,
                    responseMessage: transaction.responseMessage,
                    createdAt: transaction.createdAt,
                    completedAt: transaction.completedAt,
                    merchantId: transaction.merchantId,
                    merchantName: transaction.merchantName,
                  ),
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                // =========================================================
                // PRIMARY TRANSACTION INFORMATION
                // =========================================================

                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Customer avatar
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: home1.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        initial,
                        style: GoogleFonts.inter(
                          color: home1,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Customer + transaction ID
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              color: const Color(0xFF18181B),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  "#$orderId",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    color: const Color(0xFF8A8F98),
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),

                              Container(
                                width: 3,
                                height: 3,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                ),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFC9CBD1),
                                  shape: BoxShape.circle,
                                ),
                              ),

                              Flexible(
                                child: Text(
                                  DateFormat(
                                    'dd MMM, hh:mm a',
                                  ).format(transaction.createdAt),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    color: const Color(0xFF8A8F98),
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Amount
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "₹${transaction.amount}",
                          style: GoogleFonts.inter(
                            color: const Color(0xFF18181B),
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),

                        const SizedBox(height: 6),

                        // Status
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusBackground,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: statusColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                transactionStatus,
                                style: GoogleFonts.inter(
                                  color: statusColor,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // =========================================================
                // SUBTLE DIVIDER
                // =========================================================

                Container(
                  height: 1,
                  color: const Color(0xFFF0F1F3),
                ),

                const SizedBox(height: 12),

                // =========================================================
                // SECONDARY INFORMATION
                // =========================================================

                Row(
                  children: [
                    // Payment mode
                    Expanded(
                      child: _transactionMeta(
                        paymentMode,
                        Icons.account_balance_wallet_outlined,
                      ),
                    ),

                    Container(
                      width: 1,
                      height: 18,
                      color: const Color(0xFFE8E9ED),
                    ),

                    const SizedBox(width: 12),

                    // Payment channel
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.swap_horiz_rounded,
                            size: 15,
                            color: Color(0xFF8A8F98),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              paymentChannel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                color: const Color(0xFF6F747D),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Arrow
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 12,
                      color: Color(0xFFA5A8AF),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }*/


// ═════════════════════════════════════════════════════
// TRANSACTION META
// ═════════════════════════════════════════════════════
//   Widget _transactionMeta(
//     String text,
//     IconData icon,
//   ) {
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Icon(
//           icon,
//           size: 14,
//           color: const Color(0xFF71717A),
//         ),
//         const SizedBox(width: 5),
//         Text(
//           text,
//           style: const TextStyle(
//             fontSize: 10,
//             color: Color(0xFF52525B),
//             fontWeight: FontWeight.w700,
//           ),
//         ),
//       ],
//     );
//   }
// Widget _transactionMeta(
//     String text,
//     IconData icon,
//     ) {
//   return Row(
//     children: [
//       Icon(
//         icon,
//         size: 15,
//         color: home1,
//       ),
//       const SizedBox(width: 5),
//       Text(
//         text,
//         style: TextStyle(
//           fontSize: 10,
//           color: Colors.blueGrey.shade500,
//           fontWeight: FontWeight.w700,
//         ),
//       ),
//     ],
//   );
// }

// ═════════════════════════════════════════════════════
// EMPTY STATE
// ═════════════════════════════════════════════════════

// Widget _modernFilterTitle({
//   required String title,
//   required String subtitle,
// }) {
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Text(
//         title,
//         style: const TextStyle(
//           fontSize: 14,
//           fontWeight: FontWeight.w700,
//           color: Color(0xFF202733),
//           letterSpacing: -0.1,
//         ),
//       ),
//       const SizedBox(height: 3),
//       Text(
//         subtitle,
//         style: const TextStyle(
//           fontSize: 11,
//           color: Color(0xFF8A929D),
//         ),
//       ),
//     ],
//   );
// }

// ============================================================================
// MODERN FILTER CHIP
// ============================================================================
// void _openFilterSheet() {
//   showModalBottomSheet(
//     context: context,
//     backgroundColor: Colors.transparent,
//     isScrollControlled: true,
//     useSafeArea: true,
//     builder: (sheetContext) {
//       return StatefulBuilder(
//         builder: (context, setSheetState) {
//           return Container(
//             constraints: BoxConstraints(
//               maxHeight: MediaQuery.of(context).size.height * 0.88,
//             ),
//             decoration: const BoxDecoration(
//               color: Color(0xFFF7F8FA),
//               borderRadius: BorderRadius.vertical(
//                 top: Radius.circular(18),
//               ),
//             ),
//             child: Column(
//               children: [
//                 // ======================================================
//                 // HEADER
//                 // ======================================================
//
//                 Container(
//                   padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
//                   decoration: const BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.vertical(
//                       top: Radius.circular(18),
//                     ),
//                     border: Border(
//                       bottom: BorderSide(
//                         color: Color(0xFFE5E8EC),
//                       ),
//                     ),
//                   ),
//                   child: Column(
//                     children: [
//                       // Drag handle
//                       Container(
//                         width: 34,
//                         height: 3,
//                         decoration: BoxDecoration(
//                           color: const Color(0xFFD1D5DB),
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                       ),
//
//                       const SizedBox(height: 14),
//
//                       Row(
//                         children: [
//                           Container(
//                             width: 38,
//                             height: 38,
//                             decoration: BoxDecoration(
//                               color: home1.withValues(alpha: 0.08),
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             child: Icon(
//                               Icons.filter_alt_outlined,
//                               color: home1,
//                               size: 19,
//                             ),
//                           ),
//
//                           const SizedBox(width: 10),
//
//                           const Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   "Transaction Filters",
//                                   style: TextStyle(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.w700,
//                                     color: Color(0xFF17202A),
//                                   ),
//                                 ),
//                                 SizedBox(height: 2),
//                                 Text(
//                                   "Narrow down your transaction records",
//                                   style: TextStyle(
//                                     fontSize: 10,
//                                     color: Color(0xFF7A8491),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//
//                           // Reset
//                           InkWell(
//                             borderRadius: BorderRadius.circular(7),
//                             onTap: () {
//                               setSheetState(() {
//                                 selectedValue = "This Week";
//                                 selectedStatusFilter = "All";
//                                 selectedPaymentModeFilter = "All";
//                                 customRange = null;
//                               });
//
//                               setState(() {
//                                 selectedPaymentModeFilter = "All";
//                               });
//
//                               context
//                                   .read<PaymentTransactionBloc>()
//                                   .add(
//                                 GetTransactionByMerchant(
//                                   widget.eCollectMerchantID,
//                                   widget.eCollectToken,
//                                 ),
//                               );
//                             },
//                             child: Container(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 9,
//                                 vertical: 7,
//                               ),
//                               decoration: BoxDecoration(
//                                 color: const Color(0xFFF3F4F6),
//                                 borderRadius: BorderRadius.circular(7),
//                                 border: Border.all(
//                                   color: const Color(0xFFE1E5E9),
//                                 ),
//                               ),
//                               child: const Text(
//                                 "Reset",
//                                 style: TextStyle(
//                                   fontSize: 10,
//                                   fontWeight: FontWeight.w600,
//                                   color: Color(0xFF5F6873),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 // ======================================================
//                 // FILTER CONTENT
//                 // ======================================================
//
//                 Expanded(
//                   child: SingleChildScrollView(
//                     padding: const EdgeInsets.fromLTRB(
//                       16,
//                       16,
//                       16,
//                       20,
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // ==================================================
//                         // DATE RANGE
//                         // ==================================================
//
//                         _filterSectionTitle(
//                           title: "Date range",
//                           subtitle: "Select the transaction period",
//                           icon: Icons.date_range_outlined,
//                         ),
//
//                         const SizedBox(height: 10),
//
//                         Wrap(
//                           spacing: 7,
//                           runSpacing: 7,
//                           children: filterItems.map((item) {
//                             final bool isSelected =
//                                 selectedValue == item;
//
//                             return _filterOption(
//                               label: item,
//                               selected: isSelected,
//                               onTap: () {
//                                 setSheetState(() {
//                                   selectedValue = item;
//                                   customRange = null;
//                                 });
//                               },
//                             );
//                           }).toList(),
//                         ),
//
//                         const SizedBox(height: 7),
//
//                         // Custom range
//                         _filterOption(
//                           label: "Custom Range",
//                           selected: selectedValue == "Custom Range",
//                           icon: Icons.calendar_month_outlined,
//                           onTap: () async {
//                             final now = DateTime.now();
//
//                             final picked =
//                             await showDateRangePicker(
//                               context: sheetContext,
//                               firstDate:
//                               DateTime(now.year - 2),
//                               lastDate: now,
//                               initialDateRange:
//                               customRange ??
//                                   DateTimeRange(
//                                     start: now,
//                                     end: now,
//                                   ),
//                               builder: (context, child) {
//                                 return Theme(
//                                   data: Theme.of(context).copyWith(
//                                     colorScheme:
//                                     ColorScheme.light(
//                                       primary:
//                                       home1,
//                                     ),
//                                   ),
//                                   child: child!,
//                                 );
//                               },
//                             );
//
//                             if (picked == null) return;
//
//                             setSheetState(() {
//                               selectedValue = "Custom Range";
//
//                               customRange = DateTimeRange(
//                                 start: DateTime(
//                                   picked.start.year,
//                                   picked.start.month,
//                                   picked.start.day,
//                                 ),
//                                 end: DateTime(
//                                   picked.end.year,
//                                   picked.end.month,
//                                   picked.end.day,
//                                   23,
//                                   59,
//                                   59,
//                                 ),
//                               );
//                             });
//                           },
//                         ),
//
//                         if (selectedValue == "Custom Range" &&
//                             customRange != null) ...[
//                           const SizedBox(height: 9),
//
//                           Container(
//                             width: double.infinity,
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 12,
//                               vertical: 10,
//                             ),
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius:
//                               BorderRadius.circular(8),
//                               border: Border.all(
//                                 color: home1.withValues(
//                                   alpha: 0.25,
//                                 ),
//                               ),
//                             ),
//                             child: Row(
//                               children: [
//                                 Icon(
//                                   Icons.event_outlined,
//                                   color: home1,
//                                   size: 17,
//                                 ),
//                                 const SizedBox(width: 8),
//                                 Expanded(
//                                   child: Text(
//                                     "${_formatDate(customRange!.start)}"
//                                         "  —  "
//                                         "${_formatDate(customRange!.end)}",
//                                     style: TextStyle(
//                                       fontSize: 11,
//                                       fontWeight:
//                                       FontWeight.w600,
//                                       color: home1,
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//
//                         const SizedBox(height: 22),
//
//                         // ==================================================
//                         // STATUS
//                         // ==================================================
//
//                         _filterSectionTitle(
//                           title: "Transaction status",
//                           subtitle: "Filter by payment outcome",
//                           icon: Icons.verified_outlined,
//                         ),
//
//                         const SizedBox(height: 10),
//
//                         Wrap(
//                           spacing: 7,
//                           runSpacing: 7,
//                           children: statusFilters.map((status) {
//                             final bool isSelected =
//                                 selectedStatusFilter == status;
//
//                             return _filterOption(
//                               label: status,
//                               selected: isSelected,
//                               onTap: () {
//                                 setSheetState(() {
//                                   selectedStatusFilter = status;
//                                 });
//                               },
//                             );
//                           }).toList(),
//                         ),
//
//                         const SizedBox(height: 22),
//
//                         // ==================================================
//                         // PAYMENT TYPE
//                         // ==================================================
//
//                         _filterSectionTitle(
//                           title: "Transaction type",
//                           subtitle: "Select the payment channel",
//                           icon: Icons.account_balance_outlined,
//                         ),
//
//                         const SizedBox(height: 10),
//
//                         Wrap(
//                           spacing: 7,
//                           runSpacing: 7,
//                           children:
//                           paymentModeFilters.map((mode) {
//                             final bool isSelected =
//                                 selectedPaymentModeFilter == mode;
//
//                             return _filterOption(
//                               label: mode,
//                               selected: isSelected,
//                               onTap: () {
//                                 setSheetState(() {
//                                   selectedPaymentModeFilter =
//                                       mode;
//                                 });
//                               },
//                             );
//                           }).toList(),
//                         ),
//
//                         const SizedBox(height: 20),
//                       ],
//                     ),
//                   ),
//                 ),
//
//                 // ==========================================================
//                 // APPLY FOOTER
//                 // ==========================================================
//
//                 Container(
//                   padding: const EdgeInsets.fromLTRB(
//                     16,
//                     11,
//                     16,
//                     14,
//                   ),
//                   decoration: const BoxDecoration(
//                     color: Colors.white,
//                     border: Border(
//                       top: BorderSide(
//                         color: Color(0xFFE5E8EC),
//                       ),
//                     ),
//                   ),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment:
//                           CrossAxisAlignment.start,
//                           children: [
//                             const Text(
//                               "FILTERS",
//                               style: TextStyle(
//                                 fontSize: 8,
//                                 fontWeight: FontWeight.w700,
//                                 letterSpacing: 0.7,
//                                 color: Color(0xFF8A939E),
//                               ),
//                             ),
//                             const SizedBox(height: 3),
//                             Text(
//                               "$selectedValue • "
//                                   "$selectedStatusFilter",
//                               maxLines: 1,
//                               overflow:
//                               TextOverflow.ellipsis,
//                               style: const TextStyle(
//                                 fontSize: 10,
//                                 fontWeight: FontWeight.w600,
//                                 color: Color(0xFF313942),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//
//                       const SizedBox(width: 12),
//
//                       SizedBox(
//                         height: 43,
//                         child: ElevatedButton(
//                           onPressed: () {
//                             Navigator.pop(sheetContext);
//
//                             if (!mounted) return;
//
//                             final range = _resolveDateRange();
//
//                             if (range == null) return;
//
//                             context
//                                 .read<PaymentTransactionBloc>()
//                                 .add(
//                               GetTransactionByMerchantDateWithStatus(
//                                 widget.eCollectMerchantID,
//                                 range.start
//                                     .toIso8601String()
//                                     .replaceRange(
//                                   10,
//                                   null,
//                                   "",
//                                 ),
//                                 range.end
//                                     .toIso8601String()
//                                     .replaceRange(
//                                   10,
//                                   null,
//                                   "",
//                                 ),
//                                 selectedStatusFilter ==
//                                     "All"
//                                     ? ""
//                                     : selectedStatusFilter,
//                                 widget.eCollectToken,
//                               ),
//                             );
//                           },
//                           style:
//                           ElevatedButton.styleFrom(
//                             elevation: 0,
//                             backgroundColor: home1,
//                             foregroundColor: Colors.white,
//                             padding:
//                             const EdgeInsets.symmetric(
//                               horizontal: 18,
//                             ),
//                             shape:
//                             RoundedRectangleBorder(
//                               borderRadius:
//                               BorderRadius.circular(7),
//                             ),
//                           ),
//                           child: const Row(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               Icon(
//                                 Icons.filter_alt_rounded,
//                                 size: 16,
//                               ),
//                               SizedBox(width: 7),
//                               Text(
//                                 "Apply Filters",
//                                 style: TextStyle(
//                                   fontSize: 11,
//                                   fontWeight: FontWeight.w700,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       );
//     },
//   );
// }

// ================================================================
// FILTER SECTION TITLE
// ================================================================

// Widget _filterSectionTitle({
//   required String title,
//   required String subtitle,
//   required IconData icon,
// }) {
//   return Row(
//     children: [
//       Container(
//         width: 30,
//         height: 30,
//         decoration: BoxDecoration(
//           color: const Color(0xFFEFF3F8),
//           borderRadius: BorderRadius.circular(7),
//         ),
//         child: Icon(
//           icon,
//           size: 15,
//           color: const Color(0xFF465568),
//         ),
//       ),
//
//       const SizedBox(width: 9),
//
//       Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             title,
//             style: const TextStyle(
//               fontSize: 12,
//               fontWeight: FontWeight.w700,
//               color: Color(0xFF202832),
//             ),
//           ),
//           const SizedBox(height: 2),
//           Text(
//             subtitle,
//             style: const TextStyle(
//               fontSize: 9,
//               color: Color(0xFF8A939E),
//             ),
//           ),
//         ],
//       ),
//     ],
//   );
// }

// ================================================================
// FILTER OPTION
// ================================================================

// Widget _filterOption({
//   required String label,
//   required bool selected,
//   required VoidCallback onTap,
//   IconData? icon,
// }) {
//   return Material(
//     color: Colors.transparent,
//     child: InkWell(
//       borderRadius: BorderRadius.circular(7),
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 160),
//         padding: const EdgeInsets.symmetric(
//           horizontal: 11,
//           vertical: 9,
//         ),
//         decoration: BoxDecoration(
//           color: selected
//               ? home1.withValues(alpha: 0.08)
//               : Colors.white,
//           borderRadius: BorderRadius.circular(7),
//           border: Border.all(
//             color: selected
//                 ? home1.withValues(alpha: 0.65)
//                 : const Color(0xFFE1E5E9),
//             width: selected ? 1.1 : 1,
//           ),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             if (icon != null) ...[
//               Icon(
//                 icon,
//                 size: 14,
//                 color: selected
//                     ? home1
//                     : const Color(0xFF78828E),
//               ),
//               const SizedBox(width: 6),
//             ],
//
//             if (selected) ...[
//               Icon(
//                 Icons.check_rounded,
//                 size: 14,
//                 color: home1,
//               ),
//               const SizedBox(width: 5),
//             ],
//
//             Text(
//               label,
//               style: TextStyle(
//                 fontSize: 10.5,
//                 fontWeight: selected
//                     ? FontWeight.w700
//                     : FontWeight.w500,
//                 color: selected
//                     ? home1
//                     : const Color(0xFF59636F),
//               ),
//             ),
//           ],
//         ),
//       ),
//     ),
//   );
// }
/*  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Drag handle
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Header
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: home1.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.tune_rounded,
                            color: home1,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Filter Transactions",
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                "Refine your transaction history",
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setSheetState(() {
                              selectedValue = "This Week";
                              selectedStatusFilter = "All";
                              selectedPaymentModeFilter = "All";
                              customRange = null;
                            });
                            setState(() {
                              selectedPaymentModeFilter = "All";
                            });
                            context.read<PaymentTransactionBloc>().add(
                                GetTransactionByMerchant(
                                    widget.eCollectMerchantID,
                                    widget.eCollectToken));
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.grey.shade700,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 0,
                              vertical: 8,
                            ),
                          ),
                          child: Container(
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: Colors.grey.shade200),
                            child: const Text(
                              "Reset",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    Divider(),
                    // Date section
                    const Text(
                      "Date range",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 8,
                      runSpacing: 10,
                      children: filterItems.map((item) {
                        final isSelected = selectedValue == item;

                        return ChoiceChip(
                          label: Text(item),
                          selected: isSelected,
                          showCheckmark: false,
                          side: BorderSide(
                            color: isSelected ? home1 : Colors.grey.shade200,
                          ),
                          backgroundColor: Colors.grey.shade50,
                          selectedColor: home1.withValues(alpha: 0.1),
                          labelStyle: TextStyle(
                            fontSize: 13,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isSelected ? home1 : Colors.grey.shade700,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          onSelected: (_) async {
                            if (item == "Custom Range") {
                              final now = DateTime.now();

                              final picked = await showDateRangePicker(
                                context: sheetContext,
                                firstDate: DateTime(now.year - 2),
                                lastDate: now,
                                initialDateRange: customRange ??
                                    DateTimeRange(
                                      start: now,
                                      end: now,
                                    ),
                                builder: (context, child) {
                                  return Theme(
                                    data: Theme.of(context).copyWith(
                                      colorScheme: ColorScheme.light(
                                        primary: Colors.blue.shade700,
                                      ),
                                    ),
                                    child: child!,
                                  );
                                },
                              );

                              if (picked == null) return;

                              setSheetState(() {
                                selectedValue = "Custom Range";

                                customRange = DateTimeRange(
                                  start: DateTime(
                                    picked.start.year,
                                    picked.start.month,
                                    picked.start.day,
                                  ),
                                  end: DateTime(
                                    picked.end.year,
                                    picked.end.month,
                                    picked.end.day,
                                    23,
                                    59,
                                    59,
                                  ),
                                );
                              });
                            } else {
                              setSheetState(() {
                                selectedValue = item;
                                customRange = null;
                              });
                            }
                          },
                        );
                      }).toList(),
                    ),

                    // Custom range preview
                    if (selectedValue == "Custom Range" &&
                        customRange != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: home1.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: home1.withValues(alpha: 0.1),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.date_range_rounded,
                                size: 18, color: home1),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                "${_formatDate(customRange!.start)}"
                                "  –  "
                                "${_formatDate(customRange!.end)}",
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: home1,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),
                    Divider(),
                    // Status section
                    const Text(
                      "Transaction status",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 8,
                      runSpacing: 10,
                      children: statusFilters.map((status) {
                        final isSelected = selectedStatusFilter == status;

                        return ChoiceChip(
                          label: Text(status),
                          selected: isSelected,
                          showCheckmark: false,
                          side: BorderSide(
                            color: isSelected ? home1 : Colors.grey.shade200,
                          ),
                          backgroundColor: Colors.grey.shade50,
                          selectedColor: home1.withValues(alpha: 0.1),
                          labelStyle: TextStyle(
                            fontSize: 13,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isSelected ? home1 : Colors.grey.shade700,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          onSelected: (_) {
                            setSheetState(() {
                              selectedStatusFilter = status;
                            });
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 20),
                    Divider(),
                    // Transaction type section
                    const Text(
                      "Transaction type",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 8,
                      runSpacing: 10,
                      children: paymentModeFilters.map((mode) {
                        final isSelected = selectedPaymentModeFilter == mode;

                        return ChoiceChip(
                          label: Text(mode),
                          selected: isSelected,
                          showCheckmark: false,
                          side: BorderSide(
                            color: isSelected ? home1 : Colors.grey.shade200,
                          ),
                          backgroundColor: Colors.grey.shade50,
                          selectedColor: home1.withValues(alpha: 0.1),
                          labelStyle: TextStyle(
                            fontSize: 13,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isSelected ? home1 : Colors.grey.shade700,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          onSelected: (_) {
                            setSheetState(() {
                              selectedPaymentModeFilter = mode;
                            });
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 28),

                    // Apply button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);

                          if (!mounted) return;

                          final range = _resolveDateRange();

                          if (range == null) return;
                          context.read<PaymentTransactionBloc>().add(
                                GetTransactionByMerchantDateWithStatus(
                                    widget.eCollectMerchantID,
                                    range.start
                                        .toIso8601String()
                                        .replaceRange(10, null, "")
                                        .toString(),
                                    range.end
                                        .toIso8601String()
                                        .replaceRange(10, null, "")
                                        .toString(),
                                    selectedStatusFilter == "All"
                                        ? ""
                                        : selectedStatusFilter,
                                    widget.eCollectToken),
                              );
                        },
                        icon: const Icon(
                          Icons.check_rounded,
                          size: 19,
                        ),
                        label: const Text(
                          "Apply Filters",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: home1.withValues(alpha: 0.79),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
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
      },
    );
  }*/

// void _runSearch() {
//   setState(() {
//     searchQuery = searchNameController.text;
//   });
// }