# Paquete base de Vivo Linux

## Construcción local

En un host Arch Linux con `base-devel` y Git:

```sh
cd packaging/vivo-linux-system
makepkg -si
```

El PKGBUILD clona un commit Git inmutable del repositorio, instala el comando `vivo-update` y publica las configuraciones predeterminadas bajo `/usr/share/vivo-linux/defaults/`. Los valores predeterminados se mantienen fuera del home del usuario para que una actualización no sobrescriba sus preferencias.

El paquete es un primer artefacto de desarrollo. Todavía no está publicado en un repositorio pacman firmado y no se instala automáticamente desde la ISO. Para preparar una nueva versión hay que revisar el código, actualizar el commit fijado en el PKGBUILD, incrementar `pkgrel` (o `pkgver` si corresponde), construir y probar el paquete en una VM.

## Validación automatizada

El workflow [`.github/workflows/ci.yml`](../../.github/workflows/ci.yml) ejecuta `bash -n` y ShellCheck sobre los scripts del proyecto y construye este paquete con `makepkg` dentro de un contenedor Arch Linux. La CI también ejecuta `scripts/test-package` sobre el artefacto recién construido: comprueba los archivos esperados, el nombre del paquete y que no se instalen configuraciones directamente en homes ni en rutas de configuración del sistema. `scripts/test-package-install` instala en un root temporal una compilación con `pkgrel` anterior y la actualiza a la versión actual mediante pacman; comprueba el cambio de versión y preserva configuraciones personalizadas de usuario y sistema. `scripts/test-vivo-update` usa un ejecutable simulado para verificar que el actualizador invoque exactamente `pacman -Syu`, sin ejecutar una actualización real en el runner. Estas comprobaciones protegen contra sobrescrituras accidentales y validan la actualización del paquete base en un entorno aislado, pero no sustituyen las pruebas de instalación, actualización del sistema completo y ejecución en una máquina virtual.

## Integración futura

Antes de incluirlo en una instalación normal se debe:
- mantener el archivo `LICENSE` incluido y revisar que las contribuciones nuevas sean compatibles con MIT;
- añadir pruebas de paquete y compatibilidad a CI;
- validar las rutas y el comportamiento con una instalación limpia y una actualización;
- firmar el paquete y publicarlo en el repositorio oficial de Vivo Linux;
- integrar la clave pública oficial y una política de firmas estricta en pacman.

No configurar un servidor/repositorio pacman hasta que existan paquetes reales, firma verificada y un procedimiento de publicación atómico.
