-- Textos fijos del tema catala en castellano.

return {
	code = "es",
	htmlLang = "es-ES",

	date = {
		months = {
			"Enero",
			"Febrero",
			"Marzo",
			"Abril",
			"Mayo",
			"Junio",
			"Julio",
			"Agosto",
			"Septiembre",
			"Octubre",
			"Noviembre",
			"Diciembre",
		},
		longFormat = "{day} de {month} de {year}",
		lowercaseMonth = true,
	},

	readingTime = {
		default = "1 min",
		suffix = " min",
	},

	errors = {
		invalid_type = "Fecha inválida: se esperaba una cadena con formato YYYY-MM-DD[ HH:MM], recibido %s",
		invalid_format = "Fecha inválida '%s': se esperaba el formato YYYY-MM-DD[ HH:MM]",
		month_range = "Fecha inválida '%s': el mes debe estar entre 01 y 12",
		day_range = "Fecha inválida '%s': el día no es válido para el mes %s de %s",
		hour_range = "Fecha inválida '%s': la hora debe estar entre 00:00 y 23:59",
		date_validation = "No se pudo validar la fecha de '%s': %s",
	},

	footer = {
		themeToggle = "Cambiar tema",
	},

	outer = {
		skipToContent = "Saltar al contenido",
		home = "Inicio",
		menuToggle = "Mostrar u ocultar menú",
		mainNav = "Navegación principal",
	},

	toc = {
		ariaLabel = "Tabla de contenidos",
	},

	blog = {
		articlesTitle = "Listado de artículos",
	},

	index = {
		tagHeading = "Artículos con la etiqueta",
	},

	notFound = {
		title = "Página no encontrada",
		heading = "Ups, página no encontrada",
		message = "Lo siento, la página que buscas no existe, se ha movido o quizá nunca existió.",
		backHome = "Volver al inicio",
	},
}
