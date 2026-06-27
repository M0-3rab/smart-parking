import 'dart:async';
import 'package:flutter/material.dart';
import 'package:smart_parking/features/session/parking_session_screen.dart';
import 'package:smart_parking/features/home/home_screen.dart';

class PaymentScreen extends StatefulWidget {
  final String? fromTime;
  final String? toTime;
  final int? membersCount;
  const PaymentScreen({
    super.key,
    this.fromTime,
    this.toTime,
    this.membersCount,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final Color appMainColor = const Color(0xFF334E77);
  final Color bgColor = const Color(0xFFF6F9FF);
  int selectedPaymentMethod = 0;

  @override
  Widget build(BuildContext context) {
    final int count = widget.membersCount ?? 3;
    final double parkingFee = (count / 3) * 45;
    const double serviceFee = 5.0;
    final double totalAmount = parkingFee + serviceFee;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.arrow_back_ios_new,
                      color: appMainColor, size: 22),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: appMainColor,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                            color: appMainColor.withValues(alpha: 0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 5)),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Text("PAYMENT",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 40),
              ],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Payment Method",
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87)),
            const SizedBox(height: 20),
            buildPaymentOption(
              index: 0,
              title: "Credit Card",
              subtitle: "**** 1234",
              icon: Icons.credit_card,
              iconBgColor: const Color(0xFFADC8FF),
            ),
            const SizedBox(height: 15),
            buildPaymentOption(
              index: 1,
              title: "Apple Pay",
              subtitle: "Digital Wallet",
              icon: Icons.account_balance_wallet_outlined,
              iconBgColor: const Color(0xFFE5E9F0),
            ),
            const SizedBox(height: 25),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const AddNewCardScreen()),
                );
              },
              borderRadius: BorderRadius.circular(
                  20),
              child: buildInwardShadowContainer(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_circle_outline,
                        color: appMainColor, size: 20),
                    const SizedBox(width: 10),
                    Text(
                      "Add New Card",
                      style: TextStyle(
                        color: appMainColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
            const Text("Summary",
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87)),
            const SizedBox(height: 20),
            buildNeumorphicCard(
              child: Column(
                children: [
                  buildSummaryRow("Parking Duration",
                      "2 Hours"), 
                  const Divider(height: 30, thickness: 0.5),
                  buildSummaryRow(
                      "Parking Fee", "${parkingFee.toStringAsFixed(0)} EGP"),
                  const SizedBox(height: 15),
                  buildSummaryRow(
                      "Service Fee", "${serviceFee.toStringAsFixed(0)} EGP"),
                  const Divider(height: 40, thickness: 1),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total Amount",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      Text("${totalAmount.toStringAsFixed(0)} EGP",
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: appMainColor)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 65,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PaymentSuccessScreen(
                        nextScreen: const HomeScreen(),
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: appMainColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(35),
                  ),
                  elevation: 8,
                  shadowColor: appMainColor.withValues(alpha: 0.4),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Confirm Payment",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 10),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildPaymentOption(
      {required int index,
      required String title,
      required String subtitle,
      required IconData icon,
      required Color iconBgColor}) {
    bool isSelected = selectedPaymentMethod == index;
    return GestureDetector(
      onTap: () => setState(() => selectedPaymentMethod = index),
      child: buildNeumorphicCard(
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: iconBgColor, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: appMainColor),
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15)),
                Text(subtitle,
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
            const Spacer(),
            Icon(
                isSelected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: appMainColor),
          ],
        ),
      ),
    );
  }

  Widget buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      ],
    );
  }

  Widget buildNeumorphicCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 15,
              offset: const Offset(0, 8)),
        ],
      ),
      child: child,
    );
  }

  Widget buildInwardShadowContainer({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: appMainColor.withValues(alpha: 0.2),
            style: BorderStyle.solid),
        boxShadow: [
          const BoxShadow(
              color: Colors.white, offset: Offset(-3, -3), blurRadius: 8),
          BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              offset: const Offset(3, 3),
              blurRadius: 8),
        ],
      ),
      child: child,
    );
  }
}

