import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../models/review.dart';
import '../providers/reviews_provider.dart';
import '../widgets/rating_summary.dart';
import '../widgets/review_card.dart';
import '../widgets/review_form.dart';
import '../widgets/star_rating.dart';

enum Orden { recientes, utiles, calificacion }

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int? _filtro; // null = todas
  Orden _orden = Orden.recientes;

  void _abrirFormulario() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ReviewForm(productId: widget.product.id),
    );
  }

  List<Review> _aplicarFiltroYOrden(List<Review> todas) {
    final lista = _filtro == null
        ? List<Review>.of(todas)
        : todas.where((r) => r.rating == _filtro).toList();

    switch (_orden) {
      case Orden.recientes:
        lista.sort((a, b) => b.fecha.compareTo(a.fecha));
        break;
      case Orden.utiles:
        lista.sort((a, b) => b.utiles.compareTo(a.utiles));
        break;
      case Orden.calificacion:
        lista.sort((a, b) => b.rating.compareTo(a.rating));
        break;
    }
    return lista;
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final provider = context.watch<ReviewsProvider>();
    final todas = provider.reviewsFor(product.id);
    final visibles = _aplicarFiltroYOrden(todas);
    final promedio = provider.average(product.id);
    final total = todas.length;

    return Scaffold(
      appBar: AppBar(title: Text(product.category)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirFormulario,
        icon: const Icon(Icons.edit),
        label: const Text('Escribir reseña'),
      ),
      body: CustomScrollView(
        slivers: [
          // Info del producto
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Image.network(
                      product.image,
                      height: 220,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    product.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      StarRating(rating: promedio),
                      const SizedBox(width: 6),
                      Text(
                        total == 0
                            ? 'Aún sin reseñas'
                            : '${promedio.toStringAsFixed(1)} ($total)',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '\$${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(product.description),
                  const Divider(height: 32),
                  const Text(
                    'Reseñas de clientes',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (total == 0)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text('Sé el primero en reseñar este producto.'),
                      ),
                    )
                  else
                    RatingSummary(
                      promedio: promedio,
                      total: total,
                      distribucion: provider.distribution(product.id),
                    ),
                ],
              ),
            ),
          ),

          // Filtros y orden
          if (total > 0)
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('Todas'),
                          selected: _filtro == null,
                          onSelected: (_) => setState(() => _filtro = null),
                        ),
                        for (final n in [5, 4, 3, 2, 1]) ...[
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text('$n ★'),
                            selected: _filtro == n,
                            onSelected: (_) => setState(() => _filtro = n),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        const Text('Ordenar por: '),
                        DropdownButton<Orden>(
                          value: _orden,
                          underline: const SizedBox(),
                          items: const [
                            DropdownMenuItem(
                              value: Orden.recientes,
                              child: Text('Más recientes'),
                            ),
                            DropdownMenuItem(
                              value: Orden.utiles,
                              child: Text('Más útiles'),
                            ),
                            DropdownMenuItem(
                              value: Orden.calificacion,
                              child: Text('Mejor calificación'),
                            ),
                          ],
                          onChanged: (v) => setState(() => _orden = v!),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // Lista de reseñas
          if (total > 0 && visibles.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('No hay reseñas con ese filtro.')),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) => ReviewCard(review: visibles[i]),
                childCount: visibles.length,
              ),
            ),

          // Espacio para que el botón flotante no tape la última reseña
          const SliverToBoxAdapter(child: SizedBox(height: 90)),
        ],
      ),
    );
  }
}
