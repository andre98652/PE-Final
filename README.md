# Agenda académica

Aplicación del sector educación para el trabajo final de Plataformas Emergentes. Desarrollada con Flutter y Dart para Android y web.

## Descargar el APK

El APK instalable está incluido en [entrega/Agenda_Academica.apk](entrega/Agenda_Academica.apk).

[Descargar APK para Android](https://github.com/andre98652/PE-Final/raw/refs/heads/main/entrega/Agenda_Academica.apk)

Las capturas y los resultados de verificación están en [docs/PRUEBAS.md](docs/PRUEBAS.md).
## Problema y objetivo

Los estudiantes necesitan identificar sus entregas próximas y atrasadas. La aplicación permite registrar actividades por curso, consultar y filtrar las pendientes y marcarlas como completadas. Los indicadores ayudan a decidir qué atender primero.

## Funcionalidades

- Crear, consultar, editar y eliminar actividades con confirmación.
- Registrar título, curso, descripción, tipo, fecha de entrega y prioridad.
- Completar una actividad y volver a marcarla como pendiente.
- Buscar por título o curso y filtrar por curso y estado.
- Ordenar por fecha de entrega o prioridad.
- Consultar pendientes, vencidas y entregas pendientes de la semana actual.
- Consultar porcentaje de actividades completadas y pendientes por curso.
- Guardar datos localmente y recuperarlos al reabrir o recargar.
- Validar campos obligatorios y mostrar estados vacíos, búsquedas sin resultados y errores de almacenamiento.
- Cargar tres ejemplos desde la agenda vacía mediante una acción explícita.

## Reglas

Una actividad está vencida si continúa pendiente y su fecha de entrega es anterior al día actual. La fecha de hoy vence al terminar el día. La semana comprende de lunes a domingo y el indicador semanal cuenta actividades pendientes con fecha dentro de ese intervalo, incluidas las ya vencidas de esa semana.

Las vencidas forman parte del total de pendientes. Completar una actividad la excluye de pendientes, vencidas y entregas semanales. Las fechas se interpretan como días del calendario local del dispositivo. La interfaz revisa los indicadores cada minuto y cuando la aplicación vuelve al primer plano.

Los datos de Android y web son independientes. En web pertenecen al navegador, perfil y origen utilizado. Para verificar recuperación se debe mantener la misma dirección y puerto. Borrar los datos de la app o del navegador elimina el almacenamiento local.

## Tecnologías y arquitectura

- Flutter y Dart para interfaz y lógica compartidas.
- Material 3 para componentes y navegación.
- flutter_localizations para fechas y controles en español.
- shared_preferences mediante SharedPreferencesAsync para almacenamiento local de un documento JSON versionado. Android usa el backend nativo del paquete y web utiliza almacenamiento del navegador.
- ChangeNotifier y ListenableBuilder para actualizar la interfaz al guardar cambios.
- flutter_test para pruebas de lógica y formularios.
- integration_test para el flujo sobre Android real emulado.
- Playwright para comprobar la aplicación web compilada.

El almacenamiento se utiliza para el volumen pequeño de una agenda académica de demostración. El repositorio espera que termine el guardado antes de publicar cambios en la interfaz. Si falla, mantiene el último estado confirmado. Durante una escritura, las acciones de modificación quedan deshabilitadas. Un error de lectura muestra un reintento y evita sobrescribir registros que no se pudieron recuperar.

```text
lib/
  main.dart                     Configuración, tema y localización
  models/activity.dart          Entidad, fechas y reglas de vencimiento
  data/activity_repository.dart Lectura y escritura JSON
  data/agenda_store.dart         Estado y operaciones de la agenda
  ui/agenda_home.dart            Inicio, filtros, detalle y resumen
  ui/activity_form.dart          Registro, edición y validación
```

## Ejecutar en este equipo

Desde PowerShell en la carpeta del proyecto se puede ejecutar cualquiera de estas opciones.

```powershell
.\ejecutar.ps1 chrome
.\ejecutar.ps1 test
.\ejecutar.ps1 web
.\ejecutar.ps1 apk
```

El script localiza el SDK Flutter instalado en la carpeta develop del usuario. Utiliza el SDK Android de D: si está disponible. Para otro equipo, ajustar las rutas del script o usar Flutter desde PATH.

## Ejecutar con Flutter desde PATH

```powershell
flutter pub get
flutter run -d chrome --web-port 7359
flutter devices
flutter run -d ID_DEL_DISPOSITIVO
```

Para instalar el APK, copiarlo al teléfono Android y abrirlo desde su gestor de archivos. El teléfono puede pedir habilitar la instalación desde esa aplicación.

## Compilar

```powershell
flutter build web --release --no-web-resources-cdn
flutter build apk --release
```

La web queda en build/web y requiere un servidor HTTP. Se puede servir conservando el puerto para mantener los datos entre sesiones.

```powershell
python -m http.server 7359 --directory build/web
```

El APK queda en build/app/outputs/flutter-apk/app-release.apk. La compilación para la entrega académica usa la firma de desarrollo configurada por Flutter.

## Verificación

```powershell
flutter analyze
flutter test
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart -d ID_DEL_EMULADOR
```

La prueba de integración está pensada para un emulador dedicado. Guarda temporalmente sus datos, ejecuta el flujo con una agenda vacía y restaura los registros iniciales al terminar.

Para repetir las pruebas de navegador, instalar Playwright en un entorno de herramientas y definir PLAYWRIGHT_MODULE con su ubicación, CHROME_PATH con el ejecutable de Chrome y AGENDA_URL con la URL de la web servida. Ejecutar scripts/web_check.cjs desde la raíz. Los valores predeterminados corresponden al entorno donde se preparó el proyecto.

Las evidencias y los resultados obtenidos están en docs/evidencias. El registro de pruebas se describe en docs/PRUEBAS.md.

## Guion de sustentación

1. Explicar que la agenda ayuda a elegir qué entrega atender primero.
2. Abrir una agenda vacía y guardar un formulario sin datos para mostrar las validaciones.
3. Registrar una práctica con curso, prioridad alta y fecha de ayer.
4. Mostrar que aparece en vencidas y que incrementa el total de pendientes.
5. Filtrar por curso y buscar la actividad por su título.
6. Editar una actividad y comprobar que conserva el cambio.
7. Marcar la práctica como completada y mostrar la actualización de indicadores.
8. Recargar la web para demostrar recuperación de datos.
9. Mostrar en Android el registro y la apertura del detalle en otra pantalla.
10. Contrastar la distribución amplia de lista y detalle con la navegación estrecha y abrir el resumen.

## Fuentes técnicas

- Flutter, documentación de persistencia. https://docs.flutter.dev/cookbook/persistence
- Paquete oficial shared_preferences. https://pub.dev/packages/shared_preferences
- Flutter, pruebas de integración. https://docs.flutter.dev/testing/integration-tests

