--[[
===============================================
   ALEX STUDIO - RBXM Importer
   Delta Executor | by ALEX STUDIO System
   v26.3 + AI Assistant + Copy Feature
===============================================
]]
if not game:IsLoaded() then
  game.Loaded:Wait()
end
-- ===============================
--   SERVICES
-- ===============================
local Players = game:GetService("Players") local ReplicatedStorage = game:GetService("ReplicatedStorage") local HttpService = game:GetService("HttpService") local UserInputService = game:GetService("UserInputService") local InsertService = game:GetService("InsertService") local CoreGui = game:GetService("CoreGui") local TweenService = game:GetService("TweenService") local RunService = game:GetService("RunService") local TeleportService = game:GetService("TeleportService") local SoundService = game:GetService("SoundService") local LocalPlayer = Players.LocalPlayer local CoreDest = pcall(function() return CoreGui.Name
end
) and CoreGui or LocalPlayer:WaitForChild("PlayerGui") local VERSION = "v3" _G.MA_IMPORTER_SOURCES = _G.MA_IMPORTER_SOURCES or {
}-- ===============================
--   PALETTE + THEME
-- ===============================
local C =  {
  bg0 = Color3.fromRGB(3, 3, 4), bg1 = Color3.fromRGB(8, 8, 10), bg2 = Color3.fromRGB(14, 14, 18), bg3 = Color3.fromRGB(22, 22, 28), white = Color3.fromRGB(255, 255, 255), txt0 = Color3.fromRGB(245, 246, 250), txt1 = Color3.fromRGB(200, 204, 216), txt2 = Color3.fromRGB(140, 146, 165), txt3 = Color3.fromRGB(85, 90, 108), accent = Color3.fromRGB(70, 130, 255), accent2 = Color3.fromRGB(140, 110, 255), darkBlue = Color3.fromRGB(22, 42, 82), darkBlueH = Color3.fromRGB(38, 72, 140), ok = Color3.fromRGB(100, 220, 160), warn = Color3.fromRGB(240, 195, 105), err = Color3.fromRGB(235, 90, 90),
} local DEFAULT_STROKE = Color3.fromRGB(0, 200, 255) local DEFAULT_GUI = Color3.fromRGB(10, 13, 24) local strokeBase = DEFAULT_STROKE local guiBase = DEFAULT_GUI local STROKE_SEQ local THEME_FILE = "ALEXSTUDIO_Importer_Theme.json" pcall(function() if readfile then
  local d = HttpService:JSONDecode(readfile(THEME_FILE)) if d.stroke and#d.stroke == 3 then
    strokeBase = Color3.fromRGB(d.stroke[1], d.stroke[2], d.stroke[3])
  end
  if d.gui and#d.gui == 3 then
    guiBase = Color3.fromRGB(d.gui[1], d.gui[2], d.gui[3])
  end
end
end
) local BLACK = Color3.new(0, 0, 0) local function deriveGui(b) C.bg0 = b;
C.bg1 = b:Lerp(C.white, 0.02);
C.bg2 = b:Lerp(C.white, 0.05);
C.bg3 = b:Lerp(C.white, 0.09)
end
local function deriveStroke(b) C.accent = b C.darkBlue = b:Lerp(BLACK, 0.68);
C.darkBlueH = b:Lerp(BLACK, 0.45) local dark = b:Lerp(BLACK, 0.7);
local mid = b:Lerp(BLACK, 0.45);
local bright = b:Lerp(C.white, 0.3) STROKE_SEQ = ColorSequence.new( {
  ColorSequenceKeypoint.new(0, dark), ColorSequenceKeypoint.new(0.35, mid), ColorSequenceKeypoint.new(0.5, bright), ColorSequenceKeypoint.new(0.65, mid), ColorSequenceKeypoint.new(1, dark),
})
end
deriveGui(guiBase);
deriveStroke(strokeBase) local function saveTheme() pcall(function() if not writefile then
  return
end
local function arr(c) return {
  math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)
}
end
writefile(THEME_FILE, HttpService:JSONEncode( {
  stroke = arr(strokeBase), gui = arr(guiBase)
}))
end
)
end
local themeReg =  {
} local restyleHooks =  {
} local function bind(inst, prop, role) inst[prop] = C[role];
table.insert(themeReg,  {
  inst = inst, prop = prop, role = role
})
end
-- ===============================
--   STATE
-- ===============================
local allFiles =  {
};
local totalLoaded = 0;
local currentTab = "Home" local sessionLog =  {
};
local MAX_LOG = 60 local autoClose = false;
local autoLibrary = true;
local autoScan = false;
local toastsOn = true-- ===============================
--   RBXM PARSER
-- ===============================
local function Buffer(str, allowOverflows) local S =  {
  Offset = 0, Source = str, Length = #str, AllowOverflows = (allowOverflows == nil and true) or allowOverflows
} function S:read(len, shift) len = len or 1;
shift = (shift == nil and true) or shift local d = string.sub(self.Source, self.Offset + 1, self.Offset + len);
if shift then
  self:seek(len)
end
;
return d
end
function S:seek(len) self.Offset = math.clamp(self.Offset + len, 0, self.Length)
end
function S:readNumber(fmt, shift) fmt = fmt or "I1";
local c = self:read(string.packsize(fmt), shift);
return string.unpack(fmt, c)
end
function S:append(s) self.Source = self.Source .. s;
self.Length = #self.Source
end
function S:toEnd() self.Offset = self.Length
end
return S
end
local function transformInt(x) return(x%2 == 0) and(x / 2) or( - (x + 1) / 2)
end
local function rbxF32(x) x = bit32.rrotate(x, 1);
return string.unpack(">f", string.pack(">I4", x))
end
local basicTypes =  {
} function basicTypes.String(b) return b:read(b:readNumber("<I4"))
end
function basicTypes.Int32(b) return transformInt(b:readNumber(">I4"))
end
function basicTypes.Int64(b) return transformInt(b:readNumber(">I8"))
end
function basicTypes.Float32(b) return rbxF32(b:readNumber(">I4"))
end
function basicTypes.Float64(b) return b:readNumber("<d")
end
function basicTypes.InterleaveArrayWithSize(b, count, sizeof) if count<0 then
  return Buffer("", false)
end
local stream = b:read(count * sizeof);
local out = table.create(count) for i = 1, count do
  local chunk = table.create(sizeof) for s = 0, sizeof - 1 do
    local bp = i + (count * s);
    chunk[s + 1] = string.sub(stream, bp, bp)
  end
  out[i] = table.concat(chunk)
end
return Buffer(table.concat(out), false)
end
function basicTypes.unsignedIntArray(b, count) if count<1 then
  return {
  }
end
local o = table.create(count);
local s = basicTypes.InterleaveArrayWithSize(b, count, 4) for i = 1, count do
  o[i] = s:readNumber("<I4")
end
;
return o
end
function basicTypes.Int32Array(b, count) if count<1 then
  return {
  }
end
local o = table.create(count);
local s = basicTypes.InterleaveArrayWithSize(b, count, 4) for i = 1, count do
  o[i] = basicTypes.Int32(s)
end
;
return o
end
function basicTypes.Int64Array(b, count) if count<1 then
  return {
  }
end
local o = table.create(count);
local s = basicTypes.InterleaveArrayWithSize(b, count, 8) for i = 1, count do
  o[i] = basicTypes.Int64(s)
end
;
return o
end
function basicTypes.RbxF32Array(b, count) if count<1 then
  return {
  }
end
local o = table.create(count);
local s = basicTypes.InterleaveArrayWithSize(b, count, 4) for i = 1, count do
  o[i] = basicTypes.Float32(s)
end
;
return o
end
function basicTypes.RefArray(b, count) if count<1 then
  return {
  }
end
local o = table.create(count);
local refs = basicTypes.Int32Array(b, count);
local last = 0 for i = 1, count do
  local r = last + refs[i];
  o[i] = r;
  last = r
end
;
return o
end
local function lz4(data) local is = Buffer(data) local compLen = string.unpack("<I4", is:read(4)) local decLen = string.unpack("<I4", is:read(4)) local reserved = string.unpack("<I4", is:read(4)) if reserved ~= 0 then
  error("not lz4")
end
if compLen == 0 then
  return is:read(decLen)
end
local os = Buffer("") repeat local token = string.byte(is:read()) local litLen = bit32.rshift(token, 4);
local matLen = bit32.band(token, 15) + 4 if litLen >= 15 then
  repeat local nb = string.byte(is:read());
  litLen = litLen + nb
until
nb ~= 0xFF
end
local lit = is:read(litLen);
os:append(lit);
os:toEnd() if os.Length<decLen then
  local offset = string.unpack("<I2", is:read(2)) if matLen >= 19 then
    repeat local nb = string.byte(is:read());
    matLen = matLen + nb
  until
  nb ~= 0xFF
end
os:seek( - offset);
local pos = os.Offset;
local match = os:read(matLen) local unread = os.LastUnreadBytes or 0;
local extra if unread then
  repeat os.Offset = pos;
  extra = os:read(unread) unread = os.LastUnreadBytes or 0;
  match = match .. extra
until
unread <= 0
end
os:append(match);
os:toEnd()
end
until
os.Length >= decLen return os.Source
end
local function b64encode(str) local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/" local out =  {
} for i = 1, #str, 3 do
  local b0, b1, b2 = string.byte(str, i, i + 2) local b = bit32.lshift(b0, 16) + bit32.lshift(b1 or 0, 8) + (b2 or 0) table.insert(out, chars:sub(bit32.extract(b, 18, 6) + 1, bit32.extract(b, 18, 6) + 1)) table.insert(out, chars:sub(bit32.extract(b, 12, 6) + 1, bit32.extract(b, 12, 6) + 1)) table.insert(out, b1 and chars:sub(bit32.extract(b, 6, 6) + 1, bit32.extract(b, 6, 6) + 1) or "=") table.insert(out, b2 and chars:sub(bit32.band(b, 63) + 1, bit32.band(b, 63) + 1) or "=")
end
return table.concat(out)
end
local function zstd(stream) local z = b64encode(stream) local json = '{"m":null,"t":"buffer","zbase64":"' .. z .. '"}' return buffer.tostring(HttpService:JSONDecode(json))
end
local function parseRBXMForSources(data) local sources =  {
} local rb = Buffer(data, false) if rb:read(8) ~= "<roblox!" or rb:read(6) ~= string.char(137, 255, 13, 10, 26, 10) then
  return sources, "Invalid header"
end
if rb:read(2) ~= (string.char(0) .. string.char(0)) then
  return sources, "Invalid version"
end
local classCount = rb:readNumber("<i4");
local instCount = rb:readNumber("<i4") local classRefs, virtualInstances, strings, chunkInfo =  {
},  {
},  {
},  {
} local _EC = "END" .. string.char(0) local valid =  {
  [_EC] = true, ["INST"] = true, ["META"] = true, ["PRNT"] = true, ["PROP"] = true, ["SIGN"] = true, ["SSTR"] = true
} for k in pairs(valid) do
  chunkInfo[k] =  {
  }
end
if rb:read(8) ~= string.char(0, 0, 0, 0, 0, 0, 0, 0) then
  return sources, "Invalid header"
end
local index, last_chunk = 0, nil repeat index = index + 1 local chunk =  {
  InternalID = index, Header = rb:read(4)
} if not valid[chunk.Header] then
  return sources, "Invalid chunk"
end
local lz4Header = rb:read(16, false) local compressed = string.unpack("<I4", string.sub(lz4Header, 1, 4)) local decompressed = string.unpack("<I4", string.sub(lz4Header, 5, 8)) local zstd_check = string.sub(lz4Header, 13, 16) local dataChunk if compressed == 0 then
  dataChunk = rb:read(decompressed + 12)
  else
    if zstd_check == string.char(40, 181, 47, 253) then
      rb:seek(12);
      dataChunk = zstd(rb:read(compressed))
      else
        dataChunk = lz4(rb:read(compressed + 12))
      end
    end
    chunk.Data = Buffer(dataChunk, false);
    table.insert(chunkInfo[chunk.Header], chunk);
    last_chunk = chunk
  until
  last_chunk and last_chunk.Header == _EC for _, chunk in ipairs(chunkInfo["SSTR"] or {
  }) do
    local buf = chunk.Data if buf:readNumber("<I4") == 0 then
      for i = 1, buf:readNumber("<I4") do
        buf:read(16);
        strings[i] = basicTypes.String(buf)
      end
    end
  end
  for _, chunk in ipairs(chunkInfo["INST"] or {
  }) do
    local buf = chunk.Data;
    local classID = buf:readNumber("<I4");
    local className = basicTypes.String(buf) if buf:read() == "\1" then
      return sources, "Contains services"
    end
    local count = buf:readNumber("<I4");
    local refs = basicTypes.RefArray(buf, count) classRefs[classID] =  {
      Name = className, Sizeof = count, Refs = refs
    } for _, ref in ipairs(refs) do
      virtualInstances[ref] =  {
        ClassId = classID, ClassName = className, Ref = ref, Properties =  {
        }, Children =  {
        }
      }
    end
  end
  for _, chunk in ipairs(chunkInfo["PROP"] or {
  }) do
    local buf = chunk.Data;
    local classID = buf:readNumber("<I4");
    local classref = classRefs[classID] if not classref then
      return sources, "Missing classref"
    end
    local refs = classref.Refs;
    local sizeof = classref.Sizeof;
    local name = basicTypes.String(buf) if string.byte(buf:read(1, false)) == 0x1E then
      buf:seek(1)
    end
    local typeID = string.byte(buf:read());
    local props =  {
    } if typeID == 0x01 or typeID == 0x1D then
      for i = 1, sizeof do
        props[i] = basicTypes.String(buf)
      end
      elseif typeID == 0x02 then
        for i = 1, sizeof do
          props[i] = buf:read() ~= string.char(0)
        end
        elseif typeID == 0x03 then
          props = basicTypes.Int32Array(buf, sizeof)
          elseif typeID == 0x04 then
            props = basicTypes.RbxF32Array(buf, sizeof)
            elseif typeID == 0x05 then
              for i = 1, sizeof do
                props[i] = basicTypes.Float64(buf)
              end
              else
                for i = 1, sizeof do
                  if typeID == 0x13 then
                    props = basicTypes.RefArray(buf, sizeof);
                    break
                    else
                      buf:read(4)
                    end
                  end
                end
                if name == "Source" or name == "ContentText" then
                  for i, v in ipairs(refs) do
                    if virtualInstances[v] and props[i] then
                      virtualInstances[v].Properties[name] = props[i]
                    end
                  end
                end
              end
              local function buildSourceMap(node, path) local src = node.Properties["Source"] or node.Properties["ContentText"] if src and type(src) == "string" and#src>0 then
                sources[path] = src
              end
              for _, child in ipairs(node.Children or {
              }) do
                buildSourceMap(child, path .. "." .. child.ClassName .. ":" .. (child.Properties["Name"] or "unnamed"))
              end
            end
            for _, chunk in ipairs(chunkInfo["PRNT"] or {
            }) do
              local buf = chunk.Data if buf:read() ~= string.char(0) then
                return sources, "Invalid PRNT"
              end
              local count = buf:readNumber("<I4") local cr = basicTypes.RefArray(buf, count);
              local pr = basicTypes.RefArray(buf, count) for i = 1, count do
                local child = virtualInstances[cr[i]];
                local parent = virtualInstances[pr[i]] if child and parent then
                  table.insert(parent.Children, child)
                end
              end
            end
            local roots =  {
            } for _, inst in pairs(virtualInstances) do
              local hasParent = false for _, other in pairs(virtualInstances) do
                for _, child in ipairs(other.Children or {
                }) do
                  if child.Ref == inst.Ref then
                    hasParent = true;
                    break
                  end
                end
                if hasParent then
                  break
                end
              end
              if not hasParent then
                table.insert(roots, inst)
              end
            end
            for _, root in ipairs(roots) do
              buildSourceMap(root, root.ClassName .. ":" .. (root.Properties["Name"] or "root"))
            end
            return sources, nil
          end
          -- ===============================
          --   STUDIO LITE
          -- ===============================
          local slFolder = ReplicatedStorage:FindFirstChild("StudioLiteFolder") local serverFuncs = slFolder and slFolder:FindFirstChild("ServerFunctions") local function triggerServerLoad(idStr) if not serverFuncs or not idStr or idStr == "" then
            return
          end
          local id = tostring(idStr):match("%d+") if id then
            pcall(function() serverFuncs:InvokeServer("LoadMeshToRuntimeMeshes", tonumber(id))
          end
          )
        end
      end
      local SL_CACHE =  {
      } local function injectStudioLiteUI(scr, sourceMap) if not scr:IsA("LuaSourceContainer") then
        return
      end
      local path = scr.ClassName .. ":" .. scr.Name local realSource = sourceMap and sourceMap[path] if not realSource then
        pcall(function() realSource = scr.Source
      end
      )
    end
    if realSource and#realSource>0 then
      local _np = string.char(0);
      realSource = realSource:gsub(_np .. "*$", "")
      else
        realSource = "-- [ALEX STUDIO Importer] Source tidak ditemukan."
      end
      _G.MA_IMPORTER_SOURCES[scr] = realSource local UI_TEXT = realSource if#UI_TEXT>150000 then
        UI_TEXT = "-- [ALEX STUDIO Importer] Source terlalu panjang.\n\n" .. string.sub(UI_TEXT, 1, 150000) .. "\n\n... [TERPOTONG]"
      end
      local existingTB = scr:FindFirstChild("SL_CodeTextBox") if existingTB then
        existingTB.Text = UI_TEXT if scr.ClassName == "ModuleScript" then
          local ro = scr:FindFirstChild("SL_1ReadOnly");
          if ro then
            ro.ContentText = UI_TEXT;
            ro.Text = UI_TEXT
          end
        end
        return
      end
      if not serverFuncs then
        return
      end
      local map =  {
        Script = "InsertScriptScript", LocalScript = "InsertLocalScriptLocalScript", ModuleScript = "InsertModuleScriptModuleScript"
      } local assetName = map[scr.ClassName];
      if not assetName then
        return
      end
      if not SL_CACHE[assetName] then
        pcall(function() serverFuncs:InvokeServer("LoadAssetToPlayerGui", assetName) local guiF = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild(assetName, 3) if guiF then
          SL_CACHE[assetName] =  {
          } for _, c in ipairs(guiF:GetChildren()) do
            table.insert(SL_CACHE[assetName], c:Clone())
          end
          serverFuncs:InvokeServer("ClearAssetFromPlayerGui", assetName)
        end
      end
      )
    end
    if not SL_CACHE[assetName] then
      return
    end
    pcall(function() for _, c in ipairs(SL_CACHE[assetName]) do
      c:Clone().Parent = scr
    end
    local tb = scr:FindFirstChild("SL_CodeTextBox") if tb then
      tb.Text = UI_TEXT if scr.ClassName == "ModuleScript" then
        local ro = scr:FindFirstChild("SL_1ReadOnly");
        if ro then
          ro.ContentText = UI_TEXT;
          ro.Text = UI_TEXT
        end
      end
    end
  end
  )
