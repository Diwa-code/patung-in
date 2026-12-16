import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/participant.dart';
import '../theme/app_colors.dart';

String formatRupiah(int amount) {
  final digits = amount.abs().toString();
  final grouped = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) {
      grouped.write('.');
    }
    grouped.write(digits[index]);
  }
  return '${amount < 0 ? '- ' : ''}Rp ${grouped.toString()}';
}

Widget appPanel({
  required Widget child,
  EdgeInsets padding = const EdgeInsets.all(16),
}) {
  return Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.line.withValues(alpha: .8)),
    ),
    child: child,
  );
}

Widget sectionHeading(String text, {Widget? trailing}) {
  return Row(
    children: [
      Expanded(
        child: Text(
          text,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
        ),
      ),
      ?trailing,
    ],
  );
}

Widget badge(
  String label, {
  required Color background,
  required Color foreground,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(30),
    ),
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: foreground,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

Widget avatar(String name, {double size = 40, Color? color}) {
  return CircleAvatar(
    radius: size / 2,
    backgroundColor: color ?? AppColors.blue,
    foregroundColor: color == AppColors.green ? AppColors.white : AppColors.ink,
    child: Text(
      name.isEmpty ? '?' : name.substring(0, 1).toUpperCase(),
      style: TextStyle(fontSize: size * .42, fontWeight: FontWeight.w700),
    ),
  );
}

Widget primaryButton({
  required String label,
  required VoidCallback? onPressed,
  IconData? icon,
  bool compact = false,
}) {
  return SizedBox(
    width: double.infinity,
    height: compact ? 46 : 52,
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.green,
        foregroundColor: AppColors.white,
        disabledBackgroundColor: AppColors.green.withValues(alpha: .45),
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
          ),
          if (icon != null) ...[const SizedBox(width: 8), Icon(icon, size: 20)],
        ],
      ),
    ),
  );
}

class WorkflowFrame extends StatelessWidget {
  const WorkflowFrame({
    super.key,
    required this.step,
    required this.title,
    required this.child,
    required this.footer,
  });

  final int step;
  final String title;
  final Widget child;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 58,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          tooltip: 'Kembali',
                          icon: const Icon(Icons.arrow_back, size: 24),
                        ),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Langkah $step dari 4',
                                style: const TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: avatar('Kamu', size: 36),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            StepperBar(step: step),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: child,
                ),
              ),
            ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 508),
                  child: footer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StepperBar extends StatelessWidget {
  const StepperBar({super.key, required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    const labels = ['Peserta', 'Menu', 'Kasir', 'Pelunasan'];
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Row(
            children: [
              for (var index = 0; index < labels.length; index++) ...[
                if (index > 0)
                  Expanded(
                    child: Container(
                      height: 2,
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      color: index < step
                          ? AppColors.green
                          : const Color(0xFFD5DED9),
                    ),
                  ),
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 11,
                        backgroundColor: index + 1 <= step
                            ? AppColors.green
                            : AppColors.blue,
                        foregroundColor: index + 1 <= step
                            ? AppColors.white
                            : AppColors.muted,
                        child: Text(
                          index + 1 < step ? '✓' : '${index + 1}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          labels[index],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: index + 1 == step
                                ? AppColors.green
                                : AppColors.muted,
                            fontSize: 12,
                            fontWeight: index + 1 == step
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ScreenIntro extends StatelessWidget {
  const ScreenIntro({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 17,
              backgroundColor: AppColors.greenLight,
              child: Icon(icon, color: AppColors.green, size: 19),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          description,
          style: const TextStyle(color: AppColors.muted, height: 1.4),
        ),
      ],
    );
  }
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.muted,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class ParticipantTile extends StatelessWidget {
  const ParticipantTile({
    super.key,
    required this.participant,
    required this.onRemove,
  });

  final Participant participant;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.bluePale,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          avatar(
            participant.name,
            size: 40,
            color: participant.host ? AppColors.green : AppColors.blue,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        participant.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (participant.host) ...[
                      const SizedBox(width: 5),
                      Flexible(
                        child: badge(
                          'Pembuat Acara / Host',
                          background: AppColors.greenLight,
                          foreground: AppColors.green,
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  participant.description,
                  style: const TextStyle(color: AppColors.muted),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: participant.host
                ? 'Pembuat acara tidak dapat dihapus'
                : 'Hapus ${participant.name}',
            icon: Icon(
              participant.host ? Icons.lock_outline : Icons.delete_outline,
              color: participant.host
                  ? AppColors.muted.withValues(alpha: .35)
                  : AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

Widget eventBanner(String eventName, int participantCount) {
  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.bluePale,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      children: [
        const CircleAvatar(
          backgroundColor: AppColors.blue,
          child: Icon(Icons.receipt_long, color: AppColors.green),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'AKTIVITAS PATUNGAN',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                eventName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        badge(
          '$participantCount Peserta',
          background: AppColors.blue,
          foreground: AppColors.green,
        ),
      ],
    ),
  );
}

InputDecoration inputDecoration({
  required String hint,
  IconData? icon,
  Widget? suffix,
  String? prefixText,
}) {
  return InputDecoration(
    hintText: hint,
    prefixIcon: icon == null
        ? null
        : Icon(icon, color: AppColors.muted, size: 20),
    prefixText: prefixText,
    suffixIcon: suffix,
    filled: true,
    fillColor: AppColors.bluePale,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: OutlineInputBorder(
      borderSide: BorderSide.none,
      borderRadius: BorderRadius.circular(14),
    ),
    enabledBorder: OutlineInputBorder(
      borderSide: BorderSide.none,
      borderRadius: BorderRadius.circular(14),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: AppColors.green, width: 1.5),
      borderRadius: BorderRadius.circular(14),
    ),
  );
}

void copyValue(BuildContext context, String value) {
  Clipboard.setData(ClipboardData(text: value));
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(
        content: Text('Berhasil disalin!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
}
