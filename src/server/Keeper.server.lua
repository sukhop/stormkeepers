-- Stormkeepers | authority for economy, travel, races, saves and world simulation
local Players=game:GetService("Players")
local Storage=game:GetService("ReplicatedStorage")
local Market=game:GetService("MarketplaceService")
local Run=game:GetService("RunService")
local Physics=game:GetService("PhysicsService")
local Analytics=game:GetService("AnalyticsService")
local E=Storage:WaitForChild("Storm")
local ownerEvent=Instance.new("RemoteEvent")
ownerEvent.Name="OwnerActions"
ownerEvent.Parent=Storage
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
local sunrise,fixedHour,gemRush,trainingRush=now(),nil,0,0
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
    d.trainingRush=trainingRush>d.snapshot
    d.trainingUntil=trainingRush
    d.owner=isOwner(p)
    u.stats.Gems.Value=d.gems
    p:SetAttribute("Support",d.tips)
    local list
    if kind=="sync" or kind=="warp" then
        list={}
        local t=now()
        for i,v in pairs(u.cool[d.world]) do if v>t then table.insert(list,{i,v}) end end
    end
    E:FireClient(p,d,charge,ending,kind,text,n,list)
end
local function broadcast(kind,msg,fromOwner)
    for p,u in pairs(users) do
        if kind=="manta" and not u.d.summoned then u.d.summoned=true log(p,"FirstManta") end
        send(p,kind,msg,fromOwner and "announcement" or nil)
    end
end
local function gatePos(world,index,day,t)
    return V(R.gate(world,index,day,t))+V((world-1)*500,0,0)
end
local function rush(d)
    return d.trial and d.world==1 and 6 or 0
end
local function leaveRun(p,u)
    u.d.run=nil
    u.d.encounter=nil
    p:SetAttribute("CarryingWildEgg",nil)
end
local function move(p,u,message,encounter,garden)
    leaveRun(p,u)
    u.d.encounter=encounter u.d.sparkRun=nil
    u.d.garden=garden
    u.inRing=false
    local c=p.Character
    local root=c and c:FindFirstChild("HumanoidRootPart")
    local d=u.d
    d.bag=0 d.pad=nil d.nextTick=nil
    p:SetAttribute("TrainingPad",nil)
    if d.lesson==2 then d.lesson=1 end
    d.practiceAt=nil
    u.confirm=nil
    local pos=V((d.world-1)*500,4,4)
    if d.port then pos=V(0,4,R.PortZ+21) end
    local dest=pos+V(0,0,-1)
    if garden then
        pos=V(0,4,R.plotZ)
        dest=pos+V(0,0,1)
    end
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
local function publishKit(p,d)
    p:SetAttribute("PackTier",d.pack)
    p:SetAttribute("ShoeTier",d.speed)
    p:SetAttribute("PetKind",d.pet)
    p:SetAttribute("PetLevel",d.pets[d.pet] or 0)
    p:SetAttribute("PetForm",R.bestForm(d,d.pet))
    p:SetAttribute("PetCoat",d.coat)
    p:SetAttribute("CrestTier",d.crest)
end
-- Exact rewards, including at the pet cap. Repeats extend remaining play time.
local function deliver(d,offer,spent)
    if offer.tip then
        local amount=math.max(0,math.floor(spent or 0))
        d.tips+=amount
        return "Thank you for supporting Stormkeepers! +"..amount
    end
    for key,amount in pairs(offer.grant) do d[key]=d[key]+amount end
    if offer.pets then
        local extra=0
        for _,id in ipairs(offer.pets) do
            if d.pets[id]<R.PetMax then d.pets[id]=d.pets[id]+1
            else extra=extra+R.Eggs[id][3] end
        end
        d.gems=d.gems+extra
        return offer.title.."  •  +"..(offer.grant.gems+extra).." gems  •  See Pets"
    end
    if offer.grant.eggs then return "+"..offer.title.."  •  Open in Pets" end
    if offer.grant.coins then return "+"..offer.grant.coins.." coins delivered" end
    return offer.title.."  •  +15 min on islands"
