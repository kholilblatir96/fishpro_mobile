# Penerapan Autentikasi Berbasis Token dan Pembatasan Akses Berdasarkan Peran pada Aplikasi Mobile FishPro Menggunakan go_router dan Dio

*Implementation of Token-Based Authentication and Role-Based Access Restriction in the FishPro Mobile Application Using go_router and Dio*

**Penulis:** Kholilurrohman¹  
**Afiliasi:** *¹Jurusan Teknik Informatika, Fakultas Teknik, Universitas Islam Madura, Pamekasan, Jawa Timur*  
**Email / Corresponding Author:** `kholilurrohman667@gmail.com`

**Riwayat Artikel:** Naskah diterima: dd/mm/yyyy | Naskah direvisi: dd/mm/yyyy | Naskah diterbitkan: dd/mm/yyyy

**Lisensi:** Creative Commons License 4.0 (CC BY – NC)

---

**Abstract—** Digital transformation in fisheries management requires secure mobile access that differentiates operational privileges between ship owners and captains while excluding web-only administrative roles. This study presents the implementation of token-based authentication and role-based access control (RBAC) in the FishPro Mobile application built with Flutter, combining declarative routing via go_router and HTTP interception via Dio. On the client side, role validation restricts mobile entry exclusively to owner and captain roles through MobileRole enumeration, rejecting web administrative roles with HTTP 403 semantics and clearing local state. AuthController extends ChangeNotifier and binds to GoRouter via refreshListenable so route guards automatically enforce authentication states and prevent cross-role navigation between /owner and /captain routes. Network communication is centralized in ApiClient using Dio InterceptorsWrapper to inject Authorization Token headers on protected endpoints and handle 401 Unauthorized responses through a Completer-based concurrency lock and an isolated refresh Dio instance to prevent infinite retry loops. Session payloads and tokens are persisted using flutter_secure_storage. Automated widget and unit verification confirmed six functional test cases passed under simulated repositories, while an end-to-end black-box equivalence partitioning test plan is prepared for live server validation.

**Keywords—** Token-Based Authentication, Role-Based Access Control, Flutter, go_router, Dio, Black-Box Testing

**Intisari—** Transformasi digital pengelolaan perikanan tangkap menuntut akses aplikasi mobile yang aman dan mampu membedakan hak operasional antara pemilik kapal dan nahkoda sekaligus membatasi peran administratif khusus web. Penelitian ini membahas penerapan autentikasi berbasis token dan pembatasan akses berdasarkan peran (Role-Based Access Control) pada aplikasi mobile FishPro berbasis Flutter dengan mengombinasikan navigasi deklaratif go_router dan interceptor HTTP Dio. Pada sisi klien, validasi peran membatasi akses mobile hanya untuk peran owner dan captain melalui enumerasi MobileRole serta menolak peran web seperti admin, superadmin, dan regulator dengan status 403 dan pembersihan sesi lokal. AuthController mewarisi ChangeNotifier dan terhubung ke GoRouter melalui refreshListenable sehingga fungsi redirect otomatis menegakkan status autentikasi dan mencegah navigasi lintas peran antara rute /owner dan /captain. Komunikasi API dipusatkan pada ApiClient menggunakan InterceptorsWrapper Dio untuk menyisipkan header Authorization Token secara otomatis serta menangani respons 401 Unauthorized melalui mekanisme penguncian konkurensi berbasis Completer dan instance Dio terpisah guna mencegah pengulangan tak terbatas. Sesi dan token disimpan terenkripsi menggunakan flutter_secure_storage. Pengujian otomatis unit dan widget menunjukkan enam skenario uji berjalan baik dengan repositori tiruan, sedangkan rancangan skenario black-box equivalence partitioning disiapkan untuk pengujian server nyata.

**Kata Kunci—** Autentikasi Berbasis Token, Pembatasan Akses Berdasarkan Peran, Flutter, go_router, Dio, Black-Box Testing

## I. PENDAHULUAN

Perkembangan teknologi komputasi bergerak mendorong berbagai sektor layanan publik dan industri, termasuk sektor kelautan dan perikanan tangkap, untuk beralih ke sistem pemantauan berbasis aplikasi mobile yang terhubung secara langsung dengan layanan web melalui antarmuka pemrograman aplikasi (RESTful API) [1], [2]. Aplikasi FishPro Mobile dikembangkan menggunakan kerangka kerja Flutter sebagai antarmuka seluler bagi pelaku usaha perikanan tangkap untuk memantau armada kapal, kuota penangkapan, riwayat tangkapan, serta notifikasi operasional yang terintegrasi dengan backend Django REST Framework (fco-b). Dalam ekosistem FishPro, sistem memiliki lebih dari dua kategori pengguna: peran administratif tingkat pusat seperti admin, superadmin, dan regulator yang beroperasi pada Dashboard Web, serta peran operasional lapangan yaitu Pemilik Kapal (owner) dan Nahkoda (captain) yang mengakses layanan melalui perangkat bergerak.

Keberadaan multi-peran dalam satu layanan backend yang sama menimbulkan dua tantangan utama pada sisi klien mobile. Tantangan pertama adalah memastikan bahwa hanya peran yang berwenang untuk perangkat bergerak yang dapat memasuki sesi aplikasi, sementara akun administratif web tetap diblokir pada batas autentikasi klien untuk mencegah kebocoran permukaan antarmuka maupun eskalasi hak akses [3], [4]. Tantangan kedua adalah menjaga kontinuitas sesi dan keamanan kredensial token di jaringan seluler yang tidak stabil. Token autentikasi harus disimpan dalam media penyimpanan terenkripsi, disisipkan secara konsisten pada setiap permintaan terproteksi, dan diperbarui secara aman ketika masa berlakunya habis tanpa memicu pengulangan permintaan tak terbatas atau kondisi balapan (race condition) saat beberapa permintaan API gagal bersamaan dengan kode status 401 Unauthorized [5], [6].

Sejumlah penelitian terdahulu telah mengkaji penerapan autentikasi berbasis token dan pembatasan akses berbasis peran (Role-Based Access Control/RBAC) pada aplikasi berbasis layanan web dan mobile. Bucko dkk. [7] menunjukkan bahwa penguatan autentikasi berbasis JSON Web Token (JWT) dapat meminimalkan risiko pembajakan sesi dengan memvalidasi klaim pengguna secara konsisten pada arsitektur client-server. Shofiana dkk. [2] dan Ekayuda serta Suprihadi [8] mengimplementasikan autentikasi berbasis token pada REST API untuk aplikasi pemantauan dan layanan berlapis, sedangkan Ehab dan Salah [5] menekankan pentingnya mekanisme refresh token yang aman agar sesi tetap terjaga tanpa membuka celah penyalahgunaan token jangka panjang. Pada ranah kontrol akses mobile, Mpamugo dan Ansa [3] serta Abdul dkk. [9] membuktikan bahwa penerapan RBAC mampu membatasi hak akses antarperan secara efektif dan mencegah akses lintas peran yang tidak sah.

