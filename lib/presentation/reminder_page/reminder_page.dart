import 'package:flutter/material.dart';

import '../../core/colors.dart';

class ReminderData{
  String? customerName;
  String? customerId;
  String? customerPendingAmount;
  String? customerMobileNumber;

  ReminderData({required this.customerName,
  required this.customerId,
  required this.customerPendingAmount,
  required this.customerMobileNumber});
}

class ReminderPage extends StatefulWidget {
  final ReminderData reminderData;
  const ReminderPage({super.key, required this.reminderData});

  @override
  State<ReminderPage> createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage> {
  // Replace with your existing home1 if already defined.
  // static const Color home1 = Color(0xFF720B58);
    static const Color accent = Color(0xFFE82D78);

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  String reminderType = "WhatsApp";

  final TextEditingController phoneController =
  TextEditingController(text: "9876543210");

  final TextEditingController amountController =
  TextEditingController(text: "2000");

  @override
  void dispose() {
    phoneController.dispose();
    amountController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: home1,
              secondary: accent,
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null) {
      setState(() => selectedDate = date);
    }
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: home1,
              secondary: accent,
            ),
          ),
          child: child!,
        );
      },
    );

    if (time != null) {
      setState(() => selectedTime = time);
    }
  }

  Widget _sectionTitle(String title, {IconData? icon}) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 19, color: home1),
          const SizedBox(width: 8),
        ],
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: Color(0xFF252238),
          ),
        ),
      ],
    );
  }

  Widget _inputLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF696779),
        ),
      ),
    );
  }

  Widget _buildCustomerCard() {
    return Container(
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
              Container(
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: home1.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  Icons.person_outline_rounded,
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
                      widget.reminderData.customerName ??"",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF292633),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Account NO: ${widget.reminderData.customerId}",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.verified_rounded,
                color: Colors.green.shade600,
                size: 20,
              ),
            ],
          ),

          const SizedBox(height: 16),

          Divider(color: Colors.grey.shade200),

          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Pending Amount",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                "₹ ${widget.reminderData.customerPendingAmount}",
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: home1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateTimeField({
    required String label,
    required String hint,
    required IconData icon,
    required VoidCallback onTap,
    String? value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _inputLabel(label),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            height: 53,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F6FA),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: const Color(0xFFECEAF0)),
            ),
            child: Row(
              children: [
                Icon(icon, color: home1, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    value ?? hint,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: value != null
                          ? const Color(0xFF282536)
                          : Colors.grey.shade500,
                    ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Colors.grey.shade500,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReminderType({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
  }) {
    final isSelected = reminderType == title;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => reminderType = title);
        },
        borderRadius: BorderRadius.circular(15),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: isSelected
                ? home1.withValues(alpha: 0.055)
                : const Color(0xFFF8F8FA),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: isSelected
                  ? home1
                  : const Color(0xFFECEAF0),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    height: 38,
                    width: 38,
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(icon, color: iconColor, size: 21),
                  ),
                  Icon(
                    isSelected
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    color: isSelected ? home1 : Colors.grey.shade400,
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(height: 13),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF282536),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.4,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                isSelected ? "Selected" : "Tap to select",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? home1 : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    Widget? prefix,
    Widget? suffix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _inputLabel(label),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade400,
            ),
            prefixIcon: prefix,
            suffixIcon: suffix,
            filled: true,
            fillColor: const Color(0xFFF7F6FA),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: Color(0xFFECEAF0),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: home1,
                width: 1.3,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummary() {
    final date = selectedDate == null
        ? "Not selected"
        : "${selectedDate!.day.toString().padLeft(2, '0')}/"
        "${selectedDate!.month.toString().padLeft(2, '0')}/"
        "${selectedDate!.year}";

    final time = selectedTime?.format(context) ?? "Not selected";

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F0),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFFFE6CA),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: Color(0xFFE89A35),
            size: 21,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Reminder Summary",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF493B2B),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "$reminderType reminder of ₹${amountController.text} "
                      "will be sent to Rahul Kumar on $date at $time.",
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: Color(0xFF786B5D),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomReminder() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 53,
        child: ElevatedButton(
          onPressed: () {
            if (selectedDate == null ||
                selectedTime == null ||
                amountController.text.trim().isEmpty ||
                phoneController.text.trim().length != 10) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Please complete all reminder details"),
                ),
              );
              return;
            }

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Reminder details are ready to submit"),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: home1,
            foregroundColor: Colors.white,
            elevation: 3,
            shadowColor: home1.withValues(alpha: 0.25),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.notifications_active_outlined, size: 20),
              SizedBox(width: 9),
              Text(
                "Schedule Reminder",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F8FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: home1,
            size: 19,
          ),
        ),
        title: const Text(
          "Schedule Reminder",
          style: TextStyle(
            color: Color(0xFF252238),
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: _buildBottomReminder(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCustomerCard(),

            const SizedBox(height: 25),

            _sectionTitle(
              "Reminder Details",
              icon: Icons.event_note_rounded,
            ),

            const SizedBox(height: 16),

            _buildDateTimeField(
              label: "Reminder Date",
              hint: "Select reminder date",
              icon: Icons.calendar_month_rounded,
              value: selectedDate == null
                  ? null
                  : "${selectedDate!.day.toString().padLeft(2, '0')}/"
                  "${selectedDate!.month.toString().padLeft(2, '0')}/"
                  "${selectedDate!.year}",
              onTap: _selectDate,
            ),

            const SizedBox(height: 15),

            _buildDateTimeField(
              label: "Reminder Time",
              hint: "Select reminder time",
              icon: Icons.access_time_rounded,
              value: selectedTime?.format(context),
              onTap: _selectTime,
            ),

            const SizedBox(height: 24),

            _sectionTitle(
              "Reminder Channel",
              icon: Icons.campaign_outlined,
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                _buildReminderType(
                  title: "WhatsApp",
                  subtitle: "Send payment reminder message",
                  icon: Icons.chat_rounded,
                  iconColor: const Color(0xFF20A65A),
                ),
                const SizedBox(width: 12),
                _buildReminderType(
                  title: "Voice Call",
                  subtitle: "Automated reminder call",
                  icon: Icons.phone_in_talk_rounded,
                  iconColor: const Color(0xFF3679DC),
                ),
              ],
            ),

            const SizedBox(height: 24),

            _sectionTitle(
              "Customer Contact",
              icon: Icons.phone_android_rounded,
            ),

            const SizedBox(height: 14),

            _buildTextField(
              label: "Mobile Number",
              controller: phoneController,
              hint: "Enter customer mobile number",
              keyboardType: TextInputType.phone,
              prefix: const Padding(
                padding: EdgeInsets.only(left: 14, right: 10),
                child: Text(
                  "+91",
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              suffix: Icon(
                Icons.edit_outlined,
                color: Colors.grey.shade500,
                size: 19,
              ),
            ),

            const SizedBox(height: 22),

            _sectionTitle(
              "Reminder Amount",
              icon: Icons.currency_rupee_rounded,
            ),

            const SizedBox(height: 14),

            _buildTextField(
              label: "Enter Amount",
              controller: amountController,
              hint: "Enter reminder amount",
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              prefix: const Padding(
                padding: EdgeInsets.only(left: 14, right: 10),
                child: Text(
                  "₹",
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: home1,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),

            _buildSummary(),
          ],
        ),
      ),
    );
  }
}

