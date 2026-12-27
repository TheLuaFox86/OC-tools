local octoolsurl = "https://raw.githubusercontent.com/TheLuaFox86/OC-tools/main/"
local mainlistrepo = "https://github.com/TheLuaFox86/oc-music-list/raw/refs/heads/main/"

local fs = require("filesystem")
local shell = require("shell")
local tape = require("component").tape_drive
local internet = require("internet")
local term = require("term")
fs.rename("/usr/etc/ts-list.lua", "/etc/ts-list.lua")

local _, files = pcall(loadfile("/etc/ts-list.lua"))


local function playSong(url, tb)
    if not tb then print("This Song Dosent Exist!") return end
    print("downloading...")
    tape.setLabel("BEING WRITTEN DO NOT RM")
    tape.stop()
    tape.seek(-tape.getPosition())
    for chunk in internet.request(url .. tb.path) do
        tape.write(chunk)
    end
    tape.seek(-tape.getPosition())
    print("done!")
    tape.setLabel((tb.name or "?") .. " ( By " .. (tb.author or "?") .. " ) ")
    tape.play()
end
function cls()
    term.clear()
end

local go = true

function split_quoted(str)
    local result = {}
    for word in str:gmatch('%S+') do
        table.insert(result, word)
    end
    return result
end
local function cmds(_a)
  a = _a
  local b = {}
    for i,v in ipairs(a) do
        b[i]=v
    end
    a = b
    if a[1] == "list" then
        if a[2] == "-update" then
            os.execute("wget " .. mainlistrepo ..  "/list.lua -f /etc/ts-list.lua")
        else
            for i, v in ipairs(files) do
                print(i, v.name .. " By " .. v.author)
            end
        end
    elseif a[1] == 'play' then
        local b = a[2]
        if tonumber(a[2]) then
            for i,v in ipairs(files) do
                if tonumber(a[2]) == i then
                    b = v
                end
            end
        end
        playSong(mainlistrepo, b)
    elseif a[1] == "exit" then
        go = false
    elseif a[1] == "pause" then
        tape.stop()
    elseif a[1] == "resume" then
        tape.play()
    elseif a[1] == "rewind" then
        tape.seek(-tape.getPosition())
    elseif (function()
        local str = ""
        for k, v in ipairs(a) do
            str = str .. v .. " "
        end 
        os.execute(str) 
    end)() then
        return;
    else
        print([[

HELP:
    --Commands--
    list: Lists all available songs (if you want to update the list add -upgrade next to list)
    play: play a song usage: play <song: number or string>
    pause: pauses the tape
    resume: resumes the tape
    exit: exit out of TapeStream

]])
    end
end
if #({...}) > 0 then
  cmds({...})
else
  while go do
    io.write("TapeStream > ")
    local a = split_quoted(io.read("*Line"))
    cmds(a)
  end
end
