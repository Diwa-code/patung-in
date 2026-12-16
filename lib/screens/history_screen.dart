import 'package:flutter/material.dart';

import '../data/patungan_repository.dart';
import '../models/event_summary.dart';
import '../theme/app_colors.dart';
import '../widgets/app_components.dart';
import 'create_event_screen.dart';
import 'order_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filter = 'Semua';
  final Set<int> _deletingEventIds = {};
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
      if (mounted) _notice('Acara tidak dapat dibuka: $error');
    }
  }

  Future<void> _deleteEvent(EventSummary event) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus riwayat?'),
        content: Text(
          '“${event.name}” dan semua data peserta, menu, serta pembayarannya akan dihapus dari perangkat ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) return;

    setState(() => _deletingEventIds.add(event.id));
    try {
      await PatunganRepository.instance.deleteEvent(event.id);
      if (!mounted) return;
      setState(() {
        _deletingEventIds.remove(event.id);
        _reloadEvents();
      });
      _notice('Riwayat “${event.name}” berhasil dihapus.');
    } catch (error) {
      if (!mounted) return;
      setState(() => _deletingEventIds.remove(event.id));
      _notice('Riwayat tidak dapat dihapus: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _header(),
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
                              'Riwayat tidak dapat dimuat: ${snapshot.error}',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }
                      if (!snapshot.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }
                      return _historyContent(snapshot.data!);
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

  Widget _header() {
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
                  'Semua catatan patungan',
                  style: TextStyle(color: AppColors.muted, fontSize: 13),
                ),
                Text(
                  'Riwayat Patungan',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.history, color: AppColors.green),
        ],
      ),
    );
  }

  Widget _historyContent(List<EventSummary> events) {
    final visibleEvents = events.where((event) {
      return switch (_filter) {
        'Selesai' => event.isPaid,
        'Berjalan' => !event.isPaid,
        _ => true,
      };
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      children: [
        appPanel(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.greenPale,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(Icons.receipt_long, color: AppColors.green),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Semua acara patungan',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 2),
                    Text('Tersimpan di perangkat ini'),
                  ],
                ),
              ),
              badge(
                '${events.length} acara',
                background: AppColors.greenLight,
                foreground: AppColors.green,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (events.isEmpty)
          _emptyHistory()
        else ...[
          Row(
            children: [
              for (final filter in ['Semua', 'Berjalan', 'Selesai'])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: _filter == filter,
                    onSelected: (_) => setState(() => _filter = filter),
                    showCheckmark: false,
                    backgroundColor: AppColors.bluePale,
                    selectedColor: AppColors.green,
                    labelStyle: TextStyle(
                      color: _filter == filter
                          ? AppColors.white
                          : AppColors.ink,
                    ),
                    side: BorderSide.none,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (visibleEvents.isEmpty)
            appPanel(
              child: const Text(
                'Belum ada riwayat dengan status ini.',
                textAlign: TextAlign.center,
              ),
            )
          else
            for (final event in visibleEvents) _eventCard(event),
        ],
      ],
    );
  }

  Widget _emptyHistory() {
    return appPanel(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: Column(
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            color: AppColors.green,
            size: 38,
          ),
          const SizedBox(height: 10),
          const Text(
            'Belum ada riwayat',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Acara patungan yang kamu buat akan muncul di sini.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          primaryButton(
            label: 'Buat acara patungan',
            icon: Icons.add,
            onPressed: _openCreateFlow,
            compact: true,
          ),
        ],
      ),
    );
  }

  Widget _eventCard(EventSummary event) {
    final progress = event.total == 0
        ? 0.0
        : (event.paidAmount / event.total).clamp(0.0, 1.0);
    final deleting = _deletingEventIds.contains(event.id);
    final borderRadius = BorderRadius.circular(16);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.white,
        borderRadius: borderRadius,
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => _resumeEvent(event),
                borderRadius: borderRadius,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(13, 13, 8, 13),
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
                              style: const TextStyle(
                                color: AppColors.ink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 13,
                        ),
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
                            style: const TextStyle(fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: deleting ? null : () => _deleteEvent(event),
              tooltip: 'Hapus riwayat ${event.name}',
              icon: deleting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.delete_outline, color: AppColors.red),
            ),
          ],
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
            final selected = index == 1;
            return Expanded(
              child: InkWell(
                onTap: () {
                  if (index == 0) {
                    Navigator.of(context).maybePop();
                  } else if (index == 2) {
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