end
local function injectAllScripts(root, sourceMap) if not root then
  return 0
end
local list =  {
} if root:IsA("LuaSourceContainer") then
  table.insert(list, root)
end
for _, d in ipairs(root:GetDescendants()) do
  if d:IsA("LuaSourceContainer") then
    table.insert(list, d)
  end
end
local count = 0 for _, s in ipairs(list) do
  pcall(injectStudioLiteUI, s, sourceMap);
  count = count + 1;
  task.wait(0.02)
end
return count
end
local function ApplyStudioLiteProperties(obj) if not obj then
  return
end
pcall(function() if obj:IsA("BasePart") then
  local oa = obj.Anchored;
  local oc = obj.CanCollide;
  obj.Anchored = true if obj:GetAttribute("SL_Anchored") == nil then
    obj:SetAttribute("SL_Anchored", oa)
  end
  if obj:GetAttribute("SL_CanCollide") == nil then
    obj:SetAttribute("SL_CanCollide", oc)
  end
end
end
) for _, child in ipairs(obj:GetChildren()) do
  ApplyStudioLiteProperties(child)
end
end
local function LoadAssetsToSLServer(obj) local function scan(node) pcall(function() if node:IsA("MeshPart") then
  triggerServerLoad(node.MeshId);
  triggerServerLoad(node.TextureID)
  elseif node:IsA("Decal") or node:IsA("Texture") then
    triggerServerLoad(node.Texture)
    elseif node:IsA("SpecialMesh") then
      triggerServerLoad(node.MeshId);
      triggerServerLoad(node.TextureId)
      elseif node:IsA("Clothing") or node:IsA("ShirtGraphic") then
        triggerServerLoad(node.ClassName == "ShirtGraphic" and node.Graphic or node[node.ClassName .. "Template"])
        elseif node:IsA("UnionOperation") or node:IsA("PartOperation") then
          triggerServerLoad(node.AssetId)
        end
      end
      ) for _, child in ipairs(node:GetChildren()) do
        scan(child)
      end
    end
    scan(obj)
  end
  local SVC_MAP =  {
    Workspace = workspace, ReplicatedStorage = ReplicatedStorage, ReplicatedFirst = game:GetService("ReplicatedFirst"), StarterGui = game:GetService("StarterGui"), StarterPack = game:GetService("StarterPack"), StarterPlayer = game:GetService("StarterPlayer"), Lighting = game:GetService("Lighting"), SoundService = game:GetService("SoundService"), ServerScriptService = _G.sss or ReplicatedStorage, ServerStorage = _G.ss or ReplicatedStorage, Teams = ReplicatedStorage, Chat = ReplicatedStorage
  } local function insertObjects(objects, isRbxl, sourceMap) local count = 0 for _, obj in ipairs(objects) do
    pcall(function() local target = (isRbxl and(SVC_MAP[obj.ClassName] or SVC_MAP[obj.Name])) or workspace if target == workspace and obj:IsA("Service") then
      target = ReplicatedStorage
    end
    if isRbxl and target ~= workspace then
      for _, ch in ipairs(obj:GetChildren()) do
        pcall(function() ch.Parent = target;
        injectAllScripts(ch, sourceMap);
        ApplyStudioLiteProperties(ch);
        LoadAssetsToSLServer(ch);
        count = count + 1
      end
      ) task.wait(0.01)
    end
    else
      obj.Parent = target;
      injectAllScripts(obj, sourceMap);
      ApplyStudioLiteProperties(obj);
      LoadAssetsToSLServer(obj);
      count = count + 1
    end
  end
  )
end
return count
end
local function safeReadFile(p) if not readfile then
  return nil
end
;
local ok, d = pcall(readfile, p);
return ok and d or nil
end
local function loadFile(fileInfo) local isRbxl = fileInfo.ftype == "RBXL" local data = safeReadFile(fileInfo.path) if not data or#data == 0 then
  return false, "readfile gagal"
end
local sourceMap =  {
} if not isRbxl then
  local ok, sources = pcall(parseRBXMForSources, data);
  if ok and sources then
    sourceMap = sources
  end
end
if isRbxl then
  if getcustomasset then
    local ok1, aid = pcall(getcustomasset, fileInfo.path) if ok1 and aid then
      local ok2, objs = pcall(function() return game:GetObjects(aid)
    end
    ) if ok2 and objs and#objs>0 then
      return true, insertObjects(objs, isRbxl, sourceMap) .. " object(s) loaded"
    end
  end
end
local ok3, o3 = pcall(function() return game:GetObjects("rbxasset://" .. fileInfo.path)
end
) if ok3 and o3 and#o3>0 then
  return true, insertObjects(o3, isRbxl, sourceMap) .. " object(s) loaded"
end
return false, "RBXL: Delta mungkin tidak support load place file lokal"
end
if getcustomasset then
  local ok1, aid = pcall(getcustomasset, fileInfo.path) if ok1 and aid then
    local ok2, objs = pcall(function() return game:GetObjects(aid)
  end
  ) if ok2 and objs and#objs>0 then
    return true, insertObjects(objs, isRbxl, sourceMap) .. " object(s) loaded"
  end
end
end
local ok3, o3 = pcall(function() return game:GetObjects("rbxasset://" .. fileInfo.path)
end
) if ok3 and o3 and#o3>0 then
  return true, insertObjects(o3, isRbxl, sourceMap) .. " object(s) loaded"
end
return false, "Semua metode load gagal"
end
-- ===============================
--   FILE SCANNER
-- ===============================
local function safeListFiles(p) if not listfiles then
  return nil
end
;
local ok, f = pcall(listfiles, p);
return ok and f or nil
end
local function getFileName(p) return p:match("([^/]+)$") or p
end
local function getFileType(n) n = n:lower() if n:match("%.rbxl") or n:match("%.rbxlx") then
  return "RBXL"
  elseif n:match("%.rbxm") or n:match("%.rbxmx") then
    return "RBXM"
  end
  return nil
end
local function looksFolder(p) return not getFileName(p):match("%.[%a%d]+")
end
local SCAN_PATHS =  {
  "workspace", "Delta/workspace", "delta/workspace", "Android/Delta/workspace", "/sdcard/Delta/workspace", "/sdcard/Android/Delta/workspace", "../workspace", ".", ""
} local function scanDeep(folder, depth, results, seen) if depth>4 or seen[folder] then
  return
end
;
seen[folder] = true local list = safeListFiles(folder);
if not list then
  return
end
for _, path in ipairs(list) do
  local name = getFileName(path);
  local ftype = getFileType(name) if ftype and not seen[path] then
    seen[path] = true;
    table.insert(results,  {
      name = name, path = path, ftype = ftype, folder = folder
    })
    elseif looksFolder(path) then
      scanDeep(path, depth + 1, results, seen)
    end
  end
end
local function scanAll() local results, seen =  {
},  {
} for _, p in ipairs(SCAN_PATHS) do
  if safeListFiles(p) then
    scanDeep(p, 0, results, seen)
  end
end
return results
end
-- ===============================
--   FAVORITES
-- ===============================
local FAV_FILE = "ALEXSTUDIO_Importer_Favorites.json" local favorites =  {
} pcall(function() if readfile then
  local d = readfile(FAV_FILE) local t = HttpService:JSONDecode(d) for _, p in ipairs(t) do
    favorites[p] = true
  end
end
end
) local function saveFavorites() pcall(function() if not writefile then
  return
end
local arr =  {
} for p in pairs(favorites) do
  table.insert(arr, p)
end
writefile(FAV_FILE, HttpService:JSONEncode(arr))
end
)
end
local function countFavs() local n = 0 for _ in pairs(favorites) do
  n = n + 1
end
return n
end
-- ===============================
--   DESTROY OLD GUI
-- ===============================
for _, name in ipairs( {
  "MA_Importer", "ALEXSTUDIO_Importer"
}) do
  if CoreDest:FindFirstChild(name) then
    CoreDest[name]:Destroy()
  end
end
if _G.ALEXSTUDIO_SHIMMER_CONN then
  pcall(function() _G.ALEXSTUDIO_SHIMMER_CONN:Disconnect()
end
)
end
-- ===============================
--   SHIMMER
-- ===============================
local shimmers =  {
};
local shimmerMult = 1;
local shimmerOn = true local function addShimmer(g, speed, phase) table.insert(shimmers,  {
  g = g, s = speed, p = phase or 0
})
end
local shimmerT = 0 _G.ALEXSTUDIO_SHIMMER_CONN = RunService.Heartbeat:Connect(function(dt) if not shimmerOn then
  return
end
shimmerT = shimmerT + dt * shimmerMult for i = #shimmers, 1,  - 1 do
  local e = shimmers[i] if e.g and e.g.Parent then
    e.g.Offset = Vector2.new(((shimmerT * e.s + e.p)%2) - 1, 0)
    else
      table.remove(shimmers, i)
    end
  end
end
)-- ===============================
--   BUILD GUI
-- ===============================
local W, H = 620, 360 local ScreenGui = Instance.new("ScreenGui") ScreenGui.Name = "ALEXSTUDIO_Importer";
ScreenGui.ResetOnSpawn = false ScreenGui.IgnoreGuiInset = true;
ScreenGui.DisplayOrder = 999 ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling ScreenGui.Parent = CoreDest local orderN = 0 local function nextOrder() orderN = orderN + 1;
return orderN
end
local function corner(p, r) local c = Instance.new("UICorner");
c.CornerRadius = UDim.new(0, r or 12);
c.Parent = p;
return c
end
local function stroke(p, th) local s = Instance.new("UIStroke");
s.Color = C.white;
s.Thickness = th or 1.5 s.Transparency = 0;
s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
s.Parent = p local g = Instance.new("UIGradient");
g.Name = "ALEXSTUDIOShine";
g.Color = STROKE_SEQ;
g.Rotation = 120;
g.Parent = s addShimmer(g, 0.45, math.random() * 2);
return s, g
end
local function solid(p, role) role = role or "bg2";
p.BackgroundTransparency = 0;
p.BorderSizePixel = 0 bind(p, "BackgroundColor3", role)
end
local function lbl(parent, txt, sz, pos, col, fs, font, xalign) local l = Instance.new("TextLabel") l.Size = sz;
l.Position = pos;
l.BackgroundTransparency = 1 l.Text = txt;
l.TextColor3 = col or C.txt1;
l.TextSize = fs or 11 l.Font = font or Enum.Font.Gotham;
l.TextXAlignment = xalign or Enum.TextXAlignment.Left l.TextTruncate = Enum.TextTruncate.AtEnd;
l.ZIndex = 18;
l.Parent = parent;
return l
end
local function mkBtn(parent, txt, sz, pos, tr, tc, fs) local b = Instance.new("TextButton") b.Size = sz;
b.Position = pos;
b.BackgroundColor3 = C.white;
b.BackgroundTransparency = tr b.BorderSizePixel = 0;
b.Text = txt;
b.TextColor3 = tc or C.txt0;
b.TextSize = fs or 11 b.Font = Enum.Font.GothamMedium;
b.AutoButtonColor = false;
b.ZIndex = 19 b.Parent = parent;
return b
end
local function addHover(obj, n, h) obj.MouseEnter:Connect(function() TweenService:Create(obj, TweenInfo.new(0.15),  {
  BackgroundTransparency = h
}):Play()
end
) obj.MouseLeave:Connect(function() TweenService:Create(obj, TweenInfo.new(0.15),  {
  BackgroundTransparency = n
}):Play()
end
)
end
local function addHoverC(obj, nRole, hRole) obj.MouseEnter:Connect(function() TweenService:Create(obj, TweenInfo.new(0.15),  {
  BackgroundColor3 = C[hRole]
}):Play()
end
) obj.MouseLeave:Connect(function() TweenService:Create(obj, TweenInfo.new(0.15),  {
  BackgroundColor3 = C[nRole]
}):Play()
end
)
end
local function darkBtn(parent, txt, sz, pos, fs) local b = mkBtn(parent, txt, sz, pos, 0, C.txt0, fs) bind(b, "BackgroundColor3", "darkBlue") corner(b, 14);
stroke(b, 1.2);
addHoverC(b, "darkBlue", "darkBlueH") return b
end
local togglePanel, setTab, refreshStats, refreshFavs, logEvent, addHistory, doScan-- CLIPBOARD HELPER (multi-fallback)
local function copyToClipboard(text) text = tostring(text or "") if text == "" then
  return false
end
-- Coba setclipboard dulu
if setclipboard then
  local ok = pcall(setclipboard, text) if ok then
    return true
  end
end
-- Fallback: toclipboard
if toclipboard then
  local ok = pcall(toclipboard, text) if ok then
    return true
  end
end
-- Fallback: writefile
if writefile then
  local ok = pcall(writefile, "ALEXSTUDIO_Clipboard.txt", text) if ok then
    return true
  end
end
return false
end
-- TOAST
local toast = Instance.new("Frame") toast.Size = UDim2.new(0, 240, 0, 34);
toast.Position = UDim2.new(0.5,  - 120, 1, 10) solid(toast, "bg0");
toast.ZIndex = 60;
toast.Parent = ScreenGui corner(toast, 17);
stroke(toast, 1.5) local toastTxt = Instance.new("TextLabel") toastTxt.Size = UDim2.new(1,  - 20, 1, 0);
toastTxt.Position = UDim2.new(0, 10, 0, 0) toastTxt.BackgroundTransparency = 1;
toastTxt.Text = "";
toastTxt.TextColor3 = C.txt0 toastTxt.Font = Enum.Font.GothamMedium;
toastTxt.TextSize = 11 toastTxt.TextTruncate = Enum.TextTruncate.AtEnd;
toastTxt.ZIndex = 61;
toastTxt.Parent = toast local toastId = 0 local function showToast(msg, col) if not toastsOn then
  return
end
toastId = toastId + 1;
local my = toastId toastTxt.Text = msg;
toastTxt.TextColor3 = col or C.txt0 TweenService:Create(toast, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),  {
  Position = UDim2.new(0.5,  - 120, 1,  - 50)
}):Play() task.delay(2.2, function() if my ~= toastId then
  return
end
TweenService:Create(toast, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In),  {
  Position = UDim2.new(0.5,  - 120, 1, 10)
}):Play()
end
)
end
-- Toolbar
local ToolbarBtn = mkBtn(ScreenGui, "ALEX", UDim2.new(0, 46, 0, 46), UDim2.new(0, 710, 0, 38), 0, C.txt0, 11) solid(ToolbarBtn, "bg0");
ToolbarBtn.Font = Enum.Font.GothamBold corner(ToolbarBtn, 23);
stroke(ToolbarBtn, 2) addHoverC(ToolbarBtn, "bg0", "bg3") local ActiveDot = Instance.new("Frame") ActiveDot.Size = UDim2.new(0, 9, 0, 9);
ActiveDot.Position = UDim2.new(1,  - 11, 0, 2) ActiveDot.BackgroundColor3 = C.txt3;
ActiveDot.BorderSizePixel = 0 ActiveDot.ZIndex = 21;
ActiveDot.Parent = ToolbarBtn corner(ActiveDot, 10) do
  local ds = Instance.new("UIStroke");
  ds.Thickness = 1.5;
  ds.Parent = ActiveDot;
  bind(ds, "Color", "bg0")
end
-- PANEL
local Panel = Instance.new("Frame") Panel.Name = "MainPanel";
Panel.Size = UDim2.new(0, W, 0, H) Panel.AnchorPoint = Vector2.new(0.5, 0);
Panel.Position = UDim2.new(0.5, 0, 0.5,  - H / 2) solid(Panel, "bg0");
Panel.Visible = false;
Panel.ZIndex = 15;
Panel.Parent = ScreenGui corner(Panel, 22);
stroke(Panel, 2.5) local panelScale = Instance.new("UIScale");
panelScale.Parent = Panel local minScale, maxScale, scaleStep = 0.5, 1.6, 0.1 local function fitScale() local cam = workspace.CurrentCamera local vp = cam and cam.ViewportSize or Vector2.new(1280, 720) return math.clamp(math.min((vp.X - 24) / W, (vp.Y - 24) / H), minScale, 1)
end
local baseScale = fitScale();
local currentScale = baseScale panelScale.Scale = currentScale-- HEADER
local header = Instance.new("Frame") header.Size = UDim2.new(1,  - 20, 0, 46);
header.Position = UDim2.new(0, 10, 0, 10) solid(header, "bg1");
header.ZIndex = 16;
header.Parent = Panel corner(header, 16);
stroke(header, 1.5) lbl(header, "ALEX STUDIO", UDim2.new(1,  - 120, 0, 20), UDim2.new(0, 16, 0, 5), C.txt0, 14, "GothamBold", "Left") lbl(header, "RBXM Importer  " .. VERSION, UDim2.new(1,  - 120, 0, 14), UDim2.new(0, 16, 0, 25), C.txt2, 10, "Gotham", "Left") local MinBtn = mkBtn(header, "-", UDim2.new(0, 28, 0, 28), UDim2.new(1,  - 70, 0.5,  - 14), 1, C.txt1, 18) corner(MinBtn, 14);
addHover(MinBtn, 1, 0.85) local CloseBtn = mkBtn(header, "X", UDim2.new(0, 28, 0, 28), UDim2.new(1,  - 38, 0.5,  - 14), 1, C.txt1, 12) corner(CloseBtn, 14);
addHover(CloseBtn, 1, 0.85)-- BODY
local body = Instance.new("Frame") body.Size = UDim2.new(1, 0, 1,  - 64);
body.Position = UDim2.new(0, 0, 0, 64) body.BackgroundTransparency = 1;
body.ZIndex = 16;
body.Parent = Panel local sidebar = Instance.new("Frame") sidebar.Size = UDim2.new(0, 150, 1,  - 10);
sidebar.Position = UDim2.new(0, 10, 0, 0) solid(sidebar, "bg1");
sidebar.ZIndex = 16;
sidebar.Parent = body corner(sidebar, 18);
stroke(sidebar, 1.5) local sbScroll = Instance.new("ScrollingFrame") sbScroll.Size = UDim2.new(1,  - 8, 1,  - 16);
sbScroll.Position = UDim2.new(0, 4, 0, 8) sbScroll.BackgroundTransparency = 1;
sbScroll.BorderSizePixel = 0 sbScroll.ScrollBarThickness = 2;
bind(sbScroll, "ScrollBarImageColor3", "accent") sbScroll.CanvasSize = UDim2.new(0, 0, 0, 0);
sbScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y sbScroll.ZIndex = 17;
sbScroll.Parent = sidebar local sbPad = Instance.new("UIPadding") sbPad.PaddingLeft = UDim.new(0, 4);
sbPad.PaddingRight = UDim.new(0, 6) sbPad.PaddingTop = UDim.new(0, 2);
sbPad.PaddingBottom = UDim.new(0, 4) sbPad.Parent = sbScroll local sbLayout = Instance.new("UIListLayout") sbLayout.Padding = UDim.new(0, 3);
sbLayout.SortOrder = Enum.SortOrder.LayoutOrder;
sbLayout.Parent = sbScroll local contentFrame = Instance.new("Frame") contentFrame.Size = UDim2.new(1,  - 180, 1,  - 10);
contentFrame.Position = UDim2.new(0, 170, 0, 0) solid(contentFrame, "bg1");
contentFrame.ZIndex = 16;
contentFrame.Parent = body corner(contentFrame, 18);
stroke(contentFrame, 1.5) local contentTitle = lbl(contentFrame, "HOME", UDim2.new(1,  - 120, 0, 14), UDim2.new(0, 16, 0, 12), C.txt2, 10, "GothamMedium", "Left") local fileCountLbl = lbl(contentFrame, "0 FILES", UDim2.new(0, 100, 0, 14), UDim2.new(1,  - 112, 0, 12), C.txt3, 10, "GothamMedium", "Right") local function newPage(kind) if kind == "plain" then
  local p = Instance.new("Frame") p.Size = UDim2.new(1,  - 24, 1,  - 40);
  p.Position = UDim2.new(0, 12, 0, 34) p.BackgroundTransparency = 1;
  p.ZIndex = 17;
  p.Visible = false;
  p.Parent = contentFrame return p
