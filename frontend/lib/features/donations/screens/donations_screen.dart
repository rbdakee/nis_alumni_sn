import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/providers/donations_provider.dart';
import '../../../core/models/donation.dart';
import '../utils/format_utils.dart';

class DonationsScreen extends ConsumerStatefulWidget {
  const DonationsScreen({super.key});

  @override
  ConsumerState<DonationsScreen> createState() => _DonationsScreenState();
}

class _DonationsScreenState extends ConsumerState<DonationsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final type = ref.read(campaignTypeProvider);
      ref.read(donationsProvider.notifier).loadCampaigns(type: type);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(donationsProvider);
    final selectedType = ref.watch(campaignTypeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Донаты')),
      body: Column(
        children: [
          _buildFilterChips(selectedType),
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(state.error!,
                                style: const TextStyle(
                                    color: NisColors.textSecondary)),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () => ref
                                  .read(donationsProvider.notifier)
                                  .loadCampaigns(type: selectedType),
                              child: const Text('Повторить'),
                            ),
                          ],
                        ),
                      )
                    : state.campaigns.isEmpty
                        ? const Center(
                            child: Text('Нет активных кампаний',
                                style: TextStyle(
                                    color: NisColors.textSecondary,
                                    fontSize: 16)),
                          )
                        : RefreshIndicator(
                            onRefresh: () => ref
                                .read(donationsProvider.notifier)
                                .loadCampaigns(type: selectedType),
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                              itemCount: state.campaigns.length,
                              itemBuilder: (context, index) {
                                return _CampaignCard(
                                  campaign: state.campaigns[index],
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/donations/create'),
        icon: const Icon(Icons.add),
        label: const Text('Создать'),
      ),
    );
  }

  Widget _buildFilterChips(String? selectedType) {
    final filters = <String?, String>{
      null: 'Все',
      'school': 'Школа',
      'startup': 'Стартапы',
      'project': 'Проекты',
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: filters.entries.map((entry) {
          final isSelected = selectedType == entry.key;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(entry.value),
              selected: isSelected,
              onSelected: (_) {
                ref.read(campaignTypeProvider.notifier).state = entry.key;
                ref
                    .read(donationsProvider.notifier)
                    .loadCampaigns(type: entry.key);
              },
              selectedColor: NisColors.primaryLight,
              checkmarkColor: NisColors.primary,
              labelStyle: TextStyle(
                color: isSelected ? NisColors.primary : NisColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _CampaignCard extends StatelessWidget {
  final DonationCampaign campaign;

  const _CampaignCard({required this.campaign});

  Color _typeColor() {
    switch (campaign.type) {
      case 'school':
        return NisColors.primary;
      case 'startup':
        return NisColors.accent;
      case 'project':
        return const Color(0xFF3B82F6);
      default:
        return NisColors.textSecondary;
    }
  }

  String _typeLabel() {
    switch (campaign.type) {
      case 'school':
        return 'Школа';
      case 'startup':
        return 'Стартап';
      case 'project':
        return 'Проект';
      default:
        return campaign.type;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _typeColor();

    return GestureDetector(
      onTap: () => context.push('/donations/campaign/${campaign.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: NisDecorations.card(borderRadius: 20),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Type badge + author
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _typeLabel(),
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (campaign.author != null) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      campaign.author!.fullName,
                      style: const TextStyle(
                        color: NisColors.textSecondary,
                        fontSize: 13,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),

            // Title
            Text(
              campaign.title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: NisColors.textPrimary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),

            // Description preview
            Text(
              campaign.description,
              style: const TextStyle(
                fontSize: 14,
                color: NisColors.textSecondary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),

            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: campaign.progress,
                minHeight: 8,
                backgroundColor: NisColors.surface,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            const SizedBox(height: 8),

            // Amount info
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${formatTenge(campaign.collectedAmount)} / ${formatTenge(campaign.goalAmount)}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: NisColors.textPrimary,
                  ),
                ),
                Text(
                  '${campaign.progressPercent}%',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

