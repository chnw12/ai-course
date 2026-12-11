import 'package:flutter/material.dart';
import '../models/delivery_model.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';

class MapScreen extends StatefulWidget {
  final String startLocation;
  final List<Address> destinations;

  const MapScreen({
    super.key,
    required this.startLocation,
    required this.destinations,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  @override
  Widget build(BuildContext context) {
    return NaverMap(
      options: NaverMapViewOptions( // <--- NaverMapOptions에서 수정됨
        initialCameraPosition: const NCameraPosition(
          target: NLatLng(37.5665, 126.9780),
          zoom: 14,
        ),
      ),
      onMapReady: (controller) {
        // 지도 준비 완료 시 로직
      },
    );
  }
}
