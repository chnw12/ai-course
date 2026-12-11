import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:optimal_route_app/logic/route_optimizer.dart';

void main() {
  late RouteOptimizer optimizer;

  setUp(() {
    optimizer = RouteOptimizer();
  });

  group('RouteOptimizer Tests', () {
    test('Should return empty list when delivery points are empty', () async {
      final start = LatLng(37.5665, 126.9780);
      final result = await optimizer.optimizeRoute(
        startLocation: start,
        deliveryPoints: [],
      );
      expect(result, isEmpty);
    });

    test('Should remove duplicate delivery points', () async {
      final start = LatLng(37.5665, 126.9780);
      final p1 = LatLng(37.5666, 126.9781);
      final p2 = LatLng(37.5666, 126.9781); // Duplicate of p1
      final p3 = LatLng(37.5670, 126.9790);

      final result = await optimizer.optimizeRoute(
        startLocation: start,
        deliveryPoints: [p1, p2, p3],
      );

      expect(result.length, 2);
      expect(result, contains(p1));
      expect(result, contains(p3));
    });

    test('Should follow nearest neighbor logic (Greedy)', () async {
      // Start: Seoul Station (37.5546, 126.9706)
      final start = LatLng(37.5546, 126.9706);
      
      // Points:
      // A: 37.5550, 126.9710 (Very close to start)
      // B: 37.5700, 126.9800 (Far)
      // C: 37.5560, 126.9720 (Close to A)
      final a = LatLng(37.5550, 126.9710);
      final b = LatLng(37.5700, 126.9800);
      final c = LatLng(37.5560, 126.9720);

      final result = await optimizer.optimizeRoute(
        startLocation: start,
        deliveryPoints: [b, a, c], // Random order
      );

      // Expected order: Start -> A -> C -> B
      expect(result[0], equals(a));
      expect(result[1], equals(c));
      expect(result[2], equals(b));
    });
  });
}
