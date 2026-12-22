-- Clasificación de contenido, validación de fechas y tiempo de lectura.

local shared = require("themes.shared")

local content = {}

-- Clasificación de contenido según su frontmatter:
--   type: article -> se muestra en index.html, feed y listados de etiquetas
--   type: page    -> se genera, pero no se muestra en los listados
-- Si no se especifica, se usa "article"; por compatibilidad, los archivos que
-- empiezan por "_" se consideran "page".
function content.isArticle(item)
	return item.type == "article"
end

function content.isContent(item)
	return item.type == "article" or item.type == "page"
end

-- Validación temprana de fechas: lanza un error con el archivo afectado.
function content.validateDate(item, language)
	if item.date ~= nil and item.date ~= "" then
		local ok, err = pcall(shared.parseYamlDate, item.date, language.errors)
		if not ok then
			error(string.format(language.errors.date_validation, item.path, tostring(err)))
		end
	end
	return item.date
end

-- Envolver las tablas en un contenedor propio para permitir scroll horizontal
-- interno sin desplazar lateralmente toda la página.
function content.wrapTables(item)
	if type(item.content) ~= "string" then
		return item.content
	end
	return (string.gsub(item.content, "(<table[^>]*>.-</table>)", function(tableHtml)
		return '<div class="table-wrapper">' .. tableHtml .. '</div>'
	end))
end

-- Heurística de tiempo de lectura: texto sin etiquetas ni comentarios HTML,
-- contando palabras a una velocidad media de 200 palabras por minuto.
function content.estimateReadingTime(item, language)
	local readingTime = language.readingTime
	if not item.content then return readingTime.default end
	local text = string.gsub(item.content, "<!%-%-.-%-%->", " ")
	text = string.gsub(text, "<[^>]*>", " ")
	local _, words = string.gsub(text, "%S+", "")
	local minutes = math.ceil(words / 200)
	if minutes < 1 then minutes = 1 end
	return minutes .. readingTime.suffix
end

return content
