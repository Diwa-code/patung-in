import 'package:flutter/material.dart';

import '../data/patungan_repository.dart';
import '../models/order_item.dart';
import '../models/participant.dart';
import '../theme/app_colors.dart';
import '../widgets/app_components.dart';
import 'settlement_screen.dart';

class CashierScreen extends StatefulWidget {
  const CashierScreen({
    super.key,
    required this.eventId,
    required this.eventName,
    required this.participants,
    required this.initialPayments,
    required this.items,
    required this.subtotal,
  });

  final int eventId;
  final String eventName;
  final List<Participant> participants;
  final Map<String, int> initialPayments;
  final List<OrderItem> items;
  final int subtotal;

  @override
  State<CashierScreen> createState() => _CashierScreenState();
}

class _CashierScreenState extends State<CashierScreen> {
  late final List<TextEditingController> _controllers = List.generate(
    widget.participants.length,
    (index) => TextEditingController(
      text: (widget.initialPayments[widget.participants[index].name] ?? 0)
          .toString(),
    ),
  );
  bool _saving = false;

  int get _tax => (widget.subtotal * 10 / 100).round();
  int get _serviceCharge => (widget.subtotal * 5 / 100).round();
  int get _total => widget.subtotal + _tax + _serviceCharge;
  int get _allocated => _controllers.fold(
    0,
    (sum, controller) =>
        sum +
        (int.tryParse(controller.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0),
  );

  Future<void> _continue() async {
    if (_allocated != _total || _saving) return;
    setState(() => _saving = true);
    try {
      final payments = {
        for (var index = 0; index < widget.participants.length; index++)
          widget.participants[index].name:
              int.tryParse(
                _controllers[index].text.replaceAll(RegExp(r'[^0-9]'), ''),
              ) ??
              0,
      };
      await PatunganRepository.instance.savePayments(widget.eventId, payments);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => SettlementScreen(
            eventName: widget.eventName,
            participants: widget.participants,
            items: widget.items,
            payments: payments,
            subtotal: widget.subtotal,
            total: _total,
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Pembayaran tidak dapat disimpan: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final balanced = _allocated == _total;
    return WorkflowFrame(
      step: 3,
      title: 'Langkah 3: Pembayaran Kasir',
      footer: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.circle, size: 10, color: AppColors.green),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${_controllers.where((controller) => (int.tryParse(controller.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0) > 0).length} orang menalangi tagihan',
                ),
              ),
              Text(
                'Total: ${formatRupiah(_total)}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          primaryButton(
            label: 'Lihat Rincian & Transfer',
            icon: Icons.arrow_forward,
            onPressed: _allocated == _total && !_saving ? _continue : null,
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: [
          const ScreenIntro(
            icon: Icons.receipt_long,
            title: 'Pembayaran di Kasir',
            description: 'Verifikasi total tagihan struk dan tentukan siapa yang menalangi di meja kasir.',
          ),
          const SizedBox(height: 16),
          appPanel(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    color: AppColors.bluePale,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.receipt_long, color: AppColors.green),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Rincian tagihan acara',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      badge(
                        widget.eventName,
                        background: AppColors.blue,
                        foreground: AppColors.muted,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _receiptRow(
                        'Subtotal Menu',
                        formatRupiah(widget.subtotal),
                      ),
                      _receiptRow('Pajak Resto (10%)', formatRupiah(_tax)),
                      _receiptRow(
                        'Service Charge (5%)',
                        formatRupiah(_serviceCharge),
                      ),
                      _receiptRow('Pembulatan Sistem', formatRupiah(0)),
                      const Divider(height: 22, color: AppColors.line),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.greenPale,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'TOTAL TAGIHAN KASIR',
                                    style: TextStyle(
                                      color: AppColors.green,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text('Wajib terbayar lunas'),
                                ],
                              ),
                            ),
                            Text(
                              formatRupiah(_total),
                              style: const TextStyle(
                                color: AppColors.green,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: balanced
                  ? const Color(0xFFD0F6E9)
                  : const Color(0xFFFFF1D6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(
                  balanced ? Icons.check_circle : Icons.info_outline,
                  color: AppColors.green,
                  size: 28,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        balanced
                            ? 'Status: Lunas di Kasir'
                            : 'Status: Periksa Pembayaran',
                        style: const TextStyle(
                          color: AppColors.green,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Total terbayar ${formatRupiah(_allocated)} dari tagihan ${formatRupiah(_total)}.',
                      ),
                      const SizedBox(height: 7),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: (_allocated / _total).clamp(0, 1),
                          minHeight: 7,
                          color: AppColors.green,
                          backgroundColor: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          sectionHeading(
            'Siapa yang membayar di kasir?',
            trailing: Text(
              '${widget.participants.length} Peserta',
              style: const TextStyle(color: AppColors.green),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Masukkan nominal yang ditalangi/dibayar masing-masing orang. Anda dapat membagi talangan jika kasir split-bill:',
          ),
          const SizedBox(height: 10),
          for (var index = 0; index < widget.participants.length; index++)
            _payerCard(index),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.bluePale,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_outline, color: AppColors.green),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Tips Nyaman: Orang yang membayar di kasir nantinya akan otomatis dikreditkan dan menerima uang transfer dari anggota lain di langkah Pelunasan.',
                    style: TextStyle(height: 1.45),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _receiptRow(String label, String amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            amount,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _payerCard(int index) {
    final participant = widget.participants[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              avatar(
                participant.name,
                size: 40,
                color: index == 0 ? AppColors.green : AppColors.blue,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      participant.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text('Pembayaran yang dicatat'),
                  ],
                ),
              ),
              TextButton(
                onPressed: () {
                  final currentAmount =
                      int.tryParse(
                        _controllers[index].text.replaceAll(
                          RegExp(r'[^0-9]'),
                          '',
                        ),
                      ) ??
                      0;
                  setState(() {
                    _controllers[index].text =
                        (_total - _allocated + currentAmount).toString();
                  });
                },
                style: TextButton.styleFrom(backgroundColor: AppColors.blue),
                child: const Text('Isi sisa'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _controllers[index],
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: inputDecoration(hint: '0', prefixText: 'Rp  '),
          ),
        ],
      ),
    );
  }
}