class AddNewCardScreen extends StatefulWidget {
  const AddNewCardScreen({super.key});

  @override
  State<AddNewCardScreen> createState() => _AddNewCardScreenState();
}

class _AddNewCardScreenState extends State<AddNewCardScreen> {
  final Color appMainColor = const Color(0xFF334E77);
  final Color bgColor = const Color(0xFFF6F9FF);
  final TextEditingController cardHolderController = TextEditingController();
  final TextEditingController cardNumberController = TextEditingController();
  final TextEditingController expiryController = TextEditingController();
  final TextEditingController cvvController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.arrow_back_ios_new,
                      color: appMainColor, size: 22),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: appMainColor,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                            color: appMainColor.withValues(alpha: 0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 5)),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Text("ADD NEW CARD",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 40),
              ],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildCreditCardPreview(),
            const SizedBox(height: 40),
            const Text("Card Details",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            buildInputField(
                label: "Card Holder Name",
                controller: cardHolderController,
                hint: "Please Enter Your Name.."),
            const SizedBox(height: 20),
            buildInputField(
                label: "Card Number",
                controller: cardNumberController,
                hint: "xxxx xxxx xxxx xxxx",
                isNumber: true),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                    child: buildInputField(
                        label: "Expiry Date",
                        controller: expiryController,
                        hint: "MM/YY")),
                const SizedBox(width: 20),
                Expanded(
                    child: buildInputField(
                        label: "CVV",
                        controller: cvvController,
                        hint: "xxx",
                        isNumber: true)),
              ],
            ),

            const SizedBox(height: 50),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: appMainColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                  elevation: 8,
                  shadowColor: appMainColor.withValues(alpha: 0.4),
                ),
                child: const Text("Save Card",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCreditCardPreview() {
    return Container(
      width: double.infinity,
      height: 200,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [appMainColor, const Color(0xFF4A6A9B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
              color: appMainColor.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(Icons.contactless, color: Colors.white, size: 30),
              Text("VISA",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic)),
            ],
          ),
          const Text("**** **** **** 1234",
              style: TextStyle(
                  color: Colors.white, fontSize: 22, letterSpacing: 2)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("CARD HOLDER",
                      style: TextStyle(color: Colors.white70, fontSize: 10)),
                  Text(
                      cardHolderController.text.isEmpty
                          ? "YOUR NAME"
                          : cardHolderController.text.toUpperCase(),
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("EXPIRES",
                      style: TextStyle(color: Colors.white70, fontSize: 10)),
                  Text("08/28",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildInputField(
      {required String label,
      required TextEditingController controller,
      required String hint,
      bool isNumber = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9), 
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              const BoxShadow(
                  color: Colors.white, offset: Offset(-2, -2), blurRadius: 5),
              BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.1),
                  offset: const Offset(2, 2),
                  blurRadius: 5),
            ],
          ),
          child: TextField(
            controller: controller,
            keyboardType: isNumber ? TextInputType.number : TextInputType.text,
            onChanged: (val) => setState(() {}), 
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
              border: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            ),
          ),
        ),
      ],
    );
  }
}


// ═══════════════════════════════════════════════════════════
// PAYMENT SUCCESS SCREEN
// ═══════════════════════════════════════════════════════════
class PaymentSuccessScreen extends StatefulWidget {
  final Widget nextScreen;
  const PaymentSuccessScreen({super.key, required this.nextScreen});
  @override
  State<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => widget.nextScreen),
          (route) => false,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF334E77),
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          CircleAvatar(radius: 80, backgroundColor: Colors.white,
              child: Icon(Icons.check, color: Color(0xFF334E77), size: 90)),
          SizedBox(height: 40),
          Text('Payment Successful!',
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }
}
