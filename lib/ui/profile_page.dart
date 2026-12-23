import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../vm/party_vm.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PartyViewModel>();
    final goingParties =
        vm.parties.where((p) => p.userRsvp == 'Going').toList();

    return Scaffold(
      appBar: AppBar(title: const Text('내 정보')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const ListTile(
            leading: CircleAvatar(radius: 28, child: Icon(Icons.person)),
            title: Text('이은상',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            subtitle: Text('Partiful v2 · 대학생 호스트'),
          ),
          const Divider(height: 32),
          Text('참석 확정(Going) 파티 (${goingParties.length}개)',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (goingParties.isEmpty)
            const Text('아직 참석 확정한 파티가 없습니다.')
          else
            ...goingParties.map(
              (p) => ListTile(
                leading: Text(p.themeEmoji, style: const TextStyle(fontSize: 24)),
                title: Text(p.title),
                subtitle: Text('${p.date} · 1인 ${p.perPersonCost}원'),
              ),
            ),
        ],
      ),
    );
  }
}