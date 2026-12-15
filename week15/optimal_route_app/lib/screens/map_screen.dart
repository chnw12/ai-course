import 'package:flutter/material.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';
import '../logic/directions_service.dart'; // RouteResult 타입을 가져오기 위해 필요

class MapScreen extends StatefulWidget {
  final RouteResult routeResult; // MainScreen에서 넘겨받을 데이터

  const MapScreen({super.key, required this.routeResult});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  NaverMapController? _mapController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('최적 경로 확인'),
        actions: [
          // 상단에 거리와 시간 정보 표시
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Text(
                '${(widget.routeResult.distance / 1000).toStringAsFixed(1)}km | ${(widget.routeResult.duration / 60).toStringAsFixed(0)}분',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: NaverMap(
        onMapReady: (controller) async {
          _mapController = controller;
          await _drawRoute();
        },
      ),
    );
  }

  /// 경로와 마커를 지도에 그리는 핵심 함수
  Future<void> _drawRoute() async {
    if (_mapController == null) return;

    // 1. Polyline (경로 선) 그리기
    final polyline = Polyline(
      coords: widget.routeResult.path,
      color: Colors.blue,
      width: 6,
    );
    await _mapController!.addOverlay(polyline);

    // 2. 마커 그리기 (시작점과 끝점)
    if (widget.routeResult.path.isNotEmpty) {
      final startLatLng = widget.routeResult.path.first;
      final endLatLng = widget.routeResult.path.last;

      // 출발지 마커 (초록색)
      await _mapController!.addOverlay(Marker(
        id: 'start',
        position: startLatLng,
        icon: const MarkerIcon(color: Colors.green, size: 32),
      ));

      // 도착지 마커 (빨간색)
      await _mapController!.addOverlay(Marker(
        id: 'end',
        position: endLatLng,
        icon: const MarkerIcon(color: Colors.red, size: 32),
      ));

      // 3. 경로가 화면에 꽉 차게 카메라 조정
      await _mapController!.updateCamera(
        CameraUpdate.fitBounds(
          LatLngBounds(
            sw: LatLng(
              widget.routeResult.path.map((e) => e.latitude).reduce((a, b) => a < b ? a : b),
              longitude: widget.routeResult.path.map((e) => e.longitude).reduce((a, b) => a < b ? a : b),
            ),
            ne: LatLng(
              widget.routeResult.path.map((e) => e.latitude).reduce((a, b) => a > b ? a : b),
              longitude: widget.routeResult.path.map((e) => e.longitude).reduce((a, b) => a > b ? a : b),
            ),
          ),
        ),
      );
    }
  }
}
