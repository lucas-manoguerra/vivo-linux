# Preparación de la ISO con archiso

## Estado

Este directorio contiene la selección inicial de paquetes y un script para preparar un perfil de trabajo a partir del perfil oficial `releng` instalado por el paquete `archiso`. La preparación del perfil no significa que la ISO ya sea funcional: el usuario Live, el inicio automático de sesión gráfica y la integración de GPUi Shell siguen pendientes de implementación y validación.

## Requisitos del host

En un host Arch Linux actualizado:

```sh
sudo pacman -S --needed archiso git
```

El perfil de referencia se toma de `/usr/share/archiso/configs/releng`. Si está en otra ubicación, se puede indicar mediante `ARCHISO_RELENG_DIR`.

## Preparar el perfil

Desde la raíz del repositorio:

```sh
bash build/archiso/build.sh --prepare-only
```

El script copia el perfil oficial a `build/archiso/.work/profile`, sustituye `packages.x86_64` por la lista versionada y coloca las configuraciones de Niri y GPUi Shell en `/etc/skel` dentro del overlay. El modo predeterminado es `--prepare-only`: no compila la ISO.

Cuando el perfil Live esté completado y revisado, se podrá solicitar explícitamente la compilación:

```sh
sudo bash build/archiso/build.sh --build
```

La salida quedará en `build/archiso/out` y el área de trabajo en `build/archiso/.work`. Ambos directorios están excluidos de Git.

## Límites de seguridad

- El script solo elimina y recrea `build/archiso/.work/profile`; no modifica archivos fuera de `build/archiso/.work` ni `build/archiso/out`.
- No particiona, formatea, monta ni instala en discos físicos.
- No incorpora un instalador automático.
- La ISO debe probarse primero en una VM con UEFI; después, como Live USB sin instalar.
- No se debe instalar en el VivoBook hasta completar y aprobar las pruebas de hardware y recuperación.

## Selección de paquetes

La lista de [packages.x86_64](packages.x86_64) es provisional. Debe comprobarse contra los repositorios de Arch al preparar la primera compilación.

GPUi Shell aún requiere una estrategia de empaquetado reproducible. Su upstream utiliza una flake de Nix y un toolchain Rust definido por el proyecto; no se debe añadir una compilación flotante desde `main` a la ISO como si fuera un paquete versionado.

Documentación de referencia: https://github.com/archlinux/archiso/blob/master/docs/README.profile.rst
