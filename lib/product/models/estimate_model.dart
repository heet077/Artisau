class AdditionalCost {
  final String description;
  final double? amount;

  AdditionalCost({
    required this.description,
    this.amount,
  });

  factory AdditionalCost.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return AdditionalCost(description: '', amount: null);
    }
    return AdditionalCost(
      description: json['description'] ?? '',
      amount: json['amount'] is double
          ? json['amount']
          : json['amount'] is int
              ? json['amount'].toDouble()
              : double.tryParse('${json['amount']}'),
    );
  }
}

class EstimateModel {
  final String? id;
  final double? materialCost;
  final double? laborCost;
  final List<AdditionalCost> additionalCosts;
  final double? subtotal;
  final double? taxRate;
  final double? taxAmount;
  final double? totalAmount;
  final String? currency;
  final DateTime? estimatedDelivery;
  final DateTime? validUntil;
  final String status;
  final String terms;
  final String notes;
  final List<String> attachments;
  final List<dynamic> revisions;

  EstimateModel({
    this.id,
    this.materialCost,
    this.laborCost,
    required this.additionalCosts,
    this.subtotal,
    this.taxRate,
    this.taxAmount,
    this.totalAmount,
    this.currency,
    this.estimatedDelivery,
    this.validUntil,
    required this.status,
    required this.terms,
    required this.notes,
    required this.attachments,
    required this.revisions,
  });

  factory EstimateModel.fromJson(Map<String, dynamic> json) {
    return EstimateModel(
      id: json['_id'] ?? json['id'],
      materialCost: json['materialCost'] is double
          ? json['materialCost']
          : json['materialCost'] is int
              ? json['materialCost'].toDouble()
              : double.tryParse('${json['materialCost']}'),
      laborCost: json['laborCost'] is double
          ? json['laborCost']
          : json['laborCost'] is int
              ? json['laborCost'].toDouble()
              : double.tryParse('${json['laborCost']}'),
      additionalCosts: (json['additionalCosts'] as List? ?? [])
          .where((e) => e != null) // remove null entries
          .map((e) => AdditionalCost.fromJson(e as Map<String, dynamic>))
          .toList(),
      subtotal: json['subtotal'] is double
          ? json['subtotal']
          : json['subtotal'] is int
              ? json['subtotal'].toDouble()
              : double.tryParse('${json['subtotal']}'),
      taxRate: json['taxRate'] is double
          ? json['taxRate']
          : json['taxRate'] is int
              ? json['taxRate'].toDouble()
              : double.tryParse('${json['taxRate']}'),
      taxAmount: json['taxAmount'] is double
          ? json['taxAmount']
          : json['taxAmount'] is int
              ? json['taxAmount'].toDouble()
              : double.tryParse('${json['taxAmount']}'),
      totalAmount: json['totalAmount'] is double
          ? json['totalAmount']
          : json['totalAmount'] is int
              ? json['totalAmount'].toDouble()
              : double.tryParse('${json['totalAmount']}'),
      currency: json['currency'],
      estimatedDelivery: json['estimatedDelivery'] != null
          ? DateTime.tryParse(json['estimatedDelivery'])
          : null,
      validUntil: json['validUntil'] != null
          ? DateTime.tryParse(json['validUntil'])
          : null,
      status: json['status'] ?? '',
      terms: json['terms'] ?? '',
      notes: json['notes'] ?? '',
      attachments: List<String>.from(json['attachments'] ?? []),
      revisions: json['revisions'] ?? [],
    );
  }
}
