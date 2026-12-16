# Spesifikasi Backend Scan Struk (`patung_in`)

Dokumen ini menjelaskan semua yang perlu dibuat di sisi backend agar terhubung dengan fitur **Scan Struk Otomatis** yang sudah disiapkan di frontend Flutter (`lib/services/receipt_scanner_service.dart`, `lib/screens/order_screen.dart`, `lib/screens/receipt_review_screen.dart`).

---

## 1. Tujuan Backend
Backend bertugas sebagai **proxy aman** antara aplikasi Android `patung_in` dan **Gemini Vision API**:
- Menyimpan `GEMINI_API_KEY` secara rahasia di server (tidak pernah ikut masuk ke dalam file `.apk`).
- Menerima foto struk dari aplikasi Flutter, memanggil Gemini Vision API, lalu mengembalikan daftar pesanan dalam format JSON yang rapi.
- Melindungi kuota API dari penyalahgunaan (validasi ukuran file, tipe MIME, dan *rate limiting*).

---

## 2. Kontrak API (Wajib Sesuai dengan Frontend)

Frontend memanggil endpoint melalui `ReceiptScannerService.scanReceipt(...)` dengan konfigurasi URL:

```zsh
flutter run --dart-define=RECEIPT_API_URL=https://domain-backend-anda.com
# atau saat build APK rilis:
flutter build apk --release --dart-define=RECEIPT_API_URL=https://domain-backend-anda.com
```

### Endpoint
- **Method & Path:** `POST /api/scan-receipt`
- **Headers:**
  - `Content-Type: application/json`
  - `Accept: application/json`

### Request Body (JSON)
```json
{
  "imageBase64": "<string base64 gambar tanpa prefix data:image/...>",
  "mimeType": "image/jpeg"
}
```
- `imageBase64` *(wajib)*: string base64 dari foto struk.
- `mimeType` *(wajib)*: salah satu dari `image/jpeg`, `image/png`, atau `image/webp`.

### Response Sukses (`200 OK`)
```json
{
  "merchantName": "Warung Mbak Sri",
  "items": [
    {
      "name": "Ayam Bakar Madu",
      "price": 32000,
      "quantity": 1
    },
    {
      "name": "Es Teh Manis (2x)",
      "price": 16000,
      "quantity": 2
    }
  ],
  "taxAmount": 4800,
  "serviceCharge": 0
}
```
**Aturan field yang dibaca frontend:**
- `items` *(wajib, array)*:
  - `name` *(string)*: nama makanan/minuman. Jika jumlah > 1 (mis. `2x`), disarankan sertakan di nama atau biarkan `price` tetap **harga total baris item tersebut**.
  - `price` *(integer, Rupiah)*: **total harga item** (bukan harga satuan jika `quantity > 1`), angka bulat tanpa titik/koma/simbol `Rp`.
  - `quantity` *(integer, opsional, default `1`)*: jumlah item.
- `merchantName` *(string | null, opsional)*: nama toko/restoran di struk.
- `taxAmount` *(integer | null, opsional)*: pajak/PPN/PB1 jika tertera di struk.
- `serviceCharge` *(integer | null, opsional)*: biaya layanan jika tertera di struk.

### Response Error (`4xx` / `5xx`)
Frontend membaca field `error` (atau `message`) untuk ditampilkan ke user:
```json
{
  "error": "Ukuran gambar terlalu besar. Maksimal 4 MB."
}
```
Status HTTP yang disarankan:
- `400 Bad Request`: JSON tidak valid, `imageBase64` kosong, atau `mimeType` tidak didukung.
- `413 Payload Too Large`: ukuran gambar melebihi batas (mis. > 4 MB).
- `429 Too Many Requests`: melebihi batas request per IP (rate limit).
- `502 Bad Gateway` / `504 Timeout`: gagal atau timeout saat memanggil Gemini API.

---

## 3. Daftar Tugas yang Harus Dibuat di Backend

1. **Routing & Health Check**
   - `GET /health` → mengembalikan `200 OK` (`{"status": "ok"}`) untuk mengecek server hidup.
   - `POST /api/scan-receipt` → endpoint utama scan struk.

2. **Validasi Request**
   - Pastikan `mimeType` hanya `image/jpeg`, `image/png`, atau `image/webp`.
   - Pastikan `imageBase64` tidak kosong dan ukurannya dibatasi (misal maksimal ~4 MB setelah/sebelum decode — di frontend gambar sudah dikompres dengan `maxWidth: 1600`, `imageQuality: 85`, umumnya hanya ~150 KB–600 KB).

