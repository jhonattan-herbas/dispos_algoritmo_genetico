
import 'package:clase_12/dibujos/dibuja_nodo.dart';
import 'package:clase_12/modelos/modelo_nodo.dart';
import 'package:clase_12/modelos/modelo_enlace.dart';
import 'package:flutter/material.dart';
import 'package:clase_12/algoritmos/dijkstra.dart';
import 'package:clase_12/algoritmos/algoritmos_genetico.dart';
import 'dart:async';
import 'dart:math';



class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {

List<List<double>> generarMatrizAdyacencia() {
  int n = vNodo.length;
  // Inicializa la matriz con infinito para indicar que no hay conexión directa
  // Usamos double.infinity para los enlaces no existentes
  List<List<double>> matriz = List.generate(
    n, 
    (i) => List.generate(n, (j) => i == j ? 0.0 : double.infinity)
  );
  
  // Llena la matriz con los pesos de vEnlace
  for (var enlace in vEnlace) {
    int i = vNodo.indexOf(enlace.origen);
    int j = vNodo.indexOf(enlace.destino);
    
    if (i != -1 && j != -1) {
      // Como es no dirigido (bidireccional), establece ambos sentidos
      matriz[i][j] = enlace.distancia;
      matriz[j][i] = enlace.distancia;
    }
  }
  return matriz;
}


  int modo = -1;
  List<ModeloNodo> vNodo = [];

  // *** NUEVAS VARIABLES ***
  List<ModeloEnlace> vEnlace = []; // 1. Lista para guardar los enlaces
  int? indiceNodoOrigen;      // 2. Nodo seleccionado temporalmente (origen)