Selain aspek kontrol akses, manajemen penyimpanan lokal dan ketahanan API juga menjadi perhatian utama dalam literatur keamanan mobile. Musa dkk. [22] meninjau risiko penyimpanan data pada perangkat Android dan menegaskan pentingnya isolasi kredensial menggunakan mekanisme enkripsi tingkat sistem operasi. Idris dkk. [19] mengulas kerentanan API berdasarkan proyek OWASP API Security, khususnya celah otorisasi tingkat fungsi dan objek yang kerap muncul pada aplikasi multi-peran. Di sisi lain, Jang [6] serta Shofyan dan Shita [1] menganalisis kerentanan autentikasi berbasis token serta pentingnya perlindungan kriptografis dalam pertukaran token melalui RESTful API.

Pada sisi pengembangan Flutter, Wijayanto dan Sejati [10] menerapkan Clean Architecture untuk memisahkan lapisan jaringan, penyimpanan, dan presentasi, sementara Puryanto dan Akbar [11] menyoroti efisiensi manajemen state reaktif pada pembaruan antarmuka Flutter. Dari aspek keamanan aplikasi mobile di Indonesia, Priambodo dkk. [12] melakukan asesmen berbasis OWASP Top 10 Mobile Risks dan menemukan bahwa kelemahan penyimpanan data lokal serta kontrol sesi masih menjadi kerentanan utama. Namun, kajian-kajian tersebut umumnya membahas sisi backend secara terpisah atau sekadar konsumsi endpoint dasar tanpa mengintegrasikan navigasi deklaratif berbasis state (go_router) dengan interceptor HTTP terpusat (Dio) yang memiliki concurrency lock untuk pembaruan token dan pembatasan peran mobile secara simultan.

Berdasarkan celah tersebut, penelitian ini bertujuan merancang, menganalisis, dan mendokumentasikan penerapan autentikasi berbasis token dan pembatasan akses berdasarkan peran pada aplikasi FishPro Mobile menggunakan paket go_router dan Dio. Kontribusi utama artikel ini meliputi: (1) perancangan arsitektur navigasi deklaratif yang reaktif terhadap AuthController sehingga penjagaan rute (redirect guard) otomatis mencegah akses tidak sah maupun perpindahan lintas peran antara rute Pemilik Kapal dan Nahkoda; (2) perancangan klien HTTP terpusat menggunakan InterceptorsWrapper Dio dengan mekanisme Completer untuk mengoordinasikan refresh token secara aman; serta (3) penyusunan instrumen pengujian otomatis unit/widget dan matriks skenario pengujian Black-Box Equivalence Partitioning [13], [14] sebagai panduan validasi fungsional pada perangkat nyata.

## II. LANDASAN TEORI

### A. Flutter dan Arsitektur Navigasi Deklaratif (go_router)

Flutter merupakan kerangka kerja pengembangan aplikasi lintas platform yang mengompilasi kode Dart menjadi kode mesin asli sehingga mampu berjalan pada Android, iOS, web, dan desktop dari satu basis kode [15], [16]. Dalam arsitektur aplikasi modern, pemisahan lapisan jaringan, penyimpanan, dan antarmuka sangat menentukan kemudahan pemeliharaan kode [10]. Pada aspek perpindahan layar, Flutter mendukung pendekatan navigasi deklaratif yang memetakan keadaan aplikasi (application state) langsung ke tumpukan rute URL melalui paket resmi go_router [17].

Berbeda dengan navigasi imperatif konvensional yang memanggil Navigator.push atau Navigator.pop secara tersebar di dalam widget, go_router memusatkan seluruh definisi rute dan logika pengalihan dalam satu konfigurasi GoRouter. Fitur refreshListenable memungkinkan router mendengarkan objek ChangeNotifier seperti pengendali autentikasi sehingga fungsi redirect dievaluasi ulang setiap kali status sesi atau peran pengguna berubah [17]. Pendekatan ini selaras dengan prinsip pemisahan tanggung jawab dan menjaga sinkronisasi antara status sesi di memori dan halaman yang tampil di layar [11].

### B. Autentikasi Berbasis Token dan Mekanisme Refresh Token

Autentikasi berbasis token merupakan mekanisme verifikasi identitas nir-keadaan (stateless) atau semi-keadaan di mana server menerbitkan string token kriptografis setelah kredensial pengguna berhasil divalidasi [1], [18]. Klien kemudian menyertakan token tersebut pada header HTTP Authorization pada setiap permintaan ke endpoint yang dilindungi. Pada arsitektur RESTful API, pemisahan antara token akses berumur pendek dan refresh token diperlukan untuk membatasi dampak apabila token akses bocor, sekaligus tetap menjaga kenyamanan pengguna agar tidak perlu sering memasukkan ulang kata sandi [5], [19].

Untuk mengotomasi proses penyisipan dan pembaruan token di sisi klien Flutter, paket Dio menyediakan mekanisme InterceptorsWrapper yang mencegat siklus hidup permintaan (onRequest), respons (onResponse), dan kesalahan (onError) secara terpusat [20]. Apabila server mengembalikan status 401 Unauthorized, interceptor kesalahan dapat meminta token baru ke endpoint refresh secara transparan lalu mengulang permintaan awal yang tertunda [5], [20]. Tanpa mekanisme penguncian konkurensi, beberapa panggilan API paralel yang gagal bersamaan dapat memicu panggilan refresh ganda dan merusak konsistensi sesi.

### C. Pembatasan Akses Berdasarkan Peran (Role-Based Access Control)

Role-Based Access Control (RBAC) adalah model pengendalian akses yang mengaitkan izin operasi dan sumber daya ke dalam entitas peran (role), bukan langsung kepada masing-masing individu pengguna [3], [9]. Dalam arsitektur aplikasi terdistribusi yang melayani berbagai jenis pengguna, penerapan RBAC tidak hanya berlangsung di sisi server (middleware dan otorisasi API) [4], [8], tetapi juga perlu ditegakkan pada sisi klien agar antarmuka, menu navigasi, dan rute halaman yang disajikan sesuai dengan kewenangan peran pengguna [4], [21]. Prinsip Zero Trust dan OWASP API Security menegaskan bahwa verifikasi peran dan validasi otorisasi harus dilakukan secara konsisten guna mencegah kerentanan Broken Function Level Authorization maupun akses lintas peran [23], [24].

