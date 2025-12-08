part of 'model.dart';

class InternationalCost {
  String? name;
  String? code;
  String? service;
  String? description;
  String? currency;
  int? cost;
  String? etd;
  String? currencyUpdatedAt;
  double? currencyValue;

  InternationalCost({
    this.name,
    this.code,
    this.service,
    this.description,
    this.currency,
    this.cost,
    this.etd,
    this.currencyUpdatedAt,
    this.currencyValue,
  });

  factory InternationalCost.fromJson(Map<String, dynamic> json) {
    return InternationalCost(
      name: json['name'],
      code: json['code'],
      service: json['service'],
      description: json['description'],
      currency: json['currency'],
  
      cost: (json['cost'] as num?)?.toInt(),
      etd: json['etd'],
      currencyUpdatedAt: json['currency_updated_at'],
      currencyValue: (json['currency_value'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'code': code,
      'service': service,
      'description': description,
      'currency': currency,
      'cost': cost,
      'etd': etd,
      'currency_updated_at': currencyUpdatedAt,
      'currency_value': currencyValue,
    };
  }
}