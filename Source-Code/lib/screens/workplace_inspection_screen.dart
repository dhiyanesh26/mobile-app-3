import 'package:material_ui/material_ui.dart';

import '../providers/checksafe_controller.dart';
import '../theme/app_theme.dart';

enum InspectionAnswer {
  safe,
  hazard,
  notApplicable,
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
  final String category;
  final String question;
  final String guidance;
  final IconData icon;
}

class WorkplaceInspectionScreen extends StatefulWidget {
  const WorkplaceInspectionScreen({
    super.key,
    required this.controller,
  });

  final CheckSafeController controller;

  @override
  State<WorkplaceInspectionScreen> createState() =>
      _WorkplaceInspectionScreenState();
}

class _WorkplaceInspectionScreenState extends State<WorkplaceInspectionScreen> {
  static const List<_InspectionQuestion> _questions = [
    _InspectionQuestion(
      id: 'fire-exits',
      category: 'Fire & Emergency',
      question: 'Are all emergency exits clearly marked and unobstructed?',
      guidance: 'Check exit doors, hallways, and glowing signage.',
      icon: Icons.exit_to_app_rounded,
    ),
    _InspectionQuestion(
      id: 'fire-extinguisher',
      category: 'Fire & Emergency',
      question: 'Are fire extinguishers accessible with gauges in the green?',
      guidance: 'Verify pressure gauge, safety pin, and current tag date.',
      icon: Icons.local_fire_department_rounded,
    ),
    _InspectionQuestion(
      id: 'electrical-cords',
      category: 'Electrical & Equipment',
      question: 'Are cords, outlets, and guards free from visible damage?',
      guidance: 'Look for frayed cables, exposed wiring, or missing covers.',
      icon: Icons.electrical_services_rounded,
    ),
    _InspectionQuestion(
      id: 'power-strips',
      category: 'Electrical & Equipment',
      question: 'Are work areas free from overloaded strips and unsafe setups?',
      guidance: 'Ensure no daisy-chained extension cords or blocked panels.',
      icon: Icons.power_rounded,
    ),
    _InspectionQuestion(
      id: 'floors-walkways',
      category: 'Housekeeping',
      question: 'Are walkways and floors clean, dry, and free of trip hazards?',
      guidance: 'Check for spills, loose cables, clutter, or uneven mats.',
      icon: Icons.cleaning_services_rounded,
    ),
    _InspectionQuestion(
      id: 'lighting',
      category: 'Housekeeping',
      question: 'Is lighting adequate across workspaces and stairwells?',
      guidance: 'Identify flickering tubes, burnt bulbs, or dark corners.',
      icon: Icons.wb_incandescent_rounded,
    ),
    _InspectionQuestion(
      id: 'ppe',
      category: 'PPE & Chemicals',
      question: 'Is required PPE available, maintained, and worn properly?',
      guidance: 'Helmets, gloves, goggles, masks, or hearing protection.',
      icon: Icons.security_rounded,
    ),
    _InspectionQuestion(
      id: 'chemicals',
      category: 'PPE & Chemicals',
      question: 'Are chemical containers labeled, sealed, and safely stored?',
      guidance: 'Confirm Safety Data Sheets (SDS) are accessible nearby.',
      icon: Icons.science_rounded,
    ),
    _InspectionQuestion(
      id: 'first-aid',
      category: 'Health & Ergonomics',
      question: 'Is the first-aid kit fully stocked and easy to locate?',
      guidance: 'Check bandages, antiseptic, eye wash, and expiry dates.',
      icon: Icons.medical_services_rounded,
    ),
    _InspectionQuestion(
      id: 'ergonomics',
      category: 'Health & Ergonomics',
      question: 'Are workstations and lifting aids safe to prevent strain?',
      guidance: 'Ensure proper posture support, trolleys, or team-lift signs.',
      icon: Icons.accessibility_new_rounded,
    ),
  ];

  final _areaController = TextEditingController();
  final Map<String, InspectionAnswer> _answers = {};
  final Map<String, TextEditingController> _noteControllers = {};

