import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

class ScannedReceiptItem {
  ScannedReceiptItem({
    required this.name,
    required this.price,
    this.quantity = 1,
    Set<String>? people,
  }) : people = people ?? <String>{};

  String name;
  int price;
  int quantity;
  final Set<String> people;

  factory ScannedReceiptItem.fromJson(Map<String, dynamic> json) {
    final rawName = (json['name'] ?? '').toString().trim();
    final rawPrice = json['price'];
    final rawQty = json['quantity'];
    final parsedPrice = rawPrice is num
        ? rawPrice.round()
        : int.tryParse(rawPrice.toString().replaceAll(RegExp(r'[^0-9]'), '')) ??
            0;
    final parsedQty = rawQty is num
        ? rawQty.round()
        : int.tryParse('${rawQty ?? 1}') ?? 1;

    return ScannedReceiptItem(
      name: rawName,
      price: parsedPrice < 0 ? 0 : parsedPrice,
      quantity: parsedQty < 1 ? 1 : parsedQty,
    );
  }
}

class ReceiptScanResult {
  const ReceiptScanResult({
    required this.items,
    this.merchantName,
    this.taxAmount,
    this.serviceCharge,
  });

  final List<ScannedReceiptItem> items;
  final String? merchantName;
  final int? taxAmount;
  final int? serviceCharge;

  factory ReceiptScanResult.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = <ScannedReceiptItem>[];
    if (rawItems is List) {
      for (final entry in rawItems) {
        if (entry is Map<String, dynamic>) {
          final item = ScannedReceiptItem.fromJson(entry);
          if (item.name.isNotEmpty && item.price > 0) {
            items.add(item);
          }
        }
      }
    }

    int? parseOptionalInt(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.round();
      return int.tryParse(value.toString().replaceAll(RegExp(r'[^0-9]'), ''));
    }

    final rawMerchant = json['merchantName']?.toString().trim();
    return ReceiptScanResult(
      items: items,
      merchantName: (rawMerchant == null || rawMerchant.isEmpty)
          ? null
          : rawMerchant,
      taxAmount: parseOptionalInt(json['taxAmount']),
      serviceCharge: parseOptionalInt(json['serviceCharge']),
    );
  }
}

class ReceiptScanException implements Exception {
  const ReceiptScanException(this.message, {this.isUnconfigured = false});

  final String message;
  final bool isUnconfigured;

  @override
  String toString() => message;
}

/// Client for the backend receipt-scanning proxy endpoint.
///
/// Configure the backend base URL at build/run time using:
/// `--dart-define=RECEIPT_API_URL=https://your-backend.example.com`
class ReceiptScannerService {
  ReceiptScannerService({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? defaultBaseUrl;

  static final ReceiptScannerService instance = ReceiptScannerService();

  static const String defaultBaseUrl = String.fromEnvironment(
    'RECEIPT_API_URL',
  );
  static const String scanRoute = '/api/scan-receipt';
  static const Duration requestTimeout = Duration(seconds: 30);

  final http.Client _client;
  final String _baseUrl;

  String get normalizedBaseUrl => _baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
  bool get isConfigured => normalizedBaseUrl.isNotEmpty;

  Future<ReceiptScanResult> scanReceipt({
    required Uint8List imageBytes,
    String mimeType = 'image/jpeg',
  }) async {
    if (!isConfigured) {
      throw const ReceiptScanException(
        'URL backend scan struk belum dikonfigurasi (RECEIPT_API_URL kosong).',
        isUnconfigured: true,
      );
    }

    final uri = Uri.parse('$normalizedBaseUrl$scanRoute');
    final payload = jsonEncode({
      'imageBase64': base64Encode(imageBytes),
      'mimeType': mimeType,
    });

    try {
      final response = await _client
          .post(
            uri,
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: payload,
          )
          .timeout(requestTimeout);

      final decoded = _tryDecodeJson(response.body);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final serverMessage =
            decoded?['error']?.toString() ??
            decoded?['message']?.toString() ??
            'Server mengembalikan status ${response.statusCode}.';
        throw ReceiptScanException(serverMessage);
      }

      if (decoded == null) {
        throw const ReceiptScanException(
          'Respons server bukan JSON yang valid.',
        );
      }

      final result = ReceiptScanResult.fromJson(decoded);
      if (result.items.isEmpty) {
        throw const ReceiptScanException(
          'Tidak ada item pesanan yang terbaca dari struk. Coba foto ulang lebih jelas.',
        );
      }
      return result;
    } on TimeoutException {
      throw const ReceiptScanException(
        'Waktu koneksi ke server habis. Periksa internet lalu coba lagi.',
      );
    } on ReceiptScanException {
      rethrow;
    } catch (error) {
      throw ReceiptScanException('Gagal menghubungi server scan struk: $error');
    }
  }

  /// Sample output matching the backend contract for UI preview before the
  /// backend route is deployed.
  static ReceiptScanResult sampleDemoResult() {
    return ReceiptScanResult(
      merchantName: 'Contoh Struk Demo',
      taxAmount: 9500,
      items: [
        ScannedReceiptItem(name: 'Ayam Bakar Madu', price: 32000),
        ScannedReceiptItem(name: 'Nasi Goreng Spesial', price: 28000),
        ScannedReceiptItem(name: 'Es Teh Manis (2x)', price: 16000, quantity: 2),
        ScannedReceiptItem(name: 'Kentang Goreng Share', price: 19000),
      ],
    );
  }

  Map<String, dynamic>? _tryDecodeJson(String body) {
    try {
      final parsed = jsonDecode(body);
      return parsed is Map<String, dynamic> ? parsed : null;
    } catch (_) {
      return null;
    }
  }
}
