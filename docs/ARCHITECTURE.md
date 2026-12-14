# Arquitectura de vivo-linux

**Estado:** propuesta inicial, pendiente de validación en una ISO Live.

## Objetivo

Construir una distribución basada en Arch Linux, reproducible y orientada inicialmente al ASUS VivoBook X512DAP_F512DA. La configuración debe seguir siendo mantenible y no depender de optimizaciones específicas que todavía no hayan sido medidas.

## Decisiones iniciales

| Área | Decisión |
|---|---|
| Distribución base | Arch Linux x86_64 |
| Compositor Wayland | [niri](https://github.com/niri-wm/niri) |
| Shell de escritorio | [GPUi Shell](https://github.com/andre-brandao/gpui-shell) |
| Audio | PipeWire y componentes compatibles |
| Red | NetworkManager |
| Init y servicios | systemd |
| Gráficos | Mesa y controlador AMDGPU del kernel |
| Construcción de ISO | archiso |

GPUi Shell se integrará inicialmente sin modificar su código ni imponer una identidad visual propia. Primero se validarán su compilación, inicio, estabilidad y compatibilidad con niri. La personalización visual de vivo-linux vendrá después.

## Capas del sistema

1. **Base:** Arch Linux, systemd, kernel oficial y firmware.
2. **Hardware:** AMDGPU/Mesa, conectividad, energía, audio y dispositivos de entrada.
3. **Sesión gráfica:** niri, Wayland, XWayland cuando sea necesario y portales XDG.
4. **Experiencia de escritorio:** GPUi Shell, terminal, gestor de archivos y utilidades.
5. **Imagen:** perfil archiso, paquetes, configuración predeterminada y documentación.

## Principios

- No instalar ni modificar particiones del equipo durante la etapa de desarrollo.
- Mantener los componentes upstream sin parches al principio.
- Preferir paquetes oficiales de Arch cuando cubran la necesidad.
- Fijar y documentar versiones o revisiones cuando la reproducibilidad lo requiera.
- Evitar servicios y optimizaciones que no tengan una justificación comprobable.
- Separar configuración del sistema, configuración del escritorio y herramientas de construcción.

## Riesgos y validaciones pendientes

- GPUi Shell está en desarrollo temprano: tratarlo como componente experimental.
- Confirmar el método de empaquetado y las dependencias de GPUi Shell en Arch.
- Verificar qué portal XDG ofrece las funciones necesarias bajo niri.
- Probar suspensión, reanudación, brillo, Wi-Fi, Bluetooth, audio, cámara y batería en el equipo real.
- Medir consumo de RAM, tiempo de arranque y autonomía antes de optimizar.

## Fuera de alcance por ahora

No se realizarán instalaciones en el SSD interno, reparticionado, formateo, reemplazo del sistema actual ni cambios persistentes en el firmware.
