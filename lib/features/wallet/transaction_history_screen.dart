import 'package:flutter/material.dart';

class TransactionHistoryScreen extends StatelessWidget {
  const TransactionHistoryScreen({super.key});
  static const Color brandColor = Color(0xFF334E77);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: brandColor),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Center(
                      child: Container(
                        width: 250, height: 55,
                        margin: const EdgeInsets.only(right: 48),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: brandColor, borderRadius: BorderRadius.circular(30)),
                        child: const Text("TRANSACTION HISTORY",
                            style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                children: [
                  _monthSection("December 2024"),
                  _txItem("Wildan Pratama", "Payment", "09 Dec 2024, 17.20", "+EGP15.00"),
                  _txItem("Zubaidah Aini", "Payment", "09 Dec 2024, 17.20", "-EGP20.00"),
                  _txItem("Wildan Pratama", "Payment", "09 Dec 2024, 17.20", "-EGP20.00"),
                  _monthSection("November 2024"),
                  _txItem("Zubaidah Aini", "Payment", "09 Nov 2024, 17.20", "-EGP20.00"),
                  _txItem("Zubaidah Aini", "Payment", "09 Nov 2024, 17.20", "-EGP20.00"),
                  _txItem("Rara Novalia Putri", "Payment", "09 Nov 2024, 17.20", "+EGP20.00"),
                  _txItem("Wildan Pratama", "Payment", "09 Nov 2024, 17.20", "-EGP20.00"),
                  _monthSection("October 2024"),
                  _txItem("Rara Novalia Putri", "Payment", "09 Oct 2024, 17.20", "-EGP20.00"),
                  _txItem("Wildan Pratama", "Payment", "09 Oct 2024, 17.20", "-EGP20.00"),
                  _txItem("Rara Novalia Putri", "Payment", "09 Oct 2024, 17.20", "-EGP20.00"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _monthSection(String month) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    color: const Color(0xFFF2F2F2),
    child: Text(month, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: brandColor)),
  );

  Widget _txItem(String name, String type, String date, String amount) {
    final bool isPositive = amount.startsWith('+');
    return Column(
      children: [
        ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(color: brandColor, shape: BoxShape.circle),
            child: const Icon(Icons.receipt_long, color: Colors.white, size: 24),
          ),
          title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          subtitle: Text("$type\n$date", style: const TextStyle(fontSize: 10, color: Colors.grey)),
          trailing: Text(amount,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13,
                  color: isPositive ? Colors.green : Colors.redAccent)),
          isThreeLine: true,
        ),
        const Divider(height: 1, indent: 70),
      ],
    );
  }
}
