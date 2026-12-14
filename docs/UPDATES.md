# Actualizaciones de Vivo Linux

## Objetivo

Una instalación de Vivo Linux debe poder recibir mantenimiento después de instalarse. La ISO no es el canal de actualización: es una imagen inicial. Las actualizaciones se distribuyen como paquetes de Arch Linux y paquetes propios de Vivo Linux, instalados mediante pacman.

## Capas de actualización

1. **Arch Linux:** kernel, firmware, bibliotecas y aplicaciones de los repositorios oficiales. Se mantienen mediante una actualización completa con `pacman -Syu`.
2. **Vivo Linux:** el paquete inicial `vivo-linux-system` distribuye el comando `vivo-update` y configuraciones predeterminadas. Los cambios en el repositorio Git solo llegarán a instalaciones cuando se publiquen como una nueva versión de ese paquete.
3. **Componentes de escritorio:** Niri y GPUi Shell se actualizarán mediante paquetes con versiones y dependencias declaradas. No se deben descargar binarios o ejecutar `git pull` como método de actualización del sistema.

## Comando de actualización

El comando disponible en el paquete inicial es:

```sh
vivo-update
```

El script es un envoltorio pequeño de `pacman -Syu`: solicita privilegios con sudo y realiza una actualización completa, no una sincronización aislada de bases de datos. Se niega a ejecutarse dentro de la sesión Live. También se puede usar directamente:

```sh
sudo pacman -Syu
```

No usar `pacman -Sy` sin actualizar los paquetes en la misma operación: las actualizaciones parciales no están soportadas en Arch Linux.

## Repositorio oficial de paquetes Vivo

El repositorio GitHub del proyecto es el código fuente y el lugar de desarrollo; no es por sí solo un repositorio pacman. Antes de habilitar actualizaciones propias en equipos instalados debemos publicar un repositorio binario pacman con:

- paquetes construidos en un entorno Arch limpio y reproducible;
- versiones y dependencias coherentes con Arch Linux;
- base de datos del repositorio actualizada al publicar cada paquete;
- paquetes firmados con una clave dedicada de Vivo Linux;
- clave pública y huella verificadas e instaladas durante la instalación;
- configuración de pacman que exija firmas para el repositorio Vivo;
- proceso de publicación atómico, para no exponer una base de datos que apunte a paquetes todavía no disponibles.

La clave privada de firma nunca se guarda en Git, en la ISO ni en el equipo del usuario. Se mantendrá como secreto de publicación protegido. No se debe activar un repositorio sin firmas ni incluir una clave inventada o provisional.

## Flujo de publicación

1. Un cambio se revisa y fusiona en la rama estable.
2. CI valida scripts, configuraciones y metadatos de paquetes.
3. CI construye los paquetes en un entorno Arch limpio.
4. Los paquetes se firman y se publica el repositorio pacman.
5. La instalación existente detecta las nuevas versiones en su siguiente `vivo-update`.
6. Si una actualización requiere reinicio (por ejemplo, kernel o componentes de sesión), pacman lo informa y el usuario reinicia cuando sea conveniente.

Los cambios de configuración deben instalarse de forma conservadora: respetar archivos modificados por el usuario, usar archivos `.pacnew` cuando corresponda y documentar migraciones. No sobrescribir preferencias personales silenciosamente.

## Política de versiones y compatibilidad

- Seguir el modelo rolling-release de Arch implica actualizar el sistema completo; no ofrecer actualizaciones parciales.
- El paquete `vivo-linux-system` llevará su propio número de versión y registro de cambios.
- Mantener un canal estable para instalaciones normales; pruebas previas en VM antes de publicar.
- Fijar las versiones/revisiones de GPUi Shell y sus dependencias de construcción.
- No prometer rollback automático: pacman no es un sistema transaccional con snapshots. Evaluar snapshots Btrfs como opción futura, no como requisito inicial.
- Probar actualizaciones desde una versión anterior en VM, además de probar instalaciones limpias.

## Estado actual y pendientes

Implementado: paquete Arch inicial `vivo-linux-system 0.1.0-2`, PKGBUILD y `.SRCINFO` sincronizados, construcción en CI y pruebas aisladas de contenido, instalación y actualización real desde un `pkgrel` anterior al actual. La prueba confirma que se conservan configuraciones personalizadas. El artefacto de CI es temporal y no debe tratarse como canal de distribución estable.

También existe `scripts/build-pacman-repo`, que construye en un directorio nuevo una base de datos pacman firmada y firma cada paquete. Verifica localmente las firmas y se niega a sobrescribir un destino existente. `scripts/test-pacman-repo` prueba el proceso con una clave efímera; CI ejecuta esa prueba sobre el paquete recién construido. La prueba también configura un keyring de pacman aislado, confía explícitamente en la huella efímera, sincroniza la base de datos firmada e instala el paquete desde el repositorio local usando `SigLevel = Required TrustedOnly`. También incluye controles negativos que comprueban que pacman rechaza un paquete sin firma y una base de datos de repositorio sin firma.

CI también ejecuta `scripts/test-vivo-keyring`, que valida el formato de archivos, importación de claves, confianza y revocación con material temporal. Pendiente: clave de firma de producción, huella pública oficial, canal estable, publicación atómica en un hosting HTTPS, bootstrap de confianza en instalaciones nuevas, rotación/revocación de claves y migraciones de configuración. Hasta entonces, `vivo-update` actualiza únicamente los repositorios pacman configurados en el equipo; no convierte automáticamente los commits de GitHub en actualizaciones instalables.

No habilitar un repositorio Vivo ficticio ni confiar en paquetes sin firma. El flujo de CI demuestra la mecánica criptográfica y la ruta real de instalación del cliente con una clave descartable, no la custodia de una clave de producción ni el bootstrap público de confianza.
