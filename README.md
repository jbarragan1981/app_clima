# app_clima

App en Flutter que muestra el clima actual y el pronóstico de lluvia de Guayaquil o del lugar donde está el usuario, para prepararse en la temporada de lluvias.

## Datos del autor

| | |
|---|---|
| **Nombre** | Johanna Barragán |
| **Usuario de GitHub** | [jbarragan1981](https://github.com/jbarragan1981) |
| **Asignatura** | Programación para Dispositivos Móviles, ECOTEC |
| **Docente** | Gregorio Cruz |
| **Colaboradores** | Marco Romero, Karen Constante|

## Capturas

| Guayaquil, buscando la ubicación | Clima en mi ubicación | De vuelta en Guayaquil |
|:---:|:---:|:---:|
| <img src="docs/capturas/01-activacion-ubicacion.png" width="240" alt="Pantalla de Guayaquil con el botón buscando la ubicación"> | <img src="docs/capturas/02-ubicacion-actualizada.png" width="240" alt="Clima de la ubicación del dispositivo con sus coordenadas"> | <img src="docs/capturas/03-funcionamiento.png" width="240" alt="Pantalla de Guayaquil con alerta de lluvia y pronóstico"> |

La segunda captura muestra la posición que trae por defecto el emulador de Android (Mountain View, California).

## Funcionalidades implementadas

- Clima actual: temperatura, estado del cielo con ícono, precipitación, máxima, mínima y probabilidad de lluvia.
- Alerta de lluvia: roja desde 70 % de probabilidad y ámbar entre 40 % y 69 %.
- Pronóstico de 7 días.
- Botón **Mi ubicación** para ver el clima del lugar donde está el usuario, y botón **Guayaquil** para volver.
- Manejo de permisos de ubicación, con aviso y acceso a los ajustes del dispositivo.
- La app recuerda la ubicación elegida al volver a abrirla.
- Actualización al deslizar hacia abajo.
- Pantalla de error con botón **Reintentar** cuando no se puede consultar el clima.
- Si falla una actualización, se conservan los últimos datos en pantalla y se muestra un aviso.
- Hora de la última actualización.
- Formulario con validación para reportar sucesos adversos, guardados en una base de datos SQLite del dispositivo.
- Lista de los reportes guardados.

## Reporte de sucesos adversos

El botón de la campana abre el formulario y el botón de la lista muestra los reportes guardados, del más reciente al más antiguo.

| Campo | Validación |
|---|---|
| Tipo de suceso | Obligatorio: Inundación, Lluvia intensa, Tormenta eléctrica, Deslizamiento, Caída de árbol o poste u Otro |
| Lugar o referencia | Obligatorio |
| Descripción | Mínimo 10 caracteres |
| Nombre | Obligatorio |
| Teléfono | Solo números, de 7 a 10 dígitos |

La fecha y la hora se registran solas. Los reportes se quedan en el dispositivo (no se envían a ningún servidor) y siguen ahí al cerrar y abrir la app. Esta función está disponible en Android e iOS, no en la web.

## Tecnologías y paquetes

| Herramienta | Uso |
|---|---|
| Flutter 3.50.1 y Dart 3.14 | Framework y lenguaje |
| Material 3 (`material_ui`) | Componentes de la interfaz |
| [`http`](https://pub.dev/packages/http) | Consultas a la API |
| [`geolocator`](https://pub.dev/packages/geolocator) 14.2.0 | Ubicación del dispositivo y permisos |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) 2.5.6 | Guardar la ubicación elegida |
| [`sqflite`](https://pub.dev/packages/sqflite) 2.4.7 y [`path`](https://pub.dev/packages/path) | Base de datos SQLite de los reportes |
| [`sqflite_common_ffi`](https://pub.dev/packages/sqflite_common_ffi) | SQLite en las pruebas, sin emulador |
| [Open-Meteo](https://open-meteo.com/) | API gratuita del clima, sin clave |
| `flutter_test` y `flutter_lints` | Pruebas y análisis del código |

## Cómo clonar y ejecutar

Se necesita Git, Flutter 3.44 o superior y un emulador o celular Android.

```
git clone https://github.com/jbarragan1981/app_clima.git
cd app_clima
flutter pub get
flutter emulators --launch <id del emulador>
flutter run
```

`flutter emulators` muestra el id de los emuladores disponibles. Con un celular conectado por USB (depuración activada) basta con `flutter run`. En Windows puede ser necesario activar el "Modo de desarrollador".

Para revisar el código y correr las pruebas:

```
flutter analyze
flutter test
```

## Investigación

### Tema
Recursos del dispositivo: **ubicación con `geolocator` y manejo de permisos**.

### Cómo se aplicó
- Se agregó el botón **Mi ubicación**, que lee las coordenadas del dispositivo y consulta Open-Meteo con ellas.
- Se pide solo la ubicación **aproximada** (`ACCESS_COARSE_LOCATION`), suficiente para el clima.
- Antes de leer la posición se comprueba que la ubicación esté encendida y que exista permiso.
- Si algo falla, la app avisa y conserva los datos en pantalla. Cuando el usuario debe cambiar algo, ofrece **Abrir ajustes**.
- En Android se usa el localizador del sistema y, si no llega una posición nueva en 10 segundos, la última conocida.
- El código está en [`lib/services/ubicacion_service.dart`](lib/services/ubicacion_service.dart) y se prueba con un GPS falso.


### Fuentes consultadas
- Documentación de `geolocator`: https://pub.dev/packages/geolocator
- Permisos de ubicación en Android: https://developer.android.com/develop/sensors-and-location/location/permissions
- API de Open-Meteo: https://open-meteo.com/en/docs

## Colaboración

| Pull Request | Autor | Aporte |
|---|---|---|
| [#14](https://github.com/jbarragan1981/app_clima/pull/14) | Marco Romero | Pruebas unitarias de los modelos, del servicio y de los códigos del clima; ajuste de `ClimaService` para poder probarlo; corrección de la probabilidad de lluvia nula y del permiso de internet en el APK de release; capturas |
| [#16](https://github.com/jbarragan1981/app_clima/pull/16) | Karen Constante | Conservación de los datos del clima cuando falla la actualización, con aviso en pantalla y manejo de errores separado |
| [#22](https://github.com/jbarragan1981/app_clima/pull/22) | Karen Constante | Integración de esa mejora con **Mi ubicación**, resolución del conflicto en la pantalla principal y actualización de `pubspec.lock` |

## Uso de IA

Se usó **Claude Code** (modelo Sonnet 5.5, de Anthropic) para generar fragmentos de código, para la investigación de ubicación, la escritura del código del botón **Mi ubicación**, y la redacción de la documentación de este README.md.

## APK y video demo

- [Ver el video demo de la aplicación](docs/video/demo-app-clima.mp4)
