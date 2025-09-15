import 'package:aartisau/core/constants/color.dart';
import 'package:aartisau/product/models/estimate_model.dart';
import 'package:aartisau/product/provider/estimate_provider.dart';
import 'package:aartisau/product/view/widgets/slide_to_pay.dart';
import 'package:aartisau/profile/models/address_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../profile/models/user_model.dart';
import 'widgets/bill_item_widget.dart';

class EstimateBillPage extends StatefulWidget {
  final String estimateId;
  final UserModel user;

  const EstimateBillPage({
    Key? key,
    required this.estimateId,
    required this.user,
  }) : super(key: key);

  @override
  State<EstimateBillPage> createState() => _EstimateBillPageState();
}

class _EstimateBillPageState extends State<EstimateBillPage> {
  bool _showBillDetails = true;
  bool _isPaymentCompleted = false;
  AddressModel? _selectedAddress;
  bool _showAddressDropdown = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<EstimateProvider>(context, listen: false)
          .fetchEstimate(widget.estimateId);
    });

    // Safe null check for addresses
    final addresses = widget.user.addresses;
    final defaultAddress = widget.user.defaultAddress;
    if (defaultAddress != null && addresses != null) {
      _selectedAddress = addresses.firstWhere(
        (addr) => addr.id == defaultAddress.id,
        orElse: () => addresses.first,
      );
    } else if (addresses != null && addresses.isNotEmpty) {
      _selectedAddress = addresses.first;
    }
  }

  String _formatDate(DateTime? date) {
    return date != null
        ? DateFormat('MMM dd, yyyy').format(date)
        : 'Not specified';
  }

  String _formatCurrency(num? value) {
    return (value ?? 0).toStringAsFixed(2);
  }

  void _onPaymentComplete(EstimateModel estimate) {
    setState(() => _isPaymentCompleted = true);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 60),
            const SizedBox(height: 16),
            const Text(
              'Payment Successful!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Amount: ${estimate.currency ?? '₹'}${_formatCurrency(estimate.totalAmount)}',
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return AartisauColors.background;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final estimateProvider = Provider.of<EstimateProvider>(context);
    final estimate = estimateProvider.estimate;
    debugPrint("User: ${widget.user.toString()}");
    debugPrint("Address: ${widget.user.addresses}");

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: estimate == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildHeader(estimate),
                if (_hasValidAddresses()) _buildAddressSelector(),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildBillSection(estimate),
                        _buildDeliveryInfo(estimate),
                        _buildNotesSection(estimate),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ],
            ),
      bottomSheet: _isPaymentCompleted || estimate == null
          ? null
          : _buildPaymentSection(estimate),
    );
  }

  bool _hasValidAddresses() {
    final addresses = widget.user.addresses;
    return addresses != null && addresses.isNotEmpty;
  }

  Widget _buildPaymentSection(EstimateModel estimate) {
    // Check if user has addresses
    if (!_hasValidAddresses()) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.location_off,
              color: Colors.orange,
              size: 48,
            ),
            const SizedBox(height: 12),
            const Text(
              'Address Required',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Please add a delivery address before making payment.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                // Navigate to profile screen to add address
                Navigator.pushNamed(context, '/profile');
              },
              icon: const Icon(Icons.add_location),
              label: const Text('Add Address'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AartisauColors.buttonColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      );
    }

    // Check if address is selected
    if (_selectedAddress == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.location_on,
              color: Colors.blue,
              size: 48,
            ),
            const SizedBox(height: 12),
            const Text(
              'Select Address',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Please select a delivery address to proceed with payment.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // All good, show payment slider
    return SlideToPay(
      totalAmount: _formatCurrency(estimate.totalAmount),
      currency: estimate.currency ?? '₹',
      onPaymentComplete: () => _onPaymentComplete(estimate),
      selectedAddressId: _selectedAddress!.id!,
      orderId: estimate.id ?? '',
    );
  }

  Widget _buildHeader(EstimateModel estimate) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AartisauColors.buttonColor,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
                const Expanded(
                  child: Text(
                    'Estimate Bill',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (estimate.id?.isNotEmpty == true)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '#${estimate.id!.substring(0, estimate.id!.length > 8 ? 8 : estimate.id!.length)}',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Amount',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    Text(
                      '${estimate.currency == 'INR' ? '₹' : estimate.currency ?? '₹'}${_formatCurrency(estimate.totalAmount)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(estimate.status),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    (estimate.status ?? 'Unknown').toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBillSection(EstimateModel estimate) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _showBillDetails = !_showBillDetails),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.receipt_long,
                      color: AartisauColors.background),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Bill Details',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Icon(
                    _showBillDetails
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          ),
          if (_showBillDetails) ..._buildBillItems(estimate),
        ],
      ),
    );
  }

  List<Widget> _buildBillItems(EstimateModel estimate) {
    final items = <Widget>[const Divider(height: 1)];
    final currency = estimate.currency ?? '₹';

    // Material Cost
    if ((estimate.materialCost ?? 0) > 0) {
      items.add(BillItemWidget(
        title: 'Material Cost',
        amount: estimate.materialCost,
        currency: currency == 'INR' ? '₹' : currency,
      ));
    }

    // Labor Cost
    if ((estimate.laborCost ?? 0) > 0) {
      items.add(BillItemWidget(
        title: 'Labor Cost',
        amount: estimate.laborCost,
        currency: currency,
      ));
    }

    // Additional Costs
    final additionalCosts = estimate.additionalCosts ?? [];
    for (final cost in additionalCosts) {
      if ((cost.amount ?? 0) > 0 && cost.description?.isNotEmpty == true) {
        items.add(BillItemWidget(
          title: cost.description!,
          amount: cost.amount,
          currency: currency,
        ));
      }
    }

    // Subtotal
    if ((estimate.subtotal ?? 0) > 0) {
      items.add(BillItemWidget(
        title: 'Subtotal',
        amount: estimate.subtotal,
        currency: currency,
      ));
    }

    // Tax
    if ((estimate.taxAmount ?? 0) > 0) {
      final taxRate = estimate.taxRate != null ? ' (${estimate.taxRate}%)' : '';
      items.add(BillItemWidget(
        title: 'Tax$taxRate',
        amount: estimate.taxAmount,
        currency: currency,
      ));
    }

    // Total
    items.add(const Divider(height: 1, thickness: 2));
    items.add(BillItemWidget(
      title: 'Total Amount',
      amount: estimate.totalAmount,
      currency: currency,
      isTotal: true,
      showDivider: false,
    ));

    return items;
  }

  Widget _buildDeliveryInfo(EstimateModel estimate) {
    if (estimate.estimatedDelivery == null && estimate.validUntil == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        children: [
          if (estimate.estimatedDelivery != null)
            _buildInfoRow(
              icon: Icons.schedule,
              text:
                  'Estimated Delivery: ${_formatDate(estimate.estimatedDelivery)}',
            ),
          if (estimate.validUntil != null) ...[
            if (estimate.estimatedDelivery != null) const SizedBox(height: 8),
            _buildInfoRow(
              icon: Icons.event_available,
              text: 'Valid Until: ${_formatDate(estimate.validUntil)}',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow({required IconData icon, required String text}) {
    return Row(
      children: [
        Icon(icon, color: Colors.blue[600], size: 20),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            color: Colors.blue[800],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildNotesSection(EstimateModel estimate) {
    final hasNotes = estimate.notes?.isNotEmpty == true;
    final hasTerms = estimate.terms?.isNotEmpty == true;

    if (!hasNotes && !hasTerms) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasNotes) ...[
            const Text(
              'Notes',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              estimate.notes!,
              style: TextStyle(color: Colors.grey[700], height: 1.4),
            ),
          ],
          if (hasTerms) ...[
            if (hasNotes) const Divider(),
            const Text(
              'Terms & Conditions',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              estimate.terms!,
              style: TextStyle(color: Colors.grey[700], height: 1.4),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAddressSelector() {
    final addresses = widget.user.addresses!;

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () =>
                setState(() => _showAddressDropdown = !_showAddressDropdown),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.location_on,
                      color: AartisauColors.background),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Delivery Address',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Icon(
                    _showAddressDropdown
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          ),
          if (_showAddressDropdown) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: DropdownButtonFormField<AddressModel>(
                value: _selectedAddress,
                borderRadius: BorderRadius.circular(12),
                isExpanded: true,
                items: addresses.map((address) {
                  final label = address.label?.isNotEmpty == true
                      ? '${address.label![0].toUpperCase()}${address.label!.substring(1)}'
                      : 'Address';
                  final street = address.street ?? '';
                  final city = address.city ?? '';
                  final displayText = '$label - $street, $city';

                  return DropdownMenuItem(
                    value: address,
                    child: Text(
                      displayText,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedAddress = value);
                  }
                },
                decoration: const InputDecoration(
                  labelText: 'Select Delivery Address',
                  prefixIcon: Icon(Icons.home),
                  border: OutlineInputBorder(),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