end
local p = Instance.new("ScrollingFrame") p.Size = UDim2.new(1,  - 24, 1,  - 40);
p.Position = UDim2.new(0, 12, 0, 34) p.BackgroundTransparency = 1;
p.BorderSizePixel = 0 p.ScrollBarThickness = 3;
bind(p, "ScrollBarImageColor3", "accent") p.CanvasSize = UDim2.new(0, 0, 0, 0);
p.AutomaticCanvasSize = Enum.AutomaticSize.Y p.ZIndex = 17;
p.Visible = false;
p.Parent = contentFrame local l = Instance.new("UIListLayout");
l.Padding = UDim.new(0, 8);
l.SortOrder = Enum.SortOrder.LayoutOrder;
l.Parent = p local pad = Instance.new("UIPadding") pad.PaddingLeft = UDim.new(0, 2);
pad.PaddingTop = UDim.new(0, 2) pad.PaddingRight = UDim.new(0, 7);
pad.PaddingBottom = UDim.new(0, 6) pad.Parent = p return p
end
local MENU =  {
   {
    section = "MAIN"
  },  {
    name = "Home"
  },  {
    name = "Scan"
  },  {
    name = "Library"
  },  {
    name = "Favorites"
  },  {
    section = "DATA"
  },  {
    name = "History"
  },  {
    name = "Folders"
  },  {
    name = "Log"
  },  {
    section = "SYSTEM"
  },  {
    name = "Diagnostics"
  },  {
    name = "Tools"
  },  {
    section = "MEDIA"
  },  {
    name = "Music"
  },  {
    name = "AI"
  },  {
    section = "OTHER"
  },  {
    name = "Colors"
  },  {
    name = "Appearance"
  },  {
    name = "Settings"
  },  {
    name = "Help"
  },  {
    name = "About"
  },
} local pages =  {
} for _, m in ipairs(MENU) do
  if m.name then
    pages[m.name] = newPage(m.name == "Library" and "plain" or "scroll")
  end
end
local function makeRow(parent, h) local f = Instance.new("Frame") f.Size = UDim2.new(1, 0, 0, h);
solid(f, "bg2");
f.ZIndex = 17;
f.LayoutOrder = nextOrder() f.Parent = parent;
corner(f, 14);
stroke(f, 1.2) addHoverC(f, "bg2", "bg3") return f
end
local function infoRow(parent, title, value, valCol) local f = makeRow(parent, 38) lbl(f, title, UDim2.new(0.5,  - 14, 1, 0), UDim2.new(0, 14, 0, 0), C.txt1, 11, "GothamMedium", "Left") local v = lbl(f, value, UDim2.new(0.5,  - 14, 1, 0), UDim2.new(0.5, 0, 0, 0), valCol or C.txt0, 11, "GothamBold", "Right") return f, v
end
local function actionRow(parent, title, desc, cb) local f = makeRow(parent, 54) lbl(f, title, UDim2.new(1,  - 50, 0, 18), UDim2.new(0, 14, 0, 9), C.txt0, 13, "GothamBold", "Left") lbl(f, desc, UDim2.new(1,  - 50, 0, 14), UDim2.new(0, 14, 0, 30), C.txt2, 10, "Gotham", "Left") local arrow = lbl(f, ">", UDim2.new(0, 24, 1, 0), UDim2.new(1,  - 30, 0, 0), C.accent, 16, "GothamBold", "Center") bind(arrow, "TextColor3", "accent") local b = mkBtn(f, "", UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0), 1, C.txt0, 11) corner(b, 14) b.MouseButton1Click:Connect(cb) return f
end
local function textRow(parent, text, h) local f = makeRow(parent, h or 44) local t = Instance.new("TextLabel") t.Size = UDim2.new(1,  - 24, 1,  - 8);
t.Position = UDim2.new(0, 12, 0, 4) t.BackgroundTransparency = 1;
t.Text = text;
t.TextColor3 = C.txt1 t.Font = Enum.Font.Gotham;
t.TextSize = 11;
t.TextWrapped = true t.TextXAlignment = Enum.TextXAlignment.Left;
t.TextYAlignment = Enum.TextYAlignment.Center t.ZIndex = 18;
t.Parent = f return f
end
local function makeToggle(row, default, cb) local on = default local sw = Instance.new("TextButton") sw.Size = UDim2.new(0, 44, 0, 24);
sw.Position = UDim2.new(1,  - 58, 0.5,  - 12) sw.BackgroundTransparency = 0;
sw.BorderSizePixel = 0 sw.Text = "";
sw.AutoButtonColor = false;
sw.ZIndex = 19;
sw.Parent = row corner(sw, 12);
stroke(sw, 1.2) local knob = Instance.new("Frame") knob.Size = UDim2.new(0, 18, 0, 18);
knob.Position = UDim2.new(0, 3, 0.5,  - 9) knob.BackgroundColor3 = C.txt2;
knob.BorderSizePixel = 0;
knob.ZIndex = 20;
knob.Parent = sw corner(knob, 9) local function render(anim) local ti = TweenInfo.new(anim and 0.2 or 0, Enum.EasingStyle.Quad) TweenService:Create(knob, ti,  {
  Position = on and UDim2.new(1,  - 21, 0.5,  - 9) or UDim2.new(0, 3, 0.5,  - 9), BackgroundColor3 = on and C.white or C.txt2
}):Play() TweenService:Create(sw, ti,  {
  BackgroundColor3 = on and C.darkBlueH or C.bg0
}):Play()
end
sw.MouseButton1Click:Connect(function() on = not on;
render(true);
cb(on)
end
) render(false) table.insert(restyleHooks, function() render(false)
end
)
end
local function settingRow(parent, title, desc, default, cb) local f = makeRow(parent, 56) lbl(f, title, UDim2.new(1,  - 90, 0, 18), UDim2.new(0, 14, 0, 9), C.txt0, 13, "GothamBold", "Left") lbl(f, desc, UDim2.new(1,  - 90, 0, 14), UDim2.new(0, 14, 0, 30), C.txt2, 10, "Gotham", "Left") makeToggle(f, default, cb) return f
end
local logRows, histRows =  {
},  {
} actionRow(pages.Log, "Clear Log", "Hapus semua catatan aktivitas", function() for _, r in ipairs(logRows) do
  r:Destroy()
end
logRows =  {
};
sessionLog =  {
}
end
) actionRow(pages.History, "Clear History", "Hapus riwayat import", function() for _, r in ipairs(histRows) do
  r:Destroy()
end
histRows =  {
}
end
) logEvent = function(msg, col) local entry = os.date("%H:%M:%S") .. "  " .. msg table.insert(sessionLog, entry) if#sessionLog>MAX_LOG then
  table.remove(sessionLog, 1)
end
local l = Instance.new("TextLabel") l.Size = UDim2.new(1, 0, 0, 24);
solid(l, "bg2");
l.LayoutOrder = nextOrder() l.Text = entry;
l.TextColor3 = col or C.txt1;
l.Font = Enum.Font.Gotham;
l.TextSize = 10 l.TextXAlignment = Enum.TextXAlignment.Left;
l.TextTruncate = Enum.TextTruncate.AtEnd l.ZIndex = 18;
l.Parent = pages.Log corner(l, 8) local pd = Instance.new("UIPadding");
pd.PaddingLeft = UDim.new(0, 10);
pd.PaddingRight = UDim.new(0, 10);
pd.Parent = l table.insert(logRows, l) if#logRows>MAX_LOG then
  local first = table.remove(logRows, 1);
  if first then
    first:Destroy()
  end
end
end
addHistory = function(name, ok, msg) local f = makeRow(pages.History, 40) lbl(f, name, UDim2.new(1,  - 90, 0, 16), UDim2.new(0, 12, 0, 4), C.txt0, 11, "GothamBold", "Left") lbl(f, os.date("%H:%M:%S") .. " - " .. tostring(msg), UDim2.new(1,  - 90, 0, 14), UDim2.new(0, 12, 0, 21), C.txt3, 9, "Gotham", "Left") lbl(f, ok and "OK" or "FAIL", UDim2.new(0, 60, 1, 0), UDim2.new(1,  - 70, 0, 0), ok and C.ok or C.err, 11, "GothamBold", "Right") table.insert(histRows, f) if#histRows>MAX_LOG then
  local first = table.remove(histRows, 1);
  if first then
    first:Destroy()
  end
end
end
local tabBtns =  {
} local openHooks =  {
} setTab = function(name) currentTab = name contentTitle.Text = string.upper(name) for n, pg in pairs(pages) do
  pg.Visible = (n == name)
end
for n, b in pairs(tabBtns) do
  local act = (n == name) TweenService:Create(b, TweenInfo.new(0.18),  {
    BackgroundTransparency = act and 0 or 1
  }):Play() b.TextColor3 = act and C.txt0 or C.txt2 b.Font = act and Enum.Font.GothamBold or Enum.Font.GothamMedium
end
if openHooks[name] then
  pcall(openHooks[name])
end
end
for _, m in ipairs(MENU) do
  if m.section then
    local s = lbl(sbScroll, "  " .. m.section, UDim2.new(1, 0, 0, 18), UDim2.new(0, 0, 0, 0), C.txt3, 9, "GothamBold", "Left") s.LayoutOrder = nextOrder()
    else
      local n = m.name local b = Instance.new("TextButton") b.Size = UDim2.new(1, 0, 0, 32);
      b.LayoutOrder = nextOrder() b.BackgroundTransparency = 1;
      b.BorderSizePixel = 0 bind(b, "BackgroundColor3", "darkBlue") b.Text = n;
      b.TextSize = 12;
      b.Font = Enum.Font.GothamMedium;
      b.TextColor3 = C.txt2 b.TextXAlignment = Enum.TextXAlignment.Left;
      b.AutoButtonColor = false b.ZIndex = 18;
      b.Parent = sbScroll corner(b, 10) local pad = Instance.new("UIPadding");
      pad.PaddingLeft = UDim.new(0, 14);
      pad.Parent = b b.MouseButton1Click:Connect(function() setTab(n)
    end
    ) tabBtns[n] = b
  end
end
-- HOME
 do
  local f = makeRow(pages.Home, 60) lbl(f, "ALEX STUDIO", UDim2.new(1,  - 28, 0, 22), UDim2.new(0, 14, 0, 8), C.txt0, 16, "GothamBold", "Left") local sub = lbl(f, "RBXM / RBXL Importer  " .. VERSION, UDim2.new(1,  - 28, 0, 14), UDim2.new(0, 14, 0, 34), C.accent, 10, "GothamMedium", "Left") bind(sub, "TextColor3", "accent")
end
local execName = "Unknown" pcall(function() if identifyexecutor then
  execName = tostring((identifyexecutor()))
end
end
) infoRow(pages.Home, "Executor", execName) infoRow(pages.Home, "Place ID", tostring(game.PlaceId)) local _, homeFilesV = infoRow(pages.Home, "Files Found", "0") local _, homeLoadedV = infoRow(pages.Home, "Imported (sesi ini)", "0") local _, homeFavV = infoRow(pages.Home, "Favorites", tostring(countFavs())) refreshStats = function() homeFilesV.Text = tostring(#allFiles) homeLoadedV.Text = tostring(totalLoaded) homeFavV.Text = tostring(countFavs())
end
openHooks.Home = function() refreshStats()
end
-- SCAN
local scanRow = makeRow(pages.Scan, 58) local scanTitle = lbl(scanRow, "Scan Files", UDim2.new(1,  - 50, 0, 18), UDim2.new(0, 14, 0, 10), C.txt0, 13, "GothamBold", "Left") lbl(scanRow, "Cari file .rbxm / .rbxl di workspace executor", UDim2.new(1,  - 50, 0, 14), UDim2.new(0, 14, 0, 31), C.txt2, 10, "Gotham", "Left") do
  local a = lbl(scanRow, ">", UDim2.new(0, 24, 1, 0), UDim2.new(1,  - 30, 0, 0), C.accent, 16, "GothamBold", "Center") bind(a, "TextColor3", "accent")
end
local scanBtn = mkBtn(scanRow, "", UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0), 1, C.txt0, 11) corner(scanBtn, 14) local progContainer = makeRow(pages.Scan, 92) local progText = lbl(progContainer, "READY", UDim2.new(1,  - 28, 0, 16), UDim2.new(0, 14, 0, 10), C.txt1, 12, "GothamBold", "Left") local progBarBg = Instance.new("Frame") progBarBg.Size = UDim2.new(1,  - 28, 0, 10);
progBarBg.Position = UDim2.new(0, 14, 0, 34) solid(progBarBg, "bg0");
progBarBg.ZIndex = 18;
progBarBg.Parent = progContainer corner(progBarBg, 5);
stroke(progBarBg, 1) local progBarFill = Instance.new("Frame") progBarFill.Size = UDim2.new(0, 0, 1, 0) progBarFill.BackgroundColor3 = C.white;
progBarFill.BorderSizePixel = 0 progBarFill.ZIndex = 19;
progBarFill.Parent = progBarBg corner(progBarFill, 5) local progGrad = Instance.new("UIGradient") progGrad.Color = ColorSequence.new(C.darkBlue, C.accent);
progGrad.Parent = progBarFill local progPercent = lbl(progContainer, "0%", UDim2.new(1,  - 28, 0, 12), UDim2.new(0, 14, 0, 50), C.txt2, 10, "GothamBold", "Right") local infoBar = Instance.new("Frame") infoBar.Size = UDim2.new(1,  - 28, 0, 16);
infoBar.Position = UDim2.new(0, 14, 0, 68) infoBar.BackgroundTransparency = 1;
infoBar.ZIndex = 18;
infoBar.Parent = progContainer local filesInfo = lbl(infoBar, "FILES 0", UDim2.new(0, 80, 1, 0), UDim2.new(0, 0, 0, 0), C.txt2, 10, "GothamBold", "Left") local loadedInfo = lbl(infoBar, "LOADED 0", UDim2.new(0, 90, 1, 0), UDim2.new(0, 90, 0, 0), C.txt2, 10, "GothamBold", "Left") local statusInfo = lbl(infoBar, "IDLE", UDim2.new(0, 80, 1, 0), UDim2.new(1,  - 80, 0, 0), C.txt3, 10, "GothamBold", "Right")-- LIBRARY
local leftSearchRow = Instance.new("Frame") leftSearchRow.Size = UDim2.new(1, 0, 0, 34);
leftSearchRow.Position = UDim2.new(0, 0, 0, 0) solid(leftSearchRow, "bg2");
leftSearchRow.ZIndex = 17;
leftSearchRow.Parent = pages.Library corner(leftSearchRow, 14);
local searchStroke = stroke(leftSearchRow, 1.2) local leftSearchInput = Instance.new("TextBox") leftSearchInput.Size = UDim2.new(1,  - 24, 1, 0);
leftSearchInput.Position = UDim2.new(0, 14, 0, 0) leftSearchInput.BackgroundTransparency = 1;
leftSearchInput.Text = "" leftSearchInput.PlaceholderText = "Search files..." leftSearchInput.PlaceholderColor3 = C.txt3 leftSearchInput.TextColor3 = C.txt0;
leftSearchInput.Font = Enum.Font.Gotham leftSearchInput.TextSize = 11;
leftSearchInput.TextXAlignment = Enum.TextXAlignment.Left leftSearchInput.ClearTextOnFocus = false;
leftSearchInput.ZIndex = 18;
leftSearchInput.Parent = leftSearchRow leftSearchInput.Focused:Connect(function() TweenService:Create(searchStroke, TweenInfo.new(0.2),  {
  Thickness = 2.5
}):Play()
end
) leftSearchInput.FocusLost:Connect(function() TweenService:Create(searchStroke, TweenInfo.new(0.2),  {
  Thickness = 1.2
}):Play()
end
) local leftFileScroll = Instance.new("ScrollingFrame") leftFileScroll.Size = UDim2.new(1, 0, 1,  - 42);
leftFileScroll.Position = UDim2.new(0, 0, 0, 42) leftFileScroll.BackgroundTransparency = 1;
leftFileScroll.BorderSizePixel = 0 leftFileScroll.ScrollBarThickness = 3;
bind(leftFileScroll, "ScrollBarImageColor3", "accent") leftFileScroll.ScrollBarImageTransparency = 0.2 leftFileScroll.CanvasSize = UDim2.new(0, 0, 0, 0);
leftFileScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y leftFileScroll.ZIndex = 17;
leftFileScroll.Parent = pages.Library local leftFileLayout = Instance.new("UIListLayout") leftFileLayout.Padding = UDim.new(0, 6);
leftFileLayout.SortOrder = Enum.SortOrder.LayoutOrder leftFileLayout.Parent = leftFileScroll local leftFilePad = Instance.new("UIPadding") leftFilePad.PaddingLeft = UDim.new(0, 2);
leftFilePad.PaddingRight = UDim.new(0, 7) leftFilePad.PaddingTop = UDim.new(0, 2);
leftFilePad.PaddingBottom = UDim.new(0, 4) leftFilePad.Parent = leftFileScroll local function makeEmptyLbl(parent, text) local e = Instance.new("TextLabel") e.Size = UDim2.new(1, 0, 0, 70);
e.LayoutOrder = 0 e.BackgroundTransparency = 1;
e.Text = text e.TextColor3 = C.txt3;
e.Font = Enum.Font.Gotham e.TextSize = 11;
e.TextWrapped = true e.TextXAlignment = Enum.TextXAlignment.Center;
e.TextYAlignment = Enum.TextYAlignment.Center e.ZIndex = 18;
e.Parent = parent return e
end
local leftEmptyLbl = makeEmptyLbl(leftFileScroll, "Belum ada file.\nBuka menu Scan lalu tekan Scan Files.") local favEmpty = makeEmptyLbl(pages.Favorites, "Belum ada favorit.\nTekan SAVE pada file di Library.") local allFileCards =  {
};
local favCards =  {
} local function buildFileCard(fileInfo, parent, registry, emptyLbl) emptyLbl.Visible = false local row = Instance.new("Frame") row.Size = UDim2.new(1, 0, 0, 50);
solid(row, "bg2");
row.LayoutOrder = nextOrder() row.ZIndex = 18;
row.Parent = parent corner(row, 14);
local rowStroke = stroke(row, 1.2) local entry =  {
  fileInfo = fileInfo, row = row
} table.insert(registry, entry) addHoverC(row, "bg2", "bg3") row.MouseEnter:Connect(function() TweenService:Create(rowStroke, TweenInfo.new(0.15),  {
  Thickness = 2.2
}):Play()
end
) row.MouseLeave:Connect(function() TweenService:Create(rowStroke, TweenInfo.new(0.15),  {
  Thickness = 1.2
}):Play()
end
) local badge = Instance.new("Frame") badge.Size = UDim2.new(0, 40, 0, 20);
badge.Position = UDim2.new(0, 10, 0.5,  - 10) solid(badge, "bg0");
badge.ZIndex = 19;
badge.Parent = row corner(badge, 8);
stroke(badge, 1) local badgeLbl = Instance.new("TextLabel") badgeLbl.Size = UDim2.new(1, 0, 1, 0);
badgeLbl.BackgroundTransparency = 1 badgeLbl.Text = fileInfo.ftype;
badgeLbl.Font = Enum.Font.GothamBold;
badgeLbl.TextSize = 9 badgeLbl.ZIndex = 20;
badgeLbl.Parent = badge if fileInfo.ftype == "RBXL" then
  badgeLbl.TextColor3 = C.accent2
  else
    bind(badgeLbl, "TextColor3", "accent")
  end
  local nameLbl = Instance.new("TextLabel") nameLbl.Size = UDim2.new(1,  - 184, 0, 16);
  nameLbl.Position = UDim2.new(0, 58, 0, 9) nameLbl.BackgroundTransparency = 1;
  nameLbl.Text = fileInfo.name nameLbl.TextColor3 = C.txt0;
  nameLbl.Font = Enum.Font.GothamBold nameLbl.TextSize = 11;
  nameLbl.TextXAlignment = Enum.TextXAlignment.Left nameLbl.TextTruncate = Enum.TextTruncate.AtEnd;
  nameLbl.ZIndex = 19;
  nameLbl.Parent = row local pathLbl = Instance.new("TextLabel") pathLbl.Size = UDim2.new(1,  - 184, 0, 12);
  pathLbl.Position = UDim2.new(0, 58, 0, 27) pathLbl.BackgroundTransparency = 1;
  pathLbl.Text = fileInfo.path pathLbl.TextColor3 = C.txt3;
  pathLbl.Font = Enum.Font.Gotham pathLbl.TextSize = 9;
  pathLbl.TextXAlignment = Enum.TextXAlignment.Left pathLbl.TextTruncate = Enum.TextTruncate.AtEnd;
  pathLbl.ZIndex = 19;
  pathLbl.Parent = row local favBtn = mkBtn(row, "SAVE", UDim2.new(0, 42, 0, 26), UDim2.new(1,  - 124, 0.5,  - 13), 0, C.txt2, 8) favBtn.Font = Enum.Font.GothamBold corner(favBtn, 13);
  stroke(favBtn, 1) local function setFavLook() local on = favorites[fileInfo.path] == true favBtn.Text = on and "SAVED" or "SAVE" favBtn.BackgroundColor3 = on and C.darkBlueH or C.bg0 favBtn.TextColor3 = on and C.white or C.txt2
