import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/responsive/responsive_extensions.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/utils/system_notifier.dart';
import '../../../../core/widgets/base_feature_scaffold.dart';
import '../../domain/entities/notice_entity.dart';
import '../bloc/notices_bloc.dart';
import '../bloc/notices_event.dart';
import '../bloc/notices_state.dart';
import '../widgets/notice_form_modal.dart';

/// Notices & Announcements board matching the LifeOS Notices screenshot:
/// Active/Upcoming/Expired/Pinned filters, 4-column card grid, local file attachments,
/// and instant completion notifications.
class NoticesPage extends StatelessWidget {
  const NoticesPage({super.key});

  static const _filters = ['Active', 'Upcoming', 'Expired', 'Pinned'];

  Future<void> _openAddNotice(BuildContext context) async {
    final created = await showAddNoticeModal(context);
    if (created != null && context.mounted) {
      context.read<NoticesBloc>().add(AddNoticeEvent(created));
      SystemNotifier.notify(
        title: 'New Notice: ${created.title}',
        body: 'Expires ${DateFormatters.dateTimeShort(created.expiresAt)}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NoticesBloc, NoticesState>(
      listener: (context, state) {
        if (state is NoticesLoaded && state.notificationMessage != null) {
          SystemNotifier.notify(
            title: 'Orbit Notice',
            body: state.notificationMessage!,
          );
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.floating,
                backgroundColor: AppColors.primary,
                content: Row(
                  children: [
                    const Icon(
                      Icons.notifications_active_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(state.notificationMessage!)),
                  ],
                ),
              ),
            );
        }
      },
      builder: (context, state) {
        return BaseFeatureScaffold(
          title: 'Notices',
          subtitle: 'Important announcements and updates across Orbit.',
          primaryActionLabel: 'Add Notice',
          primaryActionIcon: Icons.add_rounded,
          onPrimaryAction: () => _openAddNotice(context),
          headerExtras: [
            IconButton(
              tooltip: 'Enable System Notifications',
              onPressed: () async {
                final granted = await SystemNotifier.requestPermission();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        granted
                            ? 'System notifications enabled for Notices.'
                            : 'System notification permission not granted.',
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.notifications_active_outlined, size: 20),
            ),
          ],
          body: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, NoticesState state) {
    if (state is NoticesLoading || state is NoticesInitial) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is NoticesError) {
      return Center(child: Text(state.message));
    }

    final loaded = state as NoticesLoaded;
    final items = loaded.filteredNotices;
    final crossAxisCount = context.isDesktop
        ? 4
        : context.isTablet
            ? 2
            : 1;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Filter Chips & Search Bar
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Wrap(
                spacing: 8,
                children: _filters.map((f) {
                  final active = loaded.filter == f;
                  return ChoiceChip(
                    label: Text(f),
                    selected: active,
                    selectedColor: AppColors.primarySoftTint,
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                      color: active
                          ? AppColors.primary
                          : AppColors.textSecondaryLight,
                    ),
                    side: BorderSide(
                      color: active ? AppColors.primary : AppColors.borderLight,
                    ),
                    onSelected: (_) => context
                        .read<NoticesBloc>()
                        .add(FilterNoticesEvent(f)),
                  );
                }).toList(),
              ),
              SizedBox(
                width: context.isMobile ? double.infinity : 260,
                child: TextField(
                  onChanged: (q) => context
                      .read<NoticesBloc>()
                      .add(SearchNoticesEvent(q)),
                  decoration: const InputDecoration(
                    isDense: true,
                    prefixIcon: Icon(Icons.search_rounded, size: 18),
                    hintText: 'Search notices...',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (items.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 48, horizontal: 20),
                child: Column(
                  children: [
                    Icon(
                      Icons.campaign_outlined,
                      size: 42,
                      color: AppColors.primary,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'No notices here yet',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Click "+ Add Notice" to create an announcement with local attachments.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                mainAxisExtent: 268,
              ),
              itemBuilder: (context, index) {
                final notice = items[index];
                return _NoticeCard(
                  notice: notice,
                  onPin: () => context
                      .read<NoticesBloc>()
                      .add(TogglePinNoticeEvent(notice)),
                  onMarkDone: () => context
                      .read<NoticesBloc>()
                      .add(MarkNoticeDoneEvent(notice)),
                  onDelete: () => context
                      .read<NoticesBloc>()
                      .add(DeleteNoticeEvent(notice.id)),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.notice,
    required this.onPin,
    required this.onMarkDone,
    required this.onDelete,
  });

  final NoticeEntity notice;
  final VoidCallback onPin;
  final VoidCallback onMarkDone;
  final VoidCallback onDelete;

  Color _accentColor() => Color(notice.colorValue);

  @override
  Widget build(BuildContext context) {
    final accent = _accentColor();
    final remaining = notice.daysRemaining;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        side: BorderSide(
          color: accent.withValues(alpha: 0.35),
          width: 1.2,
        ),
      ),
      child: Column(
        children: [
          Container(height: 4, color: accent),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.campaign_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    notice.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      decoration:
                          notice.isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
                InkWell(
                  onTap: onPin,
                  child: Icon(
                    notice.isPinned
                        ? Icons.push_pin_rounded
                        : Icons.push_pin_outlined,
                    size: 17,
                    color: notice.isPinned ? accent : AppColors.textMutedLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    notice.category,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: accent,
                    ),
                  ),
                ),
                if (notice.attachmentNames.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSubtleLight,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.attach_file_rounded, size: 12),
                        const SizedBox(width: 2),
                        Text(
                          '${notice.attachmentNames.length}',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                notice.description.isEmpty
                    ? 'No additional details.'
                    : notice.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondaryLight,
                  height: 1.4,
                ),
              ),
            ),
            const Divider(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    DateFormatters.dateTimeShort(notice.expiresAt),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondaryLight,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  notice.isDone
                      ? 'Done'
                      : remaining < 0
                          ? 'Expired'
                          : '$remaining days',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: remaining <= 2 ? AppColors.error : AppColors.success,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration:
                        BoxDecoration(color: accent, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    notice.priority,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: accent,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: onMarkDone,
                    child: Tooltip(
                      message: notice.isDone ? 'Reopen notice' : 'Mark as done',
                      child: Icon(
                        notice.isDone
                            ? Icons.check_circle_rounded
                            : Icons.check_circle_outline_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: onDelete,
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      size: 17,
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
