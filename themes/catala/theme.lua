-- ==========================================
-- ÍNDICE
-- ==========================================
-- CARGA DE MÓDULOS Y DATOS DEL TEMA
-- AYUDANTES DE FORMATO DE FECHA
-- AYUDANTES DE PALABRAS CLAVE / ETIQUETAS
-- PLANTILLA DE LISTA DE ENTRADAS: blog.etlua
-- ÍNDICE DE CONTENIDOS (TOC): post.etlua
-- GENERADOR DE GRÁFICA POMODORO: status.etlua
-- CONFIGURACIÓN DEL SITIO
-- FLUJO DE COMPILACIÓN
-- ==========================================

-- ==========================================
-- CARGA DE MÓDULOS Y DATOS DEL TEMA
-- ==========================================

-- Cargar funciones y utilidades compartidas del tema
shared = require("themes.shared")

-- Cargar los datos relativos al directorio de este theme.lua
-- (ver fs.doThemeFile en docs/api.md)
local booksData = fs.doThemeFile("../books_data.lua")
local statusData = fs.doThemeFile("../status.lua")

-- ==========================================
-- AYUDANTES DE FORMATO DE FECHA
-- ==========================================

-- Salida de fecha y nombres de meses (formato localizado en español)
local htmlDateTemplate = etlua.compile([[<time datetime="<%= short %>"><%= long %></time>]])

local months = { "Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio", "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre" }

-- Función para generar un formato de fecha corto (p. ej., Marzo 11)
function htmlifyDateShort(date)
	local year, month, day = string.match(date, "^(%d%d%d%d)-(%d%d)-(%d%d)")
	return htmlDateTemplate({ short = date, long = months[string.toNumber(month)] .. " " .. day })
end
-- Función para generar un formato de fecha numérico largo (p. ej., "11-3-2026")
function htmlifyDateNum(date)
	local year, month, day = string.match(date, "^(%d%d%d%d)-(%d%d)-(%d%d)")
	local numericDate = day .. "-" .. month .. "-" .. year
	return htmlDateTemplate({ short = date, long = numericDate })
end
-- Función para generar un formato de fecha largo totalmente localizado (p. ej., "11 de marzo de 2026")
function htmlifyDate(date)
	local year, month, day = string.match(date, "^(%d%d%d%d)-(%d%d)-(%d%d)")
	local longDate = string.toNumber(day) .. " de " .. string.lower(months[string.toNumber(month)]) .. " de " .. year
	return htmlDateTemplate({ short = date, long = longDate })
end

-- ==========================================
-- AYUDANTES DE PALABRAS CLAVE / ETIQUETAS
-- ==========================================

-- Plantilla para generar la lista de etiquetas/palabras clave clicables con un separador (-)
local keywordListTemplate = etlua.compile([[<%
for i, k in ipairs(keywords) do -%><% if i > 1 then %> - <% end %><a href="<%= pathToRoot %>topics/<%= k %>.html">#<%= k %></a>
<% end -%>]])

-- Función para renderizar la plantilla de la lista de palabras clave
function keywordList(pathToRoot, keywords)
	return keywordListTemplate({ pathToRoot = pathToRoot, keywords = keywords })
end

-- ==========================================
-- PLANTILLA DE LISTA DE ENTRADAS: blog.etlua
-- ==========================================

-- Plantilla para renderizar la lista de entradas (título+fecha)
local postListTemplate = etlua.compile([[
<ul class="post-list-container">
<% for i, item in ipairs(table.sortBy(items, "date", true)) do -%>
    <li class="post-row">
        <span class="post-entry-title">
            <a href="<%= pathToRoot %><%= item.path %>"><%= item.title %></a>
        </span>
        <span class="post-date"><%- htmlifyDateNum(item.date) %></span>
    </li>
<% end -%>
</ul>
]])

-- Función para ejecutar la plantilla de la lista de entradas
-- Sólo se muestran las entradas con type = "article" (las páginas no se listan)
function postList(self)
	return postListTemplate({
		pathToRoot = self.pathToRoot,
		items = table.include(self.items, function (item)
			return item.type == "article" and shared.hasDate(item)
		end),
	})
