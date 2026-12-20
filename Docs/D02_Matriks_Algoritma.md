# D02 – Matriks Masalah dan Pemilihan Algoritma

| Algoritma | Peran | Alasan digunakan |
|---|---|---|
| Greedy | Mengurutkan booking berdasarkan waktu selesai paling awal, lalu menerima booking jika barber tersedia | Proses lebih cepat dan sesuai dengan masalah interval scheduling |
| Brute Force | Mencoba seluruh kombinasi booking dan memeriksa konflik | Menjadi pembanding untuk mencari jumlah booking maksimum pada dataset kecil |

## Alasan pemilihan
Kedua algoritma menyelesaikan submasalah yang sama, yaitu memilih booking sebanyak mungkin tanpa bentrok. Greedy memberi solusi dengan proses lebih efisien. Brute Force memeriksa semua subset sehingga dapat menjadi pembanding hasil optimal untuk jumlah data kecil.

## Alternatif yang tidak dijadikan algoritma utama
Sorting dipakai sebagai langkah pengurutan dalam Greedy, bukan sebagai solusi penjadwalan tersendiri. Linear Search tidak dipilih karena fokus proyek adalah pemilihan jadwal, bukan pencarian ID.
