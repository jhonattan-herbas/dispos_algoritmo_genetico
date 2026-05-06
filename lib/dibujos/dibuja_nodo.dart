import 'package:clase_12/modelos/modelo_nodo.dart';
import 'package:clase_12/modelos/modelo_enlace.dart';
import 'package:flutter/material.dart';
import 'dart:math';


class DibujoNodo extends CustomPainter {
  final List<ModeloNodo> vNodo;
  final List<ModeloEnlace> vEnlace; 
  final List<ModeloEnlace> rutaOptima;


  DibujoNodo({super.repaint, required this.vNodo, required this.vEnlace, required this.rutaOptima});

// Función para calcular un punto de control para la curva de Bézier
  Offset _calcularPuntoControl(Offset p1, Offset p2) {
    double midX = (p1.dx + p2.dx) / 2;
    double midY = (p1.dy + p2.dy) / 2;
    
    // Calcula el vector perpendicular a la línea p1-p2
    double dx = p2.dx - p1.dx;
    double dy = p2.dy - p1.dy;
    
    // La magnitud de la curva (ajustable)
    double offsetMagnitude = 20.0; 
    
    // Punto de control desplazado
    return Offset(
      midX - dy * offsetMagnitude / sqrt(dx * dx + dy * dy),
      midY + dx * offsetMagnitude / sqrt(dx * dx + dy * dy),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Dibuja los enlaces primero
    Paint enlacePaint = Paint()
      ..color = Colors.blueGrey
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    
for (var enlace in vEnlace) {
      Offset p1 = Offset(enlace.origen.x, enlace.origen.y);
      Offset p2 = Offset(enlace.destino.x, enlace.destino.y);
      
      // Crear la curva usando un Path (Caminos)
      Path path = Path();
      path.moveTo(p1.dx, p1.dy);
      
      Offset controlPoint = _calcularPuntoControl(p1, p2);
      
      // Usa quadraticTo para dibujar una curva de Bézier simple
      path.quadraticBezierTo(controlPoint.dx, controlPoint.dy, p2.dx, p2.dy);
      
      canvas.drawPath(path, enlacePaint);

      // Dibuja la distancia sobre el punto medio del enlace
      TextSpan span = TextSpan(
        style: const TextStyle(color: Colors.black, fontSize: 12),
        text: enlace.distancia.toStringAsFixed(1),
      );
      TextPainter tp = TextPainter(
        text: span,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      );
      tp.layout();
      
      // Dibuja el texto en el punto de control (centro de la curva)
      tp.paint(canvas, Offset(controlPoint.dx - tp.width / 2, controlPoint.dy - tp.height / 2));
    }

    // ----------------------------------------------------
    // 2. Dibuja la RUTA ÓPTIMA POR ENCIMA (Líneas Curvas, Destacadas)
    // ----------------------------------------------------
    Paint rutaPaint = Paint()
      ..color = Colors.red.shade700 
      ..strokeWidth = 5 
      ..style = PaintingStyle.stroke;

    for (var enlace in rutaOptima) {
      Offset p1 = Offset(enlace.origen.x, enlace.origen.y);
      Offset p2 = Offset(enlace.destino.x, enlace.destino.y);

      Path path = Path();
      path.moveTo(p1.dx, p1.dy);
      
      // Reutiliza el punto de control para que la curva sea consistente
      Offset controlPoint = _calcularPuntoControl(p1, p2);
      
      path.quadraticBezierTo(controlPoint.dx, controlPoint.dy, p2.dx, p2.dy);
      canvas.drawPath(path, rutaPaint);
    }
    
    // ----------------------------------------------------
    // 3. Dibuja los nodos
    // ----------------------------------------------------
    for (int i = 0; i < vNodo.length; i++) {
      ModeloNodo nodo = vNodo[i];
      
      // Fondo (cuerpo) del nodo
      canvas.drawCircle(
        Offset(nodo.x, nodo.y),
        nodo.radio,
        Paint()..color = nodo.color,
      );

      // Borde del nodo
      canvas.drawCircle(
        Offset(nodo.x, nodo.y),
        nodo.radio,
        Paint()
          ..color = Colors.white
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );

      // Texto (Índice o mensaje del nodo)
      String label = nodo.mensaje.isNotEmpty ? nodo.mensaje : i.toString();
      TextSpan span = TextSpan(
        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        text: label,
      );
      TextPainter tp = TextPainter(
        text: span,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      );
      tp.layout();
      tp.paint(canvas, Offset(nodo.x - tp.width / 2, nodo.y - tp.height / 2));
    }

    

      // Estilo para el texto de la distancia
  // const textStyle = TextStyle(
  //   color: Colors.white, // Color claro para destacar sobre el fondo
  //   fontSize: 14,
  //   fontWeight: FontWeight.bold,
  //   backgroundColor: Colors.blueGrey // Fondo del texto para que se lea sobre la línea
  // );

//AAAAAAAAAAAAA

//     vEnlace.forEach((enlace) {
//     // Dibujar la línea (código actual)
//     Offset p1 = Offset(enlace.origen.x, enlace.origen.y);
//     Offset p2 = Offset(enlace.destino.x, enlace.destino.y);
//     canvas.drawLine(p1, p2, enlacePaint);

// // DIBUJAR LA DISTANCIA (NUEVO)
    
//     // 1. Calcular el punto medio (centro) de la línea
//     double midX = (p1.dx + p2.dx) / 2;
//     double midY = (p1.dy + p2.dy) / 2;
    
//     // 2. Preparar el texto
//       final textSpan = TextSpan(
//       text: enlace.distancia.toString(),
//       style: textStyle,
//     );
//     final textPainter = TextPainter(
//       text: textSpan,
//       textDirection: TextDirection.ltr,
//     );
//     textPainter.layout();
    
//     // 3. Dibujar el texto en el centro de la línea
//     textPainter.paint(
//       canvas,
//       Offset(midX - textPainter.width / 2, midY - textPainter.height / 2),
//     );

//     });


//     rutaOptima.forEach((enlace) {
//       canvas.drawLine(
//         Offset(enlace.origen.x, enlace.origen.y),
//         Offset(enlace.destino.x, enlace.destino.y),
//         rutaPaint,
//       );
//     });


//AAAAAAAAAAAAAAAA


    // Nota: el dibujo de nodos ya se realiza arriba por índice, no repetir.

  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
