class Address {
  final String name;
  final String address;
  final double latitude;
  final double longitude;

  Address({
    required this.name, 
    required this.address,
    required this.latitude,
    required this.longitude,
  });
}

class DeliveryManager {
  String startLocation = '';
  List<Address> destinations = [];

  void setStartLocation(String location) {
    startLocation = location;
  }

  void addDestination(String name, String address, double lat, double lng) {
    if (name.trim().isNotEmpty && address.trim().isNotEmpty) {
      destinations.add(Address(name: name, address: address, latitude: lat, longitude: lng));
    }
  }

  void updateDestination(int index, String newName, String newAddress, double lat, double lng) {
    if (index >= 0 && index < destinations.length) {
      destinations[index] = Address(name: newName, address: newAddress, latitude: lat, longitude: lng);
    }
  }

  void removeDestination(int index) {
    if (index >= 0 && index < destinations.length) {
      destinations.removeAt(index);
    }
  }

  void clearAll() {
    destinations.clear();
    startLocation = '';
  }
}
