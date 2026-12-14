# Sesión Live

## Objetivo

La ISO de desarrollo inicia una sesión de usuario sin privilegios para probar Niri y, cuando esté empaquetado, GPUi Shell. No es una cuenta de instalación ni debe reutilizarse en un sistema instalado.

## Secuencia de arranque prevista

1. systemd-sysusers crea el usuario local `vivo` (UID 1000) y su grupo.
2. systemd-tmpfiles prepara `/home/vivo` y copia los valores predeterminados desde `/etc/skel`.
3. getty realiza autologin únicamente en `tty1` como `vivo`.
4. El shell de login ejecuta `niri-session -l` en esa terminal. La opción `-l` evita que el shell de login relanzado por niri-session vuelva a ejecutar el perfil y cree un bucle.
5. Niri lee `~/.config/niri/config.kdl`; GPUi Shell se iniciará desde Niri cuando su binario esté incluido en la imagen.

La contraseña de root queda bloqueada en el overlay. El usuario Live no recibe privilegios de sudo por defecto.

## Seguridad y alcance

- El autologin es una comodidad para un entorno Live de pruebas, no un mecanismo de autenticación.
- La cuenta y sus datos son efímeros: no deben contener credenciales personales.
- No hay instalador, particionador ni escritura automática en discos internos.
- No se debe añadir el usuario Live a `wheel` ni habilitar sudo sin una necesidad concreta y revisión.
- El acceso administrativo para depuración debe hacerse de forma explícita desde una consola Live, nunca mediante una sesión gráfica como root.

## Confianza de paquetes en la imagen de desarrollo

La imagen Live de desarrollo no configura un repositorio Vivo ni instala
`vivo-linux-keyring`. No existe todavía una clave de publicación aprobada ni
un canal independiente para verificar su huella. Esta omisión es deliberada:
la sesión Live puede probar el escritorio y el hardware, pero no debe crear una
raíz de confianza de paquetes ficticia. CI comprueba que la lista de paquetes
y el overlay no introduzcan accidentalmente esa configuración.

La futura activación requerirá identidad y custodia de claves aprobadas,
fingerprint publicado por un canal independiente, paquete keyring revisado y
pruebas de instalación/actualización con `SigLevel = Required TrustedOnly`.
Hasta entonces, no añadir el paquete ni un bloque de repositorio Vivo a la ISO.

## Validación obligatoria en VM

Antes de usar una ISO en el VivoBook, verificar:

- [ ] El usuario `vivo` existe con UID/GID esperados y home correcto.
- [ ] El autologin ocurre solo en `tty1`; otras TTY conservan login normal.
- [ ] La contraseña de root está bloqueada.
- [ ] Los archivos de configuración quedan propiedad de `vivo`.
- [ ] `niri-session` inicia una sesión Wayland sin ejecutarse como root.
- [ ] Se puede volver a TTY y cerrar sesión sin bloquear el arranque.
- [ ] Red, audio, brillo, suspensión y apagado se comportan correctamente.
- [ ] GPUi Shell está empaquetado, inicia y no deja errores críticos en journal.

La secuencia anterior es el diseño incorporado al overlay; hasta completar estas pruebas no debe describirse como validada.
