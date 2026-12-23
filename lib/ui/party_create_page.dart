import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/party.dart';
import '../vm/party_vm.dart';

class PartyCreatePage extends StatefulWidget {
  const PartyCreatePage({super.key});

  @override
  State<PartyCreatePage> createState() => _PartyCreatePageState();
}

class _PartyCreatePageState extends State<PartyCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _locationCtrl = TextEditingController(text: '송도 센트럴파크');
  final _budgetCtrl = TextEditingController(text: '100000');
  final _maxCtrl = TextEditingController(text: '8');
  final _descCtrl = TextEditingController();

  // AI 자동 꾸미기 상태
  String _themeColor = '#6366F1';
  String _themeEmoji = '🎉';
  String _dressCode = '자유 복장';
  bool _isAiLoading = false;

  // 다크패턴 비교 토글 (false = 정직한 버전 ○, true = 다크패턴 예시 ✕)
  bool _isDarkPatternMode = false;
  bool _optMarketing = false;
  bool _optAutoSms = false;

  Color _parseColor(String hex) {
    final clean = hex.replaceFirst('#', '');
    return Color(int.parse('FF$clean', radix: 16));
  }

  Future<void> _runAiStyling() async {
    setState(() => _isAiLoading = true);
    final result = await context
        .read<PartyViewModel>()
        .generateAiTheme(_titleCtrl.text);
    if (!mounted) return;
    setState(() {
      _themeColor = result['themeColor']!;
      _themeEmoji = result['themeEmoji']!;
      _dressCode = result['dressCode']!;
      _descCtrl.text = result['description']!;
      _isAiLoading = false;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final party = Party(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleCtrl.text.trim(),
      host: '이은상',
      date: '2026-12-29 19:00',
      location: _locationCtrl.text.trim(),
      description: _descCtrl.text.trim().isEmpty
          ? '함께 즐거운 시간 보내요!'
          : _descCtrl.text.trim(),
      themeColor: _themeColor,
      themeEmoji: _themeEmoji,
      dressCode: _dressCode,
      totalBudget: int.parse(_budgetCtrl.text.trim()),
      maxMembers: int.parse(_maxCtrl.text.trim()),
      goingCount: 1,
      userRsvp: 'Going',
    );
    await context.read<PartyViewModel>().addParty(party);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('새 파티가 개설되었습니다!')),
    );
    _titleCtrl.clear();
    _descCtrl.clear();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _locationCtrl.dispose();
    _budgetCtrl.dispose();
    _maxCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final themeColor = _parseColor(_themeColor);

    return Scaffold(
      appBar: AppBar(title: const Text('파티 개설 & AI 꾸미기')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // AI 꾸미기 미리보기 카드 (AnimatedContainer)
            AnimatedContainer(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 400),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: themeColor.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: themeColor),
              ),
              child: Column(
                children: [
                  Text(_themeEmoji, style: const TextStyle(fontSize: 40)),
                  const SizedBox(height: 6),
                  Text('드레스코드: $_dressCode',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  _isAiLoading
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2)),
                            SizedBox(width: 8),
                            Text('AI가 파티 테마를 꾸미는 중... (5초)'),
                          ],
                        )
                      : FilledButton.tonalIcon(
                          onPressed: _runAiStyling,
                          icon: const Icon(Icons.auto_awesome),
                          label: const Text('AI로 파티 페이지 자동 꾸미기 (예시 답)'),
                        ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: '파티 제목 (예: 크리스마스 홈파티)',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().length < 2 || v.trim().length > 30) {
                  return '제목은 2~30자로 입력하세요.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _locationCtrl,
              decoration: const InputDecoration(
                labelText: '장소',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _budgetCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '총 예산 (원)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n < 0) return '0 이상 숫자';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _maxCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '최대 인원 (2~50)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n < 2 || n > 50) return '2~50명';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: '초대 문구 (AI 자동 생성 가능)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            // 다크패턴 1개 설계: 미리 체크된 선택 (✕) vs 정직한 버전 (○)
            Card(
              color: _isDarkPatternMode
                  ? Colors.red.withValues(alpha: 0.08)
                  : Colors.green.withValues(alpha: 0.08),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Chip(
                          label: Text(_isDarkPatternMode
                              ? '✕ 다크패턴 예시 · 미리 체크된 선택'
                              : '○ 정직한 설계 · 기본값 꺼짐'),
                        ),
                        Switch(
                          value: _isDarkPatternMode,
                          onChanged: (val) {
                            setState(() {
                              _isDarkPatternMode = val;
                              // 다크패턴(✕)이면 기본값 true, 정직한 버전(○)이면 false
                              _optMarketing = val;
                              _optAutoSms = val;
                            });
                          },
                        ),
                      ],
                    ),
                    CheckboxListTile(
                      value: _optMarketing,
                      onChanged: (v) => setState(() => _optMarketing = v ?? false),
                      title: const Text('제휴 이벤트 홍보 알림 수신 (선택)'),
                      dense: true,
                    ),
                    CheckboxListTile(
                      value: _optAutoSms,
                      onChanged: (v) => setState(() => _optAutoSms = v ?? false),
                      title: const Text('연락처 전체 초대 문자 자동 발송 (시뮬레이션)'),
                      dense: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _submit,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('파티 개설하기'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}