3. **Integrasi Gemini Vision API**
   - Simpan `GEMINI_API_KEY` di **Environment Secret** server (jangan di-hardcode).
   - Gunakan model cepat & hemat seperti `gemini-3.5-flash-lite` (mendukung input gambar multimodal dan *Structured JSON Output*).
   - Gunakan **System Prompt / Schema** agar Gemini:
     - Mengekstrak hanya baris menu/produk yang dibeli.
     - Menggunakan **harga total per baris item** untuk `price` (contoh: `2 x Es Teh @8.000 = 16.000` → `name: "Es Teh (2x)"`, `price: 16000`, `quantity: 2`).
     - Mengabaikan baris ringkasan pembayaran (`SUBTOTAL`, `TOTAL`, `TUNAI`, `CASH`, `QRIS`, `KEMBALIAN`, `CHANGE`, nomor kasir, tanggal).
     - Memasukkan `PPN`/`PB1` ke `taxAmount` dan `Service Charge` ke `serviceCharge`.
     - Mengembalikan JSON murni sesuai skema di atas (`responseMimeType: "application/json"`).

4. **Keamanan & Anti-Abuse (Untuk APK Publik)**
   - **Rate Limiting per IP** (misal maksimal 10–15 scan per jam per IP, atau 5 scan per menit) agar kuota gratis Gemini Anda tidak dihabiskan satu pengguna/bot.
   - **Pembatasan API Key di Google Cloud Console**: batasi key hanya untuk *Generative Language API*.
   - **Timeout**: pasang timeout request ke Gemini (mis. 20–25 detik) karena frontend memiliki timeout 30 detik.
   - *(Opsional jika user makin banyak)*: tambahkan header app token sederhana atau integrasi Firebase App Check agar hanya APK resmi Anda yang bisa memanggil endpoint.

---

## 4. Rekomendasi Stack Backend

### Pilihan #1 (Paling Direkomendasikan): **Cloudflare Workers (TypeScript)**
- **Kenapa paling cocok untuk `patung_in`:**
  - **Gratis hingga 100.000 request/hari** di paket Free.
  - **Hampir nol cold-start** (respons cepat saat user foto struk).
  - Cukup **1 file TypeScript** + `wrangler.toml`, tidak perlu urus server/Docker/VM.
  - Penyimpanan secret bawaan yang aman lewat `wrangler secret put GEMINI_API_KEY`.
  - Mendukung Rate Limiting bawaan atau via Cloudflare dashboard.
- **Cocok jika:** ingin cepat online, gratis, ringan, dan tidak mau pusing maintenance server.

### Pilihan #2: **Vercel Serverless Functions (Node.js / TypeScript + Hono atau Next.js API Route)**
- **Kelebihan:**
  - Sangat mudah jika sudah terbiasa dengan Node.js dan `npm` (`@google/genai`).
  - Paket Hobby gratis, deploy otomatis dari GitHub.
  - Environment variables (`GEMINI_API_KEY`) tinggal diisi di dashboard Vercel.
- **Catatan:** fungsi serverless di Vercel Hobby memiliki batas timeout eksekusi (default 10 detik, bisa dinaikkan sampai 60 detik di konfigurasi tertentu) dan kadang ada *cold start* singkat.

### Pilihan #3: **FastAPI (Python) di Google Cloud Run / Railway / Render**
- **Kelebihan:**
  - Sangat nyaman jika Anda lebih menguasai Python dan ingin validasi skema ketat memakai `Pydantic` + SDK `google-genai`.
  - Di Google Cloud Run ada free tier bulanan yang cukup besar.
- **Catatan:** butuh `Dockerfile` dan konfigurasi deploy yang sedikit lebih panjang dibanding Cloudflare Workers.

---

## 5. Checklist Sebelum Rilis ke Publik
- [ ] `GEMINI_API_KEY` tersimpan di Environment Secret backend (tidak ada di repo Git maupun APK).
- [ ] `POST /api/scan-receipt` teruji dengan minimal 3 foto struk asli (struk kasir thermal, struk restoran dengan pajak/service, dan struk tulisan buram/miring).
- [ ] Rate limiting aktif di backend.
- [ ] Build APK rilis dijalankan dengan `--dart-define=RECEIPT_API_URL=https://...`.
