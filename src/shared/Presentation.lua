-- Client-only geometry, animation and navigation. All gameplay checks run in Keeper.
local P=game:GetService("Players")
local Local=P.LocalPlayer
local S=game:GetService("ReplicatedStorage")
local K=require(S:WaitForChild("Skin"))
local Art=S:WaitForChild("Art")
local Light=game:GetService("Lighting")
local R=require(S:WaitForChild("Rules"))
local Court=require(S:WaitForChild("TrainingCourt"))
local V,F,A,C=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromHex
local mint,gold,rose,cream=C("63FFDE"),C("FFCF64"),C("FF365D"),C("F4F9FF")
local pi=math.pi
local folder=Instance.new("Folder")
folder.Name="Sky • client effects" folder.Parent=workspace
local function group(name)
    local f=Instance.new("Folder") f.Name=name return f
end
local function part(parent,size,col,alpha)
    local obj=Instance.new("Part")
    obj.Anchored=true obj.CastShadow=false obj.CanTouch=false obj.CanCollide=false obj.CanQuery=false
    obj.Color=col obj.Material=Enum.Material.Neon obj.Transparency=alpha or 0 obj.Size=size
    obj.Name="Light" obj.Parent=parent
    return obj
end
local function tag(parent,text,color)
    local anchor=part(parent,V(.1,.1,.1),color,1)
    local b=Instance.new("BillboardGui")
    b.Name="Sign" b.Size=UDim2.fromOffset(184,49) b.MaxDistance=108 b.AlwaysOnTop=true b.LightInfluence=0 b.Parent=anchor
    local badge=K.plate(b,"Badge",7,5,170,39,color==gold and "amber" or "aqua")
    local label=K.write(badge,"Nameplate",5,0,160,35,text,18,cream,Enum.TextXAlignment.Center)
    return anchor,label
end
local function hrp(p)
    return p.Character and p.Character:FindFirstChild("HumanoidRootPart")
end
local function gate(w,j,day,t)
    return V(R.gate(w,j,day,t))+V((w-1)*500,0,0)
end
local function setVisible(obj,yes)
    local parent=yes and folder or nil
    if obj.Parent~=parent then obj.Parent=parent end
end
local islands={}
task.spawn(function()
    for i,n in ipairs(R.names) do
        local island=workspace:WaitForChild(n)
        islands[i]={island,island:WaitForChild("Scenery")}
    end
end)
local nodes,cool={},{}
for i=1,24 do
    local obj=Art:WaitForChild(i>12 and "Sunstone" or "Spark"):Clone()
    obj:ScaleTo(i>12 and 1.22 or 1.28)
    local x,z=R.node(i)
    nodes[i]={obj=obj,offset=V(x,0,z)}
end
local fx={}
for i=1,36 do
    fx[i]={obj=part(nil,V(.18,.18,.18),mint)}
end
local idx=0
local function burst(pos,col,amount,t)
    for i=1,amount do
        idx=idx%#fx+1
        local f=fx[idx]
        f.birth=t f.pos=pos f.vel=V(math.cos(i*2.4)*4,3+(i*13%7),math.sin(i*2.4)*4)
        f.obj.Color=col f.obj.CFrame=F(pos) f.obj.Parent=folder
    end
end
local function particles(t)
    for _,f in ipairs(fx) do
        if f.birth then
            local age=t-f.birth
            if age>.69 then f.obj.Parent=nil f.birth=nil
            else
                f.obj.CFrame=F(f.pos+f.vel*age-V(0,8*age*age,0))*A(age*7,0,age*4)
                f.obj.Transparency=age*1.42
            end
        end
    end
end
local pulse=group("Pulse")
local bars={}
for i=1,64 do
    local a=2*pi*i/64
    bars[i]={obj=part(pulse,V(.61,.52,1),rose),rot=A(0,-a,0)}
end
local warning=group("Telegraph")
local flares={}
for i=1,16 do
    local a=pi*i/8
    flares[i]={obj=part(warning,V(.42,.18,3),rose),rot=A(0,-a,0)}
end
local function wave(center,r,t,show)
    local warn=show and r>=-36 and r<0
    local visible=show and r>=.25
    setVisible(warning,warn)
    setVisible(pulse,visible)
    if warn then
        for _,f in ipairs(flares) do
            f.obj.CFrame=F(center)*f.rot*F(10.25,.34,0)
            f.obj.Transparency=.36+.31*math.sin(t*10)
        end
    elseif visible then
        for _,f in ipairs(bars) do
            f.obj.Size=V(.72,.52,math.max(.1,r*.102))
            f.obj.CFrame=F(center)*f.rot*F(r,.96,0)
        end
    end
end
local function ray(scale,stage)
    local rig=Art:WaitForChild("Skyray"):Clone()
    -- Growth reveals different anatomy as well as scale.
    if stage and stage<3 then
        for _,partObj in ipairs(rig:GetDescendants()) do
            if partObj.Name=="Fin" or partObj.Name=="Star" or
                (stage==1 and (partObj.Name=="Streamer" or partObj.Name=="Freckle" or partObj.Name=="Crest")) then
                partObj:Destroy()
            end
        end
    end
    local bones=rig:GetChildren()
    for _,b in ipairs(bones) do b:ScaleTo(scale) end
    local a0=Instance.new("Attachment",rig.Mantle.PrimaryPart) a0.Position=V(-.47*scale,0,.6*scale)
    local a1=Instance.new("Attachment",rig.Mantle.PrimaryPart) a1.Position=V(.47*scale,0,.6*scale)
    local tail=Instance.new("Trail")
    tail.Attachment0=a0 tail.Attachment1=a1 tail.Lifetime=.49 tail.Enabled=false
    tail.LightEmission=.8 tail.FaceCamera=true tail.Transparency=NumberSequence.new(.18,1)
    tail.WidthScale=NumberSequence.new(1,0) tail.Parent=rig.Mantle.PrimaryPart
    return {rig=rig,s=scale,trail=tail}
end
local function pose(b,cf,phase,wake,reduced)
    local rig,k=b.rig,b.s
    if b.last~=wake then
        b.last=wake
        b.trail.Enabled=wake>0
        if wake==4 then
            b.trail.Color=ColorSequence.new(C("FF46CD"),C("20F8FF"))
        elseif wake>0 then b.trail.Color=ColorSequence.new(C(R.colors[wake]),cream) end
    end
    rig.Mantle:PivotTo(cf)
    local amp=reduced and .16 or .35
    for _,s in ipairs({-1,1}) do
        local inner=cf*F(.59*k*s,0,0)*A(0,0,s*(.07+amp*math.sin(phase)))
        local outer=inner*F(s*1.56*k,0,0)*A(0,0,s*(.08+amp*1.21*math.sin(phase-.94)))
        local side=s==1 and "Starboard" or "Port"
        rig[side.."1"]:PivotTo(inner) rig[side.."2"]:PivotTo(outer)
    end
    local tail=cf*F(0,0,1.17*k)
    for j=1,3 do
        tail=tail*A(.115*math.cos(phase-j*.69),.19*math.sin(phase*.68-j*.64),0)
        rig["Tail"..j]:PivotTo(tail)
        tail=tail*F(0,0,.91*k)
    end
    setVisible(rig,true)
end
local pets={}
local boss=ray(6.65)
local function removePet(p)
    if pets[p] then pets[p].rig:Destroy() pets[p]=nil end
end
P.PlayerRemoving:Connect(removePet)
local function animatePet(p,root,t,dt,d)
    local stage=p:GetAttribute("Glider") or 1
    if p==Local then stage=R.stage(d.total) end
    local scale=({.36,.5,.67})[stage]
    local pet=pets[p]
    if not pet or pet.s~=scale then
        removePet(p)
        pet=ray(scale,stage) pets[p]=pet
    end
    local cf=root.CFrame*F(2.35+scale,1.23+.31*math.sin(t*2.57),2.5)*A(-.045,.11,.09*math.sin(t*2))
    if pet.cf and (pet.cf.Position-cf.Position).Magnitude<16 then cf=pet.cf:Lerp(cf,1-math.exp(-dt*8)) end
    pet.cf=cf
    local wake=p==Local and d.trail or p:GetAttribute("Wake") or 0
    pose(pet,cf,t*3.7,wake,d.reduced)
end
local marker,label=tag(nil,"VAULT",mint)
local startSign,startLabel=tag(nil,"TRIAL",gold)
local arch=part(folder,V(.2,.2,.2),mint,1)
local prompt=Instance.new("ProximityPrompt")
prompt.Enabled=false prompt.MaxActivationDistance=8
prompt.HoldDuration=.25 prompt.RequiresLineOfSight=false
prompt.KeyboardKeyCode=Enum.KeyCode.E prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
prompt.Parent=arch
local courseWorld
prompt.Triggered:Connect(function(who)
    if who==Local and courseWorld and prompt.Enabled then S.Storm:FireServer("trial",courseWorld) end
end)
local ghost=part(nil,V(1.55,1.55,1.55),cream,.5)
ghost.Shape=Enum.PartType.Ball
local checkpoints={}
for i=2,9 do
    local f=group("Gate "..i)
    local bits={}
    for k=1,9 do
        local a=(k-.5)*pi/9
        local obj=part(f,V(1.58,.27,.27),gold)
        bits[k]={obj=obj,cf=F(4.4*math.cos(a),.15+4.4*math.sin(a),0)*A(0,0,a+pi/2)}
    end
    checkpoints[i]={f=f,bits=bits}
end
local function races(d,t,busy)
    local tr=d.trial
    local w=d.world
    local day=tr and tr.day or d.utc
    local point=gate(w,1,day,t)
    local root=hrp(Local)
    local near=root and (root.Position-point).Magnitude<9
    courseWorld=w
    prompt.Enabled=not tr and not d.lesson and not busy
    if not tr then
        arch.Position=point+V(0,2,0)
        prompt.ActionText=d.bag>0 and "Bank sparks first" or "Start trial"
        prompt.ObjectText=R.courses[w]
    end
    setVisible(startSign,not tr and not d.lesson and not busy and not d.hideGuide and not near and root and (root.Position-point).Magnitude<34)
    if startSign.Parent then
        startSign.Position=point+V(0,5,0)
        startLabel.Text=R.courses[w].."  •  Trial"
    end
    for i,g in pairs(checkpoints) do
        local visible=tr and (i==tr.next or i==tr.next+1)
        setVisible(g.f,visible)
        if visible then
            local pos=gate(w,i,day,t)
            local prev=gate(w,i-1,day,t)
            local cf=F(pos,V(prev.X,pos.Y,prev.Z))
            for _,b in ipairs(g.bits) do
                b.obj.CFrame=cf*b.cf
                if g.active~=(i==tr.next) then
                    b.obj.Transparency=i==tr.next and .02 or .6
                    b.obj.Color=i==tr.next and gold or mint
                end
            end
            g.active=i==tr.next
        end
    end
    local best=d["best"..w]
    local pace=tr and best and best.day==day and tr.start>0 and (t-tr.start)*1000<best.splits[8]
    setVisible(ghost,pace)
    if pace then
        local ms=(t-tr.start)*1000
        for i,split in ipairs(best.splits) do
            if ms<=split then
                local last=best.splits[i-1] or 0
                local alpha=math.clamp((ms-last)/(split-last),0,1)
                ghost.Position=gate(w,i,day,t):Lerp(gate(w,i+1,day,t),alpha)+V(0,2+math.sin(alpha*pi)*1.5,0)
                break
            end
        end
    end
