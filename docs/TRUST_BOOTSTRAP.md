# Bootstrap de confianza del repositorio Vivo

## Estado

Este documento fija el diseño previsto; **no habilita un repositorio ni instala claves**. Todavía no existe una clave de publicación Vivo, una huella oficial, un keyring package ni un endpoint de producción. No generar ni inventar esos valores durante las pruebas de CI.

La verificación tiene dos etapas: comprobar la huella completa de la clave por un canal independiente y después marcar esa clave como confiable para pacman, exigiendo firmas de la base de datos y de cada paquete. Una firma válida no demuestra por sí sola que la clave sea la correcta.

## Modelo de confianza para instalaciones nuevas

El objetivo es un paquete separado, `vivo-linux-keyring`, que contenga solo material público:

- `/usr/share/pacman/keyrings/vivo.gpg`: keyring público.
- `/usr/share/pacman/keyrings/vivo-trusted`: huellas completas autorizadas.
- `/usr/share/pacman/keyrings/vivo-revoked`: huellas revocadas, cuando existan.

El paquete nunca contiene la clave privada. Su contenido se genera y revisa como parte del proceso de release, no en cada build de CI. El formato coincide con `pacman-key --populate`: `vivo.gpg` contiene las claves públicas, `vivo-trusted` usa líneas de ownertrust (`HUELLA_COMPLETA:6:`) y `vivo-revoked` contiene huellas a deshabilitar. `pacman-key --populate vivo` carga esos archivos desde `/usr/share/pacman/keyrings`. CI crea archivos de prueba efímeros allí dentro de un contenedor desechable, ejecuta `pacman-key --init` y `--populate`, y valida población, confianza y revocación. `scripts/validate-vivo-keyring` comprueba por separado que el material público contiene la huella completa aprobada, que figura en `vivo-trusted` con nivel 6 y que las huellas revocadas son válidas y están presentes en el keyring. La implementación del paquete de producción sigue bloqueada hasta aprobar la clave real.

La ISO oficial deberá incluir una versión revisada de ese paquete y ejecutar la población del keyring Vivo durante la preparación de la imagen Live, sin activar el repositorio si no hay endpoint estable. Cada release ISO deberá publicar checksum y firma de release; la huella de la clave de release deberá anunciarse por un canal independiente. La verificación de la ISO autentica el keyring incluido en ella.

En una instalación que no provenga de una ISO Vivo, la incorporación inicial de la clave debe ser explícita: el usuario obtiene la clave pública, compara la huella completa con la publicada por al menos un canal independiente y solo entonces la importa y la marca como confiable. HTTPS por sí solo no prueba la identidad de la clave.

## Configuración del repositorio

Solo después de disponer de endpoint HTTPS y clave de producción, se habilita un fragmento equivalente a:

```ini
[vivo]
SigLevel = Required TrustedOnly
Server = https://packages.example.invalid/$arch
```

El hostname es un marcador no funcional. No instalar ni activar el fragmento mientras siga siendo un ejemplo. No usar `TrustAll`, `SigLevel = Never` ni opciones que permitan degradar silenciosamente la verificación.

## Rotación y revocación

- Publicar la nueva huella por canales independientes antes de usar la nueva clave.
- Durante una transición, distribuir ambas claves públicas y definir la fecha de corte.
- Firmar paquetes y bases de datos con la clave autorizada en cada etapa.
- Distribuir revocaciones por el keyring package y comunicar el incidente.
- Probar instalación limpia, actualización y recuperación desde keyring anterior en VM antes de activar una rotación.
- Mantener copias offline y control de acceso documentado para claves privadas; nunca colocarlas en Git, keyring de cliente ni ISO.

## Criterios de aceptación antes de publicar

- [ ] Identidad y huella completa de la clave de release aprobadas.
- [ ] Custodia, backups, expiración, rotación y revocación documentados.
- [ ] Keyring package construido desde material público revisado.
- [ ] ISO firmada y su huella de release verificable independientemente.
- [ ] Instalación limpia en VM confía en la clave correcta sin desactivar firmas.
- [ ] Clave incorrecta, paquete sin firma y base de datos sin firma son rechazados.
- [ ] Actualización desde un repositorio previo funciona bajo política estricta.
- [ ] Endpoint HTTPS y publicación atómica verificados desde un cliente limpio.

## Lo que ya prueba CI

CI genera claves Ed25519 descartables y prueba `pacman-key --populate vivo` en un GPGDir temporal, incluida la confianza y deshabilitación de una clave revocada. También ejecuta `scripts/validate-vivo-keyring` contra ese material para verificar la huella aprobada y la estructura de los archivos. Además construye un repositorio local, importa la clave pública en un keyring pacman temporal, firma localmente la huella efímera, sincroniza e instala con `Required TrustedOnly`. También prueba que un paquete sin firma y una base de datos sin firma sean rechazados. Esta prueba valida el mecanismo de pacman; no valida identidad, custodia o distribución de una clave de producción ni la firma de una ISO.
