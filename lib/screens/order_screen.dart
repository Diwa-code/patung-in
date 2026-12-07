import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/patungan_repository.dart';
import '../models/order_item.dart';
import '../models/participant.dart';
import '../services/receipt_scanner_service.dart';
import '../theme/app_colors.dart';
import '../widgets/app_components.dart';
import 'cashier_screen.dart';
import 'receipt_review_screen.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({
    super.key,
    required this.eventId,
    required this.eventName,
    required this.participants,
  });

  final int eventId;
  final String eventName;
  final List<Participant> participants;

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _imagePicker = ImagePicker();
  late final Set<String> _selectedPeople = widget.participants
      .map((participant) => participant.name)
      .toSet();
  List<OrderItem> _items = [];
  bool _loading = true;
  bool _scanning = false;

  int get _subtotal => _items.fold(0, (total, item) => total + item.price);
  int get _enteredPrice =>
      int.tryParse(_priceController.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
      0;
  int get _estimatedShare =>
      _selectedPeople.isEmpty ? 0 : _enteredPrice ~/ _selectedPeople.length;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    try {
      final items = await PatunganRepository.instance.getOrderItems(
        widget.eventId,
      );
      if (mounted) setState(() => _items = items);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Menu acara tidak dapat dimuat: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _addMenu() async {
    final name = _nameController.text.trim();
    final price = int.tryParse(
      _priceController.text.replaceAll(RegExp(r'[^0-9]'), ''),
    );
    if (name.isEmpty ||
        price == null ||
        price <= 0 ||
        _selectedPeople.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi nama, harga, dan pilih minimal satu peserta.'),
        ),
      );
      return;
    }
    try {
      await PatunganRepository.instance.addOrderItem(
        widget.eventId,
        OrderItem(name: name, price: price, people: _selectedPeople.toList()),
      );
      final items = await PatunganRepository.instance.getOrderItems(
        widget.eventId,
      );
      if (!mounted) return;
      setState(() {
        _items = items;
        _nameController.clear();
        _priceController.clear();
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Menu tidak dapat disimpan: $error')),
        );
      }
    }
  }

  Future<void> _removeItem(OrderItem item) async {
    if (item.id == null) return;
    try {
      await PatunganRepository.instance.removeOrderItem(item.id!);
      if (mounted) setState(() => _items.remove(item));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Menu tidak dapat dihapus: $error')),
        );
      }
    }
  }

  Future<void> _showScanOptions() async {
    if (_scanning) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Scan Struk Otomatis',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Ambil foto struk agar sistem otomatis membaca daftar pesanan.',
                  style: TextStyle(color: AppColors.muted, fontSize: 13),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.camera_alt, color: AppColors.green),
                  title: const Text('Ambil Foto Struk (Kamera)'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _scanFromSource(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.green,
                  ),
                  title: const Text('Pilih Foto dari Galeri'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _scanFromSource(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.auto_awesome_outlined,
                    color: AppColors.ink,
                  ),
                  title: const Text('Coba Contoh Hasil Scan (Demo)'),
                  subtitle: const Text(
                    'Preview alur review & pengelompokan peserta',
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _openReceiptReview(
                      ReceiptScannerService.sampleDemoResult(),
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

  Future<void> _scanFromSource(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (picked == null) return;

      if (!mounted) return;
      setState(() => _scanning = true);

      final bytes = await picked.readAsBytes();
      final lowerPath = picked.path.toLowerCase();
      final mimeType = lowerPath.endsWith('.png')
          ? 'image/png'
          : lowerPath.endsWith('.webp')
          ? 'image/webp'
          : 'image/jpeg';

      final result = await ReceiptScannerService.instance.scanReceipt(
        imageBytes: bytes,
        mimeType: mimeType,
      );
      if (!mounted) return;
      setState(() => _scanning = false);
      await _openReceiptReview(result);
    } on ReceiptScanException catch (error) {
      if (!mounted) return;
      setState(() => _scanning = false);
      if (error.isUnconfigured) {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Backend Belum Terhubung'),
            content: const Text(
              'Foto struk sudah berhasil dipilih, tetapi endpoint backend '
              '(${ReceiptScannerService.scanRoute}) belum dikonfigurasi.\n\n'
              'Jalankan app dengan --dart-define=RECEIPT_API_URL=https://... '
              'atau coba Contoh Hasil Scan untuk melihat alur pengelompokan.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Tutup'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  _openReceiptReview(ReceiptScannerService.sampleDemoResult());
                },
                child: const Text('Coba Contoh Demo'),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _scanning = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memproses foto: $error')));
    }
  }

  Future<void> _openReceiptReview(ReceiptScanResult result) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ReceiptReviewScreen(
          eventId: widget.eventId,
          eventName: widget.eventName,
          participants: widget.participants,
          initialResult: result,
        ),
      ),
    );
    if (saved == true && mounted) {
      setState(() => _loading = true);
      await _loadItems();
    }
  }

  Future<void> _openCashier() async {
    try {
      final payments = await PatunganRepository.instance.getPayments(
        widget.eventId,
      );
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CashierScreen(
            eventId: widget.eventId,
            eventName: widget.eventName,
            participants: widget.participants,
            initialPayments: payments,
            items: List.of(_items),
            subtotal: _subtotal,
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Data pembayaran tidak dapat dimuat: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WorkflowFrame(
      step: 2,
      title: 'Langkah 2: Daftar Pesanan',
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Subtotal Menu',
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    formatRupiah(_subtotal),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          primaryButton(
            label: 'Lanjut ke Kasir & Pajak',
            icon: Icons.arrow_forward,
            onPressed: _items.isEmpty ? null : _openCashier,
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: [
          if (_loading) const LinearProgressIndicator(),
          eventBanner(widget.eventName, widget.participants.length),
          const SizedBox(height: 12),
          appPanel(
            child: Row(
              children: [
                const Icon(
                  Icons.document_scanner_outlined,
                  color: AppColors.green,
                  size: 26,
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Scan Struk Otomatis',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Foto struk untuk langsung mengisi daftar pesanan.',
                        style: TextStyle(color: AppColors.muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: _scanning ? null : _showScanOptions,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: AppColors.white,
                  ),
                  icon: _scanning
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      : const Icon(Icons.camera_alt_outlined, size: 18),
                  label: Text(_scanning ? 'Membaca...' : 'Scan Struk'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          appPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                sectionHeading(
                  'Tambah Menu Baru',
                  trailing: badge(
                    'INPUT CEPAT',
                    background: AppColors.greenPale,
                    foreground: AppColors.green,
                  ),
                ),
                const SizedBox(height: 16),
                const FieldLabel('Nama Makanan / Minuman'),
                const SizedBox(height: 6),
                TextField(
                  controller: _nameController,
                  decoration: inputDecoration(
                    hint: 'Contoh: Ayam Bakar Madu',
                    icon: Icons.restaurant,
                  ),
                ),
                const SizedBox(height: 12),
                const FieldLabel('Harga Menu (Rp)'),
                const SizedBox(height: 6),
                TextField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: inputDecoration(
                    hint: '30.000',
                    prefixText: 'Rp  ',
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Expanded(child: FieldLabel('Dibagi ke siapa saja?')),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          if (_selectedPeople.length ==
                              widget.participants.length) {
                            _selectedPeople.clear();
                          } else {
                            _selectedPeople
                              ..clear()
                              ..addAll(
                                widget.participants.map(
                                  (person) => person.name,
                                ),
                              );
                          }
                        });
                      },
                      icon: const Icon(Icons.done_all, size: 16),
                      label: const Text('Pilih Semua'),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: widget.participants.map((person) {
                    final selected = _selectedPeople.contains(person.name);
                    return FilterChip(
                      label: Text(person.name),
                      avatar: avatar(
                        person.name,
                        size: 28,
                        color: selected ? AppColors.white : AppColors.blue,
                      ),
                      selected: selected,
                      onSelected: (value) => setState(() {
                        value
                            ? _selectedPeople.add(person.name)
                            : _selectedPeople.remove(person.name);
                      }),
                      showCheckmark: true,
                      checkmarkColor: AppColors.green,
                      backgroundColor: AppColors.bluePale,
                      selectedColor: AppColors.green,
                      labelStyle: TextStyle(
                        color: selected ? AppColors.white : AppColors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.greenPale,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calculate_outlined,
                        color: AppColors.green,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(child: Text('Beban patungan per orang:')),
                      Text(
                        '${formatRupiah(_estimatedShare)} / org',
                        style: const TextStyle(
                          color: AppColors.green,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                primaryButton(
                  label: 'Simpan Menu ke Tagihan',
                  icon: Icons.add_circle_outline,
                  onPressed: _addMenu,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          sectionHeading(
            'Menu yang Dipesan',
            trailing: badge(
              '${_items.length} Item',
              background: AppColors.blue,
              foreground: AppColors.muted,
            ),
          ),
          const SizedBox(height: 10),
          if (!_loading && _items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Belum ada menu. Tambahkan pesanan untuk memulai.',
                textAlign: TextAlign.center,
              ),
            ),
          for (final item in _items)
            _menuCard(item, onRemove: () => _removeItem(item)),
        ],
      ),
    );
  }

  Widget _menuCard(OrderItem item, {required VoidCallback onRemove}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.bluePale,
                  child: Icon(
                    item.name.toLowerCase().contains('kopi')
                        ? Icons.coffee
                        : Icons.restaurant,
                    color: AppColors.green,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        item.private
                            ? 'Dipesan khusus untuk ${item.people.first}'
                            : 'Dibagi rata bersama ${item.people.length} teman',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatRupiah(item.price),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${formatRupiah(item.perPerson)} / org',
                      style: const TextStyle(
                        color: AppColors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            color: AppColors.bluePale,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    item.people.join(', '),
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Edit menu: ${item.name}')),
                    );
                  },
                  icon: const Icon(Icons.edit_outlined, size: 19),
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline, size: 19),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
