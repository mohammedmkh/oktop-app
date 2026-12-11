import 'package:flutter/material.dart';
import 'package:oktop_app/core/functions/custom_toast.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/reminders/domain/logic/reminder_days.dart';
import 'package:oktop_app/features/reminders/domain/repositories/reminders_repository.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// On a customer page: the collection reminder (a day, local to the phone) and how to set or remove it.
class ReminderSection extends StatefulWidget {
  const ReminderSection({super.key, required this.contactId});

  final String contactId;

  @override
  State<ReminderSection> createState() => _ReminderSectionState();
}

class _ReminderSectionState extends State<ReminderSection> {
  final _repo = getIt<RemindersRepository>();
  DateTime? _day;
  var _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final d = await _repo.dayOf(widget.contactId);
    if (mounted) {
      setState(() {
        _day = d;
        _loaded = true;
      });
    }
  }

  Future<void> _set(DateTime day) async {
    final t = AppLocalizations.of(context)!;
    final allowed = await _repo.set(widget.contactId, day);
    if (!mounted) return;
    if (!allowed) showToast(t.reminderNoPermission);
    await _load();
  }

  Future<void> _choose() async {
    final t = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.date_range),
              title: Text(t.reminderNextWeek),
              onTap: () => Navigator.pop(context, 'week'),
            ),
            ListTile(
              leading: const Icon(Icons.calendar_month),
              title: Text(t.reminderNextMonth),
              onTap: () => Navigator.pop(context, 'month'),
            ),
            ListTile(
              leading: const Icon(Icons.edit_calendar),
              title: Text(t.reminderCustomDate),
              onTap: () => Navigator.pop(context, 'custom'),
            ),
            if (_day != null)
              ListTile(
                leading: const Icon(Icons.notifications_off_outlined),
                title: Text(t.reminderClear),
                onTap: () => Navigator.pop(context, 'clear'),
              ),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case 'week':
        await _set(nextWeek(now));
      case 'month':
        await _set(nextMonth(now));
      case 'custom':
        final picked = await showDatePicker(
          context: context,
          initialDate: now.add(const Duration(days: 1)),
          firstDate: now,
          lastDate: now.add(const Duration(days: 365)),
        );
        if (picked != null) await _set(dayOf(picked));
      case 'clear':
        await _repo.clear(widget.contactId);
        await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!_loaded) return const SizedBox.shrink();
    return Card(
      child: ListTile(
        leading: Icon(
            _day == null
                ? Icons.notifications_none
                : Icons.notifications_active,
            color: AppColors.brand),
        title: Text(t.reminderTitle),
        subtitle: Text(_day == null ? t.reminderNone : isoDay(_day!)),
        trailing: const Icon(Icons.chevron_left),
        onTap: _choose,
      ),
    );
  }
}
