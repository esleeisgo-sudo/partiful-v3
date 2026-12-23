import 'package:flutter_test/flutter_test.dart';
import 'package:final_starter/model/party.dart';

void main() {
  test('1/N 정산 금액이 참석 인원(goingCount) 기준으로 정확히 계산된다', () {
    const party = Party(
      id: '1',
      title: '연말 홈파티',
      host: '이은상',
      date: '2026-12-26 19:00',
      location: '송도',
      description: '테스트',
      themeColor: '#6366F1',
      themeEmoji: '🎄',
      dressCode: '레드',
      totalBudget: 120000,
      maxMembers: 8,
      goingCount: 4,
      userRsvp: 'Going',
    );

    expect(party.perPersonCost, 30000);
  });

  test('참석 인원이 0명일 때 0으로 나누기 오류 없이 총 예산을 반환한다', () {
    const party = Party(
      id: '2',
      title: '번개 모임',
      host: '이은상',
      date: '2026-12-28 19:00',
      location: '신촌',
      description: '테스트',
      themeColor: '#F59E0B',
      themeEmoji: '🎲',
      dressCode: '자유',
      totalBudget: 60000,
      maxMembers: 6,
      goingCount: 0,
      userRsvp: "Can't Go",
    );

    expect(party.perPersonCost, 60000);
  });
}