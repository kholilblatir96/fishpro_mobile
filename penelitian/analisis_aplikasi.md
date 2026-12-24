# Analisis Arsitektur Autentikasi, Pembatasan Akses Berbasis Peran, `go_router`, dan `Dio` pada FishPro Mobile

Dokumen ini merangkum hasil penelaahan kode sumber aplikasi **FishPro Mobile** pada direktori `fishpro_mobile/` tanpa mengubah kode aplikasi maupun menyentuh berkas rahasia (`.env`, kredensial, atau token).

---

## 1. Informasi Umum & Dependensi Proyek
**Sumber:** `fishpro_mobile/pubspec.yaml`

- **Nama Proyek:** `fishpro_mobile` (versi `1.0.0+1`, Dart SDK `^3.13.7`)
- **Dependensi Utama Terkait Penelitian:**
  - `go_router: ^18.2.1` — manajemen navigasi deklaratif, pemetaan rute terpusat, dan *redirect guard* berbasis status autentikasi serta peran.
  - `dio: ^5.8.0+1` — klien HTTP dengan dukungan `InterceptorsWrapper` untuk injeksi token otomatis, penanganan `401 Unauthorized`, serta pembaruan token (*refresh token*).
  - `flutter_secure_storage: ^11.2.0` — penyimpanan sesi dan token terenkripsi pada perangkat (*Keystore* di Android / *Keychain* di iOS / *libsecret* di Linux).
  - `intl: ^0.20.2`, `flutter_svg: ^2.0.17`, `cupertino_icons: ^1.0.8` — format lokal, rendering aset SVG (termasuk avatar peran dari backend), dan ikon.
- **Konfigurasi Endpoint API** (`fishpro_mobile/lib/core/config/app_config.dart`):
  - `AppConfig.apiBaseUrl` dapat dikonfigurasi saat *build/run* menggunakan `--dart-define=API_BASE_URL=...`.
  - Nilai bawaan mengarah ke server lokal pengembangan (`http://10.0.2.2:8000/api` untuk emulator Android, `http://127.0.0.1:8000/api` untuk platform lainnya) dengan `connectTimeout` 15 detik dan `receiveTimeout` 20 detik.

---

## 2. Daftar Peran Pengguna & Pembatasan Akses Berbasis Peran (*Role-Based Access*)
**Sumber:**
- `fishpro_mobile/lib/features/auth/data/models/auth_models.dart`
- `fishpro_mobile/lib/features/auth/data/auth_repository.dart`
- `fishpro_mobile/lib/features/auth/presentation/auth_controller.dart`

### 2.1. Peran yang Didukung pada Mobile
Aplikasi mobile membatasi akses secara ketat melalui enum `MobileRole` yang hanya mendefinisikan dua peran:
1. **`owner`** (`Pemilik Kapal`) — memiliki opsi tambahan `OwnerType` (`individual` / Perorangan dan `company` / Perusahaan) saat registrasi.
2. **`captain`** (`Nahkoda`) — mengakses dashboard operasional kapal yang ditugaskan.

### 2.2. Penolakan Peran Non-Mobile
- Fungsi `MobileRole.tryFromApi(String? value)` menormalkan string peran dari API dan mengembalikan `null` untuk peran selain `owner` dan `captain` (seperti `admin`, `superadmin`, dan `regulator`).
- `AuthResponse.mobileRole` memeriksa field `rawRole` (`user_as` atau `role`) dan daftar `roles` dari respons API.
- Pada `AuthRepository._validateAndPersist(AuthResponse auth)`:
  - Jika `mobileRole == null`, sesi lokal langsung dihapus (`clearSession()`) dan sistem melempar `ApiException(statusCode: 403)` dengan pesan bahwa akses peran tersebut hanya tersedia di Dashboard Web.
  - Jika `auth.token` kosong, sistem menolak login.
- Pada `AuthRepository.restoreSession()` saat startup aplikasi, jika sesi tersimpan memiliki `role` di luar `MobileRole`, sesi tersebut otomatis dihapus sehingga pengguna harus login ulang.

---

## 3. Konfigurasi `go_router` dan Mekanisme `redirect`
**Sumber:**
- `fishpro_mobile/lib/core/router/app_router.dart`
- `fishpro_mobile/lib/app.dart`

### 3.1. Inisialisasi & Reaktivitas
`GoRouter` dibuat secara terpusat melalui `AppRouter.create(...)` di `FishProApp.initState()` dengan konfigurasi:
- `initialLocation: AppRoutes.splash`
- `refreshListenable: authController` — setiap perubahan state pada `AuthController` (login, logout, restore session, atau session expired) otomatis memicu evaluasi ulang fungsi `redirect`.

### 3.2. Daftar Rute Kanonik (`AppRoutes`)
| Path | Halaman / Widget | Keterangan Akses |
|---|---|---|
| `/splash` | `SplashPage` | Layar awal saat `AuthStatus.checking` |
| `/login` | `LoginPage` | Publik (transisi tirai navy 600ms) |
| `/register` | `RegisterPage` | Publik (wizard 3 langkah, transisi tirai navy 600ms) |
| `/forgot-password` | `ForgotPasswordPage` | Publik & dapat didorong dari halaman terautentikasi untuk ubah sandi (transisi tirai navy 600ms) |
| `/owner` | `OwnerDashboardPage` | Khusus `MobileRole.owner` |
| `/captain` | `CaptainDashboardPage` | Khusus `MobileRole.captain` |
| `/notifications` | `NotificationsTabView` (dalam `Scaffold`) | Terautentikasi (Owner & Captain), dibuka via ikon lonceng |

### 3.3. Logika `redirect` Guard
Fungsi `redirect` mengevaluasi `AuthStatus` (`authController.status`) pada setiap perpindahan rute:
1. **`AuthStatus.checking`**: jika lokasi bukan `/splash`, alihkan ke `/splash`.
2. **`AuthStatus.unauthenticated`**: hanya mengizinkan `publicRoutes` (`/login`, `/register`, `/forgot-password`). Semua rute lain dialihkan ke `/login`.
3. **`AuthStatus.authenticated`**:
   - Jika `authController.role == null`, alihkan ke `/login`.
   - Tentukan `homeRoute`: `/captain` untuk `MobileRole.captain`, `/owner` untuk `MobileRole.owner`.
   - Jika pengguna masih berada di `/splash`, `/login`, atau `/register`, alihkan ke `homeRoute`.
   - **Pembatasan Lintas Peran (*Cross-Role Guard*)**: jika rute adalah `/owner` tetapi `role != MobileRole.owner`, atau rute adalah `/captain` tetapi `role != MobileRole.captain`, paksa kembali ke `homeRoute` masing-masing.

---

## 4. Konfigurasi HTTP Client & Interceptor `Dio`
**Sumber:**
- `fishpro_mobile/lib/core/network/api_client.dart`
- `fishpro_mobile/lib/core/network/api_exception.dart`

### 4.1. Konfigurasi Dasar `ApiClient`
`ApiClient` menginisialisasi `Dio` dengan header default:
- `Content-Type: application/json`
- `Accept: application/json`
- `X-Client-App: fishpro-mobile`

### 4.2. Alur `InterceptorsWrapper`
1. **Request Interceptor (`_handleRequest`)**:
   - Memeriksa apakah path termasuk `_publicAuthPaths` (`/auth/login/`, `/auth/register/`, `/auth/refresh/`).
   - Untuk endpoint terproteksi, membaca `StoredSession` dari `SessionStorage` dan menyisipkan header `Authorization: Token <token>` (mengikuti skema DRF `TokenAuthentication`).
2. **Error Interceptor (`_handleError`) & Refresh Token (`_tryRefreshToken`)**:
   - Mendeteksi respons `401 Unauthorized` pada endpoint non-publik yang belum pernah di-retry (`requestOptions.extra['retried'] != true`).
   - Memakai `Completer<String?>? _refreshCompleter` sebagai mekanisme penguncian (*concurrency lock*) agar beberapa request `401` yang datang bersamaan hanya memicu **satu** panggilan `POST /auth/refresh/` dan seluruh request menunggu hasil token baru yang sama.
   - Menggunakan instance `Dio` baru yang terpisah (*clean Dio instance*) tanpa interceptor agar tidak terjadi *infinite loop* jika endpoint refresh gagal.
   - Jika token baru berhasil diperoleh, sesi diperbarui lewat `SessionStorage.saveSession(...)`, flag `extra['retried'] = true` diset, header `Authorization` diperbarui, dan request awal dijalankan ulang via `dio.fetch(requestOptions)`.
   - Jika `refresh_token` kosong, gagal, atau server tidak mengembalikan token baru, `_expireSession()` dijalankan: sesi lokal dihapus dan callback `onSessionExpired` memanggil `AuthController.handleSessionExpired()`, yang mengubah status menjadi `AuthStatus.unauthenticated` sehingga `go_router` otomatis mengarahkan ke `/login`.
