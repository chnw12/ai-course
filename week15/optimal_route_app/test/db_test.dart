import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:optimal_route_app/database_helper.dart';

void main() async {
  // 1. 테스트 환경을 위한 FFI 초기화 (테스트 코드에서 직접 수행하여 timing 이슈 방지)
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  print('--- 데이터베이스 테스트 시작 ---');

  final dbHelper = DatabaseHelper.instance;

  // 2. 샘플 데이터 준비
  final mondayAddress = {
    'day_of_week': '월요일',
    'address_name': '우리집',
    'full_address': '서울특별시 강남구 테헤란로 123',
    'latitude': 37.123456,
    'longitude': 127.123456,
    'created_at': DateTime.now().toIso8601String(),
  };

  final tuesdayAddress = {
    'day_of_week': '화요일',
    'address_name': '회사',
    'full_address': '서울특별시 서초구 서초대로 456',
    'latitude': 37.654321,
    'longitude': 127.654321,
    'created_at': DateTime.now().toIso8601String(),
  };

  // 3. 데이터 삽입 테스트
  print('데이터 삽입 중...');
  await dbHelper.insertAddress(mondayAddress);
  await dbHelper.insertAddress(tuesdayAddress);
  print('삽입 완료!');

  // 4. 월요일 데이터 조회 테스트
  print('\n[월요일 주소 조회 결과]');
  final mondayList = await dbHelper.getAddressesByDay('월요일');
  for (var row in mondayList) {
    print('ID: ${row['id']}, 이름: ${row['address_name']}, 주소: ${row['full_address']}');
  }

  if (mondayList.isNotEmpty && mondayList[0]['address_name'] == '우리집') {
    print('✅ 월요일 데이터 조회 성공!');
  } else {
    print('❌ 월요일 데이터 조회 실패!');
  }

  // 5. 전체 데이터 조회 테스트
  print('\n[전체 주소 조회 결과]');
  final allAddresses = await dbHelper.queryAllAddresses();
  print('총 개수: ${allAddresses.length}');
  for (var row in allAddresses) {
    print('- ${row['day_of_week']}: ${row['address_name']}');
  }

  print('\n--- 테스트 종료 ---');
}
