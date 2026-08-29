-- CREDIT: Wong Gendeng 
if IS_RUNNING_SCRIPT then return end
IS_RUNNING_SCRIPT = true

-- WRAPPER ENGINE
local function sleep(ms)
    if _G.sleep then _G.sleep(ms) elseif _G.Sleep then _G.Sleep(ms) end
end
local function sendPacket(type, text)
    if _G.sendPacket then _G.sendPacket(type, text) elseif _G.SendPacket then _G.SendPacket(text) end
end
local function sendPacketRaw(bool, pkt)
    if _G.sendPacketRaw then _G.sendPacketRaw(bool, pkt) elseif _G.SendPacketRaw then _G.SendPacketRaw(bool, pkt) end
end
local function sendVariant(var)
    if _G.sendVariant then _G.sendVariant(var) elseif _G.SendVariant then _G.SendVariant(var) end
end
local function addHook(func, name)
    if _G.addHook then _G.addHook(func, name) elseif _G.AddHook then _G.AddHook(func, name) end
end
local function runThread(func)
    if _G.runThread then _G.runThread(func) elseif _G.RunThread then _G.RunThread(func) end
end
local function fetchPlayers()
    if type(getPlayers) == "function" then return getPlayers() elseif type(GetPlayers) == "function" then return GetPlayers() end
    return {}
end
local function fetchTile(x, y)
    if type(getTile) == "function" then return getTile(x, y) elseif type(GetTile) == "function" then return GetTile(x, y) end
    return nil
end
local function fetchTiles()
    if type(getTiles) == "function" then return getTiles() elseif type(GetTiles) == "function" then return GetTiles() end
    return {}
end
local function fetchLocal()
    if type(getLocal) == "function" then return getLocal() elseif type(GetLocal) == "function" then return GetLocal() end
    return nil
end
local function trim(text)
    if type(text) ~= "string" then return text end
    return text:match("^%s*(.-)%s*$") or text
end
local function findPathTo(x, y)
    if type(findPath) == "function" then findPath(x, y)
    elseif type(FindPath) == "function" then FindPath(x, y) end
end

-- KONFIGURASI SETTING GROWCH & FARMING (ID 3200)
local farm_block_id = 3200     -- ID Blok target break
local axeID = 3206             -- ID Lumber Axe
local axeExtraInvID = 3206
local ExtraInvID = 17282
local takeAmount = 200
local useDelay = 1
local delayBreak = 50          -- Delay break sesuai konfigurasi Lumber.lua
local equipped = false

local kuponID = 17438
local kuponDelay = 10

local is_running = false
local auto_restock = false
local AutoCoupon = false
local bgl_buy_limit = 1
local is_restocking = false

-- KONFIGURASI VEND & W2W
local target_world = ""
local return_world = "GROWCH"
local target_item_id = 3206
local vend_block_id = 9268

-- KONFIGURASI TAMBAHAN - AUTO BUY PACK & SMART PLANT ATM
local delay_loop = 25          
local delayPT = 50              
local atm_id = 1008             
local trash_items = {1002, 986, 1006, 998, 1004, 994, 996, 988, 992, 990} 

local ex = 99
local ey = 50
local total_siklus = 0          
local max_siklus = 25           

local is_atm_active = false    
local is_planting = false
local menu_terbuka_otomatis = false

-- KUMPULAN FUNGSI BANTUAN BERSIH
function getItemCount(target_id)
    local inv = {}
    if type(getInventory) == "function" then inv = getInventory()
    elseif type(GetInventory) == "function" then inv = GetInventory() end
    
    local total = 0
    for _, item in pairs(inv) do
        if (item.id or item.itemID) == target_id then 
            total = total + (item.count or item.amount or 0)
        end
    end
    return total
end

function getGemsCount()
    local me = fetchLocal()
    if not me then return 0 end
    return me.gems or 0
end

function takeFromIE(id, amount)
    sendPacket(2, "action|dialog_return\ndialog_name|extra_inventory_player\nitem_id|"..id.."|\npos|0|\namount_remove|"..amount)
