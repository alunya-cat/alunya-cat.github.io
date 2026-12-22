-- Helpers
local function escapeQuotes(str)
	return string.gsub(str, "\"", [[\"]])
end

local months = { "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December" }

local function parseYamlDate(str)
	local year, month, day = string.match(str, "^(%d%d%d%d)-(%d%d)-(%d%d)")
	local hour, minute = string.match(string.sub(str, 11), "%d%d:%d%d")
	if year and month and day then
		return year, month, day, hour, minute
	else
		error("Failed to parse date: " .. str)
	end
end

local function formatDate(str)
	local year, month, day = parseYamlDate(str)
	return months[string.toNumber(month)] .. " " .. string.toNumber(day) .. ", " .. year
end

local function yamlDateToIso(str)
	local year, month, day, hour, minute = parseYamlDate(str)
	return year .. "-" .. month .. "-" .. day .. "T" .. (hour or "00") .. ":" .. (minute or "00") .. ":00.000Z"
end

local function hasDate(item)
	return item.date
end

-- Atom feed helpers
function atomifyItemContent(item, siteUrl)
	return lib.item.repathRelativeLinks(item, siteUrl)
end

-- Syntax highlighting for legacy browsers
local tagToElement = {}
for e, list in pairs({
	i = {"comment", "preprocessor", "bold", "italic", "number", "underline", "string"},
	b = {"tag", "function", "heading", "label", "annotation", "class", "type", "keyword"},
	u = {"link", "list", "error", "regex"},
}) do
	for _, t in ipairs(list) do
		tagToElement[t] = e
	end
end

local utf8Pending = ""
local utf8PendingTag = nil

local function utf8SequenceLength(byte)
	if not byte then
		return nil
	end
	if byte < 0x80 then
		return 1
	elseif byte >= 0xC2 and byte <= 0xDF then
		return 2
	elseif byte >= 0xE0 and byte <= 0xEF then
		return 3
	elseif byte >= 0xF0 and byte <= 0xF4 then
		return 4
	end
	return nil
end

local function wrapHighlighted(verbatim, tag)
	if verbatim == "" then
		return ""
	end
	local element = tagToElement[tag] or "span"
	return "<" .. element .. " class=\"hl-" .. tag .. "\">" .. verbatim .. "</" .. element .. ">"
end

-- El resaltador de sintaxis trabaja byte a byte y puede dividir un carácter
-- UTF-8 en varios tokens. Reagrupamos los bytes de una misma secuencia antes
-- de envolverlos en HTML para no generar documentos UTF-8 inválidos.
local function highlightSpanWithLegacyTag(verbatim, tag)
	if verbatim == "" then
		return ""
	end

	local out = {}
	local i = 1

	if utf8Pending ~= "" then
		if utf8PendingTag == tag then
			local expected = utf8SequenceLength(string.byte(utf8Pending, 1)) or 0
			while utf8Pending ~= "" and i <= #verbatim do
				local b = string.byte(verbatim, i)
				if b >= 0x80 and b <= 0xBF then
					utf8Pending = utf8Pending .. string.sub(verbatim, i, i)
					i = i + 1
					if #utf8Pending >= expected then
						table.insert(out, wrapHighlighted(utf8Pending, utf8PendingTag))
						utf8Pending = ""
						utf8PendingTag = nil
					end
				else
					break
				end
			end
			if utf8Pending ~= "" then
				if i <= #verbatim then
					table.insert(out, wrapHighlighted(utf8Pending, utf8PendingTag))
					utf8Pending = ""
					utf8PendingTag = nil
				else
					return table.concat(out)
				end
			end
		else
			table.insert(out, wrapHighlighted(utf8Pending, utf8PendingTag))
			utf8Pending = ""
			utf8PendingTag = nil
		end
	end

	while i <= #verbatim do
		local b = string.byte(verbatim, i)
		local len = utf8SequenceLength(b)

		if len and len > 1 then
			if i + len - 1 <= #verbatim then
				table.insert(out, wrapHighlighted(string.sub(verbatim, i, i + len - 1), tag))
				i = i + len
			else
				utf8Pending = string.sub(verbatim, i)
				utf8PendingTag = tag
				i = #verbatim + 1
			end
		elseif b < 0x80 then
			local j = i
			while j <= #verbatim and string.byte(verbatim, j) < 0x80 do
				j = j + 1
			end
			table.insert(out, wrapHighlighted(string.sub(verbatim, i, j - 1), tag))
			i = j
		else
			table.insert(out, wrapHighlighted(string.sub(verbatim, i, i), tag))
			i = i + 1
		end
	end

	return table.concat(out)
end

local function highlightSpanWithoutClass(verbatim, tag)
	local element = tagToElement[tag]
	if element then
		return "<" .. element .. ">" .. verbatim .. "</" .. element .. ">"
	else
		return verbatim
	end
end

return {
	atomifyItemContent = atomifyItemContent,
	escapeQuotes = escapeQuotes,
	formatDate = formatDate,
	hasDate = hasDate,
	highlightSpanWithLegacyTag = highlightSpanWithLegacyTag,
	highlightSpanWithoutClass = highlightSpanWithoutClass,
	yamlDateToIso = yamlDateToIso,
}

