# Registro de pruebas

Proyecto Agenda académica. Verificación realizada el 2 de diciembre de 2026.

## Entornos

- Flutter 3.47.9 y Dart 3.13.7.
- Chrome sobre Windows, compilación Flutter Web release.
- Emulador Android API 35 x86_64, perfil Pixel 6.
- Pruebas de interfaz con tamaños de 390 × 844 y 1440 × 1000 píxeles lógicos.

## Caso 1. Registro válido

**Resultado esperado.** Guardar una actividad con título, curso y fecha, mostrarla en el listado y actualizar sus indicadores.

**Resultado obtenido.** La prueba Android registró “Actividad de prueba Android”, la recuperó desde el repositorio y verificó su título. En el registro de captura figura una actividad pendiente y una entrega de la semana.

**Evidencia.** [Registro Android](evidencias/android-registro.png) y [registro de ejecución](evidencias/android-pruebas.log).

## Caso 2. Registro inválido

**Resultado esperado.** Impedir el guardado con título, curso y fecha vacíos, mostrando los errores correspondientes.

**Resultado obtenido.** Las pruebas de interfaz comprobaron los dos errores de campos obligatorios y el error de fecha. El repositorio permaneció vacío. El flujo Android también mostró las validaciones antes de completar el formulario.

**Evidencia.** [Formulario inválido Android](evidencias/android-invalido.png), [pruebas unitarias y de interfaz](evidencias/pruebas-unitarias.log).

## Caso 3. Recuperación de datos

**Resultado esperado.** Conservar los registros después de volver a abrir la aplicación o recargar la web.

**Resultado obtenido.** En Android, una nueva instancia del repositorio recuperó el registro guardado. También se instaló el APK release, se cargaron tres ejemplos y se cerró su proceso con am force-stop. Al abrirlo nuevamente conservó los tres registros. La jerarquía de interfaz registra “3 actividades”.

**Evidencia.** [Recuperación Android](evidencias/android-recuperacion.png), [APK después del reinicio](evidencias/android-reinicio.png), [jerarquía tras reinicio](evidencias/android-reinicio.xml).

## Caso 4. Flujo central en Android

**Resultado esperado.** Registrar, consultar y completar una actividad en Android, persistiendo su nuevo estado.

**Resultado obtenido.** El flujo de integración registró la actividad, abrió su detalle, la completó y verificó que otra lectura del almacenamiento devolviera completed igual a true. La ejecución terminó con All tests passed.

**Evidencia.** [Actividad completada](evidencias/android-completada.png), [registro de integración](evidencias/android-pruebas.log).

## Comprobaciones de lógica y fallos

- Una actividad pendiente del día anterior está vencida.
- Una actividad de hoy conserva su estado pendiente durante el día.
- Una actividad completada queda excluida de vencidas y del indicador semanal.
- El intervalo semanal incluye el lunes y domingo y excluye el lunes siguiente.
- Se verificó el ciclo de creación, actualización, recuperación y eliminación.
- Si falla una escritura, el estado conserva el último cambio confirmado.
- Si falla la carga, se puede reintentar.
- El formulario y la pantalla vacía se verificaron en tamaños móvil y escritorio.

**Resultado obtenido.** Seis pruebas aprobadas y análisis estático sin observaciones.

**Evidencia.** [Pruebas](evidencias/pruebas-unitarias.log) y [analizador](evidencias/analisis.log).

## Compilación

La versión web se compiló en modo release. El APK Android release se compiló e instaló correctamente en el emulador. El APK utiliza la firma de desarrollo de Flutter para esta entrega académica.

**Evidencia.** [Compilación Android](evidencias/compilacion-android.log).

## Verificación de la versión web

La aplicación compilada se ejecutó en Chrome mediante un servidor local. La prueba automatizada realizó el flujo desde una agenda vacía y comprobó las siguientes operaciones.

- **Registro inválido.** El formulario mostró los errores y permaneció abierto. [Captura](evidencias/web-invalido.png).
- **Registro válido.** Se guardó “Proyecto final de Flutter” y se mostró su detalle. [Captura](evidencias/web-registro.png).
- **Recuperación.** Después de recargar la página se recuperó la actividad del almacenamiento del navegador. [Captura](evidencias/web-recuperacion.png).
- **Cambio de estado.** Se marcó la actividad como completada y el total de pendientes pasó a cero. [Captura](evidencias/web-completada.png).
- **Edición y búsqueda.** Se cambió el título, se buscó un texto sin coincidencias y se limpiaron los filtros.
- **Interfaz adaptable.** A 390 píxeles de ancho, el detalle se abrió en otra pantalla. En escritorio, la lista y el detalle aparecen juntos. [Vista estrecha](evidencias/web-movil.png), [detalle estrecho](evidencias/web-movil-detalle.png), [vista amplia](evidencias/web-escritorio.png).
- **Eliminación.** Cancelar conservó el registro y confirmar lo eliminó.
- **Resumen.** Se verificó la apertura del resumen de progreso. [Captura](evidencias/web-resumen.png).

**Resultado obtenido.** Los siete casos del navegador finalizaron aprobados. La prueba registró cero errores JavaScript de página.

**Evidencia.** [Resultados estructurados](evidencias/web-resultados.json) y [script reproducible](../scripts/web_check.cjs).