end
local M={}
-- Floating waystation signs and crew ranks. Static copies are left untouched in edit mode.
local signs={}
local ranks={}
local icons={SkyportGate=true,Gear="101449658704275",Atlas="98913345690870",Shop="98532188147612",Rewards="134147866725145"}
local function stationSign(obj,world,key)
    local hit=obj:FindFirstChild("Interact")
    if not hit then return end
    local signal=Instance.new("ProximityPrompt")
    local title=key=="SkyportGate" and (world==0 and "Return" or "Skyport") or key=="Passes" and "Passes" or key=="Pets" and "Eggs" or key
    signal.ActionText="Open "..title signal.ObjectText=R.names[world] or "Skyport"
    signal.KeyboardKeyCode=Enum.KeyCode.E signal.GamepadKeyCode=Enum.KeyCode.ButtonX
    signal.HoldDuration=.14 signal.MaxActivationDistance=9.4
    signal.RequiresLineOfSight=false signal.Parent=hit
    signal.Triggered:Connect(function(p) if p==Local and M.station then M.station(key) end end)
    local b=Instance.new("BillboardGui")
    b.Name="Map tag" b.MaxDistance=50 b.AlwaysOnTop=true b.LightInfluence=0
    b.Parent=hit
    b.Size=UDim2.fromOffset(148,54)
    local themes={Progress="lime",Forge="aqua",Pets="pink",Passes="amber",SkyportGate="violet",Gear="amber",Rewards="lime",Shop="rose",Atlas="violet"}
    local badge=K.plate(b,"Badge",15,7,126,43,themes[key])
    local art=K.icon(badge,key,-11,-4,47)
    K.write(badge,"Station",35,0,87,37,title,18,cream,Enum.TextXAlignment.Center)
    local y={Progress=9,Pets=10,Forge=10,Passes=10,SkyportGate=5.9,Shop=11.3,Gear=7.4,Atlas=9.8,Rewards=5.95}
    table.insert(signs,{box=b,hit=hit,id=world,trigger=signal,off=y[key],art=art})

end
task.spawn(function()
    for wi,name in ipairs(R.names) do
        local p=workspace:WaitForChild(name):WaitForChild("Scenery"):WaitForChild("Waystations")
        for _,model in ipairs(p:GetChildren()) do
            if icons[model.Name] then stationSign(model,wi,model.Name) end
        end
    end
end)
local function rankTag(p,other,visible)
    local head=p.Character and p.Character:FindFirstChild("Head")
    local b=ranks[p]
    if b and b.Parent~=head then b:Destroy() ranks[p]=nil b=nil end
    if not visible or not head then if b then b.Enabled=false end return end
    if not b then
        b=Instance.new("BillboardGui")
        b.Name="Flight rank" b.Size=UDim2.fromOffset(138,26)
        b.StudsOffset=V(0,3.22,0) b.MaxDistance=46 b.LightInfluence=0 b.Parent=head
        K.write(b,"Rank",2,0,134,25,"",15,cream,Enum.TextXAlignment.Center)
        ranks[p]=b
    end
    b.Enabled=true
    local stage=p:GetAttribute("Glider") or 1
    b.Rank.Text=string.upper(R.stages[stage])
    b.Rank.TextColor3=({mint,gold,C("DBC0FF")})[stage]
end
P.PlayerRemoving:Connect(function(p)
    if ranks[p] then ranks[p]:Destroy() ranks[p]=nil end
end)
-- Capture the decorative pieces once. All pivots are derived from the original geometry.
local displays,activeWorld,nextMotion={},nil,0
local function dust(parent,tint,rate,size,speed,lifetime)
    local e=Instance.new("ParticleEmitter")
    e.Name="Drift" e.Texture="rbxasset://textures/particles/sparkles_main.dds"
    e.LightEmission=.72 e.LightInfluence=0 e.Rate=rate
    e.Color=ColorSequence.new(cream,tint) e.Lifetime=NumberRange.new(lifetime*.65,lifetime)
    e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.22,size),NumberSequenceKeypoint.new(1,0)})
    e.Speed=NumberRange.new(speed*.55,speed) e.SpreadAngle=Vector2.new(22,22)
    e.RotSpeed=NumberRange.new(-80,80) e.Parent=parent
    return e
end
local function createDisplay(w,scenery)
    local origin=V((w-1)*500,0,0)
    local tint=C(({"55FFE1","FF6D23","ABDFFF"})[w])
    local fx=group("Island atmosphere "..w)
    local atlas=scenery.Waystations.Atlas
    local monument=scenery[({"The Rain Orrery","Furnace of Dawn","Northstar Cathedral"})[w]]
    local pivot=V(0,0,0)
    local num=0
    for _,p in ipairs(atlas:GetChildren()) do
        if p.Name=="Meridian" then pivot=pivot+p.Position num=num+1 end
    end
    pivot=pivot/math.max(num,1)
    local scene={fx=fx,parts={},base={},motion={},poses={},lava={}}
    local function track(p,key)
        if p:IsA("BasePart") and not p.CanCollide then
            local i=#scene.parts+1
            scene.parts[i]=p scene.base[i]=p.CFrame scene.motion[i]=key
        end
    end
    for _,p in ipairs(atlas:GetChildren()) do
        if p.Name=="Facet" then track(p,"jewel")
        elseif p.Name=="Meridian" or p.Name=="Pointer" or p.Name=="Star" then
            track(p,p.Name=="Meridian" and math.abs(p.Position.Z-pivot.Z)<.2 and "inner" or "outer")
        end
    end
    local hub=origin+V(0,21,-88)
    scene.pivot=pivot scene.hub=hub
    for _,p in ipairs(monument:GetChildren()) do
        if w==1 and p.Name=="Facet" and math.abs(p.Position.X)<5 then track(p,"heart")
        elseif p.Name=="Orbit" or p.Name=="Hour" or p.Name=="Light" then track(p,"clock")
        elseif p.Name=="Eclipse" or p.Name=="Polaris" or p.Name=="Transept" then track(p,"star")
        elseif p.Name=="Ejecta" then track(p,"cinder")
        elseif p.Name=="Lava" or p.Name=="Flame" or p.Name=="Lavafall" then scene.lava[p]=p.Color end
    end
    local function field(name,pos,extent,rate,size,speed,life)
        local host=part(fx,extent,tint,1)
        host.Name=name host.Position=pos
        return dust(host,tint,rate,size,speed,life)
    end
    field("Atlas sparks",pivot-V(0,3.4,0),V(5,.15,5),7,.41,3.6,2.5)
    field("Halo",hub-V(0,11,0),V(24,.2,6),13,1.05,7,4)
    local drift=field("Weather",origin+V(0,w==2 and 1 or 18,0),V(90,.1,90),w==2 and 46 or 28,
        w==2 and .42 or .34,w==2 and 5.2 or 3.8,5)
    if w==2 then
        drift.Color=ColorSequence.new(C("FFDB66"),C("FF4218"))
        drift.Acceleration=V(.6,.6,0) drift.Drag=.18
        local smoke=field("Caldera",origin+V(0,26,-119),V(15,1,15),6,7,6,5)
        smoke.Texture="rbxasset://textures/particles/smoke_main.dds"
        smoke.Color=ColorSequence.new(C("B85839"),C("583847"))
        smoke.LightEmission=.08 smoke.Size=NumberSequence.new(5,20)
        smoke.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.25,.61),NumberSequenceKeypoint.new(1,1)})
        smoke.Acceleration=V(1.2,0,0)
    else
        drift.EmissionDirection=Enum.NormalId.Bottom
        drift.Acceleration=V(.48,-.36,.2)
        drift.Color=ColorSequence.new(cream,w==1 and C("FFA1D6") or C("92E9FF"))
        if w==3 then drift.LightEmission=.35 drift.Texture="rbxasset://textures/particles/snow_main.dds" end
    end
    return scene
end
local function atmosphere(d,t)
    local w=not d.run and not d.port and not d.reduced and d.world or nil
    if w~=activeWorld then
        local old=displays[activeWorld]
        if old then
            old.fx.Parent=nil
            for _,emitter in ipairs(old.fx:GetDescendants()) do if emitter:IsA("ParticleEmitter") then emitter:Clear() end end
            for i,p in ipairs(old.parts) do p.CFrame=old.base[i] end
            for p,col in pairs(old.lava) do p.Color=col end
        end
        activeWorld=w
    end
    if not w or not islands[w] or not islands[w][2].Parent or t<nextMotion then return end
    nextMotion=t+1/32
    local s=displays[w] or createDisplay(w,islands[w][2])
    displays[w]=s
    if not s.fx.Parent then s.fx.Parent=folder end
    local function around(center,rotation)
        return F(center)*rotation*F(-center)
    end
    local phase=t%(200*pi)
    local transforms={
        inner=around(s.pivot,A(0,-phase*.72,0)),outer=around(s.pivot,A(0,phase*.38,0)),
        jewel=around(s.pivot,F(0,.45*math.sin(phase*1.8),0)*A(0,phase*1.38,0)),
        clock=around(s.hub,A(0,0,phase*.13)),star=around(s.hub,A(0,0,-phase*.32)),
        heart=around(s.hub,F(0,1.1*math.sin(phase*1.1),0)*A(0,phase*.86,0)),
    }
    for i,cf in ipairs(s.base) do
        local key=s.motion[i]
        if key=="cinder" then
            local f=(t*.25+i*.618)%1
            s.poses[i]=cf+V(1.2*math.sin(i+phase),13*f*(1-f),0)
        else s.poses[i]=transforms[key]*cf end
    end
    workspace:BulkMoveTo(s.parts,s.poses,Enum.BulkMoveMode.FireCFrameChanged)
    if w==2 then
        for p,col in pairs(s.lava) do p.Color=col:Lerp(gold,.32+.28*math.sin(phase*3+p.Position.Y*.45)) end
    end
