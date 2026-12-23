import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../vm/party_vm.dart';

class PartyDetailPage extends StatelessWidget {
  final String partyId;
  const PartyDetailPage({super.key, required this.partyId});

  Color _parseColor(String hex) {
    final clean = hex.replaceFirst('#', '');
    return Color(int.parse('FF$clean', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PartyViewModel>();
    final party = vm.partyById(partyId);
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    if (party == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('파티 상세')),
        body: const Center(child: Text('파티 정보를 찾을 수 없습니다.')),
      );
    }

    final color = _parseColor(party.themeColor);

    return Scaffold(
      appBar: AppBar(title: Text(party.title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Hero(
                  tag: 'party-hero-${party.id}',
                  child: Text(party.themeEmoji,
                      style: const TextStyle(fontSize: 56)),
                ),
                const SizedBox(height: 12),
                Text(party.title,
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text('호스트: ${party.host} · 드레스코드: ${party.dressCode}'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(party.description, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: Text(party.date),
            subtitle: Text(party.location),
          ),
          ListTile(
            leading: const Icon(Icons.payments_outlined),
            title: Text('총 예산 ${party.totalBudget}원'),
            subtitle: Text(
                '현재 참석 ${party.goingCount}명 기준 · 1인당 ${party.perPersonCost}원'),
          ),
          const Divider(height: 32),
          const Text('내 참석 여부 (RSVP)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 250),
            child: Container(
              key: ValueKey(party.userRsvp),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('현재 상태: ${party.userRsvp} (참석 ${party.goingCount}명)'),
            ),
          ),
          const SizedBox(height: 12),
          // 다크패턴 방지: 참석/보류/불참 버튼 모두 같은 크기·무게로 배치
          Row(
            children: ['Going', 'Maybe', "Can't Go"].map((status) {
              final selected = party.userRsvp == status;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: selected
                      ? FilledButton(
                          onPressed: () =>
                              context.read<PartyViewModel>().changeRsvp(party.id, status),
                          child: Text(status),
                        )
                      : OutlinedButton(
                          onPressed: () =>
                              context.read<PartyViewModel>().changeRsvp(party.id, status),
                          child: Text(status),
                        ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}