### D. Keamanan Penyimpanan Lokal dan Pengujian Black-Box

Salah satu risiko utama pada aplikasi mobile menurut OWASP Top 10 Mobile Risks adalah penyimpanan data sensitif secara tidak aman (Insecure Data Storage) [12], [23]. Menyimpan token autentikasi pada penyimpanan teks biasa seperti SharedPreferences berisiko dibaca oleh pihak tidak berwenang pada perangkat yang telah di-root. Oleh karena itu, paket flutter_secure_storage memanfaatkan fasilitas enkripsi perangkat keras bawaan sistem operasi seperti Android Keystore dan iOS Keychain [23].

Untuk memverifikasi kebenaran fungsional alur autentikasi, penjagaan rute, dan penolakan peran tanpa bergantung pada rincian internal implementasi, digunakan metode Black-Box Testing dengan teknik Equivalence Partitioning [13], [14], [24], [25]. Teknik ini mengelompokkan data masukan dan kondisi sistem ke dalam partisi kelas valid dan tidak valid guna merancang skenario uji yang ringkas namun representatif terhadap seluruh perilaku sistem [13].

### E. Perbandingan Pendekatan Navigasi dan Klien HTTP pada Flutter

Dalam ekosistem Flutter, pengembang dapat memilih antara paket http standar yang bersifat minimalis maupun Dio yang menyediakan fitur tingkat lanjut secara bawaan [20]. Paket http memerlukan pembungkus manual apabila aplikasi membutuhkan interceptor global, pembatalan permintaan, atau pembaruan token otomatis pada setiap respons 401. Sebaliknya, Dio memfasilitasi pemisahan logika lintas-permintaan (cross-cutting concerns) melalui InterceptorsWrapper, sehingga kode repositori fitur seperti AuthRepository dan DashboardRepository tetap bersih dari logika manipulasi header Authorization maupun penanganan token kedaluwarsa [18], [20].

Demikian pula pada lapisan navigasi, penggunaan Navigator imperatif (Navigator.push) rentan menimbulkan ketidaksinkronan antara tumpukan layar dan status autentikasi, terutama ketika sesi berakhir mendadak di tengah penggunaan aplikasi [17]. Dengan mengadopsi go_router, seluruh keputusan perpindahan rute dipusatkan dalam fungsi redirect yang dievaluasi ulang secara otomatis setiap kali AuthController memanggil notifyListeners(). Kombinasi ini mengurangi duplikasi pemeriksaan status login di setiap halaman dan mencegah kebocoran rute antar-peran pada aplikasi lintas platform [15], [16], [17].

Selain menjaga sinkronisasi status login, pemusatan navigasi pada GoRouter juga menyederhanakan pengujian regresi karena seluruh aturan pengalihan berada pada satu fungsi murni yang bergantung pada AuthStatus dan MobileRole. Ketika pengembang menambahkan rute baru pada aplikasi, pemeriksaan otorisasi secara otomatis mewarisi kebijakan penjagaan default tanpa perlu menyalin logika pengecekan token ke dalam setiap kelas halaman yang baru dibuat [10], [17].

## III. METODOLOGI PENELITIAN

Penelitian ini dilakukan dengan pendekatan rekayasa perangkat lunak deskriptif-analitis pada basis kode FishPro Mobile (versi 1.0.0+1, Dart SDK ^3.13.7). Tahapan penelitian meliputi: (1) analisis arsitektur autentikasi, daftar peran pengguna, konfigurasi go_router, interceptor Dio, dan penyimpanan token pada kode sumber; (2) pemetaan keterkaitan antar-komponen dan identifikasi celah keamanan maupun fitur yang belum tersedia; (3) eksekusi pengujian otomatis unit dan widget pada lingkungan pengujian lokal; serta (4) penyusunan matriks skenario pengujian Black-Box Equivalence Partitioning untuk validasi terhadap server backend aktif.

### A. Arsitektur Sistem dan Komponen Inti

Struktur modul autentikasi dan jaringan pada FishPro Mobile dibagi secara terpisah antara lapisan inti (core) dan lapisan fitur (features) sebagaimana dirangkum pada Tabel 1. Pembagian ini mengikuti prinsip pemisahan tanggung jawab sehingga pengujian dapat mengganti implementasi penyimpanan maupun repositori secara terisolasi.

**TABEL I. Pemetaan Komponen Inti Autentikasi, Navigasi, dan Jaringan**

| Komponen / Kelas | Berkas Sumber (lib/) | Tanggung Jawab Utama |
| --- | --- | --- |
| AppRoutes & AppRouter | core/router/app_router.dart | Definisi rute kanonik dan fungsi redirect berbasis AuthStatus & MobileRole |
| ApiClient | core/network/api_client.dart | Klien HTTP Dio, injeksi header Token, & refresh token dengan Completer lock |
| ApiException | core/network/api_exception.dart | Pemetaan DioException & kode HTTP (401, 403, 429, 5xx) ke pesan & fieldErrors |
| SecureSessionStorage | core/storage/session_storage.dart | Persistensi terenkripsi StoredSession via flutter_secure_storage |
| MobileRole & AuthResponse | features/auth/data/models/auth_models.dart | Enumerasi peran mobile (owner, captain) & parsing respons login/register |
| AuthRepository | features/auth/data/auth_repository.dart | Validasi peran mobile (403 jika ditolak), login, register, logout, & reset sandi |
| AuthController | features/auth/presentation/auth_controller.dart | State management reaktif (ChangeNotifier) untuk status sesi & error |

Hubungan interaksi antar-komponen tersebut diperlihatkan pada Gambar 1. Ketika aplikasi dijalankan, FishProApp menginisialisasi SecureSessionStorage, ApiClient, AuthRepository, AuthController, dan AppRouter, serta mengaitkan callback onSessionExpired milik ApiClient ke metode AuthController.handleSessionExpired().

*Gambar. 1. Arsitektur integrasi AuthController, AppRouter (go_router), ApiClient (Dio), dan SecureSessionStorage pada FishPro Mobile.*

### B. Desain Pembatasan Peran dan Guard go_router

Pembatasan peran pada FishPro Mobile diterapkan secara berlapis pada lapisan data dan lapisan navigasi. Pada lapisan data, enum MobileRole hanya mendefinisikan dua nilai sah: owner (Pemilik Kapal) dan captain (Nahkoda). Fungsi MobileRole.tryFromApi(String? value) mengembalikan null apabila nilai peran dari backend adalah admin, superadmin, regulator, atau nilai tidak dikenal. Ketika login atau registrasi menghasilkan peran di luar MobileRole, AuthRepository._validateAndPersist() langsung memanggil clearSession() dan melempar ApiException berstatus 403 agar akun administratif web diarahkan ke Dashboard Web.

