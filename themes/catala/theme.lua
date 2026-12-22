-- ==========================================
-- CARGA DE MÓDULOS DEL TEMA
-- ==========================================

-- Cargar funciones y utilidades compartidas del tema
shared = require("themes.shared")

-- Módulos y configuración relativos al directorio de este theme.lua
local dates = fs.doThemeFile("lib/dates.lua")
local toc = fs.doThemeFile("lib/toc.lua")
local presentation = fs.doThemeFile("lib/presentation.lua")
local content = fs.doThemeFile("lib/content.lua")
local site = fs.doThemeFile("config.lua")
local language = fs.doThemeFile("lib/language-" .. (site.language or "es") .. ".lua")

-- ==========================================
-- CONTRATO DE GLOBALES PARA LAS PLANTILLAS ETLUA
-- ==========================================
-- Las plantillas resuelven en el entorno global únicamente estos símbolos:
--   - shared: módulo compartido (usado por shared/feed.etlua)
--   - htmlifyDate: formato de fecha larga (usado por post.etlua)
--   - keywordList: lista de etiquetas clicables (usado por post.etlua)
--   - postList: listado de entradas (usado por blog.etlua e index.etlua)
-- Además, injectMetadata expone `site` y `language` en el contexto de las plantillas.
-- No se deben añadir nuevas globales accidentales.
htmlifyDate = function(date) return dates.htmlifyDate(date, language) end
keywordList = presentation.keywordList
postList = function(self) return presentation.postList(self, language) end

local function renderTableOfContents(item)
	return toc.renderTableOfContents(item, language)
end

-- Directorios de entrada/salida
local source = args[3] or "content"
local destination = args[4] or "./"

-- ==========================================
-- FLUJO DE COMPILACIÓN
-- ==========================================
return {
	readFromSource(source),

	-- Inyectar archivos estáticos sin procesar que no necesitan compilación
	injectFiles({
		["style.css"] = fs.readThemeFile("style.css"),
	}),

	-- Convertir el contenido Markdown en HTML (incluye soporte nativo de notas al pie)
	processMarkdown(),

	-- Omitir el procesamiento de los artículos en borrador
	omitWhen(function (item) return item.draft end),

	-- Asignar el tipo (article/page) a partir del frontmatter o del prefijo "_"
	deriveMetadata({
		type = function (item)
			return item.type or (string.match(item.path, "^_") and "page" or "article")
		end,
	}, "%.html$"),

	-- Validar las fechas de forma temprana, antes de renderizar plantillas
	deriveMetadata({
		date = function (item) return content.validateDate(item, language) end,
	}, "%.html$"),

	-- Aplicar el resaltado de sintaxis a los bloques de código (helper compartido)
	highlightSyntax({
		highlightSpan = shared.highlightSpanWithLegacyTag,
	}),

	-- Guardar el contenido sin TOC para la versión ligera del feed.
	-- Las transformaciones posteriores (TOC y envoltorio de tablas) se aplican
	-- sólo al HTML de las páginas; si alguna debe afectar al feed, debe hacerse
	-- antes de esta instantánea.
	deriveMetadata({ feedContent = toc.feedContent }, "%.html$"),

	-- Sustituir el marcador [TOC] por el índice generado de forma nativa
	deriveMetadata({ content = renderTableOfContents }, "%.html$"),

	-- Envolver las tablas para que tengan su propio scroll horizontal
	deriveMetadata({ content = content.wrapTables }, "%.html$"),

	-- Calcular el tiempo estimado de lectura de cada artículo
	deriveMetadata({
		readingTime = function (item) return content.estimateReadingTime(item, language) end,
	}, "%.html$"),

	-- Generar páginas de agregación (feed Atom sin TOC y el índice principal).
	-- Sólo se incluyen los elementos con type = "article".
	aggregate("feed.xml", content.isArticle),
	aggregate("index.html", content.isArticle),

	-- Generar páginas de índice de etiquetas/palabras clave (articles y pages)
	createIndexes(function (keyword) return "topics/" .. keyword .. ".html" end, "keywords", content.isContent),
	deriveMetadata({ title = function (item) return item.key end }, "^topics/.-%.html$"),

	-- Inyectar páginas especiales después de los agregados para que no aparezcan
	-- en el listado principal ni en el feed
	injectFiles({
		["404.html"] = "",
	}),

	-- Configurar los metadatos de la página 404 personalizada
	injectMetadata({
		title = language.notFound.title,
		date = "1970-01-01",
	}, "^404%.html$"),

	-- Inyectar los metadatos globales del sitio y el idioma en cada elemento
	injectMetadata({ site = site, language = language }),

	-- Generar el feed con la plantilla compartida de luasmith
	applyTemplates({ { "^feed.xml$", fs.readThemeFile("../shared/feed.etlua") } }),

	-- Vincular las plantillas `.etlua` específicas a sus archivos de salida correspondientes
	applyTemplates({
		{ "%.html$", fs.readThemeFile("post.etlua") },
		{ "^topics/.-%.html$", fs.readThemeFile("index.etlua") },
		{ "^index%.html$", fs.readThemeFile("blog.etlua") },
		{ "^404%.html$", fs.readThemeFile("404.etlua") },
	}),

	-- Envolver todas las páginas HTML con la plantilla de diseño exterior principal
	applyTemplates({ { "%.html$", fs.readThemeFile("outer.etlua") } }),

	-- Validación final y escritura de la salida
	checkLinks(),
	writeToDestination(destination),
}
