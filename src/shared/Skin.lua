-- All game surfaces use the same image tiles, borders, title and button motion as MainHUD.
local S=game:GetService("ReplicatedStorage")
local base=S:WaitForChild("MainHUD")
local kit=base.LeftMenu
local Tween=game:GetService("TweenService")
local U,V,C=UDim2.new,Vector2.new,Color3.fromHex
local Skin={reduced=false}
local inks={
    amber={"FFEB54","FF9400","B54D0B"}, rose={"FF879C","F42150","AB1539"},
    lime={"A9FC3D","32C33B","187C23"}, aqua={"58FFF1","01B6BD","098291"},
    blue={"55D9FF","2673F7","183DA1"}, violet={"D87DFF","834AF2","5124AF"},
    pink={"FF94F8","E52AC2","A5147F"}, stone={"7385A9","425374","24314B"},
    slate={"464563","26283F","141425"}, ice={"96F6FF","459CFF","2065C1"},
    mint={"9CFDC9","14CC93","049073"}
}
-- Zero-based index in the free gvesster sheet included with UI Pack.
local cells={Gem=17,Forge=26,Progress=33,Pets=42,Training=29,Skyport=7,SkyportGate=7,Hatch=41,Reveal=11,Passes=12,Owl=45,Egg=40,Magnet=13,Potion=9,gift=0,Rebirth=1,Confirm=1,Journal=2,Gear=3,Wheel=4,Daily=5,Settings=6,Atlas=7,
    Star=11,Crown=12,Cash=14,Coin=15,Spark=17,Lock=18,Guide=19,Tidegarden=20,Pulse=21,
    Fire=23,Trails=24,Ember=25,Crate=26,Skills=29,Shop=30,Menu=31,Trials=32,Trophy=33,
    Crew=34,Key=35,Check=36,Close=56,Plus=38,Zoom=39,Ice=43,Freebies=0,Rewards=0,Lesson=11}
local art={Shop="98532188147612",Rewards="134147866725145",Gear="101449658704275",
    Speed="132798673766498",Settings="18801194936",Time="94589357010909",
    Codes="72746667823453",Wheel="111942065718252",Daily="109704925145696",Journal="99824472018521"}
local templates={amber="ShopButton",lime="RewardsButton",rose="DailyButton",blue="CodesButton",rainbow="LuckyWheelButton"}
local white=C("FFFFFF")
local function loc(o,x,y,w,h)
    o.AnchorPoint=V(0,0) o.Position=U(0,x,0,y) o.Size=U(0,w,0,h)
    return o
end
local function center(o,x,y,w,h)
    o.AnchorPoint=V(.5,.5) o.Position=U(0,x+w/2,0,y+h/2) o.Size=U(0,w,0,h)
    return o
end
function Skin.new(parent,c,props)
    local o=Instance.new(c)
    for k,v in pairs(props) do o[k]=v end
    o.Parent=parent
    return o
end
function Skin.group(parent,name,x,y,w,h,z)
    return loc(Skin.new(parent,"Frame",{Name=name,BackgroundTransparency=1,ZIndex=z or 1}),x,y,w,h)
