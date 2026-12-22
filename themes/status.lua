-- status.lua
return {
    
    focus = "Pomodoro [██░░]",
    focus_icon = "🍅",
    
    msg = "LOG: Compilación estática finalizada con éxito.",
    
    -- Lun (1) / Mar (1+2) / Mié (1+2+3) / Jue (1) / Vie (1+2) / Sáb (1) / Dom (1+2+3)
    -- Histórico de Pomodoros (Formato: "YYYY-MM-DD" = cantidad)
    pomodoros = {
        ["2026-07-05"] = 4,
        ["2026-07-06"] = 4,
        ["2026-07-13"] = 2,
        ["2026-07-14"] = 4
    }
}