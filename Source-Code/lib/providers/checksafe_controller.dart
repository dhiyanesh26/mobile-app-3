import 'package:material_ui/material_ui.dart';

import '../core/seed_data.dart';
import '../models/safety_models.dart';
import '../services/storage_service.dart';

class CheckSafeController extends ChangeNotifier {
  CheckSafeController({StorageService? storage}) : _storage = storage ?? StorageService() {
    _checklists = SeedData.defaultChecklists();
    _logs = SeedData.defaultLogs();
  }

  final StorageService _storage;

  late List<SafetyChecklist> _checklists;
  late List<CheckLogEntry> _logs;
  ThemeMode _themeMode = ThemeMode.system;
  String _searchQuery = '';
  CheckFilter _activeFilter = CheckFilter.all;
  bool _hasSeenWelcome = false;
  String? _userEmail;
  String? _userName;
  String? _userPhone;
  bool _isLoaded = false;

  List<SafetyChecklist> get checklists => List.unmodifiable(_checklists);
  List<CheckLogEntry> get logs => List.unmodifiable(_logs);
  ThemeMode get themeMode => _themeMode;
  String get searchQuery => _searchQuery;
  CheckFilter get activeFilter => _activeFilter;
  bool get hasSeenWelcome => _hasSeenWelcome;
  String? get userEmail => _userEmail;
  String? get userName => _userName;
  String? get userPhone => _userPhone;
  bool get isLoggedIn => _userEmail != null && _userEmail!.isNotEmpty;
  bool get isLoaded => _isLoaded;

  List<SafetyChecklist> get filteredChecklists {
    final query = _searchQuery.trim().toLowerCase();
    return _checklists.where((checklist) {
      final matchesFilter = switch (_activeFilter) {
        CheckFilter.all => true,
        CheckFilter.inProgress => !checklist.isCompleted && !checklist.needsAttention,
        CheckFilter.completed => checklist.isCompleted,
        CheckFilter.needsAttention => checklist.needsAttention,
      };
      if (!matchesFilter) return false;
      if (query.isEmpty) return true;
      return checklist.title.toLowerCase().contains(query) ||
          checklist.subtitle.toLowerCase().contains(query) ||
          checklist.category.label.toLowerCase().contains(query);
    }).toList();
  }

  int get totalItemsCount =>
      _checklists.fold<int>(0, (sum, list) => sum + list.totalCount);

  int get completedItemsCount =>
      _checklists.fold<int>(0, (sum, list) => sum + list.completedCount);

  int get pendingItemsCount => totalItemsCount - completedItemsCount;

  int get flaggedItemsCount =>
      _checklists.fold<int>(0, (sum, list) => sum + list.flaggedCount);

  /// Total all-clear inspection runs saved in verification history.
  int get completedInspectionsCount =>
      _logs.where((entry) => entry.isAllClear).length;

  /// Total unresolved checklist items (unchecked or flagged) needing action.
  int get pendingSafetyActionsCount => pendingItemsCount;

  int get overallScorePercent {
    if (totalItemsCount == 0) return 0;
    return ((completedItemsCount / totalItemsCount) * 100).round();
  }

  SafetyChecklist? findById(String id) {
    for (final checklist in _checklists) {
      if (checklist.id == id) return checklist;
    }
    return null;
  }