  int? indiceNodoDestino; // Nodo final para el cálculo de ruta
  List<ModeloEnlace> rutaOptimaDibujo = []; // Almacena los enlaces de la ruta a dibujar

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          CustomPaint(painter: DibujoNodo(
            vNodo: vNodo,
            vEnlace: vEnlace,
            rutaOptima: rutaOptimaDibujo,
           ),
          ), // 3. Pasar la lista de enlaces al pintor)),
          GestureDetector(
            onPanDown: (desp) {
    setState(() {
      double x = desp.globalPosition.dx;
      double y = desp.globalPosition.dy;
      int posicion = buscaNodo(x, y);
      // ... (Modos 1, 2, 3) ...

      // *** LÓGICA CORREGIDA DEL MODO 4: Agregar Enlaces ***
      if (modo == 1) {
      vNodo.add(
        ModeloNodo(
          x: x,
          y: y,
          radio: 25,
          color: Colors.black,
          mensaje: vNodo.length.toString(),
        ),
      );
    } 
    
// LÓGICA MODO 2: Eliminar nodo
else if (modo == 2) {
  if (posicion >= 0) {
    ModeloNodo nodoAEliminar = vNodo[posicion];
    print('Eliminando nodo en Posicion: $posicion');
    
    // 1. Eliminar ENLACES asociados ANTES de eliminar el nodo
    vEnlace.removeWhere((enlace) => 
      enlace.origen == nodoAEliminar || enlace.destino == nodoAEliminar
    );

    // 2. Eliminar el NODO
    vNodo.removeAt(posicion); 
  }
} 

// En home.dart, dentro de onPanDown, después del Modo 2
// ...
// LÓGICA MODO 3: Seleccionar nodo a Mover
else if (modo == 3) {
  if (posicion >= 0) {
    // Solo marcamos el nodo y lo almacenamos para que onPanUpdate lo mueva
    indiceNodoOrigen = posicion; 
    vNodo[posicion].color = Colors.orange.shade700;
    print('Nodo a mover seleccionado: $indiceNodoOrigen');
  } else {
    // Si se hace tap en el vacío, limpiamos la selección
    if (indiceNodoOrigen != null) {
        vNodo[indiceNodoOrigen!].color = Colors.black;
        indiceNodoOrigen = null;
    }
  }
}
    
    // LÓGICA MODO 4: Agregar Enlaces
    else if (modo == 4) {
      if (posicion >= 0) { // Si se tocó un nodo...
        ModeloNodo nodoSeleccionado = vNodo[posicion];

        // 1. PRIMER TOQUE (Seleccionar Origen)
        if (indiceNodoOrigen == null) {
          indiceNodoOrigen = posicion;
          // Opcional: Marcar visualmente el nodo seleccionado:
          nodoSeleccionado.color = Colors.yellow.shade700;
          print('Nodo Origen seleccionado: $indiceNodoOrigen');

        // 2. SEGUNDO TOQUE (Seleccionar Destino y Crear Enlace)
        } else if (indiceNodoOrigen != posicion) {
          ModeloNodo nodoOrigen = vNodo[indiceNodoOrigen!];
          
          // Calcular distancia
          double distancia = sqrt(
            pow(nodoSeleccionado.x - nodoOrigen.x, 2) + 
            pow(nodoSeleccionado.y - nodoOrigen.y, 2)
          );

          // Crear y agregar el nuevo enlace
          vEnlace.add(
            ModeloEnlace(
              origen: nodoOrigen,
              destino: nodoSeleccionado,
              distancia: double.parse(distancia.toStringAsFixed(2)),
            ),
          );

          // Restaurar color del nodo origen y limpiar el estado
          nodoOrigen.color = Colors.black; // Restaura el color (o el color que tenías por defecto)
          indiceNodoOrigen = null;
          print('Enlace creado. Distancia: $distancia');
        } else {
          // Si se toca el mismo nodo dos veces, limpiar la selección y restaurar color
          vNodo[indiceNodoOrigen!].color = Colors.black;
          indiceNodoOrigen = null;
          print('Selección reiniciada.');
        }
      }
    }

    // LÓGICA MODO 5: Calcular Dijkstra
else if (modo == 5) {
  if (posicion >= 0) { // Si se tocó un nodo...
    if (indiceNodoOrigen == null) {
      // 1. Seleccionar Origen
      indiceNodoOrigen = posicion;
      vNodo[posicion].color = Colors.blue.shade700; // Marcar origen
      print('Dijkstra: Origen seleccionado: $indiceNodoOrigen');
      
    } else if (indiceNodoOrigen != posicion) {
      // 2. Seleccionar Destino y Calcular
      indiceNodoDestino = posicion;
      vNodo[posicion].color = Colors.green.shade700; // Marcar destino
      
      // A. Generar Matriz
      List<List<double>> matriz = generarMatrizAdyacencia();
      
      // B. Ejecutar Dijkstra
      ResultadoDijkstra resultado = Dijkstra.calcularRutas(matriz, indiceNodoOrigen!);
      
      double distanciaTotal = resultado.distancias[indiceNodoDestino!];
      
      if (distanciaTotal != Dijkstra.INFINITY) {
        // C. Reconstruir y Almacenar Ruta
        reconstruirRuta(resultado, indiceNodoOrigen!, indiceNodoDestino!);
        print('Ruta más corta calculada. Distancia: $distanciaTotal');
      } else {
        rutaOptimaDibujo.clear();
        print('No existe ruta entre $indiceNodoOrigen y $indiceNodoDestino');
      }

      // 3. Reiniciar Estado (mantener colores visibles hasta el próximo toque)
      // Los colores se reiniciarán en el próximo toque o cambio de modo
      // Podrías usar un Future.delayed aquí si quieres que se borren automáticamente.
      
    } else {
      // Deseleccionar si se toca el mismo nodo otra vez
      vNodo[indiceNodoOrigen!].color = Colors.black;
      indiceNodoOrigen = null;
      indiceNodoDestino = null;
      rutaOptimaDibujo.clear();
      print('Dijkstra: Selección cancelada.');
    }
  }
}
    });
  },
            onPanUpdate: (desp) {
              setState(() {
                if (modo == 3) {
                  double x = desp.globalPosition.dx;
                  double y = desp.globalPosition.dy;
                  print('x = $x, y = $y');
                  int posicion = buscaNodo(x, y);
                  if (posicion >= 0) {
                    vNodo[posicion].x = x;
                    vNodo[posicion].y = y;
                  }
                }
              });
            },
          ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            //modo 1, add nodo
            CircleAvatar(
              backgroundColor: (modo == 1)
                  ? Colors.teal.shade800
                  : Colors.red.shade800,
              radius: 25,
              child: IconButton(
                onPressed: () {
                  setState(() {
                    _timer?.cancel(); // Detener cualquier animación previa al cambiar de modo
                    rutaOptimaDibujo.clear(); // Limpiar ruta dibujada
                    modo = 1;
                    vNodo.forEach((n) => n.color = Colors.black);
                    indiceNodoOrigen = null;
                    indiceNodoDestino = null;
                  });
                },
                icon: Icon(Icons.add, color: Colors.white),
              ),
            ),
            // modo 2, eliminar modo
            SizedBox(width: 15),
            CircleAvatar(
              backgroundColor: (modo == 2)
                  ? Colors.teal.shade800
                  : Colors.red.shade800,
              radius: 25,
              child: IconButton(
                onPressed: () {
                  setState(() {
                    _timer?.cancel(); // Detener cualquier animación previa al cambiar de modo
                    rutaOptimaDibujo.clear(); // Limpiar ruta dibujada
                    modo = 2;
                    vNodo.forEach((n) => n.color = Colors.black);
                    indiceNodoOrigen = null;
                    indiceNodoDestino = null;
                  });
                },
                icon: Icon(Icons.delete, color: Colors.white),
              ),
            ),
            // modo 3, eliminar modo
            SizedBox(width: 15),
            CircleAvatar(
              backgroundColor: (modo == 3)
                  ? Colors.teal.shade800
                  : Colors.red.shade800,
              radius: 25,
              child: IconButton(
                onPressed: () {
                  setState(() {
                    _timer?.cancel(); // Detener cualquier animación previa al cambiar de modo
                    rutaOptimaDibujo.clear(); // Limpiar ruta dibujada
                    modo = 3;
                    vNodo.forEach((n) => n.color = Colors.black);
                    indiceNodoOrigen = null;
                    indiceNodoDestino = null;
                  });
                },
                icon: Icon(Icons.drag_indicator, color: Colors.white),
              ),
            ),
            // modo 4, agregar enlace
            SizedBox(width: 15),
CircleAvatar(
  backgroundColor: (modo == 4)
      ? Colors.teal.shade800 // Color activo
      : Colors.red.shade800, // Color inactivo
  radius: 25,
  child: IconButton(
    onPressed: () {
      setState(() {
       _timer?.cancel(); // Detener cualquier animación previa al cambiar de modo
                    rutaOptimaDibujo.clear(); // Limpiar ruta dibujada
                    modo = 4;
                    vNodo.forEach((n) => n.color = Colors.black);
                    indiceNodoOrigen = null;
                    indiceNodoDestino = null;// Limpiar cualquier selección previa
      });
    },
    icon: Icon(Icons.link, color: Colors.white),
  ),
),
// modo 5, calcular dijkstra
SizedBox(width: 15),
CircleAvatar(
  backgroundColor: (modo == 5)
      ? Colors.teal.shade800
      : Colors.red.shade800,
  radius: 25,
  child: IconButton(
    onPressed: () {
      setState(() {
        _timer?.cancel(); // Detener cualquier animación previa al cambiar de modo
                    rutaOptimaDibujo.clear(); // Limpiar ruta dibujada
                    modo = 5;
                    vNodo.forEach((n) => n.color = Colors.black);
                    indiceNodoOrigen = null;
                    indiceNodoDestino = null;
      });
    },
    icon: Icon(Icons.route, color: Colors.white),
  ),
),

// Modo 6, Resolver TSP con AG
SizedBox(width: 15),
CircleAvatar(
  backgroundColor: isCalculatingTSP ? Colors.orange : Colors.green.shade800,
  radius: 25,
  child: IconButton(
    onPressed: isCalculatingTSP ? null : calcularTSP, // Desactiva si está calculando
    icon: isCalculatingTSP 
        ? const CircularProgressIndicator(color: Colors.white) 
        : const Icon(Icons.psychology, color: Colors.white), // Icono de IA/algoritmo
  ),
),

          ],
        ),
      ),
    );
  }

  int buscaNodo(x, y) {
    for (int i = 0; i < vNodo.length; i++) {
      double distancia = sqrt(pow(x - vNodo[i].x, 2) + pow(y - vNodo[i].y, 2));
      if (distancia < vNodo[i].radio) {
        return i;
      }
    }
    return -1;
  }

