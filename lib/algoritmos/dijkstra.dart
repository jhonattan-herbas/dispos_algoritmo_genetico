class ResultadoDijkstra {
  final List<double> distancias;
  final List<int?> predecesores;
  
  ResultadoDijkstra(this.distancias, this.predecesores);
}

class Dijkstra {
  static const double INFINITY = double.maxFinite;

  // Método principal que ahora retorna el objeto ResultadoDijkstra
  static ResultadoDijkstra calcularRutas(List<List<double>> matrizAdyacencia, int inicio) {
    int numNodos = matrizAdyacencia.length;
    
    // 1. Inicialización
    List<double> distancias = List.filled(numNodos, INFINITY);
    distancias[inicio] = 0.0;
    List<bool> visitados = List.filled(numNodos, false);
    
    // **NUEVO**: Almacena el predecesor (el nodo inmediatamente anterior en la ruta más corta)
    List<int?> predecesores = List.filled(numNodos, null); 

    // 2. Proceso de Selección y Relajación
    for (int count = 0; count < numNodos - 1; count++) {
      int u = _encontrarDistanciaMinima(distancias, visitados);
      
      if (u == -1) break; 
      
      visitados[u] = true;

      for (int v = 0; v < numNodos; v++) {
        if (!visitados[v] && 
            matrizAdyacencia[u][v] != INFINITY && 
            distancias[u] != INFINITY && 
            (distancias[u] + matrizAdyacencia[u][v] < distancias[v])) 
        {
          distancias[v] = distancias[u] + matrizAdyacencia[u][v];
          
          // **NUEVO**: Actualiza el predecesor
          predecesores[v] = u; 
        }
      }
    }
    
    return ResultadoDijkstra(distancias, predecesores);
  }

  static int _encontrarDistanciaMinima(List<double> distancias, List<bool> visitados) {
    double min = INFINITY;
    int indiceMinimo = -1;
    
    for (int v = 0; v < distancias.length; v++) {
      if (!visitados[v] && distancias[v] <= min) {
        min = distancias[v];
        indiceMinimo = v;
      }
    }
    return indiceMinimo;
  }
}