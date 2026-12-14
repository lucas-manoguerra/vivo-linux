# vivo-linux

**Distribución Linux personalizada basada en Arch Linux para ASUS VivoBook.**  
**Estado:** desarrollo temprano; el paquete base ya se construye y prueba en CI, pero todavía no existe una ISO validada ni un sistema listo para uso diario.

El objetivo es construir un sistema reproducible, mantenible y actualizable durante toda su vida útil. La ISO es solo el medio inicial: las actualizaciones posteriores se distribuirán con pacman.

## Plataforma prevista

- **Base:** Arch Linux x86_64.
- **Licencia del proyecto:** MIT.
- **Compositor:** [niri](https://github.com/niri-wm/niri).
- **Shell de escritorio:** [GPUi Shell](https://github.com/andre-brandao/gpui-shell).
- **Audio:** PipeWire.
- **Red:** NetworkManager.
- **Servicios:** systemd.
- **Imagen Live:** archiso.
- **Actualizaciones:** pacman y, cuando esté publicado, un repositorio propio firmado de Vivo Linux.

## Hardware objetivo

ASUS VivoBook X512DAP_F512DA:
- AMD Ryzen 3 3250U.
- Gráficos integrados AMD Radeon Vega 3.
- Pantalla BOE0903, 1920×1080 a 60 Hz.
- 9.16 GiB de memoria reportados por el sistema actual.

El inventario completo y los datos pendientes de confirmar están en [docs/HARDWARE.md](docs/HARDWARE.md).

## Documentación

- [Arquitectura y decisiones técnicas](docs/ARCHITECTURE.md)
- [Mapa de archivos del repositorio y rutas instaladas](docs/FILE_LAYOUT.md)
- [Revisión arquitectónica de Omarchy y patrones aplicables](docs/OMARCHY_ARCHITECTURE_REVIEW.md)
- [Actualizaciones y distribución de paquetes](docs/UPDATES.md)
- [Repositorio pacman firmado y modelo de confianza](docs/PACKAGE_REPOSITORY.md)
- [Bootstrap, rotación y revocación de claves](docs/TRUST_BOOTSTRAP.md)
- [Empaquetado del sistema Vivo Linux](packaging/vivo-linux-system/README.md)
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
2. Seleccionar paquetes y preparar configuraciones iniciales. (en curso)
3. Preparar perfil archiso y sesión Live. (perfil preparado; falta ISO)
4. Empaquetar GPUi Shell de forma reproducible y confirmar su licencia.
5. Completar el paquete `vivo-linux-system`; preparar firma y publicación de repositorio pacman (constructor, prueba de firmas y cliente pacman aislado validados en CI; falta clave/hosting de producción).
6. Construir una ISO y probarla en una máquina virtual.
7. Validar instalación, actualización y recuperación en VM.
8. Probar la sesión Live en el VivoBook y validar el hardware.
9. Evaluar una eventual instalación solo con autorización expresa.

## Seguridad durante el desarrollo

**No se instalará ni formateará el equipo durante esta etapa.** No se modificarán particiones ni el SSD interno. Las primeras pruebas se realizarán en máquinas virtuales y, posteriormente, desde una sesión Live no persistente iniciada desde USB.

## Estado actual

El perfil archiso se prepara correctamente en CI, y el workflow valida scripts, configuración de Niri, sesión Live, metadatos del paquete y construcción de `vivo-linux-system 0.1.0-2`. También prueba operaciones de pacman dentro de un root temporal aislado, incluida la actualización real entre dos versiones, y ensambla un repositorio de prueba con firmas OpenPGP efímeras, comprueba la confianza en un keyring aislado y verifica la instalación desde ese repositorio con política estricta de firmas y rechaza paquetes o bases de datos sin firma.

Todavía no se construye una ISO en CI. GPUi Shell permanece fuera de la imagen hasta resolver su licencia upstream, el empaquetado reproducible y las pruebas de ejecución. Todavía no existe un repositorio binario Vivo de producción: el constructor y su prueba con claves efímeras ya están en CI, pero faltan la clave oficial, el hosting, el bootstrap de confianza y la publicación segura. `vivo-update` actualiza los repositorios pacman que estén configurados, pero no descarga commits de GitHub como actualizaciones del sistema.

No se ha formateado, particionado ni modificado el SSD interno. Las pruebas físicas se limitarán primero a una sesión Live no persistente.
