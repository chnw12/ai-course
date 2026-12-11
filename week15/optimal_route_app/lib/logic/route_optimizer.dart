import 'package:latlong2/latlong.dart';
import 'dart:math' as math;

/// [Milestone 2] 경로 최적화 로직을 담당하는 클래스
/// Gemma 4를 활용하여 구현됨 (Nearest Neighbor 알고리즘 적용)
class RouteOptimizer {
  /// 출발지와 배송지 리스트를 받아 최적의 방문 순서를 반환합니다.
  /// [startLocation]: 출발지 좌표
  /// [deliveryPoints]: 배송지 좌표 리스트
  /// Returns: 최적화된 방문 순서 리스트 (출발지 제외, 배송지들만 정렬됨)
  Future<List<LatLng>> optimizeRoute({
    required LatLng startLocation,
    required List<LatLng> deliveryPoints,
  }) async {
    if (deliveryPoints.isEmpty) return [];

    // 1. 중복된 배송지 제거 (Set을 활용하여 동일 좌표 필터링)
    final uniquePoints = _removeDuplicatePoints(deliveryPoints);
    
    // 2. 남은 배송지 리스트 초기화
    List<LatLng> unvisited = List.from(uniquePoints);
    List<LatLng> optimizedRoute = [];
    LatLng currentLocation = startLocation;

    // 3. Nearest Neighbor 알고리즘 수행
    while (unvisited.isNotEmpty) {
      int closestIndex = 0;
      double minDistance = double.infinity;

      for (int i = 0; i < unvisited.length; i++) {
        double dist = _calculateHaversineDistance(currentLocation, unvisited[i]);
        if (dist < minDistance) {
          minDistance = dist;
          closestIndex = i;
        }
      }

      // 가장 가까운 지점을 결과에 추가하고 현재 위치 업데이트
      LatLng nextPoint = unvisited.removeAt(closestIndex);
      optimizedRoute.add(nextPoint);
      currentLocation = nextPoint;
    }

    return optimizedRoute;
  }

  /// Haversine 공식을 사용하여 두 지점 사이의 실제 거리(km)를 계산합니다.
  double _calculateHaversineDistance(LatLng point1, LatLng point2) {
    const double earthRadius = 6371.0; // 지구 반지름 (km)

    double dLat = _toRadians(point2.latitude - point1.latitude);
    double dLon = _toRadians(point2.longitude - point1.longitude);

    double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(point1.latitude)) *
            math.cos(_toRadians(point2.latitude)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);

    double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  double _toRadians(double degree) => degree * (math.pi / 180);

  /// 좌표 리스트에서 중복된 위치를 제거합니다.
  List<LatLng> _removeDuplicatePoints(List<LatLng> points) {
    final seen = <String>{};
    final unique = <LatLng>[];

    for (var p in points) {
      // 소수점 6자리까지 문자열로 만들어 비교 (정밀도 유지하면서 중복 체크)
      final key = "${p.latitude.toStringAsFixed(6)},${p.longitude.toStringAsFixed(6)}";
      if (!seen.contains(key)) {
        seen.add(key);
        unique.add(p);
      }
    }
    return unique;
  }
}