end
local petals={}
for i=1,32 do
    local a=part(nil,V(.14,.08,.31),mint,.13)
    petals[i]={a=a,base=V(53*math.cos(i*2.4),0,53*math.sin(i*2.4))}
end
local jewels,glints={},group("Forge glints")
local gemActive,nextTurn=false,0
local function signFace(board,w,h)
    return K.new(board,"SurfaceGui",{Name="Lettering",Face=Enum.NormalId.Back,
        SizingMode=Enum.SurfaceGuiSizingMode.FixedSize,CanvasSize=Vector2.new(w,h),LightInfluence=0})
end
local function dressShops(market)
    local hidden={["Roof seal"]=true,["Sky diamond"]=true,["Rose quartz"]=true,["Giant egg"]=true,["Giant trim"]=true,
        Ear=true,Orb=true,Crown=true,Gold=true,["Pet egg"]=true,["Egg trim"]=true,Plate=true}
    for i,shop in ipairs({market.Forge,market.Pets,market.Passes}) do
        for _,item in ipairs(shop:GetChildren()) do
            if hidden[item.Name] then
                if item:IsA("BasePart") then item.LocalTransparencyModifier=1 end
                for _,p in ipairs(item:GetDescendants()) do
                    if p:IsA("BasePart") then p.LocalTransparencyModifier=1 end
                end
            end
        end
        local tint=({mint,C("FF94DA"),gold})[i]
        local base=F(shop.Top.Position)
        local plaque=part(shop,V(15.8,2.3,.36),C("282040"))
        plaque.Material=Enum.Material.SmoothPlastic plaque.CFrame=base*F(0,7.85,6.1)
        local face=signFace(plaque,768,112)
        K.write(face,"Shop",0,0,768,112,({"GEM FORGE","HATCHERY","PASS SHOP"})[i],85,tint,Enum.TextXAlignment.Center)
        for _,s in ipairs({-1,1}) do
            part(shop,V(15.9,.085,.4),tint).CFrame=plaque.CFrame*F(0,s*1.16,0)
            local stand=part(shop,V(.28,2.6,2.6),tint)
            stand.Shape=Enum.PartType.Cylinder stand.CFrame=base*F(4.35*s,.29,.7)*A(0,0,pi/2)
            local item=i==1 and shop[s<0 and "Aquamarine" or "Amethyst"] or i==2 and Art[s<0 and "Egg3" or "Egg5"]:Clone() or Art[s<0 and "FieldPack" or "AnkleWing"]:Clone()
            item.Parent=shop
            item:ScaleTo(i==1 and .52 or i==2 and .48 or .84)
            local home=base*F(s*4.35,1.39,.7)
            item:PivotTo(home)
            table.insert(jewels,{model=item,home=home})
            local host=part(glints,V(2,.1,2),cream,1)
            host.CFrame=base*F(s*4.35,.44,.7)
            dust(host,tint,2,.29,1.24,1.6)
        end
        local vendor=K.companion(({5,3,2})[i],1)
        vendor:ScaleTo(1.12) vendor.Parent=shop
        local home=base*F(0,1.67,-.93)
        vendor:PivotTo(home)
        table.insert(jewels,{model=vendor,home=home,vendor=true})
    end
end
local function turnGems(d,t)
    local active=d.port and not d.reduced
    if active~=gemActive then
        gemActive=active
        setVisible(glints,active)
        if not active then
            for _,gem in ipairs(jewels) do gem.model:PivotTo(gem.home) end
        end
    end
    if not active or t<nextTurn then return end
    nextTurn=t+1/30
    for i,gem in ipairs(jewels) do
        local rise=(gem.roof and .29 or .12)*(1+math.sin(t*1.85+i))
        local spin=gem.vendor and .19*math.sin(t*1.9+i) or t*.9%(2*pi)
        local home=gem.home
        gem.model:PivotTo(F(home.Position+V(0,rise,0))*A(0,spin,0)*home.Rotation)
    end
end
-- Only dress the built-in trees. Owner-supplied TreeModels keep their own geometry.
local groves={}
local species={["Lagoon fig"]="palm",["Sunset blossom"]="blossom",["Fire maple"]="maple",["Glacier fir"]="fir"}
local function timber(parent,name,cf,size,col)
    local p=part(nil,size,col)
    p.Name=name p.CFrame=cf p.Material=Enum.Material.SmoothPlastic p.CastShadow=true
    p.TopSurface=Enum.SurfaceType.Studs p.BottomSurface=Enum.SurfaceType.Smooth
    p.Parent=parent
end
local function palm(crown,cf,rng)
    for j=1,10 do
        local stem=cf*A(0,j*pi/5,0)
        local lift=j%2==0 and 1.7 or 3.1
        local length=rng:NextNumber(8,10.5)
        local green=j%2==0 and C("119A63") or C("38C454")
        for k=1,7 do
            local t=(k-.5)/7
            local y=4*lift*t*(1-t)-3*t*t
            local slope=math.atan((4*lift*(1-2*t)-6*t)/length)
            local w=({1.25,2.5,3.2,3.2,2.6,1.8,.95})[k]
            timber(crown,"Frond",stem*F(0,y,-length*t)*A(slope,0,0),V(w,.65,length/7/math.cos(slope)+.23),
                green:Lerp(C("B6F94B"),.12+t*.48))
        end
    end
    for j=1,3 do
        timber(crown,"Sunfruit",cf*A(0,2*pi*j/3,0)*F(0,-.55,-1.1)*A(.35,.2,.3),V(1.4,1.55,1.4),C("FFAE2E"))
    end
end
local function tier(crown,cf,width,height,color)
    local side=width*.64
    timber(crown,"Bough",cf,V(width,height,side),color)
    timber(crown,"Bough",cf,V(side,height+.03,width),color)
end
local function canopy(crown,cf,kind)
    if kind=="fir" then
        for j=0,3 do
            local stem=cf*F(0,j*3,0)
            local width=12-j*2.45
            tier(crown,stem,width,1.65,C("12687A"):Lerp(C("45DDB1"),j*.21))
            tier(crown,stem*F(0,1,0),width-.9,1,C("38BBAE"))
            tier(crown,stem*F(0,1.8,0),width-1.7,.88,C("D0FBFF"))
        end
        return
    end
    local low,high=C("E43A3B"),C("FFC13E")
    if kind=="blossom" then low,high=C("E84A99"),C("FFDBED") end
    for j=1,5 do
        local stem=cf*A(0,j*pi*.5,0)*F(0,j==5 and 3.2 or j%2,j==5 and 0 or -3.8)
        local shade=low:Lerp(high,j*.115)
        tier(crown,stem,7,2.8,shade)
        tier(crown,stem*F(0,1.95,0),5.6,1.45,shade:Lerp(high,.47))
        tier(crown,stem*F(0,3,0),3.3,.86,high)
    end
end
local function growTree(old,kind,trunk)
    local foot=trunk.Position-trunk.CFrame.RightVector*math.sign(trunk.CFrame.RightVector.Y)*trunk.Size.X*.5
    local rng=Random.new(math.floor(foot.X*123+foot.Z*57))
    local root=F(foot)*A(0,rng:NextNumber(0,2*pi),0)
    local tree=Instance.new("Model")
    tree.Name=old.Name.." • canopy"
    local crown=Instance.new("Model")
    crown.Name="Leaves" crown.Parent=tree
    local n=kind=="fir" and 4 or kind=="palm" and 10 or 7
    local step=rng:NextNumber(1.4,1.75)
    local function spine(k)
        return root*F(kind=="palm" and .031*k*k or 0,k*step,0)
    end
    for k=1,n do
        local w=2.65-k*.11
        local stem=spine(k-.5)
        timber(tree,"Trunk",stem,V(w,step+.04,w),C("734338"):Lerp(C("C58A5C"),k/n))
        timber(tree,"Bark",stem*F(0,-step*.4,0),V(w+.16,.29,w+.16),C("6D4036"))
    end
    local cf=spine(n)
    if kind=="palm" then palm(crown,cf,rng) else canopy(crown,cf,kind) end
    crown.WorldPivot=cf
    for _,p in ipairs(old:GetChildren()) do
        if p:IsA("BasePart") then p.LocalTransparencyModifier=1 end
    end
    tree.Parent=old.Parent
    return {crown=crown,home=cf,phase=rng:NextNumber(0,pi*2),amount=kind=="palm" and .075 or .037}
end
local function windTrees(d,t)
    local island=islands[d.world]
    if d.port or not island or not island[2].Parent then return end
    local grove=groves[d.world]
    if not grove then
        local garden=island[2]:FindFirstChild("Wind garden")
        if not garden then return end
        grove={nextWind=0}
        groves[d.world]=grove
        for _,old in ipairs(garden:GetChildren()) do
            local kind=species[old.Name]
            if kind and old:IsA("Model") then
                local trunk
                for _,p in ipairs(old:GetChildren()) do
                    if p.Name=="Limb" and p:IsA("BasePart") and math.abs(p.CFrame.RightVector.Y)>.9
                        and (not trunk or p.Position.Y<trunk.Position.Y) then trunk=p end
                end
                if trunk then table.insert(grove,growTree(old,kind,trunk)) end
            end
        end
    end
    if t<grove.nextWind or (d.reduced and grove.still) then return end
    grove.nextWind=t+1/20 grove.still=d.reduced
    for _,tree in ipairs(grove) do
        local wave=t*1.45+tree.phase
        local a=d.reduced and 0 or tree.amount
        tree.crown:PivotTo(tree.home*A(a*math.sin(wave),0,a*.65*math.cos(wave*.72)))
    end