end
-- Never award a product from a purchase dialog event. Commit the receipt and grant together.
local function receipt(info)
    local later=Enum.ProductPurchaseDecision.NotProcessedYet
    local accepted=Enum.ProductPurchaseDecision.PurchaseGranted
    local p=Players:GetPlayerByUserId(info.PlayerId)
    local u=p and users[p]
    local token=info.PurchaseId
    if not u or type(token)~="string" or token=="" then return later end
    while (u.inReceipt or u.busy) and not closing and not u.exit do task.wait(.1) end
    if closing or u.exit or users[p]~=u then return later end
    if u.receipts[token] then return accepted end
    local product
    for i,offer in ipairs(R.offers) do
        if offer.grant and info.ProductId~=0 and R.offerId(i)==info.ProductId then product=offer break end
    end
    if not product then return later end
    u.inReceipt=true
    local message=deliver(u.d,product,info.CurrencySpent)
    u.receipts[token]=true
    local saved=Run:IsStudio() or Profiles.save(p,u,false)
    u.inReceipt=false
    if not saved then return later end
    if users[p]==u and not u.exit then
        publishKit(p,u.d)
        send(p,"paid",message)
    end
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
local function train(p,u,pos,h,t)
    local d=u.d
    local i=R.atTrack(pos)
    if not i or h.FloorMaterial==Enum.Material.Air or pos.Y>u.floor+1.5 or pos.Y<1 then
        if d.pad then
            d.pad=nil d.nextTick=nil p:SetAttribute("TrainingPad",nil)
            send(p,"stance")
        end
        return
    end
    local rank,mult,rate,ok,paid=R.tier(d,i)
    if d.pad~=i then
        d.pad=i d.nextTick=nil
        p:SetAttribute("TrainingPad",ok and i or nil)
        if ok then d.nextTick=t+R.TrainingPeriod end
        send(p,"stance")
        return
    end
    if not ok then
        if d.nextTick then d.nextTick=nil p:SetAttribute("TrainingPad",nil) send(p,"stance") end
        return
    end
    if not d.nextTick then
        d.nextTick=t+R.TrainingPeriod p:SetAttribute("TrainingPad",i)
        send(p,"stance") return
    end
    if t<d.nextTick then return end
    d.nextTick=t+R.TrainingPeriod
    d.coins=d.coins+rate
    d.sessions=d.sessions+1
    d.xp+=2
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
                local gain=d.world*(gemRush>t and 2 or 1)*(d.dew>0 and 2 or 1)
                d.gems=d.gems+gain
                d.gemTimes[(d.world-1)*7+i]=t+R.GemDelay
                send(p,"gem","+"..gain..(gain==1 and " gem" or " gems"),gain)
                return
            end
        end
    end
end
local function whole(n,lo,hi)
    return type(n)=="number" and n>=lo and n<=hi and n==math.floor(n)
