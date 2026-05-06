import 'package:flutter/material.dart';

class ModeloNodo {
  double x, y, radio;
  Color color;      // <--- Quitamos 'final'
  final String mensaje;

  ModeloNodo({
    required this.x,
    required this.y,
    required this.radio,
    required this.color,
    required this.mensaje,
  });
}