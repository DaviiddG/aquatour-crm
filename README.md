# AquaTour CRM

CRM para una agencia de viajes. El equipo registra clientes, arma paquetes y cotizaciones, controla reservas y pagos, y la administración sigue los resultados.

![Panel de control](docs/screenshots/panel.png)

| Clientes | Destinos |
|---|---|
| ![Clientes](docs/screenshots/clientes.png) | ![Destinos](docs/screenshots/destinos.png) |

*Capturas con datos de ejemplo. El servidor en la nube no está activo, así que para probar la aplicación hay que ejecutarla en local.*

## Funcionalidades

- **Clientes y contactos**, con origen, satisfacción y asesor asignado.
- **Destinos, paquetes y proveedores.**
- **Cotizaciones, reservas y pagos**, con seguimiento por asesor.
- **Tres roles** (empleado, administrador y superadministrador), cada uno con sus módulos.
- **Indicadores** de desempeño por asesor y del equipo.
- **Auditoría y registro de accesos** de cada acción.
- Panel con módulos que cada usuario ordena a su gusto y facturas en PDF.

## Tecnologías

| Parte | Herramientas |
|---|---|
| Frontend | Flutter Web (Dart), fl_chart |
| Backend | Node.js, Express |
| Base de datos | MySQL |
| Despliegue | Vercel |

## Estructura

```
lib/              aplicación Flutter
├── screens/      pantallas de cada módulo
├── models/       clientes, reservas, pagos, paquetes…
├── services/     conexión con la API y sesión
└── widgets/      componentes reutilizables
server/src/       API REST: rutas → controladores → servicios → MySQL
docs/             documentación técnica
test/             pruebas
```

## Cómo ejecutarlo

Necesitas Flutter 3.35 o superior, Node.js 20 o superior y MySQL.

```bash
git clone https://github.com/DaviiddG/aquatour-crm.git
cd aquatour-crm

# Servidor
cd server
npm install
cp .env.example .env      # completa los datos de tu base de datos
npm run dev

# Aplicación (en otra terminal, desde la raíz)
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8080/api
```

Pruebas: `flutter test`

## Documentación

[Frontend](docs/frontend.md) · [Backend](docs/backend.md) · [Base de datos](docs/base-de-datos.md) · [Despliegue](docs/despliegue.md) · [Seguridad](docs/seguridad.md) · [Historial de cambios](CHANGELOG.md)

## Autor

Oscar David González Ibáñez · [@DaviiddG](https://github.com/DaviiddG)
