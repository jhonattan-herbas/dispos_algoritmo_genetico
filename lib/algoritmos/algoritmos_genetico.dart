import 'dart:math';

// Clase para representar una ruta completa (un "cromosoma")
class Cromosoma {
  // Una lista de índices de nodos, por ejemplo: [0, 3, 1, 2, 0]
  List<int> ruta; 
  double aptitud = 0.0; // Distancia total de la ruta (fitness)

  Cromosoma(this.ruta);
}

class AlgoritmoGenetico {
  final List<List<double>> matrizDistancia;
  final int tamanoPoblacion;
  final double tasaMutacion;
  final int numGeneraciones;

  AlgoritmoGenetico(
    this.matrizDistancia, {
    this.tamanoPoblacion = 50,
    this.tasaMutacion = 0.02,
    this.numGeneraciones = 100,
  });

  // --- A. Función de Aptitud (Fitness) ---
  // El fitness es el INVERSO de la distancia. Mayor fitness = Ruta más corta.
  double _calcularAptitud(List<int> ruta) {
    double distanciaTotal = 0.0;
    int n = ruta.length;
    
    // Suma las distancias de todas las conexiones en la ruta
    for (int i = 0; i < n - 1; i++) {
      int origen = ruta[i];
      int destino = ruta[i + 1];
      
      // La matriz debe estar completa (simétrica)
      double dist = matrizDistancia[origen][destino];
      
      // Manejar rutas inválidas (por seguridad)
      if (dist == double.infinity) return 0.0; 
      
      distanciaTotal += dist;
    }
    
    // Si la distancia es cero (un solo nodo), evita división por cero
    if (distanciaTotal == 0) return 0.0;
    
    // La aptitud es el inverso de la distancia (queremos maximizar la aptitud)
    return 1.0 / distanciaTotal;
  }

  // --- B. Generación de Población Inicial ---
  List<Cromosoma> _generarPoblacionInicial(int numNodos) {
    List<Cromosoma> poblacion = [];
    List<int> indicesNodos = List.generate(numNodos, (index) => index);
    
    for (int i = 0; i < tamanoPoblacion; i++) {
      // Barajar los nodos (excepto el inicial/final)
      List<int> rutaBase = List.from(indicesNodos);
      rutaBase.removeAt(0); // Remover el nodo de inicio (índice 0, asumido)
      rutaBase.shuffle(Random());
      
      // Ruta: [Inicio] -> [Permutación de Nodos] -> [Inicio]
      List<int> rutaCompleta = [0, ...rutaBase, 0]; 
      poblacion.add(Cromosoma(rutaCompleta));
    }
    return poblacion;
  }

