import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/delivery_model.dart';
import '../logic/delivery_manager.dart';
import '../logic/route_optimizer.dart';
import '../logic/directions_service.dart';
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

  // Milestone 3: 최적화 및 API 결과를 담을 변수
  List<LatLng>? _optimizedPath;
  RouteResult? _routeResult;
  bool _isCalculating = false;

  @override
  void dispose() {
    _startLocationController.dispose();
    super.dispose();
  }

  /// 핵심 로직: 최적 경로 계산 -> API 호출 -> 지도 이동
  Future<void> _handleOptimizeAndNavigate() async {
    if (_deliveryManager.destinations.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('먼저 배송지를 등록해주세요.')),
      );
      return;
    }

    setState(() {
      _isCalculating = true;
    });

    try {
      // 1. 출발지 좌표 구하기 (테스트를 위해 고정 좌표 사용)
      // 실제 운영 시에는 Geocoding을 통해 입력된 주소를 좌표로 변환해야 합니다.
      final LatLng startLatLng = const LatLng(37.5665, 126.9780); 

      // 2. RouteOptimizer로 최적 순서 계산
      final optimizer = RouteOptimizer();
      final destinationLatLngs = _deliveryManager.destinations
          .map((d) => LatLng(d.latitude, d.longitude))
          .toList();

      final optimizedOrder = await optimizer.optimizeRoute(
        startLocation: startLatLng,
        deliveryPoints: destinationLatLngs,
      );

      // 3. DirectionsService로 실제 도로 경로 가져오기
      // 실제 사용 시에는 본인의 Naver Client ID를 입력해야 합니다.
      final directionsService = DirectionsService(clientId: 'YOUR_NAVER_CLIENT_ID');
      final fullPath = [startLatLng, ...optimizedOrder];
      final result = await directionsService.getDirections(fullPath);

      if (result != null) {
        setState(() {
          _optimizedPath = result.path;
          _routeResult = result;
          _isMapMode = true;
        });

        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MapScreen(
              routeResult: result,
            ),
          ),
        ).then((_) {
          // 지도에서 돌아오면 상태 초기화
          setState(() {
            _optimizedPath = null;
            _routeResult = null;
            _isMapMode = false;
          });
        });
      } else {
        throw Exception('경로를 가져오지 못했습니다. API 키나 네트워크를 확인하세요.');
      }
    } catch (e) {
      print('Error optimizing route: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('오류 발생: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCalculating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _days.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isMapMode ? '경로 확인' : '최적 경로 안내'),
          centerTitle: true,
          actions: [
            if (!_isMapMode)
              IconButton(
                icon: const Icon(Icons.map),
                onPressed: _handleOptimizeAndNavigate,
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
            ? Container() // MapScreen으로 이동하므로 여기는 비워둠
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
              labelText: '출발지 입력 (예: 서울역)',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.location_on),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        if (_isCalculating)
          const LinearProgressIndicator(),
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
