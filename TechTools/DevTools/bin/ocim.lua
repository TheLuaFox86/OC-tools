local eeprom = require("component").eeprom
local img = require("LF-DevTools-OC"):getImgLib("oc-EEPROM1")
local args = {...}
if args[1] == "dump" then
  local f = io.open(args[2] or "./Bios.ocei", "w+")
  if eeprom.get():match("--[[DO-NOT-DUMP]]--") and args[3] == "BYPASS" then
    error("this eeprom is protected against dumping", 0)
  end
  img.bios = eeprom.get(),
  img.data = eeprom.getData()
  img.label = eeprom.getLabel()
  img.comment = "Dumped (and potentially modified) From OC IMAGE tool At: " .. os.date
  f:write(img:generate())
  f:flush()
  f:close()
    
elseif args[1] == "load" then
  local f = io.open(args[2] or "./Bios.ocei", "r")
  local txt = f:read("*a")
  img:parse(txt)
  eeprom.set(img.bios)
  eeprom.setData(img.data)
  eeprom.setLabel(img.label)
  f:close()
end