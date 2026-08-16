return {
	mod_name = {
		en = "Nightwatch Protocol",
		ru = "Протокол ночной стражи",
	},
	mod_description = {
		en = "Lights the shield lamps. The Arbitrator riot shield and the Ogryn slab shield both carry lamp housings that the game never switches on - this brings them up automatically in Lights Out and Ventilation Purge missions, or all the time if you prefer.",
		ru = "Nightwatch Protocol - Включает лампы на щитах. Щит арбитрес и щит огрина имеют корпуса для ламп, которые игра никогда не включает - этот мод включает их автоматически в миссиях с отключённым светом или вентиляционной продувкой, или постоянно, если вы так хотите.",
	},

	nwp_always_on = {
		en = "Always on",
		ru = "Всегда включены",
	},
	nwp_always_on_tooltip = {
		en = "Keep the lamps lit in every mission instead of only in darkness conditions.",
		ru = "Держать лампы включёнными в каждой миссии, а не только в условиях темноты.",
	},
	nwp_teammates = {
		en = "Light teammates' shields",
		ru = "Подсвечивать щиты союзников",
	},
	nwp_teammates_tooltip = {
		en = "Also light shields carried by other players. Entirely local - they do not need the mod.",
		ru = "Также включать лампы на щитах других игроков. Полностью локально - им не нужен мод.",
	},

	nwp_intensity = {
		en = "Brightness",
		ru = "Яркость",
	},
	nwp_intensity_tooltip = {
		en = "Light output in lumens. The vanilla weapon flashlight sits at 12.",
		ru = "Сила света в люменах. Фонарик на оружии в оригинальной игре имеет значение 12.",
	},
	nwp_intensity_mates = {
		en = "Brightness, teammates",
		ru = "Яркость для союзников",
	},
	nwp_intensity_mates_tooltip = {
		en = "Separate brightness for shields carried by other players, so a squadmate's lamp swinging past does not dazzle you. Set to 0 to leave their shields lit but effectively invisible. Only applies while 'Light teammates' shields' is on.",
		ru = "Отдельная яркость для щитов других игроков, чтобы лампа товарища, проходящего мимо, не ослепляла вас. Установите 0, чтобы их щиты оставались включёнными, но фактически невидимыми. Действует только при включённой опции «Подсвечивать щиты союзников».",
	},

	nwp_spot_end = {
		en = "Beam width",
		ru = "Ширина луча",
	},
	nwp_spot_end_tooltip = {
		en = "Outer cone angle in degrees. Lower is a tighter, further-reaching beam.",
		ru = "Угол внешнего конуса в градусах. Меньшее значение даёт более узкий и дальнобойный луч.",
	},

	nwp_colour_R = {
		en = "Lamp colour red",
		ru = "Красная часть цвета лампы",
	},
	nwp_colour_G = {
		en = "Lamp colour green",
		ru = "Зелёная часть цвета лампы",
	},
	nwp_colour_B = {
		en = "Lamp colour blue",
		ru = "Синяя часть цвета лампы",
	},

	nwp_general_group = {
		en = "General",
		ru = "Основные",
	},
	nwp_mates_group = {
		en = "Other players' shields",
		ru = "Щиты других игроков",
	},
	nwp_mate_distance = {
		en = "Range (metres)",
		ru = "Дальность (метры)",
	},
	nwp_mate_distance_tooltip = {
		en = "Stop lighting another player's shield once they are further away than this. A lamp across the map contributes nothing you can use and still costs to render, so keeping this modest is the cheapest setting here.",
		ru = "Перестаёт подсвечивать щит другого игрока, если он дальше этого расстояния. Лампа через всю карту не даёт полезного света, но требует ресурсов на рендеринг, поэтому скромное значение здесь - самая экономная настройка.",
	},

	nwp_falloff_end = {
		en = "Reach (metres)",
		ru = "Дальность луча (метры)",
	},
	nwp_falloff_end_tooltip = {
		en = "How far your own beam throws. Other players' shields are always given half this reach, since a distant beam is light pollution rather than illumination.",
		ru = "Насколько далеко бьёт ваш собственный луч. Щитам других игроков всегда даётся половина этой дальности, поскольку дальний луч - это световое загрязнение, а не освещение.",
	},
	nwp_volumetric = {
		en = "Beam haze",
		ru = "Дымка луча",
	},
	nwp_volumetric_tooltip = {
		en = "How strongly the beam lights up airborne haze. Needs Volumetric Fog Quality set to Medium or higher in the game's graphics options - on Low the game excludes lamps like these from fog entirely, and this slider will do nothing. It also only shows where a level actually has fog.",
		ru = "Насколько сильно луч подсвечивает воздушную дымку. Требует, чтобы в настройках графики игры качество объёмного тумана было не ниже Среднего - на Низком игра полностью исключает такие лампы из тумана, и этот ползунок не будет работать. Также эффект виден только там, где на уровне действительно есть туман.",
	},
	nwp_debug = {
		en = "Debug logging",
		ru = "Отладка (логирование)",
	},
	nwp_debug_tooltip = {
		en = "Logs what the mod resolves for each shield. Turn on before reporting a problem, then use the /nwp_probe chat command and include what it prints.",
		ru = "Записывает в лог, что мод определяет для каждого щита. Включите перед сообщением о проблеме, затем используйте команду чата /nwp_probe и приложите то, что она выведет.",
	},
}