// NUEVA FUNCIÓN: Reconstruye la ruta de enlaces usando los predecesores.
void reconstruirRuta(ResultadoDijkstra resultado, int inicio, int destino) {
  rutaOptimaDibujo.clear();
  
  // Si no hay ruta (distancia infinita), sal
  if (resultado.distancias[destino] == Dijkstra.INFINITY) {
    print("No hay ruta disponible entre los nodos seleccionados.");
    return;
  }
  
  // Empieza desde el destino y va hacia atrás usando los predecesores
  int? actual = destino;
  
  while (actual != null && actual != inicio) {
    int? predecesorIndex = resultado.predecesores[actual];
    
    if (predecesorIndex == null) {
      // Debería ser unreachable si la ruta es válida, pero es un seguro
      break; 
    }
    
    ModeloNodo origen = vNodo[predecesorIndex];
    ModeloNodo destinoActual = vNodo[actual];
    
    // Encontrar el ModeloEnlace que corresponde a esta conexión
    ModeloEnlace? enlaceRuta = vEnlace.firstWhere(
      (enlace) => 
        (enlace.origen == origen && enlace.destino == destinoActual) ||
        (enlace.origen == destinoActual && enlace.destino == origen),
      orElse: () => throw Exception("Enlace de ruta no encontrado."),
    );
    
    rutaOptimaDibujo.add(enlaceRuta);
    actual = predecesorIndex;
  }
  
  // La ruta se construye del destino al inicio, la invertimos para el dibujo
  rutaOptimaDibujo = rutaOptimaDibujo.reversed.toList();
}

