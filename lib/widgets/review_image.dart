import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

class ReviewImage extends StatelessWidget {
  final String ruta;
  final double size;

  const ReviewImage({super.key, required this.ruta, this.size = 80});

  @override
  Widget build(BuildContext context) {
    final imagen = kIsWeb
        ? Image.network(ruta, width: size, height: size, fit: BoxFit.cover)
        : Image.file(
            File(ruta),
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _error(),
          );

    return ClipRRect(borderRadius: BorderRadius.circular(8), child: imagen);
  }

  Widget _error() => Container(
    width: size,
    height: size,
    color: Colors.grey.shade300,
    child: const Icon(Icons.broken_image),
  );
}
