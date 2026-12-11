import 'package:aquatour/models/tour_package.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TourPackage.fromMap', () {
    test('lee los destinos separados por comas y descarta los inválidos', () {
      final paquete = TourPackage.fromMap({
        'id_paquete': 7,
        'nombre': 'Caribe',
        'precio_base': '1500000',
        'duracion_dias': 5,
        'cupo_maximo': 20,
        'destinos_ids': '1, 2,x,0',
      });

      expect(paquete.id, 7);
      expect(paquete.precioBase, 1500000);
      expect(paquete.destinosIds, [1, 2]);
    });

    test('acepta un único destino como número', () {
      final paquete = TourPackage.fromMap({'nombre': 'Eje Cafetero', 'id_destino': 3});

      expect(paquete.destinosIds, [3]);
    });

    test('usa valores por defecto cuando faltan datos', () {
      final paquete = TourPackage.fromMap({'nombre': 'Sin datos'});

      expect(paquete.precioBase, 0);
      expect(paquete.duracionDias, 1);
      expect(paquete.cupoMaximo, 1);
      expect(paquete.destinosIds, isEmpty);
    });
  });
}
