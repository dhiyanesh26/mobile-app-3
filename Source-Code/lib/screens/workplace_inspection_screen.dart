import 'package:material_ui/material_ui.dart';

import '../models/safety_models.dart';
import '../providers/checksafe_controller.dart';
import '../theme/app_theme.dart';
import 'checklist_detail_screen.dart';

enum InspectionAnswer {
  yes,
  no,
  notApplicable,
}

enum InspectionCategory {
  fireSafety,
  electricalSafety,
  firstAid,
  workplaceCleanliness,
  emergencyExits,
}

extension InspectionCategoryX on InspectionCategory {
  String get label {
    switch (this) {
      case InspectionCategory.fireSafety:
        return 'Fire Safety';
      case InspectionCategory.electricalSafety:
        return 'Electrical Safety';
      case InspectionCategory.firstAid:
        return 'First Aid';
      case InspectionCategory.workplaceCleanliness:
        return 'Workplace Cleanliness';
      case InspectionCategory.emergencyExits:
        return 'Emergency Exits';
    }
  }

  String get subtitle {
    switch (this) {
      case InspectionCategory.fireSafety:
        return 'Extinguishers, alarms & fire risks';
      case InspectionCategory.electricalSafety:
        return 'Cords, panels & outlet condition';
      case InspectionCategory.firstAid:
        return 'Kits, supplies & emergency access';
      case InspectionCategory.workplaceCleanliness:
        return 'Floors, clutter & safe lighting';
      case InspectionCategory.emergencyExits:
        return 'Exit signs, doors & clear routes';
    }
  }

  IconData get icon {
    switch (this) {
      case InspectionCategory.fireSafety:
        return Icons.local_fire_department_rounded;
      case InspectionCategory.electricalSafety:
        return Icons.electrical_services_rounded;
      case InspectionCategory.firstAid:
        return Icons.medical_services_rounded;
      case InspectionCategory.workplaceCleanliness:
        return Icons.cleaning_services_rounded;
      case InspectionCategory.emergencyExits:
        return Icons.exit_to_app_rounded;
    }
  }

  Color get color {
    switch (this) {
      case InspectionCategory.fireSafety:
        return const Color(0xFFDC2626);
      case InspectionCategory.electricalSafety:
        return const Color(0xFFD97706);
      case InspectionCategory.firstAid:
        return const Color(0xFF0284C7);
      case InspectionCategory.workplaceCleanliness:
        return const Color(0xFF0F766E);
      case InspectionCategory.emergencyExits:
        return const Color(0xFF4F46E5);
    }
  }
}

class _InspectionQuestion {
  const _InspectionQuestion({
    required this.id,
    required this.category,
    required this.question,
    required this.guidance,
    required this.icon,
  });

  final String id;
  final InspectionCategory category;
  final String question;
  final String guidance;
  final IconData icon;
}

class WorkplaceInspectionScreen extends StatefulWidget {
  const WorkplaceInspectionScreen({
    super.key,
    required this.controller,
    this.initialCategory,
  });

  final CheckSafeController controller;
  final InspectionCategory? initialCategory;

  @override
  State<WorkplaceInspectionScreen> createState() =>
      _WorkplaceInspectionScreenState();
}