end
entry.setFav = setFavLook setFavLook() favBtn.MouseButton1Click:Connect(function() if favorites[fileInfo.path] then
  favorites[fileInfo.path] = nil showToast("Dihapus dari Favorites", C.warn)
  else
    favorites[fileInfo.path] = true showToast("Disimpan ke Favorites", C.ok)
  end
  saveFavorites() for _, e in ipairs(allFileCards) do
    if e.setFav then
      e.setFav()
    end
  end
  setFavLook() refreshStats() if parent == pages.Favorites then
    refreshFavs()
  end
end
) local selBtn = mkBtn(row, "IMPORT", UDim2.new(0, 66, 0, 26), UDim2.new(1,  - 74, 0.5,  - 13), 0, C.txt0, 9) selBtn.Font = Enum.Font.GothamBold bind(selBtn, "BackgroundColor3", "darkBlue") corner(selBtn, 13);
stroke(selBtn, 1.2) addHoverC(selBtn, "darkBlue", "darkBlueH") selBtn.MouseButton1Click:Connect(function() if selBtn.Text == "LOADING..." then
  return
end
selBtn.Text = "LOADING...";
selBtn.TextColor3 = C.txt2 statusInfo.Text = "IMPORTING";
statusInfo.TextColor3 = C.warn task.spawn(function() local ok, msg = loadFile(fileInfo) addHistory(fileInfo.name, ok, msg) if ok then
  selBtn.Text = "DONE";
  selBtn.TextColor3 = C.white selBtn.BackgroundColor3 = Color3.fromRGB(30, 100, 70) totalLoaded = totalLoaded + 1 loadedInfo.Text = "LOADED " .. totalLoaded statusInfo.Text = "OK";
  statusInfo.TextColor3 = C.ok showToast("Berhasil: " .. fileInfo.name, C.ok) refreshStats() if autoClose then
    task.delay(0.8, function() togglePanel(false)
  end
  )
end
else
  selBtn.Text = "FAIL";
  selBtn.TextColor3 = C.err selBtn.BackgroundColor3 = Color3.fromRGB(70, 20, 20) statusInfo.Text = "FAILED";
  statusInfo.TextColor3 = C.err showToast("Gagal: " .. tostring(msg), C.err)
end
task.wait(1.5) selBtn.Text = "IMPORT";
selBtn.TextColor3 = C.txt0 selBtn.BackgroundColor3 = C.darkBlue
end
)
end
)
end
refreshFavs = function() for _, c in ipairs(pages.Favorites:GetChildren()) do
  if c:IsA("Frame") then
    c:Destroy()
  end
end
favCards =  {
} local list =  {
} for p in pairs(favorites) do
  table.insert(list, p)
end
table.sort(list) for _, p in ipairs(list) do
  local name = getFileName(p) buildFileCard( {
    name = name, path = p, ftype = getFileType(name) or "RBXM", folder = ""
  }, pages.Favorites, favCards, favEmpty)
end
favEmpty.Visible = (#list == 0)
end
openHooks.Favorites = function() refreshFavs()
end
local function filterCards(query) query = query:lower():gsub("^%s*", ""):gsub("%s*$", "") local anyVisible = false for _, entry in ipairs(allFileCards) do
  local n = entry.fileInfo.name:lower();
  local p = entry.fileInfo.path:lower() local vis = query == "" or n:find(query, 1, true) or p:find(query, 1, true) entry.row.Visible = vis and true or false;
  if vis then
    anyVisible = true
  end
end
leftEmptyLbl.Visible = not anyVisible
end
leftSearchInput:GetPropertyChangedSignal("Text"):Connect(function() filterCards(leftSearchInput.Text)
end
)-- FOLDERS
local folderVals =  {
} for _, p in ipairs(SCAN_PATHS) do
  local _, v = infoRow(pages.Folders, p == "" and "(root)" or p, "-", C.txt2) table.insert(folderVals,  {
    path = p, lbl = v
  })
end
openHooks.Folders = function() for _, e in ipairs(folderVals) do
  local ok = safeListFiles(e.path) ~= nil e.lbl.Text = ok and "ACCESSIBLE" or "N/A" e.lbl.TextColor3 = ok and C.ok or C.txt3
end
end
-- DIAGNOSTICS
 do
  local checks =  {
     {
      "readfile", typeof(readfile) == "function"
    },  {
      "writefile", typeof(writefile) == "function"
    },  {
      "listfiles", typeof(listfiles) == "function"
    },  {
      "getcustomasset", typeof(getcustomasset) == "function"
    },  {
      "hookfunction", typeof(hookfunction) == "function"
    },  {
      "hookmetamethod", typeof(hookmetamethod) == "function"
    },  {
      "getrenv", typeof(getrenv) == "function"
    },  {
      "checkcaller", typeof(checkcaller) == "function"
    },  {
      "setclipboard", typeof(setclipboard) == "function"
    },  {
      "loadstring", typeof(loadstring) == "function"
    },  {
      "Studio Lite (ServerFunctions)", serverFuncs ~= nil
    },
  } for _, c in ipairs(checks) do
    infoRow(pages.Diagnostics, c[1], c[2] and "YES" or "NO", c[2] and C.ok or C.err)
  end
end
-- TOOLS
actionRow(pages.Tools, "Copy Place ID", "Salin Place ID ke clipboard", function() if copyToClipboard(tostring(game.PlaceId)) then
  showToast("Place ID disalin", C.ok)
  else
    showToast("Clipboard tidak didukung", C.err)
  end
end
) actionRow(pages.Tools, "Copy Job ID", "Salin Job ID server ke clipboard", function() if copyToClipboard(tostring(game.JobId)) then
  showToast("Job ID disalin", C.ok)
  else
    showToast("Clipboard tidak didukung", C.err)
  end
end
) actionRow(pages.Tools, "Rejoin Server", "Masuk ulang ke server ini", function() showToast("Rejoining...", C.warn) pcall(function() if#Players:GetPlayers() <= 1 then
  LocalPlayer:Kick("\nRejoining...") task.wait() TeleportService:Teleport(game.PlaceId, LocalPlayer)
  else
    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
  end
end
)
end
) actionRow(pages.Tools, "Clear Source Cache", "Kosongkan cache source script hasil import", function() local n = 0 for k in pairs(_G.MA_IMPORTER_SOURCES) do
  _G.MA_IMPORTER_SOURCES[k] = nil;
  n = n + 1
end
showToast("Cache dibersihkan (" .. n .. ")", C.ok)
end
) actionRow(pages.Tools, "Reset Panel Position", "Kembalikan panel ke tengah layar", function() Panel.Position = UDim2.new(0.5, 0, 0.5,  - H / 2) showToast("Posisi panel direset", C.ok)
end
) actionRow(pages.Tools, "Destroy GUI", "Hapus GUI dan hentikan animasi", function() pcall(function() if _G.ALEXSTUDIO_SHIMMER_CONN then
  _G.ALEXSTUDIO_SHIMMER_CONN:Disconnect()
end
end
) pcall(function() for _, s in ipairs(SoundService:GetChildren()) do
  if s:IsA("Sound") and s.Name == "ALEXSTUDIO_Music" then
    s:Destroy()
  end
end
end
) ScreenGui:Destroy()
end
)-- ===============================
--   PAGE: MUSIC
-- ===============================
local MUSIC_LIST =  {
   {
    "DJ Drop No Lie", "97212310868241"
  },  {
    "DJ Boxing On The Star", "139049085515888"
  },  {
    "DJ Drop The Bass", "109749726405984"
  },  {
    "DJ Propaganda", "135356574120184"
  },  {
    "DJ Party People", "83777453179914"
  },  {
    "DJ Shake That", "109184193897016"
  },  {
    "DJ Wake Up", "116358628732093"
  },  {
    "DJ Boomerang", "109207664651325"
  },  {
    "DJ Party Song", "95158960995959"
  },  {
    "DJ Low Track", "94197925697408"
  },  {
    "DJ Crazy Dope", "110936152657534"
  },  {
    "DJ Phut Hon", "85427648559465"
  },  {
    "DJ Baile Funk 10", "71524249419499"
  },  {
    "DJ Madu Dan Garam", "74810971700392"
  },  {
    "DJ Sound Horeg Prindavan", "108298274142964"
  },  {
    "DJ India", "75732729256441"
  },  {
    "DJ Sayang Culik Aku Dong", "127620210026197"
  },  {
    "DJ Khalayan Tingkat Tinggi", "85857435480264"
  },  {
    "DJ Jamilah Aisyah", "116255319981650"
  },  {
    "DJ Tabole Bale", "104207837699519"
  },  {
    "DJ Coba Coba", "77533933904801"
  },  {
    "DJ Mejikuhibinui", "84272432192031"
  },  {
    "DJ Party Shaker", "118390472006859"
  },  {
    "DJ Lu Mampu Ga Bos", "90145710334449"
  },  {
    "DJ Jika Tidak Hari Ini", "96077163288111"
  },  {
    "DJ Pusing Palak Barbie", "16662832435"
  },  {
    "DJ Galaxy", "109025172796477"
  },  {
    "DJ Wale Babu", "112443233864493"
  },  {
    "DJ Kangen Banget", "106291412410472"
  },  {
    "DJ Mati Aku Dikejar Cinta", "99275097706406"
  },  {
    "DJ Pargoy Cenat Cenut", "111530724718992"
  },  {
    "DJ Funkot Stesu Stesu", "105935548669522"
  },  {
    "DJ Funkot Velocity", "127548536837903"
  },  {
    "DJ Mantap Mantap", "76319653516761"
  },  {
    "DJ Lupa Lupa Ingat", "104291477079374"
  },  {
    "DJ Turn The Music", "1844008189"
  },  {
    "DJ Fiesta", "73257575772632"
  },  {
    "DJ Mexico King", "101608805472261"
  },  {
    "DJ Ee Ee Kenceng Banget", "101419525809543"
  },  {
    "DJ Black Hole", "117574079633196"
  },  {
    "LZEN - Million Stars Stadium", "71026986293665"
  },  {
    "LZEN - I Close My Eyes", "118946667355787"
  },  {
    "LZEN - Red Eyes V1", "113593609443956"
  },  {
    "LZEN - Chinese R&B Mix", "113593609443956"
  },  {
    "LZEN - Hiphop V2", "95902344232769"
  },  {
    "LZEN - Bopex", "123022794586021"
  },  {
    "LZEN - The Awakening Lights", "71525240256488"
  },  {
    "DJ Berita", "70401088482074"
  },
} local currentSound, currentMusicRow = nil, nil local musicVolume = 0.5 local musicLoop = true local function stopCurrentMusic() if currentSound then
  pcall(function() currentSound:Stop() currentSound:Destroy()
end
) currentSound = nil
end
if currentMusicRow and currentMusicRow.setPlaying then
  pcall(function() currentMusicRow.setPlaying(false)
end
)
end
currentMusicRow = nil
end
local function playMusic(id, name, rowObj) stopCurrentMusic() local sound = Instance.new("Sound") sound.SoundId = "rbxassetid://" .. tostring(id) sound.Volume = musicVolume sound.Looped = musicLoop sound.Name = "ALEXSTUDIO_Music" sound.Parent = SoundService pcall(function() sound:Play()
end
) currentSound = sound currentMusicRow = rowObj if rowObj and rowObj.setPlaying then
  rowObj.setPlaying(true)
end
showToast("Playing: " .. name, C.ok)
end
 do
  local f = makeRow(pages.Music, 60) lbl(f, "Music Player", UDim2.new(1,  - 28, 0, 22), UDim2.new(0, 14, 0, 8), C.txt0, 16, "GothamBold", "Left") local s = lbl(f, #MUSIC_LIST .. " lagu DJ siap diputar", UDim2.new(1,  - 28, 0, 14), UDim2.new(0, 14, 0, 34), C.accent, 10, "GothamMedium", "Left") bind(s, "TextColor3", "accent")
end
 do
  local f = makeRow(pages.Music, 56) lbl(f, "Volume", UDim2.new(0, 80, 0, 18), UDim2.new(0, 14, 0, 9), C.txt0, 13, "GothamBold", "Left") lbl(f, "Geser untuk atur volume", UDim2.new(0, 240, 0, 14), UDim2.new(0, 14, 0, 30), C.txt2, 10, "Gotham", "Left") local volDisplay = lbl(f, "50%", UDim2.new(0, 52, 0, 18), UDim2.new(1,  - 66, 0, 19), C.accent, 12, "GothamBold", "Right") bind(volDisplay, "TextColor3", "accent") local volBar = Instance.new("Frame") volBar.Size = UDim2.new(1,  - 160, 0, 10);
  volBar.Position = UDim2.new(0, 100, 0.5,  - 5) solid(volBar, "bg0");
  volBar.ZIndex = 18;
  volBar.Parent = f corner(volBar, 5);
  stroke(volBar, 1) local volFill = Instance.new("Frame") volFill.Size = UDim2.new(0.5, 0, 1, 0) volFill.BackgroundColor3 = C.white;
  volFill.BorderSizePixel = 0 volFill.ZIndex = 19;
  volFill.Parent = volBar corner(volFill, 5) local vg = Instance.new("UIGradient") vg.Color = ColorSequence.new(C.darkBlue, C.accent);
  vg.Parent = volFill local volHit = Instance.new("TextButton") volHit.Size = UDim2.new(1, 0, 1, 4);
  volHit.Position = UDim2.new(0, 0, 0,  - 2) volHit.BackgroundTransparency = 1;
  volHit.Text = "" volHit.ZIndex = 21;
  volHit.Parent = volBar local dragging = false local function setVolFromMouse() local m = UserInputService:GetMouseLocation() local rel = (m.X - volBar.AbsolutePosition.X) / math.max(volBar.AbsoluteSize.X, 1) rel = math.clamp(rel, 0, 1) musicVolume = rel volFill.Size = UDim2.new(rel, 0, 1, 0) volDisplay.Text = math.floor(rel * 100) .. "%" if currentSound then
    currentSound.Volume = rel
  end
end
volHit.MouseButton1Down:Connect(function() dragging = true;
setVolFromMouse()
end
) UserInputService.InputChanged:Connect(function(i) if dragging and(i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
  setVolFromMouse()
end
end
) UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
  dragging = false
end
end
) table.insert(restyleHooks, function() vg.Color = ColorSequence.new(C.darkBlue, C.accent)
end
)
end
actionRow(pages.Music, "Stop Music", "Hentikan musik yang sedang diputar", function() stopCurrentMusic();
showToast("Music stopped", C.warn)
end
) settingRow(pages.Music, "Loop Music", "Putar musik secara berulang otomatis", true, function(v) musicLoop = v if currentSound then
  currentSound.Looped = v
end
end
) for _, entry in ipairs(MUSIC_LIST) do
  local name, id = entry[1], entry[2] local f = makeRow(pages.Music, 48) lbl(f, name, UDim2.new(1,  - 100, 0, 16), UDim2.new(0, 14, 0, 6), C.txt0, 11, "GothamBold", "Left") lbl(f, "ID: " .. id, UDim2.new(1,  - 100, 0, 14), UDim2.new(0, 14, 0, 25), C.txt3, 9, "Gotham", "Left") local playBtn = mkBtn(f, "PLAY", UDim2.new(0, 74, 0, 26), UDim2.new(1,  - 82, 0.5,  - 13), 0, C.txt0, 10) playBtn.Font = Enum.Font.GothamBold bind(playBtn, "BackgroundColor3", "darkBlue") corner(playBtn, 13);
  stroke(playBtn, 1.2) addHoverC(playBtn, "darkBlue", "darkBlueH") local rowObj =  {
  } rowObj.setPlaying = function(isPlaying) if isPlaying then
    playBtn.Text = "STOP";
    playBtn.BackgroundColor3 = Color3.fromRGB(150, 50, 50)
    else
      playBtn.Text = "PLAY";
      playBtn.BackgroundColor3 = C.darkBlue
    end
  end
  playBtn.MouseButton1Click:Connect(function() if currentMusicRow == rowObj then
    stopCurrentMusic();
    showToast("Music stopped", C.warn)
    else
      playMusic(id, name, rowObj)
    end
  end
  )
end
-- ===============================
--   PAGE: AI ASSISTANT (v2 - Full Copy + Smart Response)
-- ===============================
do
local AI =  {
  chatRows =  {
  }, maxHistory = 60, lastTopic = nil,
}-- KNOWLEDGE BASE dengan skor keyword
local AI_KB =  {
  -- === COMMANDS ===
   {
    kw =  {
      "scan", "cari file", "scan file"
    }, prio = 10, ans = function() setTab("Scan");
    task.spawn(doScan);
    return "🔍 Scan dimulai! Aku cari file RBXM/RBXL di workspace."
  end
},  {
  kw =  {
    "home", "beranda"
  }, prio = 8, ans = function() setTab("Home");
  return "🏠 Pindah ke Home."
end
},  {
  kw =  {
    "library", "daftar file", "buka library"
  }, prio = 8, ans = function() setTab("Library");
  return "📚 Buka Library. Tekan IMPORT untuk load file."
end
},  {
  kw =  {
    "music", "musik", "lagu", "buka music"
  }, prio = 8, ans = function() setTab("Music");
  return "🎵 Buka Music Player. Ada 48 lagu DJ!"
end
},  {
  kw =  {
    "theme", "tema", "warna", "ganti warna"
  }, prio = 8, ans = function() setTab("Colors");
  return "🎨 Buka menu Colors untuk ganti UIStroke & GUI."
end
},  {
  kw =  {
    "tools", "tool", "alat"
  }, prio = 8, ans = function() setTab("Tools");
  return "🔧 Buka Tools."
end
},  {
  kw =  {
    "stop", "matikan musik", "stop musik"
  }, prio = 10, ans = function() if stopCurrentMusic then
    stopCurrentMusic()
  end
  ;
  return "⏹️ Musik dimatikan."
end
},  {
  kw =  {
    "stats", "statistik", "info"
  }, prio = 9, ans = function() return string.format("📊 Stats:\n• Files: %d\n• Imported: %d\n• Favorites: %d\n• Lagu DJ: %d", #allFiles, totalLoaded, countFavs(), #(MUSIC_LIST or {
  }))
end
}, -- === GREETINGS ===
 {
  kw =  {
    "hi", "hai", "halo", "hello", "hei"
  }, prio = 3, ans = function() local h = tonumber(os.date("%H")) or 12 local g = (h<11 and "pagi" or h<15 and "siang" or h<19 and "sore" or "malam") return "👋 Selamat " .. g .. "! Aku ALEX STUDIO Assistant. Ketik /help untuk lihat perintah."
end
},  {
  kw =  {
    "terima kasih", "thanks", "thx", "makasih", "tq"
  }, prio = 3, ans = function() return "😊 Sama-sama! Senang bisa bantu."
end
},  {
  kw =  {
    "siapa kamu", "kamu siapa", "nama kamu"
  }, prio = 5, ans = function() return "🤖 Aku ALEX STUDIO Assistant — asisten lokal di ALEX STUDIO Importer.\nBisa bantu: scan, import, musik, theme, dan troubleshooting."
end
}, -- === MUSIC RECOMMENDATIONS ===
 {
  kw =  {
    "semangat", "energik", "hype", "party", "pesta", "dansa"
  }, prio = 5, ans = function() return "🎉 Party vibes:\n• DJ Party People\n• DJ Party Shaker\n• DJ Drop The Bass\n• DJ Fiesta\n• DJ Boxing On The Star"
end
},  {
  kw =  {
    "santai", "chill", "relax", "tenang"
  }, prio = 5, ans = function() return "😌 Chill vibes:\n• LZEN - I Close My Eyes\n• LZEN - Chinese R&B Mix\n• LZEN - The Awakening Lights"
end
},  {
  kw =  {
    "sedih", "galau", "patah hati", "mellow"
  }, prio = 5, ans = function() return "💔 Galau vibes:\n• DJ Kangen Banget\n• DJ Mati Aku Dikejar Cinta\n• LZEN - I Close My Eyes"
end
},  {
  kw =  {
    "india", "bollywood"
  }, prio = 5, ans = function() return "🪔 India:\n• DJ India\n• DJ Wale Babu\n• DJ Propaganda"
end
},  {
  kw =  {
    "funkot"
  }, prio = 5, ans = function() return "🎛️ Funkot:\n• DJ Funkot Stesu Stesu\n• DJ Funkot Velocity\n• DJ Pusing Palak Barbie"
end
},  {
  kw =  {
    "lzen"
  }, prio = 5, ans = function() return "🎼 LZEN tracks:\n• Million Stars Stadium\n• I Close My Eyes\n• Bopex\n• The Awakening Lights\n• Hiphop V2"
end
},  {
  kw =  {
    "rekomendasi", "saran", "pilih lagu", "lagu apa", "lagu bagus", "lagu enak"
  }, prio = 4, ans = function() return "🎵 Top picks:\n• DJ Phut Hon\n• DJ Baile Funk 10\n• DJ Mejikuhibinui\n• LZEN - Bopex\n• DJ Black Hole"
end
},  {
  kw =  {
    "berapa lagu", "jumlah lagu", "total lagu"
  }, prio = 5, ans = function() return "🎵 Ada " .. #(MUSIC_LIST or {
  }) .. " lagu DJ siap diputar!"
