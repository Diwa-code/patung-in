// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'dart:ui' show Size;

import 'package:flutter/material.dart' show ListView, TextField;
import 'package:flutter_test/flutter_test.dart';

import 'package:patung_in/data/local_database.dart';
import 'package:patung_in/data/patungan_repository.dart';
import 'package:patung_in/main.dart';

void main() {
  testWidgets('Patungan flow opens from home and advances through each step', (
    tester,
  ) async {
    await LocalDatabase.initializeForTesting();
    addTearDown(LocalDatabase.closeForTesting);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const PatunganApp());
    await tester.pumpAndSettle();

    expect(find.text('RINGKASAN PENYIMPANAN LOKAL'), findsOneWidget);
    expect(find.text('Belum ada acara tersimpan.'), findsOneWidget);
    await tester.tap(find.text('Acara Patungan Baru'));
    await tester.pumpAndSettle();
    expect(find.text('Langkah 1: Tambah Peserta'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Makan malam');
    await tester.enterText(find.byType(TextField).at(1), 'Budi');
    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjut ke Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Langkah 2: Daftar Pesanan'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Nasi goreng');
    await tester.enterText(find.byType(TextField).at(1), '30000');
    await tester.ensureVisible(find.text('Simpan Menu ke Tagihan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan Menu ke Tagihan'));
    await tester.pumpAndSettle();
    expect(find.text('Nasi goreng'), findsOneWidget);
    await tester.tap(find.text('Lanjut ke Kasir & Pajak'));
    await tester.pumpAndSettle();
    expect(find.text('Langkah 3: Pembayaran Kasir'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Isi sisa').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat Rincian & Transfer'));
    await tester.pumpAndSettle();
    expect(find.text('Langkah 4: Rincian & Pelunasan'), findsOneWidget);
    expect(find.text('Nasi goreng'), findsNothing);
    expect(find.text('Transfer yang diperlukan'), findsOneWidget);
    expect(find.text('Rp 17.250'), findsOneWidget);

    final events = await PatunganRepository.instance.getEvents();
    expect(events, hasLength(1));
    expect(events.single.name, 'Makan malam');
    expect(events.single.subtotal, 30000);
    expect(events.single.paidAmount, 34500);
  });
}
