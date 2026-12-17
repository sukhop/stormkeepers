-- All game surfaces use the same image tiles, borders, title and button motion as MainHUD.
local S=game:GetService("ReplicatedStorage")
local base=S:WaitForChild("MainHUD")
local kit=base.LeftMenu
local Tween=game:GetService("TweenService")
local U,V,C=UDim2.new,Vector2.new,Color3.fromHex
local Rules=require(S:WaitForChild("Rules"))
local Skin={reduced=false}
local inks={
    amber={"FFE786","F59D19","9B4817"}, rose={"FF9B9C","EF425E","96223F"},
    lime={"A0F887","38B962","1B6D40"}, aqua={"7DFBFF","1BBCC6","106583"},
    blue={"93D9FF","3885EF","224EAA"}, violet={"E4AAFF","9851F1","5522A4"},
    pink={"FFACE4","EF54A3","9F2C70"}, stone={"938FB7","504669","302943"},
    slate={"45396E","241F47","171431"}, ice={"97F0FF","4A9CEB","2361A6"},
    mint={"9BFACF","22CC9E","096E65"},rainbow={"A5DEFF","7372F9","4836A2"}
}
-- Zero-based index in the free gvesster sheet included with UI Pack.
local cells={Gem=17,Forge=26,Progress=33,Pets=42,Training=29,Skyport=7,SkyportGate=7,Hatch=41,Reveal=11,Passes=12,Owl=45,Egg=40,Magnet=13,Potion=9,gift=0,Rebirth=1,Confirm=1,Journal=2,Gear=3,Wheel=4,Daily=5,Settings=6,Atlas=7,
    Courses=33,Arts=23,Cast=21,Heist=40,Aqua=21,Wind=17,
    Star=11,Crown=12,Cash=14,Coin=15,Spark=17,Guide=19,Tidegarden=20,Pulse=21,
    Fire=23,Trails=24,Ember=25,Crate=26,Skills=29,Shop=30,Menu=31,Trials=32,Trophy=33,
    Crew=34,Key=35,Check=36,Close=56,Plus=38,Zoom=39,Ice=43,Freebies=0,Rewards=0,Lesson=11}
