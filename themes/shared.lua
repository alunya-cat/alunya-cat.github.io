-- Helpers
local function escapeQuotes(str)
	return string.gsub(str, "\"", [[\"]])
end

local months = { "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December" }

local function isLeapYear(year)
	return (year % 4 == 0 and year % 100 ~= 0) or year % 400 == 0
end

local function daysInMonth(year, month)
	local days = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }
	if month == 2 and isLeapYear(year) then
		return 29
	end
	return days[month]
end

local defaultDateMessages = {
	invalid_type = "Fecha inválida: se esperaba una cadena con formato YYYY-MM-DD[ HH:MM], recibido %s",
	invalid_format = "Fecha inválida '%s': se esperaba el formato YYYY-MM-DD[ HH:MM]",
	month_range = "Fecha inválida '%s': el mes debe estar entre 01 y 12",
	day_range = "Fecha inválida '%s': el día no es válido para el mes %s de %s",
	hour_range = "Fecha inválida '%s': la hora debe estar entre 00:00 y 23:59",
}

local function parseYamlDate(str, messages)
	local function errorMessage(key, ...)
		local template = (messages and messages[key]) or defaultDateMessages[key]
		return string.format(template, ...)
	end

	if type(str) ~= "string" then
		error(errorMessage("invalid_type", type(str)))
	end

	local year, month, day = string.match(str, "^(%d%d%d%d)-(%d%d)-(%d%d)")
	if not (year and month and day) then
		error(errorMessage("invalid_format", str))
	end

	local numericYear, numericMonth, numericDay = tonumber(year), tonumber(month), tonumber(day)
	if numericMonth < 1 or numericMonth > 12 then
		error(errorMessage("month_range", str))
	end
	if numericDay < 1 or numericDay > daysInMonth(numericYear, numericMonth) then
		error(errorMessage("day_range", str, month, year))
	end

	local hour, minute = string.match(string.sub(str, 11), "(%d%d):(%d%d)")
	if hour then
		local numericHour, numericMinute = tonumber(hour), tonumber(minute)
		if numericHour > 23 or numericMinute > 59 then
			error(errorMessage("hour_range", str))
		end
	end

	return year, month, day, hour, minute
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
local function atomifyItemContent(item, siteUrl)
	if item.feedContent then
		local feedItem = {}
		for key, value in pairs(item) do
			feedItem[key] = value
		end
		feedItem.content = item.feedContent
		return lib.item.repathRelativeLinks(feedItem, siteUrl)
	end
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
	parseYamlDate = parseYamlDate,
	yamlDateToIso = yamlDateToIso,
}

