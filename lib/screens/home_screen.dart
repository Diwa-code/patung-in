import 'package:flutter/material.dart';

import '../data/patungan_repository.dart';
import '../models/event_summary.dart';
import '../theme/app_colors.dart';
import '../widgets/app_components.dart';
import 'create_event_screen.dart';
import 'order_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _historyFilter = 'Semua';
  int _selectedTab = 0;
  late Future<List<EventSummary>> _events;

  @override
  void initState() {
    super.initState();
    _reloadEvents();
  }

  void _reloadEvents() {
    _events = PatunganRepository.instance.getEvents();
  }

  Future<void> _openCreateFlow() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const CreateEventScreen()));
    if (mounted) setState(_reloadEvents);
  }

  Future<void> _resumeEvent(EventSummary event) async {
    try {
      final participants = await PatunganRepository.instance.getParticipants(
        event.id,
      );
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => OrderScreen(
            eventId: event.id,
            eventName: event.name,
            participants: participants,
          ),
        ),
      );
      if (mounted) setState(_reloadEvents);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Acara tidak dapat dibuka: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _homeHeader(),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: FutureBuilder<List<EventSummary>>(
                    future: _events,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              'Data lokal tidak dapat dimuat: ${snapshot.error}',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return _homeContent(snapshot.data!);
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _bottomNavigation(),
    );
  }

  Widget _homeContent(List<EventSummary> events) {
    final visibleEvents = events.where((event) {
      return switch (_historyFilter) {
        'Selesai' => event.isPaid,
        'Berjalan' => !event.isPaid,
        _ => true,
      };
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
      children: [
        _cashSummary(events),
        const SizedBox(height: 14),
        _startSharingCard(),
        const SizedBox(height: 18),
        sectionHeading(
          'Acara Tersimpan',
          trailing: Text(
            '${events.length} acara',
            style: const TextStyle(color: AppColors.muted),
          ),
        ),
        const SizedBox(height: 8),
        if (events.isEmpty)
          _emptyEvents()
        else ...[
          Row(
            children: [
              for (final filter in ['Semua', 'Berjalan', 'Selesai'])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: _historyFilter == filter,
                    onSelected: (_) => setState(() => _historyFilter = filter),
                    showCheckmark: false,
                    backgroundColor: AppColors.bluePale,
                    selectedColor: AppColors.green,
                    labelStyle: TextStyle(
                      color: _historyFilter == filter
                          ? AppColors.white
                          : AppColors.ink,
                    ),
                    side: BorderSide.none,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (visibleEvents.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Belum ada acara dengan status ini.',
                textAlign: TextAlign.center,
              ),
            ),
          for (final event in visibleEvents)
            _eventCard(event, onTap: () => _resumeEvent(event)),
        ],
        const SizedBox(height: 8),
        _tipCard(),
      ],
    );
  }

  Widget _homeHeader() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: .97),
        border: Border(
          bottom: BorderSide(color: AppColors.line.withValues(alpha: .6)),
        ),
      ),
      child: Row(
        children: [
          avatar('Kamu', size: 40, color: AppColors.green),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, Selamat Datang',
                  style: TextStyle(color: AppColors.muted, fontSize: 14),
                ),
                Text(
                  'Pengguna',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _notice('Belum ada notifikasi baru'),
            tooltip: 'Notifikasi',
            icon: const Icon(Icons.notifications_none, color: AppColors.ink),
          ),
        ],
      ),
    );
  }

  Widget _cashSummary(List<EventSummary> events) {
    final unpaid = events.fold<int>(
      0,
      (sum, event) =>
          sum + (event.total - event.paidAmount).clamp(0, event.total),
    );
    final recorded = events.fold<int>(
      0,
      (sum, event) => sum + event.paidAmount,
    );
    return appPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                size: 19,
                color: AppColors.green,
              ),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'RINGKASAN PENYIMPANAN LOKAL',
                  style: TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ),
              badge(
                '${events.length} acara',
                background: AppColors.greenLight,
                foreground: AppColors.green,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _balanceTile(
                  title: 'Sisa tagihan kasir',
                  amount: formatRupiah(unpaid),
                  icon: Icons.hourglass_bottom,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _balanceTile(
                  title: 'Terbayar di kasir',
                  amount: formatRupiah(recorded),
                  icon: Icons.check_circle_outline,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _balanceTile({
    required String title,
    required String amount,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.bluePale,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.green),
          const SizedBox(height: 5),
          Text(title, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 3),
          Text(amount, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _startSharingCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.green,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'MULAI BERBAGI',
            style: TextStyle(color: AppColors.greenLight, fontSize: 14),
          ),
          const SizedBox(height: 4),
          const Text(
            'Buat Acara Patungan',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Simpan peserta, menu, dan catatan pembayaran di perangkat ini.',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 15,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: _openCreateFlow,
              icon: const Icon(Icons.add, size: 19),
              label: const Text('Acara Patungan Baru'),
              style: ElevatedButton.styleFrom(
                foregroundColor: AppColors.green,
                backgroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyEvents() {
    return appPanel(
      child: const Column(
        children: [
          Icon(Icons.receipt_long_outlined, color: AppColors.muted, size: 32),
          SizedBox(height: 8),
          Text(
            'Belum ada acara tersimpan.',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 4),
          Text(
            'Buat acara baru untuk mulai memasukkan peserta dan menu.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _eventCard(EventSummary event, {required VoidCallback onTap}) {
    final progress = event.total == 0
        ? 0.0
        : (event.paidAmount / event.total).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        event.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 8),
                    badge(
                      event.isPaid ? 'Lunas di kasir' : 'Berjalan',
                      background: event.isPaid
                          ? AppColors.greenLight
                          : AppColors.blue,
                      foreground: AppColors.green,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${_formatDate(event.createdAt)} · ${event.participantCount} peserta · ${event.itemCount} menu',
                  style: const TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 7,
                          color: AppColors.green,
                          backgroundColor: AppColors.blue,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${formatRupiah(event.paidAmount)} / ${formatRupiah(event.total)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day/$month/${local.year}';
  }

  Widget _tipCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bluePale,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: AppColors.green),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Catatan pembayaran disimpan secara lokal. Transfer atau pembayaran QRIS tetap dilakukan melalui aplikasi bank/e-wallet.',
              style: TextStyle(height: 1.5, color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomNavigation() {
    const labels = ['Beranda', 'Riwayat', 'Akun'];
    const icons = [Icons.home_outlined, Icons.history, Icons.person_outline];
    return SafeArea(
      top: false,
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.line.withValues(alpha: .7)),
          ),
        ),
        child: Row(
          children: List.generate(labels.length, (index) {
            final selected = _selectedTab == index;
            return Expanded(
              child: InkWell(
                onTap: () {
                  setState(() => _selectedTab = index);
                  if (index != 0) {
                    _notice('${labels[index]} akan segera tersedia');
                  }
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icons[index],
                      color: selected ? AppColors.green : AppColors.muted,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      labels[index],
                      style: TextStyle(
                        color: selected ? AppColors.green : AppColors.muted,
                        fontSize: 12,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  void _notice(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }
}
