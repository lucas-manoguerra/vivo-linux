# Escritorio: niri + GPUi Shell

## Componentes

- **niri:** compositor Wayland y gestor de ventanas con disposición en columnas desplazables.
- **GPUi Shell:** shell de escritorio para panel, lanzador, centro de control, notificaciones y OSD.

Referencias upstream:
- https://github.com/niri-wm/niri
- https://github.com/andre-brandao/gpui-shell

## Estrategia de integración

La primera versión debe usar ambos proyectos lo más cerca posible de su configuración upstream. No se mantendrán forks ni parches locales hasta identificar una necesidad concreta.

Orden de trabajo:

1. Confirmar cómo se instala y ejecuta niri en Arch.
2. Compilar GPUi Shell siguiendo sus instrucciones upstream y documentar dependencias.
3. Crear una sesión que inicie niri y lance GPUi Shell.
4. Verificar que el shell no se duplique al reiniciar la sesión.
5. Validar portales, notificaciones, audio, red, captura de pantalla y XWayland.
6. Solo después definir tema, tipografía, iconografía y marca visual de vivo-linux.

## Servicios de sesión a evaluar

- D-Bus de usuario.
- PipeWire y WirePlumber.
- NetworkManager.
- Bluetooth mediante BlueZ, si el hardware lo soporta.
- xdg-desktop-portal y un backend compatible con niri.
- XWayland mediante la solución recomendada por niri.
- Agente de polkit y gestor de credenciales cuando sean necesarios.

La selección definitiva de backends de portales y utilidades se hará tras comprobar compatibilidad y disponibilidad en los repositorios de Arch. No asumir que un backend específico cubre todas las funciones.

## Criterios de aceptación

- La sesión inicia sin errores críticos.
- GPUi Shell aparece una sola vez y sus componentes principales responden.
- Las aplicaciones Wayland y XWayland necesarias funcionan.
- Compartir pantalla y capturar ventanas funciona mediante portales.
- Audio, red y notificaciones están operativos.
- Cerrar sesión y volver a entrar no deja procesos duplicados.
