# Preparación de la ISO con archiso

## Estado

Este directorio contiene la primera selección de paquetes y los ajustes del escritorio. **Todavía no es un perfil archiso completo ni genera una ISO por sí solo.** Faltan incorporar y revisar los archivos de arranque del perfil oficial `releng`, el overlay de `airootfs`, el usuario Live y el arranque de sesión.

## Selección inicial

La lista está en [packages.x86_64](packages.x86_64). Es una selección de trabajo, no una lista definitiva. Los paquetes se deben comprobar contra los repositorios oficiales de Arch en el momento de construir.

GPUi Shell todavía no figura como paquete instalable: upstream ofrece una flake de Nix y documenta compilación con Rust nightly y bibliotecas del sistema. Antes de incorporarlo a la ISO hay que decidir cómo producir un paquete versionado y reproducible, idealmente mediante un PKGBUILD mantenido por este proyecto y con revisión de dependencias.

## Crear el perfil de trabajo

En un host Arch Linux actualizado, instalar las herramientas de construcción necesarias:

```sh
sudo pacman -S --needed archiso git
```

Copiar el perfil oficial `releng` a un directorio de trabajo fuera del repositorio del paquete:

```sh
cp -a /usr/share/archiso/configs/releng ./profile
```

Luego reemplazar el archivo `profile/packages.x86_64` por la lista versionada de este directorio y aplicar los overlays de `airootfs` una vez que estén implementados.

La documentación de archiso describe el perfil y sus archivos obligatorios: https://github.com/archlinux/archiso/blob/master/docs/README.profile.rst

## Construcción (cuando el perfil esté completo)

```sh
sudo mkarchiso -v -w /var/tmp/vivo-linux-work -o ./out ./profile
sha256sum ./out/*.iso
```

No ejecutar este comando hasta que el perfil haya sido completado y revisado. El uso de `sudo` depende del entorno de construcción y permisos; la documentación de archiso también contempla ejecución sin privilegios cuando el host soporta user namespaces.

## Criterios

- No añadir un instalador automático.
- No añadir scripts que particionen o escriban discos.
- La ISO debe arrancar en modo Live.
- La compilación de GPUi Shell debe fijar una revisión concreta y registrar toolchain y dependencias.
- La ISO debe probarse primero en una VM UEFI.
