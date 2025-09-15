import 'package:flutter/material.dart';

class BillItemWidget extends StatelessWidget {
  final String title;
  final String? subtitle;
  final double? amount;
  final String currency;
  final bool isTotal;
  final bool showDivider;
  final Color? textColor;

  const BillItemWidget({
    Key? key,
    required this.title,
    this.subtitle,
    this.amount,
    this.currency = '₹',
    this.isTotal = false,
    this.showDivider = true,
    this.textColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: isTotal ? 16 : 14,
                        fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
                        color: textColor ??
                            (isTotal ? Colors.black : Colors.grey[700]),
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (amount != null)
                Text(
                  ' ${currency == 'INR' ? '₹' : currency}${amount?.toStringAsFixed(2) ?? '0.00'}',
                  style: TextStyle(
                    fontSize: isTotal ? 16 : 14,
                    fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
                    color: textColor ??
                        (isTotal ? Colors.black : Colors.grey[700]),
                  ),
                ),
            ],
          ),
        ),
        if (showDivider && !isTotal)
          Divider(
            height: 1,
            color: Colors.grey[300],
            indent: 16,
            endIndent: 16,
          ),
      ],
    );
  }
}
