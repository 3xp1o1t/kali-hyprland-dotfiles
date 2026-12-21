# Traducir la documentación

El idioma principal del proyecto es **español**. Traducciones bienvenidas. 🌐

## Cómo
1. Copia el README a `docs/i18n/README.<código>.md`, usando un código
   [ISO 639-1](https://es.wikipedia.org/wiki/ISO_639-1): `en`, `pt`, `fr`...
2. Traduce el texto. **No traduzcas** comandos, rutas, nombres de etapas (`snapshot`, `hypr-post`...),
   variables (`SDDM_THEME_VARIANT`) ni atajos de teclado.
3. Arregla los enlaces relativos: desde `docs/i18n/` los archivos de la raíz son `../../LICENSE`, etc.
4. Añade tu idioma a la línea **Idiomas** al principio de `README.md`.
5. En la primera línea de tu traducción indica de qué commit del README partiste:
   `<!-- traducido de README.md @ <hash corto> -->`. Así es fácil saber cuándo hay que actualizarla.
6. Abre un PR con el título `i18n(<código>): ...`.

Los comentarios dentro de los scripts se quedan en español.

## Mantener una traducción
Si cambias el `README.md` en español, no hace falta que actualices las traducciones: abre un
issue con la plantilla *Traducción* para avisar.
