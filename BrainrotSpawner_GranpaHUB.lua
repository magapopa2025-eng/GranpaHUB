-- GranpaHUB Gateway Loader
local SERVER_URL = "http://192.168.0.167:8082/api/get_script"
local TOKEN = "SECRET_999"

local userId = _G.UserId
if not userId then
    warn("[GranpaHUB] Ошибка: _G.UserId не указан перед запуском!")
    return
end

-- Получаем HWID устройства
local hwid = ""
local success, result = pcall(function()
    return game:GetService("RbxAnalyticsService"):GetClientId()
end)

if success and result then
    hwid = result
else
    hwid = tostring(game:GetService("Players").LocalPlayer.UserId)
end

-- Формируем запрос к серверу
local fullUrl = string.format(
    "%s?user_id=%s&hwid=%s&token=%s&r=%s",
    SERVER_URL,
    tostring(userId),
    tostring(hwid),
    TOKEN,
    tostring(math.random(10000, 99999))
)

-- Запрашиваем и запускаем скрипт
local reqSuccess, response = pcall(function()
    return game:HttpGet(fullUrl)
end)

if reqSuccess and response and #response > 0 then
    if response:sub(1, 6) == "ERROR:" then
        warn("[GranpaHUB] Сервер вернул ошибку: " .. response)
    else
        local execFunc, compileErr = loadstring(response)
        if execFunc then
            execFunc()
        else
            warn("[GranpaHUB] Ошибка загрузки кода: " .. tostring(compileErr))
        end
    end
else
    warn("[GranpaHUB] Не удалось связаться с сервером. Проверь, запущен ли bot.py!")
end
