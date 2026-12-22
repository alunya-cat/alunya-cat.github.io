El siguiente texto está escrito en castellano. Si quieres otro idioma, haz uso de la IA o aprende el idioma en el cual me expreso.

---

Este repositorio alberga el contenido de https://alunya-cat.github.io. Os enseñaré paso a paso cómo tener un blog parecido sin que tengas ningún tipo de conocimiento tecnológico previo, el cual por cierto yo no tengo.

# Creamos nuestra carpeta con el compilador de Luasmith

1. Añadimos el archivo **luasmith** que podemos descargar de su autor [original](https://github.com/jaredkrinke/luasmith/).
2. Reorganizamos el contenido de la carpeta de la siguiente forma, donde *content* tendrá el contenido de los archivos Markdown. Recomiendo tener los archivos .md sin espacios y utilizar los guiones como alternativa porque, si no, cuando se genere la URL aparecerá *%20* donde debería haber un espacio.
3. Ejecutamos `./luasmith catala content out` y encontraremos los archivos generados en formato HTML en la carpeta `out` (el tema usa `./` como destino si no se indica otra carpeta).

# Conectamos el repositorio de Github con nuestra carpeta

1. Obviamente, ya tenemos el repositorio creado y **git** configurado en nuestro ordenador.
2. Hacemos una serie de comandos:

| Comando     |  Qué hace   |
| --- | --- |
|  `git init`   |   Genera *.git*  |
| `git branch -M main`| Especifica el uso de la rama **main** |
| `git add .`| Preparamos los archivos |
| `git config user.name "usuario"`| Configuramos el usuario |
| `git config user.email "correo@ejemplo.cat"`| Configuramos el correo |

3. Tenemos el repositorio listo para subirlo a Github, pero no tenemos la conexión hecha.
	1. Primero creamos la clave SSH en nuestro ordenador con  `ssh-keygen -t ed25519 -C "correo@ejemplo.cat"`.
	2. Activamos el agente SSH y agregamos nuestra clave:
	`eval "$(ssh-agent -s)"`
	`ssh-add ~/.ssh/id_ed25519`
	3. Copiamos nuestra clave entera para luego ir a Github: `cat ~/.ssh/id_ed25519.pub`.
	4. Vamos a *GitHub Settings > SSH and GPG keys > New SSH Key* y copiamos nuestra clave única.

4. Le decimos a nuestro ordenador que haga uso de la conexión SSH con `git remote set-url origin git@github.com:USUARIO/PROYECTO.git`.
5. Confirmamos la conexión con Github mediante `ssh -T git@github.com`. 

# Subimos nuestra carpeta a Github

Con los archivos ya preparados de `git add .` guardamos los cambios con `git commit -m "tu mensaje"` y los subimos con `git push -u origin main`.

Ya tenemos todos los archivos que queríamos en Github, pero *Github Pages* no es capaz de construir el sitio web cuando los archivos *.html* se encuentran dentro de una subcarpeta. 
- Podemos especificar con **git** una rama para *gh-pages* con `git subtree push --prefix out origin gh-pages`, donde **out** es nuestra carpeta donde se encuentran los archivos generados por *luasmith*.
- Tenemos que decirle a *Github Pages* que haga uso de esa rama entrando en *Repository Settings > Pages > Deploy from branch > gh-pages*.

# Listos

Ahora cada vez que modifiquemos los contenidos de la carpeta *content* con Obsidian.MD tendremos que ejecutar el archivo *luasmith* para generar los archivos de la carpeta *out* que serán subidos a Github mediante **git**. 


|  Tabla resumen: |
| --- |
|   ./luasmith catala content out  |
| git add . |
| git commit -m "mensaje" |
| git push -u origin main |

## Contenido y licencias

Este proyecto opera bajo una **doble licencia** para separar el código del contenido editorial:

1. **Código del Tema**
Todo el código fuente desarrollado para este tema está licenciado bajo la **GNU General Public License v3.0 (GPLv3)**.
Esto garantiza que el software permanezca libre y abierto para todo el mundo.
Puedes consultar el texto completo en el archivo [LICENSE](LICENSE).

2. **Contenido (Artículos y Textos)**
Salvo que se indique lo contrario, el contenido de los artículos, las entradas del blog y la documentación está sujeto a la licencia **Creative Commons Reconocimiento-CompartirIgual 4.0 Internacional (CC BY-SA 4.0)**.

Esto significa que eres libre de compartir y adaptar el contenido, siempre que des el crédito adecuado y distribuyas tus contribuciones bajo la misma licencia.

[![CC BY-SA 4.0](https://i.creativecommons.org/l/by-sa/4.0/88x31.png)](http://creativecommons.org/licenses/by-sa/4.0/deed.es)
