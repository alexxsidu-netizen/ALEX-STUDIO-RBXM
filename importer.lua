if not game:IsLoaded() then game.Loaded:Wait() end
local Pl=game:GetService("Players") local RS=game:GetService("ReplicatedStorage") local Hs=game:GetService("HttpService") local Uis=game:GetService("UserInputService") local Ins=game:GetService("InsertService") local Cg=game:GetService("CoreGui") local Ts=game:GetService("TweenService") local Rs=game:GetService("RunService") local Tp=game:GetService("TeleportService") local Ss=game:GetService("SoundService") local LP=Pl.LocalPlayer local CD=pcall(function() return Cg.Name end) and Cg or LP:WaitForChild("PlayerGui")
local VER="v3" _G.MA_IMPORTER_SOURCES=_G.MA_IMPORTER_SOURCES or {}
local C={bg0=Color3.fromRGB(3,3,4),bg1=Color3.fromRGB(8,8,10),bg2=Color3.fromRGB(14,14,18),bg3=Color3.fromRGB(22,22,28),white=Color3.fromRGB(255,255,255),txt0=Color3.fromRGB(245,246,250),txt1=Color3.fromRGB(200,204,216),txt2=Color3.fromRGB(140,146,165),txt3=Color3.fromRGB(85,90,108),accent=Color3.fromRGB(70,130,255),accent2=Color3.fromRGB(140,110,255),darkBlue=Color3.fromRGB(22,42,82),darkBlueH=Color3.fromRGB(38,72,140),ok=Color3.fromRGB(100,220,160),warn=Color3.fromRGB(240,195,105),err=Color3.fromRGB(235,90,90)}
local DS=Color3.fromRGB(0,200,255) local DG=Color3.fromRGB(10,13,24) local sB=DS local gB=DG local SSEQ
local function _d(s) local t={} for w in s:gmatch("[^,]+") do t[#t+1]=string.char(tonumber(w)) end return table.concat(t) end
local TF=_d("65,76,69,88,83,84,85,68,73,79,95,73,109,112,111,114,116,101,114,95,84,104,101,109,101,46,106,115,111,110")
pcall(function() if readfile then local d=Hs:JSONDecode(readfile(TF)) if d.stroke and #d.stroke==3 then sB=Color3.fromRGB(d.stroke[1],d.stroke[2],d.stroke[3]) end if d.gui and #d.gui==3 then gB=Color3.fromRGB(d.gui[1],d.gui[2],d.gui[3]) end end end)
local BLK=Color3.new(0,0,0)
local function dG(b) C.bg0=b;C.bg1=b:Lerp(C.white,0.02);C.bg2=b:Lerp(C.white,0.05);C.bg3=b:Lerp(C.white,0.09) end
local function dS(b) C.accent=b C.darkBlue=b:Lerp(BLK,0.68);C.darkBlueH=b:Lerp(BLK,0.45) local dk=b:Lerp(BLK,0.7);local md=b:Lerp(BLK,0.45);local br=b:Lerp(C.white,0.3)
SSEQ=ColorSequence.new({ColorSequenceKeypoint.new(0,dk),ColorSequenceKeypoint.new(0.35,md),ColorSequenceKeypoint.new(0.5,br),ColorSequenceKeypoint.new(0.65,md),ColorSequenceKeypoint.new(1,dk)}) end
dG(gB);dS(sB)
local function svT() pcall(function() if not writefile then return end
local function ar(c) return {math.floor(c.R*255+0.5),math.floor(c.G*255+0.5),math.floor(c.B*255+0.5)} end
writefile(TF,Hs:JSONEncode({stroke=ar(sB),gui=ar(gB)})) end) end
local tReg={} local rHooks={}
local function bnd(i,p,r) i[p]=C[r];table.insert(tReg,{inst=i,prop=p,role=r}) end
local allFiles={};local totalLoaded=0;local currentTab="Home" local sLog={};local MAXLOG=60
local autoClose=false;local autoLibrary=true;local autoScan=false;local toastsOn=true
local function Buf(str,ao) local S={Offset=0,Source=str,Length=#str,AllowOverflows=(ao==nil and true) or ao}
function S:read(len,sh) len=len or 1;sh=(sh==nil and true) or sh local d=string.sub(self.Source,self.Offset+1,self.Offset+len);if sh then self:seek(len) end;return d end
function S:seek(len) self.Offset=math.clamp(self.Offset+len,0,self.Length) end
function S:readNumber(fmt,sh) fmt=fmt or "I1";local c=self:read(string.packsize(fmt),sh);return string.unpack(fmt,c) end
function S:append(s) self.Source=self.Source..s;self.Length=#self.Source end
function S:toEnd() self.Offset=self.Length end
return S end
local function tI(x) return(x%2==0) and(x/2) or(-(x+1)/2) end
local function rF32(x) x=bit32.rrotate(x,1);return string.unpack(">f",string.pack(">I4",x)) end
local bT={} function bT.String(b) return b:read(b:readNumber("<I4")) end
function bT.Int32(b) return tI(b:readNumber(">I4")) end
function bT.Int64(b) return tI(b:readNumber(">I8")) end
function bT.Float32(b) return rF32(b:readNumber(">I4")) end
function bT.Float64(b) return b:readNumber("<d") end
function bT.InterleaveArrayWithSize(b,count,sz) if count<0 then return Buf("",false) end
local stream=b:read(count*sz);local out=table.create(count) for i=1,count do local ch=table.create(sz) for s=0,sz-1 do local bp=i+(count*s);ch[s+1]=string.sub(stream,bp,bp) end out[i]=table.concat(ch) end return Buf(table.concat(out),false) end
function bT.unsignedIntArray(b,count) if count<1 then return {} end local o=table.create(count);local s=bT.InterleaveArrayWithSize(b,count,4) for i=1,count do o[i]=s:readNumber("<I4") end;return o end
function bT.Int32Array(b,count) if count<1 then return {} end local o=table.create(count);local s=bT.InterleaveArrayWithSize(b,count,4) for i=1,count do o[i]=bT.Int32(s) end;return o end
function bT.Int64Array(b,count) if count<1 then return {} end local o=table.create(count);local s=bT.InterleaveArrayWithSize(b,count,8) for i=1,count do o[i]=bT.Int64(s) end;return o end
function bT.RbxF32Array(b,count) if count<1 then return {} end local o=table.create(count);local s=bT.InterleaveArrayWithSize(b,count,4) for i=1,count do o[i]=bT.Float32(s) end;return o end
function bT.RefArray(b,count) if count<1 then return {} end local o=table.create(count);local refs=bT.Int32Array(b,count);local last=0 for i=1,count do local r=last+refs[i];o[i]=r;last=r end;return o end
local function lz4(data) local is=Buf(data) local cl=string.unpack("<I4",is:read(4)) local dl=string.unpack("<I4",is:read(4)) local rv=string.unpack("<I4",is:read(4)) if rv~=0 then error("not lz4") end
if cl==0 then return is:read(dl) end
local os_=Buf("") repeat local tok=string.byte(is:read()) local ll=bit32.rshift(tok,4);local ml=bit32.band(tok,15)+4 if ll>=15 then repeat local nb=string.byte(is:read());ll=ll+nb until nb~=0xFF end
local lit=is:read(ll);os_:append(lit);os_:toEnd() if os_.Length<dl then local off=string.unpack("<I2",is:read(2)) if ml>=19 then repeat local nb=string.byte(is:read());ml=ml+nb until nb~=0xFF end
os_:seek(-off);local pos=os_.Offset;local mt=os_:read(ml) local ur=os_.LastUnreadBytes or 0;local ex if ur then repeat os_.Offset=pos;ex=os_:read(ur) ur=os_.LastUnreadBytes or 0;mt=mt..ex until ur<=0 end
os_:append(mt);os_:toEnd() end until os_.Length>=dl return os_.Source end
local function b64e(str) local ch="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/" local o={} for i=1,#str,3 do local b0,b1,b2=string.byte(str,i,i+2) local b=bit32.lshift(b0,16)+bit32.lshift(b1 or 0,8)+(b2 or 0) table.insert(o,ch:sub(bit32.extract(b,18,6)+1,bit32.extract(b,18,6)+1)) table.insert(o,ch:sub(bit32.extract(b,12,6)+1,bit32.extract(b,12,6)+1)) table.insert(o,b1 and ch:sub(bit32.extract(b,6,6)+1,bit32.extract(b,6,6)+1) or "=") table.insert(o,b2 and ch:sub(bit32.band(b,63)+1,bit32.band(b,63)+1) or "=") end return table.concat(o) end
local function zstd(s) local z=b64e(s) local j='{"m":null,"t":"buffer","zbase64":"'..z..'"}' return buffer.tostring(Hs:JSONDecode(j)) end
local function parseRBXM(data) local src={} local rb=Buf(data,false) if rb:read(8)~="<roblox!" or rb:read(6)~=string.char(137,255,13,10,26,10) then return src,"Invalid header" end
if rb:read(2)~=(string.char(0)..string.char(0)) then return src,"Invalid version" end
local ccnt=rb:readNumber("<i4");local icnt=rb:readNumber("<i4") local cRefs,vInst,strs,cInfo={},{},{},{}
local EC="END"..string.char(0) local vld={[EC]=true,["INST"]=true,["META"]=true,["PRNT"]=true,["PROP"]=true,["SIGN"]=true,["SSTR"]=true}
for k in pairs(vld) do cInfo[k]={} end
if rb:read(8)~=string.char(0,0,0,0,0,0,0,0) then return src,"Invalid header" end
local idx,lastC=0,nil repeat idx=idx+1 local ck={InternalID=idx,Header=rb:read(4)} if not vld[ck.Header] then return src,"Invalid chunk" end
local lh=rb:read(16,false) local cmp=string.unpack("<I4",string.sub(lh,1,4)) local dec=string.unpack("<I4",string.sub(lh,5,8)) local zc=string.sub(lh,13,16) local dc
if cmp==0 then dc=rb:read(dec+12)
else if zc==string.char(40,181,47,253) then rb:seek(12);dc=zstd(rb:read(cmp))
else dc=lz4(rb:read(cmp+12)) end end
ck.Data=Buf(dc,false);table.insert(cInfo[ck.Header],ck);lastC=ck
until lastC and lastC.Header==EC
for _,ck in ipairs(cInfo["SSTR"] or {}) do local buf=ck.Data if buf:readNumber("<I4")==0 then for i=1,buf:readNumber("<I4") do buf:read(16);strs[i]=bT.String(buf) end end end
for _,ck in ipairs(cInfo["INST"] or {}) do local buf=ck.Data;local cid=buf:readNumber("<I4");local cn=bT.String(buf) if buf:read()=="\1" then return src,"Contains services" end
local cnt=buf:readNumber("<I4");local refs=bT.RefArray(buf,cnt) cRefs[cid]={Name=cn,Sizeof=cnt,Refs=refs} for _,r in ipairs(refs) do vInst[r]={ClassId=cid,ClassName=cn,Ref=r,Properties={},Children={}} end end
for _,ck in ipairs(cInfo["PROP"] or {}) do local buf=ck.Data;local cid=buf:readNumber("<I4");local cref=cRefs[cid] if not cref then return src,"Missing classref" end
local refs=cref.Refs;local sz=cref.Sizeof;local nm=bT.String(buf) if string.byte(buf:read(1,false))==0x1E then buf:seek(1) end
local tid=string.byte(buf:read());local pr={}
if tid==0x01 or tid==0x1D then for i=1,sz do pr[i]=bT.String(buf) end
elseif tid==0x02 then for i=1,sz do pr[i]=buf:read()~=string.char(0) end
elseif tid==0x03 then pr=bT.Int32Array(buf,sz)
elseif tid==0x04 then pr=bT.RbxF32Array(buf,sz)
elseif tid==0x05 then for i=1,sz do pr[i]=bT.Float64(buf) end
else for i=1,sz do if tid==0x13 then pr=bT.RefArray(buf,sz);break else buf:read(4) end end end
if nm=="Source" or nm=="ContentText" then for i,v in ipairs(refs) do if vInst[v] and pr[i] then vInst[v].Properties[nm]=pr[i] end end end end
local function bld(n,p) local s=n.Properties["Source"] or n.Properties["ContentText"] if s and type(s)=="string" and #s>0 then src[p]=s end
for _,c in ipairs(n.Children or {}) do bld(c,p.."."..c.ClassName..":"..(c.Properties["Name"] or "unnamed")) end end
for _,ck in ipairs(cInfo["PRNT"] or {}) do local buf=ck.Data if buf:read()~=string.char(0) then return src,"Invalid PRNT" end
local cnt=buf:readNumber("<I4") local cr=bT.RefArray(buf,cnt);local pr=bT.RefArray(buf,cnt) for i=1,cnt do local c=vInst[cr[i]];local p=vInst[pr[i]] if c and p then table.insert(p.Children,c) end end end
local roots={} for _,i in pairs(vInst) do local hp=false for _,o in pairs(vInst) do for _,c in ipairs(o.Children or {}) do if c.Ref==i.Ref then hp=true;break end end if hp then break end end
if not hp then table.insert(roots,i) end end
for _,r in ipairs(roots) do bld(r,r.ClassName..":"..(r.Properties["Name"] or "root")) end
return src,nil end
local slF=RS:FindFirstChild("StudioLiteFolder") local sFn=slF and slF:FindFirstChild("ServerFunctions")
local function trigLoad(id) if not sFn or not id or id=="" then return end
local i=tostring(id):match("%d+") if i then pcall(function() sFn:InvokeServer("LoadMeshToRuntimeMeshes",tonumber(i)) end) end end
local SLC={}
local function injUI(scr,sm) if not scr:IsA("LuaSourceContainer") then return end
local pth=scr.ClassName..":"..scr.Name local rs=sm and sm[pth] if not rs then pcall(function() rs=scr.Source end) end
if rs and #rs>0 then local np=string.char(0);rs=rs:gsub(np.."*$","") else rs="-- Source tidak ditemukan." end
_G.MA_IMPORTER_SOURCES[scr]=rs local UT=rs if #UT>150000 then UT="-- Source terlalu panjang.\n\n"..string.sub(UT,1,150000).."\n\n... [TERPOTONG]" end
local etb=scr:FindFirstChild("SL_CodeTextBox") if etb then etb.Text=UT if scr.ClassName=="ModuleScript" then local ro=scr:FindFirstChild("SL_1ReadOnly");if ro then ro.ContentText=UT;ro.Text=UT end end return end
if not sFn then return end
local mp={Script="InsertScriptScript",LocalScript="InsertLocalScriptLocalScript",ModuleScript="InsertModuleScriptModuleScript"} local an=mp[scr.ClassName];if not an then return end
if not SLC[an] then pcall(function() sFn:InvokeServer("LoadAssetToPlayerGui",an) local gf=LP:WaitForChild("PlayerGui"):WaitForChild(an,3) if gf then SLC[an]={} for _,c in ipairs(gf:GetChildren()) do table.insert(SLC[an],c:Clone()) end sFn:InvokeServer("ClearAssetFromPlayerGui",an) end end) end
if not SLC[an] then return end
pcall(function() for _,c in ipairs(SLC[an]) do c:Clone().Parent=scr end
local tb=scr:FindFirstChild("SL_CodeTextBox") if tb then tb.Text=UT if scr.ClassName=="ModuleScript" then local ro=scr:FindFirstChild("SL_1ReadOnly");if ro then ro.ContentText=UT;ro.Text=UT end end end end) end
local function injAll(root,sm) if not root then return 0 end
local lst={} if root:IsA("LuaSourceContainer") then table.insert(lst,root) end
for _,d in ipairs(root:GetDescendants()) do if d:IsA("LuaSourceContainer") then table.insert(lst,d) end end
local cnt=0 for _,s in ipairs(lst) do pcall(injUI,s,sm);cnt=cnt+1;task.wait(0.02) end return cnt end
local function applySLProps(obj) if not obj then return end
pcall(function() if obj:IsA("BasePart") then local oa=obj.Anchored;local oc=obj.CanCollide;obj.Anchored=true if obj:GetAttribute("SL_Anchored")==nil then obj:SetAttribute("SL_Anchored",oa) end if obj:GetAttribute("SL_CanCollide")==nil then obj:SetAttribute("SL_CanCollide",oc) end end end)
for _,c in ipairs(obj:GetChildren()) do applySLProps(c) end end
local function loadAssetsToSL(obj) local function scan(n) pcall(function() if n:IsA("MeshPart") then trigLoad(n.MeshId);trigLoad(n.TextureID)
elseif n:IsA("Decal") or n:IsA("Texture") then trigLoad(n.Texture)
elseif n:IsA("SpecialMesh") then trigLoad(n.MeshId);trigLoad(n.TextureId)
elseif n:IsA("Clothing") or n:IsA("ShirtGraphic") then trigLoad(n.ClassName=="ShirtGraphic" and n.Graphic or n[n.ClassName.."Template"])
elseif n:IsA("UnionOperation") or n:IsA("PartOperation") then trigLoad(n.AssetId) end end)
for _,c in ipairs(n:GetChildren()) do scan(c) end end scan(obj) end
local SVCM={Workspace=workspace,ReplicatedStorage=RS,ReplicatedFirst=game:GetService("ReplicatedFirst"),StarterGui=game:GetService("StarterGui"),StarterPack=game:GetService("StarterPack"),StarterPlayer=game:GetService("StarterPlayer"),Lighting=game:GetService("Lighting"),SoundService=Ss,ServerScriptService=_G.sss or RS,ServerStorage=_G.ss or RS,Teams=RS,Chat=RS}
local function insertObjects(objs,isRbxl,sm) local cnt=0 for _,obj in ipairs(objs) do pcall(function() local tgt=(isRbxl and(SVCM[obj.ClassName] or SVCM[obj.Name])) or workspace if tgt==workspace and obj:IsA("Service") then tgt=RS end
if isRbxl and tgt~=workspace then for _,ch in ipairs(obj:GetChildren()) do pcall(function() ch.Parent=tgt;injAll(ch,sm);applySLProps(ch);loadAssetsToSL(ch);cnt=cnt+1 end) task.wait(0.01) end
else obj.Parent=tgt;injAll(obj,sm);applySLProps(obj);loadAssetsToSL(obj);cnt=cnt+1 end end) end return cnt end
local function safeRF(p) if not readfile then return nil end;local ok,d=pcall(readfile,p);return ok and d or nil end
local function loadFile(fi) local isR=fi.ftype=="RBXL" local data=safeRF(fi.path) if not data or #data==0 then return false,"readfile gagal" end
local sm={} if not isR then local ok,s=pcall(parseRBXM,data);if ok and s then sm=s end end
if isR then if getcustomasset then local ok1,aid=pcall(getcustomasset,fi.path) if ok1 and aid then local ok2,objs=pcall(function() return game:GetObjects(aid) end) if ok2 and objs and #objs>0 then return true,insertObjects(objs,isR,sm).." object(s) loaded" end end end
local ok3,o3=pcall(function() return game:GetObjects("rbxasset://"..fi.path) end) if ok3 and o3 and #o3>0 then return true,insertObjects(o3,isR,sm).." object(s) loaded" end
return false,"RBXL: Delta mungkin tidak support load place file lokal" end
if getcustomasset then local ok1,aid=pcall(getcustomasset,fi.path) if ok1 and aid then local ok2,objs=pcall(function() return game:GetObjects(aid) end) if ok2 and objs and #objs>0 then return true,insertObjects(objs,isR,sm).." object(s) loaded" end end end
local ok3,o3=pcall(function() return game:GetObjects("rbxasset://"..fi.path) end) if ok3 and o3 and #o3>0 then return true,insertObjects(o3,isR,sm).." object(s) loaded" end
return false,"Semua metode load gagal" end
local function safeLF(p) if not listfiles then return nil end;local ok,f=pcall(listfiles,p);return ok and f or nil end
local function getFN(p) return p:match("([^/]+)$") or p end
local function getFT(n) n=n:lower() if n:match("%.rbxl") or n:match("%.rbxlx") then return "RBXL" elseif n:match("%.rbxm") or n:match("%.rbxmx") then return "RBXM" end return nil end
local function lksF(p) return not getFN(p):match("%.[%a%d]+") end
local SCPATHS={"workspace","Delta/workspace","delta/workspace","Android/Delta/workspace","/sdcard/Delta/workspace","/sdcard/Android/Delta/workspace","../workspace",".",""}
local function scanDeep(fld,dep,res,seen) if dep>4 or seen[fld] then return end;seen[fld]=true local lst=safeLF(fld);if not lst then return end
for _,p in ipairs(lst) do local nm=getFN(p);local ft=getFT(nm) if ft and not seen[p] then seen[p]=true;table.insert(res,{name=nm,path=p,ftype=ft,folder=fld})
elseif lksF(p) then scanDeep(p,dep+1,res,seen) end end end
local function scanAll() local res,seen={},{} for _,p in ipairs(SCPATHS) do if safeLF(p) then scanDeep(p,0,res,seen) end end return res end
local FF=_d("65,76,69,88,83,84,85,68,73,79,95,73,109,112,111,114,116,101,114,95,70,97,118,111,114,105,116,101,115,46,106,115,111,110")
local favorites={} pcall(function() if readfile then local d=readfile(FF) local t=Hs:JSONDecode(d) for _,p in ipairs(t) do favorites[p]=true end end end)
local function saveFav() pcall(function() if not writefile then return end
local arr={} for p in pairs(favorites) do table.insert(arr,p) end writefile(FF,Hs:JSONEncode(arr)) end) end
local function cntFav() local n=0 for _ in pairs(favorites) do n=n+1 end return n end
for _,nm in ipairs({"MA_Importer","ALEXSTUDIO_Importer"}) do if CD:FindFirstChild(nm) then CD[nm]:Destroy() end end
if _G.ALEXSTUDIO_SHIMMER_CONN then pcall(function() _G.ALEXSTUDIO_SHIMMER_CONN:Disconnect() end) end
local shimmers={};local shimMul=1;local shimOn=true
local function addShim(g,sp,ph) table.insert(shimmers,{g=g,s=sp,p=ph or 0}) end
local shimT=0 _G.ALEXSTUDIO_SHIMMER_CONN=Rs.Heartbeat:Connect(function(dt) if not shimOn then return end
shimT=shimT+dt*shimMul for i=#shimmers,1,-1 do local e=shimmers[i] if e.g and e.g.Parent then e.g.Offset=Vector2.new(((shimT*e.s+e.p)%2)-1,0) else table.remove(shimmers,i) end end end)
local tP,sT,rStats,rFavs,logEv,addHist,doScn
local function copyClip(t) t=tostring(t or "") if t=="" then return false end
if setclipboard then local ok=pcall(setclipboard,t) if ok then return true end end
if toclipboard then local ok=pcall(toclipboard,t) if ok then return true end end
if writefile then local ok=pcall(writefile,"ALEXSTUDIO_Clipboard.txt",t) if ok then return true end end
return false end
local W,H=620,360
local SG=Instance.new("ScreenGui") SG.Name=_d("65,76,69,88,83,84,85,68,73,79,95,73,109,112,111,114,116,101,114")
SG.ResetOnSpawn=false SG.IgnoreGuiInset=true;SG.DisplayOrder=999 SG.ZIndexBehavior=Enum.ZIndexBehavior.Sibling SG.Parent=CD
local ordN=0 local function nOrd() ordN=ordN+1;return ordN end
local function crn(p,r) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,r or 12);c.Parent=p;return c end
local function strk(p,th) local s=Instance.new("UIStroke");s.Color=C.white;s.Thickness=th or 1.5 s.Transparency=0;s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;s.Parent=p
local g=Instance.new("UIGradient");g.Name="ALEXSTUDIOShine";g.Color=SSEQ;g.Rotation=120;g.Parent=s addShim(g,0.45,math.random()*2);return s,g end
local function sld(p,role) role=role or "bg2";p.BackgroundTransparency=0;p.BorderSizePixel=0 bnd(p,"BackgroundColor3",role) end
local function lbl(par,txt,sz,pos,col,fs,fnt,xa) local l=Instance.new("TextLabel") l.Size=sz;l.Position=pos;l.BackgroundTransparency=1
l.Text=txt;l.TextColor3=col or C.txt1;l.TextSize=fs or 11 l.Font=fnt or Enum.Font.Gotham;l.TextXAlignment=xa or Enum.TextXAlignment.Left
l.TextTruncate=Enum.TextTruncate.AtEnd;l.ZIndex=18;l.Parent=par;return l end
local function mBtn(par,txt,sz,pos,tr,tc,fs) local b=Instance.new("TextButton") b.Size=sz;b.Position=pos;b.BackgroundColor3=C.white;b.BackgroundTransparency=tr
b.BorderSizePixel=0;b.Text=txt;b.TextColor3=tc or C.txt0;b.TextSize=fs or 11 b.Font=Enum.Font.GothamMedium;b.AutoButtonColor=false;b.ZIndex=19 b.Parent=par;return b end
local function aHov(o,n,h) o.MouseEnter:Connect(function() Ts:Create(o,TweenInfo.new(0.15),{BackgroundTransparency=h}):Play() end)
o.MouseLeave:Connect(function() Ts:Create(o,TweenInfo.new(0.15),{BackgroundTransparency=n}):Play() end) end
local function aHovC(o,nR,hR) o.MouseEnter:Connect(function() Ts:Create(o,TweenInfo.new(0.15),{BackgroundColor3=C[hR]}):Play() end)
o.MouseLeave:Connect(function() Ts:Create(o,TweenInfo.new(0.15),{BackgroundColor3=C[nR]}):Play() end) end
local function dBtn(par,txt,sz,pos,fs) local b=mBtn(par,txt,sz,pos,0,C.txt0,fs) bnd(b,"BackgroundColor3","darkBlue") crn(b,14);strk(b,1.2);aHovC(b,"darkBlue","darkBlueH") return b end
local toast=Instance.new("Frame") toast.Size=UDim2.new(0,240,0,34);toast.Position=UDim2.new(0.5,-120,1,10) sld(toast,"bg0");toast.ZIndex=60;toast.Parent=SG crn(toast,17);strk(toast,1.5)
local tTxt=Instance.new("TextLabel") tTxt.Size=UDim2.new(1,-20,1,0);tTxt.Position=UDim2.new(0,10,0,0) tTxt.BackgroundTransparency=1;tTxt.Text="";tTxt.TextColor3=C.txt0
tTxt.Font=Enum.Font.GothamMedium;tTxt.TextSize=11 tTxt.TextTruncate=Enum.TextTruncate.AtEnd;tTxt.ZIndex=61;tTxt.Parent=toast
local tId=0 local function showToast(msg,col) if not toastsOn then return end
tId=tId+1;local my=tId tTxt.Text=msg;tTxt.TextColor3=col or C.txt0
Ts:Create(toast,TweenInfo.new(0.3,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Position=UDim2.new(0.5,-120,1,-50)}):Play()
task.delay(2.2,function() if my~=tId then return end
Ts:Create(toast,TweenInfo.new(0.25,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.new(0.5,-120,1,10)}):Play() end) end
local TBtn=mBtn(SG,"ALEX",UDim2.new(0,46,0,46),UDim2.new(0,710,0,38),0,C.txt0,11) sld(TBtn,"bg0");TBtn.Font=Enum.Font.GothamBold crn(TBtn,23);strk(TBtn,2) aHovC(TBtn,"bg0","bg3")
local ADot=Instance.new("Frame") ADot.Size=UDim2.new(0,9,0,9);ADot.Position=UDim2.new(1,-11,0,2) ADot.BackgroundColor3=C.txt3;ADot.BorderSizePixel=0 ADot.ZIndex=21;ADot.Parent=TBtn crn(ADot,10)
do local ds=Instance.new("UIStroke");ds.Thickness=1.5;ds.Parent=ADot;bnd(ds,"Color","bg0") end
local Pan=Instance.new("Frame") Pan.Name="MainPanel";Pan.Size=UDim2.new(0,W,0,H) Pan.AnchorPoint=Vector2.new(0.5,0);Pan.Position=UDim2.new(0.5,0,0.5,-H/2)
sld(Pan,"bg0");Pan.Visible=false;Pan.ZIndex=15;Pan.Parent=SG crn(Pan,22);strk(Pan,2.5)
local pScl=Instance.new("UIScale");pScl.Parent=Pan local minS,maxS,stpS=0.5,1.6,0.1
local function fitS() local cam=workspace.CurrentCamera local vp=cam and cam.ViewportSize or Vector2.new(1280,720) return math.clamp(math.min((vp.X-24)/W,(vp.Y-24)/H),minS,1) end
local baseS=fitS();local curS=baseS pScl.Scale=curS
local hdr=Instance.new("Frame") hdr.Size=UDim2.new(1,-20,0,46);hdr.Position=UDim2.new(0,10,0,10)
sld(hdr,"bg1");hdr.ZIndex=16;hdr.Parent=Pan crn(hdr,16);strk(hdr,1.5)
lbl(hdr,"ALEX STUDIO",UDim2.new(1,-120,0,20),UDim2.new(0,16,0,5),C.txt0,14,"GothamBold","Left")
lbl(hdr,"RBXM Importer  "..VER,UDim2.new(1,-120,0,14),UDim2.new(0,16,0,25),C.txt2,10,"Gotham","Left")
local MinB=mBtn(hdr,"-",UDim2.new(0,28,0,28),UDim2.new(1,-70,0.5,-14),1,C.txt1,18) crn(MinB,14);aHov(MinB,1,0.85)
local ClsB=mBtn(hdr,"X",UDim2.new(0,28,0,28),UDim2.new(1,-38,0.5,-14),1,C.txt1,12) crn(ClsB,14);aHov(ClsB,1,0.85)
local bdy=Instance.new("Frame") bdy.Size=UDim2.new(1,0,1,-64);bdy.Position=UDim2.new(0,0,0,64) bdy.BackgroundTransparency=1;bdy.ZIndex=16;bdy.Parent=Pan
local sbar=Instance.new("Frame") sbar.Size=UDim2.new(0,150,1,-10);sbar.Position=UDim2.new(0,10,0,0) sld(sbar,"bg1");sbar.ZIndex=16;sbar.Parent=bdy crn(sbar,18);strk(sbar,1.5)
local sbScr=Instance.new("ScrollingFrame") sbScr.Size=UDim2.new(1,-8,1,-16);sbScr.Position=UDim2.new(0,4,0,8) sbScr.BackgroundTransparency=1;sbScr.BorderSizePixel=0
sbScr.ScrollBarThickness=2;bnd(sbScr,"ScrollBarImageColor3","accent") sbScr.CanvasSize=UDim2.new(0,0,0,0);sbScr.AutomaticCanvasSize=Enum.AutomaticSize.Y
sbScr.ZIndex=17;sbScr.Parent=sbar
local sbPad=Instance.new("UIPadding") sbPad.PaddingLeft=UDim.new(0,4);sbPad.PaddingRight=UDim.new(0,6) sbPad.PaddingTop=UDim.new(0,2);sbPad.PaddingBottom=UDim.new(0,4) sbPad.Parent=sbScr
local sbLay=Instance.new("UIListLayout") sbLay.Padding=UDim.new(0,3);sbLay.SortOrder=Enum.SortOrder.LayoutOrder;sbLay.Parent=sbScr
local cFrm=Instance.new("Frame") cFrm.Size=UDim2.new(1,-180,1,-10);cFrm.Position=UDim2.new(0,170,0,0) sld(cFrm,"bg1");cFrm.ZIndex=16;cFrm.Parent=bdy crn(cFrm,18);strk(cFrm,1.5)
local cTitle=lbl(cFrm,"HOME",UDim2.new(1,-120,0,14),UDim2.new(0,16,0,12),C.txt2,10,"GothamMedium","Left")
local fCntL=lbl(cFrm,"0 FILES",UDim2.new(0,100,0,14),UDim2.new(1,-112,0,12),C.txt3,10,"GothamMedium","Right")
local function nPage(kind) if kind=="plain" then local p=Instance.new("Frame") p.Size=UDim2.new(1,-24,1,-40);p.Position=UDim2.new(0,12,0,34)
p.BackgroundTransparency=1;p.ZIndex=17;p.Visible=false;p.Parent=cFrm return p end
local p=Instance.new("ScrollingFrame") p.Size=UDim2.new(1,-24,1,-40);p.Position=UDim2.new(0,12,0,34) p.BackgroundTransparency=1;p.BorderSizePixel=0
p.ScrollBarThickness=3;bnd(p,"ScrollBarImageColor3","accent") p.CanvasSize=UDim2.new(0,0,0,0);p.AutomaticCanvasSize=Enum.AutomaticSize.Y
p.ZIndex=17;p.Visible=false;p.Parent=cFrm local l=Instance.new("UIListLayout");l.Padding=UDim.new(0,8);l.SortOrder=Enum.SortOrder.LayoutOrder;l.Parent=p
local pad=Instance.new("UIPadding") pad.PaddingLeft=UDim.new(0,2);pad.PaddingTop=UDim.new(0,2) pad.PaddingRight=UDim.new(0,7);pad.PaddingBottom=UDim.new(0,6) pad.Parent=p return p end
local MENU={{section="MAIN"},{name="Home"},{name="Scan"},{name="Library"},{name="Favorites"},{section="DATA"},{name="History"},{name="Folders"},{name="Log"},
{section="SYSTEM"},{name="Diagnostics"},{name="Tools"},{section="MEDIA"},{name="Music"},{name="AI"},{section="OTHER"},{name="Colors"},{name="Appearance"},{name="Settings"},{name="Help"},{name="About"}}
local pages={} for _,m in ipairs(MENU) do if m.name then pages[m.name]=nPage(m.name=="Library" and "plain" or "scroll") end end
local function mkRow(par,h) local f=Instance.new("Frame") f.Size=UDim2.new(1,0,0,h);sld(f,"bg2");f.ZIndex=17;f.LayoutOrder=nOrd() f.Parent=par;crn(f,14);strk(f,1.2) aHovC(f,"bg2","bg3") return f end
local function infoRow(par,ttl,val,vc) local f=mkRow(par,38) lbl(f,ttl,UDim2.new(0.5,-14,1,0),UDim2.new(0,14,0,0),C.txt1,11,"GothamMedium","Left")
local v=lbl(f,val,UDim2.new(0.5,-14,1,0),UDim2.new(0.5,0,0,0),vc or C.txt0,11,"GothamBold","Right") return f,v end
local function actRow(par,ttl,desc,cb) local f=mkRow(par,54) lbl(f,ttl,UDim2.new(1,-50,0,18),UDim2.new(0,14,0,9),C.txt0,13,"GothamBold","Left")
lbl(f,desc,UDim2.new(1,-50,0,14),UDim2.new(0,14,0,30),C.txt2,10,"Gotham","Left")
local arr=lbl(f,">",UDim2.new(0,24,1,0),UDim2.new(1,-30,0,0),C.accent,16,"GothamBold","Center") bnd(arr,"TextColor3","accent")
local b=mBtn(f,"",UDim2.new(1,0,1,0),UDim2.new(0,0,0,0),1,C.txt0,11) crn(b,14) b.MouseButton1Click:Connect(cb) return f end
local function txtRow(par,txt,h) local f=mkRow(par,h or 44) local t=Instance.new("TextLabel") t.Size=UDim2.new(1,-24,1,-8);t.Position=UDim2.new(0,12,0,4)
t.BackgroundTransparency=1;t.Text=txt;t.TextColor3=C.txt1 t.Font=Enum.Font.Gotham;t.TextSize=11;t.TextWrapped=true
t.TextXAlignment=Enum.TextXAlignment.Left;t.TextYAlignment=Enum.TextYAlignment.Center t.ZIndex=18;t.Parent=f return f end
local function mkTog(row,def,cb) local on=def local sw=Instance.new("TextButton") sw.Size=UDim2.new(0,44,0,24);sw.Position=UDim2.new(1,-58,0.5,-12)
sw.BackgroundTransparency=0;sw.BorderSizePixel=0 sw.Text="";sw.AutoButtonColor=false;sw.ZIndex=19;sw.Parent=row crn(sw,12);strk(sw,1.2)
local kb=Instance.new("Frame") kb.Size=UDim2.new(0,18,0,18);kb.Position=UDim2.new(0,3,0.5,-9) kb.BackgroundColor3=C.txt2;kb.BorderSizePixel=0;kb.ZIndex=20;kb.Parent=sw crn(kb,9)
local function rnd(an) local ti=TweenInfo.new(an and 0.2 or 0,Enum.EasingStyle.Quad)
Ts:Create(kb,ti,{Position=on and UDim2.new(1,-21,0.5,-9) or UDim2.new(0,3,0.5,-9),BackgroundColor3=on and C.white or C.txt2}):Play()
Ts:Create(sw,ti,{BackgroundColor3=on and C.darkBlueH or C.bg0}):Play() end
sw.MouseButton1Click:Connect(function() on=not on;rnd(true);cb(on) end) rnd(false) table.insert(rHooks,function() rnd(false) end) end
local function setRow(par,ttl,desc,def,cb) local f=mkRow(par,56) lbl(f,ttl,UDim2.new(1,-90,0,18),UDim2.new(0,14,0,9),C.txt0,13,"GothamBold","Left")
lbl(f,desc,UDim2.new(1,-90,0,14),UDim2.new(0,14,0,30),C.txt2,10,"Gotham","Left") mkTog(f,def,cb) return f end
local logRows,histRows={},{}
actRow(pages.Log,"Clear Log","Hapus semua catatan aktivitas",function() for _,r in ipairs(logRows) do r:Destroy() end logRows={};sLog={} end)
actRow(pages.History,"Clear History","Hapus riwayat import",function() for _,r in ipairs(histRows) do r:Destroy() end histRows={} end)
logEv=function(msg,col) local en=os.date("%H:%M:%S").."  "..msg table.insert(sLog,en) if #sLog>MAXLOG then table.remove(sLog,1) end
local l=Instance.new("TextLabel") l.Size=UDim2.new(1,0,0,24);sld(l,"bg2");l.LayoutOrder=nOrd()
l.Text=en;l.TextColor3=col or C.txt1;l.Font=Enum.Font.Gotham;l.TextSize=10
l.TextXAlignment=Enum.TextXAlignment.Left;l.TextTruncate=Enum.TextTruncate.AtEnd l.ZIndex=18;l.Parent=pages.Log crn(l,8)
local pd=Instance.new("UIPadding");pd.PaddingLeft=UDim.new(0,10);pd.PaddingRight=UDim.new(0,10);pd.Parent=l
table.insert(logRows,l) if #logRows>MAXLOG then local f=table.remove(logRows,1);if f then f:Destroy() end end end
addHist=function(nm,ok,msg) local f=mkRow(pages.History,40) lbl(f,nm,UDim2.new(1,-90,0,16),UDim2.new(0,12,0,4),C.txt0,11,"GothamBold","Left")
lbl(f,os.date("%H:%M:%S").." - "..tostring(msg),UDim2.new(1,-90,0,14),UDim2.new(0,12,0,21),C.txt3,9,"Gotham","Left")
lbl(f,ok and "OK" or "FAIL",UDim2.new(0,60,1,0),UDim2.new(1,-70,0,0),ok and C.ok or C.err,11,"GothamBold","Right")
table.insert(histRows,f) if #histRows>MAXLOG then local fr=table.remove(histRows,1);if fr then fr:Destroy() end end end
local tabBtns={} local openHooks={}
sT=function(nm) currentTab=nm cTitle.Text=string.upper(nm) for n,pg in pairs(pages) do pg.Visible=(n==nm) end
for n,b in pairs(tabBtns) do local act=(n==nm) Ts:Create(b,TweenInfo.new(0.18),{BackgroundTransparency=act and 0 or 1}):Play()
b.TextColor3=act and C.txt0 or C.txt2 b.Font=act and Enum.Font.GothamBold or Enum.Font.GothamMedium end
if openHooks[nm] then pcall(openHooks[nm]) end end
for _,m in ipairs(MENU) do if m.section then local s=lbl(sbScr,"  "..m.section,UDim2.new(1,0,0,18),UDim2.new(0,0,0,0),C.txt3,9,"GothamBold","Left") s.LayoutOrder=nOrd()
else local n=m.name local b=Instance.new("TextButton") b.Size=UDim2.new(1,0,0,32);b.LayoutOrder=nOrd() b.BackgroundTransparency=1;b.BorderSizePixel=0
bnd(b,"BackgroundColor3","darkBlue") b.Text=n;b.TextSize=12;b.Font=Enum.Font.GothamMedium;b.TextColor3=C.txt2
b.TextXAlignment=Enum.TextXAlignment.Left;b.AutoButtonColor=false b.ZIndex=18;b.Parent=sbScr crn(b,10)
local pad=Instance.new("UIPadding");pad.PaddingLeft=UDim.new(0,14);pad.Parent=b
b.MouseButton1Click:Connect(function() sT(n) end) tabBtns[n]=b end end
do local f=mkRow(pages.Home,60) lbl(f,"ALEX STUDIO",UDim2.new(1,-28,0,22),UDim2.new(0,14,0,8),C.txt0,16,"GothamBold","Left")
local sub=lbl(f,"RBXM / RBXL Importer  "..VER,UDim2.new(1,-28,0,14),UDim2.new(0,14,0,34),C.accent,10,"GothamMedium","Left") bnd(sub,"TextColor3","accent") end
local exN="Unknown" pcall(function() if identifyexecutor then exN=tostring((identifyexecutor())) end end)
infoRow(pages.Home,"Executor",exN) infoRow(pages.Home,"Place ID",tostring(game.PlaceId))
local _,hFV=infoRow(pages.Home,"Files Found","0") local _,hLV=infoRow(pages.Home,"Imported (sesi ini)","0") local _,hFaV=infoRow(pages.Home,"Favorites",tostring(cntFav()))
rStats=function() hFV.Text=tostring(#allFiles) hLV.Text=tostring(totalLoaded) hFaV.Text=tostring(cntFav()) end
openHooks.Home=function() rStats() end
local scnRow=mkRow(pages.Scan,58) local scnTtl=lbl(scnRow,"Scan Files",UDim2.new(1,-50,0,18),UDim2.new(0,14,0,10),C.txt0,13,"GothamBold","Left")
lbl(scnRow,"Cari file .rbxm / .rbxl di workspace executor",UDim2.new(1,-50,0,14),UDim2.new(0,14,0,31),C.txt2,10,"Gotham","Left")
do local a=lbl(scnRow,">",UDim2.new(0,24,1,0),UDim2.new(1,-30,0,0),C.accent,16,"GothamBold","Center") bnd(a,"TextColor3","accent") end
local scnBtn=mBtn(scnRow,"",UDim2.new(1,0,1,0),UDim2.new(0,0,0,0),1,C.txt0,11) crn(scnBtn,14)
local prgC=mkRow(pages.Scan,92) local prgT=lbl(prgC,"READY",UDim2.new(1,-28,0,16),UDim2.new(0,14,0,10),C.txt1,12,"GothamBold","Left")
local prgBg=Instance.new("Frame") prgBg.Size=UDim2.new(1,-28,0,10);prgBg.Position=UDim2.new(0,14,0,34) sld(prgBg,"bg0");prgBg.ZIndex=18;prgBg.Parent=prgC crn(prgBg,5);strk(prgBg,1)
local prgFl=Instance.new("Frame") prgFl.Size=UDim2.new(0,0,1,0) prgFl.BackgroundColor3=C.white;prgFl.BorderSizePixel=0 prgFl.ZIndex=19;prgFl.Parent=prgBg crn(prgFl,5)
local prgGr=Instance.new("UIGradient") prgGr.Color=ColorSequence.new(C.darkBlue,C.accent);prgGr.Parent=prgFl
local prgPc=lbl(prgC,"0%",UDim2.new(1,-28,0,12),UDim2.new(0,14,0,50),C.txt2,10,"GothamBold","Right")
local infB=Instance.new("Frame") infB.Size=UDim2.new(1,-28,0,16);infB.Position=UDim2.new(0,14,0,68) infB.BackgroundTransparency=1;infB.ZIndex=18;infB.Parent=prgC
local flInf=lbl(infB,"FILES 0",UDim2.new(0,80,1,0),UDim2.new(0,0,0,0),C.txt2,10,"GothamBold","Left")
local ldInf=lbl(infB,"LOADED 0",UDim2.new(0,90,1,0),UDim2.new(0,90,0,0),C.txt2,10,"GothamBold","Left")
local stInf=lbl(infB,"IDLE",UDim2.new(0,80,1,0),UDim2.new(1,-80,0,0),C.txt3,10,"GothamBold","Right")
local lSR=Instance.new("Frame") lSR.Size=UDim2.new(1,0,0,34);lSR.Position=UDim2.new(0,0,0,0) sld(lSR,"bg2");lSR.ZIndex=17;lSR.Parent=pages.Library crn(lSR,14);
local sStrk=strk(lSR,1.2)
local lSI=Instance.new("TextBox") lSI.Size=UDim2.new(1,-24,1,0);lSI.Position=UDim2.new(0,14,0,0) lSI.BackgroundTransparency=1;lSI.Text=""
lSI.PlaceholderText="Search files..." lSI.PlaceholderColor3=C.txt3 lSI.TextColor3=C.txt0;lSI.Font=Enum.Font.Gotham
lSI.TextSize=11;lSI.TextXAlignment=Enum.TextXAlignment.Left lSI.ClearTextOnFocus=false;lSI.ZIndex=18;lSI.Parent=lSR
lSI.Focused:Connect(function() Ts:Create(sStrk,TweenInfo.new(0.2),{Thickness=2.5}):Play() end)
lSI.FocusLost:Connect(function() Ts:Create(sStrk,TweenInfo.new(0.2),{Thickness=1.2}):Play() end)
local lFS=Instance.new("ScrollingFrame") lFS.Size=UDim2.new(1,0,1,-42);lFS.Position=UDim2.new(0,0,0,42) lFS.BackgroundTransparency=1;lFS.BorderSizePixel=0
lFS.ScrollBarThickness=3;bnd(lFS,"ScrollBarImageColor3","accent") lFS.ScrollBarImageTransparency=0.2
lFS.CanvasSize=UDim2.new(0,0,0,0);lFS.AutomaticCanvasSize=Enum.AutomaticSize.Y lFS.ZIndex=17;lFS.Parent=pages.Library
local lFL=Instance.new("UIListLayout") lFL.Padding=UDim.new(0,6);lFL.SortOrder=Enum.SortOrder.LayoutOrder lFL.Parent=lFS
local lFP=Instance.new("UIPadding") lFP.PaddingLeft=UDim.new(0,2);lFP.PaddingRight=UDim.new(0,7) lFP.PaddingTop=UDim.new(0,2);lFP.PaddingBottom=UDim.new(0,4) lFP.Parent=lFS
local function mkEmp(par,txt) local e=Instance.new("TextLabel") e.Size=UDim2.new(1,0,0,70);e.LayoutOrder=0 e.BackgroundTransparency=1;e.Text=txt
e.TextColor3=C.txt3;e.Font=Enum.Font.Gotham e.TextSize=11;e.TextWrapped=true e.TextXAlignment=Enum.TextXAlignment.Center;e.TextYAlignment=Enum.TextYAlignment.Center
e.ZIndex=18;e.Parent=par return e end
local lEmp=mkEmp(lFS,"Belum ada file.\nBuka menu Scan lalu tekan Scan Files.")
local favEmp=mkEmp(pages.Favorites,"Belum ada favorit.\nTekan SAVE pada file di Library.")
local allCards={};local favCards={}
local function bldCard(fi,par,reg,eLbl) eLbl.Visible=false local row=Instance.new("Frame") row.Size=UDim2.new(1,0,0,50);sld(row,"bg2");row.LayoutOrder=nOrd()
row.ZIndex=18;row.Parent=par crn(row,14);local rStrk=strk(row,1.2)
local ent={fileInfo=fi,row=row} table.insert(reg,ent) aHovC(row,"bg2","bg3")
row.MouseEnter:Connect(function() Ts:Create(rStrk,TweenInfo.new(0.15),{Thickness=2.2}):Play() end)
row.MouseLeave:Connect(function() Ts:Create(rStrk,TweenInfo.new(0.15),{Thickness=1.2}):Play() end)
local bdg=Instance.new("Frame") bdg.Size=UDim2.new(0,40,0,20);bdg.Position=UDim2.new(0,10,0.5,-10) sld(bdg,"bg0");bdg.ZIndex=19;bdg.Parent=row crn(bdg,8);strk(bdg,1)
local bdgL=Instance.new("TextLabel") bdgL.Size=UDim2.new(1,0,1,0);bdgL.BackgroundTransparency=1 bdgL.Text=fi.ftype;bdgL.Font=Enum.Font.GothamBold;bdgL.TextSize=9
bdgL.ZIndex=20;bdgL.Parent=bdg if fi.ftype=="RBXL" then bdgL.TextColor3=C.accent2 else bnd(bdgL,"TextColor3","accent") end
local nmL=Instance.new("TextLabel") nmL.Size=UDim2.new(1,-184,0,16);nmL.Position=UDim2.new(0,58,0,9) nmL.BackgroundTransparency=1;nmL.Text=fi.name
nmL.TextColor3=C.txt0;nmL.Font=Enum.Font.GothamBold nmL.TextSize=11;nmL.TextXAlignment=Enum.TextXAlignment.Left nmL.TextTruncate=Enum.TextTruncate.AtEnd;nmL.ZIndex=19;nmL.Parent=row
local pL=Instance.new("TextLabel") pL.Size=UDim2.new(1,-184,0,12);pL.Position=UDim2.new(0,58,0,27) pL.BackgroundTransparency=1;pL.Text=fi.path
pL.TextColor3=C.txt3;pL.Font=Enum.Font.Gotham pL.TextSize=9;pL.TextXAlignment=Enum.TextXAlignment.Left pL.TextTruncate=Enum.TextTruncate.AtEnd;pL.ZIndex=19;pL.Parent=row
local favB=mBtn(row,"SAVE",UDim2.new(0,42,0,26),UDim2.new(1,-124,0.5,-13),0,C.txt2,8) favB.Font=Enum.Font.GothamBold crn(favB,13);strk(favB,1)
local function setFavL() local on=favorites[fi.path]==true favB.Text=on and "SAVED" or "SAVE" favB.BackgroundColor3=on and C.darkBlueH or C.bg0 favB.TextColor3=on and C.white or C.txt2 end
ent.setFav=setFavL setFavL()
favB.MouseButton1Click:Connect(function() if favorites[fi.path] then favorites[fi.path]=nil showToast("Dihapus dari Favorites",C.warn)
else favorites[fi.path]=true showToast("Disimpan ke Favorites",C.ok) end
saveFav() for _,e in ipairs(allCards) do if e.setFav then e.setFav() end end setFavL() rStats() if par==pages.Favorites then rFavs() end end)
local selB=mBtn(row,"IMPORT",UDim2.new(0,66,0,26),UDim2.new(1,-74,0.5,-13),0,C.txt0,9) selB.Font=Enum.Font.GothamBold bnd(selB,"BackgroundColor3","darkBlue")
crn(selB,13);strk(selB,1.2) aHovC(selB,"darkBlue","darkBlueH")
selB.MouseButton1Click:Connect(function() if selB.Text=="LOADING..." then return end
selB.Text="LOADING...";selB.TextColor3=C.txt2 stInf.Text="IMPORTING";stInf.TextColor3=C.warn
task.spawn(function() local ok,msg=loadFile(fi) addHist(fi.name,ok,msg) if ok then
selB.Text="DONE";selB.TextColor3=C.white selB.BackgroundColor3=Color3.fromRGB(30,100,70) totalLoaded=totalLoaded+1
ldInf.Text="LOADED "..totalLoaded stInf.Text="OK";stInf.TextColor3=C.ok showToast("Berhasil: "..fi.name,C.ok) rStats()
if autoClose then task.delay(0.8,function() tP(false) end) end
else selB.Text="FAIL";selB.TextColor3=C.err selB.BackgroundColor3=Color3.fromRGB(70,20,20) stInf.Text="FAILED";stInf.TextColor3=C.err
showToast("Gagal: "..tostring(msg),C.err) end
task.wait(1.5) selB.Text="IMPORT";selB.TextColor3=C.txt0 selB.BackgroundColor3=C.darkBlue end) end) end
rFavs=function() for _,c in ipairs(pages.Favorites:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end favCards={}
local lst={} for p in pairs(favorites) do table.insert(lst,p) end table.sort(lst)
for _,p in ipairs(lst) do local nm=getFN(p) bldCard({name=nm,path=p,ftype=getFT(nm) or "RBXM",folder=""},pages.Favorites,favCards,favEmp) end
favEmp.Visible=(#lst==0) end
openHooks.Favorites=function() rFavs() end
local function filtCards(q) q=q:lower():gsub("^%s*",""):gsub("%s*$","") local anyV=false
for _,e in ipairs(allCards) do local n=e.fileInfo.name:lower();local p=e.fileInfo.path:lower()
local v=q=="" or n:find(q,1,true) or p:find(q,1,true) e.row.Visible=v and true or false;if v then anyV=true end end
lEmp.Visible=not anyV end
lSI:GetPropertyChangedSignal("Text"):Connect(function() filtCards(lSI.Text) end)
local fVals={} for _,p in ipairs(SCPATHS) do local _,v=infoRow(pages.Folders,p=="" and "(root)" or p,"-",C.txt2) table.insert(fVals,{path=p,lbl=v}) end
openHooks.Folders=function() for _,e in ipairs(fVals) do local ok=safeLF(e.path)~=nil e.lbl.Text=ok and "ACCESSIBLE" or "N/A" e.lbl.TextColor3=ok and C.ok or C.txt3 end end
do local chks={{"readfile",typeof(readfile)=="function"},{"writefile",typeof(writefile)=="function"},{"listfiles",typeof(listfiles)=="function"},
{"getcustomasset",typeof(getcustomasset)=="function"},{"hookfunction",typeof(hookfunction)=="function"},{"hookmetamethod",typeof(hookmetamethod)=="function"},
{"getrenv",typeof(getrenv)=="function"},{"checkcaller",typeof(checkcaller)=="function"},{"setclipboard",typeof(setclipboard)=="function"},
{"loadstring",typeof(loadstring)=="function"},{"Studio Lite (ServerFunctions)",sFn~=nil}}
for _,c in ipairs(chks) do infoRow(pages.Diagnostics,c[1],c[2] and "YES" or "NO",c[2] and C.ok or C.err) end end
actRow(pages.Tools,"Copy Place ID","Salin Place ID ke clipboard",function() if copyClip(tostring(game.PlaceId)) then showToast("Place ID disalin",C.ok) else showToast("Clipboard tidak didukung",C.err) end end)
actRow(pages.Tools,"Copy Job ID","Salin Job ID server ke clipboard",function() if copyClip(tostring(game.JobId)) then showToast("Job ID disalin",C.ok) else showToast("Clipboard tidak didukung",C.err) end end)
actRow(pages.Tools,"Rejoin Server","Masuk ulang ke server ini",function() showToast("Rejoining...",C.warn) pcall(function()
if #Pl:GetPlayers()<=1 then LP:Kick("\nRejoining...") task.wait() Tp:Teleport(game.PlaceId,LP)
else Tp:TeleportToPlaceInstance(game.PlaceId,game.JobId,LP) end end) end)
actRow(pages.Tools,"Clear Source Cache","Kosongkan cache source script hasil import",function() local n=0
for k in pairs(_G.MA_IMPORTER_SOURCES) do _G.MA_IMPORTER_SOURCES[k]=nil;n=n+1 end showToast("Cache dibersihkan ("..n..")",C.ok) end)
actRow(pages.Tools,"Reset Panel Position","Kembalikan panel ke tengah layar",function() Pan.Position=UDim2.new(0.5,0,0.5,-H/2) showToast("Posisi panel direset",C.ok) end)
actRow(pages.Tools,"Destroy GUI","Hapus GUI dan hentikan animasi",function() pcall(function() if _G.ALEXSTUDIO_SHIMMER_CONN then _G.ALEXSTUDIO_SHIMMER_CONN:Disconnect() end end)
pcall(function() for _,s in ipairs(Ss:GetChildren()) do if s:IsA("Sound") and s.Name=="ALEXSTUDIO_Music" then s:Destroy() end end end) SG:Destroy() end)
local ML={{"DJ Drop No Lie","97212310868241"},{"DJ Boxing On The Star","139049085515888"},{"DJ Drop The Bass","109749726405984"},{"DJ Propaganda","135356574120184"},{"DJ Party People","83777453179914"},{"DJ Shake That","109184193897016"},{"DJ Wake Up","116358628732093"},{"DJ Boomerang","109207664651325"},{"DJ Party Song","95158960995959"},{"DJ Low Track","94197925697408"},{"DJ Crazy Dope","110936152657534"},{"DJ Phut Hon","85427648559465"},{"DJ Baile Funk 10","71524249419499"},{"DJ Madu Dan Garam","74810971700392"},{"DJ Sound Horeg Prindavan","108298274142964"},{"DJ India","75732729256441"},{"DJ Sayang Culik Aku Dong","127620210026197"},{"DJ Khalayan Tingkat Tinggi","85857435480264"},{"DJ Jamilah Aisyah","116255319981650"},{"DJ Tabole Bale","104207837699519"},{"DJ Coba Coba","77533933904801"},{"DJ Mejikuhibinui","84272432192031"},{"DJ Party Shaker","118390472006859"},{"DJ Lu Mampu Ga Bos","90145710334449"},{"DJ Jika Tidak Hari Ini","96077163288111"},{"DJ Pusing Palak Barbie","16662832435"},{"DJ Galaxy","109025172796477"},{"DJ Wale Babu","112443233864493"},{"DJ Kangen Banget","106291412410472"},{"DJ Mati Aku Dikejar Cinta","99275097706406"},{"DJ Pargoy Cenat Cenut","111530724718992"},{"DJ Funkot Stesu Stesu","105935548669522"},{"DJ Funkot Velocity","127548536837903"},{"DJ Mantap Mantap","76319653516761"},{"DJ Lupa Lupa Ingat","104291477079374"},{"DJ Turn The Music","1844008189"},{"DJ Fiesta","73257575772632"},{"DJ Mexico King","101608805472261"},{"DJ Ee Ee Kenceng Banget","101419525809543"},{"DJ Black Hole","117574079633196"},{"LZEN - Million Stars Stadium","71026986293665"},{"LZEN - I Close My Eyes","118946667355787"},{"LZEN - Red Eyes V1","113593609443956"},{"LZEN - Chinese R&B Mix","113593609443956"},{"LZEN - Hiphop V2","95902344232769"},{"LZEN - Bopex","123022794586021"},{"LZEN - The Awakening Lights","71525240256488"},{"DJ Berita","70401088482074"}}
local curSnd,curMRow=nil,nil local mVol=0.5 local mLoop=true
local function stopMusic() if curSnd then pcall(function() curSnd:Stop() curSnd:Destroy() end) curSnd=nil end
if curMRow and curMRow.setPlaying then pcall(function() curMRow.setPlaying(false) end) end curMRow=nil end
local function playMusic(id,nm,rO) stopMusic() local snd=Instance.new("Sound") snd.SoundId="rbxassetid://"..tostring(id) snd.Volume=mVol snd.Looped=mLoop snd.Name="ALEXSTUDIO_Music" snd.Parent=Ss
pcall(function() snd:Play() end) curSnd=snd curMRow=rO if rO and rO.setPlaying then rO.setPlaying(true) end showToast("Playing: "..nm,C.ok) end
do local f=mkRow(pages.Music,60) lbl(f,"Music Player",UDim2.new(1,-28,0,22),UDim2.new(0,14,0,8),C.txt0,16,"GothamBold","Left")
local s=lbl(f,#ML.." lagu DJ siap diputar",UDim2.new(1,-28,0,14),UDim2.new(0,14,0,34),C.accent,10,"GothamMedium","Left") bnd(s,"TextColor3","accent") end
do local f=mkRow(pages.Music,56) lbl(f,"Volume",UDim2.new(0,80,0,18),UDim2.new(0,14,0,9),C.txt0,13,"GothamBold","Left")
lbl(f,"Geser untuk atur volume",UDim2.new(0,240,0,14),UDim2.new(0,14,0,30),C.txt2,10,"Gotham","Left")
local vD=lbl(f,"50%",UDim2.new(0,52,0,18),UDim2.new(1,-66,0,19),C.accent,12,"GothamBold","Right") bnd(vD,"TextColor3","accent")
local vB=Instance.new("Frame") vB.Size=UDim2.new(1,-160,0,10);vB.Position=UDim2.new(0,100,0.5,-5) sld(vB,"bg0");vB.ZIndex=18;vB.Parent=f crn(vB,5);strk(vB,1)
local vF=Instance.new("Frame") vF.Size=UDim2.new(0.5,0,1,0) vF.BackgroundColor3=C.white;vF.BorderSizePixel=0 vF.ZIndex=19;vF.Parent=vB crn(vF,5)
local vg=Instance.new("UIGradient") vg.Color=ColorSequence.new(C.darkBlue,C.accent);vg.Parent=vF
local vH=Instance.new("TextButton") vH.Size=UDim2.new(1,0,1,4);vH.Position=UDim2.new(0,0,0,-2) vH.BackgroundTransparency=1;vH.Text="" vH.ZIndex=21;vH.Parent=vB
local drg=false local function setV() local m=Uis:GetMouseLocation() local rel=(m.X-vB.AbsolutePosition.X)/math.max(vB.AbsoluteSize.X,1) rel=math.clamp(rel,0,1)
mVol=rel vF.Size=UDim2.new(rel,0,1,0) vD.Text=math.floor(rel*100).."%" if curSnd then curSnd.Volume=rel end end
vH.MouseButton1Down:Connect(function() drg=true;setV() end)
Uis.InputChanged:Connect(function(i) if drg and(i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then setV() end end)
Uis.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drg=false end end)
table.insert(rHooks,function() vg.Color=ColorSequence.new(C.darkBlue,C.accent) end) end
actRow(pages.Music,"Stop Music","Hentikan musik yang sedang diputar",function() stopMusic();showToast("Music stopped",C.warn) end)
setRow(pages.Music,"Loop Music","Putar musik secara berulang otomatis",true,function(v) mLoop=v if curSnd then curSnd.Looped=v end end)
for _,en in ipairs(ML) do local nm,id=en[1],en[2] local f=mkRow(pages.Music,48) lbl(f,nm,UDim2.new(1,-100,0,16),UDim2.new(0,14,0,6),C.txt0,11,"GothamBold","Left")
lbl(f,"ID: "..id,UDim2.new(1,-100,0,14),UDim2.new(0,14,0,25),C.txt3,9,"Gotham","Left")
local pB=mBtn(f,"PLAY",UDim2.new(0,74,0,26),UDim2.new(1,-82,0.5,-13),0,C.txt0,10) pB.Font=Enum.Font.GothamBold bnd(pB,"BackgroundColor3","darkBlue") crn(pB,13);strk(pB,1.2) aHovC(pB,"darkBlue","darkBlueH")
local rO={} rO.setPlaying=function(ip) if ip then pB.Text="STOP";pB.BackgroundColor3=Color3.fromRGB(150,50,50) else pB.Text="PLAY";pB.BackgroundColor3=C.darkBlue end end
pB.MouseButton1Click:Connect(function() if curMRow==rO then stopMusic();showToast("Music stopped",C.warn) else playMusic(id,nm,rO) end end) end
do
local AI={chatRows={},maxH=60,lastT=nil}
local KB={
{kw={"scan","cari file","scan file"},pr=10,ans=function() sT("Scan");task.spawn(doScn);return "🔍 Scan dimulai! Aku cari file RBXM/RBXL di workspace." end},
{kw={"home","beranda"},pr=8,ans=function() sT("Home");return "🏠 Pindah ke Home." end},
{kw={"library","daftar file","buka library"},pr=8,ans=function() sT("Library");return "📚 Buka Library. Tekan IMPORT untuk load file." end},
{kw={"music","musik","lagu","buka music"},pr=8,ans=function() sT("Music");return "🎵 Buka Music Player. Ada 48 lagu DJ!" end},
{kw={"theme","tema","warna","ganti warna"},pr=8,ans=function() sT("Colors");return "🎨 Buka menu Colors untuk ganti UIStroke & GUI." end},
{kw={"tools","tool","alat"},pr=8,ans=function() sT("Tools");return "🔧 Buka Tools." end},
{kw={"stop","matikan musik","stop musik"},pr=10,ans=function() if stopMusic then stopMusic() end;return "⏹️ Musik dimatikan." end},
{kw={"stats","statistik","info"},pr=9,ans=function() return string.format("📊 Stats:\n• Files: %d\n• Imported: %d\n• Favorites: %d\n• Lagu DJ: %d",#allFiles,totalLoaded,cntFav(),#(ML or {})) end},
{kw={"hi","hai","halo","hello","hei"},pr=3,ans=function() local h=tonumber(os.date("%H")) or 12 local g=(h<11 and "pagi" or h<15 and "siang" or h<19 and "sore" or "malam") return "👋 Selamat "..g.."! Aku ALEX STUDIO Assistant. Ketik /help untuk lihat perintah." end},
{kw={"terima kasih","thanks","thx","makasih","tq"},pr=3,ans=function() return "😊 Sama-sama! Senang bisa bantu." end},
{kw={"siapa kamu","kamu siapa","nama kamu"},pr=5,ans=function() return "🤖 Aku ALEX STUDIO Assistant — asisten lokal di ALEX STUDIO Importer.\nBisa bantu: scan, import, musik, theme, dan troubleshooting." end},
{kw={"semangat","energik","hype","party","pesta","dansa"},pr=5,ans=function() return "🎉 Party vibes:\n• DJ Party People\n• DJ Party Shaker\n• DJ Drop The Bass\n• DJ Fiesta\n• DJ Boxing On The Star" end},
{kw={"santai","chill","relax","tenang"},pr=5,ans=function() return "😌 Chill vibes:\n• LZEN - I Close My Eyes\n• LZEN - Chinese R&B Mix\n• LZEN - The Awakening Lights" end},
{kw={"sedih","galau","patah hati","mellow"},pr=5,ans=function() return "💔 Galau vibes:\n• DJ Kangen Banget\n• DJ Mati Aku Dikejar Cinta\n• LZEN - I Close My Eyes" end},
{kw={"india","bollywood"},pr=5,ans=function() return "🪔 India:\n• DJ India\n• DJ Wale Babu\n• DJ Propaganda" end},
{kw={"funkot"},pr=5,ans=function() return "🎛️ Funkot:\n• DJ Funkot Stesu Stesu\n• DJ Funkot Velocity\n• DJ Pusing Palak Barbie" end},
{kw={"lzen"},pr=5,ans=function() return "🎼 LZEN tracks:\n• Million Stars Stadium\n• I Close My Eyes\n• Bopex\n• The Awakening Lights\n• Hiphop V2" end},
{kw={"rekomendasi","saran","pilih lagu","lagu apa","lagu bagus","lagu enak"},pr=4,ans=function() return "🎵 Top picks:\n• DJ Phut Hon\n• DJ Baile Funk 10\n• DJ Mejikuhibinui\n• LZEN - Bopex\n• DJ Black Hole" end},
{kw={"berapa lagu","jumlah lagu","total lagu"},pr=5,ans=function() return "🎵 Ada "..#(ML or {}).." lagu DJ siap diputar!" end},
{kw={"cara import","gimana import","gagal import","import gagal","gimana cara pakai"},pr=7,ans=function() return "📖 Cara import:\n1. Taruh file .rbxm/.rbxl di workspace Delta\n2. Menu Scan → Scan Files\n3. Menu Library → tekan IMPORT\n4. Kalau gagal, cek Diagnostics & Folders" end},
{kw={"cara pakai","tutorial","panduan","how to"},pr=6,ans=function() return "📚 Panduan:\n• Scan — cari file\n• Library — import\n• Music — putar lagu\n• Colors — ganti warna\n• Tools — rejoin, copy ID\n• Diagnostics — cek executor" end},
{kw={"favorit","favorites","simpan"},pr=5,ans=function() return "⭐ Tekan SAVE di file (menu Library) untuk simpan ke Favorites." end},
{kw={"tidak bisa","error","gagal","bermasalah"},pr=5,ans=function() return "🔧 Troubleshooting:\n1. Cek Diagnostics — pastikan readfile & getcustomasset OK\n2. Cek Folders — apakah workspace bisa diakses\n3. Coba restart Delta\n4. Cek ukuran file (maks ~10MB)" end},
{kw={"version","versi","v26"},pr=5,ans=function() return "📦 ALEX STUDIO "..VER.." — Music Player + AI Assistant." end},
{kw={"place id","placeid"},pr=5,ans=function() return "🌍 Place ID: "..tostring(game.PlaceId) end},
{kw={"executor","delta","executor apa"},pr=5,ans=function() return "⚙️ Executor: "..(exN or "Unknown") end},
{kw={"berapa file","jumlah file"},pr=5,ans=function() return "📁 Ada "..#allFiles.." file ditemukan (scan dulu kalau kosong)." end},
{kw={"berapa imported","file yang sudah di import"},pr=5,ans=function() return "✅ Sudah import "..totalLoaded.." file di sesi ini." end},
{kw={"copy","salin","klik untuk copy"},pr=6,ans=function() return "📋 Cara copy:\n• Klik bubble chat → teks otomatis tersalin\n• Atau tekan tombol 📋 di bubble\n• Notifikasi akan muncul kalau berhasil" end},
{kw={"/help","perintah","command","bisa apa","fitur"},pr=9,ans=function() return "🎯 Perintah & fitur:\n\n📌 /scan — scan file\n🎵 /music — buka music\n🎨 /theme — ganti warna\n⏹ /stop — stop musik\n📊 /stats — statistik\n📋 /help — bantuan\n\nAtau tanya bebas soal importer, musik, dll!" end},
}
local function norm(s) s=tostring(s or ""):lower() s=s:gsub("^%s+",""):gsub("%s+$","") s=s:gsub("[%p]+"," ") s=s:gsub("%s+"," ") return s end
local function mScore(txt,kw) txt=norm(txt) kw=norm(kw) if kw=="" then return 0 end
if txt==kw then return 100 end
local pat="%f[%w]"..kw:gsub("%s+","%%s+").."%f[%W]" if txt:find(pat) then return 80 end
if txt:find(kw,1,true) then return 50 end
local tk={} for w in kw:gmatch("%S+") do tk[#tk+1]=w end
local h=0 for _,w in ipairs(tk) do if txt:find(w,1,true) then h=h+1 end end
if h>0 and #tk>0 then return math.floor((h/#tk)*40) end return 0 end
local function aiResp(inp) local txt=norm(inp) if txt=="" then return "Ketik sesuatu dulu ya 😊" end
local best,bSc=nil,0 for _,e in ipairs(KB) do for _,kw in ipairs(e.kw) do local sc=mScore(txt,kw)+(e.pr or 1)*2 if sc>bSc then best,bSc=e,sc end end end
if best and bSc>=15 then local ok,res=pcall(best.ans) if ok and res then return res end end
local a,op,b=txt:match("(%d+)%s*([%+%-%*/x])%s*(%d+)") if a and op and b then a,b=tonumber(a),tonumber(b)
if op=="+" then return "🧮 "..a.." + "..b.." = "..(a+b) end
if op=="-" then return "🧮 "..a.." - "..b.." = "..(a-b) end
if op=="*" or op=="x" then return "🧮 "..a.." × "..b.." = "..(a*b) end
if op=="/" and b~=0 then return "🧮 "..a.." ÷ "..b.." = "..string.format("%.2f",a/b) end end
local fb={"🤔 Hmm, aku belum paham. Coba ketik /help.","❓ Coba tanya dengan kata lain, atau ketik /help.","💡 Aku masih belajar! Coba: scan, music, theme, atau stats.","🔍 Coba tanya soal: scan file, musik DJ, ganti tema, atau troubleshooting.","📖 Ketik /help untuk lihat semua perintah yang bisa aku lakukan."}
return fb[math.random(#fb)] end
local aiScr=Instance.new("ScrollingFrame") aiScr.Size=UDim2.new(1,0,1,-100);aiScr.Position=UDim2.new(0,0,0,0) aiScr.BackgroundTransparency=1;aiScr.BorderSizePixel=0
aiScr.ScrollBarThickness=3;bnd(aiScr,"ScrollBarImageColor3","accent") aiScr.CanvasSize=UDim2.new(0,0,0,0) aiScr.AutomaticCanvasSize=Enum.AutomaticSize.Y
aiScr.ScrollBarImageTransparency=0.2 aiScr.ZIndex=17 aiScr.Parent=pages.AI
local aiLay=Instance.new("UIListLayout") aiLay.Padding=UDim.new(0,6);aiLay.SortOrder=Enum.SortOrder.LayoutOrder aiLay.Parent=aiScr
local aiPad=Instance.new("UIPadding") aiPad.PaddingLeft=UDim.new(0,2);aiPad.PaddingRight=UDim.new(0,7) aiPad.PaddingTop=UDim.new(0,4);aiPad.PaddingBottom=UDim.new(0,4) aiPad.Parent=aiScr
local function mkCpyB(par,getT) local btn=Instance.new("TextButton") btn.Size=UDim2.new(0,22,0,22);btn.Position=UDim2.new(1,-26,0,4)
btn.BackgroundColor3=C.bg0;btn.BackgroundTransparency=0.2 btn.BorderSizePixel=0;btn.Text="📋" btn.TextColor3=C.txt2;btn.Font=Enum.Font.GothamBold;btn.TextSize=11
btn.AutoButtonColor=false;btn.ZIndex=21;btn.Parent=par
local cc=Instance.new("UICorner");cc.CornerRadius=UDim.new(0,8);cc.Parent=btn
local bb=Instance.new("UIStroke");bb.Color=C.white;bb.Thickness=1;bb.Transparency=0.7;bb.Parent=btn
btn.MouseEnter:Connect(function() Ts:Create(btn,TweenInfo.new(0.15),{BackgroundColor3=C.darkBlueH,TextColor3=C.white}):Play() end)
btn.MouseLeave:Connect(function() Ts:Create(btn,TweenInfo.new(0.15),{BackgroundColor3=C.bg0,TextColor3=C.txt2}):Play() end)
btn.MouseButton1Click:Connect(function() local txt=getT() if copyClip(txt) then btn.Text="✓";btn.TextColor3=C.ok showToast("Teks tersalin!",C.ok)
task.delay(1.2,function() if btn and btn.Parent then btn.Text="📋";btn.TextColor3=C.txt2 end end)
else showToast("Gagal copy — pakai tombol manual",C.err) end end) return btn end
local function addBub(txt,isU) local bub=Instance.new("Frame") bub.Size=UDim2.new(0.88,0,0,0) bub.AutomaticSize=Enum.AutomaticSize.Y bub.LayoutOrder=nOrd()
bub.ZIndex=18;bub.Parent=aiScr bub.AnchorPoint=isU and Vector2.new(1,0) or Vector2.new(0,0) bub.Position=isU and UDim2.new(1,0,0,0) or UDim2.new(0,0,0,0)
if isU then bnd(bub,"BackgroundColor3","darkBlue") else sld(bub,"bg2") end
crn(bub,12) strk(bub,1) local pad=Instance.new("UIPadding") local pR=isU and 14 or 32
pad.PaddingLeft=UDim.new(0,12);pad.PaddingRight=UDim.new(0,pR) pad.PaddingTop=UDim.new(0,8);pad.PaddingBottom=UDim.new(0,8) pad.Parent=bub
local lT=Instance.new("TextLabel") lT.Size=UDim2.new(1,0,0,0) lT.AutomaticSize=Enum.AutomaticSize.Y lT.BackgroundTransparency=1 lT.Text=txt
lT.TextColor3=isU and C.white or C.txt0 lT.Font=Enum.Font.Gotham;lT.TextSize=11 lT.TextWrapped=true lT.TextXAlignment=Enum.TextXAlignment.Left
lT.TextYAlignment=Enum.TextYAlignment.Top lT.ZIndex=19;lT.Parent=bub
if not isU then mkCpyB(bub,function() return txt end) end
local cB=Instance.new("TextButton") cB.Size=UDim2.new(1,0,1,0) cB.BackgroundTransparency=1 cB.Text="" cB.ZIndex=17 cB.Parent=bub
cB.MouseButton1Click:Connect(function() if copyClip(txt) then showToast("Teks tersalin!",C.ok) end end)
table.insert(AI.chatRows,bub) if #AI.chatRows>AI.maxH then local o=table.remove(AI.chatRows,1) if o then o:Destroy() end end
task.wait() aiScr.CanvasPosition=Vector2.new(0,aiScr.AbsoluteCanvasSize.Y) end
local aiBar=Instance.new("Frame") aiBar.Size=UDim2.new(1,0,0,40);aiBar.Position=UDim2.new(0,0,1,-92) sld(aiBar,"bg2");aiBar.ZIndex=17;aiBar.Parent=pages.AI crn(aiBar,14);
local aiStk=strk(aiBar,1.2)
local aiIn=Instance.new("TextBox") aiIn.Size=UDim2.new(1,-100,1,0);aiIn.Position=UDim2.new(0,14,0,0) aiIn.BackgroundTransparency=1;aiIn.Text=""
aiIn.PlaceholderText="Ketik pesan... (klik bubble untuk copy)" aiIn.PlaceholderColor3=C.txt3 aiIn.TextColor3=C.txt0;aiIn.Font=Enum.Font.Gotham
aiIn.TextSize=11;aiIn.TextXAlignment=Enum.TextXAlignment.Left aiIn.ClearTextOnFocus=false;aiIn.ZIndex=18;aiIn.Parent=aiBar
aiIn.Focused:Connect(function() Ts:Create(aiStk,TweenInfo.new(0.2),{Thickness=2.5}):Play() end)
aiIn.FocusLost:Connect(function() Ts:Create(aiStk,TweenInfo.new(0.2),{Thickness=1.2}):Play() end)
local aiSB=mBtn(aiBar,"SEND",UDim2.new(0,68,0,26),UDim2.new(1,-76,0.5,-13),0,C.txt0,10) aiSB.Font=Enum.Font.GothamBold bnd(aiSB,"BackgroundColor3","darkBlue") crn(aiSB,13);strk(aiSB,1.2) aHovC(aiSB,"darkBlue","darkBlueH")
local qR=Instance.new("Frame") qR.Size=UDim2.new(1,0,0,42);qR.Position=UDim2.new(0,0,1,-48) qR.BackgroundTransparency=1;qR.ZIndex=17;qR.Parent=pages.AI
local ql=Instance.new("UIListLayout") ql.FillDirection=Enum.FillDirection.Horizontal ql.Padding=UDim.new(0,5);ql.SortOrder=Enum.SortOrder.LayoutOrder ql.VerticalAlignment=Enum.VerticalAlignment.Center ql.Parent=qR
local function mkChip(txt,w) local c=Instance.new("TextButton") c.Size=UDim2.new(0,w or 68,0,28);c.BackgroundTransparency=0 bnd(c,"BackgroundColor3","bg0")
c.Text=txt;c.TextColor3=C.txt1 c.Font=Enum.Font.GothamBold;c.TextSize=9 c.AutoButtonColor=false;c.ZIndex=18;c.Parent=qR crn(c,14);strk(c,1)
c.MouseEnter:Connect(function() Ts:Create(c,TweenInfo.new(0.15),{BackgroundColor3=C.bg3}):Play() end)
c.MouseLeave:Connect(function() Ts:Create(c,TweenInfo.new(0.15),{BackgroundColor3=C.bg0}):Play() end)
c.MouseButton1Click:Connect(function() aiIn.Text=txt aiIn:CaptureFocus() end) return c end
mkChip("scan") mkChip("musik") mkChip("stats") mkChip("help") mkChip("party") mkChip("chill")
local function sendAI() local msg=aiIn.Text if msg=="" or msg:match("^%s*$") then return end
aiIn.Text="" addBub(msg,true) task.wait(0.2) local resp=aiResp(msg) addBub("🤖 "..resp,false) end
aiSB.MouseButton1Click:Connect(sendAI) aiIn.FocusLost:Connect(function(e) if e then sendAI() end end)
local aiGr=false openHooks.AI=function() if not aiGr then aiGr=true task.wait(0.2) addBub("🤖 Halo! Aku ALEX STUDIO Assistant.",false) task.wait(0.35)
addBub("Aku bisa bantu:\n• Scan file — ketik: scan\n• Putar musik — ketik: musik\n• Ganti tema — ketik: theme\n• Lihat stats — ketik: stats\n\n💡 Klik bubble-ku untuk COPY teks!",false) end end
end
local function appTh() dG(gB);dS(sB) for i=#tReg,1,-1 do local e=tReg[i] if e.inst.Parent==nil then table.remove(tReg,i)
else pcall(function() e.inst[e.prop]=C[e.role] end) end end
for _,e in ipairs(shimmers) do if e.g and e.g.Parent then e.g.Color=SSEQ end end
prgGr.Color=ColorSequence.new(C.darkBlue,C.accent) for _,e in ipairs(allCards) do if e.setFav then pcall(e.setFav) end end
for _,e in ipairs(favCards) do if e.setFav then pcall(e.setFav) end end for _,fn in ipairs(rHooks) do pcall(fn) end end
local function cEq(a,b) return math.floor(a.R*255+0.5)==math.floor(b.R*255+0.5) and math.floor(a.G*255+0.5)==math.floor(b.G*255+0.5) and math.floor(a.B*255+0.5)==math.floor(b.B*255+0.5) end
local function setSC(c,n) sB=c;appTh();svT() end
local function setGC(c,n) gB=c;appTh();svT() end
local SP={{"Blue",Color3.fromRGB(70,130,255)},{"Cyan",Color3.fromRGB(50,210,230)},{"Emerald",Color3.fromRGB(60,220,140)},{"Lime",Color3.fromRGB(160,230,60)},{"Gold",Color3.fromRGB(245,190,60)},{"Orange",Color3.fromRGB(255,140,50)},{"Red",Color3.fromRGB(240,70,70)},{"Pink",Color3.fromRGB(255,100,180)},{"Violet",Color3.fromRGB(150,100,255)},{"White",Color3.fromRGB(235,235,245)}}
local GP={{"Pitch Black",Color3.fromRGB(3,3,4)},{"Charcoal",Color3.fromRGB(22,22,26)},{"Graphite",Color3.fromRGB(34,34,38)},{"Navy",Color3.fromRGB(6,10,28)},{"Slate",Color3.fromRGB(18,22,32)},{"Midnight",Color3.fromRGB(14,6,28)},{"Forest",Color3.fromRGB(4,18,12)},{"Teal",Color3.fromRGB(4,20,24)},{"Maroon",Color3.fromRGB(24,6,8)},{"Brown",Color3.fromRGB(22,14,8)}}
local function presR(par,ttl,prs,getC,onP) local f=mkRow(par,96) lbl(f,ttl,UDim2.new(1,-28,0,16),UDim2.new(0,14,0,8),C.txt0,13,"GothamBold","Left")
local grd=Instance.new("Frame") grd.Size=UDim2.new(1,-28,0,58);grd.Position=UDim2.new(0,14,0,32) grd.BackgroundTransparency=1;grd.ZIndex=18;grd.Parent=f
local gl=Instance.new("UIGridLayout") gl.CellSize=UDim2.new(0,30,0,26);gl.CellPadding=UDim2.new(0,6,0,6) gl.SortOrder=Enum.SortOrder.LayoutOrder;gl.Parent=grd
local its={} for i,p in ipairs(prs) do local b=Instance.new("TextButton") b.LayoutOrder=i;b.Text="";b.AutoButtonColor=false b.BackgroundColor3=p[2];b.BorderSizePixel=0;b.ZIndex=19;b.Parent=grd crn(b,8)
local s=Instance.new("UIStroke");s.Color=C.white;s.Thickness=1;s.Transparency=0.75 s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;s.Parent=b
b.MouseButton1Click:Connect(function() onP(p[2],p[1]) end) table.insert(its,{stroke=s,color=p[2]}) end
local function rnd() local cur=getC() for _,it in ipairs(its) do local sel=cEq(cur,it.color) it.stroke.Thickness=sel and 2.5 or 1 it.stroke.Transparency=sel and 0 or 0.75 end end
rnd();table.insert(rHooks,rnd) end
local function custR(par,ttl,getC,onA) local f=mkRow(par,76) lbl(f,ttl,UDim2.new(1,-28,0,16),UDim2.new(0,14,0,8),C.txt0,13,"GothamBold","Left")
local bxs={} for i,ch in ipairs({"R","G","B"}) do local tb=Instance.new("TextBox") tb.Size=UDim2.new(0,46,0,28);tb.Position=UDim2.new(0,14+(i-1)*52,0,36)
tb.BackgroundTransparency=0;tb.BorderSizePixel=0 bnd(tb,"BackgroundColor3","bg0") tb.Text="0";tb.PlaceholderText=ch;tb.PlaceholderColor3=C.txt3
tb.TextColor3=C.txt0;tb.Font=Enum.Font.GothamBold;tb.TextSize=11 tb.ClearTextOnFocus=false;tb.ZIndex=19;tb.Parent=f crn(tb,8);strk(tb,1) bxs[i]=tb end
local aB=dBtn(f,"Apply",UDim2.new(0,64,0,28),UDim2.new(0,14+3*52+4,0,36),10)
local prv=Instance.new("Frame") prv.Size=UDim2.new(0,28,0,28);prv.Position=UDim2.new(1,-42,0,36) prv.BorderSizePixel=0;prv.ZIndex=19;prv.Parent=f crn(prv,8)
do local s=Instance.new("UIStroke");s.Color=C.white;s.Thickness=1;s.Transparency=0.6 s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;s.Parent=prv end
local function fl() local c=getC() bxs[1].Text=tostring(math.floor(c.R*255+0.5)) bxs[2].Text=tostring(math.floor(c.G*255+0.5)) bxs[3].Text=tostring(math.floor(c.B*255+0.5)) prv.BackgroundColor3=c end
fl();table.insert(rHooks,fl)
aB.MouseButton1Click:Connect(function() local r,g,b=tonumber(bxs[1].Text),tonumber(bxs[2].Text),tonumber(bxs[3].Text) if not r or not g or not b then showToast("Isi angka 0-255",C.err);return end
r=math.clamp(math.floor(r),0,255);g=math.clamp(math.floor(g),0,255);b=math.clamp(math.floor(b),0,255) onA(Color3.fromRGB(r,g,b),"custom") showToast("Warna diterapkan",C.ok) end) end
presR(pages.Colors,"UIStroke Color",SP,function() return sB end,setSC) custR(pages.Colors,"UIStroke Custom (RGB)",function() return sB end,setSC)
presR(pages.Colors,"GUI Color",GP,function() return gB end,setGC) custR(pages.Colors,"GUI Custom (RGB)",function() return gB end,setGC)
actRow(pages.Colors,"Random Theme","Acak warna UIStroke & GUI",function() local s=SP[math.random(#SP)] local g=GP[math.random(#GP)] sB=s[2];gB=g[2] appTh();svT() showToast("Theme: "..s[1].." / "..g[1],C.ok) end)
actRow(pages.Colors,"Reset Theme","Kembali ke default",function() sB=DS;gB=DG appTh();svT() showToast("Theme direset",C.ok) end)
do local f=mkRow(pages.Appearance,56) lbl(f,"Shine Speed",UDim2.new(1,-190,0,18),UDim2.new(0,14,0,9),C.txt0,13,"GothamBold","Left")
lbl(f,"Kecepatan kilau UIStroke",UDim2.new(1,-190,0,14),UDim2.new(0,14,0,30),C.txt2,10,"Gotham","Left")
local opts={{"Slow",0.5},{"Normal",1},{"Fast",2}} local btns={} local function rnd() for i,o in ipairs(opts) do btns[i].BackgroundColor3=(shimMul==o[2]) and C.darkBlueH or C.darkBlue end end
for i,o in ipairs(opts) do local b=mBtn(f,o[1],UDim2.new(0,52,0,26),UDim2.new(1,-60-(3-i)*56,0.5,-13),0,C.txt0,9) b.BackgroundColor3=C.darkBlue;b.Font=Enum.Font.GothamBold crn(b,13);strk(b,1)
b.MouseButton1Click:Connect(function() shimMul=o[2];rnd() end) btns[i]=b end rnd();table.insert(rHooks,rnd) end
setRow(pages.Appearance,"Shine Animation","Aktifkan kilau bergerak",true,function(v) shimOn=v end)
do local sC=mkRow(pages.Appearance,56) lbl(sC,"GUI Size",UDim2.new(1,-200,0,18),UDim2.new(0,14,0,9),C.txt0,13,"GothamBold","Left")
lbl(sC,"Perbesar / perkecil tampilan",UDim2.new(1,-200,0,14),UDim2.new(0,14,0,30),C.txt2,10,"Gotham","Left")
local sCR=Instance.new("Frame") sCR.Size=UDim2.new(0,176,0,28);sCR.Position=UDim2.new(1,-188,0.5,-14) sCR.BackgroundTransparency=1;sCR.ZIndex=18;sCR.Parent=sC
local smB=dBtn(sCR,"-",UDim2.new(0,28,1,0),UDim2.new(0,0,0,0),16) local sD=lbl(sCR,math.floor(curS*100+0.5).."%",UDim2.new(0,44,1,0),UDim2.new(0,30,0,0),C.txt1,11,"GothamBold","Center")
local lgB=dBtn(sCR,"+",UDim2.new(0,28,1,0),UDim2.new(0,76,0,0),16) local rsB=dBtn(sCR,"Reset",UDim2.new(0,60,1,0),UDim2.new(1,-60,0,0),10)
local function updS(ns) curS=math.clamp(ns,minS,maxS) sD.Text=math.floor(curS*100+0.5).."%" Ts:Create(pScl,TweenInfo.new(0.15),{Scale=curS}):Play() end
smB.MouseButton1Click:Connect(function() updS(curS-stpS) end) lgB.MouseButton1Click:Connect(function() updS(curS+stpS) end) rsB.MouseButton1Click:Connect(function() updS(baseS) end) end
setRow(pages.Settings,"Auto Close","Tutup panel otomatis setelah import",autoClose,function(v) autoClose=v end)
setRow(pages.Settings,"Auto Open Library","Pindah ke Library setelah scan",autoLibrary,function(v) autoLibrary=v end)
setRow(pages.Settings,"Auto Scan","Scan otomatis saat panel dibuka",autoScan,function(v) autoScan=v end)
setRow(pages.Settings,"Notifications","Tampilkan toast notifikasi",toastsOn,function(v) toastsOn=v end)
txtRow(pages.Help,"1. Taruh file .rbxm / .rbxl di folder workspace executor.",44) txtRow(pages.Help,"2. Buka Scan → tekan Scan Files.",32)
txtRow(pages.Help,"3. Buka Library → tekan IMPORT.",44) txtRow(pages.Help,"4. Menu Music untuk 48 lagu DJ.",32) txtRow(pages.Help,"5. Menu AI untuk chat dengan asisten.",32)
txtRow(pages.Help,"6. Klik bubble AI untuk COPY jawaban.",32) txtRow(pages.Help,"7. Menu Colors untuk ganti tema.",44)
infoRow(pages.About,"Nama","ALEX STUDIO Importer") do local _,v=infoRow(pages.About,"Versi",VER) bnd(v,"TextColor3","accent") end
infoRow(pages.About,"Executor","Delta") infoRow(pages.About,"Author","ALEX STUDIO System") infoRow(pages.About,"Music","48 Lagu DJ") infoRow(pages.About,"AI","ALEX STUDIO Assistant")
local function setProg(pct,txt,fc) pct=math.clamp(pct,0,1) Ts:Create(prgFl,TweenInfo.new(0.35,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.new(pct,0,1,0)}):Play()
prgPc.Text=math.floor(pct*100).."%" if txt then prgT.Text=txt end if fc~=nil then flInf.Text="FILES "..tostring(fc) fCntL.Text=tostring(fc).." FILES" end end
local scanning=false function doScn() if scanning then return end scanning=true scnTtl.Text="Scanning...";scnTtl.TextColor3=C.accent prgT.TextColor3=C.txt1
stInf.Text="SCANNING";stInf.TextColor3=C.warn setProg(0,"SCANNING...",0) ldInf.Text="LOADED 0"
for _,c in ipairs(lFS:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end allCards={};lEmp.Visible=true;totalLoaded=0
task.spawn(function() setProg(0.25,"SCANNING 25%...",0);task.wait(0.15) setProg(0.55,"SCANNING 55%...",0);task.wait(0.15)
local found=scanAll() setProg(0.85,"LOADING FILES...",#found);task.wait(0.1) for _,f in ipairs(found) do bldCard(f,lFS,allCards,lEmp) end
allFiles=found setProg(1,"DONE - "..#found.." FILE(S)",#found) prgT.TextColor3=C.ok stInf.Text="READY";stInf.TextColor3=C.ok scnTtl.Text="Scan Files";scnTtl.TextColor3=C.txt0
if #found==0 then lEmp.Visible=true setProg(1,"NO FILES FOUND",0) prgT.TextColor3=C.warn stInf.Text="EMPTY";stInf.TextColor3=C.warn showToast("Tidak ada file ditemukan",C.warn)
else showToast(#found.." file ditemukan",C.ok) if autoLibrary and currentTab=="Scan" then sT("Library") end end
rStats() scanning=false end) end
scnBtn.MouseButton1Click:Connect(doScn)
actRow(pages.Home,"Scan Now","Scan file RBXM / RBXL sekarang",function() sT("Scan");doScn() end)
actRow(pages.Home,"Open Music","Buka Music Player (48 lagu)",function() sT("Music") end)
actRow(pages.Home,"Open AI Chat","Chat dengan ALEX STUDIO Assistant",function() sT("AI") end)
local pOpen=false local didAS=false
tP=function(f) if f~=nil then pOpen=f else pOpen=not pOpen end ADot.BackgroundColor3=pOpen and C.ok or C.txt3
if pOpen then pScl.Scale=curS*0.9 Pan.Visible=true Ts:Create(pScl,TweenInfo.new(0.28,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=curS}):Play()
if autoScan and not didAS then didAS=true;task.spawn(doScn) end
else Ts:Create(pScl,TweenInfo.new(0.16,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Scale=curS*0.92}):Play()
task.delay(0.16,function() if not pOpen then Pan.Visible=false end end) end end
local minim=false MinB.MouseButton1Click:Connect(function() minim=not minim bdy.Visible=not minim
Ts:Create(Pan,TweenInfo.new(0.25,Enum.EasingStyle.Quad),{Size=minim and UDim2.new(0,W,0,66) or UDim2.new(0,W,0,H)}):Play() end)
TBtn.MouseButton1Click:Connect(function() tP() end) ClsB.MouseButton1Click:Connect(function() tP(false) end)
local drg,dS_,sP header.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drg=true;dS_=i.Position;sP=Pan.Position end end)
Uis.InputChanged:Connect(function(i) if drg and(i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseMovement) then
local d=i.Position-dS_ Pan.Position=UDim2.new(sP.X.Scale,sP.X.Offset+d.X,sP.Y.Scale,sP.Y.Offset+d.Y) end end)
Uis.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then drg=false end end)
sT("Home")
task.spawn(function() if hookmetamethod then local oldNC oldNC=hookmetamethod(game,"__namecall",function(self,...) local mth=getnamecallmethod();local ar={...}
if not checkcaller() and mth=="InvokeServer" then if self.Name=="GetScriptSourceServerFunction" then local tgt=tostring(ar[1])
for o,s in pairs(_G.MA_IMPORTER_SOURCES) do if typeof(o)=="Instance" and(o.ClassName..o.Name)==tgt then if s and s~="" then return s end end end end end
return oldNC(self,...) end) end
if hookfunction then local oldR oldR=hookfunction(getrenv().require or require,function(m) if typeof(m)=="Instance" and m:IsA("ModuleScript") then
local s=_G.MA_IMPORTER_SOURCES[m] if s and s~="" then local fn,er=loadstring(s) if fn then local ok,res=pcall(fn);if ok then return res end end end end
return oldR(m) end) end end)
print("=================================================") print("[ALEX STUDIO] Successfully Executed!") print("[VERSION] "..VER.." + AI Assistant + Copy")
print("[MUSIC] "..#ML.." Lagu DJ siap diputar") print("=================================================") tP(false) print("[ALEX STUDIO] RBXM RBXL Importer loaded!")
SG.Destroying:Connect(function() pcall(stopMusic) end)
