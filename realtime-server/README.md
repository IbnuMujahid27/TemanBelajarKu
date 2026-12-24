# Server Realtime TemanBelajarKu (Socket.IO)

Server kecil berbasis Node.js yang hanya mengurus event realtime antar perangkat
dalam **satu akun yang sama**. CRUD tetap berada di PHP/MySQL (XAMPP) — server ini
tidak mengakses database sama sekali.

## Cara menjalankan

Syarat: Node.js terpasang di laptop server (XAMPP tetap menyala seperti biasa).

```powershell
cd C:\flutterprojects\tugas_besar_pm1\realtime-server
npm install   # hanya pertama kali
npm start     # server berjalan di http://0.0.0.0:3000
```

Biarkan terminal ini tetap terbuka selama aplikasi dipakai/diuji. Port dapat
diganti dengan variabel lingkungan `PORT` (contoh: `$env:PORT="3000"` sebelum
`npm start`).

Cek server hidup:

```powershell
curl http://192.168.16.69:3000/health
# {"ok":true,"clients":0}
```

> Alamat IP mengikuti IP laptop pada jaringan yang sama (sama seperti `ApiConfig.ip`
> di aplikasi Flutter). HP orang tua dan HP anak harus terhubung ke **Wi-Fi yang sama**
> dengan laptop server, dan login dengan **akun yang sama**.

## Uji cepat tanpa HP

Jalankan server di satu terminal, lalu di terminal lain:

```powershell
npm test
```

Script `test-client.js` menghubungkan tiga client dummy dan memastikan:
perangkat se-akun menerima event, pengirim tidak menerima eventnya sendiri,
dan akun lain tidak menerima apa pun.

## Protokol event

Handshake wajib membawa auth `{ "id_pengguna": "<id>" }`. Socket kemudian
bergabung ke room `user_<id_pengguna>`.

Client mengirim event `kirim_event`:

```json
{
  "entitas": "tugas",
  "jenis": "tugas-selesai",
  "judul": "PR Matematika",
  "pesan": "Tugas PR Matematika sudah selesai"
}
```

Server meneruskannya sebagai event `notifikasi` dengan isi yang sama ke semua
socket di room yang sama **kecuali pengirim** (`socket.to(room).emit(...)`).

Jenis event dari aplikasi:

| jenis | arti | pesan notifikasi |
|---|---|---|
| `jadwal-dibuat` / `jadwal-diubah` / `jadwal-dihapus` | jadwal belajar berubah | ya |
| `jadwal-selesai` | jadwal dicentang selesai | ya |
| `tugas-dibuat` / `tugas-diubah` / `tugas-dihapus` | tugas berubah | ya |
| `tugas-selesai` | tugas dicentang selesai | ya |
| `jadwal-status` / `tugas-status` | centang dibatalkan | tidak (hanya muat ulang daftar) |

## Batasan

- Event hanya sampai bila aplikasi di perangkat penerima **sedang berjalan dan
  socket terhubung**. Aplikasi yang di-force stop tidak menerima event realtime;
  untuk kondisi itu diperlukan Firebase Cloud Messaging (di luar materi ini).
- Identitas pengguna pada handshake dipercaya dari aplikasi, selaras dengan
  model keamanan API PHP saat ini yang juga menerima `id_pengguna` dari client.
  Untuk produksi, handshake perlu membawa token sesi yang diverifikasi server.
