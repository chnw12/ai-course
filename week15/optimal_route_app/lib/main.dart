import 'package:flutter/material.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart'; // 패키지 임포트
import 'screens/main_screen.dart';

void main() async {
  // 1. Flutter 엔진 바인딩 초기화 (가장 먼저 실행되어야 함)
  WidgetsFlutterBinding.ensureInitialized();

  // 2. 네이버 지도 SDK 초기화
  // 주의: 만약 위 코드에서 에러가 나면 패키지 버전에 따라 
  // NaverMapSdk.instance.initialize 또는 FlutterNaverMap().init 등을 사용해야 합니다.
  try {
    await NaverMapSdk.instance.initialize(
      clientId: '8pl0kyfz49', // 사용자님의 Client ID
    );
  } catch (e) {
    print('Naver Map SDK Initialization Error: $e');
  }

  // 3. 앱 실행
  runApp(const OptimalRouteApp());
}

class OptimalRouteApp extends StatelessWidget {
  const OptimalRouteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '최적 경로 안내',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.light,
      ),
      home: const MainScreen(),
    );
  }
}
