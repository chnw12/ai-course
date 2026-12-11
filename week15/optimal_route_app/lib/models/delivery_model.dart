class Address {
  final String name;
  final String address;

  Address({required this.name, required this.address});
}

class DeliveryManager {
  String startLocation = '';
  List<Address> destinations = [];

  void setStartLocation(String location) {
    startLocation = location;
  }

  void addDestination(String name, String address) {
    if (name.trim().isNotEmpty && address.trim().isNotEmpty) {
      destinations.add(Address(name: name, address: address));
    }
  }

  void updateDestination(int index, String newName, String newAddress) {
    if (index >= 0 && index < destinations.length) {
      destinations[index] = Address(name: newName, address: newAddress);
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
