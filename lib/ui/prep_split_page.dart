import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../vm/party_vm.dart';

class PrepSplitPage extends StatefulWidget {
  const PrepSplitPage({super.key});

  @override
  State<PrepSplitPage> createState() => _PrepSplitPageState();
}

class _PrepSplitPageState extends State<PrepSplitPage> {
  final _itemCtrl = TextEditingController();
  String? _selectedPartyId;

  @override
  void dispose() {
    _itemCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PartyViewModel>();
    if (vm.parties.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('준비물 분담 & 1/N 정산')),
        body: const Center(child: Text('먼저 파티를 불러오거나 개설해 주세요.')),
      );
    }

    final currentParty = vm.partyById(_selectedPartyId ?? vm.parties.first.id) ??
        vm.parties.first;
    final items = vm.itemsForParty(currentParty.id);

    return Scaffold(
      appBar: AppBar(title: const Text('준비물 분담 & 1/N 정산')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            initialValue: currentParty.id,
            decoration: const InputDecoration(
              labelText: '파티 선택',
              border: OutlineInputBorder(),
            ),
            items: vm.parties
                .map((p) => DropdownMenuItem(value: p.id, child: Text(p.title)))
                .toList(),
            onChanged: (v) => setState(() => _selectedPartyId = v),
          ),
          const SizedBox(height: 16),
          // 1/N 정산 카드 (투명한 총액 표시)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('1/N 자동 정산',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('총 예산: ${currentParty.totalBudget}원'),
                  Text('참석 확정(Going): ${currentParty.goingCount}명'),
                  const Divider(),
                  Text(
                    '1인당 정산 금액: ${currentParty.perPersonCost}원',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _itemCtrl,
                  decoration: const InputDecoration(
                    labelText: '새 준비물 추가 (예: 얼음, 탄산수)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () {
                  if (_itemCtrl.text.trim().isEmpty) return;
                  context
                      .read<PartyViewModel>()
                      .addPrepItem(currentParty.id, _itemCtrl.text.trim(), '이은상');
                  _itemCtrl.clear();
                },
                child: const Text('추가'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map(
            (item) => CheckboxListTile(
              value: item.isChecked,
              onChanged: (_) =>
                  context.read<PartyViewModel>().togglePrepItem(item.id),
              title: Text(item.name),
              subtitle: Text('담당: ${item.assignee}'),
            ),
          ),
        ],
      ),
    );
  }
}