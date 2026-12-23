import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../model/party.dart';
import '../model/prep_item.dart';

class PartyRepository {
  // 웹(Chrome)은 localhost, 안드로이드 에뮬레이터는 10.0.2.2 사용
  final String baseUrl =
      kIsWeb ? 'http://localhost:3000' : 'http://10.0.2.2:3000';

  Future<List<Party>> fetchParties() async {
    final res = await http.get(Uri.parse('$baseUrl/parties'));
    if (res.statusCode != 200) {
      throw Exception('파티 목록을 불러오지 못했습니다 (${res.statusCode})');
    }
    final List<dynamic> list = jsonDecode(utf8.decode(res.bodyBytes));
    return list.map((e) => Party.fromJson(e)).toList();
  }

  Future<List<PrepItem>> fetchItems() async {
    final res = await http.get(Uri.parse('$baseUrl/items'));
    if (res.statusCode != 200) {
      throw Exception('준비물 목록을 불러오지 못했습니다 (${res.statusCode})');
    }
    final List<dynamic> list = jsonDecode(utf8.decode(res.bodyBytes));
    return list.map((e) => PrepItem.fromJson(e)).toList();
  }

  Future<Party> createParty(Party party) async {
    final res = await http.post(
      Uri.parse('$baseUrl/parties'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(party.toJson()),
    );
    if (res.statusCode != 201 && res.statusCode != 200) {
      throw Exception('파티 개설에 실패했습니다 (${res.statusCode})');
    }
    return Party.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
  }

  Future<Party> updateRsvp(String partyId, String newRsvp, int newCount) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/parties/$partyId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userRsvp': newRsvp,
        'goingCount': newCount,
      }),
    );
    if (res.statusCode != 200) {
      throw Exception('RSVP 변경에 실패했습니다 (${res.statusCode})');
    }
    return Party.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
  }

  Future<PrepItem> addItem(PrepItem item) async {
    final res = await http.post(
      Uri.parse('$baseUrl/items'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(item.toJson()),
    );
    if (res.statusCode != 201 && res.statusCode != 200) {
      throw Exception('준비물 추가에 실패했습니다 (${res.statusCode})');
    }
    return PrepItem.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
  }

  Future<PrepItem> toggleItem(
      String itemId, bool isChecked, String assignee) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/items/$itemId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'isChecked': isChecked,
        'assignee': assignee,
      }),
    );
    if (res.statusCode != 200) {
      throw Exception('준비물 상태 변경에 실패했습니다 (${res.statusCode})');
    }
    return PrepItem.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
  }

  /// 가이드 v2.2 허용 방식: 사전 생성 AI 답변 + 5초 로딩 시뮬레이션
  Future> generateAiTheme(String keyword) async {
    await Future.delayed(const Duration(seconds: 5));
    final lower = keyword.toLowerCase();
    if (lower.contains('크리스마스') || lower.contains('연말')) {
      return {
        'themeColor': '#DC2626',
        'themeEmoji': '🎄',
        'dressCode': '레드 & 그린 포인트',
        'description': '따뜻한 조명 아래 한 해를 마무리하는 감성 연말 홈파티에 초대합니다!',
      };
    } else if (lower.contains('보드게임') || lower.contains('치맥')) {
      return {
        'themeColor': '#F59E0B',
        'themeEmoji': '🎲',
        'dressCode': '가장 편한 트레이닝복',
        'description': '시험 끝! 치킨과 보드게임으로 밤새 달려보는 종강 번개입니다.',
      };
    } else {
      return {
        'themeColor': '#6366F1',
        'themeEmoji': '✨',
        'dressCode': '네온 또는 파스텔 톤',
        'description': '음악과 맛있는 음식이 함께하는 우리만의 프라이빗 파티에 놀러 오세요!',
      };
    }
  }
}