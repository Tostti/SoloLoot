-- SoloLoot, by Tostti
-- La configuración se edita en el juego con /sololoot y se guarda en SoloLootDB.
-- Estos valores solo se usan la primera vez.
local DEFAULTS = {
  enabled = true,
  gold = true,
  close = true,       -- cerrar la ventana de botín al terminar
  minQuality = false, -- false = no lootear por calidad; 0-5 = calidad mínima
}

local db

---------------------------------------------------------------- Reglas

local function wanted(name, quality)
  if db.minQuality and quality and quality >= db.minQuality then return true end
  if not name then return false end
  name = name:lower()
  for _, item in ipairs(db.items) do
    local text = item.text:lower()
    if name == text or (item.contains and name:find(text, 1, true)) then
      return true
    end
  end
  return false
end

-- Agregar un texto que ya existe solo actualiza su tipo (exacto / contiene)
local function addItem(text, contains)
  text = (text or ""):match("^%s*(.-)%s*$")
  if text == "" then return end
  contains = contains and true or nil
  for _, item in ipairs(db.items) do
    if item.text:lower() == text:lower() then
      item.contains = contains
      return
    end
  end
  table.insert(db.items, { text = text, contains = contains })
  table.sort(db.items, function(a, b) return a.text:lower() < b.text:lower() end)
end

---------------------------------------------------------------- Ventana

local ROWS, ROW_HEIGHT = 10, 20
local window, edit

local function nameFromLink(link)
  return link and link:match("|h%[(.-)%]|h")
end

local function createCheck(parent, label, x, y, key)
  local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
  check:SetWidth(24)
  check:SetHeight(24)
  check:SetPoint("TOPLEFT", x, y)
  local text = check:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  text:SetPoint("LEFT", check, "RIGHT", 2, 0)
  text:SetText(label)
  if key then
    check:SetChecked(db[key])
    check:SetScript("OnClick", function(self)
      db[key] = self:GetChecked() and true or false
    end)
  end
  return check
end

local function qualityText(quality)
  if not quality then return "No lootear por calidad" end
  return ITEM_QUALITY_COLORS[quality].hex .. _G["ITEM_QUALITY" .. quality .. "_DESC"] .. "|r o mejor"
end

