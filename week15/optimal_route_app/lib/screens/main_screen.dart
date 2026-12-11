import 'package:flutter/material.dart';
import '../models/delivery_model.dart';
import '../widgets/address_input_sheet.dart';
import 'map_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final DeliveryManager _deliveryManager = DeliveryManager();
  final TextEditingController _startLocationController = TextEditingController();
  bool _isMapMode = false;
  int _selectedDayIndex = 0;
  final List<String> _days = ['월', '화', '수', '목', '금', '토', '일'];

  @override
  void dispose() {
    _startLocationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _days.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isMapMode ? '지도 보기' : '최적 경로 안내'),
          centerTitle: true,
          actions: [
            IconButton(
              icon: Icon(_isMapMode ? Icons.list : Icons.map),
              onPressed: () {
                setState(() {
                  _isMapMode = !_isMapMode;
                });
              },
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            onTap: (index) {
              setState(() {
                _selectedDayIndex = index;
              });
            },
            tabs: _days.map((day) => Tab(text: '$day요일')).toList(),
          ),
        ),
        body: _isMapMode
            ? MapScreen(
                startLocation: _startLocationController.text,
                destinations: _deliveryManager.destinations,
              )
            : _buildListMode(),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showAddressInputSheet(context),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildListMode() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _startLocationController,
            decoration: const InputDecoration(
              labelText: '출발지 입력',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.location_on),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Expanded(
          child: _deliveryManager.destinations.isEmpty
              ? const Center(child: Text('등록된 배송지가 없습니다.\n추가 버튼을 눌러주세요.'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _deliveryManager.destinations.length,
                  itemBuilder: (context, index) {
                    final dest = _deliveryManager.destinations[index];
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        leading: CircleAvatar(child: Text('${index + 1}')),
                        title: Text(dest.name),
                        subtitle: Text(dest.address),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showEditSheet(context, index),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                setState(() {
                                  _deliveryManager.removeDestination(index);
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showAddressInputSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => AddressInputSheet(
        onAddressAdded: () {
          setState(() {});
        },
      ),
    );
  }

  void _showEditSheet(BuildContext context, int index) {
    final dest = _deliveryManager.destinations[index];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => AddressInputSheet(
        initialName: dest.name,
        initialAddress: dest.address,
        onAddressAdded: () {
          setState(() {});
        },
      ),
    );
  }
}
