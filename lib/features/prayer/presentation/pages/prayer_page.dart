import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/responsive/responsive_extensions.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/base_feature_scaffold.dart';
import '../../data/models/mosque_model.dart';
import '../cubit/prayer_cubit.dart';

/// Prayer Timetable matching the LifeOS Prayer screenshot.
/// Users add Mosque folders first and manually configure Adhan & Jamaat (congregation) times.
class PrayerPage extends StatelessWidget {
  const PrayerPage({super.key});

  Future<void> _showMosqueDialog(
    BuildContext context, {
    MosqueModel? existing,
  }) async {
    final cubit = context.read<PrayerCubit>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    String fajrAdhan = existing?.fajrAdhan ?? '04:30 AM';
    String fajrJamaat = existing?.fajrJamaat ?? '05:00 AM';
    String dhuhrAdhan = existing?.dhuhrAdhan ?? '12:30 PM';
    String dhuhrJamaat = existing?.dhuhrJamaat ?? '01:15 PM';
    String asrAdhan = existing?.asrAdhan ?? '04:15 PM';
    String asrJamaat = existing?.asrJamaat ?? '04:45 PM';
    String maghribAdhan = existing?.maghribAdhan ?? '06:15 PM';
    String maghribJamaat = existing?.maghribJamaat ?? '06:20 PM';
    String ishaAdhan = existing?.ishaAdhan ?? '07:45 PM';
    String ishaJamaat = existing?.ishaJamaat ?? '08:15 PM';
    String jummahJamaat = existing?.jummahJamaat ?? '01:30 PM';
    String? errorText;

    Future<void> pickTime(
      BuildContext ctx,
      ValueChanged<String> onPicked,
    ) async {
      final picked = await showTimePicker(
        context: ctx,
        initialTime: TimeOfDay.now(),
      );
      if (picked != null && ctx.mounted) {
        onPicked(picked.format(ctx));
      }
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(
            existing == null
                ? 'Add Mosque & Congregation Times'
                : 'Edit ${existing.name}',
          ),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: nameCtrl,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: 'Mosque name *',
                      hintText: 'e.g. Central Mosque',
                      errorText: errorText,
                      prefixIcon: const Icon(Icons.mosque_outlined, size: 18),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Congregation (Jamaat) & Adhan Times',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  _TimePairRow(
                    label: 'Fajr',
                    adhan: fajrAdhan,
                    jamaat: fajrJamaat,
                    onPickAdhan: () => pickTime(
                      ctx,
                      (t) => setState(() => fajrAdhan = t),
                    ),
                    onPickJamaat: () => pickTime(
                      ctx,
                      (t) => setState(() => fajrJamaat = t),
                    ),
                  ),
                  _TimePairRow(
                    label: 'Dhuhr',
                    adhan: dhuhrAdhan,
                    jamaat: dhuhrJamaat,
                    onPickAdhan: () => pickTime(
                      ctx,
                      (t) => setState(() => dhuhrAdhan = t),
                    ),
                    onPickJamaat: () => pickTime(
                      ctx,
                      (t) => setState(() => dhuhrJamaat = t),
                    ),
                  ),
                  _TimePairRow(
                    label: 'Asr',
                    adhan: asrAdhan,
                    jamaat: asrJamaat,
                    onPickAdhan: () => pickTime(
                      ctx,
                      (t) => setState(() => asrAdhan = t),
                    ),
                    onPickJamaat: () => pickTime(
                      ctx,
                      (t) => setState(() => asrJamaat = t),
                    ),
                  ),
                  _TimePairRow(
                    label: 'Maghrib',
                    adhan: maghribAdhan,
                    jamaat: maghribJamaat,
                    onPickAdhan: () => pickTime(
                      ctx,
                      (t) => setState(() => maghribAdhan = t),
                    ),
                    onPickJamaat: () => pickTime(
                      ctx,
                      (t) => setState(() => maghribJamaat = t),
                    ),
                  ),
                  _TimePairRow(
                    label: 'Isha',
                    adhan: ishaAdhan,
                    jamaat: ishaJamaat,
                    onPickAdhan: () => pickTime(
                      ctx,
                      (t) => setState(() => ishaAdhan = t),
                    ),
                    onPickJamaat: () => pickTime(
                      ctx,
                      (t) => setState(() => ishaJamaat = t),
                    ),
                  ),
                  _TimePairRow(
                    label: 'Jummah',
                    adhan: 'Friday',
                    jamaat: jummahJamaat,
                    onPickAdhan: null,
                    onPickJamaat: () => pickTime(
                      ctx,
                      (t) => setState(() => jummahJamaat = t),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) {
                  setState(
                    () => errorText = 'Please enter at least one Mosque name.',
                  );
                  return;
                }
                final model = MosqueModel(
                  id: existing?.id ?? const Uuid().v4(),
                  name: nameCtrl.text.trim(),
                  fajrAdhan: fajrAdhan,
                  fajrJamaat: fajrJamaat,
                  dhuhrAdhan: dhuhrAdhan,
                  dhuhrJamaat: dhuhrJamaat,
                  asrAdhan: asrAdhan,
                  asrJamaat: asrJamaat,
                  maghribAdhan: maghribAdhan,
                  maghribJamaat: maghribJamaat,
                  ishaAdhan: ishaAdhan,
                  ishaJamaat: ishaJamaat,
                  jummahJamaat: jummahJamaat,
                  updatedAt: DateTime.now(),
                );
                await cubit.saveMosque(model);
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Save Mosque'),
            ),
          ],
        ),
      ),
    );
    nameCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PrayerCubit, PrayerState>(
      builder: (context, state) {
        final cubit = context.read<PrayerCubit>();
        final mosque = state.selectedMosque;

        return BaseFeatureScaffold(
          title: 'Prayer Timetable',
          subtitle: 'Stay connected. Pray on time. Find peace.',
          primaryActionLabel: 'Add Mosque',
          primaryActionIcon: Icons.add_rounded,
          onPrimaryAction: () => _showMosqueDialog(context),
          headerExtras: mosque != null
              ? [
                  // Mosque Folder Selector Dropdown
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: mosque.id,
                        items: state.mosques
                            .map(
                              (m) => DropdownMenuItem(
                                value: m.id,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.mosque_outlined,
                                      size: 16,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      m.name,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (id) {
                          if (id != null) cubit.selectMosque(id);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () =>
                        _showMosqueDialog(context, existing: mosque),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit Times'),
                  ),
                ]
              : const [],
          body: _buildBody(context, state, mosque, cubit),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    PrayerState state,
    MosqueModel? mosque,
    PrayerCubit cubit,
  ) {
    if (mosque == null) {
      return Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.mosque_outlined,
                  size: 48,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Add a Mosque First',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                const Text(
                  'You must add at least one Mosque name to set and track congregation (Jamaat) prayer times.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: () => _showMosqueDialog(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add Your First Mosque'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final rows = [
      (
        name: 'Fajr',
        sub: 'Dawn',
        adhan: mosque.fajrAdhan,
        jamaat: mosque.fajrJamaat,
        note: 'Establish the prayer at dawn',
        icon: Icons.wb_twilight_rounded,
      ),
      (
        name: 'Dhuhr',
        sub: 'Midday',
        adhan: mosque.dhuhrAdhan,
        jamaat: mosque.dhuhrJamaat,
        note: 'Pray when the sun declines',
        icon: Icons.wb_sunny_outlined,
      ),
      (
        name: 'Asr',
        sub: 'Afternoon',
        adhan: mosque.asrAdhan,
        jamaat: mosque.asrJamaat,
        note: 'Afternoon congregation',
        icon: Icons.schedule_rounded,
      ),
      (
        name: 'Maghrib',
        sub: 'Sunset',
        adhan: mosque.maghribAdhan,
        jamaat: mosque.maghribJamaat,
        note: 'Pray immediately after sunset',
        icon: Icons.wb_twilight_outlined,
      ),
      (
        name: 'Isha',
        sub: 'Night',
        adhan: mosque.ishaAdhan,
        jamaat: mosque.ishaJamaat,
        note: 'Peaceful end to the day',
        icon: Icons.nightlight_round_outlined,
      ),
      (
        name: 'Jummah',
        sub: 'Friday Congregation',
        adhan: 'Friday',
        jamaat: mosque.jummahJamaat,
        note: 'Weekly Friday congregation',
        icon: Icons.mosque_outlined,
      ),
    ];

    final timetableCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  DateFormatters.fullDayDate(DateTime.now()),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  mosque.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: rows.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final r = rows[i];
                final isHighlighted = i == 2; // Asr highlight accent
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                  decoration: BoxDecoration(
                    color: isHighlighted
                        ? AppColors.primarySoftTint.withValues(alpha: 0.65)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.primarySoftTint,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(r.icon, color: AppColors.primary, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r.name,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              r.sub,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textSecondaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Text(
                          r.adhan,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isHighlighted
                              ? AppColors.primary
                              : AppColors.primarySoftTint,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          r.jamaat,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: isHighlighted
                                ? Colors.white
                                : AppColors.primaryDark,
                          ),
                        ),
                      ),
                      if (!context.isMobile) ...[
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 2,
                          child: Text(
                            r.note,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondaryLight,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );

    final summaryCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            const Row(
              children: [
                Icon(Icons.event_note_outlined,
                    size: 18, color: AppColors.primary),
                SizedBox(width: 8),
                Text(
                  "Today's Summary",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              width: 86,
              height: 86,
              decoration: const BoxDecoration(
                color: AppColors.primarySoftTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mosque_rounded,
                size: 44,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              mosque.name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Updated ${DateFormatters.mediumDate(mosque.updatedAt)}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _showMosqueDialog(context, existing: mosque),
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: const Text('Edit Jamaat Times'),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => cubit.deleteMosque(mosque.id),
              icon: const Icon(
                Icons.delete_outline_rounded,
                size: 16,
                color: AppColors.error,
              ),
              label: const Text(
                'Delete Mosque',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        ),
      ),
    );

    return SingleChildScrollView(
      child: context.isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: timetableCard),
                const SizedBox(width: 16),
                Expanded(flex: 3, child: summaryCard),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                timetableCard,
                const SizedBox(height: 16),
                summaryCard,
              ],
            ),
    );
  }
}

class _TimePairRow extends StatelessWidget {
  const _TimePairRow({
    required this.label,
    required this.adhan,
    required this.jamaat,
    required this.onPickAdhan,
    required this.onPickJamaat,
  });

  final String label;
  final String adhan;
  final String jamaat;
  final VoidCallback? onPickAdhan;
  final VoidCallback onPickJamaat;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: OutlinedButton(
              onPressed: onPickAdhan,
              child: Text('Adhan: $adhan', style: const TextStyle(fontSize: 12)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton(
              onPressed: onPickJamaat,
              child:
                  Text('Jamaat: $jamaat', style: const TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }
}