end

function useAxe()
    local me = fetchLocal()
    if not me then return end
    sendPacketRaw(false,{type = 10, value = axeID, x = me.posX, y = me.posY})
end

local function isWithinActionRange(tx, ty, range)
    local me = fetchLocal()
    if not me or not me.posX or not me.posY then return false end

    local px = math.floor(me.posX / 32)
    local py = math.floor(me.posY / 32)

    return math.abs(tx - px) <= range
       and math.abs(ty - py) <= range
end

function hitTileBlock(tx, ty)
    local me = fetchLocal()
    if not me then return false end

    if not isWithinActionRange(tx, ty, 5) then
        return false
    end

    sendPacketRaw(false, {
        type = 3,
        value = 18,
        x = me.posX,
        y = me.posY,
        px = tx,
        py = ty
    })

    return true
end

function useKupon()
    local me = fetchLocal()
    if not me then return end
    sendPacketRaw(false, {type = 3, value = kuponID, x = me.posX, y = me.posY, px = math.floor(me.posX / 32), py = math.floor(me.posY / 32)})
end

function trashJunk()
    for _, id in ipairs(trash_items) do
        local jumlah = getItemCount(id)
        if jumlah > 0 then
            sendPacket(2, "action|trash\nitemID|" .. id .. "\n")
            sleep(delay_loop)
            sendPacket(2, string.format("action|dialog_return\ndialog_name|trash_dialog\nitemID|%d|\ncount|%d\n", id, jumlah))
            sleep(delay_loop)
        end
    end
end

function depositToIE(item_id, amount)
    if amount <= 0 then return end
    sendPacket(2, "action|dialog_return\ndialog_name|extra_inventory_player\nitem_id|"..item_id.."|\namount_add|"..amount)
    sleep(300)
end

local function findWhiteDoor()
    for x = 0, 99 do
        for y = 0, 59 do
            local t = fetchTile(x, y)
            if t and t.fg == 6 then return x, y end
        end
    end
    return 50, 23 
end

function path(x,y,s) sendPacketRaw(false,{state=s,px=x,py=y,x=x*32,y=y*32}) end
function h2(x, y, i)
    if not isWithinActionRange(x, y, 5) then
        return false
    end

    sendPacketRaw(false, {
        type = 3,
        value = i,
        px = x,
        py = y,
        x = x * 32,
        y = y * 32
    })

    return true
end

-- FUNGSI FARMING / BREAKING ID 3200 (DARI LUMBER.LUA)
local function executeFarm3200()
    local tiles = fetchTiles()
    for _, tile in pairs(tiles) do
        if not is_running or not IS_RUNNING_SCRIPT then break end
        
        -- Deteksi blok farm 3200
        if tile and (tile.fg == farm_block_id or tile.fg == 3200) then
            findPathTo(tile.x, tile.y - 1)

            -- Tunggu sebentar lalu verifikasi posisi aktual sebelum melakukan aksi.
            sleep(150)

            -- Loop memukul blok 3200 sampai hancur
            while IS_RUNNING_SCRIPT and is_running do
                local current_tile = fetchTile(tile.x, tile.y)
                if not current_tile or (current_tile.fg ~= farm_block_id and current_tile.fg ~= 3200) then
                    break
                end

                if getItemCount(axeID) <= 0 and auto_restock then
                    is_restocking = true
                    takeFromIE(axeExtraInvID, takeAmount)
                    sleep(200)
                    if getItemCount(axeID) > 0 then
                        useAxe()
                    else
                        -- Jika stok habis total
                        sendVariant({v1="OnConsoleMessage", v2="`4[ALERT] Axe di Inventory & Extra Inv Habis!`"})
                        is_restocking = false
                        break
                    end
                    is_restocking = false
                end

                -- Jangan kirim packet aksi jika target masih di luar jangkauan.
                if not isWithinActionRange(tile.x, tile.y, 5) then
                    findPathTo(tile.x, tile.y - 1)
                    sleep(150)

                    if not isWithinActionRange(tile.x, tile.y, 5) then
                        break
                    end
                end

                if not hitTileBlock(tile.x, tile.y) then
                    break
                end

                sleep(delayBreak)
            end
        end
    end
