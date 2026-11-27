import 'package:material_ui/material_ui.dart';

import 'star_rating.dart';

class RatingSummary extends StatelessWidget {
  final double promedio;
  final int total;
  final Map<int, int> distribucion;

  const RatingSummary({
    super.key,
    required this.promedio,
    required this.total,
    required this.distribucion,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              promedio.toStringAsFixed(1),
              style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold),
            ),
            StarRating(rating: promedio, size: 18),
            const SizedBox(height: 4),
            Text(
              '$total ${total == 1 ? 'reseña' : 'reseñas'}',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            children: [5, 4, 3, 2, 1].map((estrellas) {
              final cantidad = distribucion[estrellas] ?? 0;
              final valor = total == 0 ? 0.0 : cantidad / total;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    SizedBox(
                      width: 28,
                      child: Text(
                        '$estrellas ★',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: valor,
                          minHeight: 8,
                          color: Colors.amber,
                          backgroundColor: Colors.grey.shade300,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 28,
                      child: Text(
                        '$cantidad',
                        textAlign: TextAlign.end,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
