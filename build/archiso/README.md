# Preparación de la ISO con archiso

## Estado

Este directorio contiene la selección inicial de paquetes y un script para preparar un perfil de trabajo a partir del perfil oficial `releng` instalado por el paquete `archiso`. El overlay del proyecto ya define una cuenta Live sin privilegios (`vivo`), autologin solo en TTY1 e inicio de `niri-session` desde el perfil de shell. Esta configuración todavía necesita validación dentro de una ISO: no consideramos funcional el escritorio hasta comprobar creación de usuario, permisos, sesión Wayland, red, audio y GPUi Shell.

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

El script copia el perfil oficial a `build/archiso/.work/profile`, aplica `overlay/`, sustituye `packages.x86_64` por la lista versionada y coloca las configuraciones de Niri y GPUi Shell en `/etc/skel`. El overlay crea el usuario Live mediante systemd-sysusers, prepara su directorio con systemd-tmpfiles, bloquea la contraseña de root y limita el autologin a TTY1. El modo predeterminado es `--prepare-only`: no compila la ISO.

Cuando el perfil Live esté completado y revisado, se podrá solicitar explícitamente la compilación:

```sh
sudo bash build/archiso/build.sh --build
```

La salida quedará en `build/archiso/out` y el área de trabajo en `build/archiso/.work`. Ambos directorios están excluidos de Git.

## Prueba aislada de la sesión Live

Desde la raíz del repositorio, en Arch Linux:

```sh
bash scripts/test-live-profile
```

La prueba crea un árbol temporal, ejecuta `systemd-sysusers` y `systemd-tmpfiles` contra ese árbol y comprueba UID, bloqueo de root, archivos de configuración y propietarios. No modifica usuarios ni archivos del host. CI ejecuta esta misma prueba en cada cambio.

## Límites de seguridad

- El script solo elimina y recrea `build/archiso/.work/profile`; no modifica archivos fuera de `build/archiso/.work` ni `build/archiso/out`.
- No particiona, formatea, monta ni instala en discos físicos.
- No incorpora un instalador automático.
- La ISO debe probarse primero en una VM con UEFI; después, como Live USB sin instalar.
- No se debe instalar en el VivoBook hasta completar y aprobar las pruebas de hardware y recuperación.

## Selección de paquetes

La lista de [packages.x86_64](packages.x86_64) es provisional. Debe comprobarse contra los repositorios de Arch al preparar la primera compilación.

GPUi Shell aún requiere una estrategia de empaquetado reproducible. La revisión upstream consultada publica la versión 0.1.3 y fija Rust 1.95.0 en `rust-toolchain.toml`, pero su build depende de GPUI desde la rama `main` de Zed. Antes de integrarlo hay que fijar también esa dependencia transitiva o usar el build upstream con un lock de Nix revisado; no se debe compilar desde una rama flotante en la ISO.

Documentación de referencia: https://github.com/archlinux/archiso/blob/master/docs/README.profile.rst
