-- Ayudantes de presentación usados por las plantillas Etlua del tema catala.

local shared = require("themes.shared")
local dates = fs.doThemeFile("lib/dates.lua")

-- Plantilla para generar la lista de etiquetas/palabras clave clicables con un separador (-)
local keywordListTemplate = etlua.compile([[<%
for i, k in ipairs(keywords) do -%><% if i > 1 then %> - <% end %><a href="<%= pathToRoot %>topics/<%= k %>.html">#<%= k %></a>
<% end -%>]])

local function keywordList(pathToRoot, keywords)
	return keywordListTemplate({ pathToRoot = pathToRoot, keywords = keywords })
end

-- Plantilla para renderizar la lista de entradas (título+fecha)
local postListTemplate = etlua.compile([[
<ul class="post-list-container">
<% for i, item in ipairs(table.sortBy(items, "date", true)) do -%>
    <li class="post-row">
        <span class="post-entry-title">
            <a href="<%= pathToRoot %><%= item.path %>"><%= item.title %></a>
        </span>
        <span class="post-date"><%- htmlifyDateNum(item.date, language) %></span>
    </li>
<% end -%>
</ul>
]])

-- Sólo se muestran las entradas con type = "article" (las páginas no se listan)
local function postList(self, language)
	return postListTemplate({
		pathToRoot = self.pathToRoot,
		htmlifyDateNum = dates.htmlifyDateNum,
		language = language,
		items = table.include(self.items, function (item)
			return item.type == "article" and shared.hasDate(item)
		end),
	})
end

return {
	keywordList = keywordList,
	postList = postList,
}
