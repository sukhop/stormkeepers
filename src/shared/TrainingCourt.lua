-- Visuals only. The server sets TrainingPad after checking the player's position and unlocks.
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Rules=require(script.Parent:WaitForChild("Rules"))
local V,F,A,C=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromHex
local pi=math.pi
local navy,pearl,steel=C("202042"),C("E9F5FF"),C("7C88B6")
local neon=Enum.Material.Neon
local Court={}
local pads,athletes={},{}
local court=Instance.new("Folder")
court.Name="Skyport • Power training"

local function block(model,name,size,cf,color,shape,material)
    local p=Instance.new("Part")
    p.Name=name p.Size=size p.CFrame=cf p.Color=color p.Material=material or Enum.Material.SmoothPlastic
    p.Shape=shape or Enum.PartType.Block
    p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Anchored=true p.CastShadow=false
    p.Parent=model
    return p
end
local function disc(model,x,y,z,w,r,color,material)
    return block(model,"Plate",V(w,r,r),F(x,y,z),color,Enum.PartType.Cylinder,material)
end
local function style(index)
    if index==10 then return 2 end
    return (index-1)%3
end
local function gauntlet(tint,kind)
    local m=Instance.new("Model")
    m.Name=kind==1 and "Storm fist" or "Spirit flame"
    if kind==1 then
        block(m,"Mitten",V(1.09,1.16,1.22),F(),tint,Enum.PartType.Ball)
        block(m,"Cuff",V(.85,.34,.86),F(0,.38,0),navy)
        block(m,"Rune",V(.55,.55,.16),F(0,0,.56)*A(0,0,pi/4),pearl,nil,neon)
    else
        block(m,"Core",V(.77,.77,.77),F(),pearl,Enum.PartType.Ball,neon)
        block(m,"Aura",V(1.16,1.16,1.16),F(),tint,Enum.PartType.Ball,neon).Transparency=.47
        for j=1,5 do
            block(m,"Flame",V(.23,.86,.21),A(0,j*2*pi/5,0)*F(0,.31,.48)*A(-.32,0,0),tint,Enum.PartType.Ball,neon)
        end
    end
    m.WorldPivot=F()
    return m
end
local function weights(tint,small)
    local bar=Instance.new("Model")
    bar.Name=small and "Dumbbell" or "Barbell"
    local span=small and .54 or 2.12
    local size=small and .88 or 1.76
    disc(bar,0,0,0,span*2+1.23,.19,pearl,Enum.Material.Metal)
    for _,side in ipairs({-1,1}) do
        disc(bar,span*side,0,0,.33,size,navy)
        disc(bar,(span+.19)*side,0,0,.1,size*.92,tint,neon)
        disc(bar,(span+.36)*side,0,0,.25,size*.78,navy)
        disc(bar,(span+.5)*side,0,0,.08,size*.48,tint)
        if not small then
            block(bar,"Glove",V(.64,.62,.68),F(side*1.39,0,0),pearl,Enum.PartType.Ball)
        end
    end
    bar.WorldPivot=F()
    return bar
end

-- Each little lifting coach has two independently moving assemblies and telescoping arms.
local function coach(tint,elite)
    local rig=Instance.new("Model")
    rig.Name="Coach"
    block(rig,"Shell",V(2.28,1.57,1.61),F(0,1.14,0),pearl)
    block(rig,"Visor",V(2.01,1.15,.42),F(0,1.12,.69),navy)
    block(rig,"Band",V(2.42,.24,1.67),F(0,1.91,0),tint)
    block(rig,"Core",V(1.59,1.38,1.26),F(0,-.12,0),navy)
    block(rig,"Badge",V(.61,.61,.14),F(0,-.14,.67)*A(0,0,pi/4),tint,nil,neon)
    for _,s in ipairs({-1,1}) do
        block(rig,"Eyes",V(.24,.56,.1),F(s*.45,1.12,.9)*A(0,0,s*-.12),tint,nil,neon)
        disc(rig,s*1.22,1.15,0,.26,1.06,navy)
        disc(rig,s*1.38,1.15,0,.13,.74,tint,neon)
        block(rig,"Boot",V(.82,.45,1.25),F(.56*s,-.93,.15),tint)
        block(rig,"Sole",V(.85,.14,1.29),F(.56*s,-1.17,.15),navy)
        if elite then
            block(rig,"Crest",V(.3,.83,.56),F(s*.87,2.21,0)*A(0,0,-s*.51),C("FFCA3D"))
        end
    end
    rig.WorldPivot=F()
    return rig
