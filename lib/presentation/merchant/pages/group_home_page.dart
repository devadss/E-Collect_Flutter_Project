import 'package:e_Collect/core/colors.dart';
import 'package:e_Collect/presentation/auth/login/mobile_number_page.dart';
import 'package:flutter/material.dart';
import 'package:graphic/graphic.dart';
import 'package:intl/intl.dart';

import '../../../data/storage/shared_pref_helper.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// Keep your existing imports for:
// SharedPref
// MobileNumberVerificationPage

class GroupHomePageUI extends StatefulWidget {
  const GroupHomePageUI({super.key});

  @override
  State<GroupHomePageUI> createState() => _GroupHomePageUIState();
}

class _GroupHomePageUIState extends State<GroupHomePageUI> {
  // ============================================================
  // FINTECH THEME
  // ============================================================

  static const Color navy = Color(0xFF0B1F3A);
  static const Color navyLight = Color(0xFF16365F);
  static const Color primaryBlue = Color(0xFF1769E0);
  static const Color blueLight = Color(0xFFEAF2FF);

  static const Color success = Color(0xFF168A5B);
  static const Color successLight = Color(0xFFEAF8F2);

  static const Color warning = Color(0xFFB7791F);
  static const Color warningLight = Color(0xFFFFF7E6);

