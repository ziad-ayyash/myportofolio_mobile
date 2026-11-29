Nama : Muhammad Ziad Ayyash

NPM : 2506594364

Kelas : PBP C

[![CI](https://github.com/ziad-ayyash/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/ziad-ayyash/myportofolio_mobile/actions/workflows/main.yaml)

---
## Backend & Deployement

- Django Backend Repository: https://github.com/ziad-ayyash/myportofolio/
- PWS: https://muhammad-ziad51-myportofolio.pws.cs.ui.ac.id/

---
## Setup Instructions

Ensure a compatible Flutter SDK is installed on your device.

1. Clone the repository, then navigate to its directory.
   ```sh
   git clone https://github.com/ziad-ayyash/myportofolio_mobile.git
   cd myportofolio_mobile
   ```

2. Install dependencies
   ```sh
   flutter pub get
   ```

3. Generate serialization files
   ```sh
   dart run build_runner build --delete-conflicting-outputs
   ```
4. Start the application with `API_BASE_URL` set to the backend URL.
   ```sh
   flutter run --dart-define=API_BASE_URL=https://muhammad-ziad51-myportofolio.pws.cs.ui.ac.id
   ```

5. Alternatively, build a new APK release
   ```sh
   flutter build apk --dart-define=API_BASE_URL=https://muhammad-ziad51-myportofolio.pws.cs.ui.ac.id
   ```
---

## Tugas 9

1. `@JsonSerializable(fieldRename: FieldRename.snake)` digunakan untuk konversi penamaan `field` pada model dari konvensi _camelCase_ menjadi _snake_case_. Anotasi `@JsonKey(includeToJson: false)` pada _field_ milik model menandakan bahwa _field_ tersebut tidak diikutsertakan dalam serialisasi json.

   Seiring membesarnya skala proyek, secara manual mengirim objek Map<String, dynamic> mentah akan semakin sulit untuk dikelola dan akan semakin rentan terhadap error. Dengan pendekatan ini, _Exception_ serialisasi JSON pada saat runtime akan terminimalisir. Misal pada tugas ini, akan mencegah kesalahan penggunaan format waktu pada _field_ `ended_at`.

2. `Future` yang diteruskan ke `FutureBuilder` harus diinisialisasi di dalam `initState()` agar Flutter tidak mengirim ulang permintaan HTTP setiap kali widget dibangun ulang.

   Dibandingkan mengembalikan null, `ApiClient` sebaiknya melempar `ApiException` agar aplikasi kita dapat menyesuaikan diri berdasarkan informasi _Exception_. Misal, menampilkan pesan _error_/gagal kepada pengguna.

3. Karena tidak menggunakan _Session_, aplikasi _mobile_ seperti `_myportofolio_mobile_` umumnya melakukan autentikasi menggunakan autentikasi token yang bersifat stateless melalui header `HTTP Authorization: Token <key>`. `SessionAuthentication` tetap diaktifkan pada _backend_ Django karena pengguna _web app_ masih dapat diautentikasi melalui _Session Cookie_.

4. Job `build` menginstall _dependency_ (`dart pub get`) memeriksa pemformatan (`dart format`), menjalankan static analysis (`flutter analyze`), mengeksekusi pengujian beserta cakupan (coverage), mengecek _min_coverage_, dan menjalankan `build_runner` apabila berhasil. Job `build_runner` mengompilasi APK Android release, dan mengunggah `app-release.apk` sebagai artefak yang dapat diunduh pada ringkasan eksekusi _GitHub Actions_.

   Berkas `*.g.dart` di-_generate_ oleh kode dan bukan suatu berkas yang dikembangkan secara manual. Sehingga lebih baik tidak ikut di-_commit_ untuk menghindari konflik. Walaupun begitu, CI tetap membutuhkannya karena termasuk rangkaian dari analisis dan pembangunan aplikasi. 

---

## AI USAGE

### Transparansi & Penggunaan
Pada Tutorial 10, Karena keterbatasan waktu, proses _set up_ yang panjang, dan volume materi baru, saya akhirnya memutuskan untuk memanfaatkan **Kecerdasan Artifisial (Claude Sonnet 5 - Free Plan)**.

Pada Tutorial 10, AI digunakan untuk **membantu mendesain Kartu Proyek serta Halaman Detail Proyek**. Sebagian kode tersebut kemudian diadaptasi secara manual untuk tugas ini. Secara lebih spesifik, AI digunakan pada bagian - bagian berikut.

#### - ```project_list_screen.dart```:
```dart
...
return RefreshIndicator(
  onRefresh: _reload,
  child: ListView.builder(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.all(12),
    itemCount: projects.length,
    itemBuilder: (context, index) {
      final project = projects[index];
      return Card(
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProjectDetailScreen(project: project),
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: project.thumbnail.trim().isNotEmpty
                    ? placeholder(Icons.folder_open)
                    : Image.network(
                        project.thumbnail,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        loadingBuilder: (context, child, progress) =>
                            progress == null
                                ? child
                                : const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                        errorBuilder: (_, _, _) =>
                            placeholder(Icons.broken_image),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            project.title,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      project.type,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      project.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      children: [
                        Chip(
                          label: Text(project.developmentStatus),
                          visualDensity: VisualDensity.compact,
                        ),
                        Chip(
                          label: Text(project.maintenanceStatus),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  ),
);
...
```

#### - ```project_detail_screen.dart```
```dart
import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/project.dart';

class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({super.key, required this.project});

  final Project project;

  Widget _buildThumbnail(BuildContext context) {
    final url = project.thumbnail;
    final colors = Theme.of(context).colorScheme;

    Widget placeholder(IconData icon) => Container(
      color: colors.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(icon, size: 64, color: colors.onSurfaceVariant),
    );

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: (url.isEmpty)
          ? placeholder(Icons.folder_open)
          : Image.network(
              url,
              fit: BoxFit.cover,
              width: double.infinity,
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : const Center(child: CircularProgressIndicator()),
              errorBuilder: (_, _, _) => placeholder(Icons.broken_image),
            ),
    );
  }

  Widget _sectionLabel(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          letterSpacing: 1,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final link = project.link;
    final hasLink = link.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(project.title)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildThumbnail(context),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    project.type,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Status chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(
                        avatar: const Icon(Icons.code, size: 18),
                        label: Text('Dev: ${project.developmentStatus}'),
                      ),
                      Chip(
                        avatar: const Icon(Icons.build_outlined, size: 18),
                        label: Text(
                          'Maintenance: ${project.maintenanceStatus}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Description
                  _sectionLabel(context, 'Description'),
                  Text(project.description, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 24),

                  // Link
                  _sectionLabel(context, 'Link'),
                  SelectableText(
                    hasLink ? link : 'No link available.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: hasLink
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),

                  // ID
                  if (project.id != null) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Project ID: ${project.id}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

### Strategi Prompting
Pada tugas ini, karena AI membantu mendesain tampilan halaman, _prompt_ diberikan bersama konteks berupa potongan kode yang telah diketik manual disertai dengan komentar - komentar _TODO_ supaya AI hanya memodifikasi letak di mana desain diperlukan saja tanpa mengubah logika program. Arahan tambahan diberikan apabila desain belum sesuai dengan yang diinginkan.

### Keterbatasan & Perbaikan Manual
Pada tugas ini, AI belum menerapkan _best practice_ sesuai standar milik `flutter analyze`. Contohnya,
`project_list_screen.dart (line 141)`
```dart
...
errorBuilder: (_, __, ___) => placeholder(Icons.broken_image)
...
```
Penggunaan '_' berulang tidak direkomendasi oleh `flutter analyze`. Sehingga, diperbaiki secara manual menjadi.
```dart
...
errorBuilder: (_, _, _) => placeholder(Icons.broken_image)
...
```
perbaikan ini diterima oleh `flutter analyze`.
Sesi selengkapnya dapat dilihat pada tautan [berikut.](https://claude.ai/share/ff932848-df9b-4727-a5eb-59b5a97a8ae4)

## PREVIOUS ASSIGNMENTS
- [Tugas #1](./pertanyaan%20reflektif/tugas01.md)
- [Tugas #2](./pertanyaan%20reflektif/tugas02.md)
- [Tugas #3](./pertanyaan%20reflektif/tugas03.md)
- [Tugas #4](./pertanyaan%20reflektif/tugas04.md)
- [Tugas #5](./pertanyaan%20reflektif/tugas05.md)
- [Tugas #6](./pertanyaan%20reflektif/tugas06.md)
- [Tugas #7](./pertanyaan%20reflektif/tugas07.md)
- [Tugas #8](./pertanyaan%20reflektif/tugas08.md)