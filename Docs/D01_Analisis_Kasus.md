# D01 – Analisis Kasus

## 1. Judul
Penjadwalan Booking Barbershop Menggunakan Algoritma Greedy dan Brute Force.

## 2. Latar Belakang
Barbershop menerima pelanggan yang memilih barber dan jam layanan. Jika dua pelanggan mendapat jadwal yang waktunya bertumpuk pada barber yang sama, barber tidak dapat melayani keduanya secara bersamaan. Pengecekan manual berisiko membuat jadwal bentrok.

## 3. Pengguna
- Admin/kasir: memasukkan dan memeriksa booking.
- Barber: melihat jadwal pelanggan yang harus dilayani.

## 4. Rumusan Masalah
Bagaimana memilih sebanyak mungkin booking yang tidak saling bertabrakan untuk setiap barber?

## 5. Input
ID booking, nama pelanggan, nama barber, jam mulai, dan durasi layanan.

## 6. Output
Daftar booking yang diterima, daftar booking yang ditolak karena bentrok, dan jumlah booking maksimum yang dapat dijadwalkan.

## 7. Aturan dan Batasan
1. Satu barber hanya dapat melayani satu pelanggan pada waktu yang sama.
2. Barber yang berbeda boleh melayani pelanggan pada jam yang sama.
3. Booking yang mulai tepat saat booking sebelumnya selesai dianggap tidak bertabrakan.
4. Data contoh menggunakan tujuh booking sintetis.
5. Sistem belum memperhitungkan istirahat barber, keterlambatan, prioritas pelanggan, atau perubahan jadwal setelah booking diterima.

## 8. Kriteria Keberhasilan
- Tidak ada dua booking yang waktunya tumpang tindih pada barber yang sama.
- Booking yang berdempetan dapat diterima.
- Greedy dan Brute Force menghasilkan jumlah maksimum yang sama pada dataset uji.
- Hasil dapat dijalankan ulang melalui Oracle SQL/PLSQL.
