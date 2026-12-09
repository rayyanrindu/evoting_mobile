# E-Voting

Aplikasi Flutter E-Voting untuk Android, Web, dan Windows Desktop. Aplikasi
mengakses database `evoting_db` melalui REST API Flask; klien tidak terhubung
langsung ke MySQL.

Pada layar Web lebar, aplikasi memakai tata letak portal dengan sidebar dan
halaman login khusus Web. Fitur dan data tetap menggunakan API yang sama;
tampilan mobile tidak berubah.

## Menjalankan backend

Jalankan backend Flask dari folder `evoting_backend` setelah MySQL dan database
`evoting_db` siap dikonfigurasi:

```powershell
python app.py
```

Backend berjalan di `http://127.0.0.1:5000` secara default.

## Menjalankan aplikasi

Jalankan perintah dari folder proyek Flutter:

```powershell
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:5000/api
flutter run -d windows --dart-define=API_BASE_URL=http://127.0.0.1:5000/api
```

Untuk membuat build Web langsung ke folder `EVOTING_SYSTEM\evoting_web`:

```powershell
flutter build web --output ..\EVOTING_SYSTEM\evoting_web --dart-define=API_BASE_URL=https://api.example.com/api
```

Build Windows lalu salin paket aplikasinya ke `EVOTING_SYSTEM\evoting_desktop`:

```powershell
flutter build windows --dart-define=API_BASE_URL=https://api.example.com/api
if ($LASTEXITCODE -eq 0) { Copy-Item .\build\windows\x64\runner\Release\* ..\EVOTING_SYSTEM\evoting_desktop -Recurse -Force }
```

`API_BASE_URL` harus menunjuk ke URL API Flask dan diakhiri dengan `/api`.
Jika tidak diberikan, Web dan desktop menggunakan `http://127.0.0.1:5000/api`;
Android emulator menggunakan `http://10.0.2.2:5000/api`. Untuk perangkat fisik
atau server lain, berikan alamat API yang dapat dijangkau perangkat tersebut.
Pastikan konfigurasi CORS backend mengizinkan origin Web yang digunakan.