  @override
  void initState() {
    super.initState();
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

  int get _answeredCount => _answers.length;

  int get _safeCount =>
      _answers.values.where((a) => a == InspectionAnswer.safe).length;

  int get _hazardCount =>
      _answers.values.where((a) => a == InspectionAnswer.hazard).length;

  int get _naCount =>
      _answers.values.where((a) => a == InspectionAnswer.notApplicable).length;

  int get _applicableCount => _safeCount + _hazardCount;

  int get _scorePercent => _applicableCount == 0
      ? 0
      : ((_safeCount / _applicableCount) * 100).round();

  double get _progress =>
      _questions.isEmpty ? 0 : _answeredCount / _questions.length;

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

    if (_answeredCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Answer at least one safety question before submitting.'),
        ),
      );
      return;
    }

    final remaining = _questions.length - _answeredCount;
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
    for (final q in _questions) {
      if (_answers[q.id] == InspectionAnswer.hazard) {
        final note = _noteControllers[q.id]?.text.trim() ?? '';
        hazardNotes.add(note.isNotEmpty ? '${q.category}: $note' : q.question);
      }
    }

    final entry = await widget.controller.recordWorkplaceInspection(
      areaName: _areaController.text,
      safeCount: _safeCount,
      hazardCount: _hazardCount,
      applicableCount: _applicableCount,
      notes: hazardNotes,
    );

    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (context) {
        final colors = Theme.of(context).colorScheme;
        final isClear = _hazardCount == 0;
        final accent = isClear ? AppTheme.safeGreen : AppTheme.warningAmber;

        return AlertDialog(
          icon: Icon(
            isClear ? Icons.verified_rounded : Icons.warning_amber_rounded,
            color: accent,
            size: 36,
          ),
          title: Text(isClear ? 'Inspection Passed' : 'Hazards Recorded'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${entry.checklistTitle}\nSaved to Verification History.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
              ),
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
                      label: 'Safe',
                      value: '$_safeCount',
                      color: AppTheme.safeGreen,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _DialogStat(
                      label: 'Hazards',
                      value: '$_hazardCount',
                      color: AppTheme.criticalRed,
                    ),
                  ),
                ],
              ),
              if (_naCount > 0) ...[
                const SizedBox(height: 10),
                Text(
                  '$_naCount item(s) marked N/A',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
              ],
            ],
          ),
          actions: [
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
    final statusColor = _hazardCount > 0
        ? AppTheme.warningAmber
        : _answeredCount == _questions.length
            ? AppTheme.safeGreen
            : colors.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workplace Inspection'),
        actions: [
          IconButton(
            tooltip: 'Reset answers',
            onPressed: _resetForm,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 104),
        children: [
          // Live progress summary card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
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
                            Text(
                              '$_answeredCount of ${_questions.length} answered',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '$_safeCount safe • $_hazardCount hazard • $_naCount N/A',
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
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
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: _progress,
                      minHeight: 8,
                      backgroundColor: colors.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                    ),
                  ),
                ],
              ),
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

          for (int i = 0; i < _questions.length; i++) ...[
            _QuestionCard(
              index: i + 1,
              question: _questions[i],
              selectedAnswer: _answers[_questions[i].id],
              noteController: _noteControllers[_questions[i].id]!,
              onAnswerChanged: (answer) => setState(() {
                _answers[_questions[i].id] = answer;
              }),
            ),
            const SizedBox(height: 12),
          ],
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
              _answeredCount == _questions.length
                  ? 'Submit Inspection'
                  : 'Submit Inspection ($_answeredCount/${_questions.length})',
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
                    color: colors.primaryContainer.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(question.icon, size: 20, color: colors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Q$index • ${question.category}',
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.primary,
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
                  child: _AnswerOptionButton(
                    label: 'Safe',
                    icon: Icons.check_circle_outline_rounded,
                    selected: selectedAnswer == InspectionAnswer.safe,
                    activeColor: AppTheme.safeGreen,
                    onTap: () => onAnswerChanged(InspectionAnswer.safe),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _AnswerOptionButton(
                    label: 'Hazard',
                    icon: Icons.warning_amber_rounded,
                    selected: selectedAnswer == InspectionAnswer.hazard,
                    activeColor: AppTheme.criticalRed,
                    onTap: () => onAnswerChanged(InspectionAnswer.hazard),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _AnswerOptionButton(
                    label: 'N/A',
                    icon: Icons.remove_circle_outline_rounded,
                    selected: selectedAnswer == InspectionAnswer.notApplicable,
                    activeColor: colors.outline,
                    onTap: () =>
                        onAnswerChanged(InspectionAnswer.notApplicable),
                  ),
                ),
              ],
            ),
            if (selectedAnswer == InspectionAnswer.hazard) ...[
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: foreground),
              const SizedBox(width: 5),
              Text(
                label,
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
