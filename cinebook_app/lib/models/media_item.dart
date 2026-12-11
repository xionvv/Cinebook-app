import 'package:flutter/material.dart';

class MediaItem {
  final String id;
  final String title;
  final String type; // 'Film' atau 'Buku'
  final String creator;
  final String year;
  final String genre;
  final double rating;
  final String synopsis;
  final int colorValue;
  final bool isFavorite;

  const MediaItem({
    required this.id,
    required this.title,
    required this.type,
    required this.creator,
    required this.year,
    required this.genre,
    required this.rating,
    required this.synopsis,
    required this.colorValue,
    this.isFavorite = false,
  });

  Color get accentColor => Color(colorValue);

  MediaItem copyWith({
    String? title,
    String? type,
    String? creator,
    String? year,
    String? genre,
    double? rating,
    String? synopsis,
    int? colorValue,
    bool? isFavorite,
  }) {
    return MediaItem(
      id: id,
      title: title ?? this.title,
      type: type ?? this.type,
      creator: creator ?? this.creator,
      year: year ?? this.year,
      genre: genre ?? this.genre,
      rating: rating ?? this.rating,
      synopsis: synopsis ?? this.synopsis,
      colorValue: colorValue ?? this.colorValue,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'type': type,
    'creator': creator,
    'year': year,
    'genre': genre,
    'rating': rating,
    'synopsis': synopsis,
    'colorValue': colorValue,
    'isFavorite': isFavorite,
  };

  factory MediaItem.fromJson(Map<String, dynamic> json) {
    return MediaItem(
      id: json['id'] as String,
      title: json['title'] as String,
      type: json['type'] as String,
      creator: json['creator'] as String,
      year: json['year'] as String,
      genre: json['genre'] as String,
      rating: (json['rating'] as num).toDouble(),
      synopsis: json['synopsis'] as String,
      colorValue: json['colorValue'] as int,
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  static List<MediaItem> defaultItems() => [
    MediaItem(
      id: '1',
      title: 'Interstellar',
      type: 'Film',
      creator: 'Christopher Nolan',
      year: '2014',
      genre: 'Sci-Fi',
      rating: 4.9,
      synopsis: 'Sekelompok penjelajah luar angkasa melewati lubang cacing demi mencari planet baru yang layak huni bagi umat manusia.',
      colorValue: 0xFF1E3A8A,
      isFavorite: true,
    ),
    MediaItem(
      id: '2',
      title: 'Laskar Pelangi',
      type: 'Buku',
      creator: 'Andrea Hirata',
      year: '2005',
      genre: 'Drama',
      rating: 4.8,
      synopsis: 'Kisah inspiratif sepuluh anak di Belitung yang berjuang mempertahankan sekolah dasar mereka di tengah keterbatasan.',
      colorValue: 0xFF047857,
    ),
    MediaItem(
      id: '3',
      title: 'Inception',
      type: 'Film',
      creator: 'Christopher Nolan',
      year: '2010',
      genre: 'Thriller',
      rating: 4.8,
      synopsis: 'Seorang pencuri profesional menyusup ke alam bawah sadar lewat mimpi untuk menanamkan sebuah ide di pikiran targetnya.',
      colorValue: 0xFF374151,
    ),
    MediaItem(
      id: '4',
      title: 'Atomic Habits',
      type: 'Buku',
      creator: 'James Clear',
      year: '2018',
      genre: 'Self-Help',
      rating: 4.9,
      synopsis: 'Panduan praktis membangun kebiasaan baik dan menghilangkan kebiasaan buruk lewat perubahan kecil sebesar 1% setiap hari.',
      colorValue: 0xFFB45309,
      isFavorite: true,
    ),
    MediaItem(
      id: '5',
      title: 'Spirited Away',
      type: 'Film',
      creator: 'Hayao Miyazaki',
      year: '2001',
      genre: 'Animasi',
      rating: 4.9,
      synopsis: 'Chihiro terjebak di dunia roh misterius dan harus bekerja di pemandian milik penyihir demi menyelamatkan kedua orang tuanya.',
      colorValue: 0xFF9D174D,
    ),
    MediaItem(
      id: '6',
      title: 'Bumi Manusia',
      type: 'Buku',
      creator: 'Pramoedya Ananta Toer',
      year: '1980',
      genre: 'Sejarah',
      rating: 4.9,
      synopsis: 'Perjalanan Minke, pemuda pribumi terpelajar di masa kolonial Hindia Belanda yang memperjuangkan martabat dan keadilan.',
      colorValue: 0xFF7C2D12,
    ),
  ];
}
