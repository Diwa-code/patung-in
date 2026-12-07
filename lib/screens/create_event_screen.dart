import 'package:flutter/material.dart';

import '../data/patungan_repository.dart';
import '../models/participant.dart';
import '../theme/app_colors.dart';
import '../widgets/app_components.dart';
import 'order_screen.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _eventController = TextEditingController(text: '');
  final _participantController = TextEditingController();
  final List<Participant> _participants = [
    const Participant('Kamu', host: true, description: 'Pembuat acara'),
  ];
  bool _saving = false;

  @override
  void dispose() {
    _eventController.dispose();
    _participantController.dispose();
    super.dispose();
  }

  void _addParticipant(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty ||
        _participants.any(
          (person) => person.name.toLowerCase() == trimmed.toLowerCase(),
        )) {
      return;
    }
    setState(() {
      _participants.add(Participant(trimmed));
      _participantController.clear();
    });
  }

  Future<void> _continue() async {
    if (_saving) return;
    final eventName = _eventController.text.trim();
    if (eventName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan nama acara terlebih dahulu.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final eventId = await PatunganRepository.instance.createEvent(
        name: eventName,
        participants: List.of(_participants),
      );
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => OrderScreen(
            eventId: eventId,
            eventName: eventName,
            participants: List.of(_participants),
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Acara tidak dapat disimpan: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WorkflowFrame(
      step: 1,
      title: 'Langkah 1: Tambah Peserta',
      footer: Column(
        children: [
          Text(
            '${_participants.length} orang akan membagi tagihan',
            style: const TextStyle(
              color: AppColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          primaryButton(
            label: 'Lanjut ke Pesanan',
            icon: Icons.arrow_forward,
            onPressed: _participants.length >= 2 && !_saving ? _continue : null,
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
        children: [
          const ScreenIntro(
            icon: Icons.receipt_long,
            title: 'Buat Acara Patungan',
            description:
                'Tentukan nama acara dan anggota yang ikut makan bersama.',
          ),
          const SizedBox(height: 18),
          appPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FieldLabel('Nama Acara / Resto'),
                const SizedBox(height: 8),
                TextField(
                  controller: _eventController,
                  decoration: inputDecoration(
                    hint: 'Contoh: Makan Malam Bareng',
                    icon: Icons.restaurant,
                    suffix: IconButton(
                      onPressed: _eventController.clear,
                      icon: const Icon(Icons.cancel_outlined),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          appPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.group_add_outlined,
                      color: AppColors.green,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Tambah Peserta Patungan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    badge(
                      'Min. 2 orang',
                      background: AppColors.blue,
                      foreground: AppColors.muted,
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                const Text(
                  'Minimal 2 orang untuk mulai membagi tagihan secara adil.',
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _participantController,
                        textInputAction: TextInputAction.done,
                        onSubmitted: _addParticipant,
                        decoration: inputDecoration(
                          hint: 'Ketik nama teman...',
                          icon: Icons.person_outline,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            _addParticipant(_participantController.text),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Tambah'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.green,
                          foregroundColor: AppColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          appPanel(
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.badge_outlined, color: AppColors.muted),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Daftar Teman',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    badge(
                      '${_participants.length} Peserta Terdaftar',
                      background: AppColors.greenLight,
                      foreground: AppColors.green,
                    ),
                  ],
                ),
                const Divider(height: 24, color: AppColors.line),
                for (final participant in _participants) ...[
                  ParticipantTile(
                    participant: participant,
                    onRemove: participant.host
                        ? null
                        : () =>
                              setState(() => _participants.remove(participant)),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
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
                    'Semua nama yang kamu masukkan di sini akan langsung muncul saat memilih siapa saja yang memesan makanan atau minuman di langkah berikutnya.',
                    style: TextStyle(height: 1.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
