import 'package:flutter/material.dart';
import '../models/media_item.dart';

class MediaFormSheet extends StatefulWidget {
  final MediaItem? initialItem;
  final ValueChanged<MediaItem> onSave;

  const MediaFormSheet({
    super.key,
    this.initialItem,
    required this.onSave,
  });

  @override
  State<MediaFormSheet> createState() => _MediaFormSheetState();
}

class _MediaFormSheetState extends State<MediaFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _creatorCtrl;
  late final TextEditingController _yearCtrl;
  late final TextEditingController _genreCtrl;
  late final TextEditingController _synopsisCtrl;

  late String _selectedType;
  late double _rating;
  late int _selectedColor;

  static const List<int> _presetColors = [
    0xFF1E3A8A,
    0xFF047857,
    0xFFB45309,
    0xFF9D174D,
    0xFF6D28D9,
    0xFF374151,
  ];

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    _titleCtrl = TextEditingController(text: item?.title ?? '');
    _creatorCtrl = TextEditingController(text: item?.creator ?? '');
    _yearCtrl = TextEditingController(text: item?.year ?? '2026');
    _genreCtrl = TextEditingController(text: item?.genre ?? '');
    _synopsisCtrl = TextEditingController(text: item?.synopsis ?? '');
    _selectedType = item?.type ?? 'Film';
    _rating = item?.rating ?? 4.5;
    _selectedColor = item?.colorValue ?? _presetColors.first;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _creatorCtrl.dispose();
    _yearCtrl.dispose();
    _genreCtrl.dispose();
    _synopsisCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final existing = widget.initialItem;
    final result = MediaItem(
      id: existing?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleCtrl.text.trim(),
      type: _selectedType,
      creator: _creatorCtrl.text.trim(),
      year: _yearCtrl.text.trim().isEmpty ? '2026' : _yearCtrl.text.trim(),
      genre: _genreCtrl.text.trim().isEmpty ? 'Umum' : _genreCtrl.text.trim(),
      rating: double.parse(_rating.toStringAsFixed(1)),
      synopsis: _synopsisCtrl.text.trim().isEmpty
          ? 'Belum ada sinopsis untuk item ini.'
          : _synopsisCtrl.text.trim(),
      colorValue: _selectedColor,
      isFavorite: existing?.isFavorite ?? false,
    );

    widget.onSave(result);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialItem != null;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEditing ? 'Edit Item Katalog' : 'Tambah ke Katalog',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'Film',
                    label: Text('Film'),
                    icon: Icon(Icons.movie_outlined),
                  ),
                  ButtonSegment(
                    value: 'Buku',
                    label: Text('Buku'),
                    icon: Icon(Icons.menu_book_outlined),
                  ),
                ],
                selected: {_selectedType},
                onSelectionChanged: (val) {
                  setState(() => _selectedType = val.first);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Judul',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Judul wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _creatorCtrl,
                decoration: InputDecoration(
                  labelText: _selectedType == 'Film' ? 'Sutradara' : 'Penulis',
                  border: const OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Nama pembuat wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _yearCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Tahun',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _genreCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Genre',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Rating:'),
                  const SizedBox(width: 8),
                  const Icon(Icons.star, size: 18, color: Colors.amber),
                  Text(
                    _rating.toStringAsFixed(1),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Expanded(
                    child: Slider(
                      value: _rating,
                      min: 1.0,
                      max: 5.0,
                      divisions: 40,
                      label: _rating.toStringAsFixed(1),
                      onChanged: (val) => setState(() => _rating = val),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Text('Warna Poster:'),
                  const SizedBox(width: 12),
                  ..._presetColors.map((colorVal) {
                    final selected = _selectedColor == colorVal;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedColor = colorVal),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Color(colorVal),
                          shape: BoxShape.circle,
                          border: selected
                              ? Border.all(
                                  color: Theme.of(context).colorScheme.primary,
                                  width: 3,
                                )
                              : null,
                        ),
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _synopsisCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Sinopsis Singkat',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.save_outlined),
                label: Text(isEditing ? 'Simpan Perubahan' : 'Tambahkan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}