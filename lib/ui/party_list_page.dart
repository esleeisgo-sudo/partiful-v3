import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/party.dart';
import '../vm/party_vm.dart';
import 'party_detail_page.dart';

class PartyListPage extends StatelessWidget {
  const PartyListPage({super.key});

  Color _parseColor(String hex) {
    final clean = hex.replaceFirst('#', '');
    return Color(int.parse('FF$clean', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PartyViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Partiful v2'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<PartyViewModel>().loadAll(),
          ),
        ],
      ),
      body: _buildBody(context, vm),
    );
  }

  Widget _buildBody(BuildContext context, PartyViewModel vm) {
    // 1. 로딩 상태
    if (vm.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    // 2. 오류 상태
    if (vm.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(vm.errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.read<PartyViewModel>().loadAll(),
                child: const Text('다시 시도'),
              ),
            ],
          ),
        ),
      );
    }
    // 3. 빈 상태
    if (vm.parties.isEmpty) {
      return const Center(
        child: Text('예정된 파티가 없습니다.\n하단 [파티 개설] 탭에서 첫 파티를 만들어보세요!',
            textAlign: TextAlign.center),
      );
    }
    // 4. 데이터 상태
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: vm.parties.length,
      itemBuilder: (context, index) {
        final Party p = vm.parties[index];
        final color = _parseColor(p.themeColor);
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Hero(
              tag: 'party-hero-${p.id}',
              child: CircleAvatar(
                radius: 26,
                backgroundColor: color.withValues(alpha: 0.2),
                child: Text(p.themeEmoji, style: const TextStyle(fontSize: 24)),
              ),
            ),
            title: Text(p.title,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('${p.date} · ${p.location}'),
                const SizedBox(height: 4),
                Text('참석 ${p.goingCount}/${p.maxMembers}명 · 1인 약 ${p.perPersonCost}원'),
              ],
            ),
            trailing: Chip(label: Text(p.userRsvp)),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PartyDetailPage(partyId: p.id),
                ),
              );
            },
          ),
        );
      },
    );
  }
}