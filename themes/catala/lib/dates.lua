-- Utilidades de formato de fecha localizadas para el tema catala.

local shared = require("themes.shared")

local htmlDateTemplate = etlua.compile([[<time datetime="<%= short %>"><%= long %></time>]])

local dates = {}

-- Formato numérico deseado con ceros a la izquierda: "DD-MM-YYYY".
function dates.htmlifyDateNum(date, language)
	local year, month, day = shared.parseYamlDate(date, language and language.errors)
	local numericDate = day .. "-" .. month .. "-" .. year
	return htmlDateTemplate({ short = date, long = numericDate })
end

-- Formato largo localizado usando months, longFormat y lowercaseMonth del idioma.
function dates.htmlifyDate(date, language)
	local year, month, day = shared.parseYamlDate(date, language and language.errors)
	local months = language.date.months
	local monthName = months[string.toNumber(month)]
	if language.date.lowercaseMonth then
		monthName = string.lower(monthName)
	end

	local longDate = language.date.longFormat
	longDate = string.gsub(longDate, "{day}", function() return tostring(string.toNumber(day)) end)
	longDate = string.gsub(longDate, "{month}", function() return monthName end)
	longDate = string.gsub(longDate, "{year}", function() return year end)

	return htmlDateTemplate({ short = date, long = longDate })
end

return dates