end
local function adjust(p,target,v,cmd,index,amount)
    if not whole(index,1,#R.AdminItems) or not whole(amount,1,1000000) then return end
    local item=R.AdminItems[index]
    local d=v.d
    local inventory,key=d,item.key
    if item.pet then inventory,key=d.pets,item.pet end
    local before=inventory[key]
    local delta=amount*(item.minutes and 60 or 1)*(cmd=="give" and 1 or -1)
    local after=math.clamp(before+delta,0,math.max(before,item.cap or 9007199254740991))
    if after==before then send(p,"info","Already at the limit  •  "..item.name) return end
    if (key=="pack" or key=="pocket" or key=="storage") and after<before then
        local lost=(before-after)*(key=="pack" and 3 or 2)
        if d.bag>R.cap(d)-lost then send(p,"info","Have the player bank their sparks first") return end
    end
    inventory[key]=after
    if key=="xp" and R.rank(d)<R.arts[d.art][2] then d.art=1 end
    if item.pet then
        if after==0 then d.forms[key]=0 elseif before==0 then d.forms[key]=1 end
    end
    if item.pet and d.pet==key and after==0 then d.pet=0 end
    if key=="r" then v.confirm=nil end
    publishKit(target,d)
    local unit=item.minutes and "s" or ""
    local result=item.name.."  "..(after>before and "+" or "")..(after-before)..unit.."  •  "..after..unit.." now"
    send(target,"gift","Owner  •  "..result)
    if target~=p then send(p,"admin","@"..target.Name.."  •  "..result) end
    print("Stormkeepers | owner",p.UserId,cmd,target.UserId,item.name,before,after)
end
-- This remote has its own authorization check and rate limit. No pass confers access.
ownerEvent.OnServerEvent:Connect(function(p,cmd,who,index,amount)
    local u,t=users[p],now()
    if not u or u.exit or closing or not isOwner(p) or type(cmd)~="string" or #cmd>16 then return end
    if cmd=="inspect" then
        if t<(u.inspectAfter or 0) or not whole(who,-9007199254740991,9007199254740991) or not whole(index,1,#R.AdminItems) then return end
        u.inspectAfter=t+.08
        local target=Players:GetPlayerByUserId(who)
        local v=target and users[target]
        if v and not v.exit then
            local def=R.AdminItems[index]
            ownerEvent:FireClient(p,who,index,def.pet and v.d.pets[def.pet] or v.d[def.key])
        end
        return
    end
    if t<(u.adminLock or 0) then send(p,"info","Please wait a moment") return end
    u.adminLock=t+.5
    local hours={dawn=6.45,noon=12,sunset=17.85,night=0}
    if hours[cmd]~=nil or cmd=="cycle" then
        if cmd=="cycle" and fixedHour~=nil then sunrise=t-(fixedHour-9.5)*R.Cycle/24 end
        fixedHour=hours[cmd]
        broadcast("sky","Sky  •  "..cmd)
    elseif cmd=="manta" or cmd=="rush" or cmd=="drills" then
        if not whole(amount,1,60) then return end
        local finish=t+60*amount
        local duration="  •  "..amount.." min"
        if cmd=="manta" then
            charge=0 ending=finish broadcast("manta","Sky manta  •  2x deposits"..duration,true)
        elseif cmd=="rush" then
            gemRush=finish broadcast("rush","Gem festival  •  2x pickups"..duration,true)
        else
            trainingRush=finish broadcast("drills","Power training  •  2x coins"..duration,true)
        end
    elseif cmd=="stop" then
        gemRush=0 ending=0 trainingRush=0 broadcast("rest","Bonus events ended")
    elseif cmd=="festival" then
        broadcast("bulletin","Meet at Skyport! Open Menu and choose Skyport.")
        broadcast("bulletin","Meet at Skyport! Tap Skyport or press V.")
        broadcast("bulletin","Time trials are open! Bank your sparks, then open Trials.")
    elseif whole(who,-9007199254740991,9007199254740991) then
        local target=Players:GetPlayerByUserId(who)
        local v=target and users[target]
        if not v or not v.ready or v.exit then send(p,"info","Player unavailable") return end
        if cmd=="rescue" then
            v.d.trial=nil v.d.port=false
            if v.d.lesson==2 then v.d.lesson=1 end
            local cargo=v.d.bag
            move(target,v,"Owner rescue")
            if cargo>0 and not v.d.lesson then v.d.bag=cargo send(target,"sync") end
        elseif cmd=="give" or cmd=="take" then
            adjust(p,target,v,cmd,index,amount)
            return
        elseif cmd=="remove" and target~=p and not isOwner(target) then
            target:Kick("Removed by the experience owner.")
        else return end
        if target~=p then send(p,"admin","Done  •  "..target.Name) end
    end
end)
local rng=Random.new()
local function hatch(p,u,source,count,t)
    local d=u.d
    if t<(u.hatchUntil or 0) then return end
    if source~="wild" and source~="eggs" and source~="gems" and source~="coins" then return end
    if count~=1 and (count~=3 or not d.triple) then return end
    if source~="wild" and not d.paidRandom then
        send(p,"info","Use a Wild Egg from the courses or heist") return
    end
    local price=R.hatchPrice(d,source,count)
    if d[source]<price then send(p,"info","Need "..price.." "..(source=="eggs" and "Prism Eggs" or source)) return end
    u.hatchUntil=t+(d.reduced and .45 or 1.45)
    d[source]-=price
    if source=="coins" then d.coinHatches+=count end
    local batch={}
    for j=1,count do
        local id=R.draw(rng:NextInteger(1,200),R.weights)
        local form=R.draw(rng:NextInteger(1,200),R.forms)
        batch[j]=R.awardPet(d,id,form)
    end
    publishKit(p,d)
    send(p,"hatched",nil,batch)
end
local function growth(p,u,key,id,t)
    local d=u.d
    if d.trial then send(p,"info","Finish the trial first") return end
    if key=="roll" or key=="roll3" then
        hatch(p,u,id,key=="roll3" and 3 or 1,t)
    elseif key=="redeemEgg" then
        if d.policyReady and not d.paidRandom and d.eggs>=1 then
            d.eggs-=1 d.gems+=10 send(p,"gift","1 Prism Egg exchanged for 10 gems")
        end
    elseif key=="port" then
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
    -- Only the unpublished, no-commerce Studio sandbox can preview without a policy result.
    d.paidRandom=Run:IsStudio() and game.GameId==0
    d.policyReady=d.paidRandom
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
            if u.char==c then
                leaveRun(p,u)
                u.ready=false d.pad=nil d.nextTick=nil p:SetAttribute("TrainingPad",nil)
                send(p,"stance")
            end
        end)
    end
    p.CharacterAdded:Connect(spawnAt)
    if p.Character then task.spawn(spawnAt,p.Character) end
    send(p,"sync")
    if ending>now() and not d.summoned then d.summoned=true log(p,"FirstManta") end
    task.spawn(verify,p,u,false)
    if not d.policyReady then
        task.spawn(function()
            local policy=game:GetService("PolicyService")
            local ok,result=pcall(policy.GetPolicyInfoForPlayerAsync,policy,p)
            if users[p]~=u or u.exit then return end
            d.paidRandom=ok and type(result)=="table" and result.ArePaidRandomItemsRestricted==false
            d.policyReady=true
            send(p,"policy")
        end)
    end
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
-- These platforms are server geometry. Clients only animate the beacons and sentries.
local grounds=Instance.new("Folder")
grounds.Name="Sky courses"
local function brick(parent,name,size,pos,tint,glow)
    local a=Instance.new("Part")
    a.Name=name a.Anchored=true a.CanCollide=not glow a.CanTouch=false a.Size=size
    a.Position=pos a.Color=Color3.fromHex(tint)
    a.Material=glow and Enum.Material.Neon or Enum.Material.SmoothPlastic
    a.Parent=parent
    return a
end
local fair=Storage.Art:WaitForChild("EggBoard"):Clone()
fair.Name="Sky Fair" fair.Parent=grounds
for k,i in ipairs(R.fairGames) do
    local pos=R.fairPad(k)
    local tint=i==0 and "FFE15E" or R.routes[i][7]
    brick(fair,"Welcome",V(15,.35,15),pos+V(0,.18,0),tint,true)
    for _,s in ipairs({-1,1}) do
        brick(fair,"Lamp",V(1.2,12,1.2),pos+V(0,6,s*7.3),tint,true)
    end
end
local arena=brick(grounds,"Pulse Arena",V(76,2,76),R.platform(6,0)-V(0,1,0),"372465")
brick(grounds,"Danger core",V(13,.1,13),R.platform(6,0),"FF5675",true)
for i=1,4 do
    local route=R.routes[i]
    local stage=Instance.new("Model")
    stage.Name=route[1]
    local n=route[2]
    for k=0,n do
        local size=(k==0 or k==n) and 10 or route[3]
        local pos=R.platform(i,k)
        local tint=k==n and "FFCC43" or route[7]
        if i==4 then size=13 end
        brick(stage,"Jump"..k,V(size,1.4,size),pos-V(0,.7,0),"32345C")
        brick(stage,"Rim",V(size+.12,.23,size+.12),pos-V(0,.24,0),tint,true)
        brick(stage,"Plate",V(size*.82,.06,size*.82),pos,tint=="FFCC43" and "CB7725" or "535392",true).Material=Enum.Material.SmoothPlastic
        for _,s in ipairs({-1,1}) do
            brick(stage,"Chevron",V(.28,.06,1.5),pos+V(s*.46,.05,0),tint,true).CFrame*=CFrame.Angles(0,s*.72,0)
        end
        if k==n then
            for _,s in ipairs({-1,1}) do
                brick(stage,"Gate",V(.38,9,.38),pos+V(s*4,4.5,0),tint,true)
            end
            brick(stage,"Finish",V(8.38,.38,.38),pos+V(0,9,0),tint,true)
        end
    end
    if i==4 then
        local mid=R.platform(i,0)-V(0,0,32.5)
        brick(stage,"Runway",V(32,1.4,77),mid-V(0,.78,0),"282345")
        for _,side in ipairs({-1,1}) do
            brick(stage,"Rail",V(.32,.25,77),mid+V(side*16,0,0),route[7],true)
        end
        for j=1,3 do
            brick(stage,"Danger",V(32,.05,1),R.platform(i,0)-V(0,0,16*j),"902953",true)
        end
    end
    stage.Parent=grounds
end
grounds.Parent=workspace

local function positionRun(p,u,k,t)
    local r=u.d.run
    local cf=R.platform(r.id,k)+V(0,u.floor+.6,0)
    if r.id==6 then cf+=V(0,0,24) end
    p.Character:PivotTo(CFrame.new(cf))
    local root=p.Character:FindFirstChild("HumanoidRootPart")
    if root then root.AssemblyLinearVelocity=V(0,0,0) root.AssemblyAngularVelocity=V(0,0,0) end
    u.pos=cf u.last=t u.budget=9 u.air=0
    r.grace=t+.55
end
local function startRun(p,u,id,t)
    local d=u.d
    if not whole(id,1,#R.routes) or d.trial or d.run then return end
    if d.bag>0 then send(p,"info","Bank your sparks first") return end
    d.port=false d.pad=nil d.nextTick=nil u.confirm=nil
    p:SetAttribute("TrainingPad",nil)
    d.run={id=id,step=0,start=t}
    positionRun(p,u,0,t)
    send(p,"warp",id==4 and "Dodge the guards. Bring the egg home!" or id==5 and "Step onto a glowing game gate" or id==6 and "Jump 5 waves • Stay outside the core" or "Jump to every numbered platform")
end
local function carry(p,r,t,value)
    r.egg=value r.grace=t+1.35
    p:SetAttribute("CarryingWildEgg",value or nil)
end
local function courseTick(p,u,t,pos,h,bad)
    local d=u.d
    local r=d.run
    local i=r.id
    local def=R.routes[i]
    local home=R.platform(i,0)
    local delta=pos-home
    if i==5 then
        if bad or pos.Y< -5 or math.abs(delta.X)>132 or math.abs(delta.Z)>139 or pos.Y>32 then
            positionRun(p,u,0,t) return
        end
        for k,id in ipairs(R.fairGames) do
            if (pos-R.fairPad(k)).Magnitude<8 then
                leaveRun(p,u)
                if id==0 then d.port=true move(p,u,"Skyport") else startRun(p,u,id,t) end
                return
            end
        end
        return
    end
    if i==6 then
        local radius=Vector2.new(delta.X,delta.Z).Magnitude
        if bad or radius<7 or radius>37 or delta.Y< -3 or delta.Y>14 then
            if t-r.start<.65 then positionRun(p,u,0,t)
            else move(p,u,"Outside the arena • Try again") end
            return
        end
        local wave,front=R.arenaWave(t-r.start)
        -- Position replication can trail the visible ring by several frames.
        -- Accept a short interval around the first crossing, even if the player moves away.
        if delta.Y>u.floor+1.2 and delta.Y<u.floor+9 then r.lastAir=t end
        if wave==r.step and (r.crossed or front>=radius) then
            r.crossed=r.crossed or t
            if not r.lastAir or r.lastAir<r.crossed-.10 then
                if t-r.crossed>.16 then move(p,u,"Pulse hit • Try again") end
                return
            end
            r.crossed=nil
            r.step+=1
            if r.step==5 then
                d.wild+=2 d.boost+=def[5] d.xp+=def[6] d.clears+=1
                move(p,u,"Survived! +2 Wild Eggs • 3 min double pay")
            else send(p,"checkpoint") end
        elseif wave>r.step then move(p,u,"Missed the wave") end
        return
    end
    if t-r.start>(i<4 and d.pathfinder and 240 or 180) then move(p,u,"Time up • Try again") return end
    if bad or pos.Y<home.Y-4 or pos.Y>home.Y+20 or math.abs(delta.X)>18 or delta.Z>9 or delta.Z< -def[2]*def[4]-8 then
        if r.egg then carry(p,r,t,false) end
        positionRun(p,u,r.step,t)
        send(p,"retry","Back to checkpoint") return
    end
    if i==4 then
        local grounded=math.abs(delta.Y-u.floor)<1.6 and h.FloorMaterial~=Enum.Material.Air
        if t>r.grace then
            for j=1,3 do
                local dist=pos-R.sentry(j,t)
                if dist.X^2+dist.Z^2<3.7^2 and dist.Y<u.floor+1.65 then
                    carry(p,r,t,false) positionRun(p,u,0,t)
                    send(p,"retry","Spotted! Dodge or jump the red circles") return
                end
            end
            if not r.egg then
                for rival,v in pairs(users) do
                    local other=v.d.run
                    if other and other.id==4 and other.egg and v.ready and not v.exit and t>other.grace
                        and (v.pos-pos).Magnitude<3.7 and delta.Z< -9 and delta.Z> -56 then
                        carry(rival,other,t,false) carry(p,r,t,true)
                        send(rival,"heist","Egg stolen! Chase the carrier")
                        send(p,"heist","Stolen! Take it to your vault") return
                    end
                end
            end
        end
        if not grounded then return end
        if not r.egg and math.abs(delta.X)<6 and delta.Z<=-59 and t-r.start>2 then
            carry(p,r,t,true) send(p,"heist","Egg grabbed! Run back to the vault")
        elseif r.egg and delta.Z>=-5 and math.abs(delta.X)<6 and t-r.start>=3 then
            d.wild+=1 d.xp+=def[6] d.heists+=1
            move(p,u,"Heist complete! +1 Wild Egg • +40 XP")
        end
        return
    end
    local k=r.step+1
    local gap=pos-R.platform(i,k)
    local half=(k==def[2] and 5 or def[3]/2)+.5
    if math.abs(gap.X)>half or math.abs(gap.Z)>half or math.abs(gap.Y-u.floor)>1.45
        or h.FloorMaterial==Enum.Material.Air or t-r.start<k*.31 then return end
    r.step=k
    if k==def[2] then
        d.wild+=i d.xp+=def[6] d.clears+=1
        local seconds=def[5]*(d.longBoost and 2 or 1)
        d.boost+=seconds
        move(p,u,"+"..i.." Wild Eggs • 2x bank "..seconds/60 .." min • +"..def[6].." XP")
    else send(p,"checkpoint") end
end
local bank
-- Only the server starts a round, chooses targets and settles its rewards.
local function startIsland(p,u,t)
    local d=u.d
    if not R.feature(d) then return end
    if d.bag>0 then send(p,"info","Bank your sparks at the center first") return end
    local a={start=t+.65,step=0,expires=t+120}
    if d.world==1 then
        a.fish=d.wins[1]==0 and 1 or rng:NextInteger(1,#R.fish)
        a.target=rng:NextNumber(.38,.8)
    elseif d.world==2 then
        a.lives=3
        a.hp=4+math.min(2,math.floor(d.wins[2]/3))
        a.period=3.6-.15*math.min(6,d.wins[2])
        a.slam=a.start+a.period
        a.lane=rng:NextInteger(0,1)*2-1
    else
        a.notes={} a.show=a.start
        for i=1,3+math.min(4,math.floor(d.wins[3]/2)) do
            local note=rng:NextInteger(1,4)
            if note==a.notes[i-1] then note=note%4+1 end
            a.notes[i]=note
        end
    end
    move(p,u,nil,a)
end
local function winIsland(p,u,t)
    local d=u.d
    local a,w=d.encounter,d.world
    d.encounter=nil
    local sets=math.min(table.unpack(d.wins))
    d.wins[w]+=1
    local eggs=math.min(table.unpack(d.wins))>sets and 2 or 0
    local label,amount
    if w==1 then
        local fish=R.fish[a.fish]
        d.gems+=2 label=fish[1].."  +2 gems" amount=fish[6]
    elseif w==2 then
        d.guard+=1 label="Titan down  +1 guard" amount=a.hp*5
    else
        eggs+=1 label="Sky chimes" amount=12+2*#a.notes
    end
    if eggs>0 then
        d.wild+=eggs
        label=label.."  +"..eggs.." Wild Egg"..(eggs>1 and "s" or "")
    end
    bank(p,u,t,nil,amount,label)
end
local function playIsland(p,u,t,id)
    local d=u.d
    local a=d.encounter
    local h=u.char and u.char:FindFirstChildOfClass("Humanoid")
    if not a or t<a.start or t>=a.expires or not h or h.Health<=0 then return end
    -- Use the latest movement sample accepted by tickPlayer, never a client-supplied lane.
    local x,z=u.pos.X-(d.world-1)*500,u.pos.Z
    if d.world==1 and id=="reel" and t>=(a.nextPull or 0) then
        local _,hit=R.reel(a,t)
        a.nextPull=t+.45
        if not hit then a.miss=t send(p,"slip") return end
        a.step+=1
        if a.step>=R.fish[a.fish][3] then winIsland(p,u,t) return end
        a.target=a.target>.5 and rng:NextNumber(.2,.38) or rng:NextNumber(.62,.8)
        a.pull=t
        send(p,"reel")
    elseif d.world==2 and id=="strike" and not a.shot and t<a.slam then
        if not R.safeLane(a,x,z) then send(p,"dodge") return end
        a.shot=t a.step+=1
        if a.step==a.hp then winIsland(p,u,t) else send(p,"strike") end
    elseif d.world==3 then
        local _,ready=R.chime(a,t)
        if not ready then return end
        if id=="replay" or (whole(id,1,4) and id~=a.notes[a.step+1]) then
            a.show=t+.8 a.step=0 a.mistake=id~="replay"
            send(p,"listen")
        elseif whole(id,1,4) then
            a.step+=1
            if a.step==#a.notes then winIsland(p,u,t) else send(p,"note",nil,id) end
        end
    end
end
local function islandTick(p,u,t,x,z)
    local d=u.d
    local a=d.encounter
    if t>=a.expires or math.abs(z-4)>12 or math.abs(x)>(d.world==2 and 19 or 10) then
        move(p,u,"Round ended  •  Play again anytime")
    elseif d.world==2 and t>=a.slam then
        if not R.safeLane(a,x,z) then
            a.lives-=1 a.hit=t
            if a.lives==0 then move(p,u,"Titan wins  •  Try again!") return end
        end
        a.lane=(a.lane+1+rng:NextInteger(1,2))%3-1
        a.slam=t+a.period a.shot=nil
        send(p,"slam")
    end
end
local function cast(p,u,t)
    local d=u.d
    local id=d.art
    local art=R.arts[id]
    if d.port or d.run or d.trial or t<(d.cooldown or 0) or R.rank(d)<art[2] then return end
    if id==1 and d.bag>=R.cap(d) then send(p,"info","Your bag is full") return end
    if id==2 and d.bag==0 then send(p,"info","Collect sparks before casting") return end
    d.castDuration=art[3]*(1-.02*d.focus)
    d.cooldown=t+d.castDuration
    if id==1 then d.bag=math.min(R.cap(d),d.bag+3+math.floor(R.rank(d)/10))
    elseif id==2 then bank(p,u,t,2)
    else d.eclipse=t+12 end
    p:SetAttribute("Art",id)
    p:SetAttribute("CastTime",t)
    send(p,"cast",id~=2 and art[1] or nil,id)
end
local function index(i) return i==1 or i==2 or i==3 end
E.OnServerEvent:Connect(function(p,key,id)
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
    if d.encounter then
        if key=="cancel" then move(p,u)
        elseif key=="island" then playIsland(p,u,t,id) end
        return
    end
    if key=="island" and id=="start" then startIsland(p,u,t) return end
    if key=="switch" and R.island(d) then
        if d.bag>0 then send(p,"info","Bank your sparks at the center first") return end
        d.sparkRun=not d.sparkRun
        u.track=nil
        send(p,"sync")
        return
    end
    if d.run then
        if key=="cancel" then move(p,u,"Left course") return end
        if d.run.id==5 and key=="course" and whole(id,1,6) and id~=5 then
            leaveRun(p,u) startRun(p,u,id,t) return
        end
        if d.run.id~=5 then return end
        if key~="preview" and key~="verify" and key~="daily" and key~="code" and key~="spin" and key~="bonus" and key~="timer" and key~="trail" then return end
    end
    -- Studio uses temporary profiles. Live servers cannot take this path, even for owners.
    if key=="preview" then
        if whole(id,1,#R.offers) and R.offers[id].grant and R.offers[id].grant.eggs and not d.paidRandom then return end
        if not Run:IsStudio() or not isOwner(p) or not whole(id,1,#R.offers) or R.offerId(id)~=0 then return end
        local offer=R.offers[id]
        if offer.owned then
            d[offer.owned]=true d[offer.owned.."Checked"]=true
            send(p,"ownership","Test  •  "..offer.title.." active")
        else
            local message=deliver(d,offer,offer.preview)
            publishKit(p,d)
            send(p,"paid","Test  •  "..message)
        end
        return
    end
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
    if key=="garden" and R.island(d) then
        if d.bag>0 then send(p,"info","Bank your sparks at the center first") return end
        d.world=1 move(p,u,nil,nil,true)
        return
    end
    if key=="coat" and whole(id,1,#R.coats) and not d.trial then
        if not R.hasCoat(d,id) then
            if id~=R.coatToday(R.today()) or d.coins<R.coatPrice then send(p,"info","Check today's style and price") return end
            d.coins-=R.coatPrice d.coats=bit32.bor(d.coats,2^(id-1))
        end
        d.coat=d.coat==id and 0 or id
        publishKit(p,d)
        send(p,"coat",d.coat==0 and "Original colors" or R.coats[id][1].." equipped")
        return
    end
    if key=="verify" then
        if t-u.lastCheck>10 then u.lastCheck=t task.spawn(verify,p,u,false) end
        return
    end
    newDay(d)
    if key=="roll" or key=="roll3" or key=="redeemEgg"
        or key=="equip" or key=="claim" or key=="forge" or key=="port" then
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
    if key=="course" then startRun(p,u,id,t) return end
    if key=="cast" then cast(p,u,t) return end
    if key=="art" then
        if whole(id,1,#R.arts) and R.rank(d)>=R.arts[id][2] then
            d.art=id send(p,"setting",R.arts[id][1].." equipped")
        end
        return
    end
    if key=="gear" then
        if not whole(id,1,#R.gear) then return end
        local cost,reason=R.gearCost(d,id)
        if not cost then send(p,"info",reason) return end
        if d.coins<cost then send(p,"info","Need "..(cost-d.coins).." more coins") return end
        local g=R.gear[id]
        d.coins-=cost d[g[1]]+=1 send(p,"upgrade",g[2].." Lv "..d[g[1]]) return
    end
    if key=="skill" then
        if not whole(id,1,#R.Skills) then return end
        local skill=R.Skills[id]
        local price,reason=R.skillCost(d,id)
        if not price then send(p,"info",reason) return end
        if d.coins<price then send(p,"info","Need "..(price-d.coins).." more coins") return end
        d.coins=d.coins-price
        d[skill.key]=d[skill.key]+1
        publishKit(p,d)
        send(p,"skill",skill.name.."  •  Level "..d[skill.key],id)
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
        if not guard or guard.r~=d.r or id~=d.r or t>guard.untilTime then send(p,"expired","Reopen Rebirth to confirm") return end
        if R.buy(d,key) then
            d.port=false publishKit(p,d) log(p,"Rebirth",d.r)
            move(p,u,"Rebirth "..d.r.."  •  "..(1+.5*d.r).."x base bank pay")
        else send(p,"expired","Check the rebirth requirements") end
    end
end)
bank=function(p,u,t,extra,amount,label)
    local d=u.d
    amount=amount or d.bag
    local gain=R.bank(d,t<ending,amount)*(extra or 1)
    d.xp+=amount
    local stage=R.stage(d.total)
    if d.total==0 then log(p,"FirstDepositSeconds",t-u.joined) end
    newDay(d)
    d.todayBank=d.todayBank+amount
    local crystals=math.floor((d.total+amount)/12)-math.floor(d.total/12)
    crystals=crystals+d.prospect*(math.floor((d.total+amount)/60)-math.floor(d.total/60))
    d.gems=d.gems+crystals
    d.coins=d.coins+gain d.total=d.total+amount
    if t>=ending then charge=charge+amount end
    d.bag=0
    local level=R.stage(d.total)
    if level~=stage then p:SetAttribute("Glider",level) end
    if d.lesson==2 then
        d.lesson=3 d.practiceAt=nil d.misses=0 u.track=nil
    end
    local trigger=charge>=R.Charge
    if trigger then charge=0 ending=t+R.Duration end
    if label then
        send(p,"victory",label.."  •  +"..gain.." coins",gain)
    else
        send(p,"bank","+"..gain.." coins"..(crystals>0 and "  +"..crystals.." gems" or "")..(level~=stage and "   •   "..R.stages[level].." evolved!" or ""),gain)
    end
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
local function sellNectar(p,u,auto)
    local d=u.d
    if d.nectar<=0 then return end
    local coins=R.nectarValue(d)
    d.nectar=0 d.coins+=coins
    if auto then send(p,"income") else send(p,"sale","Nectar sold  •  +"..coins..(coins==1 and " coin" or " coins"),coins) end
end
local function tickPlayer(p,u,t)
    if u.exit or not u.ready then return end
    local c=p.Character
    if c~=u.char or not c then return end
    local h=c:FindFirstChildOfClass("Humanoid")
    local root=c:FindFirstChild("HumanoidRootPart")
    if not root or not h or h.Health<=0 then return end
    local d=u.d
    -- Avatar scaling can finish after CharacterAdded.
    if h.RigType==Enum.HumanoidRigType.R15 then u.floor=h.HipHeight+root.Size.Y/2 end
    local speed=d.run and 20 or R.speed(d)+rush(d)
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
    if d.run then
        u.budget=math.max(0,budget-length) u.last=t u.pos=pos
        courseTick(p,u,t,pos,h,bad or dist~=dist or pos.Y~=pos.Y or u.air>2.2)
        return
    end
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
    if d.encounter then islandTick(p,u,t,x,z) return end
    if not d.lesson then gatherGem(p,u,pos,t) end
    if R.feature(d) then
        local inside=d.world==1 and x*x+(z-R.plotZ)^2<=21 and pos.Y<u.floor+6
        if inside and not u.inRing then sellNectar(p,u,false) end
        u.inRing=inside
        if dist<=R.Vault and d.bag>0 and pos.Y<u.floor+8 then bank(p,u,t) end
        return
    end
    local w=d.world
    local radius=R.radius(t,w)
    local wave=math.floor(t/R.period(w))
    local prev=u.track
    u.track={wave=wave,gap=dist-radius}
    local crossed=prev and prev.wave==wave and prev.gap*(dist-radius)<=0
    if d.eclipse and d.eclipse<=t then d.eclipse=nil send(p,"power") end
    if not d.lesson and radius>=0 and dist>R.Vault and dist<=R.Radius and (math.abs(radius-dist)<=1.05 or crossed) and u.waves[w]~=wave then
        u.waves[w]=wave
        if pos.Y>u.floor+1.25 and h.FloorMaterial==Enum.Material.Air then
            local bonus=math.min(R.cap(d)-d.bag,2+d.jumpGain)
            d.bag=d.bag+bonus
            send(p,"jump",bonus>0 and "Clean jump  +"..bonus or "Clean jump  •  Pack full",wave)
            log(p,"PulseCleared")
        else
            if d.eclipse then send(p,"guard","Eclipse parried the pulse!",wave) return end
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
                u.cool[w][i]=t+R.Cooldown-.6*d.refresh d.bag=d.bag+n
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
    if trainingRush>0 and t>=trainingRush then trainingRush=0 broadcast("rest","Training bonus ended") end
    if gemRush>0 and t>=gemRush then gemRush=0 broadcast("rest","Gem festival ended") end
    for p,u in pairs(users) do
        local d=u.d
        if d.utc~=R.today() then newDay(d) u.playMark=t send(p,"date") end
        if not u.exit and t-u.playMark>=1 then
            local seconds=math.floor(t-u.playMark)
            u.playMark=u.playMark+seconds
            local old=d.seconds
            if d.eclipse and d.eclipse<=t then d.eclipse=nil send(p,"power") end
            if not d.lesson and u.ready then
                u.growth=(u.growth or 0)+seconds
                if u.growth>=R.growTime then
                    d.nectar+=math.floor(u.growth/R.growTime)*R.nectarRate(d)
                    u.growth%=R.growTime
                    if d.autoCollect and d.nectar>0 then sellNectar(p,u,true)
                    else send(p,"nectar") end
                end
            end
            if not d.lesson and not d.run and not d.trial and u.ready and d.dynamo>0 then
                u.passive=(u.passive or 0)+seconds
                if u.passive>=6 then
                    d.coins+=math.floor(u.passive/6)*d.dynamo
                    u.passive%=6
                    send(p,"income")
                end
            end
            if not d.run and not d.port and not d.lesson and not d.trial and u.ready then
                local expired=false
                for _,key in ipairs({"boost","magnet","dew"}) do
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
