// Uji manual server realtime dengan tiga client:
//  A: id_pengguna 1 (perangkat lain se-akun) -> harus MENERIMA event dari B
//  B: id_pengguna 1 (pengirim)               -> TIDAK menerima eventnya sendiri
//  C: id_pengguna 2 (akun lain)              -> TIDAK menerima (room berbeda)
//
// Jalankan server dulu (terminal lain: npm start), lalu: npm test

const { io } = require('socket.io-client');

const URL = process.env.REALTIME_URL || 'http://127.0.0.1:3000';

function buatClient(idPengguna) {
  return io(URL, {
    transports: ['websocket'],
    forceNew: true,
    auth: { id_pengguna: String(idPengguna) },
  });
}

const diterimaA = [];
const diterimaB = [];
const diterimaC = [];

const a = buatClient(1);
const b = buatClient(1);
const c = buatClient(2);

a.on('notifikasi', (p) => diterimaA.push(p));
b.on('notifikasi', (p) => diterimaB.push(p));
c.on('notifikasi', (p) => diterimaC.push(p));

let terhubung = 0;
function tungguTerhubung() {
  return new Promise((resolve) => {
    const cek = () => {
      terhubung = [a, b, c].filter((s) => s.connected).length;
      if (terhubung === 3) resolve();
    };
    [a, b, c].forEach((s) => s.on('connect', cek));
    setTimeout(resolve, 5000); // jangan gantung selamanya
    cek();
  });
}

(async () => {
  await tungguTerhubung();
  console.log(`Client terhubung: ${terhubung}/3`);
  if (terhubung < 3) {
    console.error('GAGAL: tidak semua client terhubung. Server sudah berjalan? (npm start)');
    process.exit(1);
  }

  b.emit('kirim_event', {
    entitas: 'tugas',
    jenis: 'tugas-selesai',
    judul: 'PR Matematika',
    pesan: 'Tugas PR Matematika sudah selesai',
  });

  await new Promise((r) => setTimeout(r, 1200));

  let gagal = 0;
  function periksa(label, kondisi) {
    console.log(`${kondisi ? 'PASS' : 'FAIL'}: ${label}`);
    if (!kondisi) gagal++;
  }

  periksa('A (akun sama, bukan pengirim) menerima 1 event', diterimaA.length === 1);
  periksa(
    'Isi pesan A benar',
    diterimaA.length === 1 &&
      diterimaA[0].pesan === 'Tugas PR Matematika sudah selesai' &&
      diterimaA[0].entitas === 'tugas' &&
      diterimaA[0].jenis === 'tugas-selesai',
  );
  periksa('B (pengirim) TIDAK menerima eventnya sendiri', diterimaB.length === 0);
  periksa('C (akun lain) TIDAK menerima event', diterimaC.length === 0);

  a.disconnect();
  b.disconnect();
  c.disconnect();

  console.log(gagal === 0 ? '\nSEMUA UJI LULUS' : `\n${gagal} UJI GAGAL`);
  process.exit(gagal === 0 ? 0 : 1);
})();
