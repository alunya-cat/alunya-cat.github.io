-- Textos fijos del tema catala en inglés.

return {
	code = "en",
	htmlLang = "en",

	date = {
		months = {
			"January",
			"February",
			"March",
			"April",
			"May",
			"June",
			"July",
			"August",
			"September",
			"October",
			"November",
			"December",
		},
		longFormat = "{month} {day}, {year}",
		lowercaseMonth = false,
	},

	readingTime = {
		default = "1 min",
		suffix = " min",
	},

	errors = {
		invalid_type = "Invalid date: expected a string with format YYYY-MM-DD[ HH:MM], received %s",
		invalid_format = "Invalid date '%s': expected format YYYY-MM-DD[ HH:MM]",
		month_range = "Invalid date '%s': month must be between 01 and 12",
		day_range = "Invalid date '%s': day is not valid for month %s of %s",
		hour_range = "Invalid date '%s': time must be between 00:00 and 23:59",
		date_validation = "Could not validate the date in '%s': %s",
	},

	footer = {
		themeToggle = "Change theme",
	},

	outer = {
		skipToContent = "Skip to content",
		home = "Home",
		menuToggle = "Show or hide menu",
		mainNav = "Main navigation",
	},

	toc = {
		ariaLabel = "Table of contents",
	},

	blog = {
		articlesTitle = "List of articles",
	},

	index = {
		tagHeading = "Articles tagged",
	},

	notFound = {
		title = "Page not found",
		heading = "Oops, page not found",
		message = "Sorry, the page you are looking for does not exist, has moved, or perhaps never existed.",
		backHome = "Back to home",
	},
}
