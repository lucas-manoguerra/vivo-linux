# Construcción de la ISO

Esta carpeta contendrá el perfil de archiso de vivo-linux.

## Estado

Todavía no hay un perfil de construcción ejecutable. Primero se está documentando la arquitectura y cerrando la selección de paquetes. No copiar un perfil genérico y publicarlo como ISO funcional sin probarlo.

## Próximos entregables

- Perfil archiso basado en la plantilla oficial compatible con la versión de Arch elegida.
- Lista explícita de paquetes.
- Overlay de archivos de configuración.
- Scripts pequeños y auditables para personalización.
- Instrucciones de construcción en un entorno Arch limpio.
- Verificación de integridad de la ISO.

## Reglas

- No incluir credenciales, claves privadas ni datos personales.
- No ejecutar instaladores automáticamente al arrancar.
- No incluir acciones automáticas de particionado o escritura en discos.
- La sesión Live debe ser el comportamiento predeterminado.
- Registrar la fecha, versión de paquetes y checksum de cada artefacto.