local function createWindow()
  window = CreateFrame("Frame", "SoloLootConfig", UIParent)
  window:SetWidth(340)
  window:SetHeight(480)
  window:SetPoint("CENTER")
  window:SetFrameStrata("HIGH")
  window:SetToplevel(true)
  window:SetClampedToScreen(true)
  window:SetBackdrop({
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32,
    insets = { left = 11, right = 12, top = 12, bottom = 11 },
  })
  window:EnableMouse(true)
  window:SetMovable(true)
  window:RegisterForDrag("LeftButton")
  window:SetScript("OnDragStart", window.StartMoving)
  window:SetScript("OnDragStop", window.StopMovingOrSizing)
  window:Hide()
  table.insert(UISpecialFrames, "SoloLootConfig") -- Escape la cierra

  local title = window:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
  title:SetPoint("TOP", 0, -18)
  title:SetText("SoloLoot")
  local credit = window:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
  credit:SetPoint("BOTTOM", 0, 20)
  credit:SetText("v" .. (GetAddOnMetadata("SoloLoot", "Version") or "?") .. " by Tostti")
  CreateFrame("Button", nil, window, "UIPanelCloseButton"):SetPoint("TOPRIGHT", -6, -6)

  createCheck(window, "Activado (Shift al lootear lo omite)", 20, -42, "enabled")
  createCheck(window, "Lootear dinero", 20, -66, "gold")
  createCheck(window, "Cerrar la ventana de botín al terminar", 20, -90, "close")

  local label = window:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  label:SetPoint("TOPLEFT", 24, -126)
  label:SetText("Calidad:")
  local dropdown = CreateFrame("Frame", "SoloLootQuality", window, "UIDropDownMenuTemplate")
  dropdown:SetPoint("TOPLEFT", 70, -116)
  UIDropDownMenu_SetWidth(dropdown, 180)
  local function setQuality(_, quality)
    db.minQuality = quality or false
    UIDropDownMenu_SetText(dropdown, qualityText(db.minQuality))
  end
  UIDropDownMenu_Initialize(dropdown, function()
    for quality = -1, 5 do
      local value = quality >= 0 and quality or false
      local info = UIDropDownMenu_CreateInfo()
      info.text = qualityText(value)
      info.arg1 = value
      info.func = setQuality
      info.checked = db.minQuality == value
      UIDropDownMenu_AddButton(info)
    end
  end)
  UIDropDownMenu_SetText(dropdown, qualityText(db.minQuality))

  local help = window:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
  help:SetPoint("TOPLEFT", 24, -156)
  help:SetWidth(292)
  help:SetJustifyH("LEFT")
  help:SetText("Escribir un nombre, arrastrar un item hasta acá, o hacer Shift+clic en un item con el cursor en el cuadro:")

  edit = CreateFrame("EditBox", "SoloLootEdit", window, "InputBoxTemplate")
  edit:SetWidth(196)
  edit:SetHeight(20)
  edit:SetPoint("TOPLEFT", 30, -186)
  edit:SetAutoFocus(false)

  local add = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
  add:SetWidth(80)
  add:SetHeight(22)
  add:SetPoint("LEFT", edit, "RIGHT", 8, 0)
  add:SetText("Agregar")

  local contains = createCheck(window, "Incluir todo item que contenga este texto", 20, -208)

  local scroll = CreateFrame("ScrollFrame", "SoloLootScroll", window, "FauxScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", 24, -238)
  scroll:SetWidth(268)
  scroll:SetHeight(ROWS * ROW_HEIGHT)

  local rows = {}
  local function refresh()
    FauxScrollFrame_Update(scroll, #db.items, ROWS, ROW_HEIGHT)
    local offset = FauxScrollFrame_GetOffset(scroll)
    for i, row in ipairs(rows) do
      local item = db.items[i + offset]
      if item then
        row.item = item
        row.text:SetText((item.contains and "|cff888888contiene:|r " or "") .. item.text)
        row:Show()
      else
        row:Hide()
      end
    end
  end

  for i = 1, ROWS do
    local row = CreateFrame("Frame", nil, window)
    row:SetWidth(264)
    row:SetHeight(ROW_HEIGHT)
    row:SetPoint("TOPLEFT", scroll, "TOPLEFT", 0, -(i - 1) * ROW_HEIGHT)
    local remove = CreateFrame("Button", nil, row, "UIPanelCloseButton")
    remove:SetWidth(22)
    remove:SetHeight(22)
    remove:SetPoint("LEFT")
    remove:SetFrameLevel(scroll:GetFrameLevel() + 5)
    remove:SetScript("OnClick", function()
      for index, item in ipairs(db.items) do
        if item == row.item then
          table.remove(db.items, index)
          break
        end
      end
      refresh()
    end)
    row.text = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    row.text:SetPoint("LEFT", remove, "RIGHT", 4, 0)
    row.text:SetWidth(234)
    row.text:SetHeight(ROW_HEIGHT)
    row.text:SetJustifyH("LEFT")
    rows[i] = row
  end
  scroll:SetScript("OnVerticalScroll", function(self, offset)
    FauxScrollFrame_OnVerticalScroll(self, offset, ROW_HEIGHT, refresh)
  end)

  local function submit()
    addItem(edit:GetText(), contains:GetChecked())
    edit:SetText("")
    edit:ClearFocus()
    contains:SetChecked(false)
    refresh()
  end
  add:SetScript("OnClick", submit)
  edit:SetScript("OnEnterPressed", submit)
  edit:SetScript("OnEscapePressed", edit.ClearFocus)

  -- Soltar un item sobre la ventana lo agrega por nombre exacto
  local function drop()
    local kind, _, link = GetCursorInfo()
    local name = kind == "item" and nameFromLink(link)
    if name then
      ClearCursor()
      addItem(name)
      refresh()
    end
  end
  for _, frame in ipairs({ window, edit, scroll }) do
    frame:SetScript("OnReceiveDrag", drop)
    frame:SetScript("OnMouseUp", drop)
  end

  window:SetScript("OnShow", refresh)
end

-- Shift+clic en un item con el cursor en el cuadro de texto: copiar su nombre
hooksecurefunc("ChatEdit_InsertLink", function(link)
  local name = edit and edit:HasFocus() and nameFromLink(link)
  if name then edit:SetText(name) end
end)
-- ...y evitar que además se abra el diálogo para dividir la pila
hooksecurefunc("ContainerFrameItemButton_OnModifiedClick", function()
  if edit and edit:HasFocus() then StackSplitFrame:Hide() end
end)

SLASH_SOLOLOOT1 = "/sololoot"
SlashCmdList["SOLOLOOT"] = function()
  if not window then createWindow() end
  if window:IsShown() then window:Hide() else window:Show() end
end

---------------------------------------------------------------- Eventos

local bindConfirm

local function loot()
  if not db.enabled or IsShiftKeyDown() then return end -- Shift: lootear a mano
  bindConfirm = false
  for i = GetNumLootItems(), 1, -1 do
    local take
    if LootSlotIsCoin(i) then
      take = db.gold
    else
      local _, name, _, quality = GetLootSlotInfo(i)
      take = wanted(name, quality)
    end
    if take then LootSlot(i) end
  end
  -- Si un item pide confirmar que se liga, cerrar cancelaría la confirmación
  if db.close and not bindConfirm then CloseLoot() end
end

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("LOOT_OPENED")
f:RegisterEvent("LOOT_BIND_CONFIRM")
f:SetScript("OnEvent", function(_, event, arg1)
  if event == "LOOT_OPENED" then
    loot()
  elseif event == "LOOT_BIND_CONFIRM" then
    bindConfirm = true
  elseif arg1 == "SoloLoot" then
    SoloLootDB = SoloLootDB or {}
    db = SoloLootDB
    for key, value in pairs(DEFAULTS) do
      if db[key] == nil then db[key] = value end
    end
    -- Lista de { text = "nombre", contains = true si alcanza con que lo contenga }
    db.items = db.items or {}
  end
end)
