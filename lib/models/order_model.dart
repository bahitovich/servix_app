class OrderModel {
  final String id;
  final String service;
  final String description;
  final String price;
  final String address;
  final String status;
  final double lat;
  final double lng;

  OrderModel({
    required this.id,
    required this.service,
    required this.description,
    required this.price,
    required this.address,
    required this.status,
    required this.lat,
    required this.lng,
  });

  factory OrderModel.fromMap(String id, Map<String, dynamic> map) {
    return OrderModel(
      id: id,
      service: map['service']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      price: map['price']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      status: map['status']?.toString() ?? 'open',
      lat: double.tryParse(map['lat'].toString()) ?? 50.4111,
      lng: double.tryParse(map['lng'].toString()) ?? 80.2275,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'service': service,
      'description': description,
      'price': price,
      'address': address,
      'status': status,
      'lat': lat,
      'lng': lng,
    };
  }

  OrderModel copyWith({
    String? id,
    String? service,
    String? description,
    String? price,
    String? address,
    String? status,
    double? lat,
    double? lng,
  }) {
    return OrderModel(
      id: id ?? this.id,
      service: service ?? this.service,
      description: description ?? this.description,
      price: price ?? this.price,
      address: address ?? this.address,
      status: status ?? this.status,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
    );
  }
}