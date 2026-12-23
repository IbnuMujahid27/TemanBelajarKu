import 'package:flutter_test/flutter_test.dart';
import 'package:tugas_besar_pm1/services/notification_service.dart';

void main() {
  group('waktuPengingatTugas', () {
    test(
      'tenggat tanggal -> pengingat pukul 21:59 di hari tenggat (H-2 jam)',
      () {
        expect(
          NotificationService.waktuPengingatTugas(DateTime(2026, 12, 25)),
          DateTime(2026, 12, 25, 21, 59),
        );
      },
    );

    test('komponen jam pada tenggat diabaikan (tenggat hanya tanggal)', () {
      expect(
        NotificationService.waktuPengingatTugas(DateTime(2026, 12, 25, 10, 30)),
        DateTime(2026, 12, 25, 21, 59),
      );
    });
  });

  group('waktuLewatTenggat', () {
    test('tenggat tanggal -> lewat tenggat pukul 00:00 hari berikutnya', () {
      expect(
        NotificationService.waktuLewatTenggat(DateTime(2026, 12, 25)),
        DateTime(2026, 12, 26),
      );
    });

    test('akhir tahun berganti ke 1 Januari tahun berikutnya', () {
      expect(
        NotificationService.waktuLewatTenggat(DateTime(2026, 12, 31)),
        DateTime(2027, 1, 1),
      );
    });
  });

  group('id notifikasi terjadwal', () {
    test('jadwal dan tugas memakai rentang id yang berbeda', () {
      expect(NotificationService.idNotifikasiJadwal(7), 100007);
      expect(NotificationService.idNotifikasiTugas(7), 200007);
      expect(NotificationService.idNotifikasiLewatTenggat(7), 300007);
    });
  });
}
