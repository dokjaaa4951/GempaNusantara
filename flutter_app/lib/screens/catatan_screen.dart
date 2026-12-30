import 'package:material_ui/material_ui.dart';

import '../models/post.dart';
import '../services/api_service.dart';

class CatatanScreen extends StatefulWidget {
  const CatatanScreen({super.key, required this.events, this.api});

  final List<String> events;
  final ApiService? api;

  @override
  State<CatatanScreen> createState() => _CatatanScreenState();
}

class _CatatanScreenState extends State<CatatanScreen> {
  // /Agil juga berisi post praktikum yang tidak boleh ikut diedit di sini.
  static const _prefix = '[GempaNusantara] ';
  late final _api =
      widget.api ?? ApiService(initialSource: MockApiSource.inready);
  final _body = TextEditingController();
  final _scroll = ScrollController();
  late String? _event = widget.events.firstOrNull;
  List<Post> _notes = [];
  Post? _editing;
  String _draft = '';
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _body.dispose();
    _scroll.dispose();
    if (widget.api == null) _api.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on ApiException catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _load() => _run(() async {
    final posts = await _api.fetchPosts(limit: null);
    _notes = posts.reversed.where((p) => p.title.startsWith(_prefix)).toList();
  });

  void _edit(Post? note) {
    setState(() {
      if (note != null) _draft = _body.text;
      _editing = note;
      _body.text = note?.body ?? _draft;
      _error = null;
    });
    _scroll.jumpTo(0);
  }

  void _save() {
    final text = _body.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'Isi catatan tidak boleh kosong.');
      return;
    }
    final note = _editing;
    _run(() async {
      if (note == null) {
        final created = await _api.createPost(
          title: '$_prefix$_event',
          body: text,
        );
        _notes.insert(0, created);
      } else {
        final updated = await _api.updatePost(note.copyWith(body: text));
        _notes[_notes.indexOf(note)] = updated;
      }
      if (mounted) {
        _editing = null;
        _body.text = note == null ? '' : _draft;
      }
    });
  }

  Future<void> _delete(Post note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Hapus catatan ini?'),
        content: Text(note.body, maxLines: 4, overflow: TextOverflow.ellipsis),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    _scroll.jumpTo(0);
    await _run(() async {
      await _api.deletePost(note.id);
      _notes.remove(note);
    });
  }

  @override
  Widget build(BuildContext context) {
    final log = _api.logs.firstOrNull;
    final editing = _editing;
    final locked = _busy || editing != null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan gempa'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang catatan',
            onPressed: locked ? null : _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 790),
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Catatan bersama di MockAPI.io · Dapat dibaca dan diubah oleh semua pengguna.',
                ),
                const SizedBox(height: 14),
                if (editing != null || _event != null)
                  Card(
                    margin: EdgeInsets.zero,
                    elevation: 0,
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (editing == null)
                            DropdownButtonFormField<String>(
                              initialValue: _event,
                              decoration: const InputDecoration(
                                labelText: 'Kejadian gempa',
                              ),
                              isExpanded: true,
                              isDense: false,
                              itemHeight: null,
                              items: [
                                for (final event in widget.events)
                                  DropdownMenuItem(
                                    value: event,
                                    child: Text(event),
                                  ),
                              ],
                              onChanged: _busy
                                  ? null
                                  : (value) => _event = value,
                            )
                          else
                            Text(editing.title.substring(_prefix.length)),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _body,
                            enabled: !_busy,
                            minLines: 2,
                            maxLines: 5,
                            maxLength: 1000,
                            decoration: const InputDecoration(
                              labelText: 'Isi catatan',
                            ),
                          ),
                          Wrap(
                            alignment: WrapAlignment.end,
                            children: [
                              if (editing != null)
                                TextButton(
                                  onPressed: _busy ? null : () => _edit(null),
                                  child: const Text('Batal'),
                                ),
                              FilledButton.icon(
                                onPressed: _busy ? null : _save,
                                icon: Icon(
                                  editing == null
                                      ? Icons.add
                                      : Icons.save_outlined,
                                ),
                                label: Text(
                                  editing == null
                                      ? 'Tambah catatan'
                                      : 'Simpan perubahan',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  const Text(
                    'Muat data gempa di halaman utama untuk menambahkan catatan.',
                  ),
                const SizedBox(height: 16),
                if (_busy)
                  const LinearProgressIndicator()
                else if (log != null)
                  Text(
                    '${log.method} ${Uri.parse(log.url).path} · ${log.statusCode == 0 ? 'Koneksi gagal' : 'HTTP ${log.statusCode}'}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: log.isError
                          ? Theme.of(context).colorScheme.error
                          : const Color(0xff096758),
                    ),
                  ),
                if (_error != null)
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                const SizedBox(height: 18),
                if (!_busy && _error == null && _notes.isEmpty)
                  const Text('Belum ada catatan gempa.'),
                for (final note in _notes)
                  Card(
                    color: Colors.white,
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            note.title.substring(_prefix.length),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(note.body),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                tooltip: 'Edit catatan',
                                onPressed: locked ? null : () => _edit(note),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                tooltip: 'Hapus catatan',
                                onPressed: locked ? null : () => _delete(note),
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
