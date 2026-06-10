import '../constants/game_constants.dart';
import 'package:flutter/material.dart';

class Block {
  final int id;          // animasyon takibi için benzersiz kimlik
  final int value;       // 1–9 arası sayı
  final bool isSelected; // şu an oyuncu tarafından seçili mi

  const Block({
    required this.id,
    required this.value,
    this.isSelected = false,
  }) : assert(value >= 1 && value <= 9, 'Block değeri 1-9 arasında olmalı');

  // Renk, değere göre constants'tan hesaplanır, Block bu bilgiyi taşımaz.
  Color get color => GameConstants.numberColors[value]!;

  // Score calculation için kullanılan puan değeri constants'tan alınır.
  int get points => GameConstants.numberPoints[value]!;

  // Immutable güncelleme: yeni Block döner, orijinali değişmez.
  Block copyWith({int? value, bool? isSelected}) {
    return Block(
      id: id, // id hiç değişmez, blok ömrü boyunca sabit kalır
      value: value ?? this.value,
      isSelected: isSelected ?? this.isSelected,
    );
  }

  @override
  String toString() => 'Block(id: $id, value: $value, selected: $isSelected)';

  @override
  bool operator ==(Object other) =>
      other is Block && other.id == id && other.value == value && other.isSelected == isSelected;

  @override
  int get hashCode => Object.hash(id, value, isSelected);
}
