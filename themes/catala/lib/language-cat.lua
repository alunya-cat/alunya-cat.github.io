-- Textos fijos del tema catala en catalán.

return {
	code = "cat",
	htmlLang = "ca-ES",

	date = {
		months = {
			"Gener",
			"Febrer",
			"Març",
			"Abril",
			"Maig",
			"Juny",
			"Juliol",
			"Agost",
			"Setembre",
			"Octubre",
			"Novembre",
			"Desembre",
		},
		longFormat = "{day} de {month} de {year}",
		lowercaseMonth = true,
	},

	readingTime = {
		default = "1 min",
		suffix = " min",
	},

	errors = {
		invalid_type = "Data invàlida: s'esperava una cadena amb format YYYY-MM-DD[ HH:MM], rebut %s",
		invalid_format = "Data invàlida '%s': s'esperava el format YYYY-MM-DD[ HH:MM]",
		month_range = "Data invàlida '%s': el mes ha d'estar entre 01 i 12",
		day_range = "Data invàlida '%s': el dia no és vàlid per al mes %s de %s",
		hour_range = "Data invàlida '%s': l'hora ha d'estar entre 00:00 i 23:59",
		date_validation = "No s'ha pogut validar la data de '%s': %s",
	},

	footer = {
		themeToggle = "Canviar tema",
	},

	outer = {
		skipToContent = "Salta al contingut",
		home = "Inici",
		menuToggle = "Mostra o amaga el menú",
		mainNav = "Navegació principal",
	},

	toc = {
		ariaLabel = "Taula de continguts",
	},

	blog = {
		articlesTitle = "Llista d'articles",
	},

	index = {
		tagHeading = "Articles amb l'etiqueta",
	},

	notFound = {
		title = "Pàgina no trobada",
		heading = "Ups, pàgina no trobada",
		message = "Ho sento, la pàgina que busques no existeix, s'ha mogut o potser no ha existit mai.",
		backHome = "Torna a l'inici",
	},
}
