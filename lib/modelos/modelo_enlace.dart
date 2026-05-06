import 'package:clase_12/modelos/modelo_nodo.dart';

class ModeloEnlace {
  // Usaremos referencias directas a los nodos para facilitar el dibujo y acceso a coordenadas
  final ModeloNodo origen;
  final ModeloNodo destino;
  final double distancia; // Peso o distancia entre los nodos

  ModeloEnlace({
    required this.origen,
    required this.destino,
    required this.distancia,
  });
}