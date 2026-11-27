import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/review.dart';
import '../providers/reviews_provider.dart';
import 'review_image.dart';

class ReviewForm extends StatefulWidget {
  final int productId;
  final Future<void> Function(Review)? onSubmit;

  const ReviewForm({super.key, required this.productId, this.onSubmit});

  @override
  State<ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends State<ReviewForm> {
  final _formKey = GlobalKey<FormState>();
  final _autorCtrl = TextEditingController();
  final _tituloCtrl = TextEditingController();
  final _comentarioCtrl = TextEditingController();
  final _picker = ImagePicker();

  int _rating = 0;
  bool _errorRating = false;
  final List<String> _fotos = [];

  @override
  void dispose() {
    _autorCtrl.dispose();
    _tituloCtrl.dispose();
    _comentarioCtrl.dispose();
    super.dispose();
  }

  Future<void> _elegirFotos() async {
    final imagenes = await _picker.pickMultiImage();
    if (imagenes.isEmpty) return;
    setState(() => _fotos.addAll(imagenes.map((x) => x.path)));
  }

  Future<void> _enviar() async {
    final valido = _formKey.currentState!.validate();
    setState(() => _errorRating = _rating == 0);
    if (!valido || _rating == 0) return;

    final review = Review(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      productId: widget.productId,
      autor: _autorCtrl.text.trim(),
      rating: _rating,
      titulo: _tituloCtrl.text.trim(),
      comentario: _comentarioCtrl.text.trim(),
      fecha: DateTime.now(),
      fotos: List.of(_fotos),
    );

    final messenger = ScaffoldMessenger.of(context);
    if (widget.onSubmit != null) {
      await widget.onSubmit!(review);
    } else {
      await context.read<ReviewsProvider>().addReview(review);
    }
    if (!mounted) return;
    Navigator.pop(context);
    messenger.showSnackBar(const SnackBar(content: Text('¡Reseña publicada!')));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Escribir reseña',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text('Tu calificación'),
              Row(
                children: List.generate(5, (i) {
                  final activa = i < _rating;
                  return IconButton(
                    onPressed: () => setState(() {
                      _rating = i + 1;
                      _errorRating = false;
                    }),
                    icon: Icon(
                      activa ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 34,
                    ),
                  );
                }),
              ),
              if (_errorRating)
                Text(
                  'Selecciona una calificación',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _autorCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tu nombre',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Escribe tu nombre'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _tituloCtrl,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Escribe un título'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _comentarioCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Tu comentario',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Escribe un comentario';
                  }
                  if (v.trim().length < 10) return 'Mínimo 10 caracteres';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _elegirFotos,
                icon: const Icon(Icons.add_a_photo_outlined),
                label: const Text('Agregar fotos'),
              ),
              if (_fotos.isNotEmpty) ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 84,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _fotos.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) => Stack(
                      children: [
                        ReviewImage(ruta: _fotos[i]),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () => setState(() => _fotos.removeAt(i)),
                            child: const CircleAvatar(
                              radius: 11,
                              backgroundColor: Colors.black54,
                              child: Icon(
                                Icons.close,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _enviar,
                  child: const Text('Publicar reseña'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
