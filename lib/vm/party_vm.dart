import 'package:flutter/foundation.dart';
import '../data/party_repository.dart';
import '../model/party.dart';
import '../model/prep_item.dart';

class PartyViewModel extends ChangeNotifier {
  final PartyRepository _repo;

  PartyViewModel(this._repo);

  List<Party> _parties = [];
  List<PrepItem> _items = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Party> get parties => _parties;
  List<PrepItem> get items => _items;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<PrepItem> itemsForParty(String partyId) =>
      _items.where((i) => i.partyId == partyId).toList();

  Party? partyById(String partyId) {
    try {
      return _parties.firstWhere((p) => p.id == partyId);
    } catch (_) {
      return null;
    }
  }

  Future<void> loadAll() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _parties = await _repo.fetchParties();
      _items = await _repo.fetchItems();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addParty(Party party) async {
    final created = await _repo.createParty(party);
    _parties = [created, ..._parties];
    notifyListeners();
  }

  Future<void> changeRsvp(String partyId, String newRsvp) async {
    final idx = _parties.indexWhere((p) => p.id == partyId);
    if (idx == -1) return;

    final current = _parties[idx];
    if (current.userRsvp == newRsvp) return;

    int newCount = current.goingCount;
    if (current.userRsvp != 'Going' && newRsvp == 'Going') {
      newCount += 1;
    } else if (current.userRsvp == 'Going' && newRsvp != 'Going') {
      newCount = (newCount - 1).clamp(0, current.maxMembers);
    }

    final updated = await _repo.updateRsvp(partyId, newRsvp, newCount);
    _parties[idx] = updated;
    notifyListeners();
  }

  Future<void> addPrepItem(String partyId, String name, String assignee) async {
    final item = PrepItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      partyId: partyId,
      name: name,
      assignee: assignee.isEmpty ? '미정' : assignee,
      isChecked: false,
    );
    final created = await _repo.addItem(item);
    _items = [..._items, created];
    notifyListeners();
  }

  Future<void> togglePrepItem(String itemId) async {
    final idx = _items.indexWhere((i) => i.id == itemId);
    if (idx == -1) return;

    final current = _items[idx];
    final nextChecked = !current.isChecked;
    final nextAssignee =
        nextChecked && current.assignee == '미정' ? '이은상' : current.assignee;

    final updated =
        await _repo.toggleItem(itemId, nextChecked, nextAssignee);
    _items[idx] = updated;
    notifyListeners();
  }

  Future> generateAiTheme(String keyword) {
    return _repo.generateAiTheme(keyword);
  }
}