-- UIverse Main HUD (111515176976335) and Skill Tree (77441472563864), Creator Store.
local art={CoinStack="85240911364466",ExtraSlots="81218686590909",GoldTouch="70779069754049",QuickHands="101326031808209",
    Progress="97945893037460",Skills="71458718634620",Rebirth="140278815612317",Cast="109772672051925",Arts="109772672051925",
    Time="98198914956079",Crew="89163886282456",Plus="86183181280312",gift="134148132281884",
    Shop="98532188147612",Rewards="134147866725145",Gear="101449658704275",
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
    if key=="Pets" then
        o.Image="rbxassetid://131361902492368" o.ImageRectSize=V(196,196)
        o.ImageRectOffset=V(618,210)
    elseif art[key] then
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
function Skin.round(o,r)
    local corner=o:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",o)
    corner.CornerRadius=UDim.new(0,r)
    return o
end
function Skin.surface(parent,name,x,y,w,h,top,bottom,border,r,z)
    local a=Skin.group(parent,name,x,y,w,h,z or 2)
    a.BackgroundColor3=white a.BackgroundTransparency=0 a.BorderSizePixel=0
    Skin.round(a,r or 16)
    Skin.new(a,"UIGradient",{Rotation=90,Color=ColorSequence.new(C(top),C(bottom))})
    if border then Skin.stroke(a,2.5).Color=C(border) end
    return a
end
function Skin.color(o,theme)
    local shades=inks[theme]
    if not shades then return end
    local face=o.ButtonBackground
    local grad=gradient(face)
    grad.Color=ColorSequence.new(C(shades[1]),C(shades[2])) grad.Rotation=90
    face.BackgroundColor3=white
    o.BackgroundColor3=C(shades[3])
    face.ImageTransparency=.91
    if face:FindFirstChild("InnerStroke") then
        local border=face.InnerStroke
        border.Color=white border.Thickness=2.5
        gradient(border).Color=ColorSequence.new(C(shades[1]),white)
    end
end
local function stamp(parent,name,x,y,w,h,theme)
    local tile=kit[templates[theme] or "CodesButton"]:Clone()
    tile.Name=name center(tile,x,y,w,h)
    local radius=math.min(18,math.floor(math.min(w,h)*.24))
    Skin.round(tile,radius)
    local face=tile.ButtonBackground
    Skin.round(face,math.max(3,radius-2))
    face.BackgroundHighlights:Destroy()
    face.Size=U(1,-4,1,-8) face.Position=U(0,2,0,2)
    tile.OuterStroke.Color=C("16112C") tile.OuterStroke.Thickness=2.6
    Skin.color(tile,theme)
    face.InnerStroke.Thickness=1.7 face.InnerStroke.Transparency=.3
    face.ImageTransparency=.95
    if theme~="slate" and theme~="stone" then
        local gloss=Skin.new(face,"Frame",{Name="Gleam",BorderSizePixel=0,BackgroundColor3=white,
            BackgroundTransparency=.61,Position=U(.12,0,0,4),Size=U(.38,0,0,2),ZIndex=2})
        Skin.round(gloss,2)
    end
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
function Skin.shake(tile)
    if Skin.reduced or tile:GetAttribute("Shaking") then return end
    tile:SetAttribute("Shaking",true)
    local pos=tile.Position
    task.spawn(function()
        for _,dx in ipairs({-5,4,-3,2,0}) do
            if not tile.Parent then return end
            Skin.tw(tile,.045,{Position=pos+U(0,dx,0,0)})
            task.wait(.053)
        end
        tile:SetAttribute("Shaking",nil)
    end)
end
function Skin.afford(tile,pic,label,ok)
    local old=tile:GetAttribute("Available")
    if old==ok then return end
    tile:SetAttribute("Available",ok)
    if pic then
        if pic:IsA("ViewportFrame") or pic:IsA("ImageLabel") then Skin.tw(pic,.2,{ImageTransparency=ok and 0 or .55}) end
    end
    if label then Skin.tw(label,.2,{TextColor3=ok and white or C("FF929E")}) end
    if old==false and ok then Skin.burst(tile) end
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
        local sz=math.min(h*.77,w*.31)
        center(a.Icon,6,(h-sz)/2-3,sz,sz)
        loc(a.Label,sz+10,h*.29-3,w-sz-19,h*.42)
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
function Skin.window(parent,key,title,width,height,theme,leave)
    local w=Skin.surface(parent,key,0,0,width,height,"412B71","181432","9778EE",23,10)
    w.AnchorPoint=V(.5,.5) w.Position=U(.5,0,.5,0) w.Active=true
    Skin.new(w,"UIScale",{Name="PopScale"})
    local colors=inks[theme] or inks.violet
    local head=Skin.surface(w,"Header",5,5,width-10,73,colors[1],colors[2],nil,18,4)
    local pic=Skin.icon(head,key,10,4,65)
    pic.Name="CartIcon" pic.Rotation=-6
    local shadow=Skin.write(head,"TitleShadow",82,10,width-184,61,string.upper(title),39,C("24183B"),Enum.TextXAlignment.Left,5)
    local label=Skin.write(head,"Title",82,6,width-184,61,string.upper(title),39,white,Enum.TextXAlignment.Left,6)
    for _,l in ipairs({shadow,label}) do
        l.AnchorPoint=V(0,.5) l.Position=U(0,82,.5,l==shadow and 3 or -1)
        l.TextOutline.Thickness=3.5
    end
    local close=Skin.action(w,"Close","X",width-70,12,57,57,"rose",leave)
    close.ZIndex=9
    local body=Skin.group(w,"Body",0,82,width,height-82,1)
    return w,body
end
-- Reuse the same rounded controls on the Gear, Progress and owner pages.
function Skin.strip(parent,key,title,detail,caption,theme,w,h,x,y,narrow,fn)
    local card=Skin.new(nil,"TextButton",{Name=key.."Card",Text="",BackgroundColor3=white,BorderSizePixel=0,
        ZIndex=3,AutoButtonColor=false,Active=fn~=nil,Selectable=fn~=nil})
    card:SetAttribute("Wide",true)
    center(card,x,y,w,h)
    local shades=inks[theme] or inks.blue
    gradient(card).Color=ColorSequence.new(C(shades[1]):Lerp(C("241F44"),.44),C(shades[2]):Lerp(C("16132C"),.66))
    gradient(card).Rotation=74
    Skin.round(card,16)
    Skin.stroke(card,2).Color=C(shades[1])
    local edge=math.min(74,h-8)
    Skin.icon(card,key,6,(h-edge)/2,edge)
    local left=edge+14
    local cw=caption and (narrow and 129 or 169) or 0
    local room=w-left-cw-(caption and 28 or 12)
    Skin.write(card,"Title",left,4,room,h*.42,title,narrow and 23 or 27,white)
    Skin.write(card,"Desc",left,5+h*.42,room,h*.5-5,detail,narrow and 18 or 19,C("F4F0FF"))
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
-- Build accessories in model space so the hatch, collection and follower match.
function Skin.companion(i,form,coat)
    local pet=S.Art["Buddy"..i]:Clone()
    local F,A,W=CFrame.new,CFrame.Angles,Vector3.new
    local home=pet:GetPivot()
    local base=C(Rules.Eggs[i][8])
    local tint=form>1 and C(Rules.forms[form][4]) or base
    local paint=Rules.coats[coat or 0]
    if paint then tint=C(paint[2]) end
    local metal=C("FFC347")
    local dark=C("372250")
    local function piece(name,cf,size,color,shape)
        local p=Instance.new("Part")
        p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false
        p.Name=name p.Material=Enum.Material.SmoothPlastic p.Shape=shape or Enum.PartType.Block
        p.Color=color p.Size=size p.CFrame=home*cf p.Parent=pet
        return p
    end
    for _,p in ipairs(pet:GetChildren()) do
        if p:IsA("BasePart") and p.Transparency<1 and (form>1 or paint) then
            local _,sat,brightness=p.Color:ToHSV()
            if sat>.32 and brightness>.55 and p.Name~="Cheek" then
                p.Color=p.Color:Lerp(tint,paint and .86 or .6)
            end
        end
    end
    for _,side in ipairs({-1,1}) do
        for k=1,(i>=5 and 4 or 3) do
            local h=(i==2 or i==3) and 1.05 or 1.42
            local wing=F(side*(.96+k*.22),-.67+k*.23,-.48)*A(0,.18*side,-side*(.46+k*.1))
            piece("Spirit feather",wing,W(.32,h,.23),k==1 and metal or tint:Lerp(white,.18*k),Enum.PartType.Ball)
            piece("Flight tip",wing*F(0,h*.42,0)*A(0,0,.78),W(.16,.16,.18),metal)
        end
        piece("Ribbon",F(side*.34,-.78,.78)*A(.31,0,side*.5),W(.24,.63,.09),dark)
        if form>1 then
            piece("Orbit",F(1.44*side,.98,-.1)*A(0,0,.785),W(.36,.36,.32),tint).Material=Enum.Material.Neon
        end
    end
    local design=({"sun","flower","flame","ice","moon","royal"})[i]
    local top=i==2 and 1.39 or 1.53
    for k=-1,1 do
        local h=.46+(k==0 and .29 or 0)
        piece(design,F(.39*k,top,0)*A(.14,0,-k*.42),W(.27,h,.34),metal)
        piece("Jewel",F(.49*k,top+h*.48,0)*A(0,0,.78),W(.22,.22,.22),tint)
    end
    piece("Tiara",F(0,top-.22,0),W(1.15,.18,.68),metal)
    if paint then
        for _,side in ipairs({1,-1}) do
            local gem=F(1.58*side,.55,-.25)*A(0,0,.785)
            piece("Halo",gem,W(.64,.64,.15),C(paint[3]))
            piece("Facet",gem*F(0,0,.11),W(.4,.4,.14),tint).Material=Enum.Material.Neon
        end
    end
    if form>1 then
        for j=1,16 do
            local a=j*math.pi/8
            piece("Halo",F(0,2.38,0)*A(.16,0,-.13)*A(0,a,0)*F(0,0,.85),W(.35,.075,.085),
                j%4==0 and white or tint).Material=Enum.Material.Neon
        end
    end
    return pet
end

function Skin.odds(parent,w,h)
    local sheet=Skin.surface(parent,"OddsTable",0,0,w,h,"322855","171630","B98EFF",15,21)
    local mid=Enum.TextXAlignment.Center
    local pitch=h/9
    local col=(w-12)/5
    local function cell(x,y,s,color)
        Skin.write(sheet,"Chance",6+x*col,3+y*pitch,col-3,pitch*.88,s,19,color or white,mid)
    end
    cell(0,0,"Pet / Form")
    for j,m in ipairs(Rules.forms) do cell(j,0,m[1].." "..m[2]/2 .."%",C(m[4])) end
    for i,a in ipairs(Rules.Eggs) do
        cell(0,i,a[1].." "..Rules.weights[i]/2 .."%",C(a[8]))
        for j,m in ipairs(Rules.forms) do cell(j,i,string.format("%g%%",Rules.weights[i]*m[2]/400)) end
    end
    Skin.write(sheet,"Notes",9,pitch*7,w-18,pitch*1.85,
        "Each egg rolls one pet and one form. Duplicates add a level or 1 gem at Lv 10.\nBest form stays active. Solar +15%, Tempest +35%, Eclipse +80% bank pay.",17,C("FFEBA9"),mid)
    return sheet
end
return Skin
