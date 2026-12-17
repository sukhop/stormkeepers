-- MainHUD visual layer. UIverse kit artwork and controls from EvannT-acc/roblox-ui-kits.
-- Only Stormkeepers' server can change currency, spins or progress.
local S=game:GetService("ReplicatedStorage")
local P=game:GetService("Players").LocalPlayer
local R=require(S:WaitForChild("Rules"))
local E=S:WaitForChild("Storm")
local TS=game:GetService("TweenService")
local U,V,C=UDim2.new,Vector2.new,Color3.fromHex
local Skin=require(S:WaitForChild("Skin"))
local gui=S:WaitForChild("MainHUD"):Clone()
gui.Parent=P:WaitForChild("PlayerGui")
local W=gui.Windows
-- Only clone the kit once. Interface draws the live wallet and shortcut tiles.
for _,o in ipairs({gui.LeftMenu,gui.RightOffers,gui.SettingsButton,gui.CashCounter}) do o:Destroy() end
local pages={Shop=gui.ShopMenu.Frame,Settings=gui.Settings.Frame,Daily=W.DailyWindow,Time=W.TimeWindow,
    Codes=W.CodesWindow,Wheel=W.WheelWindow,Rewards=W.RewardsWindow}
local entry,open,close,d
local size=Vector2.new(900,640)
local selection,shines,rings={},{},{}
local free,fGold,fRed=C("ABFF62"),C("FFDA53"),C("FF676C")
-- Use the shared compact HUD notification above every menu.
gui.Toast:Destroy()
local notify
local clock,spinning,lastUI=0,0,-1
local module={}
local function tw(obj,secs,props,bounce)
    if d and d.reduced then
        for k,v in pairs(props) do obj[k]=v end
    else
        TS:Create(obj,TweenInfo.new(secs,bounce and Enum.EasingStyle.Back or Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props):Play()
    end
end
local function link(view,obj,fn)
    obj.Selectable=true
    obj.Activated:Connect(fn)
    if view then
        selection[view]=selection[view] or {}
        table.insert(selection[view],obj)
    end
    return obj
end
local function bind(view,root,fn)
    local b=root:FindFirstChild("HitTarget") or root
    Skin.feedback(root,b)
    return link(view,b,fn)
end
local function go(name) return function() open(name) end end
local function menuButton(parent,template,text,pos,dim,view,fn)
    local b=S.FlightButtons[template]:Clone()
    b.TextLabel.Text=text b.Name=template.."Action"
    b.Size=dim b.Position=pos b.AnchorPoint=V(.5,.5) b.ZIndex=9 b.Visible=true
    b.Parent=parent
    bind(view,b,fn)
    return b
end
local function countdown(n)
    n=math.max(0,math.ceil(n))
    return string.format("%02d:%02d",math.floor(n/60),n%60)
end
-- Price and ownership come from Roblox. Studio previews use temporary profiles.
local market=game:GetService("MarketplaceService")
local studio=game:GetService("RunService"):IsStudio()
local offers={}
local displays={}
local function packDetail(def)
    local pets,gems={},def.grant.gems
    for _,pet in ipairs(def.pets) do
        local egg=R.Eggs[pet]
        if d.pets[pet]>=R.PetMax then gems=gems+egg[3]
        else table.insert(pets,egg[1]) end
    end
    local names=#pets>0 and table.concat(pets," + ").."   •   +1 Lv" or "Both pets maxed"
    return names.."\n+"..gems.." gems"..(#pets<2 and " incl. swap" or "")
end
local function updateOffer(i)
    local r=offers[i]
    if not r or not d then return end
    local def=R.offers[i]
    local owns=def.owned and d[def.owned]
    local state
    if (def.grant and def.grant.eggs or def.owned=="triple") and not d.paidRandom then
        state=d.policyReady and "Unavailable" or "Checking..."
    elseif owns then state="Owned"
    elseif R.offerId(i)==0 then
        state=studio and (def.preview.." Robux  •  "..(d.owner and "Test" or "Preview")) or "Coming soon"
    elseif r.loading then state="Checking price..."
    elseif r.offSale then state="Off sale"
    elseif not r.price then state="Retry price"
    elseif def.owned and not d[def.owned.."Checked"] then state="Check ownership"
    else state="Buy  •  "..r.price.." Robux" end
    r.button.Label.Text=state
    if def.owned then Skin.afford(r.card,r.card.Icon,nil,owns==true) end
    if r.owned~=owns then Skin.color(r.button,owns and "stone" or "lime") r.owned=owns end
    if def.pets then r.card.Desc.Text=packDetail(def) end
end
local function prices(i)
    local r=offers[i]
    local id=R.offerId(i)
    if id==0 or r.loading then updateOffer(i) return end
    local infoType=R.offers[i].owned and Enum.InfoType.GamePass or Enum.InfoType.Product
    r.loading=true
    updateOffer(i)
    task.spawn(function()
        local ok,info=pcall(function() return market:GetProductInfoAsync(id,infoType) end)
        r.loading=false r.offSale=false r.price=nil
        if ok and type(info)=="table" then
            r.offSale=info.IsForSale~=true
            if not r.offSale and type(info.PriceInRobux)=="number" and info.PriceInRobux>0 then
                r.price=info.PriceInRobux
                r.at=clock
            end
        end
        updateOffer(i)
    end)
end
local lastPrompt=-100
local function buy(i)
    if not d or entry~="Shop" or clock-lastPrompt<.6 then return end
    local id=R.offerId(i)
    local def=R.offers[i]
    local r=offers[i]
    if (def.grant and def.grant.eggs or def.owned=="triple") and not d.paidRandom then
        Skin.shake(r.card)
        notify("Wild Eggs are free in Obby and Heist.",fGold) return
    end
    if def.owned and d[def.owned] then notify("You already have "..def.title,free) return end
    if id<=0 then
        if studio and d.owner then
            lastPrompt=clock
            E:FireServer("preview",i)
        else Skin.shake(r.card) notify("This offer is not on sale.",fGold,3.5) end
        return
    end
    if r.loading then return end
    if r.offSale or not r.price or clock-r.at>120 then
        prices(i)
        notify("Refreshing price. Check it before buying.",fGold)
        return
    end
    if def.owned and not d[def.owned.."Checked"] then E:FireServer("verify") return end
    lastPrompt=clock
    local ok=pcall(function()
        if def.owned then market:PromptGamePassPurchase(P,id)
        else market:PromptProductPurchase(P,id) end
    end)
    if not ok then notify("Checkout unavailable. Try again later.",fRed) end
end
local function bottle(color)
    local model=Instance.new("Model")
    local function piece(name,shape,x,y,z,w,h,depth,tint,angle)
        local p=Instance.new("Part")
        p.Name=name p.Shape=shape p.Anchored=true p.Color=C(tint)
        p.Size=Vector3.new(w,h,depth) p.Material=Enum.Material.SmoothPlastic
        p.CFrame=CFrame.new(x,y,z)*CFrame.Angles(0,0,angle or 0) p.Parent=model
        return p
    end
    local ball,cylinder=Enum.PartType.Ball,Enum.PartType.Cylinder
    piece("Elixir",ball,0,-.24,0,2.45,2.45,2.45,color)
    piece("Glass",ball,0,-.20,0,2.62,2.62,2.62,"F4FDFF").Transparency=.74
    piece("Neck",cylinder,0,1.01,0,.79,1.09,1.09,"CEF5FF",math.pi/2)
    piece("Seal",cylinder,0,1.35,0,.3,1.44,1.44,"FFB52A",math.pi/2)
    piece("Cork",cylinder,0,1.68,0,.4,.86,.86,"AC5728",math.pi/2)
    piece("Star",Enum.PartType.Block,0,-.15,1.21,.72,.72,.12,"FFEF8A",math.pi/4)
    piece("Glint",ball,-.61,.37,.87,.34,.34,.34,"FFFFFF")
    model.WorldPivot=CFrame.new()
    return model
end
local function displayCard(card,def)
    local palettes={mint={"33DAB9","157595"},violet={"AB64FF","4838B9"},pink={"FF74C3","AD2279"},amber={"FFBB32","DB5426"}}
    local palette=palettes[def.theme]
    card.UIGradient.Color=ColorSequence.new(C(palette[1]),C(palette[2]))
    card.UIGradient.Rotation=62
    card.Icon.Visible=false
    card.Title.Position=U(.695,0,.05,0) card.Title.Size=U(.57,0,.19,0)
    card.Desc.Position=U(.98,0,.46,0) card.Desc.Size=U(.57,0,.35,0)
    card.Desc.TextWrapped=true
    card.Desc.Text=def.desc.."\n15 min on islands"
    local view=Skin.new(card,"ViewportFrame",{Name="Showcase",Position=U(.01,0,.005,0),Size=U(.41,0,.69,0),
        BackgroundTransparency=1,Ambient=C("ECE4FF"),LightColor=C("FFF9D9"),LightDirection=Vector3.new(-.6,-.7,-1),ZIndex=3})
    local camera=Skin.new(view,"Camera",{FieldOfView=36})
    camera.CFrame=CFrame.new(0,.18,def.pets and 7.8 or 6.5)
    view.CurrentCamera=camera
    for j=1,def.pets and 2 or 1 do
        local model=def.pets and Skin.companion(def.pets[j],1) or bottle(def.theme=="pink" and "FB368E" or "FF901F")
        local base
        if def.pets then
            model:ScaleTo(.86)
            base=CFrame.new(j==1 and -1.22 or 1.22,j==1 and -.25 or .07,j==1 and 0 or -.36)*CFrame.Angles(0,j==1 and .31 or -.31,0)
        else base=CFrame.Angles(0,0,.24) end
        model:PivotTo(base) model.Parent=view
        table.insert(displays,{model=model,base=base,card=card})
    end
end
local function measure(name)
    local win=pages[name]
    return math.min(1.24,(size.X-24)/win.Size.X.Offset,(size.Y-24)/win.Size.Y.Offset)
end
local function amountLabel(n)
    return tostring(n):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
end
local function pile(tier)
    local model=Instance.new("Model")
    local function disk(x,y,z,diameter,h,hex)
        local p=Instance.new("Part")
        p.Shape=Enum.PartType.Cylinder p.Size=Vector3.new(h,diameter,diameter)
        p.Anchored=true p.Color=C(hex) p.Material=Enum.Material.SmoothPlastic
        p.CFrame=CFrame.new(x,y,z)*CFrame.Angles(0,0,math.pi/2) p.Parent=model
    end
    -- A hinged treasure chest with a rising hoard, graded from pine to royal purple.
    local wood=({"B66D37","D66527","C5473B","139895","415AE0","842ABA"})[tier]
    local function slat(x,y,z,w,h,depth,color,angle)
        local p=Instance.new("Part")
        p.Anchored=true p.Color=C(color) p.Size=Vector3.new(w,h,depth)
        p.CFrame=CFrame.new(x,y,z)*CFrame.Angles(angle or 0,0,0)
        p.Parent=model
    end
    slat(0,-.84,0,4.8,1.45,3.5,wood)
    slat(0,.42,-1.98,4.76,1.54,.37,wood,-.48)
    for _,s in ipairs({-1,1}) do
        slat(0,-.87+s*.68,0,4.92,.18,3.61,"FFBF3C")
        slat(s*1.85,-.82,0,.24,1.5,3.6,"FFDD57")
        slat(s*1.85,.42,-1.98,.26,1.65,.45,"FFDD57",-.48)
    end
    slat(0,1.1,-2.34,4.96,.18,.44,"FFCC54",-.48)
    slat(0,-.61,1.92,.83,.78,.2,"FFBE31")
    slat(0,-.6,2.04,.23,.41,.1,"452947")
    local heights=({{2},{3,2},{4,2,1},{5,3,2},{6,4,3,2},{7,5,4,3,2}})[tier]
    local slots={{0,-.65},{-1.18,.3},{1.17,.32},{-.34,1.27},{.95,1.5}}
    for i,count in ipairs(heights) do
        local x,z=table.unpack(slots[i])
        for j=1,count do
            local y=(j-1)*.28-.04
            disk(x,y,z,1.54,.28,"F78A11")
            disk(x,y+.095,z,1.58,.12,"FFDD40")
            if j==count then disk(x,y+.168,z,1.15,.04,"FFB00F") end
        end
    end
    model.WorldPivot=CFrame.new()
    return model
end
local function bundleArt(card,def,tier)
    local eggs=def.grant.eggs
    local colors={{"3BDEEE","2164BF"},{"38F5C2","16838D"},{"95A1FF","5740CF"},{"FB8DF2","B324A4"},{"FF9978","C3345F"},{"FFD66C","E96513"}}
    local palette=colors[tier]
    card.UIGradient.Color=ColorSequence.new(C(palette[1]),C(palette[2]))
    card.UIGradient.Rotation=60
    card.Icon.Visible=false
    card.Title.Size=U(.96,0,.16,0) card.Title.Position=U(.5,0,.035,0)
    card.Title.Text=eggs and def.title or (amountLabel(def.grant.coins).." coins")
    card.Desc.Visible=false
    card.GlowClip.Glow.Position=U(.5,0,.45,0)
    local view=Skin.new(card,"ViewportFrame",{Name="Showcase",Position=U(.05,0,.19,0),Size=U(.9,0,.5,0),
        BackgroundTransparency=1,Ambient=C("DFD9F2"),LightColor=C("FFE8CD"),LightDirection=Vector3.new(-.5,-.85,-.62),ZIndex=3})
    local camera=Skin.new(view,"Camera",{FieldOfView=36})
    camera.CFrame=CFrame.new(0,0,eggs and 8.2 or 9.4)
    view.CurrentCamera=camera
    local function add(model,base)
        model:PivotTo(base) model.Parent=view
        table.insert(displays,{model=model,base=base,card=card})
    end
    if eggs then
        -- Smaller packs show every egg. Larger packs build up a second row behind the front five.
        local count=({1,3,5,6,8,9})[tier]
        for j=1,count do
            local back=j>5
            local x=back and j-6-(count-6)*.5 or math.floor(j/2)*(j%2==0 and -1 or 1)
            local egg=S.Art["Egg"..((tier+j-2)%6+1)]:Clone()
            egg:ScaleTo(back and .65 or (tier>3 and .79 or 1)-.10*math.abs(x))
            local y=back and 1.06 or (tier>3 and -.48 or 0)-.08*math.abs(x)
            add(egg,CFrame.new(x*1.64,y,back and -2 or -.6*math.abs(x))*CFrame.Angles(0,.24,x*-.23))
        end
    else
        add(pile(tier),CFrame.new(0,-.10,0)*CFrame.Angles(.28,-.38,0))
    end
    for j=1,3 do
        local x=j==1 and .13 or j==2 and .82 or .89
        local y=j==1 and .36 or j==2 and .3 or .54
        local star=Skin.new(card,"Frame",{Name="Glint",Position=U(x,0,y,0),Size=U(0,7,0,7),
            Rotation=45,BorderSizePixel=0,BackgroundColor3=C("FFFBC0"),ZIndex=4})
        Skin.new(star,"Frame",{Size=U(0,3,0,15),Position=U(.5,0,.5,0),AnchorPoint=V(.5,.5),Rotation=45,
            BackgroundColor3=C("FFFFFF"),BorderSizePixel=0,ZIndex=4})
    end
end
-- Fixed navigation stays visible while the offer area scrolls on short screens.
local sections={
    {"Eggs","Egg","PRISM EGGS","Random pet + form per egg","violet",R.eggOffers},
    {"Coins","Coin","COINS","Coins reset on rebirth.","amber",R.coinOffers},
    {"Packs","Pets","PET DUOS","Guaranteed pairs. Maxed pets convert to gems.","pink",{9,10}},
    {"Potions","Potion","POTIONS","Time stacks. Paused in Skyport, trials and offline.","mint",{11,12}},
    {"Passes","Crown","GAME PASSES","Obby perks • Instant training access","blue",R.passOffers},
    {"Free","Rewards","FREE REWARDS","Collect your rewards as you play.","rose",{}},
    {"Tips","gift","SUPPORT","Optional tips • No gameplay perks","pink",R.tipOffers},
    {"Styles","Trails","PET STYLES","New color every day • Keep it through rebirth","mint",{}},
}
local shelves,tabs={},{}
local active=1
local styles={}
local function paintShop()
    if not d then return end
    local chosen=R.coatToday(d.utc)
    for i,r in ipairs(styles) do
        local pos=(i-chosen)%#R.coats
        local today=pos==0
        local unlocked=R.hasCoat(d,i)
        local ok=unlocked or today and d.coins>=R.coatPrice
        local tile=r.card
        tile.Position=today and U(0,9,0,7) or U(0,9+(pos-1)*212,0,244)
        tile.Size=U(0,today and 840 or 204,0,222)
        tile.Title.Size=U(0,today and 490 or 200,0,today and 50 or 34)
        tile.Title.Position=U(0,today and 300 or 2,0,today and 38 or 2)
        tile.Preview.Size=U(0,today and 290 or 180,0,today and 224 or 140)
        tile.Preview.Position=U(0,today and 20 or 12,0,today and -3 or 26)
        tile.Feature.Visible=today tile.Sub.Visible=today
        tile.Buy.Position=U(0,today and 545 or 102,0,today and 162 or 187)
        tile.Buy.Size=U(0,today and 290 or 184,0,today and 59 or 52)
        tile.Buy.Label.Text=d.coat==i and "Remove" or unlocked and "Equip" or today and R.coatPrice.." coins"
            or pos==1 and "Tomorrow" or "In "..pos.." days"
        Skin.color(tile.Buy,unlocked and "blue" or today and "lime" or "stone")
        Skin.afford(tile,tile.Preview,tile.Buy.Label,ok)
        local pet=math.max(1,d.pet)
        if r.pet~=pet then
            if r.model then r.model:Destroy() end
            r.pet=pet
            r.model=Skin.companion(pet,1,i)
            r.model.Parent=tile.Preview
            r.model:PivotTo(CFrame.new())
        end
    end
end
local function choose(num)
    active=num
    local win=pages.Shop
    local sf=win.ScrollingFrame
    for i,def in ipairs(sections) do
        shelves[i].Visible=num==i
        Skin.color(tabs[i],i==num and def[5] or "stone")
        tabs[i].Position=U(0,i==num and 121 or 112,0,tabs[i].Position.Y.Offset)
    end
    local def=sections[num]
    if num==7 and d then def[4]="Optional tips • Your support  "..amountLabel(d.tips).." Robux" end
    if num==8 then paintShop() end
    win.Section.Text=def[3] win.Note.Text=def[4]
    win.Odds.Visible=num==1
    win.Note.Size=U(0,num==1 and 306 or 526,0,54)
    win.Odds.Label.Text="View odds"
    if sf:FindFirstChild("OddsTable") then sf.OddsTable:Destroy() end
    sf.CanvasPosition=Vector2.zero sf.CanvasSize=U(0,0,0,shelves[num].Size.Y.Offset)
    local shelf=shelves[num]
    shelf.Position=U(0,0,0,Skin.reduced and 0 or 15)
    tw(shelf,.22,{Position=U(0,0,0,0)})
    local list=selection.Shop
    table.clear(list)
    for _,b in ipairs(tabs) do table.insert(list,b.HitTarget) end
    for _,b in ipairs(shelf:GetChildren()) do
        local btn=b:FindFirstChild("Buy") or b
        if btn:FindFirstChild("HitTarget") then table.insert(list,btn.HitTarget) end
    end
    if num==1 then table.insert(list,win.Odds.HitTarget) end
    table.insert(list,win.Close.HitTarget)
    for i,b in ipairs(list) do
        b.NextSelectionDown=list[i%#list+1] b.NextSelectionUp=list[(i-2)%#list+1]
        b.NextSelectionLeft=b.NextSelectionUp b.NextSelectionRight=b.NextSelectionDown
    end
end
local function shopSize()
    local win=pages.Shop
    local short=size.Y<490 and size.X>size.Y
    local height=short and 452 or 644
    win.Size=U(0,1150,0,height)
    win.Panel.Size=U(0,904,0,height-36)
    win.ScrollingFrame.Size=U(0,875,0,height-161)
    local step=(height-96)/#sections
    for i,b in ipairs(tabs) do
        b.Size=U(0,210,0,step-10)
        b.Position=U(0,i==active and 121 or 112,0,86+step*(i-.5))
        local sz=math.min(59,step-18)
        b.Icon.Size=U(0,sz,0,sz) b.Icon.Position=U(0,10+sz/2,.5,-2)
        b.Label.Position=U(0,sz+16,0,1) b.Label.Size=U(1,-sz-24,1,-8)
    end
end
local function registerOffers()
    pages.Shop:Destroy()
    local w=Skin.group(gui.ShopMenu,"Frame",0,0,1150,644,5)
    w.AnchorPoint=V(.5,.5) w.Position=U(.5,0,.5,0) w.Visible=false
    Skin.new(w,"UIScale",{Name="PopScale"})
    pages.Shop=w selection.Shop={}
    local white=C("FFFFFF")
    local mid=Enum.TextXAlignment.Center
    local panel=Skin.surface(w,"Panel",241,29,904,608,"402471","1D143C","FEC64D",24)
    panel.Active=true
    local header=Skin.surface(w,"Header",12,4,340,70,"FFE986","F59E22","51284E",19,5)
    Skin.icon(header,"Shop",9,-4,78).Rotation=-8
    Skin.write(header,"Title",90,1,230,65,"SKY SHOP",42,white,mid)
    for i=0,12 do
        local shade=i%2==0
        Skin.surface(w,"Canopy",354+i*25,12,25,42,shade and "FFF6E4" or "FF7D92",shade and "FFD797" or "C93261",nil,9,4)
    end
    for i,key in ipairs({"Egg","Coin"}) do
        local pill=Skin.surface(w,key,695+(i-1)*174,5,161,56,"58408B","332555","CEB3FF",16,5)
        Skin.icon(pill,key,7,4,46)
        Skin.write(pill,"Count",53,2,100,51,"",24,white,mid)
    end
    local x=Skin.action(w,"Close","X",1067,0,73,72,"rose",close)
    x.ZIndex=12
    Skin.write(w,"Section",274,80,309,50,"",32,C("FFDC75"))
    Skin.write(w,"Note",581,78,526,54,"",18,C("E3D9FF"),Enum.TextXAlignment.Right)
    local sf=Skin.new(w,"ScrollingFrame",{Name="ScrollingFrame",Position=U(0,257,0,139),Size=U(0,875,0,483),
        BackgroundTransparency=1,BorderSizePixel=0,ScrollBarImageColor3=C("CEAAFF"),ScrollBarThickness=6,
        ScrollingDirection=Enum.ScrollingDirection.Y,CanvasSize=U(0,0,0,476),ZIndex=4})
    Skin.action(w,"Odds","View odds",913,81,191,47,"blue",function()
        if active~=1 then return end
        if sf:FindFirstChild("OddsTable") then choose(1) return end
        shelves[1].Visible=false
        w.Odds.Label.Text="Egg packs"
        sf.CanvasPosition=Vector2.zero
        Skin.odds(sf,846,450).Position=U(0,8,0,5)
    end)
    for n,section in ipairs(sections) do
        tabs[n]=Skin.tile(w,section[2],string.upper(section[1]),6,86+(n-1)*90,210,78,"stone",function() choose(n) end,true)
        tabs[n].Name=section[1].."Tab" tabs[n].Label:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize=25
        local shelf=Skin.group(sf,section[1],0,0,860,n==5 and math.ceil(#R.passOffers/3)*235+6 or 476,3)
        shelves[n]=shelf
        for j,i in ipairs(section[6]) do
            local def=R.offers[i]
            local wide=n==3 or n==4
            local width=wide and 840 or 270
            local x0=wide and 11 or 10+(j-1)%3*286
            local y0=7+math.floor((j-1)/(wide and 1 or 3))*235
            local card=Skin.surface(shelf,def.key,x0,y0,width,218,"4D2D84","33174D","D68AFF",19)
            local border=card:FindFirstChildOfClass("UIStroke")
            local glow=Skin.group(card,"GlowClip",0,0,width,218,2)
            glow.ClipsDescendants=true
            local rays=Skin.new(glow,"ImageLabel",{Name="Glow",Image="rbxassetid://131090264316783",ImageTransparency=.68,
                Size=U(0,335,0,335),Position=U(.5,0,.44,0),AnchorPoint=V(.5,.5),BackgroundTransparency=1})
            local pic=Skin.icon(card,def.icon or "Egg",93,42,84)
            local title=Skin.write(card,"Title",0,4,width-10,40,string.upper(def.title),26,white,mid)
            title.AnchorPoint=V(.5,0) title.Position=U(.5,0,0,5)
            local desc=Skin.write(card,"Desc",0,0,252,37,def.desc or "",18,white,mid)
            desc.AnchorPoint=V(1,.5) desc.Position=U(1,-9,0,135)
            if n<=2 then
                bundleArt(card,def,j)
                card.Title.Text=string.upper(card.Title.Text)
                local top=n==1 and ({"3674BC","278CA0","6852BD","AB4EA1","B64D74","BC791F"})[j] or "94601E"
                local base=n==1 and "302052" or "432717"
                card.UIGradient.Color=ColorSequence.new(C(top),C(base))
                border.Color=n==1 and (C(({"67EFFF","70FFD2","B9A1FF","FFA8FF","FF9687","FFDA6B"})[j])) or C("FFCC50")
            elseif wide then
                displayCard(card,def)
                rays.Position=U(.16,0,.5,0)
                card.Showcase.Size=U(.31,0,.94,0) card.Showcase.Position=U(0,0,.03,0)
                title.Position=U(.49,0,.19,0) title.Size=U(.40,0,.2,0)
                desc.Position=U(.69,0,.60,0) desc.Size=U(.40,0,.33,0)
                local hues={{"166E82","162F58","64F9DF"},{"7443AA","321C67","DDB1FF"},{"9C3C86","411A58","FF8ED6"},{"A8661D","4B293F","FFCA42"}}
                local hue=hues[i-8]
                card.UIGradient.Color=ColorSequence.new(C(hue[1]),C(hue[2])) border.Color=C(hue[3])
            else
                pic.Size=U(0,73,0,73) pic.Position=U(.5,0,0,79)
                border.Color=C("A79CFF")
                card.UIGradient.Color=ColorSequence.new(C("5141A0"),C("252053"))
            end
            local buyButton=Skin.action(card,"Buy","",wide and 613 or 14,wide and 80 or 154,wide and 208 or 242,55,"lime",function() buy(i) end)
            buyButton.ZIndex=9
            buyButton.Label:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize=23
            offers[i]={card=card,button=buyButton}
        end
    end
    for j,def in ipairs({{"Wheel","FREE SPIN","violet"},{"Daily","DAILY GIFT","rose"},{"Time","PLAYTIME","blue"},
        {"Rewards","BANK BONUS","lime"},{"Codes","CODES","amber"},{"Trails","TRAILS","aqua"}}) do
        Skin.tile(shelves[6],def[1],def[2],12+(j-1)%3*284,9+math.floor((j-1)/3)*225,264,207,def[3],go(def[1]))
    end
    for i,info in ipairs(R.coats) do
        local card=Skin.surface(shelves[8],"Coat"..i,0,0,204,222,info[3],"1C153D",info[2],20)
        local v=Skin.new(card,"ViewportFrame",{Name="Preview",BackgroundTransparency=1,Ambient=C("D1C7FF"),LightColor=white,ZIndex=3})
        v.CurrentCamera=Skin.new(v,"Camera",{FieldOfView=40,CFrame=CFrame.new(0,.42,7.7)})
        Skin.write(card,"Title",0,0,200,36,string.upper(info[1]),29,white,mid)
        Skin.write(card,"Feature",300,11,490,31,"TODAY'S STYLE",21,C(info[2]),mid)
        Skin.write(card,"Sub",300,86,490,33,"All companions   •   Cosmetic only",18,white,mid)
        Skin.action(card,"Buy","",0,0,184,52,"lime",function()
            if not R.hasCoat(d,i) and (R.coatToday(d.utc)~=i or d.coins<R.coatPrice) then
                Skin.shake(card)
                notify(R.coatToday(d.utc)~=i and "Styles rotate daily at midnight UTC" or "Sell nectar or win an island game for coins",fGold,2)
                return
            end
            E:FireServer("coat",i)
        end)
        styles[i]={card=card}
    end
    shopSize() choose(1)
end
local function showOffers()
    choose(3)
    for i,r in ipairs(offers) do
        if not r.price or clock-r.at>100 then prices(i) else updateOffer(i) end
    end
end
function module.section(i) if entry=="Shop" and sections[i] then choose(i) end end
function module.toPasses()
    if entry=="Shop" then choose(5) end
end
local function wheelCaptions()
    if not d then return end
    local win=pages.Wheel
    for i,prize in ipairs(R.wheel) do
        local spot=win.Spinner["Segment"..i]
        if spinning==0 then
            spot.Label.Text=i==8 and d.prism and "30 coins" or prize[2]
            Skin.picture(spot.Icon,i==8 and d.prism and "Coin" or prize[1])
        end
    end
end


local function updateTimers()
    for i=1,#R.offers do updateOffer(i) end
    if not d then return end
    local delta=math.max(0,math.floor(workspace:GetServerTimeNow()-d.snapshot))
    local nextSpin=countdown(R.spinDelay-d.spinClock-delta)
    local available=d.spins>0
    local spinText=available and ("SPIN  ×"..d.spins) or "WAIT"
    W.WheelWindow.Timer.Text="FREE SPIN IN  "..nextSpin
    W.WheelWindow.SpinButton.Label.Text=spinning>0 and "SPINNING" or spinText
    if active==7 then pages.Shop.Note.Text="Optional tips • Your support  "..amountLabel(d.tips).." Robux" end
    if active==8 and entry=="Shop" then paintShop() end
    pages.Shop.Coin.Count.Text=amountLabel(d.coins)
    pages.Shop.Egg.Count.Text=amountLabel(d.eggs)
    local today=(d.utc+3)%7+1
    for i=1,7 do
        local s=W.TimeWindow.Body["Slot"..i].StatusButton.Label
        local claimed=R.hasTime(d,i)
        local leftSec=R.timeGoals[i]-d.seconds-delta
        s.Text=claimed and "CLAIMED" or leftSec<=0 and "CLAIM" or countdown(leftSec)
        s.TextColor3=claimed and C("CCDCFC") or leftSec<=0 and free or C("FFFFFF")
        local daily=W.DailyWindow.Body["Slot"..i]
        daily.Title.Text=({"Mon","Tue","Wed","Thu","Fri","Sat","Sun"})[i]
        local used=math.floor(d.dailyMask/2^(i-1))%2==1
        daily.StatusButton.Label.Text=used and "CLAIMED" or i==today and "CLAIM" or i<today and "PASSED" or "UPCOMING"
        daily.StatusButton.Label.TextColor3=(not used and i==today) and free or C("FFFFFF")
    end
    local rewards=W.RewardsWindow.Body
    rewards.Message.Text="Bank 20 sparks today   •   "..math.min(20,d.todayBank).." / 20"
    rewards.JoinGroupButton.Label.Text=d.bonusDay==d.utc and "CLAIMED" or d.todayBank>=20 and "CLAIM" or "COLLECT"
    local controls=pages.Settings.ScrollingFrame
    controls.Options.SettingsAction.TextLabel.Text=d.simple and "Show all buttons" or "Fewer buttons"
    controls.More.CreditsAction.TextLabel.Text=d.noTags and "Show tags" or "Hide tags"
    for _,pair in ipairs({{controls.HideOtherPets,d.reduced},{controls.EventMusic,not d.hideGuide},{controls.HideSelfPets,not d.hidePets}}) do
        local btn=pair[1].ControlBar.Btn
        if pair[1].Description.Text~=(pair[2] and "ON" or "OFF") or btn:GetAttribute("Ready")~=true then
            pair[1].Description.Text=pair[2] and "ON" or "OFF"
            tw(btn,.17,{Position=U(pair[2] and .52 or .04,0,.11,0),BackgroundColor3=pair[2] and free or fRed})
            btn:SetAttribute("Ready",true)
        end
    end
end
function module.resize(s)
    size=s
    if pages.Shop:FindFirstChild("Panel") then shopSize() end
    if entry then pages[entry].PopScale.Scale=measure(entry) end
end
function module.show(name)
    entry=pages[name] and name or nil
    for k,root in pairs(pages) do root.Visible=(k==entry) end
    W.Visible=entry~=nil
    gui.Settings.Visible=entry=="Settings" gui.ShopMenu.Visible=entry=="Shop"
    gui.DisplayOrder=entry and 7 or 4
    gui.Enabled=entry~=nil
    if entry then
        local root=pages[entry]
        if entry=="Shop" then showOffers() end
        if entry=="Wheel" then wheelCaptions() end
        local f=measure(entry)
        root.PopScale.Scale=f*.83 tw(root.PopScale,.29,{Scale=f},true)
        updateTimers()
        return selection[entry]
    end
end
function module.init(openPage,closePage,tip)
    open,close,notify=openPage,closePage,tip
    local codes=W.CodesWindow.Body
    local box=codes.CodeBoxFrame.CodeBox
    selection.Codes={box}
    local function redeem()
        E:FireServer("code",box.Text)
        box.Text=""
    end
    bind("Codes",codes.RedeemButton,redeem)
    box.FocusLost:Connect(function(enter) if enter then redeem() end end)
    bind("Rewards",W.RewardsWindow.Body.JoinGroupButton,function()
        if d.todayBank<20 then close() else E:FireServer("bonus") end
    end)
    for i=1,7 do
        bind("Daily",W.DailyWindow.Body["Slot"..i].StatusButton,function()
            if (d.utc+3)%7+1==i then E:FireServer("daily")
            else notify("Select today's UTC reward",fGold) end
        end)
        bind("Time",W.TimeWindow.Body["Slot"..i].StatusButton,function() E:FireServer("timer",i) end)
    end
    bind("Wheel",W.WheelWindow.SpinButton,function()
        if spinning<=0 then E:FireServer("spin") end
    end)
    local sf=pages.Settings.ScrollingFrame
    for _,pair in ipairs({{sf.HideOtherPets,"reduced"},{sf.EventMusic,"hideGuide"},{sf.HideSelfPets,"hidePets"}}) do
        local key=pair[2]
        link("Settings",pair[1].ControlBar.Btn,function() E:FireServer(key) end)
    end
    sf.CanvasSize=U(0,0,0,412)
    local options=Instance.new("Frame")
    options.Name="Options" options.BackgroundTransparency=1 options.Parent=sf options.LayoutOrder=11 options.Size=U(1,-15,0,57)
    menuButton(options,"Settings","Fewer buttons",U(.25,0,.5,0),U(.44,0,0,46),"Settings",function() E:FireServer("simple") end)
    menuButton(options,"Play","Tutorial",U(.75,0,.5,0),U(.44,0,0,46),"Settings",function()
        if d.bag>0 or d.trial then notify("Bank first and finish any active trial",fGold) return end
        E:FireServer("lesson","start")
    end)
    local extra=Instance.new("Frame")
    extra.Name="More" extra.BackgroundTransparency=1 extra.Parent=sf extra.LayoutOrder=10 extra.Size=U(1,-15,0,55)
    menuButton(extra,"Settings","Guide",U(.25,0,.5,0),U(.44,0,0,46),"Settings",go("Guide"))
    menuButton(extra,"Credits","Name tags",U(.75,0,.5,0),U(.44,0,0,46),"Settings",function()
        E:FireServer("noTags")
    end)
    registerOffers()
    for _,name in ipairs({"Rewards","Codes","Daily","Time"}) do bind(name,pages[name].Header.CloseButton,close) end
    bind("Wheel",pages.Wheel.CloseButton,close)
    bind("Settings",pages.Settings.Close,close)
    for name,list in pairs(selection) do
        for j,b in ipairs(list) do
            b.NextSelectionDown=list[j%#list+1] b.NextSelectionUp=list[(j-2)%#list+1]
            b.NextSelectionRight=b.NextSelectionDown b.NextSelectionLeft=b.NextSelectionUp
        end
    end
    for _,a in ipairs(gui:GetDescendants()) do
        if a.Name=="InnerStrokeGradient" and a:IsA("UIGradient") then table.insert(rings,a)
        elseif a:IsA("ImageLabel") and (a.Name=="Shine" or a.Name=="Glow") then table.insert(shines,a) end
    end
end
local prize
function module.data(state,kind,msg,n)
    if not d then module.show(nil) end
    d=state
    if kind=="spin" then
        local disc=pages.Wheel.Spinner
        disc.Rotation=disc.Rotation%360
        local angle=-22.5-(n-1)*45-1800
        spinning=clock+(d.reduced and .35 or 4.1)
        prize=msg
        if d.reduced then disc.Rotation=angle else TS:Create(disc,TweenInfo.new(4,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Rotation=angle}):Play() end
    end
    updateTimers()
end
local lastTick=0
function module.step(dt)
    clock=clock+dt
    if not d then return end
    if clock>=spinning and spinning>0 then
        spinning=0 notify(prize,fGold,2.7,"Wheel") updateTimers()
    end
    if not gui.Enabled then return end
    if clock-lastUI>=1 then updateTimers() lastUI=clock end
    if entry=="Wheel" then
        local disc=pages.Wheel.Spinner
        local angle=disc.Rotation
        -- Each prize stays upright as it travels around the hub.
        for j=1,8 do disc["Segment"..j].Rotation=-angle end
        disc.Hub.Star.Rotation=-angle
        pages.Wheel.Odds.Text=d.prism and "8 equal chances  •  Prism duplicates give 30 coins" or "8 equal chances  •  Free spins only"
    end
    if d.reduced or clock-lastTick<.032 then return end
    lastTick=clock
    if entry=="Shop" then
        if active==8 then
            for i,r in ipairs(styles) do
                local sway=math.sin(clock*2+i)
                r.model:PivotTo(CFrame.new(0,.13*sway,0)*CFrame.Angles(0,.27*sway,0))
            end
        end
        local sf=pages.Shop.ScrollingFrame
        for i,display in ipairs(displays) do
            local card=display.card
            local y=card.AbsolutePosition.Y-sf.AbsolutePosition.Y
            if card.Parent.Visible and y<sf.AbsoluteSize.Y and y+card.AbsoluteSize.Y>0 then
                local sway=math.sin(clock*2.1+i)
                display.model:PivotTo(CFrame.new(0,.12*sway,0)*display.base*CFrame.Angles(0,.23*sway,0))
            end
        end
    end
    for j,g in ipairs(rings) do if entry or j<=6 then g.Rotation=clock*74%360 end end
    if entry then for j,g in ipairs(shines) do g.Rotation=(clock*34+j*43)%360 end end
    if entry=="Wheel" then
        local pointer=pages.Wheel.Pointer
        pointer.Rotation=spinning>0 and math.sin(clock*34)*math.min(13,(spinning-clock)*7) or 0
    end
end
return module