// En home.dart, dentro de class _HomeState
// ...

// *** NUEVAS VARIABLES PARA ALGORITMOS GENÉTICOS (TSP) ***
bool isCalculatingTSP = false; // Bandera para UI
Cromosoma? mejorRutaTSP;       // Almacena el resultado del AG
Timer? _timer;                 // Para la animación
int _animationStep = 0;        // Contador para la animación de la ruta

// En home.dart, dentro de class _HomeState

Future<void> calcularTSP() async {
  if (vNodo.length < 3) {
    print("Se necesitan al menos 3 nodos para el TSP.");
    return;
  }
  
  setState(() {
    isCalculatingTSP = true;
    rutaOptimaDibujo.clear();
    _animationStep = 0;
    _timer?.cancel(); // Detener cualquier animación previa
  });
  
  // 1. Generar Matriz (se necesita para el AG)
  List<List<double>> matriz = generarMatrizAdyacencia();
  
  // 2. Inicializar y Ejecutar AG (se ejecuta en el futuro para no bloquear)
  Cromosoma resultado = await Future.microtask(() {
    AlgoritmoGenetico ag = AlgoritmoGenetico(
      matriz,
      tamanoPoblacion: 100, // Ajusta estos valores para mejor rendimiento/precisión
      numGeneraciones: 500,
    );
    return ag.encontrarMejorRuta();
  });
  
  // 3. Procesar el Resultado
  setState(() {
    mejorRutaTSP = resultado;
    isCalculatingTSP = false;
    double distancia = 1.0 / mejorRutaTSP!.aptitud;
    String rutaStr = mejorRutaTSP!.ruta.join(' -> ');

    print('TSP Resuelto. Mejor Distancia: ${1.0 / mejorRutaTSP!.aptitud}');
    
    // 4. Iniciar Animación
    _iniciarAnimacionTSP(mejorRutaTSP!.ruta);
    _mostrarResultado('TSP Resuelto! Distancia: ${distancia.toStringAsFixed(2)}. Ruta: $rutaStr');
  });
}

// En home.dart, dentro de class _HomeState

// Función para convertir la secuencia de nodos a la secuencia de enlaces
// En home.dart, dentro de class _HomeState
List<ModeloEnlace> _crearEnlacesRuta(List<int> rutaIndices) {
  List<ModeloEnlace> ruta = [];
  
  for (int i = 0; i < rutaIndices.length - 1; i++) {
    ModeloNodo origen = vNodo[rutaIndices[i]];
    ModeloNodo destino = vNodo[rutaIndices[i + 1]];
    
    try {
      // Buscar el enlace existente entre origen y destino
      // Ahora, orElse debe retornar un ModeloEnlace o lanzar
      ModeloEnlace enlaceRuta = vEnlace.firstWhere(
        (enlace) => 
          (enlace.origen == origen && enlace.destino == destino) ||
          (enlace.origen == destino && enlace.destino == origen),
        orElse: () => throw StateError('Enlace no encontrado en vEnlace. El grafo puede estar incompleto.'), 
      );

      ruta.add(enlaceRuta);
      
    } catch (e) {
      // Si el AG creó una ruta a través de un enlace que no existe en vEnlace, 
      // lo ignoramos o manejamos el error. Para el TSP, deberíamos ignorarlo.
      print('Advertencia TSP: Enlace perdido en ruta óptima: $e');
      // Continuamos con el siguiente enlace
    }
  }
  return ruta;
}


void _iniciarAnimacionTSP(List<int> rutaIndices) {
  // Convertir la lista de índices a la lista de enlaces
  List<ModeloEnlace> rutaCompleta = _crearEnlacesRuta(rutaIndices);
  
  // Reiniciar el paso de animación
  _animationStep = 0;
  
  // Configurar el Timer
  _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
    setState(() {
      if (_animationStep < rutaCompleta.length) {
        // Añade el siguiente enlace de la ruta
        rutaOptimaDibujo.add(rutaCompleta[_animationStep]);
        _animationStep++;
      } else {
        // La animación ha terminado, mantener la ruta completa
        _timer?.cancel(); 
      }
    });
  });
}

// *** ¡IMPORTANTE! *** // Asegúrate de desechar el Timer cuando el Widget se elimine
@override
void dispose() {
  _timer?.cancel();
  super.dispose();
}

  // En home.dart, dentro de class _HomeState
void _mostrarResultado(String mensaje, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(mensaje),
      backgroundColor: isError ? Colors.red.shade700 : Colors.teal.shade700,
      duration: const Duration(seconds: 5),
    ),
  );
}

}