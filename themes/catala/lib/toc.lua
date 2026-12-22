-- Índice de contenidos (TOC) para las entradas del tema catala.
-- Usa el generador nativo de Luasmith (lib.item.createTableOfContents) y sustituye
-- el marcador [TOC] por el HTML del índice.
-- Sólo se admite un marcador [TOC] por documento: todas sus apariciones se
-- eliminan y se inserta un único índice al principio del contenido.

local function decorateTocLinks(toc)
	-- Usamos divs en lugar de listas para evitar que el navegador genere
	-- marcadores numerados (los encabezados ya incluyen su propia numeración).
	toc = string.gsub(toc, "<(%/?)(ol)>", function(close)
		return close == "/" and "</div>" or '<div class="toc-level">'
	end)
	toc = string.gsub(toc, "<(%/?)(li)>", function(close)
		return close == "/" and "</div>" or '<div class="toc-item">'
	end)
	return (string.gsub(toc, '<a href="([^"]+)">(.-)</a>', function(href, label)
		return '<a href="' .. href .. '" class="toc-link">' .. label .. '</a>'
	end))
end

local toc = {}

local markerPattern = "<p>%s*%[TOC%]%s*</p>"

-- El reemplazo se hace con función para no interpretar caracteres "%".
local function stripTocMarker(content)
	return (string.gsub(content, markerPattern, function() return "" end))
end

-- Contenido alternativo para el feed: sin índice ni envoltorio .post-content.
function toc.feedContent(item)
	if type(item.content) ~= "string" then
		return item.content
	end
	return stripTocMarker(item.content)
end

function toc.renderTableOfContents(item, language)
	if type(item.content) ~= "string" then
		return item.content
	end

	local content = item.content
	local tocBlock = ""
	local ariaLabel = language.toc.ariaLabel

	if string.find(content, markerPattern) then
		content = stripTocMarker(content)
		local generatedToc = lib.item.createTableOfContents(item)
		if generatedToc ~= "" then
			tocBlock = '<div id="toc" class="toc-container">\n'
				.. '<nav class="toc-nav" aria-label="' .. ariaLabel .. '">\n'
				.. decorateTocLinks(generatedToc) .. '\n'
				.. '</nav>\n</div>\n'
		end
	end

	return tocBlock .. '<div class="post-content">\n' .. content .. '\n</div>'
end

return toc
