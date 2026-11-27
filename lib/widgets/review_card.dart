import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/review.dart';
import '../providers/reviews_provider.dart';
import 'review_image.dart';
import 'star_rating.dart';

class ReviewCard extends StatefulWidget {
  final Review review;
  final VoidCallback? onUseful;

  const ReviewCard({super.key, required this.review, this.onUseful});

  @override
  State<ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends State<ReviewCard> {
  static const _limiteTexto = 150;
  bool _expandido = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.review;
    final votado = context.watch<ReviewsProvider>().hasVoted(r.id);
    final esLargo = r.comentario.length > _limiteTexto;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  child: Text(r.autor.isEmpty ? '?' : r.autor[0].toUpperCase()),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    r.autor,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                StarRating(rating: r.rating.toDouble(), size: 16),
                const SizedBox(width: 8),
                Text(
                  DateFormat('d MMM y', 'es').format(r.fecha),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              r.titulo,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 4),
            Text(
              r.comentario,
              maxLines: _expandido ? null : 3,
              overflow: _expandido
                  ? TextOverflow.visible
                  : TextOverflow.ellipsis,
            ),
            if (esLargo)
              GestureDetector(
                onTap: () => setState(() => _expandido = !_expandido),
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    _expandido ? 'Leer menos' : 'Leer más',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            if (r.fotos.isNotEmpty) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 80,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: r.fotos.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => ReviewImage(ruta: r.fotos[i]),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed:
                    widget.onUseful ??
                    () => context.read<ReviewsProvider>().toggleUseful(
                      r.productId,
                      r.id,
                    ),
                icon: Icon(
                  votado ? Icons.thumb_up : Icons.thumb_up_outlined,
                  size: 18,
                ),
                label: Text('Útil (${r.utiles})'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