class _WorkplaceInspectionScreenState extends State<WorkplaceInspectionScreen> {
  static const List<_InspectionQuestion> _questions = [
    // Fire Safety
    _InspectionQuestion(
      id: 'fire-extinguisher',
      category: InspectionCategory.fireSafety,
      question: 'Are fire extinguishers accessible with gauges in the green?',
      guidance: 'Verify pressure gauge, safety pin, and current tag date.',
      icon: Icons.local_fire_department_rounded,
    ),
    _InspectionQuestion(
      id: 'fire-alarms',
      category: InspectionCategory.fireSafety,
      question: 'Are fire alarms and smoke detectors clear and operational?',
      guidance: 'Confirm pull stations are unobstructed and test dates are valid.',
      icon: Icons.notifications_active_rounded,
    ),

    // Electrical Safety
    _InspectionQuestion(
      id: 'electrical-cords',
      category: InspectionCategory.electricalSafety,
      question: 'Are cords, outlets, and guards free from visible damage?',
      guidance: 'Look for frayed cables, exposed wiring, or missing covers.',
      icon: Icons.electrical_services_rounded,
    ),
    _InspectionQuestion(
      id: 'power-strips',
      category: InspectionCategory.electricalSafety,
      question: 'Are work areas free from overloaded strips and blocked panels?',
      guidance: 'Ensure no daisy-chained extension cords or obstructed breakers.',
      icon: Icons.power_rounded,
    ),

    // First Aid
    _InspectionQuestion(
      id: 'first-aid-kit',
      category: InspectionCategory.firstAid,
      question: 'Is the first-aid kit fully stocked and easy to locate?',
      guidance: 'Check bandages, antiseptic, eye wash, and expiry dates.',
      icon: Icons.medical_services_rounded,
    ),
    _InspectionQuestion(
      id: 'first-aid-info',
      category: InspectionCategory.firstAid,
      question: 'Are emergency contacts and trained first-aiders clearly posted?',
      guidance: 'Verify signage is visible in common work areas.',
      icon: Icons.contact_emergency_rounded,
    ),

    // Workplace Cleanliness
    _InspectionQuestion(
      id: 'floors-walkways',
      category: InspectionCategory.workplaceCleanliness,
      question: 'Are walkways and floors clean, dry, and free of trip hazards?',
      guidance: 'Check for spills, loose cables, clutter, or uneven mats.',
      icon: Icons.cleaning_services_rounded,
    ),
    _InspectionQuestion(
      id: 'waste-lighting',
      category: InspectionCategory.workplaceCleanliness,
      question: 'Are waste bins managed and workspaces adequately lit?',
      guidance: 'Look for overflowing bins, obstructed aisles, or dim corners.',
      icon: Icons.wb_incandescent_rounded,
    ),

    // Emergency Exits
    _InspectionQuestion(
      id: 'exit-routes',
      category: InspectionCategory.emergencyExits,
      question: 'Are all emergency exits clearly marked and unobstructed?',
      guidance: 'Check exit doors, hallways, and illuminated signage.',
      icon: Icons.exit_to_app_rounded,
    ),
    _InspectionQuestion(
      id: 'exit-doors',
      category: InspectionCategory.emergencyExits,
      question: 'Do exit doors open freely from the inside without keys?',
      guidance: 'Ensure push bars work smoothly and doors are never locked shut.',
      icon: Icons.door_front_door_outlined,
    ),
  ];

