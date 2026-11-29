-- Standard Wrath profession tools and reusable kits.
local protectedTools = {}
for _, id in ipairs({
    756, 778, 1819, 1893, 1959, 2901, 4471, 5175, 5176, 5177, 5178, 5956,
    6217, 6218, 6219, 6256, 6338, 6339, 6365, 6366, 6367, 7005, 9149, 9465,
    10498, 11128, 11130, 11144, 11145, 12221, 12225, 12709, 13503, 15454,
    15846, 16206, 16207, 19022, 19901, 19970, 20723, 20815, 20824, 22461,
    22462, 22463, 23875, 23876, 23877, 25843, 25844, 25845, 25978, 30855,
    31080, 35748, 35749, 35750, 35751, 36726, 37358, 39505, 40772, 40892,
    40893, 41125, 41615, 41741, 41745, 43651, 44050, 44322, 44323, 44324,
    44451, 44452, 45120, 45858, 45991, 45992,
}) do protectedTools[id] = true end

local function report(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cffff5555[QuickDeleter]|r " .. message)
end

local function coins(value)
    return value == 0 and "0 copper" or GetCoinTextureString(value)
end

local function findCandidate(mode)
    local grey, white, unknown
    for bag = 0, 4 do
        for slot = 1, GetContainerNumSlots(bag) do
            local link = GetContainerItemLink(bag, slot)
            local id = link and tonumber(link:match("item:(%d+)"))
            if id and not protectedTools[id] then
                local _, count, locked = GetContainerItemInfo(bag, slot)
                local name, _, quality, _, _, category, _, _, equipSlot, _, price = GetItemInfo(link)
                if not locked and count and count > 0 then
                    if not name or quality == nil or price == nil then
                        unknown = true
                    elseif category ~= (ITEM_CLASS_QUEST or "Quest") then
                        local target
                        if quality == 0 and mode ~= "white" then
                            if not grey or price * count < grey.value then target = "grey" end
                        elseif quality == 1 and mode ~= "grey" and price > 0 and equipSlot == "" then
                            if not white or price * count < white.value then target = "white" end
                        end
                        if target then
                            local candidate = {bag = bag, slot = slot, link = link, id = id, count = count, price = price, value = price * count}
                            if target == "grey" then grey = candidate else white = candidate end
                        end
                    end
                end
            end
        end
    end
    if unknown then return nil, "Some item details are unavailable. Open your bags and try again." end
    return grey or white, "No eligible " .. (mode == "fallback" and "grey or white" or mode) .. " items found."
end

local function discard(candidate)
    if not candidate or protectedTools[candidate.id] then return end
    if GetCursorInfo() then report("Clear your cursor first."); return end
    local _, count, locked = GetContainerItemInfo(candidate.bag, candidate.slot)
    if locked or count ~= candidate.count or GetContainerItemLink(candidate.bag, candidate.slot) ~= candidate.link then
        report("The stack changed. Run the command again.")
        return
    end
    PickupContainerItem(candidate.bag, candidate.slot)
    local kind, id, link = GetCursorInfo()
    if kind ~= "item" or id ~= candidate.id or (link and link ~= candidate.link) then
        if kind == "item" then ClearCursor() end
        report("Could not pick up the selected stack.")
        return
    end
    DeleteCursorItem()
    if GetCursorInfo() then report("The client did not complete the discard."); return end
    report("Discarded " .. count .. " x " .. candidate.link .. " (" .. coins(candidate.price) .. " each, " .. coins(candidate.value) .. " total).")
end

StaticPopupDialogs.QUICKDELETER_CONFIRM = {
    text = "Permanently discard %s?",
    button1 = DELETE or "Delete",
    button2 = CANCEL,
    timeout = 0,
    hideOnEscape = true,
    OnAccept = function(_, data) discard(data) end,
}

SLASH_QUICKDEL1 = "/quickdelete"
SlashCmdList.QUICKDEL = function(input)
    local mode, confirm
    for argument in (input or ""):lower():gmatch("%S+") do
        if argument == "confirm" then confirm = true
        elseif (argument == "grey" or argument == "white" or argument == "fallback") and not mode then mode = argument
        else
            report("Usage: /quickdelete [grey|white|fallback] [confirm]")
            return
        end
    end
    if StaticPopup_Visible("QUICKDELETER_CONFIRM") then return end
    local item, reason = findCandidate(mode or "grey")
    if not item then report(reason); return end
    if confirm then
        StaticPopup_Show("QUICKDELETER_CONFIRM", item.count .. " x " .. item.link, nil, item)
    else
        discard(item)
    end
end