  Future<void> load() async {
    try {
      final storedLists = await _storage.loadChecklists();
      final storedLogs = await _storage.loadLogs();
      final storedTheme = await _storage.loadThemeMode();
      final storedWelcome = await _storage.loadHasSeenWelcome();
      final storedEmail = await _storage.loadUserEmail();
      final storedName = await _storage.loadUserName();
      final storedPhone = await _storage.loadUserPhone();

      if (storedLists != null && storedLists.isNotEmpty) {
        _checklists = storedLists;
      }
      if (storedLogs != null) {
        _logs = storedLogs;
      }
      if (storedTheme != null) {
        _themeMode = storedTheme;
      }
      if (storedWelcome != null) {
        _hasSeenWelcome = storedWelcome;
      }
      if (storedEmail != null && storedEmail.isNotEmpty) {
        _userEmail = storedEmail;
      }
      if (storedName != null && storedName.isNotEmpty) {
        _userName = storedName;
      }
      if (storedPhone != null && storedPhone.isNotEmpty) {
        _userPhone = storedPhone;
      }
    } catch (_) {
      // Keep default in-memory seed data if persistence is unavailable.
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setFilter(CheckFilter filter) {
    if (_activeFilter == filter) return;
    _activeFilter = filter;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _persist(() => _storage.saveThemeMode(mode));
  }

  Future<void> completeWelcome() async {
    if (_hasSeenWelcome) return;
    _hasSeenWelcome = true;
    notifyListeners();
    await _persist(() => _storage.saveHasSeenWelcome(true));
  }

  Future<void> login(String email) async {
    final normalized = email.trim().toLowerCase();
    _userEmail = normalized;
    _hasSeenWelcome = true;
    notifyListeners();
    await _persist(() async {
      await _storage.saveUserEmail(normalized);
      await _storage.saveHasSeenWelcome(true);
    });
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
  }) async {
    final trimmedName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedPhone = phone.trim();

    _userName = trimmedName;
    _userEmail = normalizedEmail;
    _userPhone = trimmedPhone;
    _hasSeenWelcome = true;
    notifyListeners();

    await _persist(() async {
      await _storage.saveUserProfile(
        name: trimmedName,
        email: normalizedEmail,
        phone: trimmedPhone,
      );
      await _storage.saveHasSeenWelcome(true);
    });
  }

  Future<void> logout() async {
    _userEmail = null;
    notifyListeners();
    await _persist(() => _storage.saveUserEmail(null));
  }

  Future<void> toggleItemCheck(String checklistId, String itemId) async {
    _updateChecklist(checklistId, (list) {
      final updatedItems = list.items.map((item) {
        if (item.id != itemId) return item;
        final nextChecked = !item.isChecked;
        return item.copyWith(
          isChecked: nextChecked,
          isFlagged: nextChecked ? false : item.isFlagged,
        );
      }).toList();
      return list.copyWith(items: updatedItems, lastUpdated: DateTime.now());
    });
    await _persist(() => _storage.saveChecklists(_checklists));
  }

  Future<void> toggleItemFlag(String checklistId, String itemId) async {
    _updateChecklist(checklistId, (list) {
      final updatedItems = list.items.map((item) {
        if (item.id != itemId) return item;
        final nextFlagged = !item.isFlagged;
        return item.copyWith(
          isFlagged: nextFlagged,
          isChecked: nextFlagged ? false : item.isChecked,
        );
      }).toList();
      return list.copyWith(items: updatedItems, lastUpdated: DateTime.now());
    });
    await _persist(() => _storage.saveChecklists(_checklists));
  }

  Future<void> addItem(
    String checklistId,
    String title, {
    String note = '',
    TaskPriority priority = TaskPriority.medium,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;

    _updateChecklist(checklistId, (list) {
      final newItem = CheckItem(
        id: 'item-${DateTime.now().microsecondsSinceEpoch}',
        title: trimmed,
        note: note.trim(),
        priority: priority,
      );
      return list.copyWith(
        items: [...list.items, newItem],
        lastUpdated: DateTime.now(),
      );
    });
    await _persist(() => _storage.saveChecklists(_checklists));
  }

  Future<void> updateItem(
    String checklistId,
    String itemId,
    String title, {
    String note = '',
    TaskPriority? priority,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;

    _updateChecklist(checklistId, (list) {
      final updatedItems = list.items.map((item) {
        if (item.id != itemId) return item;
        return item.copyWith(
          title: trimmed,
          note: note.trim(),
          priority: priority,
        );
      }).toList();
      return list.copyWith(items: updatedItems, lastUpdated: DateTime.now());
    });
    await _persist(() => _storage.saveChecklists(_checklists));
  }

  Future<void> deleteItem(String checklistId, String itemId) async {
    _updateChecklist(checklistId, (list) {
      final updatedItems =
          list.items.where((item) => item.id != itemId).toList();
      return list.copyWith(items: updatedItems, lastUpdated: DateTime.now());
    });
    await _persist(() => _storage.saveChecklists(_checklists));
  }

  Future<void> resetChecklist(String checklistId) async {
    _updateChecklist(checklistId, (list) {
      final resetItems = list.items
          .map((item) => item.copyWith(isChecked: false, isFlagged: false))
          .toList();
      return list.copyWith(items: resetItems, lastUpdated: DateTime.now());
    });
    await _persist(() => _storage.saveChecklists(_checklists));
  }

  Future<SafetyChecklist> createChecklist({
    required String title,
    required String subtitle,
    required SafetyCategory category,
    required List<String> itemTitles,
  }) async {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final items = itemTitles
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList()
        .asMap()
        .entries
        .map((entry) => CheckItem(id: 'c-$stamp-${entry.key}', title: entry.value))
        .toList();

    final created = SafetyChecklist(
      id: 'list-$stamp',
      title: title.trim(),
      subtitle: subtitle.trim().isEmpty ? 'Custom safety checklist' : subtitle.trim(),
      category: category,
      items: items,
      lastUpdated: DateTime.now(),
    );

    _checklists = [created, ..._checklists];
    notifyListeners();
    await _persist(() => _storage.saveChecklists(_checklists));
    return created;
  }

  Future<CheckLogEntry?> recordCheckRun(String checklistId, {String summary = ''}) async {
    final list = findById(checklistId);
    if (list == null) return null;

    final statusSummary = summary.trim().isNotEmpty
        ? summary.trim()
        : list.isCompleted
            ? 'All items verified and cleared.'
            : list.flaggedCount > 0
                ? '${list.flaggedCount} item(s) flagged for follow-up.'
                : '${list.completedCount} of ${list.totalCount} items verified.';

    final entry = CheckLogEntry(
      id: 'log-${DateTime.now().microsecondsSinceEpoch}',
      checklistId: list.id,
      checklistTitle: list.title,
      category: list.category,
      passedCount: list.completedCount,
      totalCount: list.totalCount,
      flaggedCount: list.flaggedCount,
      completedAt: DateTime.now(),
      summary: statusSummary,
    );

    _logs = [entry, ..._logs];
    notifyListeners();
    await _persist(() => _storage.saveLogs(_logs));
    return entry;
  }

  /// Automatically generates a prioritized follow-up checklist from failed
  /// (high-priority, flagged) and missing (unanswered) inspection items.
  Future<SafetyChecklist?> generateFollowUpChecklist({
    required String areaName,
    required List<({String title, String note, bool isHighPriority})> actions,
  }) async {
    if (actions.isEmpty) return null;

    // Sort high-priority failed actions before missing/unanswered actions.
    final sorted = [
      ...actions.where((a) => a.isHighPriority),
      ...actions.where((a) => !a.isHighPriority),
    ];

    final stamp = DateTime.now().microsecondsSinceEpoch;
    final items = sorted
        .asMap()
        .entries
        .map(
          (entry) => CheckItem(
            id: 'auto-$stamp-${entry.key}',
            title: entry.value.title,
            note: entry.value.note,
            isFlagged: entry.value.isHighPriority,
            priority: entry.value.isHighPriority
                ? TaskPriority.high
                : TaskPriority.medium,
          ),
        )
        .toList();

    final trimmedArea = areaName.trim();
    final title = trimmedArea.isEmpty
        ? 'Prioritized Action Plan'
        : 'Action Plan — $trimmedArea';

    final failedCount = sorted.where((a) => a.isHighPriority).length;
    final missingCount = sorted.length - failedCount;
    final subtitle = [
      if (failedCount > 0) '$failedCount failed',
      if (missingCount > 0) '$missingCount missing',
    ].join(' • ');

    final generated = SafetyChecklist(
      id: 'plan-$stamp',
      title: title,
      subtitle: subtitle,
      category: SafetyCategory.workplace,
      items: items,
      lastUpdated: DateTime.now(),
    );

    _checklists = [generated, ..._checklists];
    notifyListeners();
    await _persist(() => _storage.saveChecklists(_checklists));
    return generated;
  }

  Future<CheckLogEntry> recordWorkplaceInspection({
    required String areaName,
    required int safeCount,
    required int hazardCount,
    required int applicableCount,
    List<String> notes = const [],
  }) async {
    final trimmedArea = areaName.trim();
    final title = trimmedArea.isEmpty
        ? 'Workplace Inspection'
        : 'Workplace Inspection — $trimmedArea';

    final summary = hazardCount == 0
        ? 'All $applicableCount applicable workplace safety checks passed.'
        : notes.isNotEmpty
            ? '$hazardCount hazard(s) reported: ${notes.take(2).join('; ')}'
            : '$hazardCount hazard(s) identified for corrective action.';

    final entry = CheckLogEntry(
      id: 'insp-${DateTime.now().microsecondsSinceEpoch}',
      checklistId: 'workplace-inspection',
      checklistTitle: title,
      category: SafetyCategory.workplace,
      passedCount: safeCount,
      totalCount: applicableCount,
      flaggedCount: hazardCount,
      completedAt: DateTime.now(),
      summary: summary,
    );

    _logs = [entry, ..._logs];
    notifyListeners();
    await _persist(() => _storage.saveLogs(_logs));
    return entry;
  }

  /// Automatically generates a prioritized follow-up checklist from failed
  /// (high-priority, flagged) and missing (unanswered) inspection items.
  Future<SafetyChecklist?> generateFollowUpChecklist({
    required String areaName,
    required List<({String title, String note, bool isHighPriority})> actions,
  }) async {
    if (actions.isEmpty) return null;

    // Sort high-priority failed actions before missing/unanswered actions.
    final sorted = [
      ...actions.where((a) => a.isHighPriority),
      ...actions.where((a) => !a.isHighPriority),
    ];

    final stamp = DateTime.now().microsecondsSinceEpoch;
    final items = sorted
        .asMap()
        .entries
        .map(
          (entry) => CheckItem(
            id: 'auto-$stamp-${entry.key}',
            title: entry.value.title,
            note: entry.value.note,
            isFlagged: entry.value.isHighPriority,
            priority: entry.value.isHighPriority
                ? TaskPriority.high
                : TaskPriority.medium,
          ),
        )
        .toList();

    final trimmedArea = areaName.trim();
    final title = trimmedArea.isEmpty
        ? 'Prioritized Action Plan'
        : 'Action Plan — $trimmedArea';

    final failedCount = sorted.where((a) => a.isHighPriority).length;
    final missingCount = sorted.length - failedCount;
    final subtitle = [
      if (failedCount > 0) '$failedCount failed',
      if (missingCount > 0) '$missingCount missing',
    ].join(' • ');

    final generated = SafetyChecklist(
      id: 'plan-$stamp',
      title: title,
      subtitle: subtitle,
      category: SafetyCategory.workplace,
      items: items,
      lastUpdated: DateTime.now(),
    );

    _checklists = [generated, ..._checklists];
    notifyListeners();
    await _persist(() => _storage.saveChecklists(_checklists));
    return generated;
  }

  Future<CheckLogEntry?> deleteLog(String logId) async {
    final index = _logs.indexWhere((entry) => entry.id == logId);
    if (index == -1) return null;
    final removed = _logs[index];
    final next = [..._logs]..removeAt(index);
    _logs = next;
    notifyListeners();
    await _persist(() => _storage.saveLogs(_logs));
    return removed;
  }

  Future<void> restoreLog(CheckLogEntry entry) async {
    _logs = [entry, ..._logs]
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    notifyListeners();
    await _persist(() => _storage.saveLogs(_logs));
  }

  Future<void> resetDemoData() async {
    _checklists = SeedData.defaultChecklists();
    _logs = SeedData.defaultLogs();
    _searchQuery = '';
    _activeFilter = CheckFilter.all;
    _themeMode = ThemeMode.system;
    _hasSeenWelcome = false;
    _userEmail = null;
    _userName = null;
    _userPhone = null;
    notifyListeners();
    await _persist(() => _storage.clearAll());
  }

  void _updateChecklist(
    String id,
    SafetyChecklist Function(SafetyChecklist current) transform,
  ) {
    _checklists = _checklists
        .map((list) => list.id == id ? transform(list) : list)
        .toList();
    notifyListeners();
  }

  Future<void> _persist(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // Ignore storage write errors so UI interaction stays responsive.
    }
  }
}