end

-- ==========================================
-- ÍNDICE DE CONTENIDOS (TOC): post.etlua
-- ==========================================
-- Usa el generador nativo de luasmith (lib.item.createTableOfContents)
-- y sustituye el marcador [TOC] (renderizado por md4c como <p>[TOC]</p>).

local function decorateTocLinks(toc)
	-- Usamos divs en lugar de listas para evitar que el navegador genere
	-- marcadores numerados (los encabezados ya incluyen su propia numeración).
	toc = string.gsub(toc, '<ol>', '<div class="toc-level">')
	toc = string.gsub(toc, '</ol>', '</div>')
	toc = string.gsub(toc, '<li>', '<div class="toc-item">')
	toc = string.gsub(toc, '</li>', '</div>')
	return (string.gsub(toc, '<a href="([^"]+)">(.-)</a>', function(href, label)
		return '<a href="' .. href .. '" class="toc-link">' .. label .. '</a>'
	end))
end

local function renderTableOfContents(item)
	if type(item.content) ~= "string" then
		return item.content
	end

	local content = item.content
	local tocBlock = ""

	if string.find(content, "<p>%s*%[TOC%]%s*</p>") then
		-- El reemplazo se hace con función para no interpretar caracteres "%"
		content = string.gsub(content, "<p>%s*%[TOC%]%s*</p>", function () return "" end)
		local toc = lib.item.createTableOfContents(item)
		if toc ~= "" then
			tocBlock = '<div id="toc" class="toc-container">\n'
				.. '<nav class="toc-nav" aria-label="Tabla de contenidos">\n'
				.. decorateTocLinks(toc) .. '\n'
				.. '</nav>\n</div>\n'
		end
	end

	return tocBlock .. '<div class="post-content">\n' .. content .. '\n</div>'
end

-- ==========================================
-- GENERADOR DE GRÁFICA POMODORO: status.etlua
-- ==========================================
function renderPomodoroGraph(pomodoros)
    local html = {'<div class="pomodoro-wrapper">'}
    local months_html = {'<div class="pomodoro-months">'}
    local days_html = {'<div class="pomodoro-grid">'}
    
    local current_year = tonumber(os.date("%Y"))
    local start_time = os.time({year = current_year, month = 1, day = 1, hour = 12})
    local is_leap = (current_year % 4 == 0 and current_year % 100 ~= 0) or (current_year % 400 == 0)
    local days_in_year = is_leap and 366 or 365
    local first_wday = tonumber(os.date("%w", start_time))
    -- Lista de nombres de meses en español
    local month_names = { "Ene", "Feb", "Mar", "Abr", "May", "Jun", "Jul", "Ago", "Sep", "Oct", "Nov", "Dic" }
    local last_month = -1
    
    for i = 1, first_wday do
        table.insert(days_html, '<div class="pomodoro-day empty" style="background-color: transparent; pointer-events: none;"></div>')
    end
    
    for i = 0, days_in_year - 1 do
        local current_time = start_time + (i * 86400)
        local date_str = os.date("%Y-%m-%d", current_time)
        local month_num = tonumber(os.date("%m", current_time))
        
        local col_index = math.floor((i + first_wday) / 7)
        
        if month_num ~= last_month then
            -- left: calc(columna * (12px de ancho + 4px de separación))
            table.insert(months_html, string.format('<span class="pomodoro-month-label" style="left: calc(%d * 16px);">%s</span>', col_index, month_names[month_num]))
            last_month = month_num
        end
        
        local count = pomodoros[date_str] or 0
        local level = 0
        if count > 0 and count <= 3 then level = 1
        elseif count > 3 and count <= 6 then level = 2
        elseif count > 6 and count <= 9 then level = 3
        elseif count > 9 then level = 4 end
        
        local tooltip = string.format("%d pomodoros el %s", count, date_str)
        table.insert(days_html, string.format('<div class="pomodoro-day" data-level="%d" title="%s"></div>', level, tooltip))
    end
    
    table.insert(months_html, '</div>')
    table.insert(days_html, '</div>')
    
    table.insert(html, table.concat(months_html, "\n"))
    table.insert(html, table.concat(days_html, "\n"))
    table.insert(html, '</div>')
    
    return table.concat(html, "\n")
