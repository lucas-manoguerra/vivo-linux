# Plan de pruebas

El desarrollo se divide en etapas. Superar una etapa no autoriza automáticamente a instalar el sistema en el disco interno.

## Etapa 1 — Construcción y CI

- [x] CI valida sintaxis Bash y ShellCheck.
- [x] CI valida la configuración de Niri con `niri validate`.
- [x] CI comprueba que `.SRCINFO` coincide con `PKGBUILD`.
- [x] CI construye `vivo-linux-system` en Arch Linux.
- [x] Perfil archiso versionado.
- [x] Dependencias de construcción documentadas.
- [x] CI prepara el perfil archiso desde el template oficial en un entorno limpio.
- [ ] ISO generada desde un entorno limpio.
- [ ] Sumas SHA-256 generadas y verificadas.
- [ ] Registro de versiones y fecha de construcción.
- [x] Prueba automatizada del usuario y sesión Live pasa en CI.

La CI #35 completó estas verificaciones y publicó el artefacto `vivo-linux-system-package`.
El artefacto corresponde al paquete `vivo-linux-system 0.1.0-1`, no a una ISO.
SHA-256 del ZIP del artefacto de Actions: `b7b4621f72d72f431cbb4b0062921dee05d6397f3792057ecb4c8120f601e60f`.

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
