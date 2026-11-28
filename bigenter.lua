-- big-enter-claude
-- Transforma um teclado USB de uma tecla (ex.: "Big Enter") num botão de ditado
-- para o app Claude no macOS:
--   1º clique -> traz o Claude para frente e aperta Cmd+D (liga o ditado)
--   2º clique -> aperta Cmd+D (para o ditado), espera e aperta Enter (envia)
--
-- Só o dispositivo configurado abaixo é afetado. Os outros teclados continuam normais.
-- Carregado pelo ~/.hammerspoon/init.lua com:  require("bigenter")

local cfg = require("bigenter_config")

local VID, PID     = cfg.vendorID, cfg.productID
local SEND_DELAY   = cfg.sendDelay or 0.8   -- segundos entre parar o ditado e apertar Enter
local RESET_AFTER  = cfg.resetAfter or 300  -- após X s "ditando", assume que você parou na mão
local CLAUDE_ID    = "com.anthropic.claudefordesktop"

local MATCH = string.format('{"VendorID":0x%x,"ProductID":0x%x}', VID, PID)
-- Return (0x28) e Keypad Enter (0x58) do dispositivo -> F18 (0x6D)
local MAP = '{"UserKeyMapping":[' ..
  '{"HIDKeyboardModifierMappingSrc":0x700000028,"HIDKeyboardModifierMappingDst":0x70000006D},' ..
  '{"HIDKeyboardModifierMappingSrc":0x700000058,"HIDKeyboardModifierMappingDst":0x70000006D}]}'

local function applyMap()
  hs.execute("/usr/bin/hidutil property --matching '" .. MATCH .. "' --set '" .. MAP .. "'")
end
applyMap()

-- o macOS esquece o remapeamento ao reconectar o dispositivo ou acordar: reaplica
bigEnterUsbWatcher = hs.usb.watcher.new(function(ev)
  if ev.eventType == "added" and ev.vendorID == VID and ev.productID == PID then
    hs.timer.doAfter(1, applyMap)
  end
end):start()

bigEnterWakeWatcher = hs.caffeinate.watcher.new(function(e)
  if e == hs.caffeinate.watcher.systemDidWake then hs.timer.doAfter(2, applyMap) end
end):start()

local dictating, startedAt = false, 0

local function toggle()
  local app = hs.application.get(CLAUDE_ID)
  if not app then
    hs.application.launchOrFocusByBundleID(CLAUDE_ID)
    hs.alert.show("Abrindo o Claude...", 1)
    return
  end
  if dictating and (hs.timer.secondsSinceEpoch() - startedAt) > RESET_AFTER then
    dictating = false
  end
  app:activate()
  if not dictating then
    hs.timer.doAfter(0.15, function() hs.eventtap.keyStroke({"cmd"}, "d", 0) end)
    dictating, startedAt = true, hs.timer.secondsSinceEpoch()
    hs.alert.show("Ditando...", 0.8)
  else
    hs.timer.doAfter(0.1, function()
      hs.eventtap.keyStroke({"cmd"}, "d", 0)
      hs.timer.doAfter(SEND_DELAY, function() hs.eventtap.keyStroke({}, "return", 0) end)
    end)
    dictating = false
    hs.alert.show("Enviando", 0.8)
  end
end

hs.hotkey.bind({}, "f18", toggle)

-- Ctrl+Opt+Cmd+B: zera o estado se o liga/desliga sair de sincronia
hs.hotkey.bind({"ctrl", "alt", "cmd"}, "b", function()
  dictating = false
  hs.alert.show("Big Enter: estado zerado", 1)
end)

hs.alert.show("Big Enter pronto", 1)
