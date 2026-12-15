import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

/// API 응답 결과를 담는 데이터 모델
class RouteResult {
  final List<LatLng> path;      // 지도에 그려질 경로 좌표 리스트
  final int duration;           // 총 소요 시간 (초)
  final int distance;           // 총 이동 거리 (미터)

  RouteResult({
    required this.path,
    required this.duration,
    required this.distance,
  });
}

/// Naver Directions API와의 통신을 담당하는 서비스 클래스
class DirectionsService {
  final String clientId;

  DirectionsService({required this.clientId});

  /// 주어진 좌표 리스트를 바탕으로 최적 경로를 가져옵니다.
  /// [points]: 출발지와 배송지들이 순서대로 담긴 좌표 리스트
  Future<RouteResult?> getDirections(List<LatLng> points) async {
    if (points.length < 2) return null;

    try {
      // 1. API 요청을 위한 URL 생성 (Origin과 Destination 구성)
      // 실제 운영 시에는 모든 지점을 순차적으로 연결하는 다중 목적지 API를 호출하거나,
      // 구간별로 호출하여 합치는 로직이 필요합니다. 
      // 여기서는 Milestone 3의 목적에 맞게 '경로 구간'을 가져오는 기본 구조를 구현합니다.
      
      final origin = points.first;
      final destination = points.last;

      final url = Uri.parse(
        'https://naveropenapi.apigw.ntruss.com/map-direction/v1/driving?'
        'start=${origin.latitude},${origin.longitude}&'
        'goal=${destination.latitude},${destination.longitude}'
      );

      // 2. HTTP GET 요청 발송
      final response = await http.get(url, headers: {
        'X-NCP-APIGW-API-KEY-ID': clientId,
      });

      if (response.statusCode == 200) {
        return parseResponse(response.body);
      } else {
        print('API Error: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Exception during Directions API call: $e');
      return null;
    }
  }

  /// JSON 응답을 RouteResult 객체로 변환합니다.
  RouteResult parseResponse(String responseBody) {
    final Map<String, dynamic> data = jsonDecode(responseBody);
    
    // Naver API의 응답 구조에 따라 추출 (실제 API 명세 기준)
    // routes[0].path는 polyline 문자열 또는 좌표 배열일 수 있음
    final route = data['routes'][0];
    final pathRaw = route['path']; // List<List<double>> 형태 예상
    
    List<LatLng> decodedPath = [];
    for (var coord in pathRaw) {
      decodedPath.add(LatLng(coord[0].toDouble(), coord[1].toDouble()));
    }

    return RouteResult(
      path: decodedPath,
      duration: route['summary']['duration'] ?? 0,
      distance: route['summary']['distance'] ?? 0,
    );
  }
}
