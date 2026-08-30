-- Fixed UTC offsets. Region names such as Europe/Athens are intentionally not
-- accepted because their offset depends on daylight-saving rules.
local offsets = {
    UTC = 0,
    GMT = 0,
    WET = 0,
    WEST = 1,
    CET = 1,
    CEST = 2,
    EET = 2,
    EEST = 3,
    GR = 2,
    MSK = 3,
    IST = 5.5,
    JST = 9,
    AEST = 10,
    AEDT = 11,
    NZST = 12,
    NZDT = 13,
    HST = -10,
    HDT = -9,
    AKST = -9,
    AKDT = -8,
    PST = -8,
    PDT = -7,
    MST = -7,
    MDT = -6,
    CST = -6,
    CDT = -5,
    EST = -5,
    EDT = -4,
    AST = -4,
    ADT = -3,
}

local function formatTime(totalMinutes)
    totalMinutes = totalMinutes % (24 * 60)
    local hour = math.floor(totalMinutes / 60)
    local minute = totalMinutes % 60
    return string.format("%02d:%02d", hour, minute)
end

local function help(query, message)
    launcher.setResults(query, {
        {
            id = "help",
            title = message,
            subtitle = "Example: 09:30 PST to EET or 9:30 PM PST to EET",
            glyph = "clock",
        },
    })
end

local function parseConversion(text)
    local timeText, source, target = text:match("^(.-)%s+([A-Z]+)%s+TO%s+([A-Z]+)$")
    if timeText == nil then
        return nil
    end

    local clock, meridiem = timeText:match("^(.-)%s*([AP]M)$")
    if clock == nil then
        clock = timeText
    end

    local hourText, minuteText = clock:match("^(%d%d?):(%d%d)$")
    if hourText == nil then
        hourText = clock:match("^(%d%d?)$")
        minuteText = "0"
    end

    local hour = tonumber(hourText)
    local minute = tonumber(minuteText)
    if hour == nil or minute == nil or minute > 59
        or (meridiem ~= nil and (hour < 1 or hour > 12))
        or (meridiem == nil and hour > 23) then
        return nil
    end

    if meridiem ~= nil then
        hour = hour % 12
        if meridiem == "PM" then
            hour = hour + 12
        end
    end

    return hour * 60 + minute, source, target
end

function onQuery(query)
    local text = string.upper(query):gsub("^%s+", ""):gsub("%s+$", "")
    if text == "" then
        help(query, "Convert a time between time zones")
        return
    end

    local sourceMinutes, source, target = parseConversion(text)
    if sourceMinutes == nil then
        help(query, "Use HH:MM or H:MM AM/PM, then SOURCE to TARGET")
        return
    end

    local sourceOffset = offsets[source]
    local targetOffset = offsets[target]
    if sourceOffset == nil or targetOffset == nil then
        help(query, "Unknown time zone abbreviation")
        return
    end

    local converted = sourceMinutes + (targetOffset - sourceOffset) * 60
    local result = formatTime(converted)
    launcher.setResults(query, {
        {
            id = result,
            title = result .. " " .. target,
            subtitle = formatTime(sourceMinutes) .. " " .. source,
            glyph = "clock",
        },
    })
end

function onActivate(id)
    if id ~= "help" then
        noctalia.copyToClipboard(id)
    end
end