end
local function mapEffects(d,t,root,center,busy)
    windTrees(d,t)
    atmosphere(d,t)
    turnGems(d,t)
    for i,e in ipairs(signs) do
        local alive=e.id==(d.port and 0 or d.world) and not d.trial and not d.lesson and not busy and not d.encounter
        e.trigger.Enabled=alive
        local dist=alive and root and (root.Position-e.hit.Position).Magnitude or 999
        e.box.Enabled=alive and not d.hideGuide and dist>=9.4 and dist<(d.port and 49 or (d.simple and 24 or 46))
        if e.box.Enabled then
            e.art.Rotation=d.reduced and 0 or 6*math.sin(t*2.5+i)
            e.box.StudsOffset=V(0,e.off+(d.reduced and 0 or .19*math.sin(2.7*t+i)),0)
        end
    end
    for i,p in ipairs(petals) do
        local show=not d.port and not d.reduced and not d.trial and root and (root.Position-center-p.base).Magnitude<60
        setVisible(p.a,show)
        if show then
            local phase=(t*.25+i*.61)%1
            local height=(d.world==2 and phase or 1-phase)*12
            p.a.Color=d.world==1 and C("FFB4D2") or d.world==2 and C("FF942E") or cream
            p.a.CFrame=F(center+p.base+V(2*math.sin(t+i),.4+height,math.cos(t*.74+i*4)*2))*A(i+phase*12,i,phase*9)
        end
    end
end

-- A ground trail works at any camera angle. The arrows never affect physics.
local guide=group("Tutorial path")
local arrows={}
for i=1,10 do
    arrows[i]={part(guide,V(.26,.11,1.12),mint),part(guide,V(.26,.11,1.12),mint)}
