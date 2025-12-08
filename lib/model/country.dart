part of 'model.dart';
class Country {
  String? id;
  String? name;

  Country({this.id, this.name});

  Country.fromJson(Map<String, dynamic> json) {
    // API RajaOngkir biasanya mengembalikan ID sebagai String
    id = json['country_id'] ?? json['id']; 
    name = json['country_name'] ?? json['name'];
  }
}