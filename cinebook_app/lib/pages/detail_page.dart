import 'package:flutter/material.dart';
import '../models/media_item.dart';
import '../widgets/media_form_sheet.dart';

class DetailPage extends StatefulWidget {
  final MediaItem item;
  final VoidCallback onToggleFavorite;
  final ValueChanged<MediaItem> onEdit;
  final VoidCallback onDelete;

  const DetailPage({
    super.key,
    required this.item,
    required this.onToggleFavorite,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late MediaItem _item;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  void _openEditSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => MediaFormSheet(
        initialItem: _item,
        onSave: (updated) {
          setState(() => _item = updated);
          widget.onEdit(updated);
        },
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Item?'),
        content: Text('Yakin ingin menghapus "${_item.title}" dari katalog?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      widget.onDelete();
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFilm = _item.type == 'Film';

    return Scaffold(
      appBar: AppBar(
        title: Text(_item.title),
        actions: [
          IconButton(
            tooltip: 'Edit',
            onPressed: _openEditSheet,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Hapus',
            onPressed: _confirmDelete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Hero(
                  tag: 'poster_${_item.id}',
                  child: Container(
                    height: 240,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors: [
                          _item.accentColor,
                          _item.accentColor.withAlpha(180),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        isFilm
                            ? Icons.movie_creation_outlined
                            : Icons.menu_book,
                        size: 84,
                        color: Colors.white.withAlpha(220),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Chip(label: Text(_item.type)),
                    const SizedBox(width: 8),
                    Chip(label: Text(_item.genre)),
                    const Spacer(),
                    const Icon(Icons.star, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(
                      _item.rating.toStringAsFixed(1),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _item.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${isFilm ? "Sutradara" : "Penulis"}: ${_item.creator} (${_item.year})',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                Text(
                  'Sinopsis',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  _item.synopsis,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.5,
                      ),
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  onPressed: () {
                    setState(() {
                      _item = _item.copyWith(isFavorite: !_item.isFavorite);
                    });
                    widget.onToggleFavorite();
                  },
                  icon: Icon(
                    _item.isFavorite ? Icons.favorite : Icons.favorite_border,
                  ),
                  label: Text(
                    _item.isFavorite
                        ? 'Hapus dari Favorit'
                        : 'Simpan ke Favorit',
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