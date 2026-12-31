import '../models/safety_models.dart';

abstract final class SeedData {
  static List<SafetyChecklist> defaultChecklists() {
    final now = DateTime.now();
    return [
      SafetyChecklist(
        id: 'safety-follow-up',
        title: 'Safety Follow-Up Tasks',
        subtitle: 'Track, edit & resolve open safety actions',
        category: SafetyCategory.workplace,
        lastUpdated: now.subtract(const Duration(minutes: 30)),
        items: const [
          CheckItem(
            id: 'fu-1',
            title: 'Replace frayed extension cord in Bay 2',
            note: 'Tag out damaged cable and issue new heavy-duty lead',
            isFlagged: true,
            priority: TaskPriority.high,
          ),
          CheckItem(
            id: 'fu-2',
            title: 'Restock first-aid bandages on Floor 1',
            note: 'Check expiry dates on antiseptic wipes',
            isChecked: false,
            priority: TaskPriority.medium,
          ),
          CheckItem(
            id: 'fu-3',
            title: 'Verify North Courtyard exit sign bulb',
            note: 'Confirm battery backup indicator is green',
            isChecked: true,
            priority: TaskPriority.low,
          ),
        ],
      ),
      SafetyChecklist(
        id: 'home-night-lockup',
        title: 'Home Night Lockup',
        subtitle: 'Doors, appliances & alarm readiness',
        category: SafetyCategory.home,
        lastUpdated: now.subtract(const Duration(hours: 2)),
        items: const [
          CheckItem(
            id: 'hn-1',
            title: 'Front & back doors locked',
            note: 'Verify deadbolts and sliding door latches',
            isChecked: true,
          ),
          CheckItem(
            id: 'hn-2',
            title: 'Gas stove & oven turned off',
            note: 'Double-check knobs and exhaust fan',
            isChecked: true,
          ),
          CheckItem(
            id: 'hn-3',
            title: 'Windows closed securely',
            note: 'Ground floor and balcony windows',
            isChecked: true,
          ),
          CheckItem(
            id: 'hn-4',
            title: 'Outdoor lights & alarm armed',
            note: 'Confirm sensor status before sleep',
            isChecked: false,
          ),
        ],
      ),
      SafetyChecklist(
        id: 'vehicle-pre-trip',
        title: 'Vehicle Pre-Trip',
        subtitle: 'Quick roadworthiness inspection',
        category: SafetyCategory.vehicle,
        lastUpdated: now.subtract(const Duration(hours: 14)),
        items: const [
          CheckItem(
            id: 'vp-1',
            title: 'Tire pressure & tread',
            note: 'Visual check on all four tires and spare',
            isChecked: true,
          ),
          CheckItem(
            id: 'vp-2',
            title: 'Headlights, brake & turn signals',
            note: 'Test both low/high beams and hazards',
            isChecked: true,
          ),
          CheckItem(
            id: 'vp-3',
            title: 'Brakes & fluid levels',
            note: 'Ensure washer fluid, oil, and coolant are OK',
            isChecked: false,
            isFlagged: true,
          ),
          CheckItem(
            id: 'vp-4',
            title: 'First-aid kit & warning triangle',
            note: 'Packed in trunk and easily reachable',
            isChecked: false,
          ),
          CheckItem(
            id: 'vp-5',
            title: 'Mirrors & seatbelts adjusted',
            note: 'Clear visibility before pulling out',
            isChecked: false,
          ),
        ],
      ),
      SafetyChecklist(
        id: 'workplace-daily',
        title: 'Workspace Opening',
        subtitle: 'Daily safety & hazard sweep',
        category: SafetyCategory.workplace,
        lastUpdated: now.subtract(const Duration(days: 1)),
        items: const [
          CheckItem(
            id: 'wp-1',
            title: 'Emergency exits unobstructed',
            note: 'Hallways and doors clear of boxes',
            isChecked: true,
          ),
          CheckItem(
            id: 'wp-2',
            title: 'Fire extinguisher gauge in green',
            note: 'Check inspection tag date',
            isChecked: true,
          ),
          CheckItem(
            id: 'wp-3',
            title: 'Electrical cords & outlets safe',
            note: 'No frayed cables or overloaded strips',
            isChecked: true,
          ),
          CheckItem(
            id: 'wp-4',
            title: 'First-aid supplies restocked',
            note: 'Bandages, antiseptic & eye wash',
            isChecked: true,
          ),
        ],
      ),
      SafetyChecklist(
        id: 'personal-travel',
        title: 'Solo Travel Safety',
        subtitle: 'Departure & check-in essentials',
        category: SafetyCategory.personal,
        lastUpdated: now.subtract(const Duration(days: 2)),
        items: const [
          CheckItem(
            id: 'pt-1',
            title: 'Trip itinerary shared with family',
            note: 'Include route and expected arrival time',
            isChecked: true,
          ),
          CheckItem(
            id: 'pt-2',
            title: 'Phone charged & power bank packed',
            note: 'Keep offline maps downloaded',
            isChecked: false,
          ),
          CheckItem(
            id: 'pt-3',
            title: 'Emergency contacts updated',
            note: 'Speed dial and lock-screen info ready',
            isChecked: false,
          ),
        ],
      ),
    ];
  }

  static List<CheckLogEntry> defaultLogs() {
    final now = DateTime.now();
    return [
      CheckLogEntry(
        id: 'log-1',
        checklistId: 'workplace-daily',
        checklistTitle: 'Workspace Opening',
        category: SafetyCategory.workplace,
        passedCount: 4,
        totalCount: 4,
        flaggedCount: 0,
        completedAt: now.subtract(const Duration(hours: 4)),
        summary: 'All clear — ready for daily operations.',
      ),
      CheckLogEntry(
        id: 'log-2',
        checklistId: 'vehicle-pre-trip',
        checklistTitle: 'Vehicle Pre-Trip',
        category: SafetyCategory.vehicle,
        passedCount: 4,
        totalCount: 5,
        flaggedCount: 1,
        completedAt: now.subtract(const Duration(days: 1, hours: 3)),
        summary: 'Low windshield washer fluid flagged for refill.',
      ),
      CheckLogEntry(
        id: 'log-3',
        checklistId: 'home-night-lockup',
        checklistTitle: 'Home Night Lockup',
        category: SafetyCategory.home,
        passedCount: 4,
        totalCount: 4,
        flaggedCount: 0,
        completedAt: now.subtract(const Duration(days: 2, hours: 1)),
        summary: 'Doors, windows, and stove verified.',
      ),
    ];
  }
}
