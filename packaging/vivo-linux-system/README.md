# Paquete base de Vivo Linux

## Construcción local

En un host Arch Linux con `base-devel` y Git:

```sh
cd packaging/vivo-linux-system
makepkg -si
```

El PKGBUILD clona un commit Git inmutable del repositorio, instala el comando `vivo-update` y publica las configuraciones predeterminadas bajo `/usr/share/vivo-linux/defaults/`. Los valores predeterminados se mantienen fuera del home del usuario para que una actualización no sobrescriba sus preferencias.

El paquete es un primer artefacto de desarrollo. Todavía no está publicado en un repositorio pacman firmado y no se instala automáticamente desde la ISO. Para preparar una nueva versión hay que revisar el código, actualizar el commit fijado en el PKGBUILD, incrementar `pkgrel` (o `pkgver` si corresponde), construir y probar el paquete en una VM.

## Integración futura

Antes de incluirlo en una instalación normal se debe:
- definir y aplicar una licencia explícita al contenido del proyecto;
- añadir pruebas de paquete y compatibilidad a CI;
- validar las rutas y el comportamiento con una instalación limpia y una actualización;
- firmar el paquete y publicarlo en el repositorio oficial de Vivo Linux;
- integrar la clave pública oficial y una política de firmas estricta en pacman.

No configurar un servidor/repositorio pacman hasta que existan paquetes reales, firma verificada y un procedimiento de publicación atómico.
