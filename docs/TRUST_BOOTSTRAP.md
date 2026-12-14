# Bootstrap de confianza del repositorio Vivo

## Estado
Este documento fija el diseño previsto; **no habilita un repositorio ni instala claves**. Todavía no existe una clave de publicación Vivo, una huella oficial ni un endpoint de producción. El paquete vivo-linux-keyring tiene una receta protegida, pero no puede producir un paquete válido sin material público real aprobado.
La verificación exige comprobar la huella completa por un canal independiente y después marcar esa clave como confiable para pacman, exigiendo firmas de la base de datos y de cada paquete.
## Modelo de confianza para instalaciones nuevas
El paquete separado vivo-linux-keyring contiene solo material público:
- /usr/share/pacman/keyrings/vivo.gpg: keyring público.
- /usr/share/pacman/keyrings/vivo-trusted: huellas completas autorizadas.
- /usr/share/pacman/keyrings/vivo-revoked: huellas revocadas, cuando existan.
La receta está en packaging/vivo-linux-keyring/PKGBUILD. Requiere VIVO_KEYRING_SOURCE_DIR y VIVO_KEYRING_FINGERPRINT explícitos y ejecuta scripts/validate-vivo-keyring antes de instalar archivos. Sin esos parámetros la construcción falla deliberadamente. No hay claves ni fixtures en Git; la clave privada nunca forma parte del paquete.
El formato coincide con pacman-key --populate: vivo.gpg contiene claves públicas, vivo-trusted usa líneas HUELLA_COMPLETA:6: y vivo-revoked contiene huellas a deshabilitar. pacman-key --populate vivo carga esos archivos desde /usr/share/pacman/keyrings. CI crea archivos efímeros en un contenedor desechable y valida población, confianza y revocación. Esas claves no son aptas para releases.
La ISO oficial deberá incluir una versión revisada del paquete y poblar el keyring Vivo durante la preparación Live. Cada release deberá publicar checksum y firma; la huella de release debe anunciarse por un canal independiente.
En instalaciones ajenas a la ISO Vivo, el usuario deberá comparar la huella completa con un canal independiente antes de importar y confiar la clave. HTTPS por sí solo no prueba la identidad de la clave.
## Configuración del repositorio
Solo con endpoint HTTPS y clave de producción se habilitará:
```ini
[vivo]
SigLevel = Required TrustedOnly
Server = https://packages.example.invalid/$arch
```
El hostname es un marcador no funcional. No activar el fragmento mientras siga siendo un ejemplo. No usar TrustAll ni desactivar firmas.
## Rotación y revocación
- Publicar la nueva huella por canales independientes antes de usarla.
- Durante la transición, distribuir ambas claves y definir fecha de corte.
- Distribuir revocaciones por el paquete keyring y comunicar incidentes.
- Probar instalación, actualización y recuperación en VM.
- Mantener claves privadas offline; nunca colocarlas en Git, keyring cliente ni ISO.
## Criterios antes de publicar
- [ ] Identidad y huella completa aprobadas.
- [ ] Custodia, backups, expiración, rotación y revocación documentados.
- [ ] Paquete keyring construido desde material público revisado.
- [ ] ISO firmada y huella verificable independientemente.
- [ ] Instalación limpia y actualización probadas con firmas estrictas.
- [ ] Paquetes y bases de datos sin firma rechazados.
- [ ] Endpoint HTTPS y publicación atómica verificados.
## Lo que ya prueba CI
CI genera claves Ed25519 descartables y prueba pacman-key --populate vivo en un GPGDir temporal, incluida confianza y deshabilitación de una clave revocada. También ejecuta scripts/validate-vivo-keyring. El constructor de repositorio se prueba con cliente pacman aislado y política Required TrustedOnly, incluyendo rechazo de paquetes y bases de datos sin firma. Esto valida mecanismos, no identidad ni custodia de claves de producción.
La receta vivo-linux-keyring es scaffolding protegido y CI ya construye el paquete con claves efímeras, verifica su payload y prueba instalación, actualización y eliminación en un root pacman aislado. La política de firmas relajada se limita a esos paquetes fixture locales; el repositorio de producción deberá exigir Required TrustedOnly. No se publica ni se incluye en la ISO.