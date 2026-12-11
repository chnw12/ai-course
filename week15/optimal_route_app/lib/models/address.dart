class Address {
  final int? id;
  final String dayOfWeek;
  final String placeName;
  final String fullAddress;
  final String coordinates;
  final String createdAt;

  Address({
    this.id,
    required this.dayOfWeek,
    required this.placeName,
    required this.fullAddress,
    required this.coordinates,
    required this.createdAt,
  });

  // Map from Database to Model
  factory Address.fromMap(Map<String, dynamic> map) {
    return Address(
      id: map['id'],
      dayOfWeek: map['dayOfWeek'],
      placeName: map['placeName'],
      fullAddress: map['fullAddress'],
      coordinates: map['coordinates'],
      createdAt: map['createdAt'],
    );
  }

  // Map from Model to Database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dayOfWeek': dayOfWeek,
      'placeName': placeName,
      'fullAddress': fullAddress,
      'coordinates': coordinates,
      'createdAt': createdAt,
    };
  }
}
