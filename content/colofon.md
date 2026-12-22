---
title: Colofón
description: 
date: 2026-01-18
update: 
keywords: [blog]
type: page
---

Cuando oí hablar por primera vez de este tipo de páginas, no entendí realmente a qué se referían. Para mí, «el colofón» es un texto al final de un documento que proporciona información sobre su autoría e impresión.

Tuve que investigar un poco y entender que este colofón se encuentra en una página separada para describir las herramientas, los sistemas y las fuentes utilizados para crear el sitio web y para reconocer los recursos empleados para producirlo.

Por tanto, incluye el software, el hardware y los lenguajes de programación utilizados en la preparación de los textos y en la creación del sitio, así como el tipo de servidor en el que se ejecuta. 

Todo su contenido está escrito en archivos Markdown mediante cualquier editor de texto; actualmente utilizo *VSCodium*.

Posteriormente ejecuto el archivo *luasmith* para generar los archivos de la carpeta *out* que serán subidos a Github mediante **git**.

## Infraestructura

- **Registrador del dominio**: Github Pages.
- **Alojamiento**: Github Pages.
- **Repositori**: https://github.com/alunya-cat
- **Despliegue**: [Github Actions](https://github.com/alunya-cat/alunya-cat.github.io/blob/main/.github/workflows/static.yml).

## Stack tecnológico

- **Generador del sitio**: [Luasmith](https://github.com/jaredkrinke/luasmith/)
- **Tema**: Tema original de [blog](https://github.com/jaredkrinke/luasmith/tree/main/themes/blog), el que viene por defecto con *Luasmith*, pero ahora muy modificado que yo llamo *catalán*.

## Diseño y características

- Un pie de página con enlaces útiles.
- Un botón para cambiar entre el modo claro y oscuro.
- `site.description` en *theme.lua* para una breve descripción del blog.
- `site.email` en *theme.lua* para añadir tu email. Este debe estar al revés para ofuscarlo.
-   Una página de error 404 ([https://alunya-cat.github.io/404.html](https://alunya-cat.github.io/404.html))
-   Borradores o archivos Markdown que no quiero que aparezcan en la lista de índice, pero que quiero que se generen igualmente para poder acceder a ellos mediante un enlace directo. Esto se consigue con `^[^_].*%.html$`, lo que significa que todos los archivos Markdown que empiecen con un guion bajo se tratarán de esta manera.
- Ofuscación del correo electrónico mediante CSS `unicode-bidi: bidi-override; direction: rtl`.
- Seguimiento RSS localizado en [https://alunya-cat.github.io/feed.xml](https://alunya-cat.github.io/feed.xml).
- Se le ha añadido la etiqueta **update** al Markdown que se ve reflejado en:
  - *theme.lua* con `<div class="date-update"><%= item.update %></div>`.
  - *post.lua* con `<div class="date-update"><%= update %></div>`.
- Se le ha añadido la etiqueta **keyword** a *theme.lua* con `<div class="keyword">
    <% if item.keywords then -%>
        <%- keywordList(pathToRoot, item.keywords) %>
    <% end -%></div><% end -%>
`
- Se le ha añadido la etiqueta **description** a *theme.lua* con `<div class="description"><%= item.description %></div>`.
- Se le ha añadido la etiqueta **readingTime** a *theme.lua* con `<%= item.readingTime %>`.

## Contenido y licencias

Este proyecto opera bajo una **doble licencia** para separar el código del contenido editorial:

1. **Código del Tema**

Todo el código fuente desarrollado para este tema está licenciado bajo la **GNU General Public License v3.0 (GPLv3)**.
Esto garantiza que el software permanezca libre y abierto para todo el mundo.
Puedes consultar el texto completo en el archivo [LICENSE](https://github.com/alunya-cat/alunya-cat.github.io/blob/main/LICENSE).

2. **Contenido (Artículos y Textos)**

Salvo que se indique lo contrario, el contenido de los artículos, las entradas del blog y la documentación está sujeto a la licencia **Creative Commons Reconocimiento-CompartirIgual 4.0 Internacional (CC BY-SA 4.0)**.
Esto significa que eres libre de compartir y adaptar el contenido, siempre que des el crédito adecuado y distribuyas tus contribuciones bajo la misma licencia.

## Analíticas y privacidad

- **Analíticas**: Este sitio no posee ni utiliza servicios de analítica.
- **Cookies**: Este sitio no utiliza cookies.
- **Anuncios**: Este sitio está completamente libre de anuncios.
- **Conservación de datos**: Nosotros no guardamos ningún dato de tu visita.

Los artículos de este sitio pueden incluir contenido incrustado (por ejemplo, vídeos, imágenes, artículos, etc.). El contenido incrustado de otras webs se comporta exactamente igual que si el visitante hubiera visitado la otra web.

Estas webs pueden recopilar datos sobre ti, utilizar cookies, incrustar un seguimiento adicional de terceros y supervisar tu interacción con este contenido incrustado, incluido el seguimiento de tu interacción con el contenido incrustado si tienes una cuenta y has iniciado sesión en esa web.