end
function Skin.tw(o,t,props,bounce)
    if Skin.reduced then for k,v in pairs(props) do o[k]=v end return end
    Tween:Create(o,TweenInfo.new(t,bounce and Enum.EasingStyle.Back or Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props):Play()
end
function Skin.stroke(o,n)
    local edge=Skin.new(o,"UIStroke",{Color=C("110D20"),Thickness=n or 3,LineJoinMode=Enum.LineJoinMode.Round})
    return edge
end
function Skin.write(parent,name,x,y,w,h,str,fontSize,color,align,z)
    local l=kit.ShopButton.Label:Clone()
    l.Name=name l.Text=str l.TextColor3=color or white l.TextXAlignment=align or Enum.TextXAlignment.Left
    l.TextWrapped=true l.TextScaled=true l.ZIndex=z or 8 l.TextStrokeTransparency=1
    loc(l,x,y,w,h)
    l.TextOutline.Thickness=math.max(1.65,fontSize*.095)
    Skin.new(l,"UITextSizeConstraint",{MinTextSize=7,MaxTextSize=fontSize})
    l.Parent=parent
    return l
end
function Skin.picture(o,key)
    o.ScaleType=Enum.ScaleType.Fit
    if art[key] then
        o.Image="rbxassetid://"..art[key] o.ImageRectSize=V(0,0) o.ImageRectOffset=V(0,0)
    else
        local i=cells[key] or 11
        o.Image="rbxassetid://80802791043649" o.ImageRectSize=V(128,128)
        o.ImageRectOffset=V((i%8)*128,math.floor(i/8)*128)
    end
    o.ImageColor3=white o.ImageTransparency=0
end
function Skin.icon(parent,key,x,y,w,h)
    local icon=kit.ShopButton.Icon:Clone()
    center(icon,x,y,w,h or w) Skin.picture(icon,key) icon.Rotation=0 icon.ZIndex=6 icon.Parent=parent
    return icon
end
local function gradient(o)
    return o:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient",o)
end
function Skin.color(o,theme)
    local shades=inks[theme]
    if not shades then return end
    local face=o.ButtonBackground
    local grad=gradient(face)
    grad.Color=ColorSequence.new(C(shades[1]),C(shades[2])) grad.Rotation=90
    face.BackgroundColor3=white
    o.BackgroundColor3=C(shades[3])
    face.ImageTransparency=theme=="slate" and .78 or .50
    if face:FindFirstChild("InnerStroke") then
        local border=face.InnerStroke
        border.Color=white border.Thickness=2.5
        gradient(border).Color=ColorSequence.new(C(shades[1]),white)
    end
end
local function stamp(parent,name,x,y,w,h,theme)
    local tile=kit[templates[theme] or "CodesButton"]:Clone()
    tile.Name=name center(tile,x,y,w,h)
    if not templates[theme] then Skin.color(tile,theme) end
    tile.ZIndex=3
    tile.Parent=parent
    return tile
end
function Skin.plate(parent,name,x,y,w,h,theme)
    local a=stamp(parent,name,x,y,w,h,theme)
    a.HitTarget:Destroy() a.Icon:Destroy() a.Label:Destroy()
    a.ButtonBackground.Size=U(1,0,1,-4)
    return a
end
function Skin.feedback(tile,b)
    local s=tile:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",tile)
    local pic=tile:FindFirstChild("Icon")
    local rest=pic and pic.Rotation or 0
    local function motion(a)
        if tile:GetAttribute("Wide") then a=1+(a-1)*.33 end
        Skin.tw(s,.14,{Scale=Skin.reduced and 1 or a},a>1)
        if pic then Skin.tw(pic,.15,{Rotation=rest+((a==1 or Skin.reduced) and 0 or -11)}) end
    end
    b.MouseEnter:Connect(function() motion(1.065) end)
    b.MouseLeave:Connect(function() motion(1) end)
    b.SelectionGained:Connect(function() motion(1.065) end)
    b.SelectionLost:Connect(function() motion(1) end)
    b.MouseButton1Down:Connect(function() motion(.91) end)
    b.MouseButton1Up:Connect(function() motion(1) end)
    b.Activated:Connect(function() motion(1) end)
end
function Skin.bind(tile,fn)
    local b=tile:FindFirstChild("HitTarget") or kit.ShopButton.HitTarget:Clone()
    b.Parent=tile b.Selectable=true b.ZIndex=50 b.Active=true
    b.Activated:Connect(fn)
    Skin.feedback(tile,b)
    return b
end
function Skin.tile(parent,key,title,x,y,w,h,theme,fn,wide)
    local a=stamp(parent,key.."Button",x,y,w,h,theme)
    Skin.picture(a.Icon,key)
    a.Label.Text=title a.Label.TextScaled=true a.Icon.Rotation=0
    if wide then
        local sz=math.min(h*.92,w*.34)
        center(a.Icon,6,(h-sz)/2-3,sz,sz)
        loc(a.Label,sz+10,2,w-sz-19,h-10)
        Skin.new(a.Label,"UITextSizeConstraint",{MinTextSize=8,MaxTextSize=math.floor(h*.46)})
    else
        a.Icon.Position=U(.5,0,.385,0) a.Icon.Size=U(.7,0,.64,0) a.Icon.AnchorPoint=V(.5,.5)
        a.Label.Position=U(.5,0,1,-8) a.Label.Size=U(.94,0,.27,0) a.Label.AnchorPoint=V(.5,1)
        Skin.new(a.Label,"UITextSizeConstraint",{MinTextSize=8,MaxTextSize=math.floor(h*.218)})
    end
    a.Label.TextOutline.Thickness=h>=100 and 3.1 or 2.4
    Skin.bind(a,fn)
    return a
end
function Skin.action(parent,name,text,x,y,w,h,theme,fn)
    local a=stamp(parent,name,x,y,w,h,theme)
    a.Icon:Destroy()
    a.Label.Text=text
    loc(a.Label,5,1,w-10,h-8)
    a.Label.TextWrapped=true a.Label.TextScaled=true a.Label.TextOutline.Thickness=2.4
    Skin.new(a.Label,"UITextSizeConstraint",{MinTextSize=8,MaxTextSize=math.floor(h*.49)})
    if fn then Skin.bind(a,fn) else a.HitTarget:Destroy() end
    return a
end
-- Copy the chrome once. Opening a menu does not allocate another full store.
local shell=base.ShopMenu.Frame:Clone()
shell.ScrollingFrame:Destroy()
function Skin.window(parent,key,title,width,height,theme,leave)
    local w=shell:Clone()
    w.Name=key w.Size=U(0,width,0,height) w.Visible=true
    local head=w.Header
    head.Size=U(1,0,0,82)
    head.ZIndex=4
    head.Title.Text=title head.TitleShadow.Text=title
    Skin.picture(head.CartIcon,key)
    head.CartIcon.Size=U(0,72,0,72)
    head.CartIcon.Position=U(0,47,.5,0)
    head.Title.Position=U(0,90,.5,0) head.TitleShadow.Position=U(0,90,.5,4)
    head.Title.Size=U(1,-184,.62,0) head.TitleShadow.Size=head.Title.Size
    local x=w.Close
    x.Position=U(1,-44,0,41) x.Size=U(0,57,0,57)
    x.Selectable=true
    x.Activated:Connect(leave)
    Skin.feedback(x,x)
    local body=Skin.group(w,"Body",0,82,width,height-82,1)
    w.Parent=parent
    return w,body
end
-- Stretch the Shop's two-column pass art into one selection strip.
function Skin.strip(parent,key,title,detail,caption,theme,w,h,x,y,narrow,fn)
    local card=base.ShopMenu.Frame.ScrollingFrame.Passes.Growth:Clone()
    card.Name=key.."Card"
    card:SetAttribute("Wide",true)
    center(card,x,y,w,h)
    card.ZIndex=3 card.AutoButtonColor=false card.Active=fn~=nil card.Selectable=fn~=nil
    local shades=inks[theme] or inks.blue
    gradient(card).Color=ColorSequence.new(C(shades[1]),C(shades[2]))
    local edge=math.min(74,h-8)
    center(card.Icon,5,(h-edge)/2,edge,edge)
    Skin.picture(card.Icon,key)
    card.GlowClip.Glow.Position=U(0,edge*.5+5,.5,0)
    card.GlowClip.Glow.Size=U(0,h*1.95,0,h*1.95)
    card.GlowClip.Glow.ImageTransparency=.49
    local left=edge+14
    local cw=caption and (narrow and 129 or 169) or 0
    local room=w-left-cw-(caption and 28 or 12)
    local function line(l,str,y0,lh,max)
        loc(l,left,y0,room,lh)
        l.Text=str l.TextColor3=white l.TextXAlignment=Enum.TextXAlignment.Left
        l.TextScaled=true l.TextWrapped=true l.ZIndex=7
        local outline=l:FindFirstChildOfClass("UIStroke")
        if outline then outline.Thickness=max>=24 and 2.6 or 1.9 end
        Skin.new(l,"UITextSizeConstraint",{MinTextSize=7,MaxTextSize=max})
    end
    line(card.Title,title,4,h*.42,narrow and 23 or 27)
    line(card.Desc,detail,5+h*.42,h*.5-5,narrow and 18 or 19)
    card.Btns:Destroy()
    if caption then
        local bh=math.min(60,h-20)
        local tag=Skin.action(card,"Value",caption,w-cw-12,(h-bh)/2,cw,bh,fn and (theme=="rose" and "amber" or "lime") or "stone",nil)
        tag.ZIndex=8
    end
    if fn then
        card.Activated:Connect(fn)
        Skin.feedback(card,card)
    end
    card.Parent=parent
    return card
end
function Skin.meter(parent,x,y,w,h,col)
    local rail=Skin.new(parent,"Frame",{ZIndex=7,BackgroundColor3=C("201C35"),BorderSizePixel=0})
    loc(rail,x,y,w,h) Skin.stroke(rail,2)
    local fill=Skin.new(rail,"Frame",{ZIndex=8,BackgroundColor3=col,BorderSizePixel=0,Size=U(0,0,1,0)})
    Skin.new(fill,"UIGradient",{Rotation=90,Color=ColorSequence.new(white,C("BBCAFF"))})
    return fill
end
function Skin.burst(o)
    if Skin.reduced then return end
    local s=o:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",o)
    s.Scale=.82 Skin.tw(s,.29,{Scale=1},true)
end
function Skin.glints(root)
    local list={}
    for _,a in ipairs(root:GetDescendants()) do
        if a.Name=="InnerStrokeGradient" and a:IsA("UIGradient") then table.insert(list,a) end
    end
    return list
end
function Skin.rotate(list,t)
    if Skin.reduced then return end
    for i,g in ipairs(list) do g.Rotation=(t*74+i*17)%360 end
end
return Skin
