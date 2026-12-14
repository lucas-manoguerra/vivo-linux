# Plan de pruebas

El desarrollo se divide en etapas. Superar una etapa no autoriza automáticamente a instalar el sistema en el disco interno.

## Etapa 1 — Construcción y CI

- [x] CI valida sintaxis Bash y ShellCheck.
- [x] CI valida la configuración de Niri con `niri validate`.
- [x] CI comprueba que `.SRCINFO` coincide con `PKGBUILD`.
- [x] CI construye `vivo-linux-system` en Arch Linux.
- [x] CI instala y reinstala el paquete con `pacman` dentro de un root temporal aislado.
- [x] CI instala una versión anterior y la actualiza a la nueva en un root temporal aislado de pacman.
- [x] La prueba de actualización verifica que la versión instalada cambia a la nueva versión del paquete.
- [x] La actualización conserva configuraciones personalizadas bajo `/home` y `/etc`.
- [x] Perfil archiso versionado.
- [x] Dependencias de construcción documentadas.
- [x] CI prepara el perfil archiso desde el template oficial en un entorno limpio.
- [x] Prueba automatizada del usuario y sesión Live pasa en CI.
- [ ] ISO generada desde un entorno limpio.
- [ ] Sumas SHA-256 generadas y verificadas.
- [ ] Registro de versiones y fecha de construcción.

Las ejecuciones de CI publican el paquete `vivo-linux-system-package` como artefacto de Actions. Estos artefactos son temporales y no constituyen todavía un repositorio pacman público ni firmado. La antigua CI #35 publicó `vivo-linux-system 0.1.0-1`; las versiones posteriores deben consultarse en la ejecución correspondiente.

La prueba pacman usa un root temporal dentro del contenedor Arch de CI. No instala el paquete en el anfitrión ni en el ASUS. CI construye una copia del paquete con `pkgrel` anterior y la versión actual, instala la primera y actualiza a la segunda con pacman. Comprueba el cambio de versión y que las configuraciones personalizadas externas al paquete permanecen intactas. Esto valida la mecánica de actualización del paquete base, pero no una migración de esquema de configuración: actualmente no se ejecutan scripts de migración ni se distribuyen configuraciones sobre `/etc` o `/home`.

## Etapa 2 — Máquina virtual

- [ ] La ISO arranca en UEFI.
- [ ] Se alcanza una sesión gráfica.
- [ ] niri inicia correctamente.
- [ ] GPUi Shell inicia y muestra sus componentes.
- [ ] Terminal y aplicaciones básicas funcionan.
- [ ] Audio virtual, red y portales se comportan correctamente.
- [ ] Reinicio y apagado funcionan.

Las pruebas de VM no sustituyen las pruebas de hardware real.

## Etapa 3 — ASUS VivoBook en modo Live

Arrancar desde USB seleccionando explícitamente la opción Live. No ejecutar instaladores ni herramientas de particionado.

- [ ] Pantalla y aceleración gráfica.
- [ ] Wi-Fi y Bluetooth.
- [ ] Audio, micrófono y auriculares.
- [ ] Teclado y touchpad.
- [ ] Brillo y teclas Fn.
- [ ] Cámara y otros periféricos.
- [ ] Suspensión y reanudación.
- [ ] Temperaturas, consumo y estabilidad.
- [ ] GPUi Shell y niri durante una sesión prolongada.

## Etapa 4 — Evaluación

Comparar con el sistema actual usando escenarios equivalentes: arranque, reposo, navegación, reproducción multimedia y suspensión. Documentar fallos y regresiones antes de cambiar paquetes o parámetros.

## Límite de seguridad

Hasta que el usuario lo autorice expresamente, no se formatea, particiona, instala ni modifica el SSD interno. Las pruebas se limitan a entornos aislados, máquinas virtuales y sesiones Live no persistentes.
