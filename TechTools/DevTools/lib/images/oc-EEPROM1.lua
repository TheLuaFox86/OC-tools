local sz = require("serialization")
local img = {
  defaultLabel = "Untitled Bios",
  type="OCEI (OpenComputers Virtual EEPROM Image V1)",
  bios = "",
  data = "",
  label = "",
  generate = function(self)
    local buffer = sz.serialize({bios=self.bios, data=self.data, label=self.label, comment=self.comment or "No Comment"})
    return buffer
  end,
  parse = function(self, txt, _cb)
    local if not _cb then
      cb = function(msg)
        print(msg, 0)
      end
    else
      cb = _cb
    end
    local tb = load("return " .. txt, "t")()
    self.bios = tb.bios
    self.data = tb.data
    self.label = tb.label
    self.comment = tb.comment
    if not self.bios or self.bios == "" then
      cb("No Bios Found In Image")
    end
    if not self.data or self.data == "" then
      cb("No Data Found In Image")
    end
    if not self.label == "" then
      cb("No Label Found In Image setting default")
      self.label = self.defaultLabel
    end
    if self.comment or self.comment ~= "" then
      self.bios = "--[[" .. (tb.comment or "No Comment") .. "]]--\n" .. tb.bios
    else
      cb("No Comment Found In Image (this is not a requirement)")
    end
  end,
  createProxy = function(self, _tb)
    local tb = _tb
    tb.set = function(data)
      self.bios = data
    end
    tb.setData = function(data)
      self.data = data
    end
    tb.setLabel = function(data)
      self.label = data
    end
    tb.get = function()
      return self.bios
    end
    tb.getData = function()
      return self.data
    end
    tb.getLabel = function()
      return self.label
    end
    return tb
  end
}