end
}, -- === HELP / HOW-TO ===
 {
  kw =  {
    "cara import", "gimana import", "gagal import", "import gagal", "gimana cara pakai"
  }, prio = 7, ans = function() return "📖 Cara import:\n1. Taruh file .rbxm/.rbxl di workspace Delta\n2. Menu Scan → Scan Files\n3. Menu Library → tekan IMPORT\n4. Kalau gagal, cek Diagnostics & Folders"
end
},  {
  kw =  {
    "cara pakai", "tutorial", "panduan", "how to"
  }, prio = 6, ans = function() return "📚 Panduan:\n• Scan — cari file\n• Library — import\n• Music — putar lagu\n• Colors — ganti warna\n• Tools — rejoin, copy ID\n• Diagnostics — cek executor"
end
},  {
  kw =  {
    "favorit", "favorites", "simpan"
  }, prio = 5, ans = function() return "⭐ Tekan SAVE di file (menu Library) untuk simpan ke Favorites."
end
},  {
  kw =  {
    "tidak bisa", "error", "gagal", "bermasalah"
  }, prio = 5, ans = function() return "🔧 Troubleshooting:\n1. Cek Diagnostics — pastikan readfile & getcustomasset OK\n2. Cek Folders — apakah workspace bisa diakses\n3. Coba restart Delta\n4. Cek ukuran file (maks ~10MB)"
end
}, -- === SYSTEM INFO ===
 {
  kw =  {
    "version", "versi", "v26"
  }, prio = 5, ans = function() return "📦 ALEX STUDIO " .. VERSION .. " — Music Player + AI Assistant."
end
},  {
  kw =  {
    "place id", "placeid"
  }, prio = 5, ans = function() return "🌍 Place ID: " .. tostring(game.PlaceId)
end
},  {
  kw =  {
    "executor", "delta", "executor apa"
  }, prio = 5, ans = function() return "⚙️ Executor: " .. (execName or "Unknown")
end
},  {
  kw =  {
    "berapa file", "jumlah file"
  }, prio = 5, ans = function() return "📁 Ada " .. #allFiles .. " file ditemukan (scan dulu kalau kosong)."
end
},  {
  kw =  {
    "berapa imported", "file yang sudah di import"
  }, prio = 5, ans = function() return "✅ Sudah import " .. totalLoaded .. " file di sesi ini."
end
}, -- === COPY FEATURE ===
 {
  kw =  {
    "copy", "salin", "klik untuk copy"
  }, prio = 6, ans = function() return "📋 Cara copy:\n• Klik bubble chat → teks otomatis tersalin\n• Atau tekan tombol 📋 di bubble\n• Notifikasi akan muncul kalau berhasil"
end
}, -- === HELP ===
 {
  kw =  {
    "/help", "perintah", "command", "bisa apa", "fitur"
  }, prio = 9, ans = function() return "🎯 Perintah & fitur:\n\n📌 /scan — scan file\n🎵 /music — buka music\n🎨 /theme — ganti warna\n⏹ /stop — stop musik\n📊 /stats — statistik\n📋 /help — bantuan\n\nAtau tanya bebas soal importer, musik, dll!"
end
},
}-- Normalisasi teks
local function normalize(s) s = tostring(s or ""):lower() s = s:gsub("^%s+", ""):gsub("%s+$", "") s = s:gsub("[%p]+", " ")-- buang tanda baca
s = s:gsub("%s+", " ") return s
end
-- Hitung skor matching
local function matchScore(text, kw) text = normalize(text) kw = normalize(kw) if kw == "" then
  return 0
end
-- Exact match
if text == kw then
  return 100
end
-- Whole word contains
local pattern = "%f[%w]" .. kw:gsub("%s+", "%%s+") .. "%f[%W]" if text:find(pattern) then
  return 80
end
-- Simple find
if text:find(kw, 1, true) then
  return 50