end

-- ==========================================
-- CONFIGURACIÓN DEL SITIO
-- ==========================================
-- Metadatos del sitio centralizados en el tema (no requiere archivo site.lua)
local site = {
	title = "Alunya",
	url = "https://alunya.cat/",
	description = "Breves apuntes sobre temas diversos, cosas cotidianas que aprendo, cosas que sé pero a menudo olvido, y cualquier otra cosa que me apetezca escribir mientras aprendo en público. No siempre es definitivo ni nuevo, pero espero que sea útil o, al menos, interesante.",
	subtitle = "El valor de intentarlo.",
	email = "tac.aynula@tac",
	author = {
		name = "Alan",
		email = "tac.aynula@tac",
	},
	links = {
		{ "Usos", "usos.html" },
		{ "Colofón", "colofon.html" },
		{ "Lecturas", "books.html" },
		{ "Sobre mi", "status.html" },
	},
	footer = [=[
<footer class="window-footer">
        <input type="checkbox" class="toggle" title="Cambiar tema">
        <a href="https://github.com/alunya-cat/alunya-cat.github.io" aria-label="Github">
            <svg viewBox="0 0 24 24" width="20" height="20" stroke="currentColor" stroke-width="2" fill="none" stroke-linecap="round" stroke-linejoin="round">
                <path d="M9 19c-5 1.5-5-2.5-7-3m14 6v-3.87a3.37 3.37 0 0 0-.94-2.61c3.14-.35 6.44-1.54 6.44-7A5.44 5.44 0 0 0 20 4.77 5.07 5.07 0 0 0 19.91 1S18.73.65 16 2.48a13.38 13.38 0 0 0-7 0C6.27.65 5.09 1 5.09 1A5.07 5.07 0 0 0 5 4.77a5.44 5.44 0 0 0-1.5 3.78c0 5.42 3.3 6.61 6.44 7A3.37 3.37 0 0 0 9 18.13V22"></path>
            </svg>
        </a>
        <a href="<%= pathToRoot %>feed.xml"><svg viewBox="0 0 24 24" width="20" height="20" stroke="currentColor" stroke-width="2" fill="none" stroke-linecap="round" stroke-linejoin="round">
                <path d="M4 11a9 9 0 0 1 9 9"></path>
                <path d="M4 4a16 16 0 0 1 16 16"></path>
                <circle cx="5" cy="19" r="1"></circle>
            </svg></a>
        <label class="contact-toggle">
            <input type="checkbox"> <svg viewBox="0 0 24 24" width="20" height="20" stroke="currentColor" stroke-width="2" fill="none" stroke-linecap="round" stroke-linejoin="round">
            <path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"></path>
            <polyline points="22,6 12,13 2,6"></polyline>
            </svg>
            <span class="email-reveal" style="unicode-bidi: bidi-override; direction: rtl;">
                <%= site.email %>
            </span>
        </label>
</footer>
]=],
	keywordDirectoryPattern = nil,
	syntaxAliases = nil,
	checkLinks = nil,
}

-- Compatibilidad con la forma antigua `author = "Nombre"` (el feed compartido
-- espera `author.name` / `author.email`, según docs/api.md)
if type(site.author) == "string" then
	site.author = { name = site.author, email = site.email }
end

-- Definir los directorios de entrada/salida
local source = args[3] or "content"
local destination = args[4] or "./"

-- Clasificación de contenido según su frontmatter:
--   type: article -> se muestra en index.html, feed y listados de etiquetas
--   type: page    -> se genera, pero no se muestra en los listados
-- Si no se especifica, se usa "article"; por compatibilidad, los archivos que
-- empiezan por "_" se consideran "page".
local function isArticle(item)
    return item.type == "article"
end

local function isContent(item)
    return item.type == "article" or item.type == "page"
end