end
local function makePad(i,tint)
    local x,z=Rules.track(i)
    local base=F(x,.67,z)
    local scene=Instance.new("Folder")
    scene.Name=Rules.Tracks[i][1]
    local idle=Instance.new("Folder")
    idle.Name="Demonstration"
    local kind=style(i)
    local bot,bar=coach(tint,i>=8),kind==0 and weights(tint,false)
    bot.Parent=idle
    if bar then bar.Parent=idle end
    local arms,ring,hands,swirls={},{},{},{}
    for j=1,2 do
        arms[j]=block(idle,"Arm",V(.43,1,.43),F(),steel)
        if kind>0 then
            hands[j]=gauntlet(tint,kind)
            hands[j].Parent=idle
        end
    end
    for j=1,18 do
        local angle=(j-1)*pi/9
        local p=block(scene,"Charge",V(1.1,.075,.19),base*A(0,-angle,0)*F(0,0,3.77),tint,nil,neon)
        p.Transparency=.48 ring[j]=p
    end
    local ember=block(scene,"Updraft",V(5.6,.1,5.6),base,tint)
    ember.Transparency=1
    local sparks=Instance.new("ParticleEmitter")
    sparks.Texture="rbxasset://textures/particles/sparkles_main.dds"
    sparks.Color=ColorSequence.new(tint,pearl)
    sparks.LightEmission=.65 sparks.LightInfluence=0
    sparks.Lifetime=NumberRange.new(.7,1.5) sparks.Speed=NumberRange.new(1.6,3.9)
    sparks.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.28,.5),NumberSequenceKeypoint.new(1,0)})
    sparks.Rotation=NumberRange.new(0,180) sparks.RotSpeed=NumberRange.new(-65,65)
    sparks.Enabled=false sparks.Parent=ember
    for j=1,(i>=8 and 12 or 6) do
        swirls[j]=block(scene,"Rune",V(.28,.28,.1),base,j%2==0 and tint or pearl,nil,neon)
    end
    return {scene=scene,base=base,idle=idle,bot=bot,bar=bar,tint=tint,arms=arms,ring=ring,sparks=sparks,kind=kind,hands=hands,swirls=swirls}
end
local function demonstrate(e,rep)
    local body=e.base*F(0,1.42+.36*rep,-.65)
    local grip=body*F(0,2.46+1.2*rep,.47)
    e.bot:PivotTo(body)
    if e.bar then e.bar:PivotTo(grip) end
    for j,arm in ipairs(e.arms) do
        local x=j==1 and -1.39 or 1.39
        local a=(body*F(x,.01,.19)).Position
        local b=(grip*F(x,0,0)).Position
        if e.kind>0 then
            local swing=j==1 and rep or 1-rep
            local fist=e.kind==1 and body*F(x,.29+swing*.44,.86+swing^2*1.86) or body*F(x*(1-.55*rep),.52+2.4*rep,1.37)
            e.hands[j]:PivotTo(fist) b=fist.Position
        end
        arm.Size=V(.43,(b-a).Magnitude,.43)
        arm.CFrame=F((a+b)/2,b)*A(pi/2,0,0)
    end
end

local function removeLifter(player)
    local a=athletes[player]
    if not a then return end
    for _,side in ipairs(a.arms) do
        side.weight:Destroy()
        if side.previous and side.joint.Parent then side.joint.Transform=side.previous end
    end
    athletes[player]=nil
