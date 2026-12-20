# D03 – Desain Solusi

## Alur Umum
1. Baca data booking.
2. Validasi jam mulai dan durasi.
3. Hitung jam selesai.
4. Jalankan Greedy.
5. Jalankan Brute Force.
6. Bandingkan jumlah booking yang diterima.
7. Tampilkan daftar diterima dan ditolak.

## Pseudocode Greedy
```text
urutkan booking berdasarkan waktu selesai paling awal
untuk setiap booking:
    jika barber belum memiliki jadwal sebelumnya
       atau jam mulai >= jam selesai terakhir barber:
           terima booking
           simpan jam selesai terakhir barber
    jika tidak:
           tolak booking
```

## Pseudocode Brute Force
```text
buat seluruh kombinasi booking
untuk setiap kombinasi:
    periksa setiap pasangan booking
    jika barber sama dan waktu bertumpuk:
        kombinasi tidak valid
    jika kombinasi valid dan jumlahnya paling banyak:
        simpan sebagai kombinasi terbaik
tampilkan kombinasi terbaik
```

## Aturan Bentrok
Dua booking bentrok jika barber sama dan:
`mulai_A < selesai_B` serta `mulai_B < selesai_A`.

Karena memakai tanda `<` dan bukan `<=`, jadwal yang berdempetan seperti 09.00–09.30 dan 09.30–10.00 tetap dapat diterima.
