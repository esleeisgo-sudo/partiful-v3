import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/party_repository.dart';
import 'vm/party_vm.dart';
import 'ui/party_list_page.dart';
import 'ui/party_create_page.dart';
import 'ui/prep_split_page.dart';
import 'ui/profile_page.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => PartyViewModel(PartyRepository())..loadAll(),
      child: const PartifulV2App(),
    ),
  );
}

class PartifulV2App extends StatelessWidget {
  const PartifulV2App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Partiful v2',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF6366F1),
        useMaterial3: true,
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const PartyListPage(),
      const PartyCreatePage(),
      const PrepSplitPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.celebration), label: '파티 목록'),
          NavigationDestination(icon: Icon(Icons.add_circle_outline), label: '파티 개설'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: '준비물·정산'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: '내 정보'),
        ],
      ),
    );
  }
}