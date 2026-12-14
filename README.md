# vivo-linux

**Distribución Linux personalizada basada en Arch Linux para ASUS VivoBook.**  
**Estado:** configuración inicial del escritorio y selección de paquetes; perfil archiso todavía incompleto.

El objetivo es construir un sistema reproducible, mantenible y adaptado inicialmente al ASUS VivoBook X512DAP_F512DA. La prioridad es validar compatibilidad y estabilidad antes de realizar optimizaciones.

## Plataforma prevista

- **Base:** Arch Linux x86_64.
- **Compositor:** [niri](https://github.com/niri-wm/niri).
- **Shell de escritorio:** [GPUi Shell](https://github.com/andre-brandao/gpui-shell).
- **Audio:** PipeWire.
- **Red:** NetworkManager.
- **Servicios:** systemd.
- **Imagen Live:** archiso.

niri y GPUi Shell se integrarán inicialmente con sus configuraciones upstream, sin modificaciones propias. GPUi Shell se considera experimental hasta validar compilación, inicio y estabilidad.

## Hardware objetivo

ASUS VivoBook X512DAP_F512DA:
- AMD Ryzen 3 3250U.
- Gráficos integrados AMD Radeon Vega 3.
- Pantalla BOE0903, 1920×1080 a 60 Hz.
- 9.16 GiB de memoria reportados por el sistema actual.

El inventario completo y los datos pendientes de confirmar están en [docs/HARDWARE.md](docs/HARDWARE.md).

## Documentación

- [Arquitectura y decisiones técnicas](docs/ARCHITECTURE.md)
- [Inventario de hardware](docs/HARDWARE.md)
- [Diseño e integración del escritorio](docs/DESKTOP.md)
- [Plan de pruebas y criterios de aceptación](docs/TESTING.md)
- [Selección inicial de paquetes](build/archiso/packages.x86_64)
- [Estado de la construcción con archiso](build/archiso/README.md)
- [Diseño y validación de la sesión Live](docs/LIVE_SESSION.md)
- [Configuración inicial de niri](desktop/niri/config.kdl)
- [Configuración inicial de GPUi Shell](desktop/gpui-shell/config.toml)

## Hoja de ruta

1. Documentar arquitectura y hardware. (completado)
2. Seleccionar paquetes y preparar configuraciones iniciales de escritorio. (en curso)
3. Preparar el perfil archiso y definir el usuario/sesión Live. (overlay inicial incorporado; pendiente validar)
4. Empaquetar GPUi Shell de forma reproducible e integrar la sesión.
5. Construir una ISO y probarla en una máquina virtual.
6. Probar la sesión Live en el VivoBook y validar el hardware.
7. Medir rendimiento, consumo y estabilidad; corregir problemas.
8. Evaluar una eventual instalación solo con autorización expresa.

## Seguridad durante el desarrollo

**No se instalará ni formateará el equipo durante esta etapa.** No se modificarán particiones ni el SSD interno. Las primeras pruebas se realizarán en máquinas virtuales y, posteriormente, desde una sesión Live no persistente iniciada desde USB.

## Estado actual

El repositorio ya contiene un script de preparación del perfil archiso y un overlay inicial para una cuenta Live sin privilegios que inicia niri-session en TTY1. La secuencia aún no ha sido probada en una ISO. GPUi Shell sigue pendiente de empaquetado reproducible; todavía no existe una ISO funcional ni un perfil validado. No considerar el proyecto listo para uso diario hasta superar las etapas de prueba.
