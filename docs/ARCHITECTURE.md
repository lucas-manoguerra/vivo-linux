# Arquitectura de vivo-linux

**Estado:** propuesta inicial, pendiente de validación en una ISO Live.

## Objetivo

Construir un sistema reproducible y mantenible basado en Arch Linux x86_64, orientado inicialmente al ASUS VivoBook X512DAP_F512DA. La distribución debe poder actualizarse después de instalarse, sin depender de reinstalar una ISO para recibir mejoras del proyecto.

## Decisiones iniciales

| Área | Decisión |
|---|---|
| Distribución base | Arch Linux x86_64 |
| Compositor Wayland | [niri](https://github.com/niri-wm/niri) |
| Shell de escritorio | [GPUi Shell](https://github.com/andre-brandao/gpui-shell) |
| Audio | PipeWire |
| Red | NetworkManager |
| Init y servicios | systemd |
| Gráficos | Mesa y controlador AMDGPU del kernel |
| Construcción de ISO | archiso |
| Gestión de paquetes | pacman; actualizaciones completas |
| Distribución de cambios propios | Paquete `vivo-linux-system` y repositorio pacman firmado (pendientes) |

## Capas del sistema

1. **Base:** Arch Linux, systemd, kernel oficial y firmware.
2. **Hardware:** AMDGPU/Mesa, conectividad, energía, audio y dispositivos de entrada.
3. **Sesión gráfica:** niri, Wayland, XWayland y portales XDG.
4. **Experiencia de escritorio:** GPUi Shell y aplicaciones.
5. **Configuración Vivo:** defaults, servicios, scripts y metadatos empaquetados y versionados.
6. **Distribución:** ISO Live mediante archiso y paquetes actualizables mediante repositorios pacman firmados.

## Estrategia de actualización

La ISO proporciona el punto de partida, pero no es el mecanismo de mantenimiento. Arch Linux se actualizará mediante operaciones completas `pacman -Syu`. Los cambios propios del proyecto se publicarán como versiones del paquete `vivo-linux-system` en un repositorio binario pacman firmado. Niri y GPUi Shell se entregarán como paquetes versionados con dependencias declaradas.

El repositorio GitHub es el origen del código, no una fuente que los equipos instalados deban ejecutar o sincronizar directamente. El flujo previsto es revisión, pruebas CI, construcción limpia, firma y publicación del paquete. No se instalarán actualizaciones propias desde ramas Git ni desde paquetes sin verificar.

La implementación y el estado real del actualizador están documentados en [docs/UPDATES.md](UPDATES.md).

## Principios

- No instalar ni modificar particiones durante la etapa de desarrollo.
- Mantener componentes upstream sin parches al principio.
- Preferir paquetes oficiales de Arch cuando cubran la necesidad.
- Fijar y documentar versiones/revisiones cuando la reproducibilidad lo requiera.
- Respetar la configuración personal al actualizar; evitar sobrescrituras silenciosas.
- No soportar actualizaciones parciales.
- No prometer rollback automático sin snapshots probados.
- Separar código fuente, paquetes publicados y configuración instalada.

## Riesgos y validaciones pendientes

- GPUi Shell está en desarrollo temprano; validar compilación y estabilidad.
- Confirmar portal XDG, sesión y dependencias.
- Validar actualizaciones desde versiones previas en VM.
- Implementar el bootstrap de confianza, keyring package, publicación atómica y recuperación de paquetes según [TRUST_BOOTSTRAP.md](TRUST_BOOTSTRAP.md).
- Probar suspensión, reanudación, brillo, Wi-Fi, Bluetooth, audio, cámara y batería.

## Fuera de alcance por ahora

No se realizarán instalaciones en el SSD interno, reparticionado, formateo, reemplazo del sistema actual ni cambios persistentes en el firmware.