end
Players.PlayerRemoving:Connect(removeLifter)
local function lifter(player,character,index)
    local a=athletes[player]
    if a and a.character==character and a.index==index then return a end
    removeLifter(player)
    a={arms={},character=character,index=index}
    for _,name in ipairs({"Right","Left"}) do
        local hand=character:FindFirstChild(name.."Hand")
        local endPart=hand or character:FindFirstChild(name.." Arm")
        local joint=character:FindFirstChild(name.."Shoulder",true) or character:FindFirstChild(name.." Shoulder",true)
        if endPart and joint and (joint:IsA("Motor6D") or joint:IsA("AnimationConstraint")) then
            local kind=style(index)
            local bar=kind==0 and weights(pads[index].tint,true) or gauntlet(pads[index].tint,kind)
            bar.Parent=court
            table.insert(a.arms,{joint=joint,part=endPart,offset=hand and 0 or -.39*endPart.Size.Y,weight=bar})
        end
    end
    athletes[player]=a
    return a
end
-- One short pose per cast. Restore the animator and camera even on a respawn.
local casting
local function release()
    if not casting then return end
    local x=casting
    if x.joint and x.joint.Parent and x.pose then x.joint.Transform=x.pose end
    if x.camera.Parent then x.camera.FieldOfView=x.fov end
    x.folder:Destroy() casting=nil
end
local function animateCast(d,t,root)
    local player=Players.LocalPlayer
    local start=player:GetAttribute("CastTime") or -1
    local phase=(t-start)/.86
    if d.reduced or not root or d.port or d.run or phase<0 or phase>=1 then release() return end
    if not casting or casting.start~=start then
        release()
        local id=player:GetAttribute("Art") or 1
        local color=C(Rules.arts[id][5])
        local camera=workspace.CurrentCamera
        local rig=root.Parent
        local joint=rig:FindFirstChild("RightShoulder",true) or rig:FindFirstChild("Right Shoulder",true)
        local fx=Instance.new("Folder")
        fx.Name=Rules.arts[id][1] fx.Parent=workspace
        casting={start=start,id=id,camera=camera,fov=camera.FieldOfView,joint=joint,folder=fx,arcs={}}
        for j=1,42 do
            local p=block(fx,"Flash",V(.1,.1,.1),F(),j%3==0 and pearl or color,nil,neon)
            casting.arcs[j]=p
        end
    end
    local x=casting
    local scale=math.sin(pi*phase)
    x.camera.FieldOfView=x.fov+scale*(phase<.32 and -6 or 6-12*math.exp(-19*(phase-.32)))
    x.pitch=scale*2.4 x.swing=(phase-.4)*4*scale
    for j,p in ipairs(x.arcs) do
        local k=(j-1)%21/20
        local side=j<=21 and -1 or 1
        local a,r
        if x.id==1 then
            a=(k-.5)*2.9+pi
            r=2+phase*9
            p.CFrame=root.CFrame*A(0,0,side*.45)*A(0,a,0)*F(0,.28*side,r)
        elseif x.id==2 then
            a=side*(.45+1.88*k)
            r=scale*5+.5
            p.CFrame=root.CFrame*F(0,0,.9)*A(0,0,a)*F(0,r,0)*A(0,0,.48*side)
        else
            a=k*2*pi+phase*side*3
            r=2.2+phase*4
            p.CFrame=root.CFrame*A(0,0,side*.28)*A(0,a,0)*F(0,side*.3,r)
        end
        p.Size=V(r*(x.id==3 and .33 or .17),.06+scale*math.sin(pi*k)*.42,.1+scale*.13)
        p.Transparency=1-.93*scale
    end
