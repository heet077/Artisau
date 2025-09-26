import 'dart:io';

import 'package:aartisau/core/constants/color.dart';
import 'package:aartisau/enums/request_status.dart';
import 'package:aartisau/product/models/product_request_model.dart';
import 'package:aartisau/product/provider/product_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class UpdateProductRequestScreen extends StatefulWidget {
  final ProductRequest request; // existing request
  final List<String> imagePaths; // optional new images
  final String requestId;

  const UpdateProductRequestScreen({
    required this.request,
    required this.imagePaths,
    required this.requestId,
    Key? key,
  }) : super(key: key);

  @override
  State<UpdateProductRequestScreen> createState() =>
      _UpdateProductRequestScreenState();
}

class _UpdateProductRequestScreenState
    extends State<UpdateProductRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  // Controllers
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _dimensionsController = TextEditingController();
  final _colorController = TextEditingController();
  final _minBudgetController = TextEditingController();
  final _maxBudgetController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedCategory = 'furniture';
  String _selectedPriority = 'medium';
  DateTime? _selectedDeadline;

  final List<String> _categories = [
    'furniture',
    'jewelry',
    'decor',
    'art',
    'clothing',
    'accessories',
    'other'
  ];

  final List<String> _priorities = ['low', 'medium', 'high', 'urgent'];

  @override
  void initState() {
    super.initState();

    // Pre-fill controllers with existing request data
    final req = widget.request;
    _titleController.text = req.title ?? '';
    _descriptionController.text = req.description ?? '';
    _colorController.text = req.specifications?.color ?? '';
    _notesController.text = req.notes ?? '';

    if (req.specifications?.dimensions != null) {
      final d = req.specifications!.dimensions!;
      _dimensionsController.text =
          '${d.length} x ${d.width} x ${d.height} ${d.unit}';
    }

    if (req.budget != null) {
      _minBudgetController.text = req.budget!['min']?.toString() ?? '';
      _maxBudgetController.text = req.budget!['max']?.toString() ?? '';
    }

    _selectedCategory = req.category ?? 'furniture';
    _selectedPriority = req.priority ?? 'medium';

    if (req.deadline != null) {
      _selectedDeadline = DateTime.tryParse(req.deadline!);
    }

    // Ensure dropdown values are valid
    if (!_categories.contains(_selectedCategory)) {
      _selectedCategory = _categories.first;
    }
    if (!_priorities.contains(_selectedPriority)) {
      _selectedPriority = _priorities[1]; // default to 'medium'
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _dimensionsController.dispose();
    _colorController.dispose();
    _minBudgetController.dispose();
    _maxBudgetController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _selectedDeadline ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDeadline = picked);
    }
  }

  void _submitUpdate() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDeadline == null) {
      _showSnackBar('Please select a deadline', Colors.red);
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final provider = Provider.of<ProductProvider>(context, listen: false);

      final updatedRequest = ProductRequest(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _selectedCategory,
        specifications: Specification(
          dimensions: _dimensionsController.text.trim().isNotEmpty
              ? (() {
                  final parts = _dimensionsController.text
                      .toLowerCase()
                      .replaceAll(' ', '')
                      .split('x');
                  double? parsePart(int idx) =>
                      parts.length > idx ? double.tryParse(parts[idx]) : null;
                  return Dimensions(
                    length: parsePart(0) ?? 0,
                    width: parsePart(1) ?? 0,
                    height: parsePart(2) ?? 0,
                    unit: 'cm',
                  );
                })()
              : null,
          color: _colorController.text.trim(),
        ),
        budget: {
          'min': double.tryParse(_minBudgetController.text) ?? 0,
          'max': double.tryParse(_maxBudgetController.text) ?? 0,
          'currency': 'INR'
        },
        deadline: _selectedDeadline!.toIso8601String(),
        priority: _selectedPriority,
        tags: widget.request.tags ?? [],
        images: widget.request.images ?? [],
        status: RequestStatus.pending, // keep as pending for update
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );

      await provider.updateProductRequest(updatedRequest, widget.requestId);

      if (provider.error == null) {
        _showSnackBar('Request updated successfully', Colors.green);
        if (mounted) Navigator.pop(context);
      } else {
        _showSnackBar(provider.error!, Colors.red);
      }
    } catch (e) {
      _showSnackBar('Error updating request: $e', Colors.red);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Update Product Request'),
        backgroundColor: AartisauColors.buttonColor,
          foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImageSection(),
              const SizedBox(height: 24),
              _buildFormFields(),
              const SizedBox(height: 32),
              _buildSubmitButton(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Product Images',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: widget.imagePaths.length,
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.only(right: 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    widget.imagePaths[index],
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFormFields() {
    return Column(
      children: [
        _buildTextField(
            controller: _titleController,
            label: 'Product Title',
            isRequired: true),
        const SizedBox(height: 16),
        _buildTextField(
            controller: _descriptionController,
            label: 'Description',
            maxLines: 3),
        const SizedBox(height: 16),
        _buildDropdown(
            value: _selectedCategory,
            label: 'Category',
            items: _categories,
            onChanged: (value) => setState(() => _selectedCategory = value!)),
        const SizedBox(height: 16),
        _buildTextField(
            controller: _dimensionsController,
            label: 'Dimensions',
            hintText: 'Length x Width x Height'),
        const SizedBox(height: 16),
        _buildTextField(controller: _colorController, label: 'Preferred Color'),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
                child: _buildTextField(
                    controller: _minBudgetController,
                    label: 'Min Budget (₹)',
                    keyboardType: TextInputType.number)),
            const SizedBox(width: 16),
            Expanded(
                child: _buildTextField(
                    controller: _maxBudgetController,
                    label: 'Max Budget (₹)',
                    keyboardType: TextInputType.number)),
          ],
        ),
        const SizedBox(height: 16),
        _buildDatePicker(),
        const SizedBox(height: 16),
        _buildTextField(
            controller: _notesController,
            label: 'Additional Notes',
            maxLines: 2),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    bool isRequired = false,
    int maxLines = 1,
    int? maxLength,
    TextInputType? keyboardType,
    String? hintText,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: isRequired ? '$label *' : label,
        hintText: hintText,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
      maxLines: maxLines,
      maxLength: maxLength,
      keyboardType: keyboardType,
      validator: isRequired
          ? (value) => (value == null || value.trim().isEmpty)
              ? 'This field is required'
              : null
          : null,
    );
  }

  Widget _buildDropdown({
    required String value,
    required String label,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    final String? currentValue = items.contains(value) ? value : null;
    return DropdownButtonFormField<String>(
      value: currentValue,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
      items: items
          .map((item) =>
              DropdownMenuItem(value: item, child: Text(item.toUpperCase())))
          .toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildDatePicker() {
    return InkWell(
      onTap: _selectDeadline,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Deadline *',
                    style:
                        TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                const SizedBox(height: 4),
                Text(
                  _selectedDeadline != null
                      ? '${_selectedDeadline!.day}/${_selectedDeadline!.month}/${_selectedDeadline!.year}'
                      : 'Select Deadline',
                  style: TextStyle(
                      fontSize: 16,
                      color: _selectedDeadline != null
                          ? Colors.black
                          : Colors.grey),
                ),
              ],
            ),
            const Icon(Icons.calendar_today, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _submitUpdate,
        style: ElevatedButton.styleFrom(
          backgroundColor: AartisauColors.buttonColor,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: _isSubmitting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2),
              )
            : const Text('Update Request',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
      ),
    );
  }
}
