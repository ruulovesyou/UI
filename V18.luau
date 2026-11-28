-- V18 UI | Native Roblox UI library
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Http = game:GetService("HttpService")
local Library = {Version = "0.1.0", Themes = {}}
local tokens = {"outer","main","panel","row","input","hover","selected","text","muted","accent","ink","pop","fill","rail"}
local palettes = {
    Original = {"#101010","#191919","#222222","#2c2c2c","#1d1d1d","#383838","#303030","#dddddd","#999999","#cccccc","#292929","#303030","#888888","#171717"},
    Obsidian = {"#030303","#0b0b0b","#141414","#202020","#0c0c0c","#2d2d2d","#282828","#eeeeee","#929292","#dddddd","#111111","#242424","#777777","#080808"},
    Graphite = {"#202020","#292929","#323232","#3e3e3e","#252525","#4b4b4b","#474747","#eeeeee","#b0b0b0","#d7d7d7","#333333","#424242","#999999","#202020"},
    Midnight = {"#0e1117","#141820","#1b2029","#252c37","#151a22","#343e4c","#2e3745","#dee3eb","#9aa5b5","#c3cbd8","#202632","#2a323f","#7c899c","#11151c"},
    Titanium = {"#16191a","#202426","#292e30","#353b3e","#1e2224","#454c50","#3e4549","#e0e5e7","#a0adb2","#c8d1d5","#293034","#3a4246","#8b989e","#181c1d"},
    Porcelain = {"#d5d5d5","#eeeeee","#e1e1e1","#d5d5d5","#f5f5f5","#c4c4c4","#c9c9c9","#222222","#595959","#454545","#eeeeee","#e7e7e7","#777777","#b4b4b4"},
}
for name, values in pairs(palettes) do
    local theme = {}
    for i, key in ipairs(tokens) do theme[key] = Color3.fromHex(values[i]) end
    Library.Themes[name] = theme
end
local Window, Category, Tab, Section, Control = {}, {}, {}, {}, {}
Window.__index, Category.__index, Tab.__index, Section.__index, Control.__index = Window, Category, Tab, Section, Control
local function copy(v) if type(v) == "table" then return table.clone(v) end return v end
local function equal(a,b)
    if type(a) ~= "table" or type(b) ~= "table" then return a == b end
    for k,v in pairs(a) do if b[k] ~= v then return false end end
    for k,v in pairs(b) do if a[k] ~= v then return false end end
    return true
end
local function call(fn,...)
    if type(fn) == "function" then local ok,err = pcall(fn,...) if not ok then warn("[V18] "..tostring(err)) end end
end
local function create(class,parent,props)
    local x = Instance.new(class)
    for k,v in pairs(props or {}) do x[k] = v end
    x.Parent = parent
    return x
end
local function round(x,n) create("UICorner",x,{CornerRadius=UDim.new(0,n or 4)}) end
local function pad(x,n) create("UIPadding",x,{PaddingLeft=UDim.new(0,n),PaddingRight=UDim.new(0,n),PaddingTop=UDim.new(0,n),PaddingBottom=UDim.new(0,n)}) end
local function stack(x,gap)
    return create("UIListLayout",x,{Padding=UDim.new(0,gap or 5),SortOrder=Enum.SortOrder.LayoutOrder})
end
local function clear(x)
    for _,v in ipairs(x:GetChildren()) do if not v:IsA("UIListLayout") and not v:IsA("UIPadding") then v:Destroy() end end
end
function Window:_bind(x,prop,key)
    local m = self._colors[x] or {}; self._colors[x]=m; m[prop]=key; x[prop]=self.Theme[key]
    return x
end
function Window:_frame(parent,key,props)
    local x=create("Frame",parent,props); x.BorderSizePixel=0
    if key then self:_bind(x,"BackgroundColor3",key) else x.BackgroundTransparency=1 end
    return x