end
-- Restore the animator's pose before the next frame, including on throttled rigs.
Run.PreAnimation:Connect(function()
    if casting and casting.pose and casting.joint.Parent then
        casting.joint.Transform=casting.pose casting.pose=nil
    end
    for _,a in pairs(athletes) do
        for _,side in ipairs(a.arms) do
            if side.previous and side.joint.Parent then side.joint.Transform=side.previous end
            side.previous=nil
        end
    end
end)
Run.PreSimulation:Connect(function()
    local x=casting
    if x and x.joint and x.joint.Parent then
        local basis=x.joint.C0.Rotation
        x.pose=x.joint.Transform
        x.joint.Transform=basis:Inverse()*A(x.pitch,x.swing,0)*basis*x.pose
    end
    for _,a in pairs(athletes) do
        for j,side in ipairs(a.arms) do
            local joint=side.joint
            if joint.Parent then
                local axis=joint.C0.Rotation
                side.previous=joint.Transform
                local lift=style(a.index)==1 and 1.41+(a.lift-1.47)*(j==1 and .51 or -.51) or a.lift
                joint.Transform=axis:Inverse()*A(lift,0,0)*axis*side.previous
            end
        end
    end
end)
local function renderPad(e,i,progress,standing,t,reduced)
    local active=progress~=nil
    if not e.scene.Parent then e.scene.Parent=court end
    if not active and not standing then
        if not reduced or not e.idle.Parent or not e.reduced then
            demonstrate(e,reduced and .6 or .5+.5*math.sin(t*3.15+i*1.83))
        end
        if not e.idle.Parent then e.idle.Parent=e.scene end
    elseif e.idle.Parent then
        e.idle.Parent=nil
    end
    if not reduced or not e.reduced then
        for j,p in ipairs(e.swirls) do
            local a=j*2*pi/#e.swirls
            local h=reduced and .19 or (active and 3.9 or .65)*(.5+.5*math.sin(a*3+t*3))
            p.CFrame=e.base*A(0,a+(reduced and 0 or t*.84),0)*F(0,.27+h,3.23)*A(0,0,pi/4)
            p.Transparency=active and .1 or .36
        end
    end
    local count=active and math.ceil(18*progress) or 0
    if count~=e.count or active~=e.active then
        for j,p in ipairs(e.ring) do
            p.Transparency=active and (j<=count and 0 or .75) or .48
            p.Color=active and j<=count and pearl or e.tint
        end
        if active and e.active and count<e.count and not reduced then e.sparks:Emit(24) end
        e.count=count
        e.sparks.Rate=active and 19 or 4
    end
    if e.reduced~=reduced then e.sparks.Enabled=not reduced end
    e.active=active e.reduced=reduced
end
function Court.frame(d,t,root)
    animateCast(d,t,root)
    if not d.port or not root then
        if court.Parent then
            court.Parent=nil
            for player in pairs(athletes) do removeLifter(player) end
        end
        return
    end
    if not court.Parent then
        court.Parent=workspace
        if #pads==0 then
            local mats=workspace.Skyport.Training
            for i=1,#Rules.Tracks do pads[i]=makePad(i,mats["Mat"..i].Stud.Color) end
        end
    end
    local occupied,standing={},{}
    for _,player in ipairs(Players:GetPlayers()) do
        local index=player:GetAttribute("TrainingPad")
        local char=player.Character
        local origin=char and char:FindFirstChild("HumanoidRootPart")
        if origin then
            local pad=Rules.atTrack(origin.Position)
            if pad then standing[pad]=true end
        end
        if pads[index] and origin then
            local progress=t%Rules.TrainingPeriod/Rules.TrainingPeriod
            if player==Players.LocalPlayer and d.nextTick then
                progress=math.clamp(1-(d.nextTick-t)/Rules.TrainingPeriod,0,1)
            end
            if not occupied[index] or player==Players.LocalPlayer then occupied[index]=progress end
            local a=lifter(player,char,index)
            a.lift=d.reduced and 1.28 or 1.47-.98*math.cos(progress*6*pi)
            for _,side in ipairs(a.arms) do
                side.weight:PivotTo(side.part.CFrame*F(0,side.offset,0))
            end
        else removeLifter(player) end
    end
    for i,e in ipairs(pads) do
        local far=(e.base.Position-root.Position).Magnitude>55
        renderPad(e,i,occupied[i],standing[i],t,d.reduced or far)
    end
end
return Court
