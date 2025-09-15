import 'package:aartisau/core/constants/color.dart';
import 'package:aartisau/payment/provider/payment_provider.dart';
import 'package:aartisau/payment/services/payment_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SlideToPay extends StatefulWidget {
  final VoidCallback onPaymentComplete;
  final String totalAmount;
  final String currency;
  final String selectedAddressId;
  final String orderId;

  const SlideToPay({
    Key? key,
    required this.onPaymentComplete,
    required this.totalAmount,
    this.currency = '₹',
    required this.selectedAddressId,
    required this.orderId,
  }) : super(key: key);

  @override
  _SlideToPayState createState() => _SlideToPayState();
}

class _SlideToPayState extends State<SlideToPay>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  double _dragPosition = 0.0;
  double _containerWidth = 0.0;
  bool _isCompleted = false;
  final PaymentService _paymentService = PaymentService();
  final PaymentProvider _paymentProvider = PaymentProvider();

  @override
  void initState() {
    super.initState();
    _paymentService.init(
      context,
      widget.selectedAddressId,
      widget.orderId,
    );
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _paymentService.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_isCompleted) return;
    setState(() {
      _dragPosition += details.delta.dx;
      _dragPosition = _dragPosition.clamp(0.0, _containerWidth - 70);
    });
  }

  void _onPanEnd(DragEndDetails details) async {
    if (_isCompleted) return;
    final threshold = _containerWidth - 100;

    if (_dragPosition >= threshold) {
      // Check if address is selected
      if (widget.selectedAddressId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Please select a delivery address first."),
            backgroundColor: Colors.orange,
          ),
        );
        _animateBack();
        return;
      }

      // Vibrate
      HapticFeedback.lightImpact();

      setState(() => _isCompleted = true);
      _animationController.forward();

      try {
        // Step 1: Ensure payment order (use cached if available, create otherwise)
        final refs = await _paymentProvider.ensurePaymentOrder(
          estimateId: widget.orderId,
          addressId: widget.selectedAddressId,
        );

        if (refs != null &&
            (refs['razorpayOrderId']?.isNotEmpty == true) &&
            (refs['paymentId']?.isNotEmpty == true)) {
          final razorpayOrderId = refs['razorpayOrderId']!;
          final paymentId = refs['paymentId']!;
          final amount = double.parse(widget.totalAmount);
          // Step 2: Start Razorpay payment
          await _paymentService.startPayment(
            amount,
            razorpayOrderId: razorpayOrderId,
            paymentId: paymentId,
            addressId: widget.selectedAddressId,
            onPaymentComplete: widget.onPaymentComplete,
          );
        } else {
          // Failure in creating order, animate back
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Failed to create payment order.")),
          );
          _animateBack();
          setState(() => _isCompleted = false);
        }
      } catch (e) {
        debugPrint("[_onPanEnd] ❌ Exception: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Payment failed: ${e.toString()}"),
            backgroundColor: Colors.red,
          ),
        );
        _animateBack();
        setState(() => _isCompleted = false);
      }
    } else {
      _animateBack();
    }
  }

  void _animateBack() {
    _animationController.reverse().then((_) {
      setState(() {
        _dragPosition = 0.0;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      height: 70,
      child: LayoutBuilder(
        builder: (context, constraints) {
          _containerWidth = constraints.maxWidth;

          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _isCompleted
                    ? [Colors.green.shade400, Colors.green.shade600]
                    : [AartisauColors.buttonColor, AartisauColors.buttonColor],
              ),
              borderRadius: BorderRadius.circular(35),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                Center(
                  child: AnimatedOpacity(
                    opacity: _isCompleted ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 300),
                    child: Text(
                      'Slide to Pay ${widget.currency}${widget.totalAmount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                if (_isCompleted)
                  const Center(
                    child: Text(
                      'Payment Completed!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                Positioned(
                  left: _isCompleted
                      ? _containerWidth / 2 - 27
                      : _dragPosition + 8,
                  top: 8,
                  child: GestureDetector(
                    onPanUpdate: _onPanUpdate,
                    onPanEnd: _onPanEnd,
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(27),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        _isCompleted ? Icons.check : Icons.arrow_forward_ios,
                        color: _isCompleted
                            ? Colors.green
                            : AartisauColors.blackText,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
