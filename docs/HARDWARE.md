# Hardware objetivo

**Equipo:** ASUS VivoBook X512DAP_F512DA  
**Fuente:** inventario compartido desde el sistema actual mediante Fastfetch.  
**Estado:** inventario inicial; los datos deben confirmarse desde una sesión Live de vivo-linux.

## Inventario conocido

| Componente | Dato observado |
|---|---|
| CPU | AMD Ryzen 3 3250U, 4 hilos lógicos reportados |
| GPU | AMD Radeon Vega 3 integrada |
| Pantalla | BOE0903, 1920×1080, 15", 60 Hz |
| Memoria | 9.16 GiB reportados por Fastfetch |
| Almacenamiento | Sistema raíz ext4 de 115.78 GiB |
| Red inalámbrica | Interfaz reportada como wlp1s0 |
| Audio | Pendiente de identificar códec y dispositivos |
| Bluetooth | Pendiente de verificar |
| Batería | ASUS Battery |

Los tamaños y porcentajes de uso del disco, RAM y swap corresponden a una captura puntual del sistema anterior y no son especificaciones físicas garantizadas.

## Objetivos de compatibilidad

- Arranque UEFI desde USB en modo Live.
- Vídeo acelerado con el controlador AMDGPU y Mesa.
- Resolución nativa y control de brillo.
- Wi-Fi, Bluetooth y Ethernet si el equipo dispone de ellos.
- Audio interno, micrófono, auriculares y controles multimedia.
- Teclado, touchpad y gestos si están soportados.
- Suspensión, reanudación y gestión de batería.
- Cámara web y lector de tarjetas, si están presentes.

## Reglas de diagnóstico

Antes de añadir parámetros del kernel, módulos externos o servicios específicos, registrar el comportamiento observado y los logs. No aplicar ajustes de energía agresivos ni desactivar dispositivos para perseguir cifras sin una prueba comparativa.

## Captura pendiente desde la ISO Live

Registrar, como mínimo:

- `lspci -nnk`
- `lsusb`
- `inxi -Faz` (si está disponible)
- `rfkill list`
- `wpctl status`
- `journalctl -b -p warning`

No publicar números de serie, direcciones MAC, UUID ni otros identificadores personales al compartir diagnósticos.
