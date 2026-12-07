import 'package:flutter/material.dart';

import '../data/patungan_repository.dart';
import '../models/order_item.dart';
import '../models/participant.dart';
import '../services/receipt_scanner_service.dart';
import '../theme/app_colors.dart';
import '../widgets/app_components.dart';

class ReceiptReviewScreen extends StatefulWidget {
  const ReceiptReviewScreen({
    super.key,
    required this.eventId,
    required this.eventName,
    required this.participants,
    required this.initialResult,
  });

  final int eventId;
  final String eventName;
  final List<Participant> participants;
  final ReceiptScanResult initialResult;

  @override
  State<ReceiptReviewScreen> createState() => _ReceiptReviewScreenState();
}

class _ReceiptReviewScreenState extends State<ReceiptReviewScreen> {
  late final List<_EditableScannedItem> _rows = widget.initialResult.items
      .map(
        (item) => _EditableScannedItem(
          name: item.name,
          price: item.price,
          people: item.people.isNotEmpty
              ? Set<String>.from(item.people)
              : widget.participants.map((p) => p.name).toSet(),
        ),
      )
      .toList();

  bool _saving = false;

  int get _totalPrice => _rows.fold(0, (sum, row) => sum + row.parsedPrice);

  @override
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  void _addEmptyRow() {
    setState(() {
      _rows.add(
        _EditableScannedItem(
          name: '',
          price: 0,
          people: widget.participants.map((p) => p.name).toSet(),
        ),
      );
    });
  }

  void _removeRow(int index) {
    setState(() {
      final removed = _rows.removeAt(index);
      removed.dispose();
    });
  }

  Future<void> _saveAll() async {
    if (_rows.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada item untuk disimpan.')),
      );
      return;
    }

    for (var i = 0; i < _rows.length; i++) {
      final row = _rows[i];
      if (row.nameController.text.trim().isEmpty ||
          row.parsedPrice <= 0 ||
          row.people.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Lengkapi nama, harga, dan minimal 1 pemesan pada item #${i + 1}.',
            ),
          ),
        );
        return;
      }
    }

    setState(() => _saving = true);
    try {
      for (final row in _rows) {
        await PatunganRepository.instance.addOrderItem(
          widget.eventId,
          OrderItem(
            name: row.nameController.text.trim(),
            price: row.parsedPrice,
            people: row.people.toList(),
          ),
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan pesanan: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final merchant = widget.initialResult.merchantName;
    final taxAmount = widget.initialResult.taxAmount;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: const Text(
          'Review Hasil Scan Struk',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: const BoxDecoration(
            color: AppColors.white,
            border: Border(top: BorderSide(color: AppColors.line)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Total ${_rows.length} item',
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ),
                  Text(
                    formatRupiah(_totalPrice),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              primaryButton(
                label: _saving
                    ? 'Menyimpan...'
                    : 'Simpan ke Daftar Pesanan (${_rows.length})',
                icon: Icons.check_circle_outline,
                onPressed: _saving ? null : _saveAll,
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          appPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.receipt_long,
                      color: AppColors.green,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        merchant ?? widget.eventName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    badge(
                      '${_rows.length} ITEM',
                      background: AppColors.greenPale,
                      foreground: AppColors.green,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Periksa nama & harga jika ada yang kurang pas, lalu pilih siapa saja yang memesan tiap menu.',
                  style: TextStyle(color: AppColors.muted, fontSize: 13),
                ),
                if (taxAmount != null && taxAmount > 0) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Info pajak/biaya di struk: ${formatRupiah(taxAmount)} (bisa diatur di Langkah 3: Kasir & Pajak)',
                    style: const TextStyle(
                      color: AppColors.green,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          ...List.generate(_rows.length, (index) {
            final row = _rows[index];
            final perPerson = row.people.isEmpty
                ? 0
                : (row.parsedPrice / row.people.length).round();

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: appPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        badge(
                          '#${index + 1}',
                          background: AppColors.bluePale,
                          foreground: AppColors.ink,
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Hapus item',
                          onPressed: () => _removeRow(index),
                          icon: const Icon(
                            Icons.delete_outline,
                            color: AppColors.red,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    const FieldLabel('Nama Pesanan'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: row.nameController,
                      decoration: inputDecoration(
                        hint: 'Nama makanan/minuman',
                        icon: Icons.restaurant_menu,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const FieldLabel('Harga Total Item (Rp)'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: row.priceController,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: inputDecoration(
                        hint: '25000',
                        prefixText: 'Rp  ',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Expanded(child: FieldLabel('Dipesan oleh:')),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              if (row.people.length ==
                                  widget.participants.length) {
                                row.people.clear();
                              } else {
                                row.people
                                  ..clear()
                                  ..addAll(
                                    widget.participants.map((p) => p.name),
                                  );
                              }
                            });
                          },
                          child: Text(
                            row.people.length == widget.participants.length
                                ? 'Kosongkan'
                                : 'Pilih Semua',
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: widget.participants.map((participant) {
                        final selected = row.people.contains(participant.name);
                        return FilterChip(
                          label: Text(participant.name),
                          selected: selected,
                          selectedColor: AppColors.greenPale,
                          checkmarkColor: AppColors.green,
                          onSelected: (value) {
                            setState(() {
                              if (value) {
                                row.people.add(participant.name);
                              } else {
                                row.people.remove(participant.name);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      row.people.isEmpty
                          ? 'Pilih minimal 1 pemesan'
                          : 'Per orang: ${formatRupiah(perPerson)} (${row.people.length} orang)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: row.people.isEmpty
                            ? AppColors.red
                            : AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          OutlinedButton.icon(
            onPressed: _addEmptyRow,
            icon: const Icon(Icons.add),
            label: const Text('Tambah Item Manual'),
          ),
        ],
      ),
    );
  }
}

class _EditableScannedItem {
  _EditableScannedItem({
    required String name,
    required int price,
    required this.people,
  }) : nameController = TextEditingController(text: name),
       priceController = TextEditingController(
         text: price > 0 ? price.toString() : '',
       );

  final TextEditingController nameController;
  final TextEditingController priceController;
  final Set<String> people;

  int get parsedPrice =>
      int.tryParse(priceController.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
      0;

  void dispose() {
    nameController.dispose();
    priceController.dispose();
  }
}