end
local flag=group("Practice circle")
local halo={}
for i=1,28 do halo[i]=part(flag,V(.2,.1,.99),gold) end
local function path(root,target,t,step,reduced)
    local on=root and target and step
    setVisible(guide,on) setVisible(flag,on)
    if not on then return end
    local a=V(root.Position.X,.48,root.Position.Z)
    local b=V(target.X,.48,target.Z)
    local dist=(b-a).Magnitude
    local moving=not reduced and t*1.8%1 or 0
    local cf=dist>.1 and F(a,b) or F(a)
    local color=step==2 and gold or mint
    for j,row in ipairs(arrows) do
        local offset=(j-1+moving)*2.85+2
        for k,obj in ipairs(row) do
            local s=k==1 and 1 or -1
            obj.Color=color
            obj.Transparency=offset>dist-1 and 1 or .08
            obj.CFrame=cf*F(.33*s,0,-offset)*A(0,s*.73,0)
        end
    end
    local radius=(step==2 and 6 or 3.18)+(reduced and 0 or math.sin(t*4)*.22)
    for j,obj in ipairs(halo) do
        obj.CFrame=F(b)*A(0,2*pi*j/#halo,0)*F(0,0,radius)
        obj.Size=V(radius*.218,.108,.25)
        obj.Color=color
    end
end
-- Shared solar time is based on the server clock. Lighting work is throttled independently.
local cloud
local terrain=workspace:FindFirstChildOfClass("Terrain")
if terrain then
    cloud=terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds",terrain)
    cloud.Name="Trade winds"
end
local skybox=Light:FindFirstChildOfClass("Sky")
local newSky=Art:WaitForChild("FairArt"):WaitForChild("SkyArt"):Clone()
-- The underside of the imported sky requires permission. Keep Roblox's bundled underside.
newSky.SkyboxDn=skybox and skybox.SkyboxDn or "rbxasset://textures/sky/sky512_dn.tex"
if skybox then skybox:Destroy() end
newSky.Parent=Light
local air=Light:FindFirstChildOfClass("Atmosphere")
local color=Light:FindFirstChildOfClass("ColorCorrectionEffect")
local rays=Light:FindFirstChildOfClass("SunRaysEffect")
local nextSky=0
local function sky(d,t)
    if t<nextSky then return end
    nextSky=t+(d.reduced and .65 or .14)
    local hour=R.time(d,t)
    local day=math.clamp(.5+1.65*math.sin((hour-6)*pi/12),0,1)
    local glow=math.clamp(1-math.abs(math.abs(hour-12)-6)/2.4,0,1)
    local function mix(a,b,s) return C(a):Lerp(C(b),day):Lerp(C(s),glow*.89) end
    Light.ClockTime=hour
    Light.Brightness=1.06+day*1.54
    Light.Ambient=mix("545582","736A90","996487")
    Light.OutdoorAmbient=mix("64749F","ADB8CD","F19A76")
    Light.ExposureCompensation=-.14+.17*day
    if air then
        air.Color=mix("6B7EB4",({"B8E7FF","FFDFBE","CCE1FF"})[d.world],"FFD9AC")
        air.Decay=mix("392D66","678BC4","F48A70")
        air.Haze=1.06+glow*.92
        air.Glare=d.reduced and 0 or day*.13+glow*.29
        air.Density=.245+.051*glow+.035*(1-day)
    end
    if color then
        color.TintColor=mix("CCD6FF",({"F7FFFD","FFEADA","F0F3FF"})[d.world],"FFD0AF")
        color.Saturation=.09+.08*glow
    end
    if not d.run and not d.port and not d.reduced and d.world==2 then
        Light.Ambient=Light.Ambient:Lerp(C("DA5C34"),.26)
        Light.OutdoorAmbient=Light.OutdoorAmbient:Lerp(C("FF9358"),.34)
        if air then
            air.Color=air.Color:Lerp(C("FF9963"),.65) air.Decay=C("A23F2A")
            air.Haze=2.45+.16*math.sin(t*.72) air.Density=.335
        end
        if color then color.TintColor=color.TintColor:Lerp(C("FFBA8B"),.36) end
    elseif not d.run and not d.port and not d.reduced and d.world==3 and air then
        air.Color=air.Color:Lerp(C("A5CCFF"),.43) air.Haze=1.85
    end
    if rays then rays.Intensity=(day*.042+.08*glow) end
    if cloud then
        cloud.Enabled=not d.reduced
        cloud.Cover=.41+.085*math.sin(t/91)
        cloud.Density=.43+.12*glow
        cloud.Color=mix("47486B","FFFFFF","FFD6CC")
    end
end
local skins={}
local function removeLook(p)
    local old=skins[p]
    if old then
        for _,item in ipairs(old.items) do item:Destroy() end
        skins[p]=nil
    end
end
P.PlayerRemoving:Connect(removeLook)
local function outfit(p,root,d,t,dt)
    local localUser=p==Local
    local id=localUser and d.pet or p:GetAttribute("PetKind") or 0
    local level=localUser and (d.pets[id] or 0) or p:GetAttribute("PetLevel") or 0
    local form=localUser and R.bestForm(d,id) or p:GetAttribute("PetForm") or 1
    local coat=localUser and d.coat or p:GetAttribute("PetCoat") or 0
    local pack=localUser and d.pack or p:GetAttribute("PackTier") or 0
    local speed=localUser and d.speed or p:GetAttribute("ShoeTier") or 0
    local crest=localUser and d.crest or p:GetAttribute("CrestTier") or 0
    if d.hidePets or d.encounter then id=0 end
    local look=skins[p]
    if not look or look.root~=root or look.id~=id or look.lv~=level or look.form~=form or look.coat~=coat or look.pack~=pack or look.speed~=speed or look.crest~=crest then
        removeLook(p)
        look={items={},root=root,id=id,lv=level,form=form,coat=coat,pack=pack,speed=speed,crest=crest}
        skins[p]=look
        local function rig(name,scale)
            local m=name=="Buddy"..id and K.companion(id,form,coat) or Art[name]:Clone()
            m:ScaleTo(scale) m.Parent=folder
            table.insert(look.items,m)
            return m
        end
        if id~=0 then
            look.buddy=rig("Buddy"..id,.57+.036*level)
            local badge=Instance.new("BillboardGui")
            badge.Name="Pet level" badge.Size=UDim2.fromOffset(112,24) badge.MaxDistance=27
            badge.StudsOffset=V(0,1.22+.09*level,0)
            badge.LightInfluence=0 badge.Parent=look.buddy.PrimaryPart
            K.write(badge,"Tag",0,0,112,23,(form>1 and R.forms[form][1].." " or "")..R.Eggs[id][1].."  Lv "..level,15,C(R.Eggs[id][8]),Enum.TextXAlignment.Center)
            look.tag=badge
            if level>=4 then
                local fx=Instance.new("Sparkles")
                fx.SparkleColor=C(R.Eggs[id][8]) fx.Parent=look.buddy.PrimaryPart
                look.shine=fx
            end
        end
        if pack>0 then
            look.bag=rig("FieldPack",.74+pack*.08)
            look.bag.Flap.Color=C(({"FF9A3F","7DFFAC","52D6FF","DDA4FF","FFE74C"})[pack])
        end
        if speed>0 then
            look.left=rig("AnkleWing",.62+speed*.16)
            look.right=rig("AnkleWing",.62+speed*.16)
            for _,w in ipairs({look.left,look.right}) do
                w.Core.Color=C(({"40F9CA","7ABDFF","CA7BFF","FF82DA","FFDB43"})[speed])
            end
        end
        if crest>0 then
            look.star=rig("Moonstone",.14+crest*.044)
        end
    end
    local cf=root.CFrame
    local char=p.Character
    if look.bag then
        local torso=char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or root
        look.bag:PivotTo(torso.CFrame*F(0,.05,.87))
    end
    if look.left then
        for _,side in ipairs({"Left","Right"}) do
            local foot=char:FindFirstChild(side.."Foot") or char:FindFirstChild(side.." Leg")
            local sign=side=="Left" and -1 or 1
            local ankle=foot and foot.CFrame*F(sign*.48,-foot.Size.Y*.24,.29) or cf*F(.95*sign,-2,.22)
            local shoe=sign==1 and look.right or look.left
            shoe:PivotTo(ankle)
        end
    end
    if look.star then look.star:PivotTo(cf*F(0,3.02,0)*A(0,d.reduced and 0 or t,0)) end
    if look.buddy then
        local wave=d.reduced and 0 or math.sin(t*3.28+p.UserId%19)
        local target=cf*F(-2.72,.65+wave*.29,2.34)*A(.08*wave,pi+.12*wave,.076*wave)
        if look.last and (look.last.Position-target.Position).Magnitude<18 then target=look.last:Lerp(target,1-math.exp(-dt*7.6)) end
        look.last=target
        look.buddy:PivotTo(target)
        look.tag.Enabled=localUser and not d.noTags and not d.lesson and not d.encounter
        if look.shine then look.shine.Enabled=not d.reduced end
    end
end
local gemstones={}
for i=1,7 do
    local v=Art:WaitForChild("Moonstone"):Clone()
    local x,z=R.gem(i)
    gemstones[i]={model=v,pos=V(x,0,z)}
end
local pedestals={}
local function placeLabels()
    local hub=workspace:WaitForChild("Skyport")
    for i,a in ipairs(R.Tracks) do
        local plate=hub.Training["Mat"..i].Interact
        local b=Instance.new("BillboardGui")
        b.Name="Pad sign" b.Size=UDim2.fromOffset(128,48) b.MaxDistance=32
        b.LightInfluence=0 b.StudsOffsetWorldSpace=V(0,4.6,0) b.Parent=plate
        local face=K.plate(b,"Badge",5,4,118,39,i>=8 and "pink" or "blue")
        K.write(face,"Title",2,0,114,18,a[1],16,cream,Enum.TextXAlignment.Center)
        local sub=K.write(face,"Requirement",2,17,114,17,"",13,gold,Enum.TextXAlignment.Center)
        pedestals[i]={box=b,part=plate,face=face,sub=sub}
    end
    for _,o in ipairs(hub.Market:GetChildren()) do stationSign(o,0,o.Name) end
    dressShops(hub.Market)
end
task.spawn(placeLabels)
local function renderGrowth(d,t,root,busy)
    Court.frame(d,t,root)
    for i,v in ipairs(gemstones) do
        local show=not d.encounter and not d.run and not d.port and not d.trial and not d.lesson and t>=d.gemTimes[(d.world-1)*7+i]
        if show and (not v.model.Parent or not d.reduced) then
            v.model:PivotTo(F(v.pos+V((d.world-1)*500,2.25+.35*math.sin(t*2+i),0))*A(0,t*1.8,.11))
        end
        setVisible(v.model,show)
    end
    for i,e in ipairs(pedestals) do
        e.box.Enabled=d.port and d.pad~=i and not busy and root~=nil and (root.Position-e.part.Position).Magnitude<30
        if e.box.Enabled then
            local rank,mult,rate,ok,paid=R.tier(d,i)
            local caption=string.format("%gx  •  %s",mult,i>=8 and (paid and "Pass" or "Owned") or "R"..rank)
            if e.sub.Text~=caption or e.active~=ok then
                e.active=ok e.sub.Text=caption
                K.color(e.face,ok and "lime" or paid and "pink" or "stone")
            end
        end
    end
end


local scene,activeRun
local function courseMarker(pos,label,tint,width,range)
    local pin=part(scene.group,V(.1,.1,.1),tint,1)
    pin.Position=pos
    local gui=K.new(pin,"BillboardGui",{Name="Marker",Adornee=pin,MaxDistance=range,Size=UDim2.fromOffset(width,32),LightInfluence=0})
    local back=K.surface(gui,"Badge",2,2,width-4,28,"362653","140F2A",nil,12)
    K.write(back,"Caption",1,0,width-6,28,label,18,tint,Enum.TextXAlignment.Center)
    return gui
end
local function support()
    local art=Art.FairArt
    local function display(item,x,y,w,h)
        local panel=item:Clone()
        panel.CFrame=F(x,y,620)
        panel.Anchored=true panel.CanCollide=false panel.CanTouch=false panel.CanQuery=false panel.Parent=scene.group
        local face=signFace(panel,w,h)
        local surface=K.surface(face,"Board",0,0,w,h,"42295D","191634","E5BB51",18)
        local prompt=K.new(panel,"ProximityPrompt",{ActionText="View tips",ObjectText="Sky Fair",MaxActivationDistance=21,RequiresLineOfSight=false})
        prompt.Triggered:Connect(function(p) if p==Local and M.station then M.station("Support") end end)
        return surface
    end
    local board=display(art.Board,-5,13,432,568)
    local invite=display(art.Screen,6,11,320,400)
    for _,x in ipairs({-5,6}) do
        timber(scene.group,"Stand",F(x,3,620),V(2,6,1.5),C("383253"))
    end
    local mid=Enum.TextXAlignment.Center
    K.icon(board,"Crown",165,12,102)
    K.write(board,"Title",8,123,416,55,"SUPPORTERS",46,gold,mid)
    K.write(board,"Scope",8,182,416,34,"IN THIS SERVER",24,cream,mid)
    scene.donors={}
    for j=1,3 do
        scene.donors[j]=K.write(board,"Rank"..j,15,231+(j-1)*101,402,86,"",30,({gold,cream,mint})[j],mid)
    end
    K.icon(invite,"gift",90,25,140)
    K.write(invite,"Thanks",5,173,310,80,"THANK YOU!",40,gold,mid)
    K.write(invite,"Tip",17,260,286,107,"Optional tips\nNo gameplay perks",27,cream,mid)
    local podium=art.Podiums:Clone()
    podium:PivotTo(F(0,.08,624)*A(0,pi/2,0))
    podium.Parent=scene.group
    for j=1,3 do
        local m=K.companion(({1,6,4})[j],j==2 and 2 or 1)
        m:ScaleTo(.78) m:PivotTo(F((j-2)*7,5.76,624))
        m.Parent=scene.group
    end
    scene.refresh=0
end
-- Distant floating islands frame the route without adding landing surfaces.
local function backdrop(id,origin)
    local tint=C(R.routes[id][7])
    local blocks=scene.group
    for j=1,8 do
        local side=j%2==0 and -1 or 1
        local pos=F(origin+V(side*(26+6*(j%3)),-6+j%3*4,3-j*R.routes[id][2]*R.routes[id][4]/8))
        timber(blocks,"Cliff",pos*F(0,-4,0),V(12,7,12),C("383564"))
        timber(blocks,"Cliff",pos*F(0,-10,0),V(7,5,7),C("504577"))
        timber(blocks,"Top",pos,V(13,1,13),tint:Lerp(C("485B71"),.27))
        if id==1 or id==4 then
            timber(blocks,"Bark",pos*F(0,3.7,0),V(1.8,7,1.8),C("854559"))
            canopy(blocks,pos*F(0,7,0),id==1 and "blossom" or "maple")
        else
            for n=-1,1 do
                local h=6+4*(1-math.abs(n))
                local cf=pos*F(n*3.2,h/2,0)*A(0,0,-n*.2)
                timber(blocks,"Spire",cf,V(2.8,h,2.8),C("413162"))
                part(blocks,V(1.5,1.5,1.5),tint).CFrame=cf*F(0,h/2+.7,0)*A(.45,0,.78)
            end
            local flare=part(blocks,V(8,.2,8),tint,.5)
            flare.CFrame=pos*F(0,.6,0)
            dust(flare,tint,12,1.2,5,2.2)
        end
        local flow=part(blocks,V(2.4,38,.14),tint,.33)
        flow.CFrame=pos*F(2,-18.5,6.57)
    end
end
local function buildRun(id)
    scene={group=group("Adventure")}
    scene.group.Parent=folder
    local origin=R.platform(id,0)
    if id<=4 then backdrop(id,origin) end
    if id==6 then
        for j=1,48 do
            local radial=F(origin)*A(0,j*pi/24,0)
            for _,radius in ipairs({7,37}) do
                part(scene.group,V(radius*.127,.16,.28),radius==7 and rose or mint).CFrame=radial*F(0,.1,radius)
            end
            if j%4==0 then
                local p=radial*F(0,0,42)
                timber(scene.group,"Obelisk",p,V(3.2,16,3.2),C("271B48"))
                part(scene.group,V(3.45,.6,3.45),rose).CFrame=p*F(0,7,0)
                part(scene.group,V(2,2,2),gold).CFrame=p*F(0,10,0)*A(.65,0,.78)
            end
        end
    elseif id==5 then
        for _,sign in ipairs(workspace["Sky courses"]["Sky Fair"]:GetDescendants()) do
            if sign.Name=="UpgradeBoard" or sign.Name=="BoardPost" then sign.LocalTransparencyModifier=1 end
        end
        for _,s in ipairs({-1,1}) do
            for _,z in ipairs({587,678,731}) do
                local cf=F(s*39,0,z)
                timber(scene.group,"Trunk",cf*F(0,5,0),V(2,10,2),C("813D50"))
                canopy(scene.group,cf*F(0,10,0),z==678 and "fir" or "blossom")
            end
        end
        for k,num in ipairs(R.fairGames) do
            local pos=R.fairPad(k)
            local name=num==0 and "Skyport" or R.routes[num][1]
            local tint=num==0 and gold or C(R.routes[num][7])
            courseMarker(pos+V(0,13,0),string.upper(name),tint,161,195)
            local line=Vector3.new(pos.X,0,pos.Z-origin.Z)
            local cf=F(origin,origin+line)
            for j=1,6 do
                local trail=part(scene.group,V(2,.08,2),tint,.15)
                trail.CFrame=cf*F(0,.1,-j*line.Magnitude/7)*A(0,pi/4,0)
            end
            part(scene.group,V(1.35,1,15.8),tint).Position=pos+V(0,11.5,0)
            local pet=K.companion(k,1)
            pet:ScaleTo(1.6) pet:PivotTo(F(pos+V(k<=3 and -6 or 6,5,0))*A(0,k<=3 and pi/2 or -pi/2,0))
            pet.Parent=scene.group
            local pad=part(scene.group,V(11,.2,11),C("231C45"))
            pad.Material=Enum.Material.SmoothPlastic pad.Position=pos+V(0,.45,0)
            dust(pad,tint,12,.9,4,1.7)
        end
        support()
    elseif id==4 then
        scene.guards={} scene.carriers={}
        for j=1,3 do
            local guard=Instance.new("Model")
            guard.Name="Sentinel" guard.Parent=scene.group
            local body=part(guard,V(3.3,3.3,3.3),C("311E4E"))
            body.Shape=Enum.PartType.Ball body.Material=Enum.Material.SmoothPlastic
            for _,s in ipairs({-1,1}) do
                part(guard,V(1,.3,.35),rose).CFrame=F(.61*s,.2,1.44)*A(0,0,.29*s)
                part(guard,V(.6,1.3,.5),gold).CFrame=F(1.27*s,1.24,0)*A(0,0,-.5*s)
            end
            guard.WorldPivot=F()
            local radius=part(scene.group,V(.09,7.4,7.4),rose,.43)
            radius.Shape=Enum.PartType.Cylinder
            scene.guards[j]={guard,radius}
        end
        part(scene.group,V(10,.08,10),gold,.4).Position=origin+V(0,.15,0)
        courseMarker(origin+V(0,7,0),"HOME",gold,100,85)
        local nest=R.platform(4,1)
        scene.egg=Art.Egg6:Clone() scene.egg.Parent=scene.group
        courseMarker(nest+V(0,7,0),"STEAL",mint,96,90)
    elseif id<4 then
        scene.numbers={}
        for k=1,R.routes[id][2] do
            local last=k==R.routes[id][2]
            local x=last and 0 or (k%2==0 and -1 or 1)*R.routes[id][3]*.41
            scene.numbers[k]=courseMarker(R.platform(id,k)+V(x,last and 10 or 1.2,0),last and "FINISH" or tostring(k),last and gold or cream,last and 92 or 33,last and 149 or 39)
        end
        scene.guide=part(scene.group,V(.11,4,4),mint,.37)
        scene.guide.Shape=Enum.PartType.Cylinder
        dust(scene.guide,mint,9,.47,1.6,1.2)
        scene.guide.Color=gold
    end
end
local function adventures(d,t)
    local r=d.run
    local id=r and r.id
    if activeRun~=id then
        if scene then scene.group:Destroy() scene=nil end
        activeRun=id
        if id then buildRun(id) end
    end
    if not r then return end
    if id==5 and t>=scene.refresh then
        scene.refresh=t+1
        local donors=P:GetPlayers()
        table.sort(donors,function(a,b) return (a:GetAttribute("Support") or 0)>(b:GetAttribute("Support") or 0) end)
        for j,label in ipairs(scene.donors) do
            local p=donors[j]
            local tips=p and p:GetAttribute("Support") or 0
            label.Text=tips>0 and (j..". "..p.DisplayName.."\n"..tips.." Robux") or j==1 and "Be the first!" or "—"
        end
    elseif id==4 then
        for j,pair in ipairs(scene.guards) do
            local base=F(R.sentry(j,t))
            pair[1]:PivotTo(base*F(0,2.25+.28*math.sin(t*3+j),0))
            pair[2].CFrame=base*F(0,.13,0)*A(0,0,pi/2)
        end
        scene.egg:PivotTo(F(R.platform(4,1)+V(0,2.6+.35*math.sin(t*3),0))*A(0,t,0))
        for _,p in ipairs(P:GetPlayers()) do
            if p:GetAttribute("CarryingWildEgg") and not scene.carriers[p] then
                local egg=Art.Egg6:Clone() egg:ScaleTo(.59) egg.Parent=scene.group scene.carriers[p]=egg
            end
        end
        for p,egg in pairs(scene.carriers) do
            local root=hrp(p)
            if root and p:GetAttribute("CarryingWildEgg") then egg:PivotTo(root.CFrame*F(0,4,0))
            else egg:Destroy() scene.carriers[p]=nil end
        end
    elseif id<4 then
        for k,b in ipairs(scene.numbers) do b.Enabled=k>r.step end
        scene.guide.Parent=d.pathfinder and scene.group or nil
        if d.pathfinder then
            scene.guide.CFrame=F(R.platform(id,r.step+1)+V(0,.12,0))*A(0,0,pi/2)
            scene.guide.Transparency=d.reduced and .4 or .41+.2*math.sin(5*t)
        end
    end
end
-- Island stages are local to the player. Going back to Sparks restores the original vault.
local stage
do
    local function piece(parent,cf,size,tint,shape,glow)
        local obj=part(parent,size,typeof(tint)=="string" and C(tint) or tint)
        if not glow then obj.Material=Enum.Material.SmoothPlastic end
        if shape==Enum.PartType.Ball then
            K.new(obj,"SpecialMesh",{MeshType=Enum.MeshType.Sphere})
        elseif shape then obj.Shape=shape end
        obj.CFrame=cf
        return obj
    end
    local function disk(parent,cf,s,height,tint,glow)
        return piece(parent,cf*A(0,0,pi/2),V(height,s,s),tint,Enum.PartType.Cylinder,glow)
    end
    local function beam(obj,p,q)
        obj.Size=V(obj.Size.X,obj.Size.Y,(q-p).Magnitude)
        obj.CFrame=F((p+q)/2,q)
    end
    local function rig(parent,name)
        return K.new(parent,"Model",{Name=name,WorldPivot=F()})
    end
    local function sound(parent,file,vol,pitch)
        return K.new(parent,"Sound",{SoundId="rbxasset://sounds/"..file,Volume=vol,PlaybackSpeed=pitch})
    end
    local function play(s)
        s.TimePosition=0 s:Play()
    end
    local ball=Enum.PartType.Ball
    local function pond(s,base,g)
        local pool=base*F(0,0,-12)
        disk(g,pool*F(0,.26,0),34,.18,"185E86")
        disk(g,pool*F(0,.36,0),33,.11,"3ACDCF")
        disk(g,pool*F(0,.43,0),29,.06,"19A5C4")
        disk(g,pool*F(0,.48,0),20,.05,"207EA9")
        for i=1,27 do
            if i==13 or i==14 then continue end
            local p=pool*A(0,2*pi*i/27,0)*F(0,.46,-16.6)
            piece(g,p,V(5.1,1+(i%3)*.48,2.8),i%2==1 and "548598" or "37627E",ball)
            if i%3==0 then
                local lily=p*F(0,.19,4)
                disk(g,lily,3.7,.17,"74D97C")
                for j=1,6 do
                    piece(g,lily*A(0,j*pi/3,0)*F(0,.45,.6)*A(-.46,0,0),V(.8,.46,1.46),"FF9FCF",ball)
                end
                piece(g,lily*F(0,.74,0),V(.8,.65,.8),gold,ball,true)
            end
        end
        for i=0,6 do
            piece(g,base*F(0,.51,-2.4+i*1.52),V(7,.26,1.47),i%2==0 and "BC7147" or "D98F51")
        end
        for _,side in ipairs({-1,1}) do
            for j=0,1 do
                local post=base*F(side*3.5,.99,-2+j*8.6)
                disk(g,post,.72,1.96,"703C38")
                disk(g,post*F(0,.43,0),.76,.26,"FFE88C")
                disk(g,post*F(0,1.35,0),.8,.9,"FFB036",true)
                disk(g,post*F(0,1.86,0),1,.2,"442F49")
            end
        end
        local school={}
        for i,def in ipairs(R.fish) do
            local fish=rig(g,def[1])
            local tint=def[2]
            piece(fish,F(),V(1.68,1.22,3.48),cream,ball)
            piece(fish,F(0,.28,-.7),V(1.46,1,1.64),tint,ball)
            piece(fish,F(.17,.27,.68),V(1.13,.96,1.46),tint,ball)
            for _,side in ipairs({1,-1}) do
                piece(fish,F(side*.5,0,1.91)*A(0,side*.58,0),V(.76,.29,1.9),tint,ball)
                piece(fish,F(side*.92,0,.14)*A(.1,side*.65,0),V(.64,.25,1.39),tint,ball)
                piece(fish,F(side*.55,.4,-1),V(.32,.32,.32),"192037",ball)
                piece(fish,F(side*.58,.5,-1.09),V(.11,.11,.11),cream,ball,true)
            end
            school[i]=fish
        end
        local rod=piece(g,base,V(.12,.12,1),"682E31")
        local wire=part(g,V(.045,.045,1),cream,.13)
        local bob=piece(g,base,V(.68,.88,.68),"F43B5A",ball)
        local cap=disk(g,base,.7,.17,cream,true)
        local splash=sound(g,"impact_water.mp3",.23,1.15)
        local target
        function s.event(kind,prior,t)
            if kind=="reel" or kind=="victory" then
                s.jump=t s.koi=prior.fish play(splash)
                if target and not s.reduced then burst(target,mint,16,t) end
            end
        end
        function s.frame(a,t,root)
            local bobPos=base.Position+V(1,.9+.16*math.sin(t*6),-8)
            target=bobPos
            local tip=base.Position+V(1.88,6,-2)
            local hand=root and (root.CFrame*F(1.15,.1,-.52)).Position or base.Position+V(1,3,4)
            beam(rod,hand,tip) beam(wire,tip,bobPos)
            bob.Position=bobPos cap.Position=bobPos
            rod.Transparency=a and 0 or 1 wire.Transparency=a and .13 or 1
            for i,fish in ipairs(school) do
                local angle=t*(.6-i*.06)+i*2
                local radius=4.5+1.75*i
                local cf=pool*A(0,angle,0)*F(radius,.88,0)
                if s.jump and s.koi==i and t-s.jump<.8 and not s.reduced then
                    local age=(t-s.jump)/.8
                    cf=F(bobPos+V((age-.5)*5,16*age*(1-age),0))*A(0,-pi/2,0)*A(1.1-2.2*age,0,0)
                elseif a and i==a.fish then
                    cf=F(bobPos)*A(0,-t*1.3,0)*F(2,.05,0)*A(0,pi,0)
                end
                fish:PivotTo(cf*A(0,.11*math.sin(t*5+i),0))
            end
        end
    end
    local function arena(s,base,g)
        local rock="302339"
        local lava="FF5827"
        local pit=base*F(0,.41,-15)
        disk(g,pit,31,.3,rock)
        disk(g,pit*F(0,.18,0),29,.16,lava,true)
        disk(g,pit*F(0,.3,0),24,.15,"9A3227")
        for i=1,19 do
            if i>=8 and i<=12 then continue end
            local angle=i*2*pi/20
            local cf=pit*A(0,angle,0)*F(0,0,-14)
            local h=3+math.sin(i*17)*2.1
            piece(g,cf*A(.18,0,0),V(4.2,h*2,4),rock)
            piece(g,cf*A(.18,0,0)*F(0,h-.44,0),V(4.24,.24,4.04),lava,nil,true)
        end
        local body=rig(g,"Magma titan")
        piece(body,F(0,-2,0),V(7,6,5),"453246")
        piece(body,F(0,-2,2.6)*A(0,0,pi/4),V(3.2,3.2,.48),lava,nil,true)
        piece(body,F(0,-2,2.92)*A(0,0,pi/4),V(2.1,2.1,.32),"FFE764",nil,true)
        piece(body,F(0,2,0),V(6,4.5,5),rock)
        piece(body,F(0,.7,2.51),V(2.4,.19,.16),lava,nil,true)
        local fists,tiles={},{}
        for _,side in ipairs({-1,1}) do
            piece(body,F(side*1.38,2,2.54)*A(0,0,side*.32),V(1.86,.55,.38),"FFF160",nil,true)
            piece(body,F(side*1.45,2.62,2.55)*A(0,0,side*.32),V(2.55,.69,.74),"674153")
            piece(body,F(side*3.3,4,0)*A(0,0,-side*.8),V(1.54,3.7,1.65),"D2542F")
            piece(body,F(side*4.42,5.96,0)*A(0,0,-side*.22),V(1,2.71,1.17),gold,nil,true)
            piece(body,F(side*4.75,-.94,0)*A(0,0,-side*.27),V(3.75,4.53,5.2),rock)
            for j=0,2 do
                piece(body,F(side*4.87,-.14-j*.71,2.6)*A(0,0,-side*.27),V(2.7,.3,.16),lava,nil,true)
            end
            local fist=rig(g,"Gauntlet")
            piece(fist,F(),V(4.1,4,4.1),rock)
            piece(fist,F(0,.95,0),V(4.21,.42,4.23),lava,nil,true)
            for j=-1,1 do piece(fist,F(j*1.34,-.65,2.23),V(1.21,2.2,1),"684259") end
            fists[side]=fist
        end
        if not s.reduced then dust(body:FindFirstChildOfClass("Part"),gold,23,.75,9,2) end
        for lane=-1,1 do
            local spot=base*F(10*lane,.51,4)
            local edge=piece(g,spot,V(9.73,.19,12),lava,nil,true)
            local floor=piece(g,spot*F(0,.12,0),V(9,.12,11.32),rock)
            local pillar=piece(g,spot*F(0,2,0),V(9.5,4,12),mint,nil,true)
            local glyph=piece(g,spot*F(0,.23,-3.4)*A(0,pi/4,0),V(2.65,.08,2.65),gold,nil,true)
            tiles[lane]={edge,floor,pillar,glyph}
        end
        local bolt=part(g,V(.44,.44,1),mint,1)
        local boom=sound(g,"impact_explosion_03.mp3",.12,.91)
        local strike=sound(g,"action_jump.mp3",.24,1.5)
        function s.event(kind,prior,t)
            if kind=="strike" or kind=="victory" then
                s.bolt=t play(strike)
                if not s.reduced then burst(base.Position+V(0,7,-12),gold,20,t) end
            elseif kind=="slam" then
                s.slam=t s.safe=prior.lane play(boom)
                if not s.reduced then
                    for lane=-1,1 do
                        if lane~=prior.lane then burst(base.Position+V(lane*10,1,4),rose,12,t) end
                    end
                end
            end
        end
        function s.frame(a,t,root)
            local remaining=a and a.slam-t or 10
            local lift=math.clamp(1-remaining,0,1)
            local smash=math.clamp(1-(t-(s.slam or 0))/.38,0,1)
            local recoil=math.clamp(1-(t-(s.bolt or 0))/.32,0,1)
            local height=9+(s.reduced and 0 or .53*math.sin(t*2)+recoil-1.5*smash)
            body:PivotTo(base*F(0,height,-15)*A(-recoil*.23,0,0))
            for side,fist in pairs(fists) do
                local x=side*7.5
                if smash>0 and s.safe==side then x=0 end
                fist:PivotTo(base*F(x,height-3+lift*7-smash*2.4,-9+smash*12)*A(.12+lift*.35,0,-side*.15))
            end
            for lane,tile in pairs(tiles) do
                local safe=a and lane==a.lane
                local hit=smash>0 and lane~=s.safe
                tile[1].Color=safe and mint or rose
                tile[2].Color=safe and C("088F85") or C("762435")
                tile[3].Color=hit and gold or safe and mint or rose
                tile[3].Transparency=hit and .55 or safe and .88 or .96-.28*lift
                tile[4].Color=safe and cream or rose
            end
            if recoil>0 and root then
                beam(bolt,root.Position,base.Position+V(0,height-2,-12))
                bolt.Transparency=1-recoil
            else bolt.Transparency=1 end
        end
    end
    local function chimes(s,base,g)
        local shrine=base*F(0,.42,-9)
        disk(g,shrine,35,.2,"403376")
        disk(g,shrine*F(0,.14,0),32,.1,"5A5FB8")
        local bells={}
        for i,tint in ipairs(R.notes) do
            local cf=shrine*F((i-2.5)*7,0,math.abs(i-2.5)*2)
            disk(g,cf*F(0,.5,0),5.1,.8,"23204D")
            local light=disk(g,cf*F(0,1,0),4.26,.19,tint,true)
            local prism=rig(g,"Chime "..i)
            local crystal=piece(prism,F()*A(0,0,pi/4),V(2.95,2.95,2.95),tint)
            piece(prism,F()*A(0,0,pi/4),V(2.31,2.31,3.02),cream,nil,true)
            for _,k in ipairs({1,-1}) do
                piece(prism,F(0,2*k,0)*A(0,0,pi/4),V(1.55,1.55,1.55),tint,nil,true)
            end
            if not s.reduced then dust(light,C(tint),7,.35,3,2) end
            local badge=piece(g,cf*F(0,4.7,2.3),V(2.3,2.3,.13),"211F43")
            local number=signFace(badge,92,92)
            K.write(number,"Pitch",0,0,92,92,tostring(i),72,C(tint),Enum.TextXAlignment.Center)
            local column=piece(g,cf*F(0,6,0),V(4,12,4),tint,nil,true)
            column.Transparency=1
            local ping=sound(g,"volume_slider.ogg",.35,({.8,1,1.2,1.6})[i])
            bells[i]={pivot=cf,rig=prism,badge=badge,beam=column,crystal=crystal,sound=ping}
        end
        local stars={}
        for i=1,36 do
            local a=i*pi/18
            local cf=shrine*F(0,9,-10)*A(0,0,a)*F(0,9,0)
            piece(g,cf,V(1.65,.17,.18),"99D7FF",nil,true)
            if i%3==0 then piece(g,cf*A(0,0,pi/4),V(.88,.88,.88),gold,nil,true) end
            local p=piece(g,shrine,V(1.82,7,.13),i%2==0 and "8C71FF" or "97FBFF",nil,true)
            p.Transparency=.74 stars[i]=p
        end
        function s.event(kind,prior,t,id)
            if kind=="note" or kind=="victory" then
                s.echo=id
                if kind=="victory" then s.echo=prior.notes[#prior.notes] end
                s.untilTime=t+.27
            end
        end
        function s.frame(a,t)
            local lit=a and R.chime(a,t)
            if t<(s.untilTime or 0) then lit=s.echo end
            for i,b in ipairs(bells) do
                local high=lit==i
                if high and s.lit~=i then
                    play(b.sound)
                    if not s.reduced then burst(b.pivot.Position+V(0,5,0),C(R.notes[i]),12,t) end
                end
                b.crystal.Material=high and Enum.Material.Neon or Enum.Material.SmoothPlastic
                b.beam.Transparency=high and .51 or 1
                local bob=s.reduced and 0 or math.sin(2*t+i)*.46
                local center=b.pivot*F(0,(high and 7 or 4.7)+bob,0)
                b.rig:PivotTo(center*A(0,s.reduced and 0 or t*.85,0))
                b.badge.CFrame=center*F(0,0,2.3)
            end
            s.lit=lit
            if not s.reduced or not s.drawn then
                for i,p in ipairs(stars) do
                    p.CFrame=shrine*F((i-18.5)*1.8,13+math.sin(t+i*.25)*3,-20+math.cos(i*.5+t)*4)*A(0,0,.3)
                end
                s.drawn=true
            end
        end
    end
    -- The six per-player perches mirror the server's collection, including old saves.
    local function garden(s,g)
        local area=group("Pet Garden")
        area.Parent=g
        local ring=F(0,.31,R.plotZ)
        disk(area,ring,9.5,.21,"FFF377",true)
        disk(area,ring*F(0,.14,0),8.55,.12,"218271")
        for j=1,16 do
            piece(area,ring*A(0,j*pi/8,0)*F(0,.25,4),V(.53,.09,.21),gold,nil,true)
        end
        local egg=Art.Egg2:Clone()
        egg.Parent=area egg:ScaleTo(.88)
        local stand=F(7,.7,R.plotZ-.5)
        disk(area,stand,4.4,1.22,"492B61")
        local host=disk(area,stand*F(0,.72,0),4.1,.24,"FA8EFF",true)
        local prompt=K.new(host,"ProximityPrompt",{Name="Hatchery",ActionText="Open eggs",ObjectText="Hatchery",
            RequiresLineOfSight=false,MaxActivationDistance=10,UIOffset=Vector2.new(0,-30)})
        prompt.Triggered:Connect(function() if M.station then M.station("Pets") end end)
        local sign=piece(area,F(0,6.45,28.5),V(17,3,.56),"33285B")
        local face=signFace(sign,640,110)
        face.Face=Enum.NormalId.Front
        local text=K.write(face,"Harvest",6,0,628,110,"",46,mint,Enum.TextXAlignment.Center)
        for _,side in ipairs({1,-1}) do
            piece(area,F(side*8,3.35,28.9),V(.43,6.45,.48),"593E75")
            piece(area,F(side*8.2,6.45,28)*A(0,0,.785),V(1.2,1.2,.35),gold,nil,true)
        end
        local stands={}
        for i,def in ipairs(R.Eggs) do
            local x=(3.5-i)*4.24
            local cf=F(x,.79,26-math.abs(x)*.38)*A(0,pi+x*.025,0)
            disk(area,cf,4.1,1.14,"372F5B")
            disk(area,cf*F(0,.57,0),3.84,.22,def[8],true)
            local drop=piece(area,cf,V(.43,.52,.43),gold,ball,true)
            stands[i]={at=cf,drop=drop}
        end
        function s.grow(d,t,root,busy)
            prompt.Enabled=not busy and not d.encounter
            if not root or (root.Position-ring.Position).Magnitude>55 then return end
            text.Text="PET GARDEN   •   +"..R.nectarRate(d).." / 12s"
            local time=d.reduced and 0 or t
            egg:PivotTo(stand*F(0,2.85+.19*math.sin(time*2),0)*A(0,time,0))
            for i,v in ipairs(stands) do
                local lv=d.pets[i]
                local form=R.bestForm(d,i)
                if v.lv~=lv or v.form~=form or v.paint~=d.coat then
                    if v.model then v.model:Destroy() end
                    v.lv=lv v.form=form v.paint=d.coat
                    v.model=lv>0 and K.companion(i,form,d.coat) or Art["Egg"..i]:Clone()
                    v.model:ScaleTo(lv>0 and (.78+R.fusion(lv)*.095) or .54)
                    v.model.Parent=area
                end
                v.model:PivotTo(v.at*F(0,2.43+.24*math.sin(time*2+i),0)*A(0,.27*math.sin(time+i),0))
                local age=(time*.38+i*.16)%1
                v.drop.Transparency=(lv==0 or d.reduced) and 1 or age^.6
                v.drop.Position=v.at.Position+V(0,2+age*2+3*math.sin(age*pi),-age*2)
            end
        end
    end
    local builders={pond,arena,chimes}
    function M.island(d,t,root,center,busy)
        local w=R.feature(d) and d.world
        if stage and (stage.world~=w or d.reduced~=stage.reduced) then
            stage.group:Destroy()
            for p,alpha in pairs(stage.hidden) do p.LocalTransparencyModifier=alpha end
            stage=nil
        end
        if not w or not islands[w] then return end
        if not stage then
            local g=group(R.activities[w])
            stage={world=w,reduced=d.reduced,group=g,hidden={}}
            local old=islands[w][1]:FindFirstChild("Orrery")
            if old then
                for _,p in ipairs(old:GetDescendants()) do
                    if p:IsA("BasePart") then
                        stage.hidden[p]=p.LocalTransparencyModifier p.LocalTransparencyModifier=1
                    end
                end
            end
            builders[w](stage,F(center),g)
            if w==1 then garden(stage,g) end
            g.Parent=folder
        end
        stage.frame(d.encounter,t,root)
        if stage.grow then stage.grow(d,t,root,busy) end
    end
    local pop=sound(folder,"volume_slider.ogg",.17,1.45)
    function M.reward(kind)
        local pitch=kind=="sale" and 1.34 or kind=="bank" and 1.14 or kind=="hatched" and 1.53 or kind=="coat" and 1.74
        if pitch then
            pop.PlaybackSpeed=pitch play(pop)
        end
    end
end
local targetCamera,stageCamera,previousCameraType
local function takeCamera(camera)
    if camera==stageCamera then return end
    stageCamera=camera
    previousCameraType=camera.CameraType
    camera.CameraType=Enum.CameraType.Scriptable
end
local function releaseCamera()
    if not stageCamera then return end
    local last=stageCamera.CFrame
    stageCamera.CameraType=previousCameraType
    stageCamera.CFrame=last
    stageCamera=nil
end
local lastD
function M.update(d,kind,msg,n,list,t)
    M.reward(kind)
    if stage and lastD and lastD.encounter then
        stage.event(kind,lastD.encounter,t,n)
        if kind=="victory" and not d.reduced then
            local root=hrp(Local)
            if root then burst(root.Position,gold,18,t) end
        end
    end
    if list or not lastD or lastD.world~=d.world then
        cool={}
        for _,pair in ipairs(list or {}) do cool[pair[1]]=pair[2] end
    end
    if kind=="gem" or kind=="upgrade" or kind=="gear" or kind=="hatched" or kind=="train" or kind=="milestone" or kind=="paid" then
        local root=hrp(Local)
        if root and not d.reduced then burst(root.Position,kind=="gem" and C("FF67DF") or gold,kind=="train" and 6 or 19,t) end
    elseif kind=="node" then
        cool[msg]=n[2]
        if not d.reduced then burst(nodes[msg].offset+V((d.world-1)*500,2,0),msg>12 and gold or mint,8,t) end
    elseif kind=="bank" or kind=="jump" or kind=="gate" then
        local root=hrp(Local)
        if root and not d.reduced then burst(root.Position,kind=="bank" and gold or mint,16,t) end
    end
    if not lastD or lastD.world~=d.world or lastD.reduced~=d.reduced then
        for _,v in ipairs(Light:GetChildren()) do
            if v:IsA("SunRaysEffect") or v:IsA("BloomEffect") then v.Enabled=not d.reduced end
            if v:IsA("ColorCorrectionEffect") then
                v.TintColor=C(({"F3FFFA","FFE3CC","E7E9FF"})[d.world])
            end
            if v:IsA("Atmosphere") then
                v.Color=C(({"BBE5FA","FFD7B6","C6D8FF"})[d.world])
                v.Decay=C(({"6785AF","B46265","937BBB"})[d.world])
            end
        end
    end
    if kind=="warp" or not lastD then
        targetCamera=t+2
        if pets[Local] then pets[Local].trail:Clear() end
        boss.trail:Clear()
    end
    lastD=d
end
local elapsed,slow,flap=0,0,0
function M.frame(d,t,dt,ending,busy)
    local root=hrp(Local)
    local center=V((d.world-1)*500,0,0)
    if d.port then center=V(0,0,R.PortZ) end
    sky(d,t)
    if stageCamera and (not root or not (d.encounter or (d.garden and targetCamera))) then releaseCamera() end
    if targetCamera and root then
        local goal=d.trial and gate(d.world,1,d.trial.day,t) or center+V(0,0,d.port and 21 or 4)
        local forward=d.trial and (gate(d.world,2,d.trial.day,t)-goal).Unit or V(0,0,-1)
        if d.garden then goal=V(0,0,R.plotZ) forward=V(0,0,1) end
        if d.run then goal=R.platform(d.run.id,0)+V(0,0,d.run.id==6 and 24 or 0) end
        local cam=workspace.CurrentCamera
        if cam and (root.Position-goal).Magnitude<7 then
            local high=d.run and d.run.id<=3
            if d.garden then
                takeCamera(cam)
                cam.Focus=F(root.Position)
                cam.CFrame=F(goal-forward*13+V(0,10.5,0),goal+forward*9+V(0,5,0))
            else
                cam.CFrame=F(goal-forward*13+V(0,high and 10 or 7.6,0),goal+forward*10+V(0,high and .8 or 2.4,0))
            end
            if t>targetCamera-1.84 then targetCamera=nil end
        elseif t>targetCamera then targetCamera=nil end
    end
    if d.encounter and root and workspace.CurrentCamera then
        local camera=workspace.CurrentCamera
        takeCamera(camera)
        camera.Focus=F(center+V(0,4,-7))
        local aspect=camera.ViewportSize.X/math.max(1,camera.ViewportSize.Y)
        local wide=math.max(1,1.48/aspect)
        local eye=({V(-6,11,14),V(0,11,22),V(0,8,17)})[d.world]
        local target=({V(0,1,-5),V(0,4,-7),V(0,4,-6)})[d.world]
        camera.CFrame=F(center+target+(eye-target)*wide,center+target)
    end
    -- Animate the stars of the scene independently from the slower environment and remote companions.
    flap=flap+dt
    if flap>=(d.reduced and .048 or .015) then
        if root then outfit(Local,root,d,t,flap) end
        if root and not d.hidePets and not d.encounter then animatePet(Local,root,t,flap,d)
        elseif pets[Local] then setVisible(pets[Local].rig,false) end
        if not d.encounter and not d.run and not d.port and t<ending then
            local a=(t*.32)%(2*pi)
            local cf=F(center+V(0,24+math.sin(t*.9)*3,0))*A(0,a,0)*F(0,0,33)*A(0,-pi/2,.15)
            pose(boss,cf,t*1.92,d.reduced and 0 or d.world,d.reduced)
        else setVisible(boss.rig,false) end
        flap=0
    end
    elapsed=elapsed+dt slow=slow+dt
    if elapsed<(d.reduced and .048 or .022) then return end
    elapsed=0
    renderGrowth(d,t,root,busy)
    local training=d.lesson==3 and d.practiceAt~=nil
    adventures(d,t)
    M.island(d,t,root,center,busy)
    if d.run and d.run.id==6 then
        local _,radius=R.arenaWave(t-d.run.start)
        wave(R.platform(6,0),radius,t,true)
    else
        wave(center,training and R.practice(d,t) or R.radius(t,d.world),t,not R.feature(d) and not d.port and not d.run and not d.trial and (not d.lesson or training))
    end
    local nearest,nearDist=nil,math.huge
    for i,a in ipairs(nodes) do
        local vis=not R.feature(d) and not d.run and not d.port and not d.trial and (not d.lesson or d.lesson==1) and (cool[i] or 0)<=t
        local pos=center+a.offset
        if vis then
            local dist=root and (root.Position-pos).Magnitude or 999
            if dist<nearDist then nearest=pos nearDist=dist end
            if not a.obj.Parent or (not d.reduced and (dist<43 or slow>.096)) then
                a.obj:PivotTo(F(pos+V(0,2.69+.31*math.sin(t*2+i),0))*A(0,(t*1.06+i)%(pi*2),0))
            end
        end
        setVisible(a.obj,vis)
    end
    -- The spawn camera looks along -Z. Aim at the crystal in the opening shot.
    if root and (root.Position-center).Magnitude<10.7 and (cool[10] or 0)<=t then
        nearest=center+nodes[10].offset
    end
    local objective=d.trial and gate(d.world,d.trial.next,d.trial.day,t) or d.bag>0 and center or nearest
    local teaching=d.lesson and not busy and not training and d.lesson<4
    if d.lesson==3 then
        local delta=root and root.Position-center or V(0,0,-1)
        local flat=V(delta.X,0,delta.Z)
        local dir=flat.Magnitude<10.5 and V(0,0,-1) or flat.Unit
        if training then objective=nil else objective=center+dir*21 end
    end
    if d.port or d.run or d.encounter then objective=nil end
    M.target=objective
    path(root,objective,t,teaching and d.lesson or (not busy and not d.lesson and d.bag>0 and d.total<12 and not d.hideGuide and 2),d.reduced)
    setVisible(marker,not busy and objective and (teaching or d.trial or (not d.hideGuide and d.bag>0)))
    if marker.Parent then
        local h=teaching and 5.2 or 6.55
        marker.Position=objective+V(0,h+(d.reduced and 0 or math.sin(t*3)*.31),0)
        label.Text=d.trial and "GATE  "..(d.trial.next-1).." / 8" or d.lesson==1 and "COLLECT" or d.lesson==3 and "STAND HERE" or "VAULT"
        label.TextColor3=cream
    end
    particles(t)
    mapEffects(d,t,root,center,busy)
    if slow>.096 then
        races(d,t,busy or d.port)
        for i,pair in pairs(islands) do
            local parent=not d.run and not d.port and i==d.world and pair[1] or nil
            if pair[2].Parent~=parent then pair[2].Parent=parent end
        end
        for _,p in ipairs(P:GetPlayers()) do
            if p~=Local then
                local other=hrp(p)
                if root and other and (root.Position-other.Position).Magnitude<60 then
                    outfit(p,other,d,t,slow)
                elseif skins[p] then removeLook(p) end
                rankTag(p,other,not d.encounter and not d.lesson and not busy and not d.noTags and root and other and (root.Position-other.Position).Magnitude<46)
                if not d.reduced and not d.hidePets and root and other and (root.Position-other.Position).Magnitude<55 then
                    animatePet(p,other,t,slow,d)
                elseif pets[p] then setVisible(pets[p].rig,false) end
            end
        end
        slow=0
    end
end
return M
