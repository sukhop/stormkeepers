-- Client-only geometry, animation and navigation. All gameplay checks run in Keeper.
local P=game:GetService("Players")
local Local=P.LocalPlayer
local S=game:GetService("ReplicatedStorage")
local K=require(S:WaitForChild("Skin"))
local Art=S:WaitForChild("Art")
local Light=game:GetService("Lighting")
local R=require(S:WaitForChild("Rules"))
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
local petals={}
for i=1,16 do
    local a=part(nil,V(.14,.08,.31),mint,.13)
    petals[i]={a=a,base=V(53*math.cos(i*2.4),0,53*math.sin(i*2.4))}
end
local function mapEffects(d,t,root,center,busy)
    for i,e in ipairs(signs) do
        local alive=e.id==(d.port and 0 or d.world) and not d.trial and not d.lesson and not busy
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
    local pack=localUser and d.pack or p:GetAttribute("PackTier") or 0
    local speed=localUser and d.speed or p:GetAttribute("ShoeTier") or 0
    local crest=localUser and d.crest or p:GetAttribute("CrestTier") or 0
    if d.hidePets then id=0 end
    local look=skins[p]
    if not look or look.root~=root or look.id~=id or look.lv~=level or look.pack~=pack or look.speed~=speed or look.crest~=crest then
        removeLook(p)
        look={items={},root=root,id=id,lv=level,pack=pack,speed=speed,crest=crest}
        skins[p]=look
        local function rig(name,scale)
            local m=Art[name]:Clone() m:ScaleTo(scale) m.Parent=folder
            table.insert(look.items,m)
            return m
        end
        if id~=0 then
            look.buddy=rig("Buddy"..id,.57+.036*level)
            local badge=Instance.new("BillboardGui")
            badge.Name="Pet level" badge.Size=UDim2.fromOffset(112,24) badge.MaxDistance=27
            badge.StudsOffset=V(0,1.22+.09*level,0)
            badge.LightInfluence=0 badge.Parent=look.buddy.PrimaryPart
            K.write(badge,"Tag",0,0,112,23,R.Eggs[id][1].."  Lv "..level,15,C(R.Eggs[id][8]),Enum.TextXAlignment.Center)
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
        look.tag.Enabled=localUser and not d.noTags and not d.lesson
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
        b.LightInfluence=0 b.StudsOffset=V(0,1,0) b.Parent=plate
        local face=K.plate(b,"Badge",5,4,118,39,i>=8 and "pink" or "blue")
        K.write(face,"Title",2,0,114,18,a[1],16,cream,Enum.TextXAlignment.Center)
        local sub=K.write(face,"Requirement",2,17,114,17,"",13,gold,Enum.TextXAlignment.Center)
        pedestals[i]={box=b,part=plate,face=face,sub=sub}
    end
    for _,o in ipairs(hub.Market:GetChildren()) do stationSign(o,0,o.Name) end
end
task.spawn(placeLabels)
local function renderGrowth(d,t,root,busy)
    for i,v in ipairs(gemstones) do
        local show=not d.port and not d.trial and not d.lesson and t>=d.gemTimes[(d.world-1)*7+i]
        if show and (not v.model.Parent or not d.reduced) then
            v.model:PivotTo(F(v.pos+V((d.world-1)*500,2.25+.35*math.sin(t*2+i),0))*A(0,t*1.8,.11))
        end
        setVisible(v.model,show)
    end
    for i,e in ipairs(pedestals) do
        e.box.Enabled=d.port and not busy and root~=nil and (root.Position-e.part.Position).Magnitude<30
        if e.box.Enabled then
            local rank,mult,rate,ok,paid=R.tier(d,i)
            local caption=string.format("R%d  •  %gx",rank,mult)..(paid and "  Pass" or "")
            if e.sub.Text~=caption or e.active~=ok then
                e.active=ok e.sub.Text=caption
                K.color(e.face,ok and "lime" or paid and "pink" or "stone")
            end
        end
    end
end


local targetCamera
local lastD
function M.update(d,kind,msg,n,list,t)
    if list or not lastD or lastD.world~=d.world then
        cool={}
        for _,pair in ipairs(list or {}) do cool[pair[1]]=pair[2] end
    end
    if kind=="gem" or kind=="upgrade" or kind=="gear" or kind=="hatched" or kind=="train" or kind=="milestone" then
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
    if targetCamera and root then
        local goal=d.trial and gate(d.world,1,d.trial.day,t) or center+V(0,0,d.port and 21 or 4)
        local forward=d.trial and (gate(d.world,2,d.trial.day,t)-goal).Unit or V(0,0,-1)
        local cam=workspace.CurrentCamera
        if cam and (root.Position-goal).Magnitude<7 then
            cam.CFrame=F(goal-forward*13+V(0,7.6,0),goal+forward*10+V(0,2.4,0))
            targetCamera=nil
        elseif t>targetCamera then targetCamera=nil end
    end
    -- Animate the stars of the scene independently from the slower environment and remote companions.
    flap=flap+dt
    if flap>=(d.reduced and .048 or .015) then
        if root then outfit(Local,root,d,t,flap) end
        if root and not d.hidePets then animatePet(Local,root,t,flap,d)
        elseif pets[Local] then setVisible(pets[Local].rig,false) end
        if not d.port and t<ending then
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
    wave(center,training and R.practice(d,t) or R.radius(t,d.world),t,not d.port and not d.trial and (not d.lesson or training))
    local nearest,nearDist=nil,math.huge
    for i,a in ipairs(nodes) do
        local vis=not d.port and not d.trial and (not d.lesson or d.lesson==1) and (cool[i] or 0)<=t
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
    if d.port then objective=nil end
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
            local parent=not d.port and i==d.world and pair[1] or nil
            if pair[2].Parent~=parent then pair[2].Parent=parent end
        end
        for _,p in ipairs(P:GetPlayers()) do
            if p~=Local then
                local other=hrp(p)
                if root and other and (root.Position-other.Position).Magnitude<60 then
                    outfit(p,other,d,t,slow)
                elseif skins[p] then removeLook(p) end
                rankTag(p,other,not d.lesson and not busy and not d.noTags and root and other and (root.Position-other.Position).Magnitude<46)
                if not d.reduced and not d.hidePets and root and other and (root.Position-other.Position).Magnitude<55 then
                    animatePet(p,other,t,slow,d)
                elseif pets[p] then setVisible(pets[p].rig,false) end
            end
        end
        slow=0
    end
end
return M
