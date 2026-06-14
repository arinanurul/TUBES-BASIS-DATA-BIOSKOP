#============================================================
# BIOSKOP DATABASE - SIMPLE & COMPLEX QUERIES
#============================================================

#============================================================
# 4.1 SIMPLE QUERIES
#============================================================

#Query 1: Menampilkan Semua Transaksi dengan Detail Lengkap
SELECT 
    id_transaksi,
    id_user,
    id_kursi,
    id_jadwalTayang,
    id_metodeBayar,
    total,
    tanggal,
    waktu,
    status
FROM Transaksi
ORDER BY waktu DESC
LIMIT 20;

#Query 2: Menampilkan Transaksi yang Berhasil
SELECT 
    id_transaksi,
    id_user,
    total,
    tanggal,
    status
FROM Transaksi
WHERE status = 'Berhasil'
ORDER BY tanggal DESC;

#Query 3: Jumlah Transaksi Berdasarkan Status
SELECT 
    status,
    COUNT(*) as jumlah_transaksi
FROM Transaksi
GROUP BY status;

#============================================================
# 4.2 COMPLEX QUERIES
#============================================================

#Query 4: Total Pendapatan Harian dengan Statistik Lengkap
SELECT 
    tanggal,
    COUNT(*) as jumlah_penjualan,
    SUM(total) as total_pendapatan,
    AVG(total) as rata_rata_harga,
    MAX(total) as harga_tertinggi,
    MIN(total) as harga_terendah
FROM Transaksi
WHERE status = 'Berhasil'
GROUP BY tanggal
HAVING COUNT(*) > 0
ORDER BY tanggal DESC;

#Query 5: User dengan Total Pengeluaran Tertinggi (Menggunakan Subquery)
SELECT 
    t1.id_user,
    (SELECT COUNT(*) FROM Transaksi t2 WHERE t2.id_user = t1.id_user AND t2.status = 'Berhasil') as jumlah_pembelian,
    (SELECT SUM(total) FROM Transaksi t3 WHERE t3.id_user = t1.id_user AND t3.status = 'Berhasil') as total_pengeluaran
FROM Transaksi t1
WHERE t1.id_user IN (
    SELECT id_user 
    FROM Transaksi 
    WHERE status = 'Berhasil'
    GROUP BY id_user
    HAVING SUM(total) > 100000
)
GROUP BY t1.id_user
ORDER BY total_pengeluaran DESC;

#Query 6: Analisis Performa Jadwal Tayang
SELECT 
    id_jadwalTayang,
    COUNT(*) as total_transaksi,
    SUM(CASE WHEN status = 'Berhasil' THEN 1 ELSE 0 END) as transaksi_berhasil,
    SUM(CASE WHEN status = 'Pending' THEN 1 ELSE 0 END) as transaksi_pending,
    SUM(CASE WHEN status = 'Dibatalkan' THEN 1 ELSE 0 END) as transaksi_dibatalkan,
    ROUND(SUM(CASE WHEN status = 'Berhasil' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as persentase_berhasil,
    SUM(total) as total_pendapatan
FROM Transaksi
GROUP BY id_jadwalTayang
HAVING COUNT(*) > 0
ORDER BY total_pendapatan DESC;

#============================================================
# 4.3 MULTITABLE/JOIN QUERIES
#============================================================

#Query 7: Transaksi dengan Informasi Customer (2 Tabel)
SELECT 
    t.id_transaksi,
    u.nama as nama_customer,
    u.email as email_customer,
    t.id_kursi,
    t.id_jadwalTayang,
    t.id_metodeBayar,
    t.total,
    t.tanggal,
    t.waktu,
    t.status
FROM Transaksi t
INNER JOIN User u ON t.id_user = u.id_user
ORDER BY t.tanggal DESC
LIMIT 50;

#Query 8: Detail Lengkap Transaksi (Multiple Tables)
SELECT 
    t.id_transaksi,
    u.nama AS nama_customer,
    f.judul AS judul_film,
    j.id_studio,
    t.tanggal,
    t.total,
    t.status
FROM Transaksi t
INNER JOIN User u ON t.id_user = u.id_user
INNER JOIN JadwalTayang j ON t.id_jadwalTayang = j.id_jadwalTayang
INNER JOIN JadwalTayangFilm jtf ON j.id_jadwalTayang = jtf.id_jadwalTayang
INNER JOIN Film f ON jtf.id_film = f.id_film
WHERE t.status = 'Berhasil'
ORDER BY t.tanggal DESC
LIMIT 10;

#============================================================
# 4.4 ADDITIONAL QUERIES (ADVANCED ANALYSIS)
#============================================================

#Query 9: Top 10 Pelanggan Berdasarkan Transaksi Berhasil
SELECT 
    u.id_user,
    u.nama,
    u.email,
    COUNT(t.id_transaksi) as jumlah_transaksi_berhasil,
    SUM(t.total) as total_pengeluaran,
    AVG(t.total) as rata_rata_harga
FROM User u
LEFT JOIN Transaksi t ON u.id_user = t.id_user AND t.status = 'Berhasil'
GROUP BY u.id_user, u.nama, u.email
HAVING COUNT(t.id_transaksi) > 0
ORDER BY total_pengeluaran DESC
LIMIT 10;

#Query 10: Metode Pembayaran Paling Populer
SELECT 
    t.id_metodeBayar,
    COUNT(*) as jumlah_penggunaan,
    SUM(t.total) as total_nilai_transaksi,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Transaksi WHERE status = 'Berhasil'), 2) as persentase
FROM Transaksi t
WHERE t.status = 'Berhasil'
GROUP BY t.id_metodeBayar
ORDER BY jumlah_penggunaan DESC;

#Query 11: Ringkasan Transaksi Per Jadwal Tayang dengan Kursi Terjual
SELECT 
    t.id_jadwalTayang,
    COUNT(DISTINCT t.id_kursi) as jumlah_kursi_terjual,
    COUNT(t.id_transaksi) as total_transaksi,
    SUM(CASE WHEN t.status = 'Berhasil' THEN 1 ELSE 0 END) as transaksi_berhasil,
    SUM(t.total) as pendapatan_total
FROM Transaksi t
GROUP BY t.id_jadwalTayang
ORDER BY pendapatan_total DESC;

#Query 12: Analisis Konversi Transaksi
SELECT 
    DATE_FORMAT(tanggal, '%Y-%m') as bulan,
    COUNT(*) as total_transaksi,
    SUM(CASE WHEN status = 'Berhasil' THEN 1 ELSE 0 END) as transaksi_berhasil,
    SUM(CASE WHEN status = 'Pending' THEN 1 ELSE 0 END) as transaksi_pending,
    SUM(CASE WHEN status = 'Dibatalkan' THEN 1 ELSE 0 END) as transaksi_dibatalkan,
    ROUND(SUM(CASE WHEN status = 'Berhasil' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as tingkat_konversi
FROM Transaksi
GROUP BY DATE_FORMAT(tanggal, '%Y-%m')
ORDER BY bulan DESC;

#============================================================
# END OF QUERIES
#============================================================
