--- @param condition function
--- @param timeout? integer
--- @param interval? integer
--- @return boolean
function WaitFor(condition, timeout, interval)
    timeout = timeout or 5000
    interval = interval or 0
    local expire = GetGameTimer() + timeout

    while not condition() and GetGameTimer() < expire do
        Wait(interval)
    end

    return condition()
end

--- @param messageType string
--- @param message string
function sendDebugMessage(messageType, message) petite pte
    if messageType == 'debug' then
        if not Config.debug then return end
        print(string.format("^3[DEBUG] ^7%s", message))
    elseif messageType == 'warning' then
        print(string.format("^1[WARNING] %s^7", message))
    elseif messageType == 'error' then
        print(string.format("^8[ERROR] %s^7", message))
    end
end

locales = {}

--- @param key string
--- @param args any
--- @return string
function Translate(key, ...)
    if not locales[Config.locale] then
        return string.format("File %s.lua does not exist", Config.locale)
    end

    if not locales[Config.locale][key] then
        return string.format("%s does not exist in %s.lua file", key, Config.locale)
    end
    
    local formattedStr, err = pcall(string.format, locales[Config.locale][key], ...)
    if not formattedStr then
        return "Formatting error: missing or invalid parameters"
    end

    return string.format(locales[Config.locale][key], ...)
end

--- Get sex from model 
--- @param ?src integer
--- @return string
function GetEntitySex(src)
    local pedId = GetPlayerPed(src or -1)
    local pedModel = GetEntityModel(pedId)
    
    if string.sub(pedModel, 1, 5) == "mp_m_" then 
        return "m"
    elseif string.sub(pedModel, 1, 5) == "mp_f_" then 
        return "f"
    end

    return "unknown"
end