  final _areaController = TextEditingController();
  final Map<String, InspectionAnswer> _answers = {};
  final Map<String, TextEditingController> _noteControllers = {};
  InspectionCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    for (final q in _questions) {
      _noteControllers[q.id] = TextEditingController();
    }
  }

  @override
  void dispose() {
    _areaController.dispose();
    for (final controller in _noteControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  List<_InspectionQuestion> get _visibleQuestions {
    if (_selectedCategory == null) return _questions;
    return _questions
        .where((q) => q.category == _selectedCategory)
        .toList();
  }

  int get _answeredCount => _visibleQuestions
      .where((q) => _answers.containsKey(q.id))
      .length;

  int get _yesCount => _visibleQuestions
      .where((q) => _answers[q.id] == InspectionAnswer.yes)
      .length;

  int get _noCount => _visibleQuestions
      .where((q) => _answers[q.id] == InspectionAnswer.no)
      .length;

  int get _naCount => _visibleQuestions
      .where((q) => _answers[q.id] == InspectionAnswer.notApplicable)
      .length;

  int get _applicableCount => _yesCount + _noCount;

  int get _scorePercent => _applicableCount == 0
      ? 0
      : ((_yesCount / _applicableCount) * 100).round();

  double get _progress => _visibleQuestions.isEmpty
      ? 0
      : _answeredCount / _visibleQuestions.length;

  int get _completionPercent => (_progress * 100).round();

  InspectionResultStatus get _resultStatus => InspectionResultStatusX.evaluate(
        passedCount: _yesCount,
        flaggedCount: _noCount,
        totalCount: _applicableCount,
      );

  Color _statusColor(InspectionResultStatus status) {
    switch (status) {
      case InspectionResultStatus.safe:
        return AppTheme.safeGreen;
      case InspectionResultStatus.needsAttention:
        return AppTheme.warningAmber;
      case InspectionResultStatus.critical:
        return AppTheme.criticalRed;
    }
  }

  IconData _statusIcon(InspectionResultStatus status) {
    switch (status) {
      case InspectionResultStatus.safe:
        return Icons.verified_rounded;
      case InspectionResultStatus.needsAttention:
        return Icons.warning_amber_rounded;
      case InspectionResultStatus.critical:
        return Icons.gpp_bad_rounded;
    }
  }

  void _resetForm() {
    setState(() {
      _areaController.clear();
      _answers.clear();
      for (final controller in _noteControllers.values) {
        controller.clear();
      }
    });
  }

  Future<void> _submitInspection() async {
    FocusScope.of(context).unfocus();

    final questions = _visibleQuestions;
    if (_answeredCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Answer at least one safety question before submitting.'),
        ),
      );
      return;
    }

    final remaining = questions.length - _answeredCount;
    if (remaining > 0) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Incomplete inspection'),
          content: Text(
            '$remaining question(s) are still unanswered. Submit with the current $_answeredCount answers?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep checking'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Submit now'),
            ),
          ],
        ),
      );
      if (proceed != true) return;
    }

    final hazardNotes = <String>[];
    final followUpActions =
        <({String title, String note, bool isHighPriority})>[];

    for (final q in questions) {
      final answer = _answers[q.id];
      if (answer == InspectionAnswer.no) {
        final note = _noteControllers[q.id]?.text.trim() ?? '';
        hazardNotes.add(
          note.isNotEmpty ? '${q.category.label}: $note' : q.question,
        );
        followUpActions.add((
          title: '[Failed] ${q.question}',
          note: note.isNotEmpty
              ? '${q.category.label} • $note'
              : '${q.category.label} • ${q.guidance}',
          isHighPriority: true,
        ));
      } else if (answer == null) {
        followUpActions.add((
          title: '[Missing] ${q.question}',
          note: '${q.category.label} • Not verified during inspection',
          isHighPriority: false,
        ));
      }
    }

    final areaText = _areaController.text.trim();
    final combinedArea = switch ((_selectedCategory, areaText.isNotEmpty)) {
      (final cat?, true) => '${cat.label} • $areaText',
      (final cat?, false) => cat.label,
      (null, true) => areaText,
      (null, false) => '',
    };

    final entry = await widget.controller.recordWorkplaceInspection(
      areaName: combinedArea,
      safeCount: _yesCount,
      hazardCount: _noCount,
      applicableCount: _applicableCount,
      notes: hazardNotes,
    );

    final generatedChecklist = await widget.controller.generateFollowUpChecklist(
      areaName: combinedArea,
      actions: followUpActions,
    );

    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (context) {
        final colors = Theme.of(context).colorScheme;
        final status = entry.resultStatus;
        final accent = _statusColor(status);

        return AlertDialog(
          icon: Icon(
            _statusIcon(status),
            color: accent,
            size: 40,
          ),
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Inspection Result'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: accent.withValues(alpha: 0.4)),
                ),
                child: Text(
                  status.label,
                  style: TextStyle(
                    color: accent,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                status.description,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                '${entry.checklistTitle}\nSaved to Verification History.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
              ),
              if (generatedChecklist != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.playlist_add_check_rounded,
                        size: 20,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Prioritized checklist created (${generatedChecklist.totalCount} actions)',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: colors.onPrimaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _DialogStat(
                      label: 'Score',
                      value: '${entry.scorePercent}%',
                      color: accent,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _DialogStat(
                      label: 'Yes',
                      value: '$_yesCount',
                      color: AppTheme.safeGreen,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _DialogStat(
                      label: 'No',
                      value: '$_noCount',
                      color: AppTheme.criticalRed,
                    ),
                  ),
                ],
              ),
              if (_naCount > 0) ...[
                const SizedBox(height: 10),
                Text(
                  '$_naCount item(s) marked Not Applicable',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
              ],
            ],
          ),
          actions: [
            if (generatedChecklist != null)
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(this.context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => ChecklistDetailScreen(
                        controller: widget.controller,
                        checklistId: generatedChecklist.id,
                      ),
                    ),
                  );
                },
                child: const Text('View Action Plan'),
              )
            else
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _resetForm();
                },
                child: const Text('New inspection'),
              ),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(this.context).pop();
              },
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final visible = _visibleQuestions;
    final hasAnswers = _answeredCount > 0;
    final currentStatus = _resultStatus;
    final statusColor = hasAnswers
        ? _statusColor(currentStatus)
        : _selectedCategory?.color ?? colors.primary;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedCategory != null
              ? _selectedCategory!.label
              : 'Workplace Inspection',
        ),
        actions: [
          IconButton(
            tooltip: 'Reset answers',
            onPressed: _resetForm,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          // Always-visible pinned inspection completion progress bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              border: Border(
                bottom: BorderSide(
                  color: colors.outlineVariant.withValues(alpha: 0.4),
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Inspection Progress',
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$_completionPercent% completed',
                      style: textTheme.labelLarge?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: _progress),
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: value,
                        minHeight: 10,
                        backgroundColor: colors.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      '$_answeredCount of ${visible.length} answered',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$_yesCount yes • $_noCount no • $_naCount not applicable',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 104),
              children: [
                // Live compliance score summary card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            hasAnswers
                                ? _statusIcon(currentStatus)
                                : _selectedCategory?.icon ??
                                    Icons.health_and_safety_rounded,
                            color: statusColor,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  const Text(
                                    'Inspection Status',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  if (hasAnswers)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            statusColor.withValues(alpha: 0.14),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        currentStatus.label,
                                        style: TextStyle(
                                          color: statusColor,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _applicableCount == 0
                                    ? 'Answer Yes or No to evaluate safety status'
                                    : '$_yesCount of $_applicableCount applicable checks passed',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          _applicableCount == 0 ? '--' : '$_scorePercent%',
                          style: textTheme.headlineSmall?.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Category filter chips
                SizedBox(
                  height: 42,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: const Text('All'),
                          selected: _selectedCategory == null,
                          showCheckmark: false,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = null),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      for (final category in InspectionCategory.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            avatar: Icon(
                              category.icon,
                              size: 16,
                              color: _selectedCategory == category
                                  ? category.color
                                  : colors.onSurfaceVariant,
                            ),
                            label: Text(category.label),
                            selected: _selectedCategory == category,
                            showCheckmark: false,
                            selectedColor:
                                category.color.withValues(alpha: 0.16),
                            onSelected: (_) =>
                                setState(() => _selectedCategory = category),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Optional workplace area/location input
                TextField(
                  controller: _areaController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Work area / location (optional)',
                    hintText: 'e.g. Warehouse Bay 2, Floor 3 Office',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                const SizedBox(height: 20),

                Text(
                  'Safety Condition Questions',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),

                for (int i = 0; i < visible.length; i++) ...[
                  _QuestionCard(
                    index: i + 1,
                    question: visible[i],
                    selectedAnswer: _answers[visible[i].id],
                    noteController: _noteControllers[visible[i].id]!,
                    onAnswerChanged: (answer) => setState(() {
                      _answers[visible[i].id] = answer;
                    }),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: FilledButton.icon(
            onPressed: _submitInspection,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.verified_rounded),
            label: Text(
              _answeredCount == visible.length
                  ? 'Submit Inspection'
                  : 'Submit Inspection ($_answeredCount/${visible.length})',
            ),
          ),
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.index,
    required this.question,
    required this.selectedAnswer,
    required this.noteController,
    required this.onAnswerChanged,
  });

  final int index;
  final _InspectionQuestion question;
  final InspectionAnswer? selectedAnswer;
  final TextEditingController noteController;
  final ValueChanged<InspectionAnswer> onAnswerChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final catColor = question.category.color;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: catColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(question.icon, size: 20, color: catColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Q$index • ${question.category.label}',
                        style: textTheme.labelSmall?.copyWith(
                          color: catColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        question.question,
                        style: textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        question.guidance,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _AnswerOptionButton(
                    label: 'Yes',
                    icon: Icons.check_circle_outline_rounded,
                    selected: selectedAnswer == InspectionAnswer.yes,
                    activeColor: AppTheme.safeGreen,
                    onTap: () => onAnswerChanged(InspectionAnswer.yes),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: _AnswerOptionButton(
                    label: 'No',
                    icon: Icons.cancel_outlined,
                    selected: selectedAnswer == InspectionAnswer.no,
                    activeColor: AppTheme.criticalRed,
                    onTap: () => onAnswerChanged(InspectionAnswer.no),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: _AnswerOptionButton(
                    label: 'Not Applicable',
                    icon: Icons.remove_circle_outline_rounded,
                    selected: selectedAnswer == InspectionAnswer.notApplicable,
                    activeColor: colors.outline,
                    onTap: () =>
                        onAnswerChanged(InspectionAnswer.notApplicable),
                  ),
                ),
              ],
            ),
            if (selectedAnswer == InspectionAnswer.no) ...[
              const SizedBox(height: 12),
              TextField(
                controller: noteController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Add hazard note or corrective action...',
                  isDense: true,
                  prefixIcon: const Icon(
                    Icons.edit_note_rounded,
                    color: AppTheme.criticalRed,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppTheme.criticalRed,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AnswerOptionButton extends StatelessWidget {
  const _AnswerOptionButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = selected ? activeColor : colors.onSurfaceVariant;
    final background = selected
        ? activeColor.withValues(alpha: 0.14)
        : colors.surfaceContainerHighest.withValues(alpha: 0.55);

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? activeColor
                  : colors.outlineVariant.withValues(alpha: 0.4),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 15, color: foreground),
                const SizedBox(width: 4),
                Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DialogStat extends StatelessWidget {
  const _DialogStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