end

-- FUNGSI PLANT ATM
function plantATM()
    local startX = 0
    local endX = ex
    local stepX = 1
    
    local ada_atm_lain = false
    for y = 0, ey do
        local t0 = fetchTile(0, y)
        local t1 = fetchTile(1, y)
        if (t0 and t0.fg == atm_id) or (t1 and t1.fg == atm_id) then
            ada_atm_lain = true
            break
        end
    end

    local plist = fetchPlayers()
    if (plist and #plist > 1) or ada_atm_lain then
        startX = ex
        endX = 0
        stepX = -1
        sendVariant({v1="OnConsoleMessage", v2="`4[SMART] Terdeteksi bot lain / ATM di kiri! Arah dibalik: Kanan ke Kiri.`"})
    else
        sendVariant({v1="OnConsoleMessage", v2="`2[SMART] Aman! Jalur normal: Kiri ke Kanan.`"})
    end

    sendVariant({v1="OnConsoleMessage", v2="`2[PLANT] Menanam dimulai dari bawah ke atas!"})
    
    for x = startX, endX, stepX do
        if not is_planting or not IS_RUNNING_SCRIPT then break end
        local planted; repeat
            if not is_planting or not IS_RUNNING_SCRIPT then break end; planted = true
            
            for y = ey, 0, -1 do
                if not is_planting or not IS_RUNNING_SCRIPT then break end
                
                if getItemCount(atm_id) <= 0 then 
                    is_planting = false
                    menu_terbuka_otomatis = false 
                    total_siklus = total_siklus + 1 
                    sendVariant({v1="OnConsoleMessage", v2="`2[SYSTEM] Siklus ke-"..total_siklus.." selesai. ATM bersih!`"})
                    return 
                end
                
                local t = fetchTile(x, y)
                local a = fetchTile(x, y + 1)
                
                if t and a and t.fg == 0 and a.fg ~= 0 and a.fg % 2 == 0 then
                    path(x, y, 32)
                    sleep(100)

                    if h2(x, y, atm_id) then
                        sleep(delayPT)
                        planted = false
                    end
                end
            end
        until planted
        sleep(2) 
    end
    is_planting = false
    menu_terbuka_otomatis = false
end

-- MOVEMENT & SCANNING VEND
local function isWalkable(x, y)
    if x < 0 or x > 99 or y < 0 or y > 59 then return false end
    local tile = fetchTile(x, y)
    if not tile then return false end
    local passable_ids = { [0] = true, [6] = true, [28] = true, [598] = true, [1484] = true }
    return passable_ids[tile.fg] == true
end

local function flickerTo(tx, ty)
    if type(findPath) == "function" then findPath(tx, ty) sleep(500) return
    elseif type(FindPath) == "function" then FindPath(tx, ty) sleep(500) return
    elseif type(move) == "function" then move(tx, ty) sleep(500) return
    end

    local me = fetchLocal()
    local cx, cy
    if me and me.posX and me.posX > 0 then
        cx = math.floor(me.posX / 32)
        cy = math.floor(me.posY / 32)
    else
        cx, cy = findWhiteDoor()
    end

    local max_step = 5 
    while cx ~= tx or cy ~= ty do
        local dx = tx - cx
        local dy = ty - cy
        if math.abs(dx) > max_step then cx = cx + (dx > 0 and max_step or -max_step) else cx = tx end
        if math.abs(dy) > max_step then cy = cy + (dy > 0 and max_step or -max_step) else cy = ty end

        sendPacketRaw(false, { type = 0, state = 48, x = cx * 32, y = cy * 32, speedX = 0, speedY = 0 })
        sleep(40) 
    end
    sleep(100) 
end

local function getAllVendsSorted()
    local me = fetchLocal()
    local px, py
    if me and me.posX and me.posX > 0 then
        px = math.floor(me.posX / 32)
        py = math.floor(me.posY / 32)
    else
        px, py = findWhiteDoor()
    end
    
    local vends = {}
    for x = 0, 99 do
        for y = 0, 59 do
            local t = fetchTile(x, y)
            if t and t.fg == vend_block_id then
                local dist = math.abs(px - x) + math.abs(py - y)
                table.insert(vends, {x = x, y = y, dist = dist})
            end
        end
    end
    table.sort(vends, function(a, b) return a.dist < b.dist end)
    return vends
end

local function waitForWorldLoad()
    local timeout = 0
    while timeout < 100 do
        local vends = getAllVendsSorted()
        if #vends > 0 then return vends end
        sleep(100)
        timeout = timeout + 1
    end
    return {}
end

-- SPAM BUY & ADD TO IE FUNCTION
local function executeSpamBuyAndStore(vx, vy, standX, standY)
    local is_buying = true
    local fail_count = 0
    local last_bp = getItemCount(target_item_id)
    
    sendPacketRaw(false, { type = 3, value = 32, x = standX * 32, y = standY * 32, px = vx, py = vy })
    sleep(150)

    while is_buying do
        if not IS_RUNNING_SCRIPT then 
            return "STOPPED" 
        end
        
        sendPacket(2, "action|dialog_return\ndialog_name|vending\ntilex|"..vx.."|\ntiley|"..vy.."|\nbuttonClicked|buy\nverify|-1\nbuycount|200")
        
        local current_bp = getItemCount(target_item_id)
        if current_bp > 0 then
            sendPacket(2, "action|dialog_return\ndialog_name|extra_inventory_player\nitem_id|"..target_item_id.."|\namount_add|"..current_bp)
        end
        
        sleep(20)

        local after_bp = getItemCount(target_item_id)
        if after_bp == last_bp then
            fail_count = fail_count + 1
        else
            fail_count = 0 
        end
        last_bp = after_bp

        if fail_count > 50 then
            is_buying = false 
            if after_bp > 0 then return "IE_FULL" else return "VEND_EMPTY" end
        end
    end
end

-- PROSES UTAMA BELI AXE
function startW2WProcess()
    runThread(function()
        sendVariant({v1="OnConsoleMessage", v2="`2[START] Warp Menuju World Target: " .. target_world})
        
        sendPacket(3, "action|join_request\nname|" .. target_world .. "\ninvitedWorld|0")
        sleep(2000)

        local vendList = waitForWorldLoad()
        if #vendList == 0 then
            sendVariant({v1="OnConsoleMessage", v2="`4[ERROR] Tidak ada Vending / World gagal ter-load!`"})
            sendPacket(3, "action|join_request\nname|" .. return_world .. "\ninvitedWorld|0")
            IS_RUNNING_SCRIPT = false
            return
        end

        local currentBP = getItemCount(target_item_id)
        if currentBP > 0 then
            depositToIE(target_item_id, currentBP)
            sleep(400)
            if getItemCount(target_item_id) > 0 then
                sendVariant({v1="OnConsoleMessage", v2="`4[W2W] Extra inventory penuh sejak awal, proses dibatalkan.`"})
                sendPacket(3, "action|join_request\nname|" .. return_world .. "\ninvitedWorld|0")
                IS_RUNNING_SCRIPT = false
                return
            end
        end

        sendVariant({v1="OnConsoleMessage", v2="`2[W2W] Memulai mode Hunter pada " .. #vendList .. " Mesin Vending...`"})
        
        local ie_full = false

        for index, vend in ipairs(vendList) do
            if ie_full or not IS_RUNNING_SCRIPT then break end
            
            local vendX, vendY = vend.x, vend.y
            local standX, standY = vendX, vendY
            if isWalkable(vendX - 1, vendY) then standX = vendX - 1
            elseif isWalkable(vendX + 1, vendY) then standX = vendX + 1
            elseif isWalkable(vendX, vendY - 1) then standY = vendY - 1
            elseif isWalkable(vendX, vendY + 1) then standY = vendY + 1
            end

            flickerTo(standX, standY)
            
            local total_sebelum = getItemCount(target_item_id)
            sendPacketRaw(false, { type = 3, value = 32, x = standX * 32, y = standY * 32, px = vendX, py = vendY })
            sleep(200)
            sendPacket(2, "action|dialog_return\ndialog_name|vending\ntilex|"..vendX.."|\ntiley|"..vendY.."|\nbuttonClicked|buy\nverify|-1\nbuycount|200")
            sleep(300) 
            
            local total_sesudah = getItemCount(target_item_id)
            
            if total_sesudah > total_sebelum then
                sendVariant({v1="OnConsoleMessage", v2="`2[W2W] Vending ("..vendX..","..vendY..") Berisi! Eksekusi Spam 20ms...`"})
                
                local hasil_spam = executeSpamBuyAndStore(vendX, vendY, standX, standY)
                
                if hasil_spam == "IE_FULL" then
                    sendVariant({v1="OnConsoleMessage", v2="`2[W2W] ALERT: Extra Inventory Penuh Total! Auto Pulang...`"})
                    ie_full = true
                    break
                elseif hasil_spam == "VEND_EMPTY" then
                    sendVariant({v1="OnConsoleMessage", v2="`4[W2W] Vending Habis Disedot. Lanjut hunting...`"})
                elseif hasil_spam == "STOPPED" then
                    break
                end
            end
        end

        if IS_RUNNING_SCRIPT then
            sendVariant({v1="OnConsoleMessage", v2="`2[W2W] Misi Selesai! Mengembalikan bot menuju world: " .. return_world})
            sendPacket(3, "action|join_request\nname|" .. return_world .. "\ninvitedWorld|0")
            IS_RUNNING_SCRIPT = false
        end
    end)
end

-- LAYOUT INTERFACE NAVIGASI MENU UTAMA
function showMainMenu()
    local dialog = "add_label_with_icon|big|`2Menu `9SC `2Newbie `0- `4OJOK `9(`5kurang Nyrepo rek!`9)|left|6336|\n" ..
                   "add_spacer|small|\n" ..
                   "add_button|btn_menu_growch|`9Growch|\n" ..
                   "add_button|btn_menu_bgl|`cBuy BGL|\n" ..
                   "add_button|btn_menu_pack_atm|`9Pack ATM|\n" .. 
                   "add_button|btn_menu_w2w|`9W2W Buyer|\n" ..
                   "add_textbox|`bBuka Menu: /i  |  Stop: /s|\n" ..
                   "end_dialog|main_menu|Tutup|"
    sendVariant({v1 = "OnDialogRequest", v2 = dialog})
end

function showGrowchMenu()
    local farm_stat = is_running and "`2ON" or "`4OFF"
    local restock_stat = auto_restock and "`2ON" or "`4OFF"
    local coupon_stat = AutoCoupon and "`2ON" or "`4OFF"

    local lines = {
        "add_label_with_icon|big|`4Sabar! `5Baca 1 per 1 itu jangan buru deh..|left|3206|\n",
        "add_textbox|`wStatus Script: " .. farm_stat .. "|\n",
        "add_spacer|small|\n",
        "add_button|btn_toggle_farm|Gas?||\n",
        "add_button|btn_toggle_restock|`9Ambil axe : " .. restock_stat .. "||\n",
        "add_button|btn_toggle_coupon|`9Kupon : " .. coupon_stat .. "||\n",
        "add_spacer|small|\n",
        "add_button|btn_back_to_main|`0^-^||\n",
        "end_dialog|growch_menu|Tutup|X|"
    }
    sendVariant({v1 = "OnDialogRequest", v2 = table.concat(lines)})
end

function showBGLMenu()
    local current_gems = getGemsCount()
    local lines = {
        "add_label_with_icon|big|`9Kurang turu menyebabkan Gila dan jadi stress|left|7188|\n",
        "add_textbox|`wGems: `e" .. string.format("%.0f", current_gems) .. "|\n",
        "add_spacer|small|\n",
        "add_text_input|bgl_limit|Mau berapa? (1-20):|" .. bgl_buy_limit .. "|2|\n",
        "add_spacer|small|\n",
        "add_button|btn_buy_bgl_now|Gas Buy!|\n", 
        "add_spacer|small|\n",
        "add_button|btn_back_to_main|`0^-^||\n",
        "end_dialog|bgl_menu|Tutup|"
    }
    sendVariant({v1 = "OnDialogRequest", v2 = table.concat(lines)})
end

function showPackATMMenu()
    local status_atm = is_atm_active and "`2AKTIF" or "`4NONAKTIF"
    local lines = {
        "add_label_with_icon|big|`9Set `5dulu ya!|left|1008|\n",
        "add_textbox|`0Status ATM: " .. status_atm .. "|\n",
        "add_textbox|`0Batas Tinggi (ey): `2" .. ey .. "|\n",
        "add_textbox|`0Siklus: `^" .. total_siklus .. " / " .. max_siklus .. "|\n",
        "add_spacer|small|\n",
        "add_button|btn_set_coord_atm| Set posisi||\n",
        "add_button|btn_start_plant_atm| Gas!||\n",
        "add_spacer|small|\n",
        "add_button|btn_back_to_main|`0^-^||\n",
        "end_dialog|pack_atm_menu|Tutup|"
    }
    sendVariant({v1 = "OnDialogRequest", v2 = table.concat(lines)})
end

function showW2WMenu()
    local dialog = "add_label_with_icon|big|`9W2W DUH MAU KEMANA!|left|6336|\n" ..
                   "add_spacer|small|\n" ..
                   "add_text_input|w2w_world|Buy kemana?:|" .. (target_world or "") .. "|14|\n" ..
                   "add_spacer|medium|\n" ..
                   "add_button|btn_start_w2w|`9Gas!|\n" ..
                   "add_button|btn_back_to_main|`0^-^||\n" ..
                   "end_dialog|w2w_menu|`bKlir|"
    sendVariant({v1 = "OnDialogRequest", v2 = dialog})
end

-- PUSAT HOOK INTERSEPTOR & (SHUTDOWN)
local function variantInterceptor(var)
    if not IS_RUNNING_SCRIPT then return false end

    if var.v1 == "OnDialogRequest" and type(var.v2) == "string" then
        if var.v2:find("vending") or var.v2:find("Vending") then return true end
        if var.v2:find("Extra Inventory") or var.v2:find("extra_inventory_player") then return true end
        if var.v2:find("Store") or var.v2:find("store") then return true end
    end
    if var.v1 == "OnStoreRequest" then return true end
    return false
end

local function packetInterceptor(evt, packet)
    local pktType = evt
    local pktData = packet

    if type(evt) == "table" then
        pktType = evt.type or evt.v1 or evt[1]
        pktData = evt.packet or evt.v2 or evt[2]
    end

    -- DETEK /s 
    if pktType == 2 and type(pktData) == "string" and pktData:find("action|input") then
        if pktData:find("text|/s") then
            IS_RUNNING_SCRIPT = false
            is_running = false
            is_atm_active = false
            is_planting = false
            
            sendVariant({v1="OnConsoleMessage", v2="`4[SHUTDOWN] Mematikan sistem & Menghapus Hook dari memori...`"})
            
            pcall(function()
                if _G.removeHook then
                    _G.removeHook("OnVariant")
                    _G.removeHook("onSendPacket")
                elseif _G.RemoveHook then
                    _G.RemoveHook("OnVariant")
                    _G.RemoveHook("onSendPacket")
                end
            end)
            
            sendVariant({v1="OnConsoleMessage", v2="`2[CLEAN] Sukses Shutdown! Wajib tekan tombol RUN manual di executor untuk pakai lagi.`"})
            return true
        end
    end

    if not IS_RUNNING_SCRIPT then return false end

    -- COMMAND UI MENU /i
    if pktType == 2 and type(pktData) == "string" and pktData:find("action|input") then
        if pktData:find("text|/i") then
            showMainMenu()
            return true
        end
    end
    
    -- RESPON TOMBOL-TOMBOL UI
    if pktType == 2 and type(pktData) == "string" and pktData:find("action|dialog_return") then
        if pktData:find("dialog_name|main_menu") then
            if pktData:find("buttonClicked|btn_menu_growch") then showGrowchMenu() return true
            elseif pktData:find("buttonClicked|btn_menu_bgl") then showBGLMenu() return true
            elseif pktData:find("buttonClicked|btn_menu_pack_atm") then showPackATMMenu() return true
            elseif pktData:find("buttonClicked|btn_menu_w2w") then showW2WMenu() return true
            end
        end

        if pktData:find("dialog_name|w2w_menu") then
            local world = pktData:match("w2w_world|([^|\n]+)")
            if world then target_world = trim(world):upper() end

            if pktData:find("buttonClicked|btn_start_w2w") then
                if not target_world or target_world == "" then
                    sendVariant({v1="OnConsoleMessage", v2="`4[w2w] Kolom pencarian world target kosong!"})
                    showW2WMenu()
                    return true
                end
                startW2WProcess()
                return true
            elseif pktData:find("buttonClicked|btn_back_to_main") then
                showMainMenu()
                return true
            end
        end

        if pktData:find("dialog_name|growch_menu") then
            if pktData:find("buttonClicked|btn_toggle_farm") then is_running = not is_running showGrowchMenu() return true
            elseif pktData:find("buttonClicked|btn_toggle_restock") then auto_restock = not auto_restock showGrowchMenu() return true
            elseif pktData:find("buttonClicked|btn_toggle_coupon") then AutoCoupon = not AutoCoupon showGrowchMenu() return true
            elseif pktData:find("buttonClicked|btn_back_to_main") then showMainMenu() return true
            end
        end
        
        if pktData:find("dialog_name|pack_atm_menu") then
            if pktData:find("buttonClicked|btn_set_coord_atm") then
                local me = fetchLocal()
                if me then
                    ey = math.floor(me.posY / 32)
                    sendVariant({v1="OnConsoleMessage", v2="`2[SET] Batas tinggi disesuaikan ke: `^" .. ey})
                end
                showPackATMMenu() 
                return true
            elseif pktData:find("buttonClicked|btn_start_plant_atm") then
                if not is_atm_active then
                    is_atm_active = true
                    is_planting = true
                    sendVariant({v1="OnConsoleMessage", v2="`2[SYSTEM] Fitur ATM DIAKTIFKAN!`"})
                else
                    if not is_planting then
                        is_planting = true
                        sendVariant({v1="OnConsoleMessage", v2="`2[SYSTEM] Memulai Siklus Tanam!`"})
                    else
                        is_atm_active = false
                        is_planting = false
                        sendVariant({v1="OnConsoleMessage", v2="`4[SYSTEM] Fitur ATM DIMATIKAN!`"})
                    end
                end
                showPackATMMenu()
                return true
            elseif pktData:find("buttonClicked|btn_back_to_main") then
                showMainMenu()
                return true
            end
        end

        if pktData:find("dialog_name|bgl_menu") then
            local limit_val = pktData:match("bgl_limit|(%d+)")
            if limit_val then bgl_buy_limit = math.max(1, math.min(20, tonumber(limit_val))) end

            if pktData:find("buttonClicked|btn_buy_bgl_now") then
                local was_restocking_active = auto_restock
                auto_restock = false 
                local target_buy_amount = bgl_buy_limit
                
                runThread(function()
                    sendVariant({v1="OnConsoleMessage", v2="`2[SYSTEM] Memulai beli BGL sebanyak: " .. target_buy_amount})
                    
                    for i = 1, target_buy_amount do
                        if not IS_RUNNING_SCRIPT then break end
                        sendPacket(2, "action|buy\nitem|7188\n") 
                        sleep(delay_loop)
                    end
                    
                    sendVariant({v1="OnConsoleMessage", v2="`4[FINISH] Sukses beli " .. target_buy_amount .. " BGL. Siklus otomatis selesai & dinonaktifkan."})
                    auto_restock = was_restocking_active 
                    showBGLMenu() 
                end)
                return true
            elseif pktData:find("buttonClicked|btn_back_to_main") then
                showMainMenu()
                return true
            end
        end
    end
    return false
end

addHook(variantInterceptor, "OnVariant")
addHook(packetInterceptor, "onSendPacket")

-- RUNNING THREAD PIPELINE 1 (GROWCH & FARMING ID 3200)
runThread(function()
    while IS_RUNNING_SCRIPT do
        if is_running then
            local count = getItemCount(axeID)

            -- Restock lokal dari Extra Inventory
            if count <= 0 and auto_restock then
                is_restocking = true
                takeFromIE(axeExtraInvID, takeAmount)
                
                local timeout = 0
                while getItemCount(axeID) <= 0 and timeout < 10 and IS_RUNNING_SCRIPT do
                    sleep(5)
                    timeout = timeout + 1
                end
                
                equipped = false
                is_restocking = false
            end

            if count > 0 and not equipped then
                useAxe()
                sleep(5)
                useAxe()
                equipped = true
            end

            -- Eksekusi pencarian & pemukulan tile ID 3200
            if not is_restocking then 
                executeFarm3200() 
            end
        end
        sleep(useDelay > 0 and useDelay or 10)
    end
end)

-- RUNNING THREAD PIPELINE 2 (KUPON)
runThread(function()
    while IS_RUNNING_SCRIPT do
        if is_running and AutoCoupon and not is_restocking then
            if getItemCount(kuponID) > 0 then
                useKupon()
                sleep(kuponDelay)
            else
                sleep(10)
            end
        else
            sleep(25)
        end
    end
end)

-- RUNNING THREAD PIPELINE 3 (ATM)
runThread(function()
    while IS_RUNNING_SCRIPT do
        if is_atm_active then
            local total_atm = getItemCount(atm_id)

            if is_planting then
                plantATM()
            else
                if total_siklus >= max_siklus then
                    is_atm_active = false
                    is_planting = false
                    sendVariant({v1="OnConsoleMessage", v2="`4[FINISH] 25 Siklus Terpenuhi! Skrip ATM dimatikan.`"})
                    sleep(2000)
                else
                    if total_atm >= 200 then
                        if total_siklus < 2 then
                            if not menu_terbuka_otomatis then
                                menu_terbuka_otomatis = true
                                sendVariant({v1="OnConsoleMessage", v2="`4[ALERT] Siklus " .. (total_siklus + 1) .. ": Konfirmasi UI.`"})
                                showPackATMMenu()
                            end
                            sleep(1000)
                        else
                            sendVariant({v1="OnConsoleMessage", v2="`2[SYSTEM] Siklus ke-" .. (total_siklus + 1) .. ": Gas Tanam otomatis!`"})
                            is_planting = true
                        end
                    else
                        for i = 1, 20 do
                            if getItemCount(atm_id) >= 200 or not IS_RUNNING_SCRIPT then break end
                            sendPacket(2, "action|buy\nitem|city_pack\n")
                            sleep(delay_loop)
                        end
                        sleep(200) 
                        if IS_RUNNING_SCRIPT then trashJunk() end
                        sleep(200)
                    end
                end
            end
        end
        sleep(50)
    end
end)

-- INITIALIZATION INITIAL LOADER
runThread(function()
    sleep(350)
    sendVariant({v1="OnConsoleMessage", v2="`2[SUCCESS] Skrip Gabungan Berhasil Di-load. /i menu, /s stop total.`"})
    sendVariant({v1="OnConsoleMessage", v2="`e[CREDIT] Script by: Yunia kurang turu`"})
    showMainMenu()
end)