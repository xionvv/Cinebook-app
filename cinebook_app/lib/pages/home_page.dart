import 'package:flutter/material.dart';

import '../models/media_item.dart';
import '../services/storage_service.dart';
import '../widgets/media_card.dart';
import '../widgets/media_form_sheet.dart';
import 'detail_page.dart';

class CatalogHomePage extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggleTheme;

  const CatalogHomePage({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  @override
  State<CatalogHomePage> createState() => _CatalogHomePageState();
}

class _CatalogHomePageState extends State<CatalogHomePage> {
  int _navIndex = 0; // 0 = Katalog, 1 = Favorit
  String _selectedFilter = 'Semua';
  String _sortBy = 'Terbaru'; // Terbaru, Rating, Judul
  String _searchQuery = '';
  bool _isLoading = true;
  List<MediaItem> _items = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final loaded = await StorageService.loadItems();
    if (!mounted) return;
    setState(() {
      _items = loaded;
      _isLoading = false;
    });
  }

  Future<void> _persist() async {
    await StorageService.saveItems(_items);
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
    );
  }

  List<MediaItem> get _filteredItems {
    final list = _items.where((item) {
      if (_navIndex == 1 && !item.isFavorite) return false;
      if (_selectedFilter != 'Semua' && item.type != _selectedFilter) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return item.title.toLowerCase().contains(q) ||
            item.creator.toLowerCase().contains(q) ||
            item.genre.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    if (_sortBy == 'Rating') {
      list.sort((a, b) => b.rating.compareTo(a.rating));
    } else if (_sortBy == 'Judul') {
      list.sort(
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
    } else {
      list.sort((a, b) => b.year.compareTo(a.year));
    }
    return list;
  }

  void _toggleFavorite(String id) {
    final index = _items.indexWhere((e) => e.id == id);
    if (index == -1) return;

    final updated = _items[index].copyWith(
      isFavorite: !_items[index].isFavorite,
    );
    setState(() => _items[index] = updated);
    _persist();
    _showMessage(
      updated.isFavorite
          ? '"${updated.title}" ditambahkan ke Favorit'
          : '"${updated.title}" dihapus dari Favorit',
    );
  }

  void _addItem(MediaItem item) {
    setState(() => _items.insert(0, item));
    _persist();
    _showMessage('"${item.title}" berhasil ditambahkan');
  }

  void _updateItem(MediaItem updated) {
    final index = _items.indexWhere((e) => e.id == updated.id);
    if (index == -1) return;
    setState(() => _items[index] = updated);
    _persist();
    _showMessage('"${updated.title}" berhasil diperbarui');
  }

  void _deleteItem(String id) {
    final index = _items.indexWhere((e) => e.id == id);
    if (index == -1) return;
    final title = _items[index].title;
    setState(() => _items.removeAt(index));
    _persist();
    _showMessage('"$title" dihapus dari katalog');
  }

  void _openAddSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => MediaFormSheet(onSave: _addItem),
    );
  }

  void _openDetail(MediaItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailPage(
          item: item,
          onToggleFavorite: () => _toggleFavorite(item.id),
          onEdit: _updateItem,
          onDelete: () => _deleteItem(item.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 700;
    final items = _filteredItems;
    final favCount = _items.where((e) => e.isFavorite).length;

    final mainContent = _isLoading
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Cari judul, genre, atau pembuat...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    ...['Semua', 'Film', 'Buku'].map((filter) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(filter),
                          selected: _selectedFilter == filter,
                          onSelected: (_) =>
                              setState(() => _selectedFilter = filter),
                        ),
                      );
                    }),
                    const SizedBox(width: 4),
                    PopupMenuButton<String>(
                      initialValue: _sortBy,
                      onSelected: (val) => setState(() => _sortBy = val),
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'Terbaru',
                          child: Text('Urutkan: Tahun Terbaru'),
                        ),
                        PopupMenuItem(
                          value: 'Rating',
                          child: Text('Urutkan: Rating Tertinggi'),
                        ),
                        PopupMenuItem(
                          value: 'Judul',
                          child: Text('Urutkan: Judul A-Z'),
                        ),
                      ],
                      child: Chip(
                        avatar: const Icon(Icons.sort, size: 18),
                        label: Text(_sortBy),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _navIndex == 1
                                  ? Icons.favorite_border
                                  : Icons.search_off,
                              size: 56,
                              color: Theme.of(context).colorScheme.outline,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _navIndex == 1
                                  ? 'Belum ada film atau buku favorit'
                                  : 'Data tidak ditemukan',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 220,
                              childAspectRatio: 0.68,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                        itemCount: items.length,
                        itemBuilder: (_, index) {
                          final item = items[index];
                          return MediaCard(
                            item: item,
                            onTap: () => _openDetail(item),
                            onFavoriteTap: () => _toggleFavorite(item.id),
                          );
                        },
                      ),
              ),
            ],
          );

    return Scaffold(
      appBar: AppBar(
        title: Text(_navIndex == 0 ? 'CineBook' : 'Favorit Saya ($favCount)'),
        actions: [
          IconButton(
            tooltip: 'Ganti Tema',
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      body: isWide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _navIndex,
                  onDestinationSelected: (i) => setState(() => _navIndex = i),
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.explore_outlined),
                      selectedIcon: Icon(Icons.explore),
                      label: Text('Katalog'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.favorite_outline),
                      selectedIcon: Icon(Icons.favorite),
                      label: Text('Favorit'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: mainContent),
              ],
            )
          : mainContent,
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: _navIndex,
              onDestinationSelected: (i) => setState(() => _navIndex = i),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore),
                  label: 'Katalog',
                ),
                NavigationDestination(
                  icon: Icon(Icons.favorite_outline),
                  selectedIcon: Icon(Icons.favorite),
                  label: 'Favorit',
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSheet,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }
}