Pada lapisan navigasi, AppRouter mendaftarkan authController ke parameter refreshListenable pada GoRouter. Tabel 2 merangkum aturan evaluasi fungsi redirect berdasarkan tiga nilai AuthStatus yaitu checking, unauthenticated, dan authenticated.

**TABEL II. Aturan Evaluasi Redirect Guard pada AppRouter**

| AuthStatus | Kondisi Rute Asal | Aksi Redirect go_router |
| --- | --- | --- |
| checking | Semua rute selain /splash | Arahkan ke /splash |
| unauthenticated | Publik (/login, /register, /forgot-password) | Izinkan (return null) |
| unauthenticated | Selain rute publik (/owner, /captain, dll.) | Paksa ke /login |
| authenticated | role == null | Paksa ke /login |
| authenticated | /splash, /login, atau /register | Arahkan ke homeRoute (/owner atau /captain) |
| authenticated | /owner saat role != owner | Tolak lintas peran, kembalikan ke /captain |
| authenticated | /captain saat role != captain | Tolak lintas peran, kembalikan ke /owner |

Alur transisi status autentikasi dan keterkaitannya dengan keputusan pengalihan rute pada go_router diilustrasikan pada Gambar 2. Diagram ini memperlihatkan bagaimana status awal checking menahan pengguna di layar pembuka (/splash) hingga proses restoreSession() selesai, serta bagaimana perubahan status akibat login, penolakan peran administratif web, maupun kegagalan refresh token memicu evaluasi ulang rute secara otomatis.

*Gambar. 2. Diagram transisi status autentikasi (AuthStatus) dan pembatasan rute berbasis peran pada go_router.*

### C. Desain Interceptor Dio dan Penanganan Token Kedaluwarsa

Seluruh komunikasi HTTP menggunakan konfigurasi BaseOptions pada ApiClient dengan header tetap Content-Type, Accept, dan X-Client-App bernilai fishpro-mobile. Interceptor onRequest memeriksa apakah path tujuan termasuk daftar jalur publik (_publicAuthPaths: /auth/login/, /auth/register/, /auth/refresh/). Untuk selain jalur publik, token dibaca dari SessionStorage dan disisipkan sebagai header Authorization: Token <token>.

Mekanisme penanganan kegagalan token pada interceptor onError ditunjukkan pada Gambar 3. Apabila server mengembalikan HTTP 401 pada permintaan non-publik yang belum pernah diulang (extra["retried"] != true), ApiClient memanggil _tryRefreshToken(). Penggunaan Completer<String?> memastikan bahwa apabila beberapa permintaan bersamaan gagal dengan 401, hanya satu permintaan POST /auth/refresh/ yang dikirim melalui instance Dio baru yang bersih tanpa interceptor agar tidak terjadi perulangan tanpa akhir. Jika pembaruan berhasil, token baru disimpan dan permintaan awal dijalankan ulang via dio.fetch(). Sebaliknya, jika pembaruan gagal, _expireSession() menghapus sesi lokal dan memicu pengalihan otomatis ke halaman login.

*Gambar. 3. Diagram alur penanganan respons 401 Unauthorized dan penguncian konkurensi refresh token menggunakan Completer pada ApiClient Dio.*

### D. Penanganan Kesalahan Terpusat (ApiException)

Selain mengelola token, keandalan komunikasi jaringan pada aplikasi mobile bergantung pada konsistensi penanganan kesalahan. Kelas ApiException pada core/network/api_exception.dart membungkus seluruh galat DioException menjadi representasi terstruktur yang memuat statusCode, pesan ramah pengguna (message), serta peta kesalahan per bidang masukan (fieldErrors). Pemetaan ini memprioritaskan payload pesan asli dari backend Django REST Framework sebelum jatuh ke pesan bawaan per kode status HTTP sebagaimana dirangkum pada Tabel 3.

**TABEL V. Pemetaan Kondisi Jaringan dan Kode HTTP pada ApiException**

| Jenis Galat / Kode | Kondisi Pemicu | Perilaku Sistem & Umpan Balik UI |
| --- | --- | --- |
| Timeout | connectionTimeout / sendTimeout / receiveTimeout | Menampilkan pesan batas waktu habis tanpa menghapus sesi |
| Connection Error | Server tidak terjangkau atau jaringan terputus | Menampilkan pesan kegagalan koneksi ke server FishPro |
| HTTP 401 | Token tidak valid atau sesi kedaluwarsa | Interceptor mencoba refresh token; jika gagal, redirect ke /login |
| HTTP 403 | Peran non-mobile (admin/regulator) atau izin ditolak | Penolakan akses; jika saat login/register, sesi lokal dibersihkan |
| HTTP 429 | Batas percobaan (rate limit) terlampaui | Menampilkan pesan peringatan untuk menunggu sebelum mencoba ulang |
| HTTP 5xx | Gangguan internal pada server backend | Menampilkan pesan gangguan server beserta kode status |

### E. Keamanan Penyimpanan Sesi (SecureSessionStorage)

Pada lapisan persistensi, kontrak abstrak SessionStorage memisahkan antarmuka penyimpanan dari implementasi produksi SecureSessionStorage. Implementasi produksi memanfaatkan flutter_secure_storage untuk menyimpan objek JSON StoredSession di bawah kunci fishpro_auth_session_v1, yang mencakup token akses, refreshToken, userId, username, role, serta data profil termasuk role_avatar SVG dari server. Ketika aplikasi dibuka ulang, readSession() memvalidasi keterbacaan JSON dan memastikan field token tidak kosong; apabila ditemukan data korup atau tidak lengkap, clearSession() segera dijalankan guna mencegah kegagalan deserialisasi berulang [22].

### F. Rancangan Pengujian Black-Box Equivalence Partitioning

Guna melengkapi pengujian unit/widget tiruan yang telah tersedia, dirancang matriks skenario pengujian Black-Box menggunakan teknik Equivalence Partitioning yang mencakup partisi masukan valid, tidak valid, penolakan peran web, pengalihan rute go_router, pembaruan token Dio, serta ketahanan penyimpanan sesi lokal.

### G. Strategi Injeksi Dependensi untuk Pengujian Terisolasi

