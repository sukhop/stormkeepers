-- Stormkeepers | authority for economy, travel, races, saves and world simulation
local Players=game:GetService("Players")
local Storage=game:GetService("ReplicatedStorage")
local Market=game:GetService("MarketplaceService")
local Run=game:GetService("RunService")
local Physics=game:GetService("PhysicsService")
local Analytics=game:GetService("AnalyticsService")
local E=Storage:WaitForChild("Storm")
local R=require(Storage:WaitForChild("Rules"))
local Profiles=require(script.Parent:WaitForChild("Profiles"))
-- Optional owner-supplied Toolbox models. No external insert calls or third-party scripts.
-- Leave ServerStorage/TreeModels empty for the original art direction.
local function useLocalModels()
    local storage=game:GetService("ServerStorage"):FindFirstChild("TreeModels")
    if not storage then return end
    local function visual(template)
        local ok,out=pcall(function()
            local parts=0
            local model=template:Clone()
            model.PrimaryPart=nil
            local all=model:GetDescendants()
            for i=#all,1,-1 do
                local obj=all[i]
                if obj:IsA("BasePart") then
                    parts=parts+1
                    obj.Anchored=true obj.CanCollide=false obj.CanQuery=false obj.CanTouch=false
                elseif not (obj:IsA("Model") or obj:IsA("Folder") or obj:IsA("DataModelMesh")
                    or obj:IsA("Decal") or obj:IsA("SurfaceAppearance") or obj:IsA("Bone")) then
                    obj:Destroy()
                end
            end
            if parts==0 or parts>180 then model:Destroy() return end
            return model
        end)
        if ok then return out end
    end
    for _,world in ipairs(R.names) do
        local folder=storage:FindFirstChild(world)
        local scene=workspace:FindFirstChild(world)
        if folder and scene then
            local options={}
            for _,child in ipairs(folder:GetChildren()) do
                if child:IsA("Model") then
                    local v=visual(child)
                    if v then table.insert(options,v) end
                end
            end
            if #options>0 then
                local garden=scene.Scenery["Wind garden"]
                local index=0
                for _,tree in ipairs(garden:GetChildren()) do
                    if tree:IsA("Model") then
                        index=index+1
                        local ok,reason=pcall(function()
                            local alt=options[(index-1)%#options+1]:Clone()
                            local cf,sz=tree:GetBoundingBox()
                            local _,ext=alt:GetBoundingBox()
                            if ext.Y<.1 then return end
                            local factor=math.min(sz.Y/ext.Y,15/math.max(ext.X,ext.Z))
                            alt:ScaleTo(alt:GetScale()*factor)
                            local target=Vector3.new(cf.Position.X,0,cf.Position.Z)
                            local loc,dim=alt:GetBoundingBox()
                            local pivot=alt:GetPivot()
                            alt:PivotTo(CFrame.new(target)*CFrame.Angles(0,index*2.4,0)*CFrame.new(-loc.Position+Vector3.new(0,dim.Y/2,0))*pivot)
                            alt.Parent=garden
                            tree:Destroy()
                        end)
                        if not ok then warn("Optional tree skipped",reason) end
                    end
                end
                for _,v in ipairs(options) do v:Destroy() end
            end
        end
    end
end
useLocalModels()

local V=Vector3.new
local users,loading={},{}
local charge,ending,closing=0,0,false
local slots={}
for i=1,24 do slots[i]={R.node(i)} end
local function now() return workspace:GetServerTimeNow() end
-- For group-owned games edit this server-only number. Never trust a client rank or name.
local ownerId=script.Parent:WaitForChild("OwnerUserId").Value
local studioHost=nil
local sunrise,fixedHour,gemRush=now(),nil,0
local function isOwner(p)
    if Run:IsStudio() then return p==studioHost end
    if ownerId>0 and p.UserId==ownerId then return true end
    return game.CreatorType==Enum.CreatorType.User and game.CreatorId>0 and p.UserId==game.CreatorId
end
local function log(p,name,value)
    if Run:IsStudio() or not R.Analytics then return end
    task.defer(function() pcall(function() Analytics:LogCustomEvent(p,name,value or 1) end) end)
end
if not Physics:IsCollisionGroupRegistered("Keepers") then Physics:RegisterCollisionGroup("Keepers") end
Physics:CollisionGroupSetCollidable("Keepers","Keepers",false)
local function noPush(obj)
    if obj:IsA("BasePart") then obj.CollisionGroup="Keepers" end
end
local function newDay(d)
    local day=R.today()
    local week=math.floor((day+3)/7)
    if d.playDay~=day then d.playDay=day d.seconds=0 d.todayBank=0 d.timeMask=0 end
    if d.giftWeek~=week then d.dailyMask=0 d.giftWeek=week end
    if d.day==day and math.floor(d.dailyMask/2^((day+3)%7))%2==0 then d.dailyMask=d.dailyMask+2^((day+3)%7) end
    d.utc=day
end
local function send(p,kind,text,n)
    local u=users[p]
    if not u or u.exit or p.Parent~=Players then return end
    local d=u.d
    u.stats.Coins.Value=d.coins
    u.stats.Rebirths.Value=d.r
    newDay(d)
    d.snapshot=now()
    d.sunrise=sunrise d.fixedHour=fixedHour d.rushUntil=gemRush
    d.owner=isOwner(p)
    u.stats.Gems.Value=d.gems
    local list
    if kind=="sync" or kind=="warp" then
        list={}
        local t=now()
        for i,v in pairs(u.cool[d.world]) do if v>t then table.insert(list,{i,v}) end end
    end
    E:FireClient(p,d,charge,ending,kind,text,n,list)
end
local function broadcast(kind,msg)
    for p,u in pairs(users) do
        if kind=="manta" and not u.d.summoned then u.d.summoned=true log(p,"FirstManta") end
        send(p,kind,msg)
    end
end
local function gatePos(world,index,day,t)
    return V(R.gate(world,index,day,t))+V((world-1)*500,0,0)
end
local function rush(d)
    return d.trial and d.world==1 and 6 or 0
end
local function move(p,u,message)
    local c=p.Character
    local root=c and c:FindFirstChild("HumanoidRootPart")
    local d=u.d
    d.bag=0 d.pad=nil d.nextTick=nil
    if d.lesson==2 then d.lesson=1 end
    d.practiceAt=nil
    u.confirm=nil
    local pos=V((d.world-1)*500,4,4)
    if d.port then pos=V(0,4,R.PortZ+21) end
    local dest=pos+V(0,0,-1)
    if d.trial then
        pos=gatePos(d.world,1,d.trial.day,now())+V(0,4,0)
        dest=gatePos(d.world,2,d.trial.day,now())
        dest=V(dest.X,pos.Y,dest.Z)
    end
    if root then
        c:PivotTo(CFrame.lookAt(pos,dest))
        root.AssemblyLinearVelocity=V(0,0,0)
        root.AssemblyAngularVelocity=V(0,0,0)
    end
    u.pos=pos u.last=now() u.budget=9 u.air=0 u.track=nil
    send(p,"warp",message)
end
-- Ownership is checked by Roblox on the server. It is never saved as an entitlement.
local function checkPass(p,u,slot,post)
    local def=R.offers[slot]
    local id=R.offerId(slot)
    if id==0 or not def.owned or u.exit then return end
    local field=def.owned
    u.checks[slot]=(u.checks[slot] or 0)+1
    local ticket=u.checks[slot]
    local ready=field.."Checked"
    for i=1,3 do
        local ok,owned=pcall(function() return Market:UserOwnsGamePassAsync(p.UserId,id) end)
        if users[p]~=u or u.exit or u.checks[slot]~=ticket then return end
        if ok and (owned or not post or i==3) then
            local was=u.d[field]
            u.d[ready]=true
            u.d[field]=owned==true
            if was~=u.d[field] or post or not u.seen[slot] then
                u.seen[slot]=true
                send(p,"ownership",post and (owned and (def.title.." active!") or "Ownership not confirmed. Recheck in Shop.") or nil)
            end
            return
        end
        if i<3 then task.wait(i*2) end
    end
    u.d[ready]=false
    send(p,"ownership","Could not check "..def.title..". Retry in Shop.")
end
local function verify(p,u,post)
    for i,offer in ipairs(R.offers) do if offer.owned and R.offerId(i)>0 then task.spawn(checkPass,p,u,i,post) end end
end
Market.PromptGamePassPurchaseFinished:Connect(function(p,id,ok)
    local u=users[p]
    if not u or u.exit or id<=0 then return end
    for i,offer in ipairs(R.offers) do
        if offer.owned and id==R.offerId(i) then
            if ok then checkPass(p,u,i,true) else send(p,"info","Purchase cancelled") end
            return
        end
    end
end)
-- Never award a product from a purchase dialog event. Commit the receipt and grant together.
local function receipt(info)
    local later=Enum.ProductPurchaseDecision.NotProcessedYet
    local accepted=Enum.ProductPurchaseDecision.PurchaseGranted
    local p=Players:GetPlayerByUserId(info.PlayerId)
    local u=p and users[p]
    local token=info.PurchaseId
    if not u or closing or u.exit or u.inReceipt or type(token)~="string" or token=="" then return later end
    if u.receipts[token] then return accepted end
    local grant
    for i=3,4 do
        if info.ProductId and info.ProductId>0 and R.offerId(i)==info.ProductId then grant=R.offers[i].amount break end
    end
    if not grant or Run:IsStudio() then return later end
    u.inReceipt=true
    u.receipts[token]=true
    u.d.coins=u.d.coins+grant
    local saved=Profiles.save(p,u,false)
    u.inReceipt=false
    if not saved then return later end
    if users[p]==u and not u.exit then send(p,"paid","+"..grant.." coins delivered",grant) end
    return accepted
end
Market.ProcessReceipt=receipt
local function award(p,d,i)
    local v=R.wheel[i]
    local k,n=v[3],v[4]
    if k=="prism" then
        if d.prism then d.coins=d.coins+30 return "Prism duplicate  •  +30 coins" end
        d.prism=true d.trail=4 p:SetAttribute("Wake",4)
        return "Prism trail unlocked and equipped!"
    end
    d[k]=(d[k] or 0)+n
    if k=="guard" then return "+1 guard  •  Blocks one ring hit" end
    if k=="boost" then return "Double bank value for 60 seconds!" end
    if k=="magnet" then return "Crystal magnet for 90 seconds!" end
    return "+"..n..(k=="coins" and " coins" or " free spins")
end
-- Extra currency, training and administration are computed here, never from client totals.
local function publishKit(p,d)
    p:SetAttribute("PackTier",d.pack)
    p:SetAttribute("ShoeTier",d.speed)
    p:SetAttribute("PetKind",d.pet)
    p:SetAttribute("PetLevel",d.pets[d.pet] or 0)
    p:SetAttribute("CrestTier",d.crest)
end
local function train(p,u,pos,h,t)
    local d=u.d
    local i=R.atTrack(pos)
    if not i or h.FloorMaterial==Enum.Material.Air or pos.Y>u.floor+1.5 or pos.Y<1 then
        if d.pad then d.pad=nil d.nextTick=nil send(p,"stance") end
        return
    end
    local rank,mult,rate,ok,paid=R.tier(d,i)
    if d.pad~=i then
        d.pad=i d.nextTick=nil
        if ok then d.nextTick=t+6 end
        send(p,"stance",ok and "Training started" or d.r<rank and ("Unlock at rebirth "..rank) or "Training pass required")
        return
    end
    if not ok then
        if d.nextTick then d.nextTick=nil send(p,"stance") end
        return
    end
    if not d.nextTick then d.nextTick=t+6 send(p,"stance") return end
    if t<d.nextTick then return end
    d.nextTick=t+6
    d.coins=d.coins+rate
    d.sessions=d.sessions+1
    local gem=d.sessions%10==0
    if gem then d.gems=d.gems+1 end
    send(p,"train","+"..rate.." coins"..(gem and "  •  +1 gem" or ""),rate)
end
local function gatherGem(p,u,pos,t)
    local d=u.d
    if pos.Y>u.floor+6 then return end
    local range=math.min(6,R.reach(d)-.5)
    for i=1,7 do
        if d.gemTimes[(d.world-1)*7+i]<=t then
            local x,z=R.gem(i)
            if (pos.X-(d.world-1)*500-x)^2+(pos.Z-z)^2<=range*range then
                local gain=d.world*(gemRush>t and 2 or 1)
                d.gems=d.gems+gain
                d.gemTimes[(d.world-1)*7+i]=t+R.GemDelay
                send(p,"gem","+"..gain..(gain==1 and " gem" or " gems"),gain)
                return
            end
        end
    end
end
local function admin(p,u,cmd,who,t)
    if not isOwner(p) or type(cmd)~="string" or t<(u.adminLock or 0) then return end
    u.adminLock=t+.65
    local hours={dawn=6.45,noon=12,sunset=17.85,night=0}
    if hours[cmd]~=nil or cmd=="cycle" then
        if cmd=="cycle" and fixedHour~=nil then sunrise=t-(fixedHour-9.5)*R.Cycle/24 end
        fixedHour=hours[cmd]
        broadcast("sky","Sky  •  "..cmd)
    elseif cmd=="manta" then
        charge=0 ending=t+R.Duration broadcast("manta","Sky manta  •  Double coins for 40s")
    elseif cmd=="rush" then
        gemRush=t+300 broadcast("rush","Double gem pickups for 5 minutes!")
    elseif cmd=="stop" then
        gemRush=0 ending=0 broadcast("rest","Bonus events ended")
    elseif cmd=="festival" then
        broadcast("bulletin","Meet at Skyport! Open Menu and choose Skyport.")
    elseif cmd=="race" then
        broadcast("bulletin","Time trials are open! Bank your sparks, then open Trials.")
    elseif type(who)=="number" and who==math.floor(who) and math.abs(who)<9007199254740992 then
        local target=Players:GetPlayerByUserId(who)
        local v=target and users[target]
        if not v or not v.ready or v.exit then send(p,"info","Player unavailable") return end
        if cmd=="rescue" then
            v.d.trial=nil v.d.port=false
            if v.d.lesson==2 then v.d.lesson=1 end
            local cargo=v.d.bag
            move(target,v,"Owner rescue")
            if cargo>0 and not v.d.lesson then v.d.bag=cargo send(target,"sync") end
        elseif cmd=="gems" then
            v.d.gems=v.d.gems+10 send(target,"gift","Owner gift  •  +10 gems")
        elseif cmd=="coins" then
            v.d.coins=v.d.coins+100 send(target,"gift","Owner gift  •  +100 coins")
        elseif cmd=="remove" and target~=p and not isOwner(target) then
            target:Kick("Removed by the experience owner.")
        else return end
        if target~=p then send(p,"admin","Done  •  "..target.Name) end
    end
end
local function growth(p,u,key,id,t)
    local d=u.d
    if d.trial then send(p,"info","Finish the trial first") return end
    if key=="port" then
        if d.bag>0 then send(p,"info","Bank your sparks before travel") return end
        if type(id)~="boolean" or d.port==id then return end
        d.port=id
        move(p,u,id and "Skyport  •  Shops and training" or R.names[d.world])
    elseif key=="claim" then
        if id~=d.claims then return end
        if d.total<R.goalSparks(id) then send(p,"info","Bank more sparks first") return end
        local n=R.prize(id)
        d.claims=id+1 d.gems=d.gems+n
        send(p,"milestone","Milestone  •  +"..n.." gems",n)
    elseif type(id)=="number" and id>=1 and id<=6 and math.floor(id)==id then
        if key=="forge" and R.Charms[id] then
            local def=R.Charms[id]
            local lv=d[def[2]]
            local cost,req=R.charmCost(d,id)
            if lv>=3 then return end
            if d.total<req then send(p,"info","Bank "..(req-d.total).." more sparks") return end
            if d.gems<cost then send(p,"info","Need "..(cost-d.gems).." more gems") return end
            d.gems=d.gems-cost d[def[2]]=lv+1
            publishKit(p,d)
            send(p,"upgrade",def[1].."  •  +"..lv*def[4].." → +"..(lv+1)*def[4].." "..def[5],id)
        elseif key=="equip" and d.pets[id]>0 then
            d.pet=d.pet==id and 0 or id
            publishKit(p,d)
            send(p,"equip",d.pet==0 and "Pet resting" or R.Eggs[id][1].." equipped  •  +"..R.petBonus(d).."%")
        elseif key=="hatch" or key=="hatch3" then
            local count=key=="hatch3" and 3 or 1
            if count==3 and not d.triple then send(p,"info","Triple Hatch pass required") return end
            if t<(u.hatchUntil or 0) then return end
            local reason=R.eggLock(d,id)
            if reason then send(p,"info",reason) return end
            local price=R.Eggs[id][3]*count
            if d.pets[id]+count>R.PetMax then send(p,"info","Not enough levels left") return end
            if d.gems<price then send(p,"info","Need "..(price-d.gems).." more gems") return end
            u.hatchUntil=t+(d.reduced and .4 or 1.6)
            local before=R.petBonus(d)
            d.gems=d.gems-price d.pets[id]=d.pets[id]+count d.pet=id
            publishKit(p,d)
            send(p,"hatched",nil,{id,count,before,R.petBonus(d)})
        end
    end
end


local function join(p)
    if users[p] or loading[p] or closing then return end
    loading[p]=true
    local d,token=Profiles.load(p)
    loading[p]=nil
    if not d then
        if p.Parent==Players then p:Kick("Save busy or unavailable. Please try again in a few minutes.") end
        return
    end
    newDay(d)
    if Run:IsStudio() and not studioHost then studioHost=p end
    d.port=false d.gemTimes={}
    for i=1,21 do d.gemTimes[i]=0 end
    publishKit(p,d)
    d.bag=0 d.world=d.unlocked
    if not d.learned then d.lesson=1 end
    local stats=Instance.new("Folder")
    stats.Name="leaderstats"
    for _,k in ipairs({"Coins","Rebirths","Gems"}) do
        local obj=Instance.new("IntValue") obj.Name=k obj.Parent=stats
    end
    local u={d=d,stats=stats,token=token,cool={{},{},{}},waves={},next=0,joined=now(),lastCheck=0}
    u.receipts=d.receipts or {} d.receipts=nil
    u.checks={} u.seen={} u.recheck=now()+180
    u.playMark=now()
    users[p]=u
    if closing or p.Parent~=Players then Profiles.save(p,u,true) users[p]=nil return end
    stats.Parent=p
    p:SetAttribute("Glider",R.stage(d.total)) p:SetAttribute("Wake",d.trail)
    local function spawnAt(c)
        u.ready=false
        local root=c:WaitForChild("HumanoidRootPart",10)
        local h=c:WaitForChild("Humanoid",10)
        if not root or not h or c~=p.Character or u.exit then return end
        for _,obj in ipairs(c:GetDescendants()) do noPush(obj) end
        c.DescendantAdded:Connect(noPush)
        h.UseJumpPower=true h.JumpPower=50 h.WalkSpeed=R.speed(d)
        u.floor=h.HipHeight+root.Size.Y/2
        if h.RigType==Enum.HumanoidRigType.R6 then
            local leg=c:FindFirstChild("Left Leg")
            u.floor=u.floor+(leg and leg.Size.Y or 2)
        end
        u.ready=true u.char=c
        d.trial=nil
        move(p,u,d.bag>0 and "Back at the vault  •  Cargo lost" or nil)
        h.Died:Connect(function()
            if u.char==c then u.ready=false end
        end)
    end
    p.CharacterAdded:Connect(spawnAt)
    if p.Character then task.spawn(spawnAt,p.Character) end
    send(p,"sync")
    if ending>now() and not d.summoned then d.summoned=true log(p,"FirstManta") end
    task.spawn(verify,p,u,false)
end
Players.PlayerAdded:Connect(join)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(join,p) end
Players.PlayerRemoving:Connect(function(p)
    local u=users[p]
    if u then Profiles.save(p,u,true) users[p]=nil end
end)
game:BindToClose(function()
    closing=true
    for p,u in pairs(users) do task.spawn(Profiles.save,p,u,true) end
    while true do
        local busy=next(loading)~=nil
        for _,u in pairs(users) do if not u.closed then busy=true end end
        if not busy then break end
        task.wait(.1)
    end
end)
task.spawn(function()
    while task.wait(45) do
        if closing then break end
        for p,u in pairs(users) do if not u.exit then task.spawn(Profiles.save,p,u,false) end end
    end
end)
local function index(i) return i==1 or i==2 or i==3 end
E.OnServerEvent:Connect(function(p,key,id,who)
    local u=users[p]
    local t=now()
    if not u or u.exit or closing or (t<u.next and key~="lesson") or type(key)~="string" or #key>16 then return end
    if key=="lesson" then if t<(u.nextLesson or 0) then return end u.nextLesson=t+.15 end
    u.next=t+.16
    local d=u.d
    if key=="sync" then
        if not u.syncAfter or t>=u.syncAfter then u.syncAfter=t+1 send(p,"sync") end
        return
    end
    if not u.ready then return end
    if key=="owner" then admin(p,u,id,who,t) return end
    if key=="lesson" then
        if id=="start" and not d.lesson and not d.trial then
            if d.bag>0 then send(p,"info","Bank your sparks before practice") return end
            d.port=false d.lesson=1 d.misses=0
            move(p,u)
        elseif (id=="skip" or id=="finish" or id=="gear") and d.lesson then
            if id~="skip" and d.lesson~=4 then return end
            local finished=d.lesson==4
            d.learned=true d.lesson=nil d.practiceAt=nil d.misses=nil
            u.track=nil
            log(p,finished and "FirstFlightComplete" or "FirstFlightSkipped")
            send(p,id=="gear" and "lessonGear" or "lessonDone")
        end
        return
    end
    if d.lesson and key~="verify" and key~="reduced" then send(p,"lesson") return end
    if key=="verify" then
        if t-u.lastCheck>10 then u.lastCheck=t task.spawn(verify,p,u,false) end
        return
    end
    newDay(d)
    if key=="hatch" or key=="hatch3" or key=="equip" or key=="claim" or key=="forge" or key=="port" then
        growth(p,u,key,id,t) return
    end
    if key=="spin" then
        if t<(u.spinUntil or 0) or d.spins<1 then send(p,"info","Earn a free spin every five minutes") return end
        u.spinUntil=t+(d.reduced and .35 or 4.05)
        local slot=math.random(1,#R.wheel)
        d.spins=d.spins-1
        local prize=award(p,d,slot)
        send(p,"spin",prize,slot) return
    elseif key=="bonus" then
        if d.todayBank<20 or d.bonusDay==d.utc then send(p,"info","Bank 20 sparks each day for a bonus") return end
        d.bonusDay=d.utc d.coins=d.coins+5 d.spins=d.spins+1
        send(p,"gift","+5 coins and 1 free spin") return
    elseif key=="timer" then
        if type(id)~="number" or not R.timeGoals[id] or d.seconds<R.timeGoals[id] or R.hasTime(d,id) then
            send(p,"info","That reward is not ready") return
        end
        d.timeMask=d.timeMask+2^(id-1) d.coins=d.coins+R.timeCoins[id]
        send(p,"gift","+"..R.timeCoins[id].." coins") return
    elseif key=="code" then
        if type(id)~="string" or #id>30 or t<(u.codeAfter or 0) then return end
        u.codeAfter=t+1
        if id:upper():match("^%s*SKYBLOOM%s*$") and not d.welcome then
            d.welcome=true d.spins=d.spins+1 send(p,"gift","Welcome  •  1 free spin")
        else send(p,"info",d.welcome and "Welcome spin already claimed" or "Check your code") end
        return
    end
    if key=="simple" or key=="noTags" or key=="reduced" or key=="hidePets" or key=="hideGuide" then
        d[key]=not d[key] send(p,"setting") return
    end
    if key=="trail" then
        if id==0 or (id==4 and d.prism) or (index(id) and d["best"..id]) then
            d.trail=id p:SetAttribute("Wake",id) send(p,"setting","Trail updated")
        end
        return
    end
    if key=="daily" then
        local day=R.today()
        if d.day>=day then send(p,"info","Already claimed today") return end
        d.day=day d.coins=d.coins+35 send(p,"gift","Daily gift  +35 coins") return
    end
    if d.trial then
        if key=="cancel" then d.trial=nil move(p,u,"Trial ended") else send(p,"info","Finish or leave your trial first") end
        return
    end
    if key=="pack" or key=="speed" then
        local before=key=="pack" and R.cap(d) or R.speed(d)
        if d[key]>=5 then send(p,"info","Already fully upgraded")
        elseif R.buy(d,key) then
            publishKit(p,d)
            local after=key=="pack" and R.cap(d) or R.speed(d)
            send(p,"gear",(key=="pack" and "Bag  " or "Speed  ")..before.." → "..after..(key=="pack" and " slots" or " studs/s"),key)
        else send(p,"info","Need "..(R.cost(d[key])-d.coins).." more coins") end
        return
    end
    if d.bag>0 then send(p,"info","Bank your sparks at the vault first") return end
    if key=="trial" then
        if id~=d.world then return end
        d.port=false
        d.trial={day=R.today(),next=2,start=0,splits={},armed=t}
        move(p,u,"Move to start  •  Follow the gates")
    elseif key=="travel" then
        if not index(id) or (id==d.world and not d.port) then return end
        if id<=d.unlocked then d.world=id
        elseif id==d.unlocked+1 and R.buy(d,"world") then log(p,"WorldUnlocked",id)
        else send(p,"info","Check the island cost and unlock order") return end
        d.port=false move(p,u,R.names[id])
    elseif key=="arm" then
        if d.unlocked<3 or d.coins<R.goal(d) then send(p,"info","Unlock Aurora Crown and cover the rebirth cost") return end
        u.confirm={r=d.r,untilTime=t+30}
        send(p,"confirm")
    elseif key=="rebirth" then
        local guard=u.confirm u.confirm=nil
        if not guard or guard.r~=d.r or id~=d.r or t>guard.untilTime then send(p,"expired","Reopen Rebirth in Atlas to confirm") return end
        if R.buy(d,key) then
            d.port=false publishKit(p,d) log(p,"Rebirth",d.r)
            move(p,u,"Rebirth "..d.r.."  •  "..(1+.5*d.r).."x base bank pay")
        else send(p,"expired","Check the rebirth requirements") end
    end
end)
local function bank(p,u,t)
    local d=u.d
    local gain=R.bank(d,t<ending)
    local stage=R.stage(d.total)
    if d.total==0 then log(p,"FirstDepositSeconds",t-u.joined) end
    newDay(d)
    d.todayBank=d.todayBank+d.bag
    local crystals=math.floor((d.total+d.bag)/12)-math.floor(d.total/12)
    d.gems=d.gems+crystals
    d.coins=d.coins+gain d.total=d.total+d.bag
    if t>=ending then charge=charge+d.bag end
    d.bag=0
    local level=R.stage(d.total)
    if level~=stage then p:SetAttribute("Glider",level) end
    if d.lesson==2 then
        d.lesson=3 d.practiceAt=nil d.misses=0 u.track=nil
    end
    local trigger=charge>=R.Charge
    if trigger then charge=0 ending=t+R.Duration end
    send(p,"bank","+"..gain.." coins"..(crystals>0 and "  +"..crystals.." gems" or "")..(level~=stage and "   •   "..R.stages[level].." evolved!" or ""),gain)
    if trigger then broadcast("manta","Sky manta awakened!  Double coins for 40s")
    elseif t>=ending then
        for other in pairs(users) do if other~=p then send(other,"charge") end end
    end
end
local function race(p,u,t,pos)
    local d=u.d
    local tr=d.trial
    if tr.start==0 then
        local s=gatePos(d.world,1,tr.day,t)
        if t-tr.armed>60 then d.trial=nil move(p,u,"Trial timed out") return end
        if (pos.X-s.X)^2+(pos.Z-s.Z)^2>6.25 then tr.start=t send(p,"start") end
        return
    end
    local elapsed=t-tr.start
    if elapsed>R.TrialLimit then d.trial=nil move(p,u,"Time up  •  Try again in Trials") return end
    local g=gatePos(d.world,tr.next,tr.day,t)
    local delta=pos-g
    local hit=d.world==3 and 3.45 or 4.15
    if delta.Y<.2 or delta.Y>u.floor+8 or delta.X^2+delta.Z^2>hit^2 then return end
    local ms=math.floor(elapsed*1000+.5)
    if ms<=(tr.splits[#tr.splits] or 0)+50 then return end
    table.insert(tr.splits,ms)
    tr.next=tr.next+1
    if tr.next<=R.RouteCount then send(p,"gate") return end
    local key="best"..d.world
    local prev=d[key]
    local record=not prev or prev.day~=tr.day or ms<prev.splits[8]
    if record then d[key]={day=tr.day,splits=tr.splits} end
    if not prev then d.trail=d.world p:SetAttribute("Wake",d.world) end
    if not prev or prev.day~=tr.day then d.gems=d.gems+3 end
    log(p,"TrialFinish"..d.world,ms/1000)
    d.trial=nil
    move(p,u,string.format("%.2fs",ms/1000)..((not prev or prev.day~=tr.day) and "  +3 gems" or "")..(not prev and "  •  "..R.trails[d.world].." unlocked!" or record and "  •  New daily best!" or "  •  Course complete"))
end
local function practice(p,u,t,h,pos,dist)
    local d=u.d
    if dist<12 then
        if d.practiceAt then
            d.practiceAt=nil u.track=nil send(p,"lesson")
        end
        return
    end
    if not d.practiceAt then
        if dist>=16 and dist<=R.Radius then
            d.practiceAt=t+2.5 u.track=nil send(p,"lesson")
        end
        return
    end
    local radius=R.practice(d,t)
    local gap=dist-radius
    local crossed=u.track and u.track.gap>0 and gap<=0
    u.track={gap=gap}
    if radius>=0 and (math.abs(gap)<=1.05 or crossed or radius>=60) then
        local clear=dist<=R.Radius and pos.Y>u.floor+1.25 and h.FloorMaterial==Enum.Material.Air
        u.track=nil d.practiceAt=nil
        if clear then
            d.lesson=4
            send(p,"lessonJump","Great jump!")
        else
            d.misses=d.misses+1
            d.practiceAt=t+2.5
            send(p,"lessonMiss","Jump just before the ring reaches you")
        end
    end
end
local function tickPlayer(p,u,t)
    if u.exit or not u.ready then return end
    local c=p.Character
    if c~=u.char or not c then return end
    local h=c:FindFirstChildOfClass("Humanoid")
    local root=c:FindFirstChild("HumanoidRootPart")
    if not root or not h or h.Health<=0 then return end
    local d=u.d
    local speed=R.speed(d)+rush(d)
    if h.WalkSpeed~=speed then h.WalkSpeed=speed end
    local pos=root.Position
    local x,z=pos.X-(d.world-1)*500,pos.Z
    if d.port then x,z=pos.X,pos.Z-R.PortZ end
    local dist=math.sqrt(x*x+z*z)
    local dt=math.max(0,t-u.last)
    local step=pos-u.pos
    local length=math.sqrt(step.X^2+step.Z^2)
    -- A small burst allowance covers replication jitter but cannot refill on every packet.
    local budget=math.min(10+math.max(0,dt-.12)*speed,u.budget+dt*(speed*1.13+1))
    local out=dist>(d.port and 62 or 81) or pos.Y< -7 or pos.Y>24 or dist~=dist or pos.Y~=pos.Y
    local bad=length>budget+.1 or step.Y>8+dt*53
    if h.FloorMaterial==Enum.Material.Air then u.air=u.air+dt else u.air=0 end
    if out or bad or u.air>2.2 then
        d.trial=nil
        move(p,u,d.bag>0 and "Rescued  •  Cargo lost" or "Back at the vault") return
    end
    u.budget=math.max(0,budget-length) u.last=t u.pos=pos
    if d.port then train(p,u,pos,h,t) return end
    if pos.Y<.25 then return end
    if d.trial then race(p,u,t,pos) return end
    if d.lesson==3 then practice(p,u,t,h,pos,dist) return end
    if d.lesson==4 then return end
    if not d.lesson then gatherGem(p,u,pos,t) end
    local w=d.world
    local radius=R.radius(t,w)
    local wave=math.floor(t/R.period(w))
    local prev=u.track
    u.track={wave=wave,gap=dist-radius}
    local crossed=prev and prev.wave==wave and prev.gap*(dist-radius)<=0
    if not d.lesson and radius>=0 and dist>R.Vault and dist<=R.Radius and (math.abs(radius-dist)<=1.05 or crossed) and u.waves[w]~=wave then
        u.waves[w]=wave
        if pos.Y>u.floor+1.25 and h.FloorMaterial==Enum.Material.Air then
            local bonus=math.min(R.cap(d)-d.bag,2)
            d.bag=d.bag+bonus
            send(p,"jump",bonus>0 and "Clean jump  +"..bonus or "Clean jump  •  Pack full",wave)
            log(p,"PulseCleared")
        else
            if d.guard>0 and d.bag>0 then
                d.guard=d.guard-1
                send(p,"guard","Guard blocked the hit!",wave)
                return
            end
            local loss=d.bag-math.floor(d.bag/2)
            d.bag=d.bag-loss
            send(p,"hit",loss>0 and "Pulse hit  −"..loss.." sparks" or "Jump over the rose ring",wave)
            log(p,"PulseHit")
        end
    end
    if dist<=R.Vault and d.bag>0 and pos.Y<u.floor+8 then bank(p,u,t)
    elseif d.lesson~=2 and dist>=25-R.reach(d) and dist<=43+R.reach(d) and pos.Y<=u.floor+7.5 and d.bag<R.cap(d) then
        local lane=dist<34 and 1 or 13
        for i=lane,lane+11 do
            local nx,nz=slots[i][1],slots[i][2]
            if (u.cool[w][i] or 0)<=t and (x-nx)^2+(z-nz)^2<=R.reach(d)^2 then
                local n=math.min(i>12 and 2 or 1,R.cap(d)-d.bag)
                u.cool[w][i]=t+R.Cooldown d.bag=d.bag+n
                if d.lesson==1 then d.lesson=2 end
                if not d.found then d.found=true log(p,"FirstPickup",t-u.joined) end
                send(p,"node",i,{n,u.cool[w][i]}) break
            end
        end
    end
end
local accum=0
Run.Heartbeat:Connect(function(dt)
    accum=accum+dt
    if accum<.05 or closing then return end
    accum=0
    local t=now()
    if ending>0 and t>=ending then ending=0 broadcast("rest","The sky manta rests  •  Charge resumed") end
    for p,u in pairs(users) do
        local d=u.d
        if d.utc~=R.today() then newDay(d) u.playMark=t send(p,"date") end
        if not u.exit and t-u.playMark>=1 then
            local seconds=math.floor(t-u.playMark)
            u.playMark=u.playMark+seconds
            local old=d.seconds
            if not d.port and not d.lesson and not d.trial and u.ready then
                local expired=false
                for _,key in ipairs({"boost","magnet"}) do
                    if d[key]>0 then
                        d[key]=math.max(0,d[key]-seconds)
                        if d[key]==0 then expired=true end
                    end
                end
                if expired then send(p,"power") end
            end
            if t>=u.recheck then
                u.recheck=t+180
                verify(p,u,false)
            end
            d.seconds=d.seconds+seconds
            d.spinClock=d.spinClock+seconds
            if d.spinClock>=R.spinDelay then
                d.spins=d.spins+math.floor(d.spinClock/R.spinDelay)
                d.spinClock=d.spinClock%R.spinDelay
                send(p,"ready","Free spin ready!")
            else
                for _,goal in ipairs(R.timeGoals) do
                    if old<goal and d.seconds>=goal then send(p,"timer") break end
                end
            end
        end
        tickPlayer(p,u,t)
    end
end)