end
-- Token match
local tokens =  {
} for word in kw:gmatch("%S+") do
  tokens[#tokens + 1] = word
end
local hits = 0 for _, w in ipairs(tokens) do
  if text:find(w, 1, true) then
    hits = hits + 1
  end
end
if hits>0 and#tokens>0 then
  return math.floor((hits / #tokens) * 40)
end
return 0
end
-- Cari jawaban terbaik
local function aiRespond(input) local text = normalize(input) if text == "" then
  return "Ketik sesuatu dulu ya 😊"
end
local best, bestScore = nil, 0 for _, entry in ipairs(AI_KB) do
  for _, kw in ipairs(entry.kw) do
    local score = matchScore(text, kw) + (entry.prio or 1) * 2 if score>bestScore then
      best, bestScore = entry, score
    end
  end
end
if best and bestScore >= 15 then
  local ok, res = pcall(best.ans) if ok and res then
    return res
  end
end
-- Coba hitung matematika sederhana
local a, op, b = text:match("(%d+)%s*([%+%-%*/x])%s*(%d+)") if a and op and b then
  a, b = tonumber(a), tonumber(b) if op == "+" then
    return "🧮 " .. a .. " + " .. b .. " = " .. (a + b)
  end
  if op == "-" then
    return "🧮 " .. a .. " - " .. b .. " = " .. (a - b)
  end
  if op == "*" or op == "x" then
    return "🧮 " .. a .. " × " .. b .. " = " .. (a * b)
  end
  if op == "/" and b ~= 0 then
    return "🧮 " .. a .. " ÷ " .. b .. " = " .. string.format("%.2f", a / b)
  end
end
-- Fallback
local fallbacks =  {
  "🤔 Hmm, aku belum paham. Coba ketik /help.", "❓ Coba tanya dengan kata lain, atau ketik /help.", "💡 Aku masih belajar! Coba: scan, music, theme, atau stats.", "🔍 Coba tanya soal: scan file, musik DJ, ganti tema, atau troubleshooting.", "📖 Ketik /help untuk lihat semua perintah yang bisa aku lakukan.",
} return fallbacks[math.random(#fallbacks)]
end
-- Chat UI
local aiChatScroll = Instance.new("ScrollingFrame") aiChatScroll.Size = UDim2.new(1, 0, 1,  - 100);
aiChatScroll.Position = UDim2.new(0, 0, 0, 0) aiChatScroll.BackgroundTransparency = 1;
aiChatScroll.BorderSizePixel = 0 aiChatScroll.ScrollBarThickness = 3;
bind(aiChatScroll, "ScrollBarImageColor3", "accent") aiChatScroll.CanvasSize = UDim2.new(0, 0, 0, 0) aiChatScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y aiChatScroll.ScrollBarImageTransparency = 0.2 aiChatScroll.ZIndex = 17 aiChatScroll.Parent = pages.AI local aiChatLayout = Instance.new("UIListLayout") aiChatLayout.Padding = UDim.new(0, 6);
aiChatLayout.SortOrder = Enum.SortOrder.LayoutOrder aiChatLayout.Parent = aiChatScroll local aiChatPad = Instance.new("UIPadding") aiChatPad.PaddingLeft = UDim.new(0, 2);
aiChatPad.PaddingRight = UDim.new(0, 7) aiChatPad.PaddingTop = UDim.new(0, 4);
aiChatPad.PaddingBottom = UDim.new(0, 4) aiChatPad.Parent = aiChatScroll-- Copy helper untuk bubble
local function makeCopyBtn(parent, getText) local btn = Instance.new("TextButton") btn.Size = UDim2.new(0, 22, 0, 22);
btn.Position = UDim2.new(1,  - 26, 0, 4) btn.BackgroundColor3 = C.bg0;
btn.BackgroundTransparency = 0.2 btn.BorderSizePixel = 0;
btn.Text = "📋" btn.TextColor3 = C.txt2;
btn.Font = Enum.Font.GothamBold;
btn.TextSize = 11 btn.AutoButtonColor = false;
btn.ZIndex = 21;
btn.Parent = parent local cc = Instance.new("UICorner");
cc.CornerRadius = UDim.new(0, 8);
cc.Parent = btn local bb = Instance.new("UIStroke");
bb.Color = C.white;
bb.Thickness = 1;
bb.Transparency = 0.7;
bb.Parent = btn btn.MouseEnter:Connect(function() TweenService:Create(btn, TweenInfo.new(0.15),  {
  BackgroundColor3 = C.darkBlueH, TextColor3 = C.white
}):Play()
end
) btn.MouseLeave:Connect(function() TweenService:Create(btn, TweenInfo.new(0.15),  {
  BackgroundColor3 = C.bg0, TextColor3 = C.txt2
}):Play()
end
) btn.MouseButton1Click:Connect(function() local txt = getText() if copyToClipboard(txt) then
  btn.Text = "✓";
  btn.TextColor3 = C.ok showToast("Teks tersalin!", C.ok) task.delay(1.2, function() if btn and btn.Parent then
    btn.Text = "📋";
    btn.TextColor3 = C.txt2
  end
end
)
else
  showToast("Gagal copy — pakai tombol manual", C.err)
end
end
) return btn
end
-- Bubble chat dengan copy
local function addChatBubble(text, isUser) local bubble = Instance.new("Frame") bubble.Size = UDim2.new(0.88, 0, 0, 0) bubble.AutomaticSize = Enum.AutomaticSize.Y bubble.LayoutOrder = nextOrder() bubble.ZIndex = 18;
bubble.Parent = aiChatScroll bubble.AnchorPoint = isUser and Vector2.new(1, 0) or Vector2.new(0, 0) bubble.Position = isUser and UDim2.new(1, 0, 0, 0) or UDim2.new(0, 0, 0, 0) if isUser then
  bind(bubble, "BackgroundColor3", "darkBlue")
  else
    solid(bubble, "bg2")
  end
  corner(bubble, 12) stroke(bubble, 1) local pad = Instance.new("UIPadding") local padRight = isUser and 14 or 32 pad.PaddingLeft = UDim.new(0, 12);
  pad.PaddingRight = UDim.new(0, padRight) pad.PaddingTop = UDim.new(0, 8);
  pad.PaddingBottom = UDim.new(0, 8) pad.Parent = bubble local lblTxt = Instance.new("TextLabel") lblTxt.Size = UDim2.new(1, 0, 0, 0) lblTxt.AutomaticSize = Enum.AutomaticSize.Y lblTxt.BackgroundTransparency = 1 lblTxt.Text = text lblTxt.TextColor3 = isUser and C.white or C.txt0 lblTxt.Font = Enum.Font.Gotham;
  lblTxt.TextSize = 11 lblTxt.TextWrapped = true lblTxt.TextXAlignment = Enum.TextXAlignment.Left lblTxt.TextYAlignment = Enum.TextYAlignment.Top lblTxt.ZIndex = 19;
  lblTxt.Parent = bubble-- Copy button (AI bubble only)
  if not isUser then
    makeCopyBtn(bubble, function() return text
  end
  )
end
-- Click bubble → copy juga (kecuali klik tombol copy)
local clickBtn = Instance.new("TextButton") clickBtn.Size = UDim2.new(1, 0, 1, 0) clickBtn.BackgroundTransparency = 1 clickBtn.Text = "" clickBtn.ZIndex = 17 clickBtn.Parent = bubble clickBtn.MouseButton1Click:Connect(function() if copyToClipboard(text) then
  showToast("Teks tersalin!", C.ok)
end
end
) table.insert(AI.chatRows, bubble) if#AI.chatRows>AI.maxHistory then
  local old = table.remove(AI.chatRows, 1) if old then
    old:Destroy()
  end
end
task.wait() aiChatScroll.CanvasPosition = Vector2.new(0, aiChatScroll.AbsoluteCanvasSize.Y)
end
-- Input area
local aiInputBar = Instance.new("Frame") aiInputBar.Size = UDim2.new(1, 0, 0, 40);
aiInputBar.Position = UDim2.new(0, 0, 1,  - 92) solid(aiInputBar, "bg2");
aiInputBar.ZIndex = 17;
aiInputBar.Parent = pages.AI corner(aiInputBar, 14);
local aiInStroke = stroke(aiInputBar, 1.2) local aiInput = Instance.new("TextBox") aiInput.Size = UDim2.new(1,  - 100, 1, 0);
aiInput.Position = UDim2.new(0, 14, 0, 0) aiInput.BackgroundTransparency = 1;
aiInput.Text = "" aiInput.PlaceholderText = "Ketik pesan... (klik bubble untuk copy)" aiInput.PlaceholderColor3 = C.txt3 aiInput.TextColor3 = C.txt0;
aiInput.Font = Enum.Font.Gotham aiInput.TextSize = 11;
aiInput.TextXAlignment = Enum.TextXAlignment.Left aiInput.ClearTextOnFocus = false;
aiInput.ZIndex = 18;
aiInput.Parent = aiInputBar aiInput.Focused:Connect(function() TweenService:Create(aiInStroke, TweenInfo.new(0.2),  {
  Thickness = 2.5
}):Play()
end
) aiInput.FocusLost:Connect(function() TweenService:Create(aiInStroke, TweenInfo.new(0.2),  {
  Thickness = 1.2
}):Play()
end
) local aiSendBtn = mkBtn(aiInputBar, "SEND", UDim2.new(0, 68, 0, 26), UDim2.new(1,  - 76, 0.5,  - 13), 0, C.txt0, 10) aiSendBtn.Font = Enum.Font.GothamBold bind(aiSendBtn, "BackgroundColor3", "darkBlue") corner(aiSendBtn, 13);
stroke(aiSendBtn, 1.2) addHoverC(aiSendBtn, "darkBlue", "darkBlueH")-- Quick chips
local quickRow = Instance.new("Frame") quickRow.Size = UDim2.new(1, 0, 0, 42);
quickRow.Position = UDim2.new(0, 0, 1,  - 48) quickRow.BackgroundTransparency = 1;
quickRow.ZIndex = 17;
quickRow.Parent = pages.AI local ql = Instance.new("UIListLayout") ql.FillDirection = Enum.FillDirection.Horizontal ql.Padding = UDim.new(0, 5);
ql.SortOrder = Enum.SortOrder.LayoutOrder ql.VerticalAlignment = Enum.VerticalAlignment.Center ql.Parent = quickRow local function makeChip(txt, width) local c = Instance.new("TextButton") c.Size = UDim2.new(0, width or 68, 0, 28);
c.BackgroundTransparency = 0 bind(c, "BackgroundColor3", "bg0") c.Text = txt;
c.TextColor3 = C.txt1 c.Font = Enum.Font.GothamBold;
c.TextSize = 9 c.AutoButtonColor = false;
c.ZIndex = 18;
c.Parent = quickRow corner(c, 14);
stroke(c, 1) c.MouseEnter:Connect(function() TweenService:Create(c, TweenInfo.new(0.15),  {
  BackgroundColor3 = C.bg3
}):Play()
end
) c.MouseLeave:Connect(function() TweenService:Create(c, TweenInfo.new(0.15),  {
  BackgroundColor3 = C.bg0
}):Play()
end
) c.MouseButton1Click:Connect(function() aiInput.Text = txt aiInput:CaptureFocus()
end
) return c
end
makeChip("scan") makeChip("musik") makeChip("stats") makeChip("help") makeChip("party") makeChip("chill")-- Kirim pesan
local function sendAIMessage() local msg = aiInput.Text if msg == "" or msg:match("^%s*$") then
  return
end
aiInput.Text = "" addChatBubble(msg, true) task.wait(0.2) local response = aiRespond(msg) addChatBubble("🤖 " .. response, false)
end
aiSendBtn.MouseButton1Click:Connect(sendAIMessage) aiInput.FocusLost:Connect(function(enter) if enter then
  sendAIMessage()
end
end
)-- Sapaan awal
local aiGreeted = false openHooks.AI = function() if not aiGreeted then
  aiGreeted = true task.wait(0.2) addChatBubble("🤖 Halo! Aku ALEX STUDIO Assistant.", false) task.wait(0.35) addChatBubble("Aku bisa bantu:\n• Scan file — ketik: scan\n• Putar musik — ketik: musik\n• Ganti tema — ketik: theme\n• Lihat stats — ketik: stats\n\n💡 Klik bubble-ku untuk COPY teks!", false)
end
end
end
-- ===============================
--   PAGE: COLORS
-- ===============================
local function applyTheme() deriveGui(guiBase);
deriveStroke(strokeBase) for i = #themeReg, 1,  - 1 do
  local e = themeReg[i] if e.inst.Parent == nil then
    table.remove(themeReg, i)
    else
      pcall(function() e.inst[e.prop] = C[e.role]
    end
    )
  end
end
for _, e in ipairs(shimmers) do
  if e.g and e.g.Parent then
    e.g.Color = STROKE_SEQ
  end
end
progGrad.Color = ColorSequence.new(C.darkBlue, C.accent) for _, e in ipairs(allFileCards) do
  if e.setFav then
    pcall(e.setFav)
  end
end
for _, e in ipairs(favCards) do
  if e.setFav then
    pcall(e.setFav)
  end
end
for _, fn in ipairs(restyleHooks) do
  pcall(fn)
end
end
local function colorsEqual(a, b) return math.floor(a.R * 255 + 0.5) == math.floor(b.R * 255 + 0.5) and math.floor(a.G * 255 + 0.5) == math.floor(b.G * 255 + 0.5) and math.floor(a.B * 255 + 0.5) == math.floor(b.B * 255 + 0.5)
end
local function setStrokeColor(c, name) strokeBase = c;
applyTheme();
saveTheme()
end
local function setGuiColor(c, name) guiBase = c;
applyTheme();
saveTheme()
end
local STROKE_PRESETS =  {
   {
    "Blue", Color3.fromRGB(70, 130, 255)
  },  {
    "Cyan", Color3.fromRGB(50, 210, 230)
  },  {
    "Emerald", Color3.fromRGB(60, 220, 140)
  },  {
    "Lime", Color3.fromRGB(160, 230, 60)
  },  {
    "Gold", Color3.fromRGB(245, 190, 60)
  },  {
    "Orange", Color3.fromRGB(255, 140, 50)
  },  {
    "Red", Color3.fromRGB(240, 70, 70)
  },  {
    "Pink", Color3.fromRGB(255, 100, 180)
  },  {
    "Violet", Color3.fromRGB(150, 100, 255)
  },  {
    "White", Color3.fromRGB(235, 235, 245)
  },
} local GUI_PRESETS =  {
   {
    "Pitch Black", Color3.fromRGB(3, 3, 4)
  },  {
    "Charcoal", Color3.fromRGB(22, 22, 26)
  },  {
    "Graphite", Color3.fromRGB(34, 34, 38)
  },  {
    "Navy", Color3.fromRGB(6, 10, 28)
  },  {
    "Slate", Color3.fromRGB(18, 22, 32)
  },  {
    "Midnight", Color3.fromRGB(14, 6, 28)
  },  {
    "Forest", Color3.fromRGB(4, 18, 12)
  },  {
    "Teal", Color3.fromRGB(4, 20, 24)
  },  {
    "Maroon", Color3.fromRGB(24, 6, 8)
  },  {
    "Brown", Color3.fromRGB(22, 14, 8)
  },
} local function presetRow(parent, title, presets, getCurrent, onPick) local f = makeRow(parent, 96) lbl(f, title, UDim2.new(1,  - 28, 0, 16), UDim2.new(0, 14, 0, 8), C.txt0, 13, "GothamBold", "Left") local grid = Instance.new("Frame") grid.Size = UDim2.new(1,  - 28, 0, 58);
grid.Position = UDim2.new(0, 14, 0, 32) grid.BackgroundTransparency = 1;
grid.ZIndex = 18;
grid.Parent = f local gl = Instance.new("UIGridLayout") gl.CellSize = UDim2.new(0, 30, 0, 26);
gl.CellPadding = UDim2.new(0, 6, 0, 6) gl.SortOrder = Enum.SortOrder.LayoutOrder;
gl.Parent = grid local items =  {
} for i, p in ipairs(presets) do
  local b = Instance.new("TextButton") b.LayoutOrder = i;
  b.Text = "";
  b.AutoButtonColor = false b.BackgroundColor3 = p[2];
  b.BorderSizePixel = 0;
  b.ZIndex = 19;
  b.Parent = grid corner(b, 8) local s = Instance.new("UIStroke");
  s.Color = C.white;
  s.Thickness = 1;
  s.Transparency = 0.75 s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
  s.Parent = b b.MouseButton1Click:Connect(function() onPick(p[2], p[1])
end
) table.insert(items,  {
  stroke = s, color = p[2]
})
end
local function render() local cur = getCurrent() for _, it in ipairs(items) do
  local sel = colorsEqual(cur, it.color) it.stroke.Thickness = sel and 2.5 or 1 it.stroke.Transparency = sel and 0 or 0.75
end
end
render();
table.insert(restyleHooks, render)
end
local function customRow(parent, title, getColor, onApply) local f = makeRow(parent, 76) lbl(f, title, UDim2.new(1,  - 28, 0, 16), UDim2.new(0, 14, 0, 8), C.txt0, 13, "GothamBold", "Left") local boxes =  {
} for i, ch in ipairs( {
  "R", "G", "B"
}) do
  local tb = Instance.new("TextBox") tb.Size = UDim2.new(0, 46, 0, 28);
  tb.Position = UDim2.new(0, 14 + (i - 1) * 52, 0, 36) tb.BackgroundTransparency = 0;
  tb.BorderSizePixel = 0 bind(tb, "BackgroundColor3", "bg0") tb.Text = "0";
  tb.PlaceholderText = ch;
  tb.PlaceholderColor3 = C.txt3 tb.TextColor3 = C.txt0;
  tb.Font = Enum.Font.GothamBold;
  tb.TextSize = 11 tb.ClearTextOnFocus = false;
  tb.ZIndex = 19;
  tb.Parent = f corner(tb, 8);
  stroke(tb, 1) boxes[i] = tb
end
local applyBtn = darkBtn(f, "Apply", UDim2.new(0, 64, 0, 28), UDim2.new(0, 14 + 3 * 52 + 4, 0, 36), 10) local prev = Instance.new("Frame") prev.Size = UDim2.new(0, 28, 0, 28);
prev.Position = UDim2.new(1,  - 42, 0, 36) prev.BorderSizePixel = 0;
prev.ZIndex = 19;
prev.Parent = f corner(prev, 8) do
  local s = Instance.new("UIStroke");
  s.Color = C.white;
  s.Thickness = 1;
  s.Transparency = 0.6 s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
  s.Parent = prev
end
local function fill() local c = getColor() boxes[1].Text = tostring(math.floor(c.R * 255 + 0.5)) boxes[2].Text = tostring(math.floor(c.G * 255 + 0.5)) boxes[3].Text = tostring(math.floor(c.B * 255 + 0.5)) prev.BackgroundColor3 = c
end
fill();
table.insert(restyleHooks, fill) applyBtn.MouseButton1Click:Connect(function() local r, g, b = tonumber(boxes[1].Text), tonumber(boxes[2].Text), tonumber(boxes[3].Text) if not r or not g or not b then
  showToast("Isi angka 0-255", C.err);
  return
end
r = math.clamp(math.floor(r), 0, 255);
g = math.clamp(math.floor(g), 0, 255);
b = math.clamp(math.floor(b), 0, 255) onApply(Color3.fromRGB(r, g, b), "custom") showToast("Warna diterapkan", C.ok)
end
)
end
presetRow(pages.Colors, "UIStroke Color", STROKE_PRESETS, function() return strokeBase
end
, setStrokeColor) customRow(pages.Colors, "UIStroke Custom (RGB)", function() return strokeBase
end
, setStrokeColor) presetRow(pages.Colors, "GUI Color", GUI_PRESETS, function() return guiBase
end
, setGuiColor) customRow(pages.Colors, "GUI Custom (RGB)", function() return guiBase
end
, setGuiColor) actionRow(pages.Colors, "Random Theme", "Acak warna UIStroke & GUI", function() local s = STROKE_PRESETS[math.random(#STROKE_PRESETS)] local g = GUI_PRESETS[math.random(#GUI_PRESETS)] strokeBase = s[2];
guiBase = g[2] applyTheme();
saveTheme() showToast("Theme: " .. s[1] .. " / " .. g[1], C.ok)
end
) actionRow(pages.Colors, "Reset Theme", "Kembali ke default", function() strokeBase = DEFAULT_STROKE;
guiBase = DEFAULT_GUI applyTheme();
saveTheme() showToast("Theme direset", C.ok)
end
)-- APPEARANCE
 do
  local f = makeRow(pages.Appearance, 56) lbl(f, "Shine Speed", UDim2.new(1,  - 190, 0, 18), UDim2.new(0, 14, 0, 9), C.txt0, 13, "GothamBold", "Left") lbl(f, "Kecepatan kilau UIStroke", UDim2.new(1,  - 190, 0, 14), UDim2.new(0, 14, 0, 30), C.txt2, 10, "Gotham", "Left") local opts =  {
     {
      "Slow", 0.5
    },  {
      "Normal", 1
    },  {
      "Fast", 2
    }
  } local btns =  {
  } local function render() for i, o in ipairs(opts) do
    btns[i].BackgroundColor3 = (shimmerMult == o[2]) and C.darkBlueH or C.darkBlue
  end
end
for i, o in ipairs(opts) do
  local b = mkBtn(f, o[1], UDim2.new(0, 52, 0, 26), UDim2.new(1,  - 60 - (3 - i) * 56, 0.5,  - 13), 0, C.txt0, 9) b.BackgroundColor3 = C.darkBlue;
  b.Font = Enum.Font.GothamBold corner(b, 13);
  stroke(b, 1) b.MouseButton1Click:Connect(function() shimmerMult = o[2];
  render()
end
) btns[i] = b
end
render();
table.insert(restyleHooks, render)
end
settingRow(pages.Appearance, "Shine Animation", "Aktifkan kilau bergerak", true, function(v) shimmerOn = v
end
) do
  local sizeContainer = makeRow(pages.Appearance, 56) lbl(sizeContainer, "GUI Size", UDim2.new(1,  - 200, 0, 18), UDim2.new(0, 14, 0, 9), C.txt0, 13, "GothamBold", "Left") lbl(sizeContainer, "Perbesar / perkecil tampilan", UDim2.new(1,  - 200, 0, 14), UDim2.new(0, 14, 0, 30), C.txt2, 10, "Gotham", "Left") local sizeCtrlRow = Instance.new("Frame") sizeCtrlRow.Size = UDim2.new(0, 176, 0, 28);
  sizeCtrlRow.Position = UDim2.new(1,  - 188, 0.5,  - 14) sizeCtrlRow.BackgroundTransparency = 1;
  sizeCtrlRow.ZIndex = 18;
  sizeCtrlRow.Parent = sizeContainer local smallerBtn = darkBtn(sizeCtrlRow, "-", UDim2.new(0, 28, 1, 0), UDim2.new(0, 0, 0, 0), 16) local sizeDisplay = lbl(sizeCtrlRow, math.floor(currentScale * 100 + 0.5) .. "%", UDim2.new(0, 44, 1, 0), UDim2.new(0, 30, 0, 0), C.txt1, 11, "GothamBold", "Center") local largerBtn = darkBtn(sizeCtrlRow, "+", UDim2.new(0, 28, 1, 0), UDim2.new(0, 76, 0, 0), 16) local resetBtn = darkBtn(sizeCtrlRow, "Reset", UDim2.new(0, 60, 1, 0), UDim2.new(1,  - 60, 0, 0), 10) local function updateSize(newScale) currentScale = math.clamp(newScale, minScale, maxScale) sizeDisplay.Text = math.floor(currentScale * 100 + 0.5) .. "%" TweenService:Create(panelScale, TweenInfo.new(0.15),  {
    Scale = currentScale
  }):Play()
end
smallerBtn.MouseButton1Click:Connect(function() updateSize(currentScale - scaleStep)
end
) largerBtn.MouseButton1Click:Connect(function() updateSize(currentScale + scaleStep)
end
) resetBtn.MouseButton1Click:Connect(function() updateSize(baseScale)
end
)
end
settingRow(pages.Settings, "Auto Close", "Tutup panel otomatis setelah import", autoClose, function(v) autoClose = v
end
) settingRow(pages.Settings, "Auto Open Library", "Pindah ke Library setelah scan", autoLibrary, function(v) autoLibrary = v
end
) settingRow(pages.Settings, "Auto Scan", "Scan otomatis saat panel dibuka", autoScan, function(v) autoScan = v
end
) settingRow(pages.Settings, "Notifications", "Tampilkan toast notifikasi", toastsOn, function(v) toastsOn = v
end
) textRow(pages.Help, "1. Taruh file .rbxm / .rbxl di folder workspace executor.", 44) textRow(pages.Help, "2. Buka Scan → tekan Scan Files.", 32) textRow(pages.Help, "3. Buka Library → tekan IMPORT.", 44) textRow(pages.Help, "4. Menu Music untuk 48 lagu DJ.", 32) textRow(pages.Help, "5. Menu AI untuk chat dengan asisten.", 32) textRow(pages.Help, "6. Klik bubble AI untuk COPY jawaban.", 32) textRow(pages.Help, "7. Menu Colors untuk ganti tema.", 44) infoRow(pages.About, "Nama", "ALEX STUDIO Importer") do
  local _, v = infoRow(pages.About, "Versi", VERSION) bind(v, "TextColor3", "accent")
end
infoRow(pages.About, "Executor", "Delta") infoRow(pages.About, "Author", "ALEX STUDIO System") infoRow(pages.About, "Music", "48 Lagu DJ") infoRow(pages.About, "AI", "ALEX STUDIO Assistant")-- SCAN LOGIC
local function setProgress(pct, text, filesCount) pct = math.clamp(pct, 0, 1) TweenService:Create(progBarFill, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),  {
  Size = UDim2.new(pct, 0, 1, 0)
}):Play() progPercent.Text = math.floor(pct * 100) .. "%" if text then
  progText.Text = text
end
if filesCount ~= nil then
  filesInfo.Text = "FILES " .. tostring(filesCount) fileCountLbl.Text = tostring(filesCount) .. " FILES"
end
end
local scanning = false function doScan() if scanning then
  return
end
scanning = true scanTitle.Text = "Scanning...";
scanTitle.TextColor3 = C.accent progText.TextColor3 = C.txt1 statusInfo.Text = "SCANNING";
statusInfo.TextColor3 = C.warn setProgress(0, "SCANNING...", 0) loadedInfo.Text = "LOADED 0" for _, c in ipairs(leftFileScroll:GetChildren()) do
  if c:IsA("Frame") then
    c:Destroy()
  end
end
allFileCards =  {
};
leftEmptyLbl.Visible = true;
totalLoaded = 0 task.spawn(function() setProgress(0.25, "SCANNING 25%...", 0);
task.wait(0.15) setProgress(0.55, "SCANNING 55%...", 0);
task.wait(0.15) local found = scanAll() setProgress(0.85, "LOADING FILES...", #found);
task.wait(0.1) for _, f in ipairs(found) do
  buildFileCard(f, leftFileScroll, allFileCards, leftEmptyLbl)
end
allFiles = found setProgress(1, "DONE - " .. #found .. " FILE(S)", #found) progText.TextColor3 = C.ok statusInfo.Text = "READY";
statusInfo.TextColor3 = C.ok scanTitle.Text = "Scan Files";
scanTitle.TextColor3 = C.txt0 if#found == 0 then
  leftEmptyLbl.Visible = true setProgress(1, "NO FILES FOUND", 0) progText.TextColor3 = C.warn statusInfo.Text = "EMPTY";
  statusInfo.TextColor3 = C.warn showToast("Tidak ada file ditemukan", C.warn)
  else
    showToast(#found .. " file ditemukan", C.ok) if autoLibrary and currentTab == "Scan" then
      setTab("Library")
    end
  end
  refreshStats() scanning = false
end
)
end
scanBtn.MouseButton1Click:Connect(doScan) actionRow(pages.Home, "Scan Now", "Scan file RBXM / RBXL sekarang", function() setTab("Scan");
doScan()
end
) actionRow(pages.Home, "Open Music", "Buka Music Player (48 lagu)", function() setTab("Music")
end
) actionRow(pages.Home, "Open AI Chat", "Chat dengan ALEX STUDIO Assistant", function() setTab("AI")
end
)-- TOGGLE / MINIMIZE / DRAG
local panelOpen = false local didAutoScan = false togglePanel = function(f) if f ~= nil then
  panelOpen = f
  else
    panelOpen = not panelOpen
  end
  ActiveDot.BackgroundColor3 = panelOpen and C.ok or C.txt3 if panelOpen then
    panelScale.Scale = currentScale * 0.9 Panel.Visible = true TweenService:Create(panelScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out),  {
      Scale = currentScale
    }):Play() if autoScan and not didAutoScan then
      didAutoScan = true;
      task.spawn(doScan)
    end
    else
      TweenService:Create(panelScale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In),  {
        Scale = currentScale * 0.92
      }):Play() task.delay(0.16, function() if not panelOpen then
        Panel.Visible = false
      end
    end
    )
  end
end
local minimized = false MinBtn.MouseButton1Click:Connect(function() minimized = not minimized body.Visible = not minimized TweenService:Create(Panel, TweenInfo.new(0.25, Enum.EasingStyle.Quad),  {
  Size = minimized and UDim2.new(0, W, 0, 66) or UDim2.new(0, W, 0, H)
}):Play()
end
) ToolbarBtn.MouseButton1Click:Connect(function() togglePanel()
end
) CloseBtn.MouseButton1Click:Connect(function() togglePanel(false)
end
) local drag, dragStart, startPos header.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
  drag = true;
  dragStart = i.Position;
  startPos = Panel.Position
end
end
) UserInputService.InputChanged:Connect(function(i) if drag and(i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
  local d = i.Position - dragStart Panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
end
end
) UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
  drag = false
end
end
) setTab("Home")-- HOOKS
task.spawn(function() if hookmetamethod then
  local oldNamecall oldNamecall = hookmetamethod(game, "__namecall", function(self, ...) local method = getnamecallmethod();
  local args =  {
    ...
  } if not checkcaller() and method == "InvokeServer" then
    if self.Name == "GetScriptSourceServerFunction" then
      local target = tostring(args[1]) for obj, src in pairs(_G.MA_IMPORTER_SOURCES) do
        if typeof(obj) == "Instance" and(obj.ClassName .. obj.Name) == target then
          if src and src ~= "" then
            return src
          end
        end
      end
    end
  end
  return oldNamecall(self, ...)
end
)
end
if hookfunction then
  local oldRequire oldRequire = hookfunction(getrenv().require or require, function(module) if typeof(module) == "Instance" and module:IsA("ModuleScript") then
    local src = _G.MA_IMPORTER_SOURCES[module] if src and src ~= "" then
      local func, err = loadstring(src) if func then
        local ok, res = pcall(func);
        if ok then
          return res
        end
      end
    end
  end
  return oldRequire(module)
end
)
end
end
) print("=================================================") print("[ALEX STUDIO] Successfully Executed!") print("[VERSION] " .. VERSION .. " + AI Assistant + Copy") print("[MUSIC] " .. #MUSIC_LIST .. " Lagu DJ siap diputar") print("=================================================") togglePanel(false) print("[ALEX STUDIO] RBXM RBXL Importer loaded!") ScreenGui.Destroying:Connect(function() pcall(stopCurrentMusic)
end
)

;(function()
	-- garis aksen di bawah header
	local garis = Instance.new("Frame")
	garis.Size = UDim2.new(1, -32, 0, 2)
	garis.Position = UDim2.new(0, 16, 1, -3)
	garis.BorderSizePixel = 0
	garis.BackgroundColor3 = Color3.new(1, 1, 1)
	garis.ZIndex = header.ZIndex + 1
	garis.Parent = header
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new(Color3.fromRGB(0, 200, 255), Color3.fromRGB(160, 100, 255))
	grad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(1, 1)
	})
	grad.Parent = garis

	-- ikon sidebar + penanda tab aktif
	local ikon = {
		Home = "🏠", Scan = "🔍", Library = "📚", Favorites = "⭐",
		History = "🕘", Folders = "📁", Log = "📝", Diagnostics = "🩺",
		Tools = "🔧", Music = "🎵", AI = "🤖", Colors = "🎨",
		Appearance = "✨", Settings = "⚙️", Help = "❓", About = "ℹ️"
	}
	for nama, b in pairs(tabBtns) do
		b.Text = (ikon[nama] or "•") .. "  " .. nama
		local tanda = Instance.new("Frame")
		tanda.Size = UDim2.new(0, 3, 0, 16)
		tanda.Position = UDim2.new(0, -9, 0.5, -8)
		tanda.BorderSizePixel = 0
		tanda.ZIndex = 19
		bind(tanda, "BackgroundColor3", "accent")
		corner(tanda, 2)
		tanda.Parent = b
		local function cek()
			tanda.Visible = currentTab == nama
		end
		b:GetPropertyChangedSignal("Font"):Connect(cek)
		cek()
	end

	-- rapikan halaman AI
	local ai = pages.AI
	for _, o in ipairs(ai:GetChildren()) do
		if o:IsA("UIListLayout") or o:IsA("UIPadding") then o:Destroy() end
	end
	ai.AutomaticCanvasSize = Enum.AutomaticSize.None
	ai.CanvasSize = UDim2.new()
	ai.ScrollingEnabled = false
	ai.ScrollBarThickness = 0
	for _, o in ipairs(ai:GetDescendants()) do
		if o:IsA("TextButton") and o.Size.X.Offset == 68 and o.Size.Y.Offset == 28 then
			o.Size = UDim2.new(0, 64, 0, 28)
		end
	end

	-- tombol ALEX bisa digeser
	ToolbarBtn.Position = UDim2.new(0, 12, 0.4, 0)
	local geser, awal, posAwal, pindah
	ToolbarBtn.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			geser, awal, posAwal, pindah = i, i.Position, ToolbarBtn.Position, false
		end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if geser and (i == geser or i.UserInputType == Enum.UserInputType.MouseMovement) then
			local d = i.Position - awal
			if d.Magnitude > 8 then pindah = true end
			if pindah then
				ToolbarBtn.Position = UDim2.new(posAwal.X.Scale, posAwal.X.Offset + d.X, posAwal.Y.Scale, posAwal.Y.Offset + d.Y)
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(i)
		if i == geser or i.UserInputType == Enum.UserInputType.MouseButton1 then geser = nil end
	end)
	ToolbarBtn.MouseButton1Click:Connect(function()
		if pindah then togglePanel() end
	end)

	-- teks sedikit lebih besar
	local function besarkan(o)
		if (o:IsA("TextLabel") or o:IsA("TextButton")) and not o:GetAttribute("Besar") then
			o:SetAttribute("Besar", true)
			o.TextSize += 1
		end
	end
	for _, o in ipairs(Panel:GetDescendants()) do besarkan(o) end
	Panel.DescendantAdded:Connect(function(o) task.defer(besarkan, o) end)

	-- animasi muncul
	local ukuran, tween
	Panel:GetPropertyChangedSignal("Visible"):Connect(function()
		if tween then
			tween:Cancel()
			panelScale.Scale = ukuran
			tween = nil
		end
		if not Panel.Visible then return end
		ukuran = panelScale.Scale
		panelScale.Scale = ukuran * 0.85
		tween = TweenService:Create(panelScale, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = ukuran })
		tween.Completed:Connect(function(status)
			if status == Enum.PlaybackState.Completed then tween = nil end
		end)
		tween:Play()
	end)
end)()

;(function()
	local function seret(obj, mulai, gerak)
		local aktif, awal
		obj.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
				aktif, awal = i, i.Position
				mulai()
			end
		end)
		UserInputService.InputChanged:Connect(function(i)
			if aktif and (i == aktif or i.UserInputType == Enum.UserInputType.MouseMovement) then
				gerak(i.Position - awal)
			end
		end)
		UserInputService.InputEnded:Connect(function(i)
			if i == aktif or i.UserInputType == Enum.UserInputType.MouseButton1 then aktif = nil end
		end)
	end

	local function pegangan(win)
		local g = mkBtn(win, "◢", UDim2.fromOffset(30, 30), UDim2.new(1, -30, 1, -30), 1, C.txt2, 16)
		g.ZIndex = 40
		return g
	end

	local skalaAwal = currentScale
	seret(pegangan(Panel), function()
		skalaAwal = currentScale
	end, function(d)
		currentScale = math.clamp(skalaAwal + (d.X * 2 / W + d.Y / H) / 2, minScale, maxScale)
		panelScale.Scale = currentScale
	end)

	local LW, LH = 300, 320
	local jendela = {}

	local function buatMenu(ftype, geserX)
		local win = Instance.new("Frame")
		win.Size = UDim2.fromOffset(LW, LH)
		win.Active = true
		win.ZIndex = 30
		solid(win, "bg0")
		win.Parent = ScreenGui
		corner(win, 20)
		stroke(win, 2)

		local sk = Instance.new("UIScale")
		local vp = workspace.CurrentCamera.ViewportSize
		sk.Scale = math.clamp((vp.Y - 30) / LH, 0.5, 1)
		sk.Parent = win
		win.Position = UDim2.fromOffset(vp.X - LW * sk.Scale - 10 - geserX, (vp.Y - LH * sk.Scale) / 2)

		local kepala = Instance.new("Frame")
		kepala.Size = UDim2.new(1, -50, 0, 44)
		kepala.BackgroundTransparency = 1
		kepala.Active = true
		kepala.ZIndex = 17
		kepala.Parent = win
		lbl(kepala, "Import " .. ftype, UDim2.new(1, -16, 0, 20), UDim2.fromOffset(16, 8), C.txt0, 15, Enum.Font.GothamBold)
		lbl(kepala, "Geser di sini untuk pindah", UDim2.new(1, -16, 0, 12), UDim2.fromOffset(16, 29), C.txt3, 9)

		local posAwal
		seret(kepala, function() posAwal = win.Position end, function(d)
			win.Position = UDim2.fromOffset(posAwal.X.Offset + d.X, posAwal.Y.Offset + d.Y)
		end)

		local tutup = darkBtn(win, "X", UDim2.fromOffset(30, 30), UDim2.new(1, -40, 0, 8), 12)
		tutup.MouseButton1Click:Connect(function() win.Visible = false end)

		local cari = Instance.new("TextBox")
		cari.Size = UDim2.new(1, -96, 0, 32)
		cari.Position = UDim2.fromOffset(10, 50)
		solid(cari, "bg2")
		cari.Text = ""
		cari.PlaceholderText = "Cari file..."
		cari.PlaceholderColor3 = C.txt3
		cari.TextColor3 = C.txt0
		cari.Font = Enum.Font.Gotham
		cari.TextSize = 12
		cari.ClearTextOnFocus = false
		cari.ZIndex = 18
		cari.Parent = win
		corner(cari, 12)

		local scan = darkBtn(win, "SCAN", UDim2.fromOffset(70, 32), UDim2.new(1, -80, 0, 50), 11)

		local daftar = Instance.new("ScrollingFrame")
		daftar.Size = UDim2.new(1, -20, 1, -122)
		daftar.Position = UDim2.fromOffset(10, 90)
		daftar.BackgroundTransparency = 1
		daftar.BorderSizePixel = 0
		daftar.ScrollBarThickness = 3
		daftar.CanvasSize = UDim2.new()
		daftar.AutomaticCanvasSize = Enum.AutomaticSize.Y
		daftar.ZIndex = 17
		daftar.Parent = win
		local susun = Instance.new("UIListLayout")
		susun.Padding = UDim.new(0, 6)
		susun.Parent = daftar

		local status = lbl(win, "", UDim2.new(1, -50, 0, 16), UDim2.new(0, 14, 1, -24), C.txt2, 10)

		local urutan = 0
		local function isi(ulang)
			urutan += 1
			local ini = urutan
			task.spawn(function()
				if ulang or #allFiles == 0 then
					status.Text = "Scanning..."
					allFiles = scanAll()
					refreshStats()
				end
				if ini ~= urutan then return end
				for _, o in ipairs(daftar:GetChildren()) do
					if o:IsA("Frame") then o:Destroy() end
				end
				local kata, n = cari.Text:lower(), 0
				for _, info in ipairs(allFiles) do
					if ini ~= urutan then return end
					if info.ftype == ftype and info.name:lower():find(kata, 1, true) then
						n += 1
						local baris = Instance.new("Frame")
						baris.Size = UDim2.new(1, -6, 0, 44)
						solid(baris, "bg2")
						baris.ZIndex = 18
						baris.Parent = daftar
						corner(baris, 12)
						lbl(baris, info.name, UDim2.new(1, -92, 1, 0), UDim2.fromOffset(12, 0), C.txt0, 11, Enum.Font.GothamBold)
						local tombol = darkBtn(baris, "IMPORT", UDim2.fromOffset(68, 28), UDim2.new(1, -76, 0.5, -14), 10)
						local sibuk = false
						tombol.MouseButton1Click:Connect(function()
							if sibuk then return end
							sibuk = true
							tombol.Text = "..."
							local jalan, ok, pesan = pcall(loadFile, info)
							if not jalan then ok, pesan = false, ok end
							addHistory(info.name, ok, pesan)
							if ok then
								totalLoaded += 1
								refreshStats()
							end
							tombol.Text = ok and "DONE" or "FAIL"
							showToast(ok and ("Berhasil: " .. info.name) or ("Gagal: " .. tostring(pesan)), ok and C.ok or C.err)
							task.wait(1.5)
							tombol.Text = "IMPORT"
							sibuk = false
						end)
						if n % 40 == 0 then task.wait() end
					end
				end
				status.Text = n .. " file " .. ftype
			end)
		end

		scan.MouseButton1Click:Connect(function() isi(true) end)
		cari:GetPropertyChangedSignal("Text"):Connect(function() isi(false) end)

		local awalSk = sk.Scale
		seret(pegangan(win), function() awalSk = sk.Scale end, function(d)
			sk.Scale = math.clamp(awalSk + (d.X / LW + d.Y / LH) / 2, 0.5, 1.6)
		end)

		isi(false)
		return win
	end

	for n, ftype in ipairs({ "RBXM", "RBXL" }) do
		local baris = actionRow(pages.Home, "Menu " .. ftype, "Buka daftar " .. ftype .. " di jendela terpisah", function()
			if jendela[ftype] then
				jendela[ftype].Visible = true
			else
				jendela[ftype] = buatMenu(ftype, (n - 1) * 30)
			end
		end)
		baris.LayoutOrder = n - 10
	end
end)()

;(function()
	-- badge huruf pengganti emoji
	local kode = {
		Home = "HM", Scan = "SC", Library = "LB", Favorites = "FV",
		History = "HS", Folders = "FD", Log = "LG", Diagnostics = "DG",
		Tools = "TL", Music = "MS", AI = "AI", Colors = "CL",
		Appearance = "AP", Settings = "ST", Help = "?", About = "i"
	}
	for nama, b in pairs(tabBtns) do
		b.Text = nama
		local pad = b:FindFirstChildOfClass("UIPadding")
		if pad then pad.PaddingLeft = UDim.new(0, 40) end
		for _, o in ipairs(b:GetChildren()) do
			if o:IsA("Frame") and o.Size.X.Offset == 3 then
				o.Position = UDim2.new(0, -38, 0.5, -8)
			end
		end
		local badge = Instance.new("TextLabel")
		badge.Size = UDim2.fromOffset(22, 22)
		badge.Position = UDim2.new(0, -30, 0.5, -11)
		badge.BorderSizePixel = 0
		badge.Text = kode[nama] or "-"
		badge.Font = Enum.Font.GothamBold
		badge.TextSize = 8
		badge.ZIndex = 19
		bind(badge, "BackgroundColor3", "bg3")
		bind(badge, "TextColor3", "txt0")
		corner(badge, 7)
		badge.Parent = b
	end

	-- profil pemain di header
	local foto = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150"
	local function gambar(parent, ukuran, pos)
		local g = Instance.new("ImageLabel")
		g.Size = UDim2.fromOffset(ukuran, ukuran)
		g.Position = pos
		g.Image = foto
		g.BorderSizePixel = 0
		g.ZIndex = 19
		bind(g, "BackgroundColor3", "bg3")
		corner(g, ukuran)
		g.Parent = parent
		return g
	end

	local chip = Instance.new("Frame")
	chip.Size = UDim2.fromOffset(170, 36)
	chip.Position = UDim2.new(1, -250, 0, 5)
	solid(chip, "bg2")
	chip.ZIndex = 17
	chip.Parent = header
	corner(chip, 18)
	stroke(chip, 1)
	gambar(chip, 28, UDim2.fromOffset(4, 4))
	lbl(chip, LocalPlayer.DisplayName, UDim2.new(1, -46, 0, 15), UDim2.fromOffset(38, 4), C.txt0, 11, Enum.Font.GothamBold)
	lbl(chip, "@" .. LocalPlayer.Name, UDim2.new(1, -46, 0, 12), UDim2.fromOffset(38, 20), C.txt2, 9)

	-- dashboard di Home
	for _, f in ipairs(pages.Home:GetChildren()) do
		for _, o in ipairs(f:GetChildren()) do
			if o:IsA("TextLabel") and o.Text == "ALEX STUDIO" then f.Visible = false end
		end
	end

	local sapa = makeRow(pages.Home, 60)
	sapa.LayoutOrder = -20
	gambar(sapa, 44, UDim2.fromOffset(8, 8))
	lbl(sapa, "Halo, " .. LocalPlayer.DisplayName, UDim2.new(1, -72, 0, 20), UDim2.fromOffset(62, 11), C.txt0, 15, Enum.Font.GothamBold)
	lbl(sapa, "Import dan kelola file kamu dari sini.", UDim2.new(1, -72, 0, 14), UDim2.fromOffset(62, 34), C.txt2, 10)

	local grid = Instance.new("Frame")
	grid.Size = UDim2.new(1, 0, 0, 72)
	grid.BackgroundTransparency = 1
	grid.ZIndex = 17
	grid.LayoutOrder = -15
	grid.Parent = pages.Home

	local angka = {}
	for i, judul in ipairs({ "Total File", "Model", "Place", "Diimpor" }) do
		local kartu = Instance.new("Frame")
		kartu.Size = UDim2.new(0.25, -6, 1, 0)
		kartu.Position = UDim2.new((i - 1) * 0.25, (i - 1) * 2, 0, 0)
		solid(kartu, "bg2")
		kartu.ZIndex = 17
		kartu.Parent = grid
		corner(kartu, 14)
		stroke(kartu, 1)
		lbl(kartu, judul, UDim2.new(1, -16, 0, 14), UDim2.fromOffset(10, 9), C.txt2, 9, Enum.Font.GothamBold)
		angka[i] = lbl(kartu, "0", UDim2.new(1, -16, 0, 30), UDim2.fromOffset(10, 30), C.txt0, 22, Enum.Font.GothamBlack)
	end

	local lama = refreshStats
	refreshStats = function()
		lama()
		local model, place = 0, 0
		for _, f in ipairs(allFiles) do
			if f.ftype == "RBXM" then model += 1 else place += 1 end
		end
		angka[1].Text = tostring(#allFiles)
		angka[2].Text = tostring(model)
		angka[3].Text = tostring(place)
		angka[4].Text = tostring(totalLoaded)
	end
	refreshStats()

	-- garis tepi dibuat lebih halus
	local function halus(o)
		if o:IsA("UIStroke") and o.Parent ~= Panel then
			o.Thickness = 1
			o.Transparency = 0.45
		end
	end
	for _, o in ipairs(Panel:GetDescendants()) do halus(o) end
	Panel.DescendantAdded:Connect(halus)
end)()

;(function()
	-- tema hitam
	strokeBase = Color3.fromRGB(170, 170, 185)
	guiBase = Color3.fromRGB(6, 6, 8)
	applyTheme()
	for _, f in ipairs(header:GetChildren()) do
		local g = f:IsA("Frame") and f.Size.Y.Offset == 2 and f:FindFirstChildOfClass("UIGradient")
		if g then g.Color = ColorSequence.new(Color3.fromRGB(200, 200, 215)) end
	end

	-- setiap menu dibuka di jendela terpisah (kiri / kanan)
	local WW, WH = 280, 340
	local jendela, slot = {}, {}
	local giliran = 1
	local skalaNormal

	local function cekKosong()
		if not slot[1] and not slot[2] and skalaNormal then
			currentScale = skalaNormal
			panelScale.Scale = currentScale
			skalaNormal = nil
		end
	end

	local function tutup(nama)
		jendela[nama].win.Visible = false
		for i = 1, 2 do
			if slot[i] == nama then slot[i] = nil end
		end
		cekKosong()
	end

	local function buat(nama)
		local win = Instance.new("Frame")
		win.Size = UDim2.fromOffset(WW, WH)
		win.Active = true
		win.ZIndex = 25
		solid(win, "bg0")
		win.Parent = ScreenGui
		corner(win, 20)
		stroke(win, 1.5)
		local sk = Instance.new("UIScale")
		sk.Parent = win

		local kepala = Instance.new("Frame")
		kepala.Size = UDim2.new(1, -50, 0, 34)
		kepala.BackgroundTransparency = 1
		kepala.Active = true
		kepala.ZIndex = 17
		kepala.Parent = win
		lbl(kepala, nama, UDim2.new(1, -16, 1, 0), UDim2.fromOffset(16, 2), C.txt0, 15, Enum.Font.GothamBold)

		local x = darkBtn(win, "X", UDim2.fromOffset(26, 26), UDim2.new(1, -36, 0, 6), 11)
		x.MouseButton1Click:Connect(function() tutup(nama) end)

		local aktif, awal, posAwal
		kepala.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
				aktif, awal, posAwal = i, i.Position, win.Position
			end
		end)
		UserInputService.InputChanged:Connect(function(i)
			if aktif and (i == aktif or i.UserInputType == Enum.UserInputType.MouseMovement) then
				local d = i.Position - awal
				win.Position = UDim2.new(posAwal.X.Scale, posAwal.X.Offset + d.X, posAwal.Y.Scale, posAwal.Y.Offset + d.Y)
			end
		end)
		UserInputService.InputEnded:Connect(function(i)
			if i == aktif or i.UserInputType == Enum.UserInputType.MouseButton1 then aktif = nil end
		end)

		pages[nama].Parent = win
		jendela[nama] = { win = win, sk = sk }
	end

	local tabLama = setTab
	setTab = function(nama)
		if nama == "Home" then
			tabLama(nama)
			for n in pairs(jendela) do pages[n].Visible = true end
			return
		end
		if not jendela[nama] then buat(nama) end
		local j = jendela[nama]
		local s = (slot[1] == nama and 1) or (slot[2] == nama and 2)
		if not s then
			s = (not slot[1] and 1) or (not slot[2] and 2) or giliran
			if slot[s] then tutup(slot[s]) end
			giliran = 3 - s
		end
		slot[s] = nama

		-- kecilkan panel utama supaya muat tiga jendela
		local vp = workspace.CurrentCamera.ViewportSize
		skalaNormal = skalaNormal or currentScale
		currentScale = math.min(skalaNormal, math.clamp(vp.X * 0.48 / W, 0.5, 0.8))
		panelScale.Scale = currentScale
		Panel.Position = UDim2.new(0.5, 0, 0.5, -H * currentScale / 2)
		local sisi = (vp.X - W * currentScale) / 2 - 8
		j.sk.Scale = math.clamp(math.min(sisi / WW, (vp.Y - 20) / WH), 0.5, 1)
		local x = s == 1 and 4 or vp.X - WW * j.sk.Scale - 4
		j.win.Position = UDim2.new(0, x, 0.5, -WH * j.sk.Scale / 2)
		j.win.Visible = true
		pages[nama].Visible = true
		currentTab = nama
		if openHooks[nama] then task.spawn(openHooks[nama]) end
	end

	Panel:GetPropertyChangedSignal("Visible"):Connect(function()
		if not Panel.Visible then
			for n, j in pairs(jendela) do
				if j.win.Visible then tutup(n) end
			end
		end
	end)

	-- kartu Fitur & Tools di Home
	local grid = Instance.new("Frame")
	grid.Size = UDim2.new(1, 0, 0, 0)
	grid.AutomaticSize = Enum.AutomaticSize.Y
	grid.BackgroundTransparency = 1
	grid.ZIndex = 17
	grid.LayoutOrder = -6
	grid.Parent = pages.Home
	local susun = Instance.new("UIGridLayout")
	susun.CellSize = UDim2.new(0.5, -4, 0, 52)
	susun.CellPadding = UDim2.fromOffset(6, 6)
	susun.SortOrder = Enum.SortOrder.LayoutOrder
	susun.Parent = grid

	for i, d in ipairs({
		{ "Library", "LB", "Daftar semua file" },
		{ "Scan", "SC", "Cari file baru" },
		{ "Music", "MS", "Putar lagu" },
		{ "AI", "AI", "Chat asisten" },
		{ "Tools", "TL", "Salin ID, rejoin" },
		{ "Colors", "CL", "Ganti warna" },
	}) do
		local k = makeRow(grid, 52)
		k.LayoutOrder = i
		local ikon = lbl(k, d[2], UDim2.fromOffset(34, 34), UDim2.fromOffset(9, 9), C.txt0, 11, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
		ikon.BackgroundTransparency = 0
		bind(ikon, "BackgroundColor3", "bg3")
		corner(ikon, 9)
		lbl(k, d[1], UDim2.new(1, -58, 0, 16), UDim2.fromOffset(51, 10), C.txt0, 12, Enum.Font.GothamBold)
		lbl(k, d[3], UDim2.new(1, -58, 0, 13), UDim2.fromOffset(51, 29), C.txt2, 9)
		local b = mkBtn(k, "", UDim2.fromScale(1, 1), UDim2.new(), 1)
		b.MouseButton1Click:Connect(function() setTab(d[1]) end)
	end
end)()

;(function()
	-- ===== FIX IMPORT =====
	-- anchor SEBELUM masuk workspace supaya part tidak jatuh
	local masukLama = insertObjects
	insertObjects = function(objs, isRbxl, src)
		for _, o in ipairs(objs) do
			pcall(function()
				local semua = o:GetDescendants()
				table.insert(semua, o)
				for _, p in ipairs(semua) do
					if p:IsA("BasePart") then
						if p:GetAttribute("SL_Anchored") == nil then
							p:SetAttribute("SL_Anchored", p.Anchored)
						end
						p.Anchored = true
					end
				end
			end)
		end
		return masukLama(objs, isRbxl, src)
	end

	-- ambil tiap Item paling luar dari file XML
	local function pecah(xml)
		local hasil, pos, dalam, mulai = {}, 1, 0, 1
		while true do
			local a = xml:find("<", pos, true)
			if not a then break end
			if xml:sub(a, a + 8) == "<![CDATA[" then
				local _, e = xml:find("]]>", a + 9, true)
				pos = (e or #xml) + 1
			elseif xml:find("^<Item[%s>]", a) then
				if dalam == 0 then mulai = a end
				dalam += 1
				pos = a + 5
			elseif xml:sub(a, a + 6) == "</Item>" then
				dalam -= 1
				if dalam == 0 then table.insert(hasil, xml:sub(mulai, a + 6)) end
				pos = a + 7
			else
				pos = a + 1
			end
		end
		return hasil
	end

	local function ambil(path)
		local ok, objs = pcall(function() return game:GetObjects(getcustomasset(path)) end)
		return ok and objs or {}
	end

	local muatLama = loadFile
	loadFile = function(info)
		if not (info.path:lower():match("%.rbxmx$") and getcustomasset and writefile) then
			return muatLama(info)
		end
		local xml = safeReadFile(info.path)
		if not xml then return false, "readfile gagal" end
		local item = pecah(xml)
		local objs = ambil(info.path)
		if #item > #objs then
			-- executor cuma memuat sebagian: muat satu per satu
			local kepala = xml:match("^(.-)<Item[%s>]") or '<roblox version="4">'
			local ekor = (xml:match("<SharedStrings>.-</SharedStrings>") or "") .. "</roblox>"
			objs = {}
			for i, isi in ipairs(item) do
				local tmp = "ALEXSTUDIO_tmp_" .. os.time() .. "_" .. i .. ".rbxmx"
				writefile(tmp, kepala .. isi .. ekor)
				for _, o in ipairs(ambil(tmp)) do table.insert(objs, o) end
				if delfile then pcall(delfile, tmp) end
				if i % 10 == 0 then task.wait() end
			end
		end
		if #objs == 0 then return muatLama(info) end
		local part = 0
		for _, o in ipairs(objs) do
			if o:IsA("BasePart") then part += 1 end
			for _, d in ipairs(o:GetDescendants()) do
				if d:IsA("BasePart") then part += 1 end
			end
		end
		local n = insertObjects(objs, false, {})
		return n > 0, n .. " object, " .. part .. " part"
	end

	-- ===== TEMA SPOTIFY =====
	local HIJAU = Color3.fromRGB(30, 215, 96)
	local HITAM = Color3.fromRGB(0, 0, 0)
	shimmerOn = false
	strokeBase = HIJAU
	guiBase = Color3.fromRGB(18, 18, 18)
	applyTheme()

	local function gaya(o)
		if o:IsA("UIStroke") then
			o.Transparency = 0.85
		elseif o:IsA("TextButton") and o.Text == "IMPORT" then
			o.BackgroundColor3 = HIJAU
			o.TextColor3 = HITAM
			local baris = o.Parent
			if baris.Size.Y.Offset == 44 then
				local nama = baris:FindFirstChildOfClass("TextLabel")
				if nama then
					nama.Position = UDim2.fromOffset(46, 0)
					nama.Size = UDim2.new(1, -126, 1, 0)
					local cover = lbl(baris, "♪", UDim2.fromOffset(32, 32), UDim2.fromOffset(6, 6), HIJAU, 16, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
					cover.BackgroundTransparency = 0
					cover.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
					corner(cover, 6)
				end
			end
		end
	end
	for _, o in ipairs(ScreenGui:GetDescendants()) do gaya(o) end
	ScreenGui.DescendantAdded:Connect(function(o) task.defer(gaya, o) end)

	-- ===== PEMUTAR MUSIK =====
	local page = pages.Music
	for _, o in ipairs(page:GetChildren()) do
		if o:IsA("UIListLayout") or o:IsA("UIPadding") then o:Destroy()
		elseif o:IsA("GuiObject") then o.Visible = false end
	end
	page.AutomaticCanvasSize = Enum.AutomaticSize.None
	page.CanvasSize = UDim2.new()
	page.ScrollingEnabled = false

	local list = Instance.new("ScrollingFrame")
	list.Size = UDim2.new(1, 0, 1, -104)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 3
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ZIndex = 17
	list.Parent = page
	Instance.new("UIListLayout", list).SortOrder = Enum.SortOrder.LayoutOrder

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, 0, 0, 98)
	bar.Position = UDim2.new(0, 0, 1, -100)
	bar.BackgroundColor3 = Color3.fromRGB(36, 36, 36)
	bar.BorderSizePixel = 0
	bar.ZIndex = 17
	bar.Parent = page
	corner(bar, 12)

	local judul = lbl(bar, "Pilih lagu", UDim2.new(1, -20, 0, 18), UDim2.fromOffset(10, 6), C.white, 12, Enum.Font.GothamBold)
	local waktu = lbl(bar, "0:00 / 0:00", UDim2.new(1, -20, 0, 12), UDim2.fromOffset(10, 24), C.txt2, 9)

	local jalur = Instance.new("Frame")
	jalur.Size = UDim2.new(1, -20, 0, 4)
	jalur.Position = UDim2.fromOffset(10, 42)
	jalur.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
	jalur.BorderSizePixel = 0
	jalur.ZIndex = 18
	jalur.Parent = bar
	local isi = Instance.new("Frame")
	isi.Size = UDim2.fromScale(0, 1)
	isi.BackgroundColor3 = HIJAU
	isi.BorderSizePixel = 0
	isi.ZIndex = 19
	isi.Parent = jalur

	local function tombol(teks, x, lebar)
		local b = mkBtn(bar, teks, UDim2.fromOffset(lebar, 36), UDim2.new(0.5, x, 0, 54), 0, C.white, 11)
		b.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
		b.Font = Enum.Font.GothamBold
		corner(b, 18)
		return b
	end
	local turun = tombol("V-", -118, 36)
	local mundur = tombol("|<", -76, 36)
	local play = tombol("PLAY", -34, 68)
	local maju = tombol(">|", 40, 36)
	local naik = tombol("V+", 82, 36)
	play.BackgroundColor3 = HIJAU
	play.TextColor3 = HITAM

	local nomor, jeda = 0, false
	local judulBaris = {}
	local function putar(i)
		nomor = (i - 1) % #MUSIC_LIST + 1
		jeda = false
		playMusic(MUSIC_LIST[nomor][2], MUSIC_LIST[nomor][1])
		judul.Text = MUSIC_LIST[nomor][1]
		for n, l in ipairs(judulBaris) do
			l.TextColor3 = n == nomor and HIJAU or C.white
		end
		local s = currentSound
		s.Ended:Connect(function()
			if s == currentSound then putar(nomor + 1) end
		end)
	end

	for i, lagu in ipairs(MUSIC_LIST) do
		local r = mkBtn(list, "", UDim2.new(1, -6, 0, 38), UDim2.new(), 1)
		r.LayoutOrder = i
		lbl(r, tostring(i), UDim2.fromOffset(24, 38), UDim2.fromOffset(4, 0), C.txt2, 10)
		judulBaris[i] = lbl(r, lagu[1], UDim2.new(1, -36, 1, 0), UDim2.fromOffset(32, 0), C.white, 11, Enum.Font.GothamMedium)
		r.MouseButton1Click:Connect(function() putar(i) end)
	end

	play.MouseButton1Click:Connect(function()
		if not currentSound then putar(math.max(nomor, 1)) return end
		jeda = not jeda
		if jeda then currentSound:Pause() else currentSound:Resume() end
	end)
	mundur.MouseButton1Click:Connect(function() putar(nomor - 1) end)
	maju.MouseButton1Click:Connect(function() putar(nomor + 1) end)
	local function volume(d)
		musicVolume = math.clamp(musicVolume + d, 0, 1)
		if currentSound then currentSound.Volume = musicVolume end
		showToast("Volume " .. math.floor(musicVolume * 100 + 0.5) .. "%", HIJAU)
	end
	turun.MouseButton1Click:Connect(function() volume(-0.1) end)
	naik.MouseButton1Click:Connect(function() volume(0.1) end)

	local function jam(t)
		return string.format("%d:%02d", math.floor(t / 60), math.floor(t % 60))
	end
	local sambung = RunService.Heartbeat:Connect(function()
		local s = currentSound
		play.Text = (s and not jeda) and "PAUSE" or "PLAY"
		local pos, total = s and s.TimePosition or 0, s and s.TimeLength or 0
		isi.Size = UDim2.fromScale(total > 0 and pos / total or 0, 1)
		waktu.Text = jam(pos) .. " / " .. jam(total)
	end)
	ScreenGui.Destroying:Connect(function() sambung:Disconnect() end)
end)()