Agar modul autentikasi dan navigasi dapat diuji secara deterministik tanpa bergantung pada jaringan maupun penyimpanan perangkat keras asli, widget akar FishProApp pada lib/app.dart dirancang menerima parameter opsional sessionStorage, apiClient, authController, dashboardRepository, dan notificationsRepository. Pada lingkungan produksi, parameter tersebut otomatis diisi oleh implementasi nyata (SecureSessionStorage dan ApiClient), sedangkan pada lingkungan pengujian widget_test.dart, pengembang dapat menyuntikkan objek tiruan (FakeSessionStorage dan FakeAuthRepository) untuk memverifikasi perilaku GoRouter, validasi peran MobileRole, serta responsivitas antarmuka secara cepat dan terulang [13], [14], [24], [25].

Pada mekanisme keluar sesi (logout), AuthRepository.logout() menerapkan pendekatan best-effort dengan tetap mengirim permintaan POST /auth/logout/ ke server, namun membungkusnya dalam blok try-catch-finally sehingga clearSession() pada SecureSessionStorage selalu dieksekusi meskipun token di server telah kedaluwarsa atau perangkat sedang luring. Setelah penyimpanan lokal bersih, AuthController menyetel status menjadi AuthStatus.unauthenticated dan memanggil notifyListeners() agar AppRouter segera mengarahkan pengguna kembali ke halaman masuk tanpa menyisakan data sesi di memori.

### H. Kriteria Evaluasi Pengujian Black-Box

Setiap skenario pada matriks pengujian Black-Box dirancang berdasarkan partisi ekuivalensi kelas masukan dan kondisi status sesi [13], [14]. Partisi masukan terbagi atas kredensial valid peran mobile (owner dan captain), kredensial valid peran non-mobile (admin, superadmin, dan regulator), kredensial tidak valid, manipulasi rute lintas peran, serta kondisi token kedaluwarsa (HTTP 401) baik pada permintaan tunggal maupun paralel. Kriteria keberhasilan pengujian ditentukan apabila keluaran aktual (perilaku navigasi go_router, pembaruan token Dio, dan status penyimpanan SecureSessionStorage) sesuai sepenuhnya dengan hasil yang diharapkan pada setiap kasus uji, dengan persentase kelulusan fungsional dihitung dari rasio skenario berstatus lulus terhadap total skenario [23], [24].

## IV. HASIL DAN ANALISIS

### A. Hasil Implementasi pada Aplikasi FishPro Mobile

Penelaahan terhadap kode sumber menunjukkan bahwa konfigurasi autentikasi dan pembatasan peran telah terimplementasi secara terpusat pada 53 berkas Dart di direktori fishpro_mobile/lib/. Pada alur autentikasi awal, SplashPage ditampilkan selama AuthController.initialize() memeriksa sesi tersimpan di SecureSessionStorage dengan kunci fishpro_auth_session_v1. Apabila JSON sesi rusak atau token bernilai kosong, readSession() langsung membersihkan penyimpanan dan mengembalikan null sehingga pengguna diarahkan ke /login.

