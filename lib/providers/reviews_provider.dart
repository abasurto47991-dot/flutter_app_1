import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/review.dart';

class ReviewsProvider extends ChangeNotifier {
  static const _key = 'reseñas';
  static const _keyVotes = 'votados';

  final Map<int, List<Review>> _reviews = {};
  final Set<String> _voted = {};

  List<Review> reviewsFor(int productId) => _reviews[productId] ?? [];

  int totalFor(int productId) => reviewsFor(productId).length;

  bool hasVoted(String reviewId) => _voted.contains(reviewId);

  double average(int productId) {
    final reviews = reviewsFor(productId);
    if (reviews.isEmpty) return 0;
    final sum = reviews.fold<int>(0, (acc, r) => acc + r.rating);
    return sum / reviews.length;
  }

  /// Stars (5..1) -> review count
  Map<int, int> distribution(int productId) {
    final dist = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    for (final r in reviewsFor(productId)) {
      dist[r.rating] = dist[r.rating]! + 1;
    }
    return dist;
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    final texto = prefs.getString(_key);
    if (texto != null) {
      final data = jsonDecode(texto) as Map<String, dynamic>;
      data.forEach((productId, lista) {
        _reviews[int.parse(productId)] = (lista as List)
            .map((r) => Review.fromJson(r))
            .toList();
      });
    }

    _voted.addAll(prefs.getStringList(_keyVotes) ?? []);
    notifyListeners();
  }

  Future<void> addReview(Review review) async {
    _reviews.putIfAbsent(review.productId, () => []);
    _reviews[review.productId]!.insert(0, review);
    notifyListeners();
    await _save();
  }

  Future<void> toggleUseful(int productId, String reviewId) async {
    final lista = _reviews[productId];
    if (lista == null) return;
    final i = lista.indexWhere((r) => r.id == reviewId);
    if (i == -1) return;

    final alreadyVoted = _voted.contains(reviewId);
    final nuevo = alreadyVoted ? lista[i].utiles - 1 : lista[i].utiles + 1;
    lista[i] = lista[i].copyWith(utiles: nuevo);

    if (alreadyVoted) {
      _voted.remove(reviewId);
    } else {
      _voted.add(reviewId);
    }

    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final data = _reviews.map(
      (id, lista) =>
          MapEntry(id.toString(), lista.map((r) => r.toJson()).toList()),
    );
    await prefs.setString(_key, jsonEncode(data));
    await prefs.setStringList(_keyVotes, _voted.toList());
  }
}
