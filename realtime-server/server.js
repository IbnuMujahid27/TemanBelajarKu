// Server realtime TemanBelajarKu (Socket.IO).
// Tugasnya hanya meneruskan event antar perangkat dalam satu akun yang sama:
//   - CRUD tetap di PHP/MySQL (XAMPP), server ini tidak menyentuh database.
//   - Setiap socket bergabung ke room "user_<id_pengguna>" berdasarkan auth
//     handshake, sehingga event hanya diterima perangkat se-akun.
//   - socket.to(room).emit(...) otomatis mengecualikan socket pengirim,
//     jadi perangkat yang melakukan aksi tidak menerima notasinya sendiri.
//
// Jalankan: npm install (sekali), lalu npm start. Default port 3000.

const http = require('http');
const { Server } = require('socket.io');

const PORT = process.env.PORT || 3000;

const httpServer = http.createServer((req, res) => {
  if (req.url === '/health') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ ok: true, clients: io.engine.clientsCount }));
    return;
  }
  res.writeHead(404, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify({ error: 'not found' }));
});

const io = new Server(httpServer, {
  cors: { origin: '*' },
});

// Validasi identitas dari handshake auth { id_pengguna: "<id>" }
io.use((socket, next) => {
  const id = parseInt(socket.handshake.auth && socket.handshake.auth.id_pengguna, 10);
  if (!Number.isInteger(id) || id <= 0) {
    return next(new Error('id_pengguna tidak valid'));
  }
  socket.data.idPengguna = id;
  next();
});

io.on('connection', (socket) => {
  const room = `user_${socket.data.idPengguna}`;
  socket.join(room);
  console.log(`[realtime] socket ${socket.id} bergabung ke ${room} (total client: ${io.engine.clientsCount})`);

  // Event dari aplikasi: { entitas, jenis, judul, pesan? }
  socket.on('kirim_event', (payload) => {
    if (!payload || typeof payload !== 'object') return;
    const entitas = String(payload.entitas || '').slice(0, 20);
    const jenis = String(payload.jenis || '').slice(0, 40);
    const judul = String(payload.judul || '').slice(0, 100);
    const pesan = payload.pesan == null ? null : String(payload.pesan).slice(0, 200);
    if (!entitas || !jenis) return;

    // socket.to(room) mengecualikan socket pengirim secara otomatis.
    socket.to(room).emit('notifikasi', { entitas, jenis, judul, pesan });
    console.log(`[realtime] ${room} <- ${jenis} "${judul}" dari socket ${socket.id}`);
  });

  socket.on('disconnect', () => {
    console.log(`[realtime] socket ${socket.id} keluar dari ${room}`);
  });
});

httpServer.listen(PORT, '0.0.0.0', () => {
  console.log(`Server realtime TemanBelajarKu berjalan di http://0.0.0.0:${PORT} (cek: /health)`);
});