end
function Window:_text(parent,text,props,class,key)
    local x=create(class or "TextLabel",parent,{BackgroundTransparency=1,BorderSizePixel=0,Font=Enum.Font.Gotham,Text=tostring(text or ""),TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
    for k,v in pairs(props or {}) do x[k]=v end
    self:_bind(x,"TextColor3",key or "text"); return x
end
function Window:_button(parent,text,props,fn,bg)
    local x=self:_text(parent,text,props,"TextButton"); x.AutoButtonColor=false; x.TextXAlignment=Enum.TextXAlignment.Center
    if bg then x.BackgroundTransparency=0; self:_bind(x,"BackgroundColor3",bg); round(x) end
    x.Activated:Connect(function() call(fn) end)
    x.MouseEnter:Connect(function() local m=self._colors[x]; if m and m.BackgroundColor3 then x.BackgroundColor3=self.Theme.hover end end)
    x.MouseLeave:Connect(function() local m=self._colors[x]; if m and m.BackgroundColor3 then x.BackgroundColor3=self.Theme[m.BackgroundColor3] end end)
    return x
end
function Window:_box(parent,text,props)
    local x=self:_text(parent,text,props,"TextBox"); x.ClearTextOnFocus=false; x.BackgroundTransparency=0; x.TextXAlignment=Enum.TextXAlignment.Center
    self:_bind(x,"BackgroundColor3","input"); self:_bind(x,"PlaceholderColor3","muted"); round(x,3); return x
end
function Window:_scroll(parent,props)
    local x=create("ScrollingFrame",parent,{BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=3,ScrollingDirection=Enum.ScrollingDirection.Y})
    for k,v in pairs(props or {}) do x[k]=v end
    self:_bind(x,"ScrollBarImageColor3","muted"); return x
end
function Window:_connect(signal,fn) local c=signal:Connect(fn); table.insert(self._connections,c); return c end
function Window:SetTheme(theme)
    local source=type(theme)=="string" and Library.Themes[theme] or theme; assert(type(source)=="table","Unknown theme")
    local merged=table.clone(Library.Themes.Original)
    for k,v in pairs(source) do if merged[k] then assert(typeof(v)=="Color3","Theme values must be Color3"); merged[k]=v end end
    self.Theme=merged; self.ThemeName=type(theme)=="string" and theme or "Custom"
    for x,props in pairs(self._colors) do if x.Parent then for p,k in pairs(props) do x[p]=merged[k] end end end
end
function Window:_closePopup()
    local captured=self._capture; self._capture=nil; if captured then captured:_draw() end
    if self._popup then self._popup:Destroy(); self._popup=nil end
end
function Window:_popupAt(title,anchor,width,height)
    self:_closePopup(); width=math.min(width,self.Root.Size.X.Offset); height=math.min(height,self.Root.Size.Y.Offset)
    local p=self:_frame(self.Overlay,"pop",{Size=UDim2.fromOffset(width,height),ZIndex=20,ClipsDescendants=true}); round(p,5); self._popup=p
    local root=self.Root; local a=anchor.AbsolutePosition-root.AbsolutePosition; local sz=root.AbsoluteSize
    local x=math.clamp(a.X,0,math.max(0,sz.X-width)); local y=a.Y+anchor.AbsoluteSize.Y+5
    if y+height>sz.Y then y=a.Y-height-5 end
    p.Position=UDim2.fromOffset(x,math.clamp(y,0,math.max(0,sz.Y-height)))
    self:_text(p,title,{Position=UDim2.fromOffset(10,0),Size=UDim2.new(1,-42,0,30),Font=Enum.Font.GothamMedium,ZIndex=21})
    self:_button(p,"×",{Position=UDim2.new(1,-30,0,2),Size=UDim2.fromOffset(26,26),ZIndex=21},function() self:_closePopup() end,"input")
    local content=self:_scroll(p,{Position=UDim2.fromOffset(8,34),Size=UDim2.new(1,-16,1,-42),ZIndex=21}); stack(content,5)
    return content
end
function Window:_fit()
    local bounds=self.Screen.AbsoluteSize; if bounds.X<1 or bounds.Y<1 then return end
    local s=self.Root.Size; local p=self.Root.Position
    local w=math.clamp(s.X.Offset,math.min(360,bounds.X),bounds.X); local h=math.clamp(s.Y.Offset,math.min(240,bounds.Y),bounds.Y)
    self.Root.Size=UDim2.fromOffset(w,h); self.Root.Position=UDim2.fromOffset(math.clamp(p.X.Offset,0,math.max(0,bounds.X-w)),math.clamp(p.Y.Offset,0,math.max(0,bounds.Y-h)))
    self:_layout()
end
function Window:_layout()
    local w=self.Root.Size.X.Offset; local side=self.Collapsed and 44 or (w<540 and 115 or 156)
    self.Brand.Size=UDim2.fromOffset(side,36); self.Brand.Text=self.Collapsed and "▦" or "▦   "..self.Name
    self.Side.Size=UDim2.new(0,side,1,0); self.BodyMain.Position=UDim2.fromOffset(side,0); self.BodyMain.Size=UDim2.new(1,-side,1,0)
    self.Collapse.Text=self.Collapsed and "»" or "«"; self.Collapse.Position=UDim2.fromOffset(side+4,5); self.Search.Position=UDim2.fromOffset(side+34,5); self.Search.Size=UDim2.new(1,-side-34-86,0,26)
    self.Profile.Text=self.Collapsed and "●" or ("●  "..self.ProfileName)
    for _,tab in ipairs(self.Tabs) do tab:_layout() end
end
function Window:SetCollapsed(v) self.Collapsed=v==true; self:_layout(); self:_nav() end
function Window:SetVisible(v)
    self:_closePopup(); self.Root.Visible=v==true; self.Reopen.Visible=not self.Root.Visible
end
function Window:Toggle() self:SetVisible(not self.Root.Visible) end
function Window:Destroy()
    if self.Destroyed then return end; self.Destroyed=true
    for _,control in pairs(self.Controls) do control.Destroyed=true end
    for _,c in ipairs(self._connections) do c:Disconnect() end
    self.Screen:Destroy(); table.clear(self.Flags); table.clear(self.Controls); table.clear(self._keyHeld)
end
function Window:_drag(gui,kind)
    gui.Active=true
    gui.InputBegan:Connect(function(input)
        if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
        local p=self.Root.Position; local s=self.Root.Size
        self._dragging={input=input,point=input.Position,pos=Vector2.new(p.X.Offset,p.Y.Offset),size=Vector2.new(s.X.Offset,s.Y.Offset),kind=kind}
    end)
end
function Library:CreateWindow(o)
    o=o or {}; local player=assert(Players.LocalPlayer,"CreateWindow must run on the client")
    local self=setmetatable({Name=o.Name or "V18 UI",ProfileName=o.ProfileName or player.DisplayName,Theme=table.clone(Library.Themes.Original),ThemeName="Original",Flags={},Controls={},Categories={},Tabs={},Favorites={},Profiles={},_colors=setmetatable({},{__mode="k"}),_connections={},_keyHeld={},_serial=0,Collapsed=false,ToggleKey=o.ToggleKey or Enum.KeyCode.Insert,Destroyed=false},Window)
    self.Screen=create("ScreenGui",o.Parent or player:WaitForChild("PlayerGui"),{Name=o.GuiName or "V18UI",ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=o.DisplayOrder or 20})
    local size=o.Size or Vector2.new(920,590)
    self.Root=self:_frame(self.Screen,"outer",{Position=UDim2.fromOffset(24,24),Size=UDim2.fromOffset(size.X,size.Y),ClipsDescendants=true}); round(self.Root,5)
    local top=self:_frame(self.Root,nil,{Position=UDim2.fromOffset(9,9),Size=UDim2.new(1,-18,0,36)})
    self.Brand=self:_text(top,self.Name,{Size=UDim2.fromOffset(156,36),Font=Enum.Font.GothamMedium,BackgroundTransparency=0,TextXAlignment=Enum.TextXAlignment.Center}); self:_bind(self.Brand,"BackgroundColor3","panel"); round(self.Brand)
    self.Collapse=self:_button(top,"«",{Size=UDim2.fromOffset(26,26)},function() self:SetCollapsed(not self.Collapsed) end,"input")
    self.Search=self:_box(top,"",{PlaceholderText="Search features...",TextXAlignment=Enum.TextXAlignment.Left,TextSize=11}); self.Search.TextXAlignment=Enum.TextXAlignment.Left
    local settings=self:_button(top,"⚙",{Position=UDim2.new(1,-82,0,5),Size=UDim2.fromOffset(26,26)},function() self:_settings() end,"input"); self.SettingsButton=settings
    self:_button(top,"−",{Position=UDim2.new(1,-54,0,5),Size=UDim2.fromOffset(26,26)},function() self:SetVisible(false) end,"input")
    self:_button(top,"×",{Position=UDim2.new(1,-26,0,5),Size=UDim2.fromOffset(26,26)},function() self:SetVisible(false) end,"input")
    local body=self:_frame(self.Root,"main",{Position=UDim2.fromOffset(9,45),Size=UDim2.new(1,-18,1,-54)}); round(body)
    self.Side=self:_frame(body,"panel",{Size=UDim2.new(0,156,1,0)}); round(self.Side)
    self.Nav=self:_scroll(self.Side,{Position=UDim2.fromOffset(5,8),Size=UDim2.new(1,-10,1,-55)}); stack(self.Nav,3)
    self.Profile=self:_text(self.Side,self.ProfileName,{Position=UDim2.new(0,8,1,-39),Size=UDim2.new(1,-16,0,30),TextSize=11},nil,"muted")
    self.BodyMain=self:_frame(body,nil,{Position=UDim2.fromOffset(156,0),Size=UDim2.new(1,-156,1,0)})
    self.FavoritePage=self:_scroll(self.BodyMain,{Position=UDim2.fromOffset(9,9),Size=UDim2.new(1,-18,1,-18),Visible=false}); stack(self.FavoritePage,5)
    local resize=self:_text(self.Root,"◢",{Position=UDim2.new(1,-18,1,-18),Size=UDim2.fromOffset(18,18),ZIndex=5},nil,"muted")
    self.Overlay=self:_frame(self.Root,nil,{Size=UDim2.fromScale(1,1),ZIndex=10}); self.Overlay.Active=false
    self.Toasts=self:_frame(self.Screen,nil,{AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-14,1,-14),Size=UDim2.fromOffset(260,240),ZIndex=40}); local tl=stack(self.Toasts,5); tl.VerticalAlignment=Enum.VerticalAlignment.Bottom
    self.Reopen=self:_button(self.Screen,"Show "..self.Name,{Position=UDim2.fromOffset(14,14),Size=UDim2.fromOffset(140,32),Visible=false},function() self:SetVisible(true) end,"panel")
    self:_drag(self.Brand,"move"); self:_drag(resize,"size")
    self:_connect(UIS.InputChanged,function(i)
        local d=self._dragging
        if d and ((d.input.UserInputType==Enum.UserInputType.Touch and i==d.input) or (d.input.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)) then
            local delta=Vector2.new(i.Position.X-d.point.X,i.Position.Y-d.point.Y)
            if d.kind=="move" then self.Root.Position=UDim2.fromOffset(d.pos.X+delta.X,d.pos.Y+delta.Y) else self.Root.Size=UDim2.fromOffset(d.size.X+delta.X,d.size.Y+delta.Y) end; self:_fit()
        end
        local s=self._slider
        if s and ((s.input.UserInputType==Enum.UserInputType.Touch and i==s.input) or (s.input.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)) then s.move(i.Position.X) end
    end)
    self:_connect(UIS.InputEnded,function(i)
        if self._dragging and i==self._dragging.input then self._dragging=nil end
        if self._slider and i==self._slider.input then self._slider=nil end
        for c,key in pairs(self._keyHeld) do if i.KeyCode==key then self._keyHeld[c]=nil; call(c.Options.OnTriggered,false) end end
    end)
    self:_connect(UIS.InputBegan,function(i,processed)
        if i.UserInputType~=Enum.UserInputType.Keyboard then return end
        if self._capture then local c=self._capture; self._capture=nil; if i.KeyCode~=Enum.KeyCode.Escape then c:Set(i.KeyCode.Name) end; c:_draw(); return end
        if processed or UIS:GetFocusedTextBox() then return end
        if i.KeyCode==self.ToggleKey then self:Toggle(); return end
        if i.KeyCode==Enum.KeyCode.Escape then self:_closePopup(); return end
        for _,c in pairs(self.Controls) do if c.Kind=="keybind" and not c.Disabled and c.Value==i.KeyCode.Name then
            local mode=c.Options.Mode or "Press"
            if mode=="Hold" then if not self._keyHeld[c] then self._keyHeld[c]=i.KeyCode; call(c.Options.OnTriggered,true) end
            elseif mode=="Toggle" then c._active=not c._active; call(c.Options.OnTriggered,c._active) else call(c.Options.OnTriggered,true) end
        end end
    end)
    self:_connect(UIS.WindowFocusReleased,function() self._dragging=nil; self._slider=nil; for c in pairs(self._keyHeld) do call(c.Options.OnTriggered,false) end; table.clear(self._keyHeld) end)
    self:_connect(self.Screen:GetPropertyChangedSignal("AbsoluteSize"),function() self:_fit() end)
    self.Search:GetPropertyChangedSignal("Text"):Connect(function() self:_search() end)
    self.Search.Focused:Connect(function() if self.Search.Text~="" then self:_search() end end)
    self:SetTheme(o.Theme or "Original"); self:_fit(); self:_nav(); return self
end
function Window:_nav()
    clear(self.Nav)
    local function button(text,indent,active,fn)
        local b=self:_button(self.Nav,text,{Size=UDim2.new(1,0,0,indent and 27 or 32),TextSize=11,LayoutOrder=#self.Nav:GetChildren()},fn,active and "selected" or "panel"); return b
    end
    button(self.Collapsed and "☆" or "☆   Favorites",false,self.ActiveTab==nil,function() self:_favorites() end)
    for _,cat in ipairs(self.Categories) do
        button(self.Collapsed and cat.Icon or (cat.Icon.."  "..cat.Name..(cat.Expanded and "  ▾" or "  ›")),false,cat.Expanded,function()
            if self.Collapsed then self:SetCollapsed(false) end
            local was=cat.Expanded; for _,other in ipairs(self.Categories) do other.Expanded=false end; cat.Expanded=not was; self:_nav()
        end)
        if cat.Expanded and not self.Collapsed then for _,tab in ipairs(cat.Tabs) do button((self.ActiveTab==tab and "••   " or "     ")..tab.Name,true,self.ActiveTab==tab,function() tab:Select() end) end end
    end
end
function Window:CreateCategory(o)
    if type(o)=="string" then o={Name=o} end; o=o or {}
    local c=setmetatable({Window=self,Name=o.Name or "Category",Icon=o.Icon or "▦",Tabs={},Expanded=false},Category); table.insert(self.Categories,c); self:_nav(); return c
end
function Window:CreateTab(o)
    if not self._defaultCategory then self._defaultCategory=self:CreateCategory("General") end
    return self._defaultCategory:CreateTab(o)
end
function Category:CreateTab(o)
    if type(o)=="string" then o={Name=o} end; o=o or {}; local w=self.Window
    local t=setmetatable({Window=w,Category=self,Name=o.Name or "Tab",Sections={}},Tab)
    t.Page=w:_scroll(w.BodyMain,{Position=UDim2.fromOffset(9,9),Size=UDim2.new(1,-18,1,-18),Visible=false}); t.Columns={}
    for i=1,2 do local col=w:_frame(t.Page,nil,{AutomaticSize=Enum.AutomaticSize.Y,Size=UDim2.new(.5,-5,0,0)}); stack(col,9); t.Columns[i]=col end
    table.insert(self.Tabs,t); table.insert(w.Tabs,t); t:_layout(); if not w.ActiveTab and not w.FavoritePage.Visible then t:Select() else w:_nav() end; return t
end
function Tab:_layout()
    local w=self.Window; local available=w.Root.Size.X.Offset-18-w.Side.Size.X.Offset-18; local single=available<490
    for i,col in ipairs(self.Columns) do col.Size=single and UDim2.new(1,-4,0,0) or UDim2.new(.5,-6,0,0); col.Position=UDim2.new(single and 0 or (i-1)*.5, i==2 and not single and 4 or 0,0,0); col.Visible=i==1 or not single end
    for i,s in ipairs(self.Sections) do s.Frame.Parent=self.Columns[single and 1 or s.Column]; s.Frame.LayoutOrder=i end
end
function Tab:Select()
    local w=self.Window; w:_closePopup(); for _,t in ipairs(w.Tabs) do t.Page.Visible=t==self end; w.FavoritePage.Visible=false; w.ActiveTab=self
    for _,c in ipairs(w.Categories) do c.Expanded=c==self.Category end; w:_nav()
end
function Tab:CreateSection(o)
    if type(o)=="string" then o={Name=o} end; o=o or {}; local w=self.Window
    local s=setmetatable({Window=w,Tab=self,Name=o.Name or "Section",Column=o.Column==2 and 2 or (o.Column==1 and 1 or (#self.Sections%2+1)),Controls={},Collapsed=false},Section)
    s.Frame=w:_frame(self.Columns[1],"panel",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y}); round(s.Frame,5); pad(s.Frame,8); stack(s.Frame,5)
    s.Header=w:_button(s.Frame,s.Name.."   ▾",{Size=UDim2.new(1,0,0,24),LayoutOrder=0,Font=Enum.Font.GothamMedium},function() s:SetCollapsed(not s.Collapsed) end); s.Header.TextXAlignment=Enum.TextXAlignment.Left
    s.Content=w:_frame(s.Frame,nil,{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=1}); stack(s.Content,5)
    table.insert(self.Sections,s); self:_layout(); return s
end
function Section:SetCollapsed(v) self.Collapsed=v==true; self.Content.Visible=not self.Collapsed; self.Header.Text=self.Name..(self.Collapsed and "   ›" or "   ▾") end
function Tab:_default() if not self.DefaultSection then self.DefaultSection=self:CreateSection("Configuration") end return self.DefaultSection end
function Window:_favorites()
    self:_closePopup(); self.ActiveTab=nil; for _,t in ipairs(self.Tabs) do t.Page.Visible=false end; self.FavoritePage.Visible=true; clear(self.FavoritePage)
    for _,c in pairs(self.Controls) do if self.Favorites[c.Flag] and c:_allowed() then self:_button(self.FavoritePage,c.Name.."  /  "..c.Section.Tab.Name,{Size=UDim2.new(1,-4,0,33)},function() self:_jump(c) end,"row") end end
    if #self.FavoritePage:GetChildren()==1 then self:_text(self.FavoritePage,"No pinned features. Right-click a control to pin it.",{Size=UDim2.new(1,0,0,32)},nil,"muted") end; self:_nav()
end
function Window:_jump(c)
    c.Section.Tab:Select(); c.Section:SetCollapsed(false)
    task.defer(function() if self.Destroyed or not c.Row.Parent then return end; local p=c.Section.Tab.Page; p.CanvasPosition=Vector2.new(0,math.max(0,c.Row.AbsolutePosition.Y-p.AbsolutePosition.Y+p.CanvasPosition.Y-8)); local stroke=create("UIStroke",c.Row,{Color=self.Theme.accent,Thickness=1}); task.delay(1.2,function() stroke:Destroy() end) end)
end
function Window:_search()
    local query=string.lower(self.Search.Text); if query=="" then self:_closePopup(); return end
    local list=self:_popupAt("Search results",self.Search,math.min(340,self.Root.Size.X.Offset),220); local n=0
    for _,c in pairs(self.Controls) do if c:_allowed() and string.find(string.lower(c.Name.." "..c.Section.Tab.Name.." "..c.Section.Tab.Category.Name),query,1,true) then
        n+=1; self:_button(list,c.Name.."  /  "..c.Section.Tab.Name,{Size=UDim2.new(1,-4,0,29),ZIndex=22},function() self.Search.Text=""; self.Search:ReleaseFocus(); self:_jump(c) end,"row"); if n>=12 then break end
    end end
    if n==0 then self:_text(list,"No results",{Size=UDim2.new(1,0,0,28),ZIndex=22},nil,"muted") end
end
function Window:Notify(o)
    if type(o)=="string" then o={Content=o} end; o=o or {}; if self.Destroyed then return end
    local t=self:_frame(self.Toasts,"pop",{Size=UDim2.new(1,0,0,58),ZIndex=41}); round(t,5)
    self:_text(t,o.Title or "V18",{Position=UDim2.fromOffset(10,5),Size=UDim2.new(1,-45,0,18),Font=Enum.Font.GothamMedium,ZIndex=42})
    self:_text(t,o.Content or "",{Position=UDim2.fromOffset(10,23),Size=UDim2.new(1,-20,0,30),TextWrapped=true,TextTruncate=Enum.TextTruncate.None,ZIndex=42},nil,"muted")
    self:_button(t,"×",{Position=UDim2.new(1,-28,0,4),Size=UDim2.fromOffset(24,24),ZIndex=42},function() t:Destroy() end)
    local all={}; for _,x in ipairs(self.Toasts:GetChildren()) do if x:IsA("Frame") then table.insert(all,x) end end; if #all>4 then all[1]:Destroy() end
    task.delay(o.Duration or 3.2,function() t:Destroy() end)
end
local function options(v)
    assert(type(v)=="table" and #v>0,"Options must be a nonempty array")
    local out={}; for _,x in ipairs(v) do assert(type(x)=="string","Options must be strings"); if not table.find(out,x) then table.insert(out,x) end end; return out
end
local function numeric(c,v)
    local n=tonumber(v); if not n or n~=n or math.abs(n)==math.huge then return nil end
    local a,b,s=c.Min,c.Max,c.Step
    return math.clamp(a+math.round((math.clamp(n,a,b)-a)/s)*s,a,b)
end
function Control:_validate(v)
    local k=self.Kind
    if k=="toggle" or k=="checkbox" then if type(v)=="boolean" then return v,true end
    elseif k=="slider" or k=="number" or k=="stepper" or k=="progress" then local n=numeric(self,v); if n~=nil then return n,true end
    elseif k=="range" then if type(v)=="table" then local a,b=numeric(self,v[1]),numeric(self,v[2]); if a and b then return {math.min(a,b),math.max(a,b)},true end end
    elseif k=="dropdown" or k=="segment" then
        if self.Multi then if type(v)=="table" then local out={}; for _,x in ipairs(self.Choices) do if table.find(v,x) then table.insert(out,x) end end; return out,true end
        elseif table.find(self.Choices,v) then return v,true end
    elseif k=="color" then
        if typeof(v)=="Color3" then return v,true end
        if type(v)=="string" and v:match("^#?%x%x%x%x%x%x$") then return Color3.fromHex((v:gsub("^#",""))),true end
    elseif k=="keybind" then
        if typeof(v)=="EnumItem" and v.EnumType==Enum.KeyCode then v=v.Name end
        if type(v)=="string" then local ok,key=pcall(function() return Enum.KeyCode[v] end); if ok and key and key~=Enum.KeyCode.Unknown then return v,true end end
    elseif k=="input" or k=="status" or k=="label" or k=="paragraph" then if type(v)=="string" then return string.sub(v,1,self.Options.MaxLength or 1000),true end
    elseif k=="button" then return nil,true end
    return nil,false
end
function Control:_allowed()
    if self.Hidden then return false end
    local d=self.Options.DependsOn; if d then local c=self.Window.Controls[d.Flag]; return c~=nil and equal(c.Value,d.Equals) end
    return true
end
function Control:Get() return copy(self.Value) end
function Control:Set(v,silent)
    if self.Destroyed then return false,"Control destroyed" end
    local next,ok=self:_validate(v); if not ok then return false,"Invalid value for "..self.Flag end
    if equal(self.Value,next) then return true end
    local old=self:Get(); self.Value=copy(next); self.Window.Flags[self.Flag]=self:Get(); self:_draw()
    for _,c in pairs(self.Window.Controls) do c.Row.Visible=c:_allowed() end
    if not silent then call(self.Options.Callback,self:Get(),old); for _,fn in pairs(self.Listeners) do call(fn,self:Get(),old) end end
    return true
end
function Control:OnChanged(fn)
    assert(type(fn)=="function","Expected function"); local id={}; self.Listeners[id]=fn; return function() self.Listeners[id]=nil end
end
function Control:Reset(silent) return self:Set(copy(self.Default),silent) end
function Control:SetVisible(v) self.Hidden=not v; self.Row.Visible=self:_allowed() end
function Control:SetDisabled(v)
    self.Disabled=v==true; self.Row.GroupTransparency=self.Disabled and .55 or 0
    for _,x in ipairs(self.Row:GetDescendants()) do if x:IsA("GuiButton") then x.Interactable=not self.Disabled elseif x:IsA("TextBox") then x.TextEditable=not self.Disabled end end
    if self.Disabled then self.Window:_closePopup() end
end
function Control:Pin(v)
    self.Window.Favorites[self.Flag]=v~=false or nil
    if self.Window.FavoritePage.Visible then self.Window:_favorites() end
end
function Control:Refresh(v)
    assert(self.Choices,"Not an options control"); self.Choices=options(v)
    if self.Multi then self:Set(self.Value) elseif not table.find(self.Choices,self.Value) then self:Set(self.Choices[1]) end
    if self.Kind=="segment" then self:_buildSegments() end; self:_draw(); self:SetDisabled(self.Disabled)
end
function Control:Destroy()
    if self.Destroyed then return end; self.Destroyed=true; local w=self.Window
    w:_closePopup(); if w._slider and w._slider.control==self then w._slider=nil end
    if w._keyHeld[self] then w._keyHeld[self]=nil; call(self.Options.OnTriggered,false) end
    w.Controls[self.Flag]=nil; w.Flags[self.Flag]=nil; w.Favorites[self.Flag]=nil; table.clear(self.Listeners)
    local i=table.find(self.Section.Controls,self); if i then table.remove(self.Section.Controls,i) end
    self.Row:Destroy(); for _,c in pairs(w.Controls) do c.Row.Visible=c:_allowed() end
end
function Control:_draw()
    if self.Draw and not self.Destroyed then self.Draw() end
end
function Control:_context()
    local w=self.Window; local p=w:_popupAt(self.Name,self.Row,185,126)
    w:_button(p,w.Favorites[self.Flag] and "Remove favorite" or "Add to favorites",{Size=UDim2.new(1,-4,0,29),ZIndex=22},function() self:Pin(not w.Favorites[self.Flag]); w:_closePopup() end,"row")
    w:_button(p,"Reset default",{Size=UDim2.new(1,-4,0,29),ZIndex=22},function() self:Reset(); w:_closePopup() end,"row")
end
function Control:_dropdown(anchor)
    if self.Disabled then return end
    local w=self.Window; local p=w:_popupAt(self.Name,anchor,260,230)
    local filter=w:_box(p,"",{PlaceholderText="Search options...",Size=UDim2.new(1,-4,0,27),ZIndex=22,LayoutOrder=0})
    local list=w:_frame(p,nil,{Size=UDim2.new(1,-4,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=2,ZIndex=22}); stack(list,3)
    local function render()
        clear(list)
        for _,v in ipairs(self.Choices) do if string.find(string.lower(v),string.lower(filter.Text),1,true) then
            local active=self.Multi and table.find(self.Value,v)~=nil or self.Value==v
            w:_button(list,(active and "✓  " or "    ")..v,{Size=UDim2.new(1,0,0,27),ZIndex=23,LayoutOrder=#list:GetChildren()},function()
                if self.Multi then local a=self:Get(); local i=table.find(a,v); if i then table.remove(a,i) else table.insert(a,v) end; self:Set(a); render() else self:Set(v); w:_closePopup() end
            end,active and "selected" or "row")
        end end
    end
    if self.Multi then
        w:_button(p,"Select all  /  Clear",{Size=UDim2.new(1,-4,0,25),ZIndex=22,LayoutOrder=1},function() self:Set(#self.Value==#self.Choices and {} or self.Choices); render() end,"input")
    end
    filter:GetPropertyChangedSignal("Text"):Connect(render); render()
end
function Control:_buildSegments()
    local w=self.Window; clear(self.SegmentFrame); self.SegmentButtons={}
    for i,v in ipairs(self.Choices) do
        local b=w:_button(self.SegmentFrame,v,{Position=UDim2.new((i-1)/#self.Choices,2,0,2),Size=UDim2.new(1/#self.Choices,-4,1,-4),TextSize=10},function() self:Set(v) end,"input"); self.SegmentButtons[v]=b
    end
end
function Section:_create(kind,o)
    if type(o)=="string" then o={Name=o} end; o=o or {}; local w=self.Window; w._serial+=1
    local flag=o.Flag or ("control."..w._serial); assert(type(flag)=="string" and #flag>0 and not w.Controls[flag],"Invalid or duplicate flag: "..tostring(flag))
    local c=setmetatable({Window=w,Section=self,Kind=kind,Name=o.Name or kind,Flag=flag,Options=o,Listeners={},Disabled=false,Hidden=false},Control)
    local default=o.CurrentValue; if default==nil then default=o.Default end
    if kind=="toggle" or kind=="checkbox" then if default==nil then default=false end
    elseif kind=="slider" or kind=="range" or kind=="number" or kind=="stepper" or kind=="progress" then
        local range=o.Range or {o.Min or 0,o.Max or 100}; c.Min,c.Max,c.Step=range[1],range[2],o.Increment or o.Step or 1
        assert(type(c.Min)=="number" and type(c.Max)=="number" and c.Max>c.Min and type(c.Step)=="number" and c.Step>0,"Invalid numeric range")
        if default==nil then default=kind=="range" and {c.Min,c.Max} or c.Min end
    elseif kind=="dropdown" or kind=="segment" then
        c.Choices=options(o.Options); c.Multi=kind=="dropdown" and o.MultipleOptions==true
        if default==nil then default=c.Multi and {} or c.Choices[1] end
        if not c.Multi and type(default)=="table" then default=default[1] end
    elseif kind=="color" then default=default or o.Color or Color3.fromHex("bbbbbb")
    elseif kind=="keybind" then default=default or o.CurrentKeybind or "F8"; assert(not o.Mode or table.find({"Press","Hold","Toggle"},o.Mode),"Invalid key mode")
    elseif kind=="input" or kind=="status" or kind=="label" or kind=="paragraph" then default=default or o.Content or o.Text or "" end
    local value,ok=c:_validate(default); assert(ok,"Invalid default for "..flag); c.Value=copy(value); c.Default=copy(value)
    local h=(kind=="paragraph" and 70) or (kind=="range" and 57) or (kind=="slider" and 49) or (kind=="progress" and 48) or 33
    c.Row=create("CanvasGroup",self.Content,{Size=UDim2.new(1,0,0,h),BorderSizePixel=0,LayoutOrder=w._serial,Active=true}); w:_bind(c.Row,"BackgroundColor3","row"); round(c.Row,4)
    local label=w:_text(c.Row,c.Name,{Position=UDim2.fromOffset(8,0),Size=UDim2.new(.52,-8,1,0),TextSize=11}); c.Label=label
    local function right(width) return {Position=UDim2.new(1,-width-7,.5,-12),Size=UDim2.fromOffset(width,24),TextSize=10} end
    local function act(fn) return function() if not c.Disabled then fn() end end end
    c.Row.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton2 and not c.Disabled then c:_context() end end)
    if kind=="toggle" or kind=="checkbox" then
        local b=w:_button(c.Row,"",right(kind=="checkbox" and 24 or 30),act(function() c:Set(not c.Value) end),"hover")
        if kind=="toggle" then b.Size=UDim2.fromOffset(30,16); b.Position=UDim2.new(1,-37,.5,-8); round(b,9)
            local dot=w:_frame(b,"muted",{Position=UDim2.fromOffset(2,2),Size=UDim2.fromOffset(12,12)}); round(dot,9)
            c.Draw=function() w:_bind(b,"BackgroundColor3",c.Value and "accent" or "hover"); w:_bind(dot,"BackgroundColor3",c.Value and "ink" or "muted"); dot.Position=UDim2.fromOffset(c.Value and 16 or 2,2) end
        else c.Draw=function() b.Text=c.Value and "✓" or "□" end end
    elseif kind=="button" then
        w:_button(c.Row,o.ButtonText or "Run",right(70),act(function() call(o.Callback) end),"input")
    elseif kind=="dropdown" then
        local b; b=w:_button(c.Row,"",right(112),act(function() c:_dropdown(b) end),"input")
        c.Draw=function() b.Text=(c.Multi and (#c.Value>0 and table.concat(c.Value,", ") or "Select options") or c.Value).."  ▾" end
    elseif kind=="segment" then
        c.SegmentFrame=w:_frame(c.Row,"input",{Position=UDim2.new(.48,0,.5,-12),Size=UDim2.new(.52,-7,0,24)}); round(c.SegmentFrame); c:_buildSegments()
        c.Draw=function() for v,b in pairs(c.SegmentButtons) do w:_bind(b,"BackgroundColor3",v==c.Value and "selected" or "input") end end
    elseif kind=="input" or kind=="number" then
        local b=w:_box(c.Row,"",right(110)); b.PlaceholderText=o.PlaceholderText or "Enter value"
        b.FocusLost:Connect(function() if not c.Disabled then c:Set(b.Text) end; c:_draw() end); c.Draw=function() b.Text=tostring(c.Value) end
    elseif kind=="stepper" then
        local b=w:_text(c.Row,"",{Position=UDim2.new(1,-75,.5,-12),Size=UDim2.fromOffset(42,24),TextXAlignment=Enum.TextXAlignment.Center,TextSize=11})
        w:_button(c.Row,"−",{Position=UDim2.new(1,-100,.5,-12),Size=UDim2.fromOffset(24,24)},act(function() c:Set(c.Value-c.Step) end),"input")
        w:_button(c.Row,"+",{Position=UDim2.new(1,-31,.5,-12),Size=UDim2.fromOffset(24,24)},act(function() c:Set(c.Value+c.Step) end),"input"); c.Draw=function() b.Text=tostring(c.Value) end
    elseif kind=="slider" or kind=="range" or kind=="progress" then
        label.Size=UDim2.new(.6,-8,0,24)
        local dual=kind=="range"; local display=w:_text(c.Row,"",{Position=UDim2.new(.6,0,0,0),Size=UDim2.new(.4,-8,0,24),TextXAlignment=Enum.TextXAlignment.Right,TextSize=10},nil,"muted")
        local track=w:_frame(c.Row,nil,{Position=UDim2.fromOffset(10,24),Size=UDim2.new(1,-20,0,19),Active=true})
        local rail=w:_frame(track,"rail",{Position=UDim2.fromOffset(0,7),Size=UDim2.new(1,0,0,5)}); round(rail,2)
        local fill=w:_frame(rail,"fill",{Size=UDim2.fromScale(0,1)}); round(fill,2)
        local handles={}
        if kind~="progress" then for i=1,(dual and 2 or 1) do handles[i]=w:_frame(rail,"accent",{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(5,14),ZIndex=3}); round(handles[i],2) end end
        local function pct(v) return (v-c.Min)/(c.Max-c.Min) end
        c.Draw=function()
            local a,b=0,0; if dual then a,b=pct(c.Value[1]),pct(c.Value[2]) else b=pct(c.Value) end
            fill.Position=UDim2.fromScale(a,0); fill.Size=UDim2.fromScale(b-a,1)
            if dual then handles[1].Position=UDim2.fromScale(a,.5); handles[2].Position=UDim2.fromScale(b,.5) elseif handles[1] then handles[1].Position=UDim2.fromScale(b,.5) end
            display.Text=(dual and (tostring(c.Value[1]).." – "..tostring(c.Value[2])) or tostring(c.Value))..(o.Suffix or "")
        end
        if kind~="progress" then track.InputBegan:Connect(function(i)
            if c.Disabled or (i.UserInputType~=Enum.UserInputType.MouseButton1 and i.UserInputType~=Enum.UserInputType.Touch) then return end
            local function point(x) return c.Min+math.clamp((x-rail.AbsolutePosition.X)/math.max(1,rail.AbsoluteSize.X),0,1)*(c.Max-c.Min) end
            local v=point(i.Position.X); local index=dual and (math.abs(v-c.Value[1])<=math.abs(v-c.Value[2]) and 1 or 2) or 1
            local function move(x) if c.Destroyed or c.Disabled then return end; local n=point(x); if dual then local a=c:Get(); a[index]=index==1 and math.min(n,a[2]) or math.max(n,a[1]); c:Set(a) else c:Set(n) end end
            w._slider={input=i,move=move,control=c}; move(i.Position.X)
        end) end
    elseif kind=="color" then
        local b; b=w:_button(c.Row,"",right(36),act(function()
            local p=w:_popupAt(c.Name,b,245,188); local hex=w:_box(p,"#"..c.Value:ToHex(),{Size=UDim2.new(1,-4,0,30),ZIndex=22,LayoutOrder=0}); hex.PlaceholderText="HEX color"
            local rgb={}; for i,name in ipairs({"R","G","B"}) do rgb[i]=w:_box(p,tostring(math.round(c.Value[name]*255)),{Size=UDim2.new(1,-4,0,25),ZIndex=22,LayoutOrder=i}); rgb[i].PlaceholderText=name end
            hex.FocusLost:Connect(function() c:Set(hex.Text); hex.Text="#"..c.Value:ToHex(); for i,k in ipairs({"R","G","B"}) do rgb[i].Text=tostring(math.round(c.Value[k]*255)) end end)
            for _,box in ipairs(rgb) do box.FocusLost:Connect(function() local a={}; for i,x in ipairs(rgb) do a[i]=math.clamp(tonumber(x.Text) or 0,0,255); x.Text=tostring(a[i]) end; c:Set(Color3.fromRGB(a[1],a[2],a[3])); hex.Text="#"..c.Value:ToHex() end) end
        end),"input"); w._colors[b].BackgroundColor3=nil; c.Draw=function() b.BackgroundColor3=c.Value end
    elseif kind=="keybind" then
        local b=w:_button(c.Row,"",right(100),act(function() w:_closePopup(); w._capture=c; c:_draw() end),"input"); c.Draw=function() b.Text=w._capture==c and "Press a key..." or c.Value end
    elseif kind=="paragraph" then
        label.Position=UDim2.fromOffset(8,4); label.Size=UDim2.new(1,-16,0,20)
        local t=w:_text(c.Row,"",{Position=UDim2.fromOffset(8,25),Size=UDim2.new(1,-16,1,-30),TextWrapped=true,TextTruncate=Enum.TextTruncate.None,TextYAlignment=Enum.TextYAlignment.Top,TextSize=11},nil,"muted"); c.Draw=function() t.Text=c.Value end
    elseif kind=="status" then
        local t=w:_text(c.Row,"",right(105),nil,"muted"); t.TextXAlignment=Enum.TextXAlignment.Right; c.Draw=function() t.Text=c.Value end
    elseif kind=="label" then label.Size=UDim2.new(1,-16,1,0); c.Draw=function() label.Text=c.Value~="" and c.Value or c.Name end end
    w.Controls[flag]=c; w.Flags[flag]=c:Get(); table.insert(self.Controls,c); c:_draw(); c:SetDisabled(o.Disabled==true)
    for _,other in pairs(w.Controls) do other.Row.Visible=other:_allowed() end; return c
end
local methods={Toggle="toggle",Checkbox="checkbox",Button="button",Slider="slider",RangeSlider="range",Dropdown="dropdown",Segment="segment",Input="input",Number="number",Stepper="stepper",ColorPicker="color",Keybind="keybind",Paragraph="paragraph",Label="label",Progress="progress",Status="status"}
for name,kind in pairs(methods) do
    local method="Create"..name; local k=kind
    Section[method]=function(self,o) return self:_create(k,o) end
    Tab[method]=function(self,o) return self:_default()[method](self:_default(),o) end
end
function Window:Get(flag) local c=assert(self.Controls[flag],"Unknown flag"); return c:Get() end
function Window:Set(flag,value,silent) return assert(self.Controls[flag],"Unknown flag"):Set(value,silent) end
function Window:Snapshot()
    local values,pins={},{}
    for flag,c in pairs(self.Controls) do
        if not table.find({"button","paragraph","label","status","progress"},c.Kind) then values[flag]=c.Kind=="color" and ("#"..c.Value:ToHex()) or c:Get() end
        if self.Favorites[flag] then table.insert(pins,flag) end
    end
    return {Version=1,Values=values,Pins=pins,Theme=self.ThemeName}
end
function Window:Restore(data,silent)
    if type(data)~="table" or data.Version~=1 or type(data.Values)~="table" then return false,"Invalid configuration" end
    local pending={}
    for flag,v in pairs(data.Values) do local c=self.Controls[flag]; if c then local n,ok=c:_validate(v); if not ok then return false,"Invalid value: "..flag end; pending[flag]=n end end
    for flag,v in pairs(pending) do self.Controls[flag]:Set(v,silent) end
    if type(data.Pins)=="table" then table.clear(self.Favorites); for _,flag in ipairs(data.Pins) do if self.Controls[flag] then self.Favorites[flag]=true end end end
    if type(data.Theme)=="string" and Library.Themes[data.Theme] then self:SetTheme(data.Theme) end; if self.FavoritePage.Visible then self:_favorites() end; return true
end
function Window:ExportConfig() return Http:JSONEncode(self:Snapshot()) end
function Window:ImportConfig(json,silent)
    if type(json)~="string" or #json>100000 then return false,"Invalid JSON size" end
    local ok,data=pcall(function() return Http:JSONDecode(json) end); if not ok then return false,"Invalid JSON" end; return self:Restore(data,silent)
end
function Window:SaveProfile(name) self.Profiles[name or "Default"]=self:ExportConfig(); return self.Profiles[name or "Default"] end
function Window:LoadProfile(name,silent) local v=self.Profiles[name or "Default"]; if not v then return false,"Profile not found" end; return self:ImportConfig(v,silent) end
function Window:_settings()
    local list=self:_popupAt("Settings",self.SettingsButton,math.min(316,self.Root.Size.X.Offset),math.min(350,self.Root.Size.Y.Offset)); local function b(text,fn)
        return self:_button(list,text,{Size=UDim2.new(1,-4,0,29),ZIndex=22,LayoutOrder=#list:GetChildren()},fn,"row")
    end
    for _,name in ipairs({"Original","Obsidian","Graphite","Midnight","Titanium","Porcelain"}) do b((self.ThemeName==name and "✓  " or "")..name,function() self:SetTheme(name); self:_settings() end) end
    b(self.Collapsed and "Expand sidebar" or "Collapse sidebar",function() self:SetCollapsed(not self.Collapsed); self:_settings() end)
    b("Save session profile",function() self:SaveProfile(); self:Notify("Configuration saved for this session") end)
    b("Load session profile",function() local ok,err=self:LoadProfile(); self:Notify(ok and "Configuration loaded" or err) end)
end
return Library
