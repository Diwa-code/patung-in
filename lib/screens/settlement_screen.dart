import 'package:flutter/material.dart';

import '../models/order_item.dart';
import '../models/participant.dart';
import '../theme/app_colors.dart';
import '../widgets/app_components.dart';

class SettlementScreen extends StatelessWidget {
  const SettlementScreen({
    super.key,
    required this.eventName,
    required this.participants,
    required this.items,
    required this.payments,
    required this.subtotal,
    required this.total,
  });

  final String eventName;
  final List<Participant> participants;
  final List<OrderItem> items;
  final Map<String, int> payments;
  final int subtotal;
  final int total;

  @override
  Widget build(BuildContext context) {
    final menuShares = _menuShares();
    final taxShares = _allocateFee((subtotal * 10 / 100).round(), menuShares);
    final serviceShares = _allocateFee(
      (subtotal * 5 / 100).round(),
      menuShares,
    );
    final balances = {
      for (final participant in participants)
        participant.name:
            (payments[participant.name] ?? 0) -
            (menuShares[participant.name] ?? 0) -
            (taxShares[participant.name] ?? 0) -
            (serviceShares[participant.name] ?? 0),
    };
    final transfers = _calculateTransfers(balances);
    return WorkflowFrame(
      step: 4,
      title: 'Langkah 4: Rincian & Pelunasan',
      footer: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => copyValue(
                context,
                'Ringkasan Patungan: $eventName, ${formatRupiah(total)}',
              ),
              icon: const Icon(Icons.copy_outlined),
              label: const Text('Salin Teks'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                foregroundColor: AppColors.ink,
                backgroundColor: AppColors.blue,
                side: BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: primaryButton(
              label: 'Bagikan Rincian',
              icon: Icons.share_outlined,
              onPressed: () => copyValue(
                context,
                'Ringkasan Patungan: $eventName, ${formatRupiah(total)}',
              ),
              compact: true,
            ),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
        children: [
          Row(
            children: [
              badge(
                'RINCIAN',
                background: AppColors.greenLight,
                foreground: AppColors.green,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Patungan $eventName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Rincian & Pelunasan',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const Text(
            'Pembayaran kasir telah dicatat. Berikut pembagian biaya dan transfer antar peserta.',
          ),
          const SizedBox(height: 16),
          appPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.swap_horiz, color: AppColors.green),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Transfer yang diperlukan',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    badge(
                      '${transfers.length} Transfer',
                      background: AppColors.blue,
                      foreground: AppColors.ink,
                    ),
                  ],
                ),
                const Text(
                  'Transfer eksternal dilakukan melalui bank atau dompet digital pilihanmu.',
                ),
                const SizedBox(height: 12),
                if (transfers.isEmpty)
                  const Text('Tidak ada transfer tambahan yang diperlukan.'),
                for (final transfer in transfers)
                  _transferCard(
                    context,
                    payer: transfer.payer,
                    receiver: transfer.receiver,
                    amount: transfer.amount,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          sectionHeading(
            'Rincian Tiap Orang',
            trailing: Text(
              '${participants.length} Peserta',
              style: const TextStyle(color: AppColors.muted),
            ),
          ),
          const SizedBox(height: 10),
          for (var index = 0; index < participants.length; index++)
            _settlementPersonCard(
              context,
              participant: participants[index],
              menuSubtotal: menuShares[participants[index].name] ?? 0,
              tax: taxShares[participants[index].name] ?? 0,
              service: serviceShares[participants[index].name] ?? 0,
              due:
                  (menuShares[participants[index].name] ?? 0) +
                  (taxShares[participants[index].name] ?? 0) +
                  (serviceShares[participants[index].name] ?? 0),
              paid: payments[participants[index].name] ?? 0,
              balance: balances[participants[index].name] ?? 0,
            ),
        ],
      ),
    );
  }

  Widget _transferCard(
    BuildContext context, {
    required String payer,
    required String receiver,
    required int amount,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bluePale,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Column(
                children: [
                  avatar(payer, size: 38, color: AppColors.redPale),
                  const SizedBox(height: 3),
                  Text(payer, style: const TextStyle(fontSize: 12)),
                ],
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Column(
                  children: [
                    Divider(color: Color(0xFF9BC8B7), thickness: 2),
                    Icon(Icons.arrow_forward, color: AppColors.green, size: 18),
                    Text(
                      'TRANSFER',
                      style: TextStyle(
                        color: AppColors.green,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                children: [
                  avatar(receiver, size: 38, color: AppColors.greenLight),
                  const SizedBox(height: 3),
                  Text(receiver, style: const TextStyle(fontSize: 12)),
                ],
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'WAJIB BAYAR',
                    style: TextStyle(
                      color: AppColors.red,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    formatRupiah(amount),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Transfer manual',
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
              TextButton.icon(
                onPressed: () => copyValue(context, amount.toString()),
                icon: const Icon(Icons.copy_outlined, size: 16),
                label: const Text('Nominal'),
                style: TextButton.styleFrom(backgroundColor: AppColors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _settlementPersonCard(
    BuildContext context, {
    required Participant participant,
    required int menuSubtotal,
    required int tax,
    required int service,
    required int due,
    required int paid,
    required int balance,
  }) {
    final isCreditor = balance > 0;
    final isBalanced = balance == 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              avatar(
                participant.name,
                size: 42,
                color: isBalanced || isCreditor
                    ? AppColors.greenLight
                    : AppColors.redPale,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      participant.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    Text(participant.host ? 'Pembuat acara' : 'Peserta'),
                  ],
                ),
              ),
              badge(
                isBalanced
                    ? 'Lunas'
                    : '${isCreditor ? '+' : '-'}${formatRupiah(balance.abs())}',
                background: isBalanced || isCreditor
                    ? AppColors.greenLight
                    : AppColors.redPale,
                foreground: isBalanced || isCreditor
                    ? AppColors.green
                    : AppColors.red,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.bluePale,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _miniReceiptRow('Bagian menu', formatRupiah(menuSubtotal)),
                _miniReceiptRow('Pajak Resto (10%)', formatRupiah(tax)),
                _miniReceiptRow('Biaya Layanan (5%)', formatRupiah(service)),
                const Divider(color: AppColors.blue, height: 16),
                _miniReceiptRow(
                  'Total tanggungan',
                  formatRupiah(due),
                  bold: true,
                ),
                _miniReceiptRow('Dibayar di kasir', formatRupiah(paid)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.bluePale,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              isBalanced
                  ? 'Pembayaran dan tanggungan sudah seimbang.'
                  : isCreditor
                  ? 'Berhak menerima ${formatRupiah(balance)} dari peserta lain.'
                  : 'Perlu membayar ${formatRupiah(balance.abs())} kepada peserta lain.',
              style: TextStyle(
                color: isBalanced || isCreditor
                    ? AppColors.green
                    : AppColors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniReceiptRow(String label, String value, {bool bold = false}) {
    final style = TextStyle(
      color: AppColors.ink,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }

  Map<String, int> _menuShares() {
    final shares = {for (final person in participants) person.name: 0};
    for (final item in items) {
      final people = item.people.where(shares.containsKey).toList();
      if (people.isEmpty) continue;
      final baseShare = item.price ~/ people.length;
      final remainder = item.price % people.length;
      for (var index = 0; index < people.length; index++) {
        shares[people[index]] =
            shares[people[index]]! + baseShare + (index < remainder ? 1 : 0);
      }
    }
    return shares;
  }

  Map<String, int> _allocateFee(int fee, Map<String, int> weights) {
    final totalWeight = weights.values.fold<int>(
      0,
      (sum, amount) => sum + amount,
    );
    final shares = {for (final name in weights.keys) name: 0};
    if (fee == 0 || totalWeight == 0) return shares;

    for (final entry in weights.entries) {
      shares[entry.key] = fee * entry.value ~/ totalWeight;
    }
    var remainder =
        fee - shares.values.fold<int>(0, (sum, amount) => sum + amount);
    for (final name in weights.keys) {
      if (weights[name] == 0) continue;
      if (remainder == 0) break;
      shares[name] = shares[name]! + 1;
      remainder--;
    }
    return shares;
  }

  List<_Transfer> _calculateTransfers(Map<String, int> balances) {
    final debtors = balances.entries
        .where((entry) => entry.value < 0)
        .map((entry) => MapEntry(entry.key, -entry.value))
        .toList();
    final creditors = balances.entries
        .where((entry) => entry.value > 0)
        .toList();
    final transfers = <_Transfer>[];
    var debtorIndex = 0;
    var creditorIndex = 0;

    while (debtorIndex < debtors.length && creditorIndex < creditors.length) {
      final amount = debtors[debtorIndex].value < creditors[creditorIndex].value
          ? debtors[debtorIndex].value
          : creditors[creditorIndex].value;
      transfers.add(
        _Transfer(
          payer: debtors[debtorIndex].key,
          receiver: creditors[creditorIndex].key,
          amount: amount,
        ),
      );
      debtors[debtorIndex] = MapEntry(
        debtors[debtorIndex].key,
        debtors[debtorIndex].value - amount,
      );
      creditors[creditorIndex] = MapEntry(
        creditors[creditorIndex].key,
        creditors[creditorIndex].value - amount,
      );
      if (debtors[debtorIndex].value == 0) debtorIndex++;
      if (creditors[creditorIndex].value == 0) creditorIndex++;
    }
    return transfers;
  }
}

class _Transfer {
  const _Transfer({
    required this.payer,
    required this.receiver,
    required this.amount,
  });

  final String payer;
  final String receiver;
  final int amount;
}
