# vivo-linux

**Distribución Linux personalizada basada en Arch Linux para ASUS VivoBook.**  
**Estado:** desarrollo temprano; el paquete base ya se construye y prueba en CI, pero todavía no existe una ISO validada ni un sistema listo para uso diario.
El objetivo es un sistema reproducible, mantenible y actualizable. La ISO es solo el medio inicial; las actualizaciones posteriores se distribuirán con pacman.
## Plataforma prevista
- Base: Arch Linux x86_64.
- Licencia del proyecto: MIT.
- Compositor: [niri](https://github.com/niri-wm/niri).
- Shell de escritorio: [GPUi Shell](https://github.com/andre-brandao/gpui-shell).
- Audio: PipeWire; red: NetworkManager; servicios: systemd; Live: archiso.
## Hardware objetivo
ASUS VivoBook X512DAP_F512DA: Ryzen 3 3250U, Radeon Vega 3 y pantalla BOE0903 1920x1080 a 60 Hz. La memoria reportada por el sistema actual no se toma como especificación garantizada.
## Documentación
- [Arquitectura](docs/ARCHITECTURE.md)
- [Mapa de archivos](docs/FILE_LAYOUT.md)
- [Revisión de Omarchy](docs/OMARCHY_ARCHITECTURE_REVIEW.md)
- [Actualizaciones](docs/UPDATES.md)
- [Repositorio pacman y confianza](docs/PACKAGE_REPOSITORY.md)
- [Bootstrap de claves](docs/TRUST_BOOTSTRAP.md)
- [Paquete base](packaging/vivo-linux-system/README.md)
- [Receta protegida del keyring](packaging/vivo-linux-keyring/README.md)
- [Hardware](docs/HARDWARE.md)
- [Diseño del escritorio](docs/DESKTOP.md)
- [Pruebas](docs/TESTING.md)
## Hoja de ruta
1. Arquitectura y hardware. (documentado)
2. Configuración inicial y perfil archiso. (en curso)
3. Integración y licencia de GPUi Shell. (bloqueado por licencia upstream)
4. Completar vivo-linux-system y el canal de actualizaciones.
5. Aprobar clave, custodia y hosting; probar vivo-linux-keyring.
6. Construir ISO y probar en VM.
7. Validar instalación, actualización y recuperación en VM.
8. Probar sesión Live no persistente en el VivoBook.
9. Evaluar instalación física solo con autorización expresa.
## Seguridad
**No se instalará ni formateará el equipo durante esta etapa.** No se modificarán particiones ni el SSD interno. Primero se probará en VM y luego desde una sesión Live no persistente.
## Estado actual
CI valida el paquete base, upgrade entre versiones, constructor de repositorio firmado, cliente pacman aislado con política estricta y bootstrap de keyring con claves efímeras. La ejecución #117 aprobó el validador de material público.
Se añadió una receta protegida para vivo-linux-keyring. Exige una carpeta externa con claves públicas y huella completa aprobada, y aborta si faltan. **La construcción de esta receta aún no está integrada en CI; no existe keyring oficial ni paquete publicado.**
GPUi Shell permanece fuera de la imagen hasta resolver su licencia upstream, empaquetado y pruebas de ejecución. No existe repositorio binario Vivo de producción: faltan clave oficial, hosting, bootstrap y publicación. vivo-update actualiza repositorios pacman configurados; no descarga commits de GitHub.
No se ha formateado, particionado ni modificado el SSD interno.