Pada antarmuka pengguna, halaman autentikasi (/login, /register, dan /forgot-password) menggunakan transisi tirai berwarna navy (#0E1F4D) berdurasi 600 ms melalui CustomTransitionPage yang menghormati pengaturan aksesibilitas DisableAnimations. Khusus pada proses registrasi, opsi tipe pemilik (Perorangan atau Perusahaan) hanya aktif ketika peran Pemilik Kapal dipilih. Setelah autentikasi berhasil, pengguna Pemilik Kapal hanya dapat mengakses OwnerDashboardPage (/owner) dengan fitur ringkasan armada, daftar kapal, riwayat tangkapan, serta pengaturan, sedangkan Nahkoda hanya diarahkan ke CaptainDashboardPage (/captain) yang berfokus pada kapal tugasnya.

Pada alur registrasi multi-langkah (RegisterPage dan RegisterWizardController), pengguna diwajibkan memilih peran terlebih dahulu antara Pemilik Kapal dan Nahkoda sebelum melanjutkan ke pengisian data diri serta kata sandi. Pemisahan payload berdasarkan peran memastikan field owner_type (individual atau company) hanya dikirim ketika peran Pemilik Kapal dipilih. Sementara itu, alur pemulihan kata sandi pada ForgotPasswordPage membagi proses menjadi tiga tahap berurutan: permintaan OTP (/auth/reset-password/request/), verifikasi OTP enam digit untuk memperoleh reset_token (/auth/reset-password/verify/), serta konfirmasi sandi baru (/auth/reset-password/confirm/).

Pemisahan otorisasi juga terlihat nyata pada pemuatan data dashboard setelah autentikasi. OwnerDashboardPage mengambil data ringkasan armada, rata-rata kuota seluruh kapal, total tangkapan, dan tagihan PNBP melalui DashboardRepository.fetchOwnerDashboard(), serta menyediakan empat tab navigasi (Beranda, Kapal, Riwayat Tangkapan, dan Pengaturan). Sebaliknya, CaptainDashboardPage hanya memuat informasi kapal tugas tunggal dan kuota penangkapan nahkoda melalui fetchCaptainDashboard(). Apabila pengguna mencoba memodifikasi URL secara manual ke rute peran lain, penjagaan redirect pada AppRouter langsung mengembalikan pengguna ke rute asalnya.

Sinkronisasi data pengguna setelah pembaruan profil juga dikelola melalui AuthRepository.updateProfile() dengan mengirimkan permintaan PATCH /auth/profile/ melalui ApiClient. Apabila respons server berhasil, profil lokal pada StoredSession diperbarui secara inkremental termasuk atribut role_avatar SVG yang dikelola oleh backend, lalu disimpan kembali ke SecureSessionStorage sebelum AuthController memperbarui tampilan dashboard secara reaktif tanpa perlu melakukan login ulang.

### B. Hasil Pengujian Otomatis Unit dan Widget (Lingkungan Terisolasi)

Pengujian otomatis yang tersedia pada berkas fishpro_mobile/test/widget_test.dart dijalankan ulang setelah penataan struktur proyek menggunakan perintah flutter analyze dan flutter test. Hasil analisis statis menunjukkan tidak ada isu lint maupun tipe (No issues found!), sementara seluruh enam kasus uji pada widget_test.dart berhasil lulus menggunakan repositori tiruan dan penyimpanan memori tiruan, sebagaimana dirincikan pada Tabel 3.

**TABEL V. Hasil Eksekusi Pengujian Otomatis Unit dan Widget (flutter test)**

| No | Skenario Uji (widget_test.dart) | Target Komponen | Hasil |
| --- | --- | --- | --- |
| 1 | MobileRole.tryFromApi hanya menerima owner dan captain (menolak admin, superadmin, regulator, null) | MobileRole | Lulus |
| 2 | Validasi login, penolakan peran non-mobile (403), serta routing owner dan captain | AuthController & AppRouter | Lulus |
| 3 | Wizard registrasi 3 langkah memvalidasi tiap tahap dan menjaga state input | RegisterPage & Wizard | Lulus |
| 4 | Alur lupa kata sandi & reset sandi kembali ke Login dengan FormNote sukses | ForgotPasswordPage | Lulus |
| 5 | Tampilan halaman Login responsif pada lebar 360dp dengan text scale 1,3 | LoginPage | Lulus |
| 6 | Ikon lonceng notifikasi dashboard owner menavigasi ke /notifications dan menandai terbaca | AppRouter & Dashboard | Lulus |

### C. Matriks Pengujian Black-Box End-to-End (Untuk Pengujian Server Aktif)

Karena pengujian pada Tabel 4 masih menggunakan objek tiruan (fake) dan belum menguji integrasi langsung dengan server backend fco-b maupun skenario konkurensi jaringan nyata, disusun matriks uji Black-Box Equivalence Partitioning pada Tabel 5 untuk dijalankan secara langsung pada perangkat uji terhadap backend aktif.

**TABEL V. Matriks Skenario Pengujian Black-Box Autentikasi, go_router, dan Dio**

| ID | Skenario & Partisi Masukan | Hasil yang Diharapkan | Hasil Aktual |
| --- | --- | --- | --- |
| BB-01 | Login dengan kredensial valid peran owner | Token tersimpan di SecureStorage; redirect otomatis ke /owner | [DIISI HASIL UJI] |
| BB-02 | Login dengan kredensial valid peran captain | Token tersimpan di SecureStorage; redirect otomatis ke /captain | [DIISI HASIL UJI] |
| BB-03 | Login dengan kredensial valid peran admin/regulator | Ditolak dengan HTTP 403 & toast error; sesi dibersihkan; tetap di /login | [DIISI HASIL UJI] |
| BB-04 | Login dengan password salah atau field kosong | Field error tampil; tidak ada sesi tersimpan; tetap di /login | Lulus (API live HTTP 400; 517–543 ms; field error sesuai) |
| BB-05 | Akses langsung rute /owner saat login sebagai captain | AppRouter redirect guard memaksa kembali ke /captain | [DIISI HASIL UJI] |
| BB-06 | Akses rute terproteksi (/owner) saat belum login | AppRouter redirect guard mengalihkan ke /login | [DIISI HASIL UJI] |
| BB-07 | Request terproteksi saat token kedaluwarsa (HTTP 401), refresh_token valid | Dio memanggil /auth/refresh/ 1 kali, menyimpan token baru, dan retry sukses | [DIISI HASIL UJI] |
| BB-08 | Beberapa request paralel mendapat 401 bersamaan | Completer mengunci refresh sehingga hanya 1 panggilan /auth/refresh/ dikirim | [DIISI HASIL UJI] |
| BB-09 | Respons 401 saat refresh_token juga tidak valid/kedaluwarsa | clearSession() dijalankan; onSessionExpired mengarahkan ke /login | [DIISI HASIL UJI] |
| BB-10 | Menutup dan membuka ulang aplikasi setelah login valid | SplashPage memulihkan sesi dari SecureStorage dan langsung ke dashboard peran | [DIISI HASIL UJI] |

### D. Analisis Keterbatasan Implementasi dan Temuan Celah

Berdasarkan penelaahan kode pada Tahap 1, ditemukan lima keterbatasan teknis yang menjadi catatan penting bagi pengembangan lanjutan. Pertama, pengujian otomatis yang ada belum menyertakan uji integrasi untuk interceptor 401 Dio beserta Completer concurrency lock terhadap mock HTTP adapter maupun server nyata. Kedua, navigasi antar-tab pada dashboard (Beranda, Kapal, Riwayat Tangkapan, Pengaturan) serta halaman detail kapal (ShipDetailView) masih dikelola melalui state lokal widget (_tabIndex dan _selectedShip), belum sebagai sub-route URL deklaratif di GoRouter sehingga belum mendukung deep linking langsung ke kapal tertentu.

Ketiga, terdapat berkas reset_password_page.dart yang belum didaftarkan pada AppRouter karena alur 3 langkah lupa sandi sudah digabungkan langsung ke ForgotPasswordPage. Keempat, mekanisme refresh token pada ApiClient bersifat reaktif (menunggu HTTP 401) dan belum melakukan pembaruan proaktif sebelum token kedaluwarsa. Kelima, lapisan klien belum menerapkan SSL/Certificate Pinning serta masih mencantumkan header statis X-Client-App: fishpro-mobile yang dapat diekstrak melalui rekayasa balik biner aplikasi apabila tidak dikombinasikan dengan verifikasi integritas perangkat di sisi server.

### E. Evaluasi Kesesuaian terhadap Standar OWASP Mobile dan API Security

Jika ditinjau menggunakan acuan kerentanan OWASP Mobile Top 10 dan OWASP API Security [12], [19], arsitektur FishPro Mobile telah memenuhi beberapa kontrol mitigasi utama. Pertama, risiko Insecure Data Storage dimitigasi dengan menghindari SharedPreferences teks biasa dan mengandalkan SecureSessionStorage berbasis Android Keystore serta iOS Keychain [23]. Kedua, risiko Broken Function Level Authorization dan eskalasi hak akses pada klien ditekan melalui validasi eksplisit MobileRole serta redirect guard lintas peran pada AppRouter [3], [19]. Ketiga, risiko sesi tidak konsisten akibat kegagalan token secara paralel ditangani melalui penguncian Completer dan instance Dio terpisah pada ApiClient [5], [20]. Meskipun demikian, ketahanan terhadap serangan Man-in-the-Middle (MitM) dan ekstraksi metadata klien tetap memerlukan penguatan tambahan pada sisi transportasi dan backend.

### F. Rekomendasi Penguatan Arsitektur dan Keamanan Lanjutan

Untuk menjawab lima keterbatasan teknis yang teridentifikasi pada analisis implementasi, dirumuskan peta jalan penguatan arsitektur pada tiga lapisan utama. Pada lapisan navigasi, migrasi tab dashboard dan halaman detail kapal ke sub-route deklaratif menggunakan ShellRoute pada go_router akan memungkinkan pelestarian state tab sekaligus mendukung tautan dalam (deep linking) langsung menuju kapal tertentu seperti /owner/ships/:id [17]. Selain itu, berkas reset_password_page.dart yang tidak lagi digunakan sebaiknya dibersihkan atau disatukan secara resmi agar tidak membingungkan pemeliharaan basis kode.

Pada lapisan jaringan dan keamanan token, penggunaan header statis X-Client-App pada ApiClient perlu dikombinasikan dengan mekanisme verifikasi integritas aplikasi (seperti Play Integrity API atau App Attest) serta penerapan SSL/Certificate Pinning pada Dio guna menahan upaya intersepsi lalu lintas HTTPS [12], [19], [22]. Mekanisme pembaruan token juga dapat ditingkatkan dari pola reaktif (menunggu 401) menjadi pola proaktif berbasis jadwal kedaluwarsa, sehingga pengguna tidak mengalami jeda permintaan akibat kegagalan awal sebelum retry dijalankan [5]. Terakhir, penambahan kunci biometrik lokal sebelum memulihkan sesi dari SecureSessionStorage dapat memberikan lapisan perlindungan tambahan apabila perangkat berpindah tangan.

Selain itu, pemisahan pesan galat di level bidang masukan (fieldErrors) melalui ApiException memungkinkan antarmuka formulir login, registrasi, maupun pembaruan profil menyoroti kolom yang bermasalah secara presisi disertai notifikasi toast non-pemblokir. Pola ini menjaga pengalaman pengguna tetap responsif bahkan ketika terjadi penolakan peran administratif web (HTTP 403), batas percobaan terlampaui (HTTP 429), ataupun gangguan koneksi sementara.

### G. Implikasi Praktis bagi Pengembangan Aplikasi Sektor Perikanan

Dari sisi praktis, pola integrasi go_router dan Dio yang diterapkan pada FishPro Mobile memberikan cetak biru yang dapat direplikasi pada aplikasi layanan publik maupun logistik maritim lain yang memisahkan portal administratif web dan aplikasi operasional lapangan. Pemilik kapal dan nahkoda memperoleh antarmuka yang terfokus sesuai tugas masing-masing tanpa terbebani fitur administratif, sementara mekanisme pembaruan token otomatis menjaga kesinambungan pencatatan serta pemantauan kuota meskipun pengguna berpindah dari wilayah jangkauan jaringan pesisir yang fluktuatif [2], [18].

## V. KESIMPULAN

Penerapan autentikasi berbasis token dan pembatasan akses berdasarkan peran pada aplikasi FishPro Mobile telah berhasil diintegrasikan secara terstruktur melalui kombinasi go_router, Dio, dan flutter_secure_storage. Pengaitan AuthController ke GoRouter menggunakan refreshListenable memungkinkan penjagaan rute berjalan reaktif dan konsisten untuk memisahkan akses Pemilik Kapal (/owner) dan Nahkoda (/captain), sekaligus menolak peran web seperti admin, superadmin, dan regulator sejak lapisan AuthRepository. Sementara itu, sentralisasi komunikasi jaringan pada ApiClient Dio mempermudah penyisipan token dan penanganan 401 Unauthorized secara aman dengan bantuan Completer concurrency lock.

Pengujian statis dan enam skenario pengujian otomatis unit/widget menunjukkan bahwa mekanisme validasi peran, alur autentikasi, serta pengalihan rute dasar berfungsi sesuai rancangan pada lingkungan terisolasi. Untuk penelitian selanjutnya (future work), disarankan untuk: (1) mengeksekusi seluruh skenario Black-Box pada Tabel 5 terhadap server backend aktif serta menambahkan unit test interceptor Dio menggunakan mock HTTP adapter; (2) memigrasikan navigasi tab dashboard dan detail kapal ke sub-route deklaratif ShellRoute pada go_router; serta (3) memperkuat keamanan klien melalui SSL/Certificate Pinning dan autentikasi biometrik lokal.

Selain itu, integrasi pengujian otomatis berbasis CI/CD pada setiap pembaruan kode di repositori FishPro Mobile direkomendasikan agar validasi statis dan seluruh skenario pengujian unit maupun integrasi interceptor Dio selalu terjaga sebelum rilis ke perangkat pengguna. Dengan demikian, keandalan kontrol akses berbasis peran dan keamanan pengelolaan token dapat dipertahankan secara berkelanjutan seiring penambahan fitur baru pada ekosistem aplikasi perikanan FishPro.

## UCAPAN TERIMA KASIH

Penulis mengucapkan terima kasih kepada pihak pengembang ekosistem FishPro serta seluruh pihak di lingkungan akademik yang telah memberikan dukungan sarana, masukan teknis, dan bimbingan selama proses analisis dan penyusunan naskah penelitian ini.

## KONFLIK KEPENTINGAN

Para penulis menyatakan tidak ada konflik kepentingan finansial maupun pribadi terkait dengan publikasi artikel ini.

## PENDANAAN

Penelitian ini tidak mendapatkan dukungan keuangan spesifik dari lembaga pendanaan sektor publik, komersial, atau nirlaba.

## DEKLARASI PENGGUNAAN ALAT AI

Selama penyiapan naskah ini, penulis menggunakan asisten AI (Claude/Antigravity) untuk membantu penelaahan struktur kode sumber, penelusuran serta verifikasi metadata referensi, dan penyempurnaan tata bahasa draf awal. Setelah menggunakan alat ini, penulis menelaah, memverifikasi keakuratan seluruh isi teknis serta rujukan secara mandiri, dan bertanggung jawab penuh atas keseluruhan isi publikasi.

## KONTRIBUSI PENULIS

Penulis utama merancang ide penelitian, menyusun metodologi analisis serta skenario pengujian, melakukan verifikasi implementasi aplikasi, dan menyusun naskah akhir artikel. Seluruh penulis telah membaca, menelaah, dan menyetujui versi final manuskrip ini.

## DAFTAR PUSTAKA

- [1] F. Shofyan dan R. T. Shita, “Implementasi Web Service Restful API dengan Autentikasi Personal Access Tokens dan Algoritma AES 256,” Jurnal Ticom: Technology of Information and Communication, vol. 12, no. 3, hal. 108–114, 2024, doi: 10.70309/ticom.v12i3.130.
- [2] D. A. Shofiana, S. S. Mardiansyah, M. I. Parabi, dan A. Syarif, “Implementasi REST API Menggunakan JSON WEB Token (JWT) Pada Sistem Monitoring KPI Berbasis Mobile di PT Industri Kereta API (Persero),” Jurnal Komputasi, vol. 12, no. 2, hal. 101–111, 2024, doi: 10.23960/komputasi.v12i2.272.
- [3] E. Mpamugo dan G. O. Ansa, “Enhancing Network Security in Mobile Applications with Role-Based Access Control,” Journal of Information Systems and Informatics, vol. 6, no. 3, hal. 1872–1899, 2024, doi: 10.51519/journalisi.v6i3.863.
- [4] L. C. Dale, A. Wibowo, K. Indiyah, dan G. Wardjono, “CashMate: Perancangan Sistem Manajemen Kas UMKM Berbasis Multi-Role dengan Role-Based Access Control,” Jurnal Penelitian dan Pengabdian Masyarakat, vol. 4, no. 4, hal. 3307–3318, 2026, doi: 10.61231/z3jcx451.
- [5] W. Ehab dan N. Salah, “Managing a Secure Refresh Token Implementation with JSON Web Token in REST API,” International Journal of Wireless and Ad Hoc Communication, vol. 2, no. 1, hal. 1–20, 2021, doi: 10.54216/ijwac.020101.
- [6] S.-W. Jang, “Vulnerabilities and Encryption Applications of JWT-Based Authentication Methods,” Journal of Information Systems Engineering & Management, vol. 10, no. 8s, hal. 377–384, 2025, doi: 10.52783/jisem.v10i8s.1055.
- [7] A. Bucko, K. Vishi, B. Krasniqi, dan B. Rexha, “Enhancing JWT Authentication and Authorization in Web Applications Based on User Behavior History,” Computers, vol. 12, no. 4, hal. 78, 2023, doi: 10.3390/computers12040078.
- [8] G. Ekayuda dan S. Suprihadi, “Layered Security Model for JWT-Based Authentication and Authorization in Golang Echo REST APIs,” International Journal Software Engineering and Computer Science (IJSECS), vol. 6, no. 1, hal. 150–158, 2026, doi: 10.35870/ijsecs.v6i1.6692.
- [9] A. M. Abdul, A. A. K. Mohammad, P. V. Reddy, dan P. Nuthakki, “Enhancing Security of Mobile Cloud Computing by Trust- and Role-Based Access Control,” Scientific Programming, vol. 2022, hal. 1–10, 2022, doi: 10.1155/2022/9995023.
- [10] R. A. Wijayanto dan R. H. P. Sejati, “Implementing Flutter Clean Architecture for Mobile Tourism Application Development,” International Journal of Computer Applications, vol. 185, no. 39, hal. 23–30, 2023, doi: 10.5120/ijca2023923197.
- [11] J. A. Puryanto dan H. Akbar, “Performance Analysis of Provider and Riverpod State Management Library on Flutter Applications,” Journal of Technology and Informatics (JoTI), vol. 7, no. 2, hal. 190–200, 2025, doi: 10.37802/joti.v7i2.1164.
- [12] D. F. Priambodo, M. Hasbi, dan M. S. Malacca, “Security Assessment Aplikasi Mobile Pemerintahan dengan Acuan OWASP Top 10 Mobile Risks,” Jurnal Edukasi dan Penelitian Informatika (JEPIN), vol. 8, no. 3, hal. 560–571, 2022, doi: 10.26418/jp.v8i3.58192.
- [13] A. D. Frayudha, I. R. Pande, dan M. B. Juwita, “Implementation of Black Box Testing with the Application of Equivalence Partitioning Techniques in the M-Magazine Android Application at Semen Gresik High School,” Elinvo (Electronics Informatics and Vocational Education), vol. 9, no. 1, hal. 134–143, 2024, doi: 10.21831/elinvo.v9i1.70382.
- [14] E. Novalia dan A. Voutama, “Black Box Testing dengan Teknik Equivalence Partitions Pada Aplikasi Android M-Magazine Mading Sekolah,” Syntax: Jurnal Informatika, vol. 11, no. 1, hal. 23–35, 2022, doi: 10.35706/syji.v11i01.6413.
- [15] B. Suri, S. Taneja, I. Bhanot, dan H. Sharma, “Cross-Platform Empirical Analysis of Mobile Application Development Frameworks: Kotlin, React Native and Flutter,” dalam Proc. ICIMMI, 2022, hal. 1–6, doi: 10.1145/3590837.3590897.
- [16] R. Azilah, F. A. Huda, dan L. Fanani, “Pengembangan Aplikasi Berbagi Makanan (Food Sharing) Berbasis Mobile Menggunakan Framework Flutter,” Jurnal Informatika Polinema, vol. 10, no. 4, hal. 453–462, 2024, doi: 10.33795/jip.v10i4.4967.
- [17] Flutter Team. (2025) go_router: A declarative router for Flutter using URLs. [Online]. Tersedia: https://pub.dev/packages/go_router
- [18] A. K. Asshifa, B. A. Herlambang, K. Latifah, dan M. A. Muhshi, “Implementation of BPS RESTful API on Flutter-Based DALEM Mobile Application for Statistical Data Access Efficiency,” Jurnal Sisfokom (Sistem Informasi dan Komputer), vol. 15, no. 3, hal. 371–377, 2026, doi: 10.32736/sisfokom.v15i3.2646.
- [19] M. Idris, I. Syarif, dan I. Winarno, “Web Application Security Education Platform Based on OWASP API Security Project,” EMITTER International Journal of Engineering Technology, vol. 10, no. 2, hal. 246–261, 2022, doi: 10.24003/emitter.v10i2.705.
- [20] CFUG. (2025) dio: A powerful HTTP networking package for Dart/Flutter. [Online]. Tersedia: https://pub.dev/packages/dio
- [21] R. Wardhana, D. Kiswanto, S. P. P. Halawa, dan M. I. Drilanang, “Rancang Bangun Sistem Login Zero Trust Architecture dengan Integrasi Data Lifecycle Management (DLM) pada Aplikasi Web Siakad,” Jurnal Nasional Komputasi dan Teknologi Informasi (JNKTI), vol. 8, no. 6, hal. 3049–3059, 2025, doi: 10.32672/jnkti.v8i6.9947.
- [22] H. S. Musa, M. Krichen, A. A. Altun, dan M. Ammi, “Survey on Blockchain-Based Data Storage Security for Android Mobile Applications,” Sensors, vol. 23, no. 21, hal. 8749, 2023, doi: 10.3390/s23218749.
- [23] Y. I. Melani dan M. Mahmud, “Black Box Testing Using Equivalence Partition Method in Sintana Application,” Atlantis Highlights in Engineering, vol. 7, hal. 529–535, 2021, doi: 10.2991/ahe.k.210205.089.
- [24] G. W. Sasmito dan M. A. Mutasodirin, “Black Box Testing with Equivalence Partitions Techniques in Transcrop Applications,” dalam Proc. IC2IE, 2023, hal. 53–58, doi: 10.1109/ic2ie60547.2023.10331562.