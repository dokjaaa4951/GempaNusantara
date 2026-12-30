import 'package:material_ui/material_ui.dart';

import '../models/gempa.dart';
import '../services/api_service.dart' show ApiException;
import '../services/gempa_service.dart';
import 'catatan_screen.dart';
import 'peta_gempa.dart';

class GempaScreen extends StatefulWidget {
  const GempaScreen({super.key});

  @override
  State<GempaScreen> createState() => _GempaScreenState();
}

class _GempaScreenState extends State<GempaScreen> {
  final _service = GempaService();
  final _search = TextEditingController();
  String? _key;
  late Future<List<Gempa>> _data = _service.fetch(null);

  @override
  void dispose() {
    _search.dispose();
    _service.dispose();
    super.dispose();
  }

  void _reload() => setState(() => _data = _service.fetch(_key));

  void _catatan(List<Gempa> data, [Gempa? selected]) {
    final events = {
      for (final g in {?selected, ...data})
        '${_key == null ? 'Contoh · ' : ''}${g.wilayah} · M ${g.magnitudo} · ${g.waktu}',
    };
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CatatanScreen(events: events.toList()),
      ),
    );
  }

  Future<void> _configure() async {
    var key = '';
    final form = GlobalKey<FormState>();
    final result = await showDialog<String>(
      context: context,
      builder: (dialog) {
        void connect() {
          if (form.currentState!.validate()) Navigator.pop(dialog, key);
        }

        return AlertDialog(
          scrollable: true,
          title: const Text('Hubungkan API Indonesia'),
          content: SizedBox(
            width: 400,
            child: Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Buat API key di dashboard.apiindonesia.id. '
                    'Key hanya digunakan selama sesi ini. Setiap pengambilan data yang berhasil menggunakan kredit.',
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'API key'),
                    obscureText: true,
                    enableSuggestions: false,
                    autocorrect: false,
                    autofocus: true,
                    onChanged: (text) => key = text.trim(),
                    validator: (_) => key.isEmpty ? 'Masukkan API key.' : null,
                    onFieldSubmitted: (_) => connect(),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            if (_key != null)
              TextButton(
                onPressed: () => Navigator.pop(dialog, ''),
                child: const Text('Gunakan contoh'),
              ),
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: const Text('Batal'),
            ),
            FilledButton(onPressed: connect, child: const Text('Hubungkan')),
          ],
        );
      },
    );
    if (!mounted || result == null) return;
    _key = result.isEmpty ? null : result;
    _search.clear();
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 640;
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1168),
            child: FutureBuilder<List<Gempa>>(
              future: _data,
              builder: (context, snapshot) {
                final loading =
                    snapshot.connectionState != ConnectionState.done;
                final data = snapshot.data ?? const <Gempa>[];
                return ListView(
                  padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 32),
                  children: [
                    SizedBox(
                      height: compact ? 76 : 94,
                      child: Row(
                        children: [
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              color: Color(0xff1260cd),
                              borderRadius: BorderRadius.all(
                                Radius.circular(12),
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(8),
                              child: Icon(
                                Icons.monitor_heart_outlined,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text.rich(
                                  const TextSpan(
                                    text: 'Gempa',
                                    children: [
                                      TextSpan(
                                        text: 'Nusantara',
                                        style: TextStyle(
                                          color: Color(0xff1260cd),
                                        ),
                                      ),
                                    ],
                                  ),
                                  style: TextStyle(
                                    fontSize: compact ? 20 : 24,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.8,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (compact)
                            IconButton(
                              tooltip: 'Catatan gempa',
                              onPressed: loading ? null : () => _catatan(data),
                              icon: const Icon(Icons.note_alt_outlined),
                            )
                          else
                            TextButton.icon(
                              onPressed: loading ? null : () => _catatan(data),
                              icon: const Icon(Icons.note_alt_outlined),
                              label: const Text('Catatan gempa'),
                            ),
                          if (compact)
                            IconButton(
                              tooltip: 'Pengaturan API',
                              onPressed: _configure,
                              icon: const Icon(Icons.key_outlined),
                            )
                          else
                            FilledButton.tonalIcon(
                              onPressed: _configure,
                              icon: const Icon(Icons.key_outlined, size: 19),
                              label: Text(
                                _key == null
                                    ? 'Hubungkan API'
                                    : 'Pengaturan API',
                              ),
                            ),
                          IconButton(
                            tooltip: 'Muat ulang',
                            onPressed: loading ? null : _reload,
                            icon: const Icon(Icons.refresh_rounded),
                          ),
                        ],
                      ),
                    ),
                    if (loading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(60),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (snapshot.hasError || data.isEmpty)
                      _empty(
                        snapshot.hasError
                            ? (snapshot.error is ApiException
                                  ? '${snapshot.error}'
                                  : 'Data tidak bisa dibaca.')
                            : 'Belum ada gempa yang dilaporkan.',
                      )
                    else ...[
                      PetaGempa(
                        data: data,
                        contoh: _key == null,
                        onDetail: (g) => _detail(g, data),
                      ),
                      const SizedBox(height: 28),
                      _history(data, compact),
                    ],
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Text(
                        _key == null
                            ? 'Data contoh untuk demonstrasi · Buka pengaturan API untuk data BMKG.'
                            : 'Data bersumber dari BMKG · API Indonesia menyinkronkan data setiap jam.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _empty(String message) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 70),
    child: Column(
      children: [
        const Icon(Icons.info_outline, size: 40),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          children: [
            OutlinedButton(
              onPressed: _configure,
              child: const Text('Pengaturan API'),
            ),
            FilledButton(onPressed: _reload, child: const Text('Coba lagi')),
          ],
        ),
      ],
    ),
  );

  Widget _history(List<Gempa> data, bool compact) {
    final query = _search.text.trim().toLowerCase();
    final hasil = data
        .where((g) => g.wilayah.toLowerCase().contains(query))
        .toList();
    final heading = Text(
      'Riwayat gempa (${hasil.length})',
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 21,
        letterSpacing: -0.5,
      ),
    );
    final search = TextField(
      controller: _search,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Cari wilayah...',
        prefixIcon: const Icon(Icons.search),
        isDense: true,
        suffixIcon: _search.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Hapus pencarian',
                icon: const Icon(Icons.close),
                onPressed: () => setState(_search.clear),
              ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (compact) ...[
          heading,
          const SizedBox(height: 12),
          search,
        ] else
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              heading,
              SizedBox(width: 310, child: search),
            ],
          ),
        const SizedBox(height: 16),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              if (hasil.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('Wilayah tidak ditemukan.'),
                ),
              for (final (index, gempa) in hasil.indexed) ...[
                if (index > 0)
                  const Divider(height: 1, color: Color(0xffe5ebf2)),
                InkWell(
                  onTap: () => _detail(gempa, data),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 12 : 24,
                      vertical: 18,
                    ),
                    child: Row(
                      children: [
                        _magnitude(gempa.magnitudo),
                        SizedBox(width: compact ? 12 : 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                gempa.wilayah,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                gempa.waktu,
                                style: const TextStyle(
                                  color: Color(0xff51647b),
                                  fontSize: 13,
                                ),
                              ),
                              if (compact)
                                Text(
                                  'Kedalaman ${gempa.jarak}',
                                  style: const TextStyle(fontSize: 13),
                                ),
                            ],
                          ),
                        ),
                        if (!compact) ...[
                          const Icon(
                            Icons.vertical_align_bottom_rounded,
                            color: Color(0xff51647b),
                            size: 19,
                          ),
                          const SizedBox(width: 6),
                          SizedBox(
                            width: 154,
                            child: Text('Kedalaman ${gempa.jarak}'),
                          ),
                        ],
                        const Icon(
                          Icons.chevron_right,
                          color: Color(0xff51647b),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _magnitude(double value) {
    final high = value >= 5;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: high ? const Color(0xffffeee1) : const Color(0xffe1f4f1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'M ${value.toStringAsFixed(1)}',
        semanticsLabel: 'Magnitudo $value',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: high ? const Color(0xffac400a) : const Color(0xff096758),
        ),
      ),
    );
  }

  void _detail(Gempa gempa, List<Gempa> data) {
    final info = {
      'Waktu': gempa.waktu,
      'Magnitudo': gempa.magnitudo.toStringAsFixed(1),
      'Kedalaman': gempa.jarak,
      'Koordinat': gempa.koordinat,
      'Potensi tsunami': gempa.potensi ?? 'Tidak ada informasi',
      'Dirasakan': gempa.dirasakan ?? 'Tidak ada informasi',
    };
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: Text(gempa.wilayah),
        content: SizedBox(
          width: 420,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_key == null ? 'Data contoh' : 'Data bersumber dari BMKG'),
              const Divider(height: 28),
              for (final item in info.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: Text(item.key)),
                      Expanded(
                        flex: 3,
                        child: Text(
                          item.value,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pop(dialog);
              _catatan(data, gempa);
            },
            icon: const Icon(Icons.note_add_outlined),
            label: const Text('Catatan gempa'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}
