import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/providers/donations_provider.dart';
import '../../../core/models/donation.dart';
import '../utils/format_utils.dart';

class CampaignDetailScreen extends ConsumerStatefulWidget {
  final String campaignId;

  const CampaignDetailScreen({super.key, required this.campaignId});

  @override
  ConsumerState<CampaignDetailScreen> createState() =>
      _CampaignDetailScreenState();
}

class _CampaignDetailScreenState extends ConsumerState<CampaignDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref
          .read(donationsProvider.notifier)
          .loadCampaign(int.parse(widget.campaignId));
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(donationsProvider);
    final campaign = state.selectedCampaign;
    final stats = state.selectedCampaignStats;

    return Scaffold(
      appBar: AppBar(title: const Text('Кампания')),
      body: state.isLoadingDetail
          ? const Center(child: CircularProgressIndicator())
          : campaign == null
              ? Center(
                  child: Text(
                    state.error ?? 'Кампания не найдена',
                    style: const TextStyle(color: NisColors.textSecondary),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(campaign),
                      const SizedBox(height: 20),
                      _buildProgressSection(campaign),
                      if (stats != null) ...[
                        const SizedBox(height: 16),
                        _buildStatsRow(stats),
                      ],
                      const SizedBox(height: 20),
                      _buildDescription(campaign),
                      if (campaign.kaspiQrUrl != null &&
                          campaign.kaspiQrUrl!.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        _buildKaspiSection(campaign),
                      ],
                      if (campaign.bankRequisites != null &&
                          campaign.bankRequisites!.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildRequisitesSection(campaign),
                      ],
                      if (campaign.reports != null &&
                          campaign.reports!.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        _buildReportsSection(campaign.reports!),
                      ],
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
      bottomNavigationBar: campaign != null
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton(
                  onPressed: state.isSubmitting
                      ? null
                      : () => _showDonateSheet(context, campaign),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Помочь', style: TextStyle(fontSize: 16)),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildHeader(DonationCampaign campaign) {
    return Container(
      decoration: NisDecorations.card(borderRadius: 20),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTypeBadge(campaign.type),
          const SizedBox(height: 12),
          Text(
            campaign.title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: NisColors.textPrimary,
            ),
          ),
          if (campaign.author != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: NisColors.primaryLight,
                  backgroundImage: campaign.author!.avatarUrl != null
                      ? NetworkImage(campaign.author!.avatarUrl!)
                      : null,
                  child: campaign.author!.avatarUrl == null
                      ? Text(
                          campaign.author!.firstName[0],
                          style: const TextStyle(
                            color: NisColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      campaign.author!.fullName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (campaign.author!.graduationYear != null)
                      Text(
                        'Выпуск ${campaign.author!.graduationYear}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: NisColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTypeBadge(String type) {
    Color color;
    String label;
    switch (type) {
      case 'school':
        color = NisColors.primary;
        label = 'Школа';
        break;
      case 'startup':
        color = NisColors.accent;
        label = 'Стартап';
        break;
      case 'project':
        color = const Color(0xFF3B82F6);
        label = 'Проект';
        break;
      default:
        color = NisColors.textSecondary;
        label = type;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildProgressSection(DonationCampaign campaign) {
    return Container(
      decoration: NisDecorations.card(borderRadius: 20),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                formatTenge(campaign.collectedAmount),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: NisColors.primary,
                ),
              ),
              Text(
                'из ${formatTenge(campaign.goalAmount)}',
                style: const TextStyle(
                  fontSize: 14,
                  color: NisColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: campaign.progress),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 12,
                  backgroundColor: NisColors.surface,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(NisColors.primary),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${campaign.progressPercent}%',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: NisColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(Map<String, dynamic> stats) {
    final donorCount = stats['donor_count'] ?? 0;
    final totalCollected = stats['total_collected'] ?? 0;

    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: NisDecorations.card(borderRadius: 16),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  '$donorCount',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: NisColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Доноров',
                  style: TextStyle(
                    fontSize: 13,
                    color: NisColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            decoration: NisDecorations.card(borderRadius: 16),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  formatTenge(totalCollected as int),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: NisColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Собрано',
                  style: TextStyle(
                    fontSize: 13,
                    color: NisColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDescription(DonationCampaign campaign) {
    return Container(
      width: double.infinity,
      decoration: NisDecorations.card(borderRadius: 20),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Описание',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: NisColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            campaign.description,
            style: const TextStyle(
              fontSize: 15,
              color: NisColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKaspiSection(DonationCampaign campaign) {
    return Container(
      width: double.infinity,
      decoration: NisDecorations.card(borderRadius: 20),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.qr_code, color: NisColors.accent, size: 20),
              SizedBox(width: 8),
              Text(
                'Kaspi QR',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: NisColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              campaign.kaspiQrUrl!,
              height: 200,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Container(
                height: 60,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: NisColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SelectableText(
                  campaign.kaspiQrUrl!,
                  style: const TextStyle(
                    color: NisColors.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequisitesSection(DonationCampaign campaign) {
    return Container(
      width: double.infinity,
      decoration: NisDecorations.card(borderRadius: 20),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.account_balance_outlined,
                  color: NisColors.secondary, size: 20),
              SizedBox(width: 8),
              Text(
                'Банковские реквизиты',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: NisColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SelectableText(
            campaign.bankRequisites!,
            style: const TextStyle(
              fontSize: 14,
              color: NisColors.textSecondary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportsSection(List<DonationReport> reports) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            'Отчёты прозрачности',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: NisColors.textPrimary,
            ),
          ),
        ),
        ...reports.map((report) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: NisDecorations.card(borderRadius: 16),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: NisColors.accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.receipt_long_outlined,
                        color: NisColors.accent, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          report.title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (report.description != null)
                          Text(
                            report.description!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: NisColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  Text(
                    formatTenge(report.amount),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: NisColors.accent,
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  void _showDonateSheet(BuildContext context, DonationCampaign campaign) {
    final amountController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Сумма пожертвования',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: NisColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Введите сумму в тенге',
                    suffixText: '\u20B8',
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Введите сумму';
                    }
                    final parsed =
                        int.tryParse(v.trim().replaceAll(' ', ''));
                    if (parsed == null || parsed <= 0) {
                      return 'Введите корректную сумму';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                Consumer(
                  builder: (context, ref, _) {
                    final submitting =
                        ref.watch(donationsProvider).isSubmitting;
                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: submitting
                            ? null
                            : () async {
                                if (!formKey.currentState!.validate()) return;
                                final amount = int.parse(amountController.text
                                    .trim()
                                    .replaceAll(' ', ''));
                                final ok = await ref
                                    .read(donationsProvider.notifier)
                                    .donate(
                                      campaignId: campaign.id,
                                      amount: amount,
                                    );
                                if (ctx.mounted) {
                                  Navigator.of(ctx).pop();
                                  if (ok) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content:
                                              Text('Спасибо за пожертвование!')),
                                    );
                                  }
                                }
                              },
                        child: submitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : const Text('Отправить'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