  static const Color danger = Color(0xFFC83C3C);
  static const Color dangerLight = Color(0xFFFFEEEE);

  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE4E9F0);

  static const Color textPrimary = Color(0xFF172033);
  static const Color textSecondary = Color(0xFF687386);
  static const Color textMuted = Color(0xFF98A2B3);

  // ============================================================
  // EXISTING STATE
  // ============================================================

  String userBranchCode = "BR001";
  String userCorpCode = "CORP001";
  String groupUserName = "";

  bool isExpanded = false;

  final int availableMembers = 25;

  final List<Map<String, dynamic>> monthlyData = [
    {
      'month': 'Jan',
      'settlement': 50000,
      'paid': 42000,
      'due': 8000,
    },
    {
      'month': 'Feb',
      'settlement': 48000,
      'paid': 45000,
      'due': 3000,
    },
    {
      'month': 'Mar',
      'settlement': 53000,
      'paid': 47000,
      'due': 6000,
    },
  ];

  final List<Map<String, dynamic>> groups = [
    {
      "groupName": "Group A",
      "defaultAmount": 5000,
      "defaultDueDate": null,
      "status": "Active",
      "createdDate": null,
      "members": 18,
    },
    {
      "groupName": "Group B",
      "defaultAmount": 3000,
      "defaultDueDate": null,
      "status": "Inactive",
      "createdDate": null,
      "members": 12,
    },
    {
      "groupName": "Group C",
      "defaultAmount": 7500,
      "defaultDueDate": null,
      "status": "Active",
      "createdDate": null,
      "members": 22,
    },
    {
      "groupName": "Group D",
      "defaultAmount": 2500,
      "defaultDueDate": null,
      "status": "Pending",
      "createdDate": null,
      "members": 9,
    },
  ];

  bool isVerified = true;

  // Financial values
  final double totalCollected = 32000;
  final double totalDue = 8000;
  final double totalExpected = 40000;

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();
    getSharedData();

    // Populate demo dates only if required by existing data.
    for (final group in groups) {
      group["createdDate"] ??=
          DateTime.now().subtract(const Duration(days: 30));

      group["defaultDueDate"] ??=
          DateTime.now().add(const Duration(days: 5));
    }
  }

  Future<void> getSharedData() async {
    final name = await SharedPref.shared.getECollectMerchantName();

    if (!mounted) return;

    setState(() {
      groupUserName = name;
    });
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final collectionRate = totalExpected == 0
        ? 0.0
        : totalCollected / totalExpected;

    final activeGroups =
        groups.where((g) => g["status"] == "Active").length;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: RefreshIndicator(
          color: primaryBlue,
          onRefresh: getSharedData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ------------------------------------------------
                // HEADER
                // ------------------------------------------------
                _buildHeader(),

                const SizedBox(height: 22),

                // ------------------------------------------------
                // VERIFICATION
                // ------------------------------------------------
                if (!isVerified) ...[
                  _buildVerificationBanner(),
                  const SizedBox(height: 20),
                ],

                // ------------------------------------------------
                // FINANCIAL SUMMARY
                // ------------------------------------------------
                if (isVerified) ...[
                  _buildFinancialSummary(collectionRate),

                  const SizedBox(height: 22),

                  // ------------------------------------------------
                  // PERFORMANCE
                  // ------------------------------------------------
                  _buildCollectionPerformance(),

                  const SizedBox(height: 22),

                  // ------------------------------------------------
                  // GROUP SUMMARY
                  // ------------------------------------------------
                  _buildSectionHeader(
                    title: "Groups",
                    subtitle: "$activeGroups active groups",
                    actionText: "View all",
                    onAction: () {},
                  ),

                  const SizedBox(height: 12),

                  _buildGroupsSection(),

                  const SizedBox(height: 22),
                ] else ...[
                  _buildLockedGroups(),

                  const SizedBox(height: 22),
                ],

                // ------------------------------------------------
                // PAYMENT
                // ------------------------------------------------
                _buildPaymentSection(),

                const SizedBox(height: 20),

                // ------------------------------------------------
                // FOOTER INFO
                // ------------------------------------------------
                _buildSecurityFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          // Logo / profile
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.account_balance_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Welcome back",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: textSecondary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  groupUserName.isEmpty
                      ? "e-Collect User"
                      : groupUserName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text(
                      userCorpCode,
                      style: const TextStyle(
                        fontSize: 11,
                        color: textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Container(
                      width: 3,
                      height: 3,
                      decoration: const BoxDecoration(
                        color: textMuted,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      userBranchCode,
                      style: const TextStyle(
                        fontSize: 11,
                        color: textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Notification
          _headerIconButton(
            icon: Icons.notifications_none_rounded,
            onTap: () {},
          ),

          const SizedBox(width: 8),

          // Settings / logout
          _headerIconButton(
            icon: Icons.logout_rounded,
            onTap: _logout,
          ),
        ],
      ),
    );
  }

  Widget _headerIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border),
        ),
        child: Icon(
          icon,
          size: 19,
          color: textSecondary,
        ),
      ),
    );
  }

  // ============================================================
  // FINANCIAL SUMMARY
  // ============================================================

  Widget _buildFinancialSummary(double collectionRate) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: "Financial Overview",
          subtitle: DateFormat("MMMM yyyy").format(DateTime.now()),
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: "Collected",
                value: _formatCurrency(totalCollected),
                subtitle: "Received this month",
                icon: Icons.account_balance_wallet_outlined,
                iconColor: primaryBlue,
                iconBackground: blueLight,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                title: "Outstanding",
                value: _formatCurrency(totalDue),
                subtitle: "Pending collection",
                icon: Icons.schedule_rounded,
                iconColor: warning,
                iconBackground: warningLight,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Collection rate card
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 66,
                height: 66,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 62,
                      height: 62,
                      child: CircularProgressIndicator(
                        value: collectionRate,
                        strokeWidth: 6,
                        backgroundColor: const Color(0xFFE8EDF3),
                        valueColor:
                        const AlwaysStoppedAnimation(primaryBlue),
                      ),
                    ),
                    Text(
                      "${(collectionRate * 100).toInt()}%",
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: navy,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Collection rate",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${_formatCurrency(totalCollected)} collected from ${_formatCurrency(totalExpected)} expected",
                      style: const TextStyle(
                        fontSize: 11.5,
                        height: 1.35,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.chevron_right_rounded,
                color: textMuted,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color iconBackground,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: iconColor,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.more_horiz_rounded,
                size: 19,
                color: textMuted,
              ),
            ],
          ),

          const SizedBox(height: 16),

          Text(
            title,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: textSecondary,
            ),
          ),

          const SizedBox(height: 5),

          FittedBox(
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: navy,
                letterSpacing: -0.4,
              ),
            ),
          ),

          const SizedBox(height: 4),

          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 9.5,
              color: textMuted,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // COLLECTION PERFORMANCE
  // ============================================================

  Widget _buildCollectionPerformance() {
    return Container(
      padding: const EdgeInsets.fromLTRB(17, 17, 17, 15),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Collection Performance",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      "Monthly collection trend",
                      style: TextStyle(
                        fontSize: 11,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: blueLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.trending_up_rounded,
                      size: 14,
                      color: primaryBlue,
                    ),
                    SizedBox(width: 4),
                    Text(
                      "This month",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: primaryBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 190,
            child: _buildFinancialChart(),
          ),

          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _chartLegend(
                color: primaryBlue,
                label: "Collected",
              ),
              const SizedBox(width: 20),
              _chartLegend(
                color: const Color(0xFFCBD5E1),
                label: "Due",
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chartLegend({
    required Color color,
    required String label,
  }) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildFinancialChart() {
    final maxValue = monthlyData.fold<double>(
      0,
          (previous, element) {
        final paid = (element['paid'] as num).toDouble();
        final settlement =
        (element['settlement'] as num).toDouble();

        return math.max(
          previous,
          math.max(paid, settlement),
        );
      },
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        return CustomPaint(
          size: Size(
            constraints.maxWidth,
            constraints.maxHeight,
          ),
          painter: _FinancialChartPainter(
            data: monthlyData,
            maxValue: maxValue,
          ),
        );
      },
    );
  }

  // ============================================================
  // GROUPS
  // ============================================================

  Widget _buildGroupsSection() {
    return Column(
      children: groups
          .map(
            (group) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _buildGroupCard(group),
        ),
      )
          .toList(),
    );
  }

  Widget _buildGroupCard(Map<String, dynamic> group) {
    final String status = group["status"];
    final bool active = status == "Active";

    final Color statusColor = active
        ? success
        : status == "Pending"
        ? warning
        : textSecondary;

    final Color statusBackground = active
        ? successLight
        : status == "Pending"
        ? warningLight
        : const Color(0xFFF0F2F5);

    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () {},
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: border),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: blueLight,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.groups_outlined,
                      color: primaryBlue,
                      size: 21,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          group["groupName"],
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${group["members"]} members",
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusBackground,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          status,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                ),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: border),
                    bottom: BorderSide(color: border),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _groupInfo(
                        label: "Contribution",
                        value: _formatCurrency(
                          (group["defaultAmount"] as num)
                              .toDouble(),
                        ),
                      ),
                    ),

                    Container(
                      width: 1,
                      height: 30,
                      color: border,
                    ),

                    Expanded(
                      child: Padding(
                        padding:
                        const EdgeInsets.only(left: 15),
                        child: _groupInfo(
                          label: "Next due",
                          value: _formatDate(
                            group["defaultDueDate"],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 13,
                        color: textMuted,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        "Created ${_formatDate(group["createdDate"])}",
                        style: const TextStyle(
                          fontSize: 9.5,
                          color: textMuted,
                        ),
                      ),
                    ],
                  ),

                  const Row(
                    children: [
                      Text(
                        "View details",
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: primaryBlue,
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 16,
                        color: primaryBlue,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _groupInfo({
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 9.5,
            color: textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // LOCKED GROUPS
  // ============================================================

  Widget _buildLockedGroups() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F3F6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  size: 19,
                  color: textSecondary,
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Groups",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      "Available after account verification",
                      style: TextStyle(
                        fontSize: 10.5,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          ...List.generate(
            3,
                (index) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9EDF2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 110,
                          height: 9,
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCE1E8),
                            borderRadius:
                            BorderRadius.circular(5),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Container(
                          width: 75,
                          height: 7,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE2E6EB),
                            borderRadius:
                            BorderRadius.circular(5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 16,
                    color: textMuted,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // VERIFICATION
  // ============================================================

  Widget _buildVerificationBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: warningLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFF0D99A),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.verified_user_outlined,
              color: warning,
              size: 21,
            ),
          ),

          const SizedBox(width: 12),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Verification in progress",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "Your account is being reviewed. Financial features will be enabled after verification.",
                  style: TextStyle(
                    fontSize: 10.5,
                    height: 1.4,
                    color: textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PAYMENT LINK
  // ============================================================

  Widget _buildPaymentSection() {
    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: isVerified
                ? () {
              setState(() {
                isExpanded = !isExpanded;
              });
            }
                : null,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: isVerified
                          ? blueLight
                          : const Color(0xFFF0F2F5),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      Icons.link_rounded,
                      size: 21,
                      color: isVerified
                          ? primaryBlue
                          : textMuted,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Send Payment Link",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isVerified
                                ? textPrimary
                                : textSecondary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          isVerified
                              ? "Collect payments securely"
                              : "Available after verification",
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Icon(
                    isVerified
                        ? (isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded)
                        : Icons.lock_outline_rounded,
                    color: isVerified
                        ? textSecondary
                        : textMuted,
                  ),
                ],
              ),
            ),
          ),

          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            crossFadeState: isVerified && isExpanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: _buildPaymentForm(),
            secondChild: const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentForm() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16,
      ),
      child: Column(
        children: [
          const Divider(height: 1),

          const SizedBox(height: 16),

          _buildInput(
            icon: Icons.phone_android_rounded,
            label: "Customer mobile number",
            keyboardType: TextInputType.phone,
            maxLength: 10,
          ),

          const SizedBox(height: 11),

          _buildInput(
            icon: Icons.currency_rupee_rounded,
            label: "Payment amount",
            keyboardType: TextInputType.number,
            maxLength: 8,
          ),

          const SizedBox(height: 11),

          _buildInput(
            icon: Icons.notes_rounded,
            label: "Payment note",
            maxLines: 3,
          ),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () {
                // Existing payment-link generation logic
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: navy,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              icon: const Icon(
                Icons.link_rounded,
                size: 18,
              ),
              label: const Text(
                "Generate Payment Link",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),

          const SizedBox(height: 9),

          const Text(
            "Payment links are generated securely and can be shared with the customer.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9.5,
              color: textMuted,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInput({
    required IconData icon,
    required String label,
    TextInputType? keyboardType,
    int? maxLength,
    int maxLines = 1,
  }) {
    return TextField(
      keyboardType: keyboardType,
      maxLength: maxLength,
      maxLines: maxLines,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: textPrimary,
      ),
      decoration: InputDecoration(
        counterText: "",
        prefixIcon: Icon(
          icon,
          size: 19,
          color: textSecondary,
        ),
        labelText: label,
        labelStyle: const TextStyle(
          fontSize: 12,
          color: textSecondary,
        ),
        filled: true,
        fillColor: background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(
            color: border,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(
            color: border,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(
            color: primaryBlue,
            width: 1.2,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SECTION HEADER
  // ============================================================

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
    String? actionText,
    VoidCallback? onAction,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: textSecondary,
                ),
              ),
            ],
          ),
        ),

        if (actionText != null)
          InkWell(
            onTap: onAction,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 5,
                vertical: 5,
              ),
              child: Row(
                children: [
                  Text(
                    actionText,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: primaryBlue,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: primaryBlue,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // ============================================================
  // FOOTER
  // ============================================================

  Widget _buildSecurityFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.lock_outline_rounded,
          size: 13,
          color: textMuted,
        ),
        const SizedBox(width: 5),
        Text(
          "e-Collect • Secure financial services",
          style: TextStyle(
            fontSize: 9.5,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  Future<void> _logout() async {
    await SharedPref.shared.setECollectMerchantUserName("");
    await SharedPref.shared.setECollectToken("");
    await SharedPref.shared.setECollectRefreshToken("");
    await SharedPref.shared.setECollectUserNumber("");
    await SharedPref.shared.setECollectMerchantID("");
    await SharedPref.shared.setECollectUserID("");
    await SharedPref.shared.setECollectLoginStatus(false);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => MobileNumberVerificationPage(),
      ),
    );
  }

  // ============================================================
  // HELPERS
  // ============================================================

  String _formatCurrency(double amount) {
    if (amount >= 10000000) {
      return "₹${(amount / 10000000).toStringAsFixed(1)}Cr";
    }

    if (amount >= 100000) {
      return "₹${(amount / 100000).toStringAsFixed(1)}L";
    }

    if (amount >= 1000) {
      return "₹${(amount / 1000).toStringAsFixed(1)}K";
    }

    return "₹${amount.toStringAsFixed(0)}";
  }

  String _formatDate(dynamic date) {
    if (date == null) {
      return "--";
    }

    if (date is DateTime) {
      return DateFormat("dd MMM yyyy").format(date);
    }

    return "--";
  }
}

// ================================================================
// FINTECH CHART PAINTER
// ================================================================

class _FinancialChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> data;
  final double maxValue;

  _FinancialChartPainter({
    required this.data,
    required this.maxValue,
  });

  @override
  void paint(
      Canvas canvas,
      Size size,
      ) {
    const leftPadding = 42.0;
    const rightPadding = 8.0;
    const topPadding = 10.0;
    const bottomPadding = 30.0;

    final chartWidth =
        size.width - leftPadding - rightPadding;

    final chartHeight =
        size.height - topPadding - bottomPadding;

    final gridPaint = Paint()
      ..color = const Color(0xFFE9EDF2)
      ..strokeWidth = 1;

    // Grid
    for (int i = 0; i <= 4; i++) {
      final y = topPadding +
          chartHeight -
          (chartHeight * i / 4);

      canvas.drawLine(
        Offset(leftPadding, y),
        Offset(size.width - rightPadding, y),
        gridPaint,
      );
    }

    if (data.isEmpty) return;

    final paidPoints = <Offset>[];
    final duePoints = <Offset>[];

    for (int i = 0; i < data.length; i++) {
      final x = leftPadding +
          chartWidth *
              (i / math.max(1, data.length - 1));

      final paid =
      (data[i]['paid'] as num).toDouble();

      final due =
      (data[i]['due'] as num).toDouble();

      final paidY = topPadding +
          chartHeight -
          ((paid / maxValue) * chartHeight);

      final dueY = topPadding +
          chartHeight -
          ((due / maxValue) * chartHeight);

      paidPoints.add(
        Offset(x, paidY),
      );

      duePoints.add(
        Offset(x, dueY),
      );

      // X labels
      final textPainter = TextPainter(
        text: TextSpan(
          text: data[i]['month'].toString(),
          style: const TextStyle(
            fontSize: 9,
            color: Color(0xFF8B95A5),
            fontWeight: FontWeight.w500,
          ),
        ),
      //  textDirection: TextDirection(),
      )..layout();

      textPainter.paint(
        canvas,
        Offset(
          x - textPainter.width / 2,
          size.height - 19,
        ),
      );
    }

    // Paid line
    final paidPath = Path();

    for (int i = 0; i < paidPoints.length; i++) {
      if (i == 0) {
        paidPath.moveTo(
          paidPoints[i].dx,
          paidPoints[i].dy,
        );
      } else {
        paidPath.lineTo(
          paidPoints[i].dx,
          paidPoints[i].dy,
        );
      }
    }

    final paidPaint = Paint()
      ..color = const Color(0xFF1769E0)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(
      paidPath,
      paidPaint,
    );

    // Due line
    final duePath = Path();

    for (int i = 0; i < duePoints.length; i++) {
      if (i == 0) {
        duePath.moveTo(
          duePoints[i].dx,
          duePoints[i].dy,
        );
      } else {
        duePath.lineTo(
          duePoints[i].dx,
          duePoints[i].dy,
        );
      }
    }

    final duePaint = Paint()
      ..color = const Color(0xFFB8C2D0)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(
      duePath,
      duePaint,
    );

    // Paid points
    final pointPaint = Paint()
      ..color = const Color(0xFF1769E0)
      ..style = PaintingStyle.fill;

    for (final point in paidPoints) {
      canvas.drawCircle(
        point,
        4,
        pointPaint,
      );

      final innerPaint = Paint()
        ..color = Colors.white;

      canvas.drawCircle(
        point,
        1.7,
        innerPaint,
      );
    }
  }

  @override
  bool shouldRepaint(
      covariant _FinancialChartPainter oldDelegate,
      ) {
    return oldDelegate.data != data ||
        oldDelegate.maxValue != maxValue;
  }
}
// class GroupHomePageUI extends StatefulWidget {
//   const GroupHomePageUI({super.key});
//
//   @override
//   State<GroupHomePageUI> createState() => _GroupHomePageUIState();
// }
//
// class _GroupHomePageUIState extends State<GroupHomePageUI> {
//   String userBranchCode = "BR001";
//   String userCorpCode = "CORP001";
//   String groupUserName = "";
//   bool isExpanded = false;
//   final int availableMembers = 25;
//   final int selectedMonthIndex = DateTime.now().month - 1;
//   final int currentYear = DateTime.now().year;
//   final data = [
//     {
//       'month': 'Jan',
//       'settlement': 50000,
//       'paid': 42000,
//       'due': 8000,
//     },
//     {
//       'month': 'Feb',
//       'settlement': 48000,
//       'paid': 45000,
//       'due': 3000,
//     },
//     {
//       'month': 'Mar',
//       'settlement': 53000,
//       'paid': 47000,
//       'due': 6000,
//     },
//   ];
//
//   final List<String> months = [
//     'Jan','Feb','Mar','Apr','May','Jun',
//     'Jul','Aug','Sep','Oct','Nov','Dec'
//   ];
//   final Map<String, dynamic> monthData = {
//     "collected": 32000,
//     "due": 8000,
//   };
//
//   // 🔹 VERIFICATION STATE - Change this to true/false to test
//   bool isVerified = true; // Set to false for unverified state
//
//   // Dummy groups data
//   final List<Map<String, dynamic>> groups = [
//     {
//       "groupName": "Group A",
//       "defaultAmount": 5000,
//       "defaultDueDate": DateTime.now().add(const Duration(days: 5)),
//       "status": "Active",
//       "createdDate": DateTime.now().subtract(const Duration(days: 30))
//     },
//     {
//       "groupName": "Group B",
//       "defaultAmount": 3000,
//       "defaultDueDate": DateTime.now().add(const Duration(days: 12)),
//       "status": "Inactive",
//       "createdDate": DateTime.now().subtract(const Duration(days: 45))
//     },
//     {
//       "groupName": "Group C",
//       "defaultAmount": 7500,
//       "defaultDueDate": DateTime.now().add(const Duration(days: 3)),
//       "status": "Active",
//       "createdDate": DateTime.now().subtract(const Duration(days: 15))
//     },
//     {
//       "groupName": "Group D",
//       "defaultAmount": 2500,
//       "defaultDueDate": DateTime.now().add(const Duration(days: 20)),
//       "status": "Pending",
//       "createdDate": DateTime.now().subtract(const Duration(days: 60))
//     },
//   ];
//   void getSharedData() async {
//     var name  = await SharedPref.shared.getECollectMerchantName();
// setState(() {
//   groupUserName  = name;
// });
//
//
//
//   }
//
//   @override
//   void initState() {
//     getSharedData();
//     super.initState();
//   }
//   @override
//   Widget build(BuildContext context) {
//     const totalCollected = 100;
//     const totalDue = 50;
//     final activeGroups = groups.where((g) => g["status"] == "Active").length;
//
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: SafeArea(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               /// 🔹 Welcome Card
//               _buildWelcomeCard(),
//               const SizedBox(height: 24),
//
//               /// 🔹 Verification Banner (shown when not verified)
//               if (!isVerified) _buildVerificationBanner(),
//               if (!isVerified) const SizedBox(height: 24),
//
//               /// 🔹 Monthly Financial Summary (shown only when verified)
//               if (isVerified) ...[
//                 Container(
//                   height: 340,
//                   padding: const EdgeInsets.all(16),
//                   child: Column(
//                     children: [
//                       // Legend
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           _legendItem(Colors.blue, "Settlement"),
//                           const SizedBox(width: 20),
//                           _legendItem(Colors.green, "Paid"),
//                           const SizedBox(width: 20),
//                           _legendItem(Colors.red, "Due"),
//                         ],
//                       ),
//                       const SizedBox(height: 16),
//
//                       // Chart
//                       Expanded(
//                         child: Chart(
//                           data: data,
//                           variables: {
//                             'month': Variable(
//                               accessor: (Map map) => map['month'].toString(),
//                             ),
//                             'settlement': Variable(
//                               accessor: (Map map) => map['settlement'] as num,
//                             ),
//                             'paid': Variable(
//                               accessor: (Map map) => map['paid'] as num,
//                             ),
//                             'due': Variable(
//                               accessor: (Map map) => map['due'] as num,
//                             ),
//                           },
//                           marks: [
//                             LineMark(
//                               position: Varset('month') * Varset('settlement'),
//                               color: ColorEncode(value: Colors.blue),
//                             ),
//                             PointMark(
//                               position: Varset('month') * Varset('settlement'),
//                               color: ColorEncode(value: Colors.blue),
//                             ),
//                             LineMark(
//                               position: Varset('month') * Varset('paid'),
//                               color: ColorEncode(value: Colors.green),
//                             ),
//                             PointMark(
//                               position: Varset('month') * Varset('paid'),
//                               color: ColorEncode(value: Colors.green),
//                             ),
//                             LineMark(
//                               position: Varset('month') * Varset('paid'),
//                               color: ColorEncode(value: Colors.green),
//                             ),
//                             PointMark(
//                               position: Varset('month') * Varset('paid'),
//                               color: ColorEncode(value: Colors.green),
//                             ),
//                             LineMark(
//                               position: Varset('month') * Varset('due'),
//                               color: ColorEncode(value: Colors.red),
//                             ),
//                             PointMark(
//                               position: Varset('month') * Varset('due'),
//                               color: ColorEncode(value: Colors.red),
//                             ),
//                           ],
//                           axes: [
//                             Defaults.horizontalAxis,
//                             Defaults.verticalAxis,
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 )
//                 // Text(
//                 //   "${months[selectedMonthIndex]} $currentYear Financials",
//                 //   style: const TextStyle(
//                 //     fontSize: 18,
//                 //     fontWeight: FontWeight.w700,
//                 //   ),
//                 // ),
//                 // const SizedBox(height: 16),
//                 //
//                 // GridView.count(
//                 //   shrinkWrap: true,
//                 //   physics: const NeverScrollableScrollPhysics(),
//                 //   crossAxisCount: 2,
//                 //   childAspectRatio: 1.15,
//                 //   crossAxisSpacing: 14,
//                 //   mainAxisSpacing: 14,
//                 //   children: [
//                 //     _modernStatCard(
//                 //       title: "Total Collected",
//                 //       value: "₹${monthData["collected"]}",
//                 //       color: Colors.teal,
//                 //       icon: Icons.arrow_downward,
//                 //     ),
//                 //     _modernStatCard(
//                 //       title: "Pending Dues",
//                 //       value: "₹${monthData["due"]}",
//                 //       color: Colors.orange,
//                 //       icon: Icons.arrow_upward,
//                 //     ),
//                 //     _modernStatCard(
//                 //       title: "Active Groups",
//                 //       value: activeGroups.toString(),
//                 //       color: const Color(0xFF6C63FF),
//                 //       icon: Icons.group,
//                 //     ),
//                 //     _modernStatCard(
//                 //       title: "Active Members",
//                 //       value: availableMembers.toString(),
//                 //       color: const Color(0xFFEA307B),
//                 //       icon: Icons.groups,
//                 //     ),
//                 //   ],
//                 // ),
//                 //
//                 // const SizedBox(height: 24),
//               ],
//
//               /// 🔹 Cumulative Overview (shown only when verified)
//               if (isVerified) ...[
//                 _buildCumulativeOverview(totalCollected, totalDue),
//                 const SizedBox(height: 24),
//               ],
//
//               /// 🔹 Groups Section - Conditional based on verification
//               if (isVerified) ...[
//                 _buildGroupsSection(),
//                 const SizedBox(height: 20),
//               ] else ...[
//                 _buildUnverifiedGroupsSection(),
//                 const SizedBox(height: 20),
//               ],
//
//               /// 🔹 Expandable Payment Section (always visible but disabled when unverified)
//               _buildPaymentSection(),
//
//               const SizedBox(height: 20),
//             ],
//           ),
//         ),
//       ),
//       // bottomSheet: Container(decoration: BoxDecoration(
//       //
//       //   borderRadius: BorderRadius.circular(10),
//       //   color: Colors.white
//       // ),),
//     );
//   }
//
//   /// ================= UI COMPONENTS =================
//
//   Widget _buildWelcomeCard() {
//     return Container(
//       padding: const EdgeInsets.all(18),
//       decoration: _modernCardDecoration(),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(3),
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               gradient: LinearGradient(
//                 colors: [
//                   Color(0xFFEA307B),
//                   home2,
//                 ],
//               ),
//             ),
//             child: CircleAvatar(
//               radius: 26,
//               backgroundColor: Colors.white,
//               child: Icon(Icons.person, color: Color(0xFFEA307B)),
//             ),
//           ),
//           const SizedBox(width: 14),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   "Welcome back",
//                   style: TextStyle(
//                     fontSize: 13,
//                     color: Colors.grey.shade600,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   groupUserName,
//                   style: const TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.w700,
//                     letterSpacing: 0.3,
//                   ),
//                 ),
//                 if (!isVerified) ...[
//                   const SizedBox(height: 4),
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//                     decoration: BoxDecoration(
//                       color: Colors.orange.shade100,
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Text(
//                       "Pending Verification",
//                       style: TextStyle(
//                         fontSize: 10,
//                         fontWeight: FontWeight.w500,
//                         color: Colors.orange.shade800,
//                       ),
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//           Container(
//             decoration: BoxDecoration(
//               color: Colors.grey.shade100,
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: IconButton(
//               icon: const Icon(Icons.settings_outlined),
//               onPressed: () {
//                 SharedPref.shared.setECollectMerchantUserName("");
//                 SharedPref.shared.setECollectToken("");
//                 SharedPref.shared.setECollectRefreshToken("");
//                 SharedPref.shared.setECollectRefreshToken("");
//                 SharedPref.shared.setECollectUserNumber("");
//                 SharedPref.shared.setECollectMerchantID("");
//                 SharedPref.shared.setECollectUserID("");
//                 SharedPref.shared.setECollectLoginStatus(false);
//                 Navigator.pushReplacement(context, MaterialPageRoute(builder: (BuildContext context)=> MobileNumberVerificationPage()));
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildVerificationBanner() {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             Colors.orange.shade50,
//             Colors.orange.shade100.withValues(alpha:0.3),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(
//           color: Colors.orange.shade300.withValues(alpha:0.3),
//           width: 2,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.orange.withValues(alpha:0.1),
//             blurRadius: 20,
//             offset: const Offset(0, 8),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.orange.shade100,
//               shape: BoxShape.circle,
//             ),
//             child: Icon(
//               Icons.verified_outlined,
//               color: Colors.orange.shade700,
//               size: 28,
//             ),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   "Verification Pending",
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w700,
//                     color: Colors.orange.shade800,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   "Your account is under review. You'll get full access once verified.",
//                   style: TextStyle(
//                     fontSize: 13,
//                     color: Colors.orange.shade700,
//                     height: 1.4,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//   Widget _legendItem(Color color, String label) {
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Container(
//           width: 12,
//           height: 12,
//           decoration: BoxDecoration(
//             color: color,
//             shape: BoxShape.circle,
//           ),
//         ),
//         const SizedBox(width: 6),
//         Text(
//           label,
//           style: const TextStyle(
//             fontSize: 13,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       ],
//     );
//   }
//   Widget _buildCumulativeOverview(int totalCollected, int totalDue) {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             Colors.white,
//             Colors.grey.shade50,
//           ],
//         ),
//         borderRadius: BorderRadius.circular(24),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withValues(alpha:0.05),
//             blurRadius: 20,
//             offset: const Offset(0, 8),
//           ),
//           BoxShadow(
//             color: Colors.black.withValues(alpha:0.02),
//             blurRadius: 4,
//             offset: const Offset(0, 2),
//           ),
//         ],
//         border: Border.all(
//           color: Colors.white.withValues(alpha:0.5),
//           width: 1,
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: [home1.withValues(alpha:0.1), home1.withValues(alpha:0.05)],
//                   ),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Icon(
//                   Icons.calendar_today,
//                   size: 20,
//                   color: Color(0xFFEA307B),
//                 ),
//               ),
//               const SizedBox(width: 12),
//               const Text(
//                 "Monthly Overview",
//                 style: TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.w700,
//                   letterSpacing: -0.3,
//                 ),
//               ),
//               const Spacer(),
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                 decoration: BoxDecoration(
//                   color: Color(0xFFEA307B).withValues(alpha:0.1),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Text(
//                   _getMonthYear(),
//                   style: TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w500,
//                     color: Color(0xFFEA307B),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 24),
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//                 colors: [
//                   Colors.teal.shade50,
//                   Colors.teal.shade50.withValues(alpha:0.3),
//                 ],
//               ),
//               borderRadius: BorderRadius.circular(20),
//               border: Border.all(
//                 color: Colors.teal.withValues(alpha:0.2),
//                 width: 1,
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       "Total Collected",
//                       style: TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.w500,
//                         color: Colors.teal.shade700,
//                         letterSpacing: -0.2,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       "₹$totalCollected",
//                       style: const TextStyle(
//                         fontSize: 28,
//                         fontWeight: FontWeight.w800,
//                         letterSpacing: -0.5,
//                       ),
//                     ),
//                   ],
//                 ),
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(16),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.teal.withValues(alpha:0.1),
//                         blurRadius: 10,
//                         offset: const Offset(0, 4),
//                       ),
//                     ],
//                   ),
//                   child: Icon(
//                     Icons.arrow_upward_rounded,
//                     color: Colors.teal,
//                     size: 24,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 20),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     "Collection Progress",
//                     style: TextStyle(
//                       fontSize: 13,
//                       fontWeight: FontWeight.w500,
//                       color: Colors.grey.shade600,
//                     ),
//                   ),
//                   Text(
//                     "${((totalCollected / (totalCollected + totalDue)) * 100).toStringAsFixed(1)}%",
//                     style: TextStyle(
//                       fontSize: 13,
//                       fontWeight: FontWeight.w700,
//                       color: Color(0xFFEA307B),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 8),
//               TweenAnimationBuilder(
//                 tween: Tween<double>(begin: 0, end: totalCollected / (totalCollected + totalDue)),
//                 duration: const Duration(milliseconds: 1000),
//                 curve: Curves.easeOutCubic,
//                 builder: (context, value, child) {
//                   return ClipRRect(
//                     borderRadius: BorderRadius.circular(12),
//                     child: LinearProgressIndicator(
//                       value: value,
//                       minHeight: 12,
//                       backgroundColor: Colors.grey.shade100,
//                       valueColor: AlwaysStoppedAnimation(Color(0xFFEA307B)),
//                     ),
//                   );
//                 },
//               ),
//             ],
//           ),
//           const SizedBox(height: 20),
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//                 colors: [
//                   Colors.orange.shade50,
//                   Colors.orange.shade50.withValues(alpha:0.3),
//                 ],
//               ),
//               borderRadius: BorderRadius.circular(20),
//               border: Border.all(
//                 color: Colors.orange.withValues(alpha:0.2),
//                 width: 1,
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       "Pending Dues",
//                       style: TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.w500,
//                         color: Colors.orange.shade700,
//                         letterSpacing: -0.2,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       "₹$totalDue",
//                       style: const TextStyle(
//                         fontSize: 28,
//                         fontWeight: FontWeight.w800,
//                         letterSpacing: -0.5,
//                       ),
//                     ),
//                   ],
//                 ),
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(16),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.orange.withValues(alpha:0.1),
//                         blurRadius: 10,
//                         offset: const Offset(0, 4),
//                       ),
//                     ],
//                   ),
//                   child: Icon(
//                     Icons.pending_actions_rounded,
//                     color: Colors.orange,
//                     size: 24,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildGroupsSection() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Text(
//               "Your Groups",
//               style: TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w700,
//                 color: Colors.grey.shade900,
//                 letterSpacing: -0.5,
//               ),
//             ),
//             const SizedBox(width: 8),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//               decoration: BoxDecoration(
//                 color: Color(0xFFEA307B).withValues(alpha:0.1),
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Text(
//                 "${groups.length}",
//                 style: TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   color: Color(0xFFEA307B),
//                 ),
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 16),
//         ListView.builder(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: groups.length,
//           itemBuilder: (context, index) {
//             return _buildGroupCard(groups[index]);
//           },
//         ),
//       ],
//     );
//   }
//
//   Widget _buildUnverifiedGroupsSection() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Text(
//               "Your Groups",
//               style: TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w700,
//                 color: Colors.grey.shade400,
//                 letterSpacing: -0.5,
//               ),
//             ),
//             const SizedBox(width: 8),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//               decoration: BoxDecoration(
//                 color: Colors.grey.shade200,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Text(
//                 "0",
//                 style: TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   color: Colors.grey.shade500,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 16),
//         // Greyed out placeholder groups
//         ...List.generate(3, (index) => _buildGreyedGroupCard()),
//       ],
//     );
//   }
//
//   Widget _buildGreyedGroupCard() {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         color: Colors.grey.shade50,
//         borderRadius: BorderRadius.circular(24),
//         border: Border.all(
//           color: Colors.grey.shade200,
//           width: 1,
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Expanded(
//                 child: Container(
//                   height: 24,
//                   width: 120,
//                   decoration: BoxDecoration(
//                     color: Colors.grey.shade300,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade300,
//                   borderRadius: BorderRadius.circular(30),
//                 ),
//                 child: Text(
//                   "Locked",
//                   style: TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.grey.shade600,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Row(
//             children: [
//               Container(
//                 height: 32,
//                 width: 100,
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade300,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//               ),
//               const Spacer(),
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade200,
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(
//                       Icons.lock_outline,
//                       size: 14,
//                       color: Colors.grey.shade500,
//                     ),
//                     const SizedBox(width: 4),
//                     Text(
//                       "Locked",
//                       style: TextStyle(
//                         fontSize: 11,
//                         fontWeight: FontWeight.w500,
//                         color: Colors.grey.shade500,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 20),
//           Container(
//             padding: const EdgeInsets.symmetric(vertical: 8),
//             decoration: BoxDecoration(
//               border: Border(
//                 top: BorderSide(
//                   color: Colors.grey.shade200,
//                   width: 1,
//                 ),
//                 bottom: BorderSide(
//                   color: Colors.grey.shade200,
//                   width: 1,
//                 ),
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Icon(
//                             Icons.calendar_today_rounded,
//                             size: 14,
//                             color: Colors.grey.shade400,
//                           ),
//                           const SizedBox(width: 6),
//                           Text(
//                             "Created",
//                             style: TextStyle(
//                               fontSize: 11,
//                               fontWeight: FontWeight.w500,
//                               color: Colors.grey.shade400,
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 6),
//                       Container(
//                         height: 16,
//                         width: 80,
//                         decoration: BoxDecoration(
//                           color: Colors.grey.shade300,
//                           borderRadius: BorderRadius.circular(4),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Container(
//                   width: 1,
//                   height: 30,
//                   color: Colors.grey.shade200,
//                 ),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Icon(
//                             Icons.event_available_rounded,
//                             size: 14,
//                             color: Colors.grey.shade400,
//                           ),
//                           const SizedBox(width: 6),
//                           Text(
//                             "Due Date",
//                             style: TextStyle(
//                               fontSize: 11,
//                               fontWeight: FontWeight.w500,
//                               color: Colors.grey.shade400,
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 6),
//                       Container(
//                         height: 16,
//                         width: 80,
//                         decoration: BoxDecoration(
//                           color: Colors.grey.shade300,
//                           borderRadius: BorderRadius.circular(4),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 8),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.end,
//             children: [
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade200,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(
//                       Icons.lock_outline,
//                       size: 12,
//                       color: Colors.grey.shade500,
//                     ),
//                     Text(
//                       "Access Locked",
//                       style: TextStyle(
//                         fontSize: 10,
//                         fontWeight: FontWeight.w500,
//                         color: Colors.grey.shade500,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPaymentSection() {
//     return Column(
//       children: [
//         GestureDetector(
//           onTap: isVerified ? () => setState(() => isExpanded = !isExpanded) : null,
//           child: Container(
//             padding: const EdgeInsets.all(16),
//             decoration: _cardDecoration().copyWith(
//               color: isVerified ? Colors.white : Colors.grey.shade50,
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Row(
//                   children: [
//                     Text(
//                       "Send Payment Link",
//                       style: TextStyle(
//                         fontWeight: FontWeight.w600,
//                         color: isVerified ? Colors.black : Colors.grey.shade500,
//                       ),
//                     ),
//                     if (!isVerified) ...[
//                       const SizedBox(width: 8),
//                       Icon(
//                         Icons.lock_outline,
//                         size: 16,
//                         color: Colors.grey.shade500,
//                       ),
//                     ],
//                   ],
//                 ),
//                 Icon(
//                   isVerified
//                       ? (isExpanded ? Icons.expand_less : Icons.expand_more)
//                       : Icons.lock_outline,
//                   color: isVerified ? Colors.black : Colors.grey.shade500,
//                 ),
//               ],
//             ),
//           ),
//         ),
//         AnimatedCrossFade(
//           duration: const Duration(milliseconds: 300),
//           crossFadeState: (isVerified && isExpanded)
//               ? CrossFadeState.showFirst
//               : CrossFadeState.showSecond,
//           firstChild: _buildPaymentUI(),
//           secondChild: const SizedBox.shrink(),
//         ),
//       ],
//     );
//   }
//
//   // ... (rest of your existing methods remain the same)
//
//   Widget _buildGroupCard(Map<String, dynamic> group) {
//     // Your existing group card implementation
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//
//             group["status"] == "Inactive"?
//             Colors.grey.withValues(alpha: 0.2):
//                 group["status"] == "Pending"?
//                     Colors.orange.withValues(alpha: 0.2):
//             Colors.white,
//             Colors.grey.shade50.withValues(alpha:0.6),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(24),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withValues(alpha:0.06),
//             blurRadius: 16,
//             offset: const Offset(0, 4),
//           ),
//           BoxShadow(
//             color: Colors.black.withValues(alpha:0.03),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//         border: Border.all(
//           color: Colors.white.withValues(alpha:0.8),
//           width: 1,
//         ),
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           onTap: () {
//             // Add your onTap functionality here
//           },
//           borderRadius: BorderRadius.circular(24),
//           child: Padding(
//             padding: const EdgeInsets.all(18),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 /// Top Row (Name + Status)
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Text(
//                         group["groupName"],
//                         style: const TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.w800,
//                           letterSpacing: -0.3,
//                         ),
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     _modernStatusBadge(group["status"]),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 /// Amount Highlight with modern styling
//                 Container(
//                   padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
//                   child: Row(
//                     crossAxisAlignment: CrossAxisAlignment.end,
//                     children: [
//                       Text(
//                         "₹",
//                         style: TextStyle(
//                           fontSize: 24,
//                           fontWeight: FontWeight.w600,
//                           color: Color(0xFFEA307B).withValues(alpha:0.7),
//                           height: 1,
//                         ),
//                       ),
//                       const SizedBox(width: 2),
//                       Text(
//                         "${group["defaultAmount"]}",
//                         style: TextStyle(
//                           fontSize: 32,
//                           fontWeight: FontWeight.w800,
//                           color: home1,
//                           letterSpacing: -0.5,
//                           height: 1,
//                         ),
//                       ),
//                       const Spacer(),
//                       Container(
//                         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                         decoration: BoxDecoration(
//                           color: Color(0xFFEA307B).withValues(alpha:0.08),
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Icon(
//                               Icons.trending_up_rounded,
//                               size: 14,
//                               color: Color(0xFFEA307B),
//                             ),
//                             const SizedBox(width: 4),
//                             Text(
//                               "Monthly",
//                               style: TextStyle(
//                                 fontSize: 11,
//                                 fontWeight: FontWeight.w500,
//                                 color: Color(0xFFEA307B),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 /// Modern Info Row with better visual hierarchy
//                 Container(
//                   padding: const EdgeInsets.symmetric(vertical: 8),
//                   decoration: BoxDecoration(
//                     border: Border(
//                       top: BorderSide(
//                         color: Colors.grey.shade200,
//                         width: 1,
//                       ),
//                       bottom: BorderSide(
//                         color: Colors.grey.shade200,
//                         width: 1,
//                       ),
//                     ),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       _modernInfoItem(
//                         icon: Icons.calendar_today_rounded,
//                         label: "Created",
//                         value: _formatDate(group["createdDate"]),
//                       ),
//                       Container(
//                         width: 1,
//                         height: 30,
//                         color: Colors.grey.shade200,
//                       ),
//                       _modernInfoItem(
//                         icon: Icons.event_available_rounded,
//                         label: "Due Date",
//                         value: _formatDate(group["defaultDueDate"]),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 /// Optional: Quick action indicator
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                       decoration: BoxDecoration(
//                         color: Colors.grey.shade100,
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Icon(
//                             Icons.chevron_right_rounded,
//                             size: 14,
//                             color: Colors.grey.shade600,
//                           ),
//                           Text(
//                             "View Details",
//                             style: TextStyle(
//                               fontSize: 10,
//                               fontWeight: FontWeight.w500,
//                               color: Colors.grey.shade600,
//                             ),
//                           ),
//                         ],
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
//   Widget _modernStatusBadge(String status) {
//     Color badgeColor;
//     Color textColor;
//     IconData icon;
//
//     switch(status.toLowerCase()) {
//       case 'active':
//         badgeColor = Colors.green.shade50;
//         textColor = Colors.green.shade700;
//         icon = Icons.check_circle_rounded;
//         break;
//       case 'inactive':
//         badgeColor = Colors.grey.shade100;
//         textColor = Colors.grey.shade600;
//         icon = Icons.circle_rounded;
//         break;
//       case 'pending':
//         badgeColor = Colors.orange.shade50;
//         textColor = Colors.orange.shade700;
//         icon = Icons.pending_rounded;
//         break;
//       default:
//         badgeColor = Colors.blue.shade50;
//         textColor = Colors.blue.shade700;
//         icon = Icons.info_rounded;
//     }
//
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             badgeColor,
//             badgeColor.withValues(alpha:0.7),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(30),
//         border: Border.all(
//           color: textColor.withValues(alpha:0.2),
//           width: 1,
//         ),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(
//             icon,
//             size: 14,
//             color: textColor,
//           ),
//           const SizedBox(width: 6),
//           Text(
//             status,
//             style: TextStyle(
//               fontSize: 12,
//               fontWeight: FontWeight.w600,
//               color: textColor,
//               letterSpacing: -0.2,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _modernInfoItem({
//     required IconData icon,
//     required String label,
//     required String value,
//   }) {
//     return Expanded(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(
//                 icon,
//                 size: 14,
//                 color: Color(0xFFEA307B),
//               ),
//               const SizedBox(width: 6),
//               Text(
//                 label,
//                 style: TextStyle(
//                   fontSize: 11,
//                   fontWeight: FontWeight.w500,
//                   color: Colors.grey.shade500,
//                   letterSpacing: -0.2,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 6),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
//               color: Colors.grey.shade800,
//               letterSpacing: -0.2,
//             ),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPaymentUI() {
//     return Container(
//       margin: const EdgeInsets.only(top: 16, left: 5, right: 5, bottom: 5),
//       padding: const EdgeInsets.all(20),
//       decoration: _cardDecoration(),
//       child: Column(
//         children: [
//           Container(
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(16),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withValues(alpha:0.02),
//                   blurRadius: 10,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: TextField(
//               maxLength: 10,
//               keyboardType: TextInputType.phone,
//               decoration: InputDecoration(
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   borderSide: BorderSide.none,
//                 ),
//                 enabledBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   borderSide: BorderSide(color: Colors.grey.shade200),
//                 ),
//                 focusedBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   borderSide: BorderSide(color: home1, width: 1.5),
//                 ),
//                 counterText: "",
//                 prefixIcon: Icon(Icons.phone_android, color: Color(0xFFEA307B), size: 22),
//                 labelText: "Mobile Number",
//                 labelStyle: TextStyle(color: Colors.grey.shade600),
//                 fillColor: Colors.grey.shade50,
//                 filled: true,
//                 contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//               ),
//             ),
//           ),
//           const SizedBox(height: 16),
//           Container(
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(16),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withValues(alpha:0.02),
//                   blurRadius: 10,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: TextField(
//               maxLength: 8,
//
//               keyboardType: TextInputType.number,
//               decoration: InputDecoration(
//                 counterText: '',
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   borderSide: BorderSide.none,
//                 ),
//                 enabledBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   borderSide: BorderSide(color: Colors.grey.shade200),
//                 ),
//                 focusedBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   borderSide: BorderSide(color: home1, width: 1.5),
//                 ),
//                 prefixIcon: Icon(Icons.currency_rupee, color: Color(0xFFEA307B), size: 22),
//                 labelText: "Amount",
//                 labelStyle: TextStyle(color: Colors.grey.shade600),
//                 fillColor: Colors.grey.shade50,
//                 filled: true,
//                 contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//               ),
//             ),
//           ),
//           const SizedBox(height: 16),
//           Container(
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(16),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withValues(alpha:0.02),
//                   blurRadius: 10,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: TextField(
//               maxLines: 3,
//               decoration: InputDecoration(
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   borderSide: BorderSide.none,
//                 ),
//                 enabledBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   borderSide: BorderSide(color: Colors.grey.shade200),
//                 ),
//                 focusedBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   borderSide: BorderSide(color: home1, width: 1.5),
//                 ),
//                 labelText: "Note (optional)",
//                 labelStyle: TextStyle(color: Colors.grey.shade600),
//                 hintText: "Add a note for this payment...",
//                 hintStyle: TextStyle(color: Colors.grey.shade400),
//                 fillColor: Colors.grey.shade50,
//                 filled: true,
//                 contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//               ),
//             ),
//           ),
//           const SizedBox(height: 28),
//           SizedBox(
//             width: double.infinity,
//             child: ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: home2,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(vertical: 14),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(14),
//                 ),
//                 elevation: 0,
//                 shadowColor: home1.withValues(alpha:0.3),
//               ),
//               onPressed: isVerified
//                   ? () {
//                 // Handle payment link generation
//               }
//                   : null,
//               child: Text(
//                 isVerified ? "Generate Payment Link" : "Access Locked",
//                 style:  TextStyle(
//
//                   fontSize: 16,
//                   fontWeight: FontWeight.w600,
//                   letterSpacing: 0.3,
//                 ),
//               ),
//             ),
//           ),
//           if (!isVerified) ...[
//             const SizedBox(height: 12),
//             Container(
//               padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
//               decoration: BoxDecoration(
//                 color: Colors.orange.shade50,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(
//                   color: Colors.orange.shade200,
//                 ),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(
//                     Icons.info_outline,
//                     size: 16,
//                     color: Colors.orange.shade700,
//                   ),
//                   const SizedBox(width: 8),
//                   Text(
//                     "Verification required to generate payment links",
//                     style: TextStyle(
//                       fontSize: 12,
//                       color: Colors.orange.shade700,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }
//
//   BoxDecoration _cardDecoration() {
//     return BoxDecoration(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(16),
//       boxShadow: [
//         BoxShadow(
//             color: Colors.black.withValues(alpha:0.08),
//             blurRadius: 7,
//             spreadRadius: 4
//         ),
//       ],
//     );
//   }
//
//   String _formatDate(DateTime date) {
//     return DateFormat('MMM dd, yyyy').format(date);
//   }
// }
//
//
// String _getMonthYear() {
//   final now = DateTime.now();
//   return DateFormat('MMM yyyy').format(now);
// }
//
// BoxDecoration _modernCardDecoration() {
//   return BoxDecoration(
//     color: Colors.white,
//     borderRadius: BorderRadius.circular(18),
//     boxShadow: [
//       BoxShadow(
//         color: Colors.black.withValues(alpha:0.05),
//         blurRadius: 12,
//         offset: const Offset(0, 6),
//       ),
//     ],
//   );
// }
//
// const Color home1 = Color(0xFF6C63FF);