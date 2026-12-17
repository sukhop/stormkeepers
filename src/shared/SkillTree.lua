-- A single skill has five ranks. Each position here maps to an existing server-checked rank.
local S=game:GetService("ReplicatedStorage")
local Input=game:GetService("UserInputService")
local K=require(S:WaitForChild("Skin"))
local R=require(S:WaitForChild("Rules"))
local E=S:WaitForChild("Storm")
local U,V,C=UDim2.new,Vector2.new,Color3.fromHex
local mid=Enum.TextXAlignment.Center
local white,gold=C("FFFFFF"),C("FFE87D")
local Tree={}
local current
local colors={"47DFFF","FFB331","B983FF","FF669D","47E8AF","FE875B","FFE654","45EDDB","638FFF"}
local routes={
    {{-1,2},{-2,2},{-3,2},{-4,2},{-5,2}},
    {{0,2},{0,1},{0,0},{0,-1},{0,-2}},
    {{1,2},{2,2},{3,2},{4,2},{5,2}},
    {{-3,1},{-4,1},{-5,1},{-6,0},{-6,-1}},
    {{-2,1},{-2,0},{-3,-1},{-4,-1},{-5,-1}},
    {{-1,0},{-1,-1},{-2,-2},{-3,-2},{-4,-2}},
    {{1,0},{1,-1},{2,-2},{3,-2},{4,-2}},
    {{2,1},{2,0},{3,-1},{4,-1},{5,-1}},
    {{3,1},{4,1},{5,1},{6,0},{6,-1}},
}
local function pos(pt)
    return V(740+pt[1]*112,276+pt[2]*106)
end
local core=pos({0,3})
local function art(parent,name,id,size,z)
    return K.new(parent,"ImageLabel",{Name=name,BackgroundTransparency=1,Image="rbxassetid://"..id,
        AnchorPoint=V(.5,.5),Position=U(.5,0,.5,0),Size=U(0,size,0,size),ZIndex=z})
end
local function link(map,a,b)
    local delta=b-a
    local line=K.new(map,"Frame",{Name="Branch",Size=U(0,delta.Magnitude,0,8),AnchorPoint=V(.5,.5),
        Position=U(0,(a.X+b.X)/2,0,(a.Y+b.Y)/2),Rotation=math.deg(math.atan2(delta.Y,delta.X)),
        BorderSizePixel=0,ZIndex=2})
    K.stroke(line,2.6)
    return line
end
local function space(view,parent)
    local sky=K.new(parent,"ScreenGui",{Name="SkillSky",ResetOnSpawn=false,DisplayOrder=4,
        ScreenInsets=Enum.ScreenInsets.None,ClipToDeviceSafeArea=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
    view.sky=sky
    local bg=K.new(sky,"Frame",{Name="Twilight",Size=U(1,0,1,0),BorderSizePixel=0,BackgroundTransparency=.035,
        BackgroundColor3=white})
    K.new(bg,"UIGradient",{Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,C("382063")),ColorSequenceKeypoint.new(.54,C("241747")),
        ColorSequenceKeypoint.new(1,C("0D1030"))}),Rotation=79})
    for i,where in ipairs({{.15,.32,"923BFA"},{.88,.7,"305DBF"},{.51,.1,"874CE2"}}) do
        local glow=art(bg,"Nebula","102527559853138",1,1)
        glow.Position=U(where[1],0,where[2],0) glow.Size=U(.82,0,1.5,0)
        glow.ImageColor3=C(where[3]) glow.ImageTransparency=.66
    end
    local rng=Random.new(837)
    for i=1,156 do
        local size=i<=31 and rng:NextInteger(7,16) or rng:NextInteger(1,3)
        local dot=K.new(bg,"Frame",{Name="Starlight",Size=U(0,size,0,math.min(2,size)),AnchorPoint=V(.5,.5),
            Position=U(rng:NextNumber(),0,rng:NextNumber(),0),BackgroundTransparency=rng:NextNumber(.38,.87),
            BackgroundColor3=i%3==1 and C("C8E6FF") or C("F0D6FF"),BorderSizePixel=0,Rotation=i<=31 and 0 or 45,ZIndex=2})
        if i<=31 then
            local cross=K.new(dot,"Frame",{Name="Cross",Size=U(0,2,0,size),AnchorPoint=V(.5,.5),Position=U(.5,0,.5,0),
                BackgroundColor3=dot.BackgroundColor3,BackgroundTransparency=dot.BackgroundTransparency,BorderSizePixel=0})
            local halo=art(dot,"Twinkle","102527559853138",size*3,1)
            halo.ImageTransparency=.7
            view.stars[i]={dot,cross,halo}
        end
    end
end
local function refresh(v)
    local d=v.data
    local total=0
    for i,skill in ipairs(R.Skills) do
        local rank=d[skill.key]
        total+=rank
        local available=R.skillCost(d,i)
        local tint=C(colors[i])
        for j,node in ipairs(v.nodes[i]) do
            local owned=rank>=j
            local nextUp=j==rank+1 and available~=nil
            local selected=i==v.skill and j==v.rank
            node.fill.ImageColor3=owned and tint or nextUp and tint:Lerp(white,.16) or tint:Lerp(C("332656"),.57)
            node.edge.ImageColor3=selected and gold or owned and C("80FF8D") or nextUp and white or tint:Lerp(C("957AC7"),.47)
            K.afford(node.icon.Parent,node.icon,nil,owned or (nextUp and d.coins>=available))
            node.branch.BackgroundColor3=owned and C("87FFC6") or nextUp and white or C("9787C7")
            node.mark.BackgroundColor3=owned and C("29BB62") or nextUp and C("4F329C") or C("221B42")
            node.index.Text=owned and "✓" or tostring(j)
            node.glow.Visible=selected or nextUp
            node.glow.ImageColor3=selected and gold or tint
            node.glow.ImageTransparency=selected and .14 or .52
        end
    end
    v.balance.Text=v.fmt(d.coins)
    v.total.Text=total.." / 45"
    local skill=R.Skills[v.skill]
    local level=d[skill.key]
    local price,reason=R.skillCost(d,v.skill)
    if v.rank<=level then price=nil reason="Unlocked"
    elseif v.rank>level+1 and price then price=nil reason="Get rank "..(v.rank-1).." first" end
    v.name.Text=skill.name.."   "..level.."/5"
    v.name.TextColor3=C(colors[v.skill]):Lerp(white,.4)
    v.detail.Text=skill.effect.." per level"
    K.picture(v.emblem,skill.icon)
    v.price=price
    v.buy.Label.Text=price and ("Upgrade   "..v.fmt(price)) or reason
    K.color(v.buy,not price and "stone" or d.coins>=price and "lime" or "amber")
    K.afford(v.buy,nil,v.buy.Label,not price or d.coins>=price)
    v.buy.HitTarget.Selectable=price~=nil
    v.buy.HitTarget.Active=price~=nil
end
function Tree.update(d,id)
    local v=current
    if not v or not v.body.Parent then return end
    local old=v.data
    v.data=d
    if id and v.nodes[id] then
        v.skill=id v.rank=math.min(5,d[R.Skills[id].key]+1)
        local gained=v.nodes[id][d[R.Skills[id].key]]
        if gained then K.burst(gained.tile) end
        v.reveal(v.nodes[id][v.rank].tile)
    elseif old.coins==d.coins then
        local changed=false
        for _,s in ipairs(R.Skills) do if old[s.key]~=d[s.key] then changed=true break end end
        if not changed then return end
    end
    refresh(v)
end
function Tree.step(t)
    local v=current
    if not v or not v.body.Parent or K.reduced then return end
    v.shine.Rotation=(t*15)%360
    v.nodes[v.skill][v.rank].glow.ImageTransparency=.16+.12*math.sin(t*3.4)
    for i,star in ipairs(v.stars) do
        local a=.56+.34*math.sin(t*(1+i%4*.22)+i*3.71)
        star[1].BackgroundTransparency=a star[2].BackgroundTransparency=a
        star[3].ImageTransparency=.65+a*.38
    end
