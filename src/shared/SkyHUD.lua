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
local left,right,settings,cash=gui.LeftMenu,gui.RightOffers,gui.SettingsButton,gui.CashCounter
local pages={Shop=gui.ShopMenu.Frame,Settings=gui.Settings.Frame,Daily=W.DailyWindow,Time=W.TimeWindow,
    Codes=W.CodesWindow,Wheel=W.WheelWindow,Rewards=W.RewardsWindow}
local entry,focused,open,close,d,compact
local size=Vector2.new(900,640)
local selection,shines,rings={},{},{}
local free,fGold,fRed=C("ABFF62"),C("FFDA53"),C("FF676C")
local toast=gui.Toast
local gemIcon=Skin.icon(cash,"Gem",130,6,44)
local gemText=Skin.write(cash,"GemCount",175,3,86,46,"0",24,C("FF8FE6"))
local coinAmount=cash.Amount
coinAmount.Position=U(0,58,.5,0) coinAmount.AnchorPoint=V(0,.5)
coinAmount.Size=U(0,75,0,42) coinAmount.TextScaled=true
coinAmount.TextXAlignment=Enum.TextXAlignment.Left
local expire,clock,spinning,lastUI=0,0,0,-1
local amount,target,oldCoins,flyUntil=0,0,nil,0
local module={}
local function tw(obj,secs,props,bounce)
    if d and d.reduced then
        for k,v in pairs(props) do obj[k]=v end
    else
        TS:Create(obj,TweenInfo.new(secs,bounce and Enum.EasingStyle.Back or Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props):Play()
    end
end
local function scale(o)
    return o:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",o)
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
local function feedback(obj,button,offer)
    Skin.feedback(obj,button)
end
local function bind(view,root,fn,offer)
    local b=root:FindFirstChild("HitTarget") or root
    feedback(root,b,offer)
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
local function textMoney(n)
    if n>=1e9 then return string.format("%.2fB",n/1e9) end
    if n>=1e6 then return string.format("%.2fM",n/1e6) end
    return tostring(math.floor(n+.5))
end
local function bump(o)
    local a=scale(o)
    a.Scale=d.reduced and 1 or .79 tw(a,.25,{Scale=1},true)
end
local function countdown(n)
    n=math.max(0,math.ceil(n))
    return string.format("%02d:%02d",math.floor(n/60),n%60)
end
-- All four visible cards come from the embedded Shop template. Only Roblox confirms checkout.
local market=game:GetService("MarketplaceService")
local studio=game:GetService("RunService"):IsStudio()
local offers={}
local function updateOffer(i)
    local r=offers[i]
    if not r or not d then return end
    local def=R.offers[i]
    local owns=def.owned and d[def.owned]
    local state
    if owns then state="Owned"
    elseif R.offerId(i)==0 then state=studio and "Buy with Robux" or "Coming soon"
    elseif r.loading then state="Checking price..."
    elseif r.offSale then state="Off sale"
    elseif not r.price then state="Retry price"
    elseif def.owned and not d[def.owned.."Checked"] then state="Check ownership"
    else state="Buy  •  "..r.price.." Robux" end
    r.card.Btns.Buy.Price.Text=state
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
    if id<=0 then
        module.notice(studio and ("Preview only  •  Set Rules."..def.key) or "This offer is not on sale.",fGold,3.5)
        return
    end
    if def.owned and d[def.owned] then module.notice("You already have "..def.title,free) return end
    if r.loading then return end
    if r.offSale or not r.price or clock-r.at>120 then
        prices(i)
        module.notice("Refreshing price. Check it before buying.",fGold)
        return
    end
    if def.owned and not d[def.owned.."Checked"] then E:FireServer("verify") return end
    lastPrompt=clock
    local ok=pcall(function()
        if def.owned then market:PromptGamePassPurchase(P,id)
        else market:PromptProductPurchase(P,id) end
    end)
    if not ok then module.notice("Checkout unavailable. Try again later.",fRed) end
end
local function registerOffers(sf)
    local head=pages.Shop.Header
    head.Title.Size=U(0,196,.6,0)
    head.TitleShadow.Size=head.Title.Size
    local function shortcut(id,label,x,y,theme)
        local tile=Skin.action(head,id,label,x,15,153,64,theme,nil)
        tile.ZIndex=16
        local b=Skin.bind(tile,function()
            tw(sf,.2,{CanvasPosition=V(0,y)})
        end)
        selection.Shop=selection.Shop or {}
        table.insert(selection.Shop,b)
    end
    shortcut("PaidTab","Robux",309,0,"violet")
    shortcut("PowerTab","Perks",493,484,"blue")
    shortcut("FreeTab","Free",676,943,"lime")
    if studio and R.offerId(1)==0 and R.offerId(2)==0 then
        sf.GamePasses.SectionTitle.Text="- PASSES  •  PREVIEW -"
    end
    if studio and R.offerId(3)==0 and R.offerId(4)==0 then
        sf.CoinPacks.SectionTitle.Text="- COINS  •  PREVIEW -"
    end
    for index,card in ipairs({sf.GamePasses.Sunwing,sf.GamePasses.CloudBag,sf.CoinPacks.Pocket,sf.CoinPacks.Vault,sf.HatchPasses.Hatch,sf.HatchPasses.AdminPad,sf.TrainingPasses.HackerPad,sf.TrainingPasses.TitanPad}) do
        local i=index
        offers[i]={card=card}
        local button=card.Btns.Buy
        -- Only the green button can prompt a purchase.
        link(nil,card,function()
            module.notice(R.offers[i].desc..(R.offers[i].owned and "  •  Game pass" or "  •  One pack per purchase"),fGold)
        end)
        card.Selectable=false
        bind("Shop",button,function() buy(i) end)
    end
end
local function showOffers()
    local sf=pages.Shop.ScrollingFrame
    sf.CanvasPosition=V(0,0)
    for i,r in ipairs(offers) do
        if not r.price or clock-r.at>100 then prices(i) else updateOffer(i) end
    end
end
function module.toPasses()
    if entry=="Shop" then pages.Shop.ScrollingFrame.CanvasPosition=V(0,484) end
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
    right.SpinsOffer.PriceTag.Price.Text=available and "×"..d.spins or "FREE"
    right.SpinsOffer.Label.Text=available and "Free spin!" or nextSpin
    right.CashOffer.PriceTag.Price.Text="LV "..(d.pack+d.speed)
    gui.ShopMenu.Frame.ScrollingFrame.LimitedEgg.Spacer.Title.Text=nextSpin
    local today=(d.utc+3)%7+1
    local due=false
    for i=1,7 do
        local s=W.TimeWindow.Body["Slot"..i].StatusButton.Label
        local claimed=R.hasTime(d,i)
        local leftSec=R.timeGoals[i]-d.seconds-delta
        s.Text=claimed and "CLAIMED" or leftSec<=0 and "CLAIM" or countdown(leftSec)
        s.TextColor3=claimed and C("CCDCFC") or leftSec<=0 and free or C("FFFFFF")
        if not claimed and leftSec<=0 then due=true end
        local daily=W.DailyWindow.Body["Slot"..i]
        daily.Title.Text=({"Mon","Tue","Wed","Thu","Fri","Sat","Sun"})[i]
        local used=math.floor(d.dailyMask/2^(i-1))%2==1
        daily.StatusButton.Label.Text=used and "CLAIMED" or i==today and "CLAIM" or i<today and "PASSED" or "LOCKED"
        daily.StatusButton.Label.TextColor3=(not used and i==today) and free or C("FFFFFF")
    end
    left.TimeButton.Label.Text=due and "Ready!" or "Time"
    left.DailyButton.Label.Text=d.day<d.utc and "Daily!" or "Daily"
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
local function measure(name)
    local win=pages[name]
    return math.min(1.24,(size.X-24)/win.Size.X.Offset,(size.Y-24)/win.Size.Y.Offset)
end
-- The old side offers duplicated the wheel and gear actions. Keep one tile per action.
local function home()
    local live=d~=nil and not d.lesson and not d.trial and not focused and not compact
    gui.Enabled=live or entry~=nil
    cash.Visible=live left.Visible=live
    settings.Visible=false right.Visible=false
    if not d then return end
    local simple=d.simple
    left.DailyButton.Visible=not simple left.CodesButton.Visible=not simple
    left.LuckyWheelButton.Visible=not simple left.TimeButton.Visible=not simple
    left.Size=U(0,simple and 94 or 204,0,simple and 204 or 375)
    left.RewardsButton.Position=simple and U(0,47,0,157) or U(0,157,0,47)
    left.Position=U(0,14,.5,0)
    local f=math.min(1.18,(size.Y-180)/(simple and 211 or 391),size.X/1180)
    scale(left).Scale=math.max(.52,f)
    scale(cash).Scale=math.min(1.1,math.max(.64,size.X/1350))
end
function module.resize(s,small)
    size=s compact=small
    toast.ToastScale.Scale=math.min(1,(s.X-22)/460,s.Y/500)
    if entry then pages[entry].PopScale.Scale=measure(entry) end
    home()
end
function module.show(name)
    focused=name
    entry=pages[name] and name or nil
    for k,root in pairs(pages) do root.Visible=(k==entry) end
    W.Visible=entry~=nil
    gui.Settings.Visible=entry=="Settings" gui.ShopMenu.Visible=entry=="Shop"
    gui.DisplayOrder=entry and 7 or 4
    toast.Visible=false
    home()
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
function module.notice(text,col,secs)
    if not entry then return false end
    toast.Message.Text=text toast.Message.TextColor3=col or fGold
    toast.Visible=true expire=clock+(secs or 1.6)
    toast.Position=U(.5,0,0,-62)
    tw(toast,.24,{Position=U(.5,0,0,6)},true)
    return true
end
function module.init(openPage,closePage)
    open,close=openPage,closePage
    for _,pair in ipairs({{"ShopButton","Shop"},{"RewardsButton","Rewards"},{"DailyButton","Daily"},{"CodesButton","Codes"},{"LuckyWheelButton","Wheel"},{"TimeButton","Time"}}) do
        local page=pair[2]
        bind(nil,left[pair[1]],function()
            open(page=="Rewards" and d.simple and "Freebies" or page)
        end)
    end
    bind(nil,settings,go("Settings"))
    bind(nil,right.SpinsOffer,go("Wheel"),true)
    bind(nil,right.SecretPackOffer,go("Atlas"),true)
    bind(nil,right.CashOffer,go("Gear"),true)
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
            else module.notice("Select today's UTC reward",fGold) end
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
        if d.bag>0 or d.trial then module.notice("Bank first and finish any active trial",fGold) return end
        E:FireServer("lesson","start")
    end)
    local extra=Instance.new("Frame")
    extra.Name="More" extra.BackgroundTransparency=1 extra.Parent=sf extra.LayoutOrder=10 extra.Size=U(1,-15,0,55)
    menuButton(extra,"Settings","Guide",U(.25,0,.5,0),U(.44,0,0,46),"Settings",go("Guide"))
    menuButton(extra,"Credits","Name tags",U(.75,0,.5,0),U(.44,0,0,46),"Settings",function()
        E:FireServer("noTags")
    end)
    local shop=pages.Shop.ScrollingFrame
    registerOffers(shop)
    local promo=shop.LimitedEgg.Spacer
    menuButton(promo,"Play","Free wheel",U(.39,0,.61,0),U(.35,0,0,62),"Shop",go("Wheel"))
    menuButton(promo,"Credits","My trails",U(.76,0,.61,0),U(.34,0,0,62),"Shop",go("Trails"))
    for _,item in ipairs({shop.Passes.Growth,shop.Passes.Money}) do
        bind("Shop",item.Btns.Buy,go("Gear"))
        link("Shop",item,go("Gear"))
    end
    for _,name in ipairs({"Rewards","Codes","Daily","Time"}) do bind(name,pages[name].Header.CloseButton,close) end
    bind("Wheel",pages.Wheel.CloseButton,close)
    bind("Settings",pages.Settings.Close,close)
    bind("Shop",pages.Shop.Close,close)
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
    local changed=not d or d.lesson~=state.lesson or (not d.trial)~=(not state.trial) or d.simple~=state.simple
    d=state
    gemText.Text=textMoney(d.gems)
    if changed then home() end
    if oldCoins==nil then
        amount=d.coins cash.Amount.Text=textMoney(amount)
        module.show(nil)
    elseif oldCoins~=d.coins then
        local delta=d.coins-oldCoins
        local popup=cash.GainPopup
        popup.Text=(delta>0 and "+" or "−")..textMoney(math.abs(delta))
        popup.TextColor3=delta>0 and free or fRed popup.Visible=true
        popup.TextTransparency=0 flyUntil=clock+1.12
        bump(popup)
    end
    oldCoins=d.coins target=d.coins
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
function module.step(dt,tip)
    clock=clock+dt
    if not d then return end
    if clock>=spinning and spinning>0 then
        spinning=0 tip(prize,fGold,2.7) updateTimers()
    end
    if not gui.Enabled then return end
    if clock>expire then toast.Visible=false end
    if clock>flyUntil then cash.GainPopup.Visible=false end
    if clock-lastUI>=1 then updateTimers() lastUI=clock end
    if clock>=spinning and math.abs(amount-target)>.01 then
        amount=d.reduced and target or amount+(target-amount)*(1-math.exp(-dt*9))
        cash.Amount.Text=textMoney(amount)
    end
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
    for j,g in ipairs(rings) do if entry or j<=6 then g.Rotation=clock*74%360 end end
    if entry then for j,g in ipairs(shines) do g.Rotation=(clock*34+j*43)%360 end end
    if not entry then
        left.LuckyWheelButton.ButtonBackground.BackgroundGradient.Rotation=(clock*26)%360
        if not d.simple then
        left.LuckyWheelButton.Icon.Rotation=clock*19%360
        end
    elseif entry=="Wheel" then
        local pointer=pages.Wheel.Pointer
        pointer.Rotation=spinning>0 and math.sin(clock*34)*math.min(13,(spinning-clock)*7) or 0
    end
end
return module