-- ==========================================
-- FLUJO DE COMPILACIÓN
-- ==========================================
-- La secuencia de operaciones que ejecuta el generador de sitios estáticos para construir el sitio
return {
    readFromSource(source),
    
    -- Inyectar archivos estáticos sin procesar que no necesitan compilación
    injectFiles({ 
        ["style.css"] = fs.readThemeFile("style.css"), 
    }),
    
    -- Convertir el contenido Markdown en HTML (incluye soporte nativo de notas al pie)
    processMarkdown(),
    
    -- Omitir el procesamiento de los artículos en borrador
    omitWhen(function (item) return item.draft or item.path == "site.lua" end),

    -- Asignar el tipo (article/page) a partir del frontmatter o del prefijo "_"
    deriveMetadata({
        type = function (item)
            return item.type or (string.match(item.path, "^_") and "page" or "article")
        end,
    }, "%.html$"),
    
    -- Aplicar el resaltado de sintaxis a los bloques de código (helper compartido)
    highlightSyntax({
        aliases = site.syntaxAliases,
        highlightSpan = shared.highlightSpanWithLegacyTag,
    }),
    
    -- Sustituir el marcador [TOC] por el índice generado de forma nativa
    deriveMetadata({ content = renderTableOfContents }, "%.html$"),
    
    -- Calcular el tiempo estimado de lectura de cada artículo
    deriveMetadata({
        readingTime = function (item)
            if not item.content then return "1 min" end
            -- Eliminar temporalmente las etiquetas HTML para contar las palabras con precisión
            local text = string.gsub(item.content, "<.->", " ")
            local _, words = string.gsub(text, "%S+", "")
            local minutes = math.ceil(words / 200) -- Asume una velocidad media de lectura de 200 palabras por minuto
            if minutes < 1 then minutes = 1 end
            return minutes .. " min"
        end
    }, "%.html$"),

    -- Generar páginas de agregación (feed RSS y el índice principal)
    -- Sólo se incluyen los elementos con type = "article"
    aggregate("feed.xml", isArticle),
    aggregate("index.html", isArticle),
    
    -- Generar páginas de índice de etiquetas/palabras clave (articles y pages)
    createIndexes(function (keyword) return "topics/" .. keyword .. ".html" end, "keywords", isContent),
    deriveMetadata({ title = function (item) return item.key end }, "^topics/.-%.html$"),

    -- Inyectar páginas especiales después de los agregados para que no aparezcan
    -- en el listado principal ni en el feed
    injectFiles({
        ["404.html"] = "",
        ["books.html"] = "",
        ["status.html"] = "",
    }),

    -- Configurar los metadatos de la página 404 personalizada
    injectMetadata({
        title = "Página no encontrada", 
        date = "1970-01-01",
    }, "^404%.html$"),

    -- Configurar los metadatos de la página personalizada de la estantería
    injectMetadata({
        title = "Todas las lecturas que he terminado a lo largo de mi vida",
        description = "Puedes pulsar aquellos libros que tienen alguna frase que merece ser recordada.",
        books = booksData,
    }, "^books%.html$"),
    
    -- Inyectar los metadatos globales del sitio y el estado en cada elemento
    injectMetadata({ site = site, status = statusData }),
    
    -- Generar el feed con la plantilla compartida de luasmith
    applyTemplates({ { "^feed.xml$", fs.readThemeFile("../shared/feed.etlua") } }),

    -- Vincular las plantillas `.etlua` específicas a sus archivos de salida correspondientes
    applyTemplates({
        { "%.html$", fs.readThemeFile("post.etlua") },
        { "^topics/.-%.html$", fs.readThemeFile("index.etlua") },
        { "^index%.html$", fs.readThemeFile("blog.etlua") },
        { "^books%.html$", fs.readThemeFile("books.etlua") },
        { "^status%.html$", fs.readThemeFile("status.etlua") },
        { "^404%.html$", fs.readThemeFile("404.etlua") },
    }),
    
    -- Envolver todas las páginas HTML con la plantilla de diseño exterior principal
    applyTemplates({ { "%.html$", fs.readThemeFile("outer.etlua") } }),

    -- Validación final y escritura de la salida
    checkLinks(site.checkLinks),
    writeToDestination(destination),
}