end
function Tree.show(gui,d,add,fmt,close)
    local body=K.group(gui,"Skills",0,0,0,0,12)
    body.Size=U(1,0,1,0)
    local v={body=body,data=d,nodes={},stars={},captions={},fmt=fmt,skill=2,rank=math.min(d.banking+1,5)}
    current=v
    space(v,gui.Parent)
    local window=K.new(body,"TextButton",{Name="Map",Size=U(1,0,1,0),BackgroundTransparency=1,
        Text="",AutoButtonColor=false,Selectable=false,Active=true,ClipsDescendants=true,ZIndex=1})
    local map=K.group(window,"Branches",0,0,1480,660,2)
    map.AnchorPoint=V(.5,.5)
    local scale=K.new(map,"UIScale",{Scale=1})
    local function fixed(name,w,h,x,y)
        local group=K.group(body,name,0,0,w,h,9)
        group.AnchorPoint=V(x,y)
        K.new(group,"UIScale",{Name="LayoutScale"})
        return group
    end
    local heading=fixed("Heading",500,96,.5,0)
    local shadow=K.write(heading,"Shadow",0,6,500,67,"SKILL TREE",60,C("170D33"),mid)
    local title=K.write(heading,"Title",0,0,500,67,"SKILL TREE",60,white,mid,10)
    shadow.TextOutline.Thickness=5 title.TextOutline.Thickness=4.5
    K.new(title,"UIGradient",{Color=ColorSequence.new(C("FFF8FF"),C("B58BFF")),Rotation=90})
    K.write(heading,"Hint",0,70,500,22,"Drag to explore   •   Rebirth resets skills",17,C("DBCCFF"),mid)
    local wallet=fixed("Wallet",178,60,0,0)
    K.surface(wallet,"Purse",0,0,178,60,"9553DF","5634A4","D5AEFF",17)
    K.icon(wallet,"Coin",8,7,45)
    v.balance=K.write(wallet,"Balance",53,6,115,48,"",29,white,mid)
    local exit=fixed("Exit",70,70,1,0)
    local x=K.action(exit,"Close","X",0,0,70,70,"rose",close)
    local controls=fixed("Zoom",80,336,0,.5)
    local zoom,origin,fit=1,Vector2.zero,1
    local initial=true
    local center=Vector2.zero
    local rail=K.surface(controls,"Track",33,67,14,137,"160F32","1C1236","58428A",8)
    local knob=K.surface(rail,"Thumb",-9,0,32,32,"FFFFFF","D1B6FF","28174C",16,4)
    knob.AnchorPoint=V(0,.5)
    local slider=K.new(controls,"TextButton",{Name="Slider",Size=U(0,58,0,161),Position=U(0,11,0,55),
        Text="",BackgroundTransparency=1,Selectable=false,ZIndex=6})
    local info=fixed("Details",648,84,.5,1)
    K.surface(info,"Glass",0,0,648,84,"302559","191638","8870C6",23)
    v.emblem=K.icon(info,"Coin",13,10,62)
    v.name=K.write(info,"Skill",84,8,314,33,"",25,gold)
    v.detail=K.write(info,"Effect",84,42,314,31,"",18,white)
    v.buy=K.action(info,"Upgrade","Upgrade",408,12,228,62,"lime",function()
        if v.price and v.data.coins<v.price then
            K.shake(v.buy) K.burst(wallet)
            v.detail.Text="Bank sparks for "..v.fmt(v.price-v.data.coins).." more coins"
        elseif v.price then E:FireServer("skill",v.skill) end
    end)
    v.buy.ZIndex=10
    local function layout()
        local s=body.AbsoluteSize
        if s.X<=0 or s.Y<=0 then return end
        local ui=math.clamp(math.min(s.X/1050,s.Y/690),.6,1.26)
        local margin=math.max(9,ui*18)
        local infoScale=math.min(ui,(s.X-18)/648)
        info.LayoutScale.Scale=infoScale info.Position=U(.5,0,1,-margin)
        heading.LayoutScale.Scale=math.min(ui,s.X/820) heading.Position=U(.5,0,0,2)
        exit.LayoutScale.Scale=ui exit.Position=U(1,-margin,0,margin)
        wallet.LayoutScale.Scale=math.min(ui,s.X/885) wallet.Position=U(0,margin,0,margin)
        controls.LayoutScale.Scale=math.min(ui,s.Y/508) controls.Position=U(0,margin,.5,4)
        local top=heading.LayoutScale.Scale*95+5
        local bottom=s.Y-infoScale*84-margin-6
        local height=math.max(1,bottom-top)
        local gutter=math.ceil(margin+controls.LayoutScale.Scale*86)
        window.Position=U(0,gutter,0,top-5)
        window.Size=U(1,-gutter,0,height+10)
        center=V(s.X*.5,top+height*.5)
        fit=math.max(.15,math.min((s.X-ui*208)/1480,height/660))
        if initial then
            initial=false
            -- Start touch screens on the active fork with finger-sized targets.
            if fit<.53 then
                zoom=math.clamp(math.min(.65,height/318)/fit,1,3.2)
                local focus=pos(routes[v.skill][v.rank])
                origin=V(0,(330-focus.Y)*fit*zoom)
            end
        end
        scale.Scale=fit*zoom
        local dx=math.max(76,740*fit*zoom-s.X/2+156*ui)
        local dy=math.max(72,330*fit*zoom-(bottom-top)*.5+82*ui)
        origin=V(math.clamp(origin.X,-dx,dx),math.clamp(origin.Y,-dy,dy))
        map.Position=U(0,center.X+origin.X-gutter,.5,origin.Y)
        knob.Position=U(0,-9,1-(zoom-.8)/2.4,0)
        -- Hide the name if its node scrolls past the title or under the upgrade bar.
        for _,caption in ipairs(v.captions) do
            local y=(caption.Parent.Position.Y.Offset-330)*scale.Scale+origin.Y
            caption.Visible=math.abs(y)<height*.5
        end
    end
    function v.reveal(tile)
        local p=tile.Position
        local off=V(p.X.Offset-740,p.Y.Offset-330)*scale.Scale+origin
        if math.abs(off.X)>window.AbsoluteSize.X*.38 or math.abs(off.Y)>window.AbsoluteSize.Y*.35 then
            origin=origin-off
            layout()
        end
    end
    local function changeZoom(z,focus)
        local nextZoom=math.clamp(z,.8,3.2)
        local at=(focus or center)-center
        origin=at+(origin-at)*(nextZoom/zoom) zoom=nextZoom layout()
    end
    local function control(name,text,y,fn)
        local a=K.action(controls,name,text,10,y,60,48,"violet",fn)
        a.ZIndex=8 add(a.HitTarget)
    end
    local drag,start,at,moved,sliding
    local function begin(input)
        if drag or (input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch) then return end
        drag=input start=origin at=input.Position moved=false
    end
    local function pick(i,rank)
        v.skill=i v.rank=rank refresh(v)
        K.burst(v.nodes[i][rank].tile)
    end
    local hub=K.group(map,"StormCore",core.X,core.Y,96,96,5)
    hub.AnchorPoint=V(.5,.5)
    v.shine=art(hub,"Shine","131090264316783",194,1) v.shine.ImageTransparency=.51
    art(hub,"Core","100236140403901",96,2).ImageColor3=C("9065E7")
    art(hub,"Edge","117026475691862",96,3).ImageColor3=gold
    K.icon(hub,"Star",20,3,56)
    v.total=K.write(hub,"Total",4,54,88,28,"",20,white,mid)
    for i,skill in ipairs(R.Skills) do
        v.nodes[i]={}
        local previous=skill.parent and pos(routes[skill.parent][2]) or core
        for rank,point in ipairs(routes[i]) do
            local p=pos(point)
            local tile=K.group(map,skill.key..rank,p.X,p.Y,79,79,4)
            tile.AnchorPoint=V(.5,.5)
            local node={tile=tile,branch=link(map,previous,p)}
            previous=p v.nodes[i][rank]=node
            node.glow=art(tile,"Glow","102527559853138",140,1)
            node.fill=art(tile,"Fill","100236140403901",79,2)
            K.new(node.fill,"UIGradient",{Color=ColorSequence.new(white,C("9074B5")),Rotation=90})
            node.edge=art(tile,"Edge","117026475691862",79,3)
            node.icon=K.icon(tile,skill.icon,15,12,49)
            node.mark=K.new(tile,"Frame",{Name="Level",Size=U(0,26,0,26),Position=U(0,54,0,49),BorderSizePixel=0,ZIndex=7})
            K.round(node.mark,13) K.stroke(node.mark,2)
            node.index=K.write(node.mark,"Rank",1,0,24,25,"",17,white,mid)
            if rank==1 then
                local caption=K.write(tile,"Nameplate",-11,70,101,21,skill.name,16,white,mid,9)
                caption.TextOutline.Thickness=2
                table.insert(v.captions,caption)
            end
            local hit=K.bind(tile,function(input)
                if moved and input and (input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1) then return end
                pick(i,rank)
            end)
            hit.InputBegan:Connect(begin)
            hit.SelectionGained:Connect(function()
                if Input:GetLastInputType().Name:find("Gamepad") then v.reveal(tile) end
            end)
            add(hit)
        end
    end
    control("In","+",0,function() changeZoom(zoom+.28) end)
    control("Out","−",226,function() changeZoom(zoom-.28) end)
    control("Fit","Fit",288,function() origin=Vector2.zero zoom=1 layout() end)
    add(v.buy.HitTarget) add(x.HitTarget)
    local function slide(input)
        changeZoom(.8+2.4*(1-math.clamp((input.Position.Y-rail.AbsolutePosition.Y)/math.max(1,rail.AbsoluteSize.Y),0,1)))
    end
    slider.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
            sliding=input slide(input)
        end
    end)
    window.InputBegan:Connect(begin)
    local move=Input.InputChanged:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseWheel then
            changeZoom(zoom+.16*input.Position.Z,V(input.Position.X,input.Position.Y)-body.AbsolutePosition)
            return
        end
        local active=sliding or drag
        if not active or (input~=active and (active.UserInputType~=Enum.UserInputType.MouseButton1 or input.UserInputType~=Enum.UserInputType.MouseMovement)) then return end
        if sliding then slide(input) return end
        local delta=input.Position-at
        if delta.Magnitude<5 and not moved then return end
        moved=true origin=start+V(delta.X,delta.Y) layout()
    end)
    local release=Input.InputEnded:Connect(function(input)
        if input==drag then drag=nil end
        if input==sliding then sliding=nil end
    end)
    body.Destroying:Once(function()
        move:Disconnect() release:Disconnect() v.sky:Destroy()
        if current==v then current=nil end
    end)
    body:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
    layout() refresh(v)
    if not K.reduced then
        scale.Scale*=.88 K.tw(scale,.32,{Scale=fit*zoom},true)
    end
    return body
end
return Tree