3. **Pemetaan Kesalahan (`ApiException.fromDioException`)**:
   - Mengonversi error jaringan (timeout, `connectionError`) dan respons HTTP (`401`, `403`, `429`, `5xx`, serta validasi field JSON dari backend) menjadi objek `ApiException` yang membawa `statusCode`, `message`, dan `fieldErrors`.

---

## 5. Penyimpanan Token & Sesi Lokal
**Sumber:**
- `fishpro_mobile/lib/core/storage/session_storage.dart`

- **Abstraksi Kontrak (`SessionStorage`)**: mendefinisikan `readSession()`, `saveSession(StoredSession)`, dan `clearSession()`, sehingga implementasi produksi dapat diganti dengan implementasi tiruan (*fake*) saat pengujian widget/unit.
- **Implementasi Produksi (`SecureSessionStorage`)**: menggunakan `FlutterSecureStorage` dengan kunci `_sessionKey = 'fishpro_auth_session_v1'`.
- **Payload `StoredSession`**: menyimpan `token`, `refreshToken`, `userId`, `username`, `role`, dan `profile` (termasuk `role_avatar`) dalam format JSON.
- **Validasi Integritas**: jika JSON gagal di-decode atau `session.token` kosong saat `readSession()`, data rusak langsung dihapus via `clearSession()` dan mengembalikan `null`.

---

## 6. Cakupan Pengujian yang Tersedia Saat Ini
**Sumber:** `fishpro_mobile/test/widget_test.dart`

Terdapat 6 skenario pengujian otomatis (unit & widget test) menggunakan fake repository dan fake storage:
1. `MobileRole.tryFromApi only accepts owner and captain` (memastikan `admin`, `superadmin`, `regulator`, dan `null` ditolak).
2. `Login flow validates, rejects non-mobile roles, and routes owner & captain`.
3. `Register 3-step wizard validates per step and preserves state`.
4. `Forgot and Reset Password flow returns to Login with FormNote`.
5. `Login renders cleanly at 360dp width with 1.3 text scale`.
6. `Owner dashboard notification bell navigates to page and marks read`.

---

## 7. Fitur / Aspek yang Belum Ada atau Belum Terpenuhi
Berdasarkan pemeriksaan kode sumber, berikut beberapa hal yang belum tersedia dan perlu dicatat dalam penelitian:
1. **Pengujian End-to-End (Black-Box) terhadap Server Nyata & Interceptor `Dio`:**
   - Pengujian yang ada masih menggunakan *fake repository* dan *fake storage*; belum ada skenario pengujian otomatis maupun log uji black-box terhadap backend aktif (termasuk simulasi kedaluwarsa token -> `401` -> refresh -> retry otomatis -> gagal refresh -> redirect ke `/login`).
2. **Sub-Route Deklaratif untuk Tab Dashboard & Detail Kapal:**
   - Navigasi antar-tab pada `OwnerDashboardPage` dan `CaptainDashboardPage` (Beranda, Kapal, Riwayat Tangkapan, Pengaturan) serta tampilan `ShipDetailView` masih menggunakan state lokal (`_tabIndex`, `_selectedShip`), belum berupa sub-route URL deklaratif di `GoRouter`.
3. **Rute `/reset-password` Terpisah Tidak Terdaftar di `AppRouter`:**
   - Berkas `fishpro_mobile/lib/features/auth/presentation/reset_password_page.dart` masih ada di repositori, namun alur reset sandi 3 langkah sudah digabungkan ke `ForgotPasswordPage` (`/forgot-password`), sehingga `ResetPasswordPage` tidak digunakan di `AppRouter`.
4. **Pembaruan Token Proaktif (*Pre-emptive Refresh*):**
   - Mekanisme refresh token saat ini bersifat reaktif (menunggu respons `401` dari server), belum memeriksa masa berlaku token secara lokal sebelum request dikirim.
5. **Proteksi Tambahan Lapisan Jaringan & Klien:**
   - Belum diterapkan *SSL/Certificate Pinning* pada `Dio`, dan header `X-Client-App: fishpro-mobile` masih berupa konstanta teks statis di kode klien.
6. **Autentikasi Biometrik / PIN Lokal:**
   - Belum tersedia fitur kunci aplikasi lokal berbasis biometrik (sidik jari/wajah) saat membuka ulang sesi tersimpan.
