# 💳 Wallet App 

Flutter app untuk mencatat dan memantau transaksi keuangan secara real-time in one page.

---

## Tech Stack

| Layer | Teknologi |
|---|---|
| Framework | Flutter 3.35.1 |
| Language | Dart 3.9 |
| State Management | Flutter built-in `setState` |
| Animasi | `AnimationController`, `CurvedAnimation`, `Tween` |
| Penyimpanan | In-memory (local state) |
| Package eksternal | Tidak ada |

Tidak ada package eksternal sama sekali.

---

## Struktur Folder

```
lib/
├── main.dart                        # Entry point, MaterialApp setup
├── models/
│   └── transaction.dart             # TxType enum + Transaction model
├── helper/
│   ├── app_colors.dart              # Semua konstanta warna
│   └── app_theme.dart               # ThemeData konfigurasi
├── presentation/screens
│   └── wallet_app_screen.dart           # Screen utama + private sub-widgets
└── widgets/
    ├── animated_amount.dart         # Widget angka dengan animasi count-up
    ├── summary_card.dart            # Balance card + income/expense pills
    ├── transaction_tile.dart        # Row transaksi dengan slide-in animation
    └── add_transaction_sheet.dart   # Modal form input + validasi
```

Prinsip pemisahan:
- `models/` — murni data, tidak tahu soal UI
- `theme/` — satu tempat untuk semua warna dan style
- `screens/` — orkestrasi state dan layout
- `widgets/` — komponen reusable yang menerima data lewat parameter

---

## Alur Data

### Menambah Transaksi

```
User tap "Add Transaction"
    → showModalBottomSheet() membuka AddTransactionSheet
        → User isi title, amount, pilih tipe
            → Tap submit → _validate() jalan
                → Kalau gagal: error text muncul, berhenti
                → Kalau lolos: widget.onAdd(title, amount, type) dipanggil
                    → _addTransaction() di WalletScreen
                        → setState() → _transactions.insert(0, ...)
                            → Flutter rebuild
                                → Getter _totalIncome, _totalExpense, _balance dihitung ulang
                                    → SummaryCard menerima angka baru
                                        → AnimatedAmount.didUpdateWidget() mendeteksi perubahan
                                            → Animasi count-up dari angka lama ke angka baru
```
---

## Penyimpanan

Saat ini app menggunakan **in-memory storage** — data disimpan di dalam `List<Transaction>`.

**Konsekuensinya:** data hilang setiap kali app ditutup.

Ini disengaja untuk menjaga kesederhanaan di versi awal. Untuk menambah persistensi, lihat bagian Pengembangan ke Depan.

---

## Kenapa Masih Pakai `setState`

Ada tiga alasan utama:

**1. Skala satu screen**
Semua state (`_transactions`, `_summaryCtrl`) ada di `_WalletScreenState` dan hanya dibutuhkan oleh screen itu sendiri. Tidak ada state yang perlu di share ke screen lain karena memang hanya ada satu screen.

**2. Nggak over engineering**

**3. `setState` cukup dan predictable**
Alur datanya linear dan mudah di-trace: `setState` dipanggil → Flutter rebuild → getter dihitung ulang → UI terupdate.

> notes: pakai `setState` krn hanya dibutuhkan oleh satu widget/screen. Kedepannya bisa migrasi ke state management yg proper apabila sudah mulai berkembang dan kompleks.

---

## Pengembangan ke Depan

### 1. Persistensi Data Lokal
Penambahan penyimpanan supaya data tidak hilang saat app ditutup.

**Rekomendasi: Hive**
Hive cocok karena ringan, tidak butuh setup database server, dan bekerja baik dengan list of objects seperti `List<Transaction>`.

### 2. Penyimpanan Online — REST API Custom

---

### 2. Migrasi State Management: `setState` → Cubit → Bloc

Pendekatannya bertahap — tidak langsung loncat ke Bloc penuh, tapi mulai dari Cubit dulu yang lebih ringan, lalu naik ke Bloc ketika event-nya mulai kompleks.

---

#### Tahap 1 — Cubit

Cubit cocok sebagai langkah pertama karena mirip `setState` tapi state-nya hidup di luar widget. Tidak ada `Event` class — cukup method langsung.


#### Tahap 2 — Naik ke Bloc

Naik ke Bloc ketika mulai butuh:
- Event yang kompleks dan perlu di-log / di-trace
- Satu event bisa trigger multiple state changes
- Perlu `EventTransformer` seperti debounce atau throttle (misal untuk search/filter)

#### Kapan naik dari Cubit ke Bloc?
> Untuk wallet app ini sebenarnya **Cubit sudah lebih dari cukup** krn app skala menengah dengan flow simple. Fitur seperti add, delete, filter, dan sync ke REST API semuanya bisa dihandle Cubit tanpa perlu naik ke Bloc. Kecuali ada kebutuhan filter/search dengan debounce, banyak event dalam 1 action atau tim bertambah besar. 

---

### 3. Fitur Tambahan untuk kedepannya

| Fitur | Kompleksitas |
|---|---|
| Filter transaksi per tipe/tanggal | Rendah |
| Kategori transaksi (makan, transport, dll) | Rendah |
| Hapus / edit transaksi | Rendah |
| Grafik pengeluaran per bulan | Menengah |

---