  // --- C. El Bucle Principal del AG ---
  Cromosoma encontrarMejorRuta() {
    int numNodos = matrizDistancia.length;
    if (numNodos < 2) return Cromosoma([0]);
    
    // 1. Crear Población Inicial
    List<Cromosoma> poblacion = _generarPoblacionInicial(numNodos);
    // Evaluar aptitudes iniciales y establecer la mejor ruta conocida
    poblacion.forEach((c) => c.aptitud = _calcularAptitud(c.ruta));
    poblacion.sort((a, b) => b.aptitud.compareTo(a.aptitud));
    Cromosoma mejorRuta = Cromosoma(List.from(poblacion.first.ruta));
    mejorRuta.aptitud = poblacion.first.aptitud;

    for (int gen = 0; gen < numGeneraciones; gen++) {
      
      // 2. Evaluar y Ordenar la Población (por Aptitud)
      poblacion.forEach((c) => c.aptitud = _calcularAptitud(c.ruta));
      poblacion.sort((a, b) => b.aptitud.compareTo(a.aptitud)); // Ordenar descendente (mejor primero)
      
      if (poblacion.first.aptitud > mejorRuta.aptitud) {
        mejorRuta = Cromosoma(List.from(poblacion.first.ruta)); // Clonar la mejor ruta
        mejorRuta.aptitud = poblacion.first.aptitud;
      }

      // 3. Generación Siguiente (Selección, Cruce y Mutación)
      List<Cromosoma> nuevaPoblacion = [];
      
      // El mejor (Elitismo)
      nuevaPoblacion.add(mejorRuta); 
      
      // El resto se genera por Cruce y Mutación
      while (nuevaPoblacion.length < tamanoPoblacion) {
        // Implementación simplificada: Selecciona dos padres (e.g., por Torneo o Ruleta, aquí simplificado a los top)
        Cromosoma padre1 = poblacion[Random().nextInt(tamanoPoblacion ~/ 2)];
        Cromosoma padre2 = poblacion[Random().nextInt(tamanoPoblacion ~/ 2)];
        
        // Cruce (Crossover)
        List<int> rutaHija = _cruzarRutas(padre1.ruta, padre2.ruta);
        Cromosoma hijo = Cromosoma(rutaHija);
        
        // Mutación
        if (Random().nextDouble() < tasaMutacion) {
          _mutarRuta(hijo.ruta);
        }
        
        nuevaPoblacion.add(hijo);
      }
      poblacion = nuevaPoblacion;
    }
    
    // Asegura que la última mejor ruta evaluada sea retornada
    // Recalcular aptitud por si acaso y devolver
    mejorRuta.aptitud = _calcularAptitud(mejorRuta.ruta);
    return mejorRuta;
  }
  
  // --- D. Operadores Genéticos (Cruces y Mutación) ---

  // Cruce de Orden Parcial (Partial Mapped Crossover - PMX)
  List<int> _cruzarRutas(List<int> ruta1, List<int> ruta2) {
    // PMX corregido: trabajar con índices absolutos sobre la ruta completa
    int len = ruta1.length; // incluye inicio y fin
    if (len < 3) return List.from(ruta1);

    // Crear vector hijo inicializado
    List<int> hijo = List.filled(len, -1);
    hijo[0] = ruta1[0];
    hijo[len - 1] = ruta1[len - 1];

    // Elegir puntos de corte entre 1 y len-2 (índices válidos de nodos intermedios)
    final rand = Random();
    int maxIndex = len - 2; // último índice intermedio
    int corte1 = 1 + rand.nextInt(maxIndex); // 1..maxIndex
    int corte2 = 1 + rand.nextInt(maxIndex);
    if (corte2 < corte1) {
      int tmp = corte1;
      corte1 = corte2;
      corte2 = tmp;
    }

    // Mapa para resolver conflictos (valor_de_padre1 -> valor_de_padre2)
    Map<int, int> mapa = {};

    // Copiar segmento central de padre1 y construir el mapa
    for (int i = corte1; i <= corte2; i++) {
      hijo[i] = ruta1[i];
      mapa[ruta1[i]] = ruta2[i];
    }

    // Rellenar posiciones restantes con valores del padre2, resolviendo mediante el mapa
    for (int i = 1; i < len - 1; i++) {
      if (hijo[i] != -1) continue;

      int valor = ruta2[i];
      while (mapa.containsKey(valor)) {
        valor = mapa[valor]!;
      }
      hijo[i] = valor;
    }

    return hijo;
  }
  
  // Mutación de Intercambio Simple (Swap Mutation)
  void _mutarRuta(List<int> ruta) {
    // Solo muta los nodos intermedios (excluye el inicio/fin)
    int n = ruta.length - 2; 
    
    // Seleccionar dos índices al azar para el intercambio (entre 1 y n)
    int i = 1 + Random().nextInt(n);
    int j = 1 + Random().nextInt(n);
    
    // Asegura que no sean el mismo índice
    while (i == j) {
      j = 1 + Random().nextInt(n);
    }
    
    // Intercambio
    int temp = ruta[i];
    ruta[i] = ruta[j];
    ruta[j] = temp;
  }
}