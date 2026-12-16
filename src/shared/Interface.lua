-- Stormkeepers | Sunrise. MainHUD is the single source for button, type and window artwork.
local Players=game:GetService("Players")
local P=Players.LocalPlayer
local S=game:GetService("ReplicatedStorage")
local R=require(S:WaitForChild("Rules"))
local K=require(S:WaitForChild("Skin"))
local Kit=require(S:WaitForChild("SkyHUD"))
local E=S:WaitForChild("Storm")
local Input=game:GetService("UserInputService")
local Gui=game:GetService("GuiService")

local U,V,C=UDim2.new,Vector2.new,Color3.fromHex
local mid,right=Enum.TextXAlignment.Center,Enum.TextXAlignment.Right
local white,gold,green,pink=C("FFFFFF"),C("FFED65"),C("9BFF71"),C("FF7183")
local new,write,icon,group=K.new,K.write,K.icon,K.group
local UI={}
local d,charge,ending,page,book,body,preview,compact,portrait
local open,close,resize,returnTo
local focus,nav,roster,glints={},{},{},{}
local clock,refreshAt,hideAt,spinAt=0,0,0,0
local pending,bankUntil=nil,0
local marked={}
local anim,won
local function fmt(n)
    if n>=1e9 then return string.format("%.2fB",n/1e9) end
    if n>=1e6 then return string.format("%.2fM",n/1e6) end
    return (tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""))
end
local function pad() return Input:GetLastInputType().Name:match("^Gamepad")~=nil end
local function root() return P.Character and P.Character:FindFirstChild("HumanoidRootPart") end
local function send(key,value) E:FireServer(key,value) end
local function go(name) return function() open(name) end end
local function act(key,id,hide)
    return function()
        if hide then close() end
        send(key,id)
    end
end
local function add(b) table.insert(focus,b) return b end
local function first(b)
    if pad() and b then Gui.SelectedObject=b end
end
pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false) end)
local gui=new(P:WaitForChild("PlayerGui"),"ScreenGui",{Name="Stormkeepers",ResetOnSpawn=false,DisplayOrder=5,ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local function layer(name,z)
    return new(gui,"Frame",{Name=name,BackgroundTransparency=1,Size=U(1,0,1,0),Visible=false,ZIndex=z})
end
local hud=layer("Play",1)
local lesson=layer("FirstFlight",2)
gui:SetAttribute("Build","Sunrise 5")
local shade=new(gui,"TextButton",{Name="Dim",Size=U(1,0,1,0),Visible=false,AutoButtonColor=false,Text="",BackgroundColor3=C("070521"),BackgroundTransparency=.39,BorderSizePixel=0,Selectable=false,ZIndex=6})
local function box(parent,name,w,h)
    local a=group(parent,name,0,0,w,h,3)
    new(a,"UIScale",{Name="Fit",Scale=1})
    return a
end
local function place(a,ax,ay,x,y,s)
    a.AnchorPoint=V(ax,ay) a.Position=U(ax,x,ay,y) a.Fit.Scale=s
end
local front=box(hud,"Satchel",225,67)
local bag=K.plate(front,"Bag",0,0,225,67,"amber")
icon(bag,"Gear",-6,-4,71)
local count=write(bag,"Count",68,3,149,34,"",24,white,mid)
local fill=K.meter(bag,68,41,142,13,green)
local pulseRoot=box(hud,"Pulse",221,67)
local pulseBox=K.plate(pulseRoot,"Timer",0,0,221,67,"violet")
local pulseIcon=icon(pulseBox,"Pulse",4,4,51)
local pulse=write(pulseBox,"Countdown",57,1,157,33,"",23,white,mid)
local manta=write(pulseBox,"Manta",54,32,161,24,"",17,gold,mid)
local goalRoot=box(hud,"Next",353,60)
local banner=K.plate(goalRoot,"Target",0,0,353,60,"blue")
local emblem=icon(banner,"Spark",4,1,53)
local goal=write(banner,"Objective",58,1,286,51,"",24,white,mid)
-- Keep a directional cue on screen even when the next target is behind the player.
local route=box(gui,"Bearing",56,56)
route.ZIndex=3 route.Visible=false
local pointer=new(route,"ImageLabel",{Name="Pointer",Size=U(1,0,1,0),BackgroundTransparency=1,
    Image="rbxassetid://138607415074650",ScaleType=Enum.ScaleType.Fit,AnchorPoint=V(.5,.5),Position=U(.5,0,.5,0)})
local menuRoot=box(hud,"GameMenu",189,65)
local menu=K.tile(menuRoot,"Menu","Menu",0,0,189,65,"rainbow",function() open(d and d.trial and "Trials" or "Menu") end,true)
local side=box(hud,"Travel",94,204)
local gear=K.tile(side,"Gear","Gear",0,0,94,94,"amber",go("Gear"))
local atlas=K.tile(side,"Atlas","Atlas",0,110,94,94,"violet",go("Atlas"))
local mini=box(hud,"Coins",176,47)
icon(mini,"Cash",0,4,36)
local money=write(mini,"Amount",35,1,54,42,"0",22,green)
icon(mini,"Gem",90,5,32)
local pocketGems=write(mini,"Gems",123,1,53,42,"0",22,C("FF99E4"))
local tipBox=box(gui,"Feedback",392,48)
tipBox.ZIndex=15 tipBox.Visible=false
local toast=S.MainHUD.Toast:Clone()
toast.Size=U(1,0,1,0) toast.Position=U(0,0,0,0) toast.AnchorPoint=V(0,0)
toast.Visible=true toast.Parent=tipBox
toast.Icon.Size=U(0,44,0,44) toast.Icon.Position=U(0,24,.5,-2)
toast.Message.Position=U(0,52,.5,-2) toast.Message.AnchorPoint=V(0,.5)
toast.Message.Size=U(1,-61,0,31)
local function tip(text,color,seconds,key)
    if Kit.notice(text,color,seconds) then return end
    K.picture(toast.Icon,key or "Star")
    toast.Message.Text=text toast.Message.TextColor3=color or gold
    hideAt=clock+(seconds or 1.8) tipBox.Visible=true K.burst(toast)
end
local coach=box(lesson,"Steps",516,99)
local plate=K.plate(coach,"Direction",0,0,516,99,"blue")
local mentor=icon(plate,"Spark",7,6,75)
local stepLabel=write(plate,"Step",89,3,415,25,"",17,gold)
local instruction=write(plate,"Action",89,25,416,36,"",26,white)
local foot=write(plate,"Controls",89,61,416,27,"",18,white)
local ticks={}
for i=1,3 do
    ticks[i]=new(plate,"Frame",{Name="Progress"..i,Position=U(0,13+164*(i-1),0,90),Size=U(0,159,0,4),BorderSizePixel=0,BackgroundColor3=white,ZIndex=10})
end
local skipRoot=box(lesson,"SkipLesson",112,46)
local skip=K.action(skipRoot,"Skip","Skip",0,0,112,46,"stone",act("lesson","skip"))
local hudRings=K.glints(hud)
local lessonRings=K.glints(lesson)
local function skippable() return d and d.lesson and d.lesson<4 end
local function visibility()
    local teaching=d and d.lesson~=nil
    if page or not d then route.Visible=false end
    lesson.Visible=not page and skippable() and true or false
    hud.Visible=d~=nil and not page and not teaching
    side.Visible=not compact and d~=nil and not d.trial
    mini.Visible=compact and d~=nil and not d.trial
    if d then menu.Label.Text=d.trial and "Leave trial" or "Menu" end
end
local function fitBook()
    if not book then return end
    local size=gui.AbsoluteSize
    book.PopScale.Scale=math.min(1.27,(size.X-28)/book.Size.X.Offset,(size.Y-28)/book.Size.Y.Offset)
end
resize=function()
    local size=gui.AbsoluteSize
    local w,h=size.X,size.Y
    if w<2 or h<2 then return end
    local prior=portrait
    compact=w<800 or h<478
    portrait=w<572 and h>w
    Kit.resize(size,compact)
    local margin=compact and 9 or 16
    local f=compact and math.min(.91,(w-4*margin)/446,h/365) or math.min(1.10,(w-4*margin-18)/799,h/570)
    place(front,0,0,margin,margin,f)
    place(pulseRoot,1,0,-margin,margin,f)
    local gs=compact and math.min((w-26)/353,.83,h/360) or f
    local gy=compact and margin+67*f+10 or margin
    place(goalRoot,.5,0,0,gy,gs)
    place(side,1,.5,-15,0,math.min(1.18,(h-180)/211,w/1180))
    if compact then
        local ms=math.min(.79,(w-24)/360)
        if h<425 then
            place(menuRoot,.5,1,0,-9,math.min(ms,.72))
            place(mini,0,0,9,gy+60*gs+2,.66)
        else
            place(menuRoot,1,0,-10,gy+60*gs+9,ms)
            place(mini,0,0,10,gy+60*gs+12,ms)
        end
    else
        place(menuRoot,.5,1,0,-19,math.min(1.16,w/1120))
        place(mini,0,0,0,0,1)
    end
    local cscale=math.min(1.22,(w-24)/516,h/365)
    place(coach,.5,0,0,margin,cscale)
    if w>885 then
        place(skipRoot,1,0,-16,margin,1)
    else
        place(skipRoot,1,0,-margin,margin+99*cscale+10,math.min(.94,math.max(.78,cscale)))
    end
    local ts=math.min(1.05,(w-20)/392,h/440)
    local ty=gy+60*gs+9
    if compact and h>=425 then ty=ty+61
    elseif compact and (w-392*ts)*.5<120 then ty=ty+37 end
    if page then ty=5 end
    place(tipBox,.5,0,0,ty,ts)
    visibility()
    if book and prior~=nil and prior~=portrait then open(page,true) else fitBook() end
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
local function clear()
    if book then book:Destroy() end
    anim=nil book=nil body=nil preview=nil roster={} focus={} glints={}
    Gui.SelectedObject=nil
end
close=function()
    if d and d.lesson==4 then send("lesson","finish") return end
    clear()
    nav={} page=nil shade.Visible=false hideAt=0 tipBox.Visible=false
    Kit.show(nil) resize()
    skip.HitTarget.Selectable=false
end
local function back()
    local dest=table.remove(nav)
    if dest then open(dest,false,true) else close() end
end
shade.Activated:Connect(function() if page~="Lesson" then close() end end)
local width,height,rowsize
local function action(key,label,x,y,w,h,theme,fn)
    local a=K.action(body,key,label,x,y,w,h,theme,fn)
    if fn then add(a.HitTarget) end
    return a
end
local function row(j,key,title,sub,caption,fn,theme)
    local h=rowsize-12
    local y=14+(j-1)*rowsize
    local w=width-32
    local card=K.strip(body,key,title,sub,caption,theme or "blue",w,h,16,y,portrait,fn)
    if fn then add(card) end
    return card
end
local function grid(entries,cols,top,areaH)
    local rowCount=math.ceil(#entries/cols)
    local gap=portrait and 14 or 16
    local cellW=(width-2*19-(cols-1)*gap)/cols
    local cellH=(areaH-(rowCount-1)*gap)/rowCount
    for i,def in ipairs(entries) do
        local j=math.floor((i-1)/cols)
        local inRow=math.min(cols,#entries-j*cols)
        local x=(width-inRow*cellW-(inRow-1)*gap)/2+((i-1)%cols)*(cellW+gap)
        local tile=K.tile(body,def[1],def[2],x,top+j*(cellH+gap),cellW,cellH,def[3],def[4] or go(def[1]))
        add(tile.HitTarget)
        if not K.reduced then
            tile.ButtonScale.Scale=.7
            K.tw(tile.ButtonScale,.19+.023*i,{Scale=1},true)
        end
    end
end
local function crew()
    local list=Players:GetPlayers()
    table.sort(list,function(a,b) return a.UserId<b.UserId end)
    for i,item in ipairs(roster) do
        local member=list[i]
        item.base.Visible=member~=nil
        if member then
            local stats=member:FindFirstChild("leaderstats")
            item.who.Text=member.DisplayName or member.Name
            item.who.TextColor3=member==P and green or white
            item.money.Text=stats and stats:FindFirstChild("Coins") and fmt(stats.Coins.Value) or "..."
            item.r.Text=stats and stats:FindFirstChild("Rebirths") and fmt(stats.Rebirths.Value) or "..."
        end
    end
end
local function journal()
    local view=new(body,"ViewportFrame",{Name="Manta",Position=U(0,9,0,7),Size=U(.42,-14,.43,0),BackgroundTransparency=1,Ambient=C("DDE7FF"),LightColor=C("FFE9BD"),LightDirection=Vector3.new(-1,-1,1),ZIndex=4})
    local cam=new(view,"Camera",{FieldOfView=43})
    view.CurrentCamera=cam
    cam.CFrame=CFrame.new(Vector3.new(1,5.6,-8),Vector3.new(0,0,.4))
    preview=S.Art.Skyray:Clone() preview.Parent=view
    local stage=R.stage(d.total)
    local x=width*.42
    write(body,"Stage",x,14,width-x-10,43,R.stages[stage],31,gold)
    write(body,"Total",x,60,width-x-10,34,fmt(d.total).." sparks banked",21)
    write(body,"Growth",x,99,width-x-10,34,stage==3 and "Fully grown!" or "Grows at "..(stage==1 and 25 or 100).." sparks",21,green)
    local fill=K.meter(body,x,141,width-x-25,13,green)
    fill.Size=U(math.min(1,d.total/(stage==1 and 25 or 100)),0,1,0)
    local y=height*.47
    for i,name in ipairs(R.names) do
        local h=height*.155
        local b=K.plate(body,"World"..i,16,y+(i-1)*(h+5),width-32,h,"slate")
        icon(b,({"Tidegarden","Ember","Ice"})[i],9,4,math.min(49,h-10))
        write(b,"Island",70,1,width*.41,h-7,i<=d.discovered and name or "Not visited",23,C(R.colors[i]))
        write(b,"Trail",width*.57,1,width*.43-45,h-7,d["best"..i] and "Trail earned" or R.courses[i],19,white,right)
    end
end
local function ray(t)
    local cf=CFrame.Angles(.17,.35*math.sin(t*.76),.08*math.cos(t*.9))
    preview.Mantle:PivotTo(cf)
    for _,s in ipairs({-1,1}) do
        local sideName=s<0 and "Port" or "Starboard"
        local first=cf*CFrame.new(s*.59,0,0)*CFrame.Angles(0,0,s*(.1+.28*math.sin(t*3)))
        preview[sideName.."1"]:PivotTo(first)
        preview[sideName.."2"]:PivotTo(first*CFrame.new(1.56*s,0,0)*CFrame.Angles(0,0,s*.32*math.sin(t*3-.9)))
    end
    for i=1,3 do preview["Tail"..i]:PivotTo(cf*CFrame.new(0,0,.28+i*.9)) end
end
local function tutorial()
    if d.bag>0 or d.trial then tip("Bank or finish the trial first",gold) return end
    send("lesson","start")
end
local function worldName(i) return ({"Tidegarden","Ember","Ice"})[i] end
-- Collection cards and the animated hatch use the same models that follow the player.
local chosen,selectionTab=1,"Home"
local selectedUser=P.UserId
local confirmKey
local function offersAtPasses()
    open("Shop")
    Kit.toPasses()
end
local function visit()
    if d.bag>0 then tip("Bank your sparks before travelling",gold) return end
    send("port",not d.port)
end
local function viewport(surface,item,x,y,w,h,depth)
    local v=new(surface,"ViewportFrame",{Name="Preview",Position=U(0,x,0,y),Size=U(0,w,0,h),BackgroundTransparency=1,Ambient=C("DBDAEC"),LightColor=C("FFF1D3"),LightDirection=Vector3.new(-.4,-1,-1),ZIndex=6})
    local camera=new(v,"Camera",{FieldOfView=36})
    v.CurrentCamera=camera
    camera.CFrame=CFrame.new(Vector3.new(0,.65,depth),Vector3.new(0,.26,0))
    local mesh=S.Art[item]:Clone()
    mesh.Parent=v mesh:PivotTo(CFrame.new())
    return v,mesh
end
local function walletLine(str)
    write(body,"Gems",14,6,width-28,34,fmt(d.gems).." gems    •    "..str,21,gold,mid)
end
local function petGrid()
    walletLine("Each hatch adds a level")
    local cols=portrait and 2 or 3
    local cw=(width-32-(cols-1)*13)/cols
    local ch=(height-59-13*(6/cols-1))/(6/cols)
    for i,a in ipairs(R.Eggs) do
        local id=i
        local lv=d.pets[i]
        local locked=R.eggLock(d,i)
        local panel=K.plate(body,"Pet"..i,16+(i-1)%cols*(cw+13),44+math.floor((i-1)/cols)*(ch+13),cw,ch,locked and "stone" or ({"amber","mint","rose","ice","violet","pink"})[i])
        local sz=math.min(cw-15,ch-43)
        viewport(panel,"Buddy"..i,(cw-sz)/2,17,sz,sz,6.1)
        write(panel,"PetName",4,0,cw-8,26,a[1]..(lv>0 and "   Lv "..lv or ""),21,white,mid)
        write(panel,"Cost",3,ch-33,cw-6,25,locked or (d.pet==i and "Equipped" or lv>=R.PetMax and "Max level" or a[3].." gems"),17,white,mid)
        add(K.bind(panel,function() chosen=id open("Hatch") end))
        K.burst(panel)
    end
end
local function hatchMenu()
    local a=R.Eggs[chosen]
    local level=d.pets[chosen]
    local lock=R.eggLock(d,chosen)
    local top=height-172
    local sideW=math.floor(width*.43)
    local sz=math.min(sideW-4,top-30)
    local v,m=viewport(body,"Buddy"..chosen,(sideW-sz)/2,6+(top-sz)/2,sz,sz,6.1)
    anim={mode="look",mesh=m}
    local x=sideW
    local w=width-x-18
    write(body,"Species",x,14,w,43,a[1].."  •  "..a[2],26,gold,mid)
    write(body,"Level",x,59,w,32,level==0 and "New pet" or "Level "..level.." / "..R.PetMax,23,white,mid)
    local bar=K.meter(body,x+8,102,w-16,15,green)
    bar.Size=U(level/R.PetMax,0,1,0)
    local after=R.petGain(chosen,math.min(R.PetMax,level+1))
    write(body,"Perk",x,125,w,63,level==R.PetMax and ("Max   +"..after.."% bank pay") or "Bank pay after hatch\n+"..R.petBonus(d).."%  →  +"..after.."%",21,green,mid)
    write(body,"Wallet",16,top-46,width-32,42,lock or (fmt(d.gems).." gems   •   Guaranteed "..a[1].." per egg"),21,gold,mid)
    local split=(width-46)/2
    local can=not lock and level<R.PetMax
    action("One",lock and "Locked" or level>=R.PetMax and "Max level" or "Hatch 1  •  "..a[3].." gems",16,top,split,69,can and "lime" or "stone",can and act("hatch",chosen) or nil)
    local three=not lock and level+3<=R.PetMax
    action("Three",not d.triple and "Hatch 3  •  Pass" or three and "Hatch 3  •  "..(a[3]*3).." gems" or "3 levels needed",width/2+7,top,split,69,not d.triple and "violet" or three and "blue" or "stone",not d.triple and offersAtPasses or three and act("hatch3",chosen) or nil)
    action("Equip",d.pet==chosen and "Unequip" or level==0 and "View eggs" or "Equip  +"..R.petGain(chosen,level).."%",16,top+82,split,66,"aqua",level>0 and act("equip",chosen) or back)
    action("List","All pets",width/2+7,top+82,split,66,"amber",back)
end
local function hatchReveal()
    local i,total,old,newGain=table.unpack(won)
    local a=R.Eggs[i]
    local h=height-136
    local w=math.min(width-20,h*1.26)
    local flash=S.ConsoleArt.WinFX:Clone()
    flash.Visible=true flash.AnchorPoint=V(.5,.5) flash.ImageTransparency=.33
    flash.Size=U(0,w,0,h) flash.Position=U(.5,0,0,h*.5) flash.ZIndex=2 flash.Parent=body
    local models={}
    for k=1,total do
        local size=math.min(h-12,(width-20)/total)
        local v,m=viewport(body,"Egg"..i,(width-size*total)*.5+(k-1)*size,(h-size)/2,size,size,6.45)
        models[k]={v,m}
    end
    local title=write(body,"Result",12,h-14,width-24,37,"Hatching "..a[1].."…",26,gold,mid)
    local gain=write(body,"Bonus",12,h+24,width-24,36,"",21,green,mid)
    anim={mode="reveal",start=clock,items=models,flash=flash,title=title,gain=gain,id=i,old=old,boost=newGain}
    action("Done","Continue",width*.26,height-72,width*.48,58,"lime",back)
end
local function animateReward()
    if not anim then return end
    if anim.mode=="look" then
        if not K.reduced then anim.mesh:PivotTo(CFrame.new(0,.06*math.sin(clock*3),0)*CFrame.Angles(.04,.28*math.sin(clock*1.85),0)) end
        return
    end
    local elapsed=K.reduced and 3 or clock-anim.start
    local a=R.Eggs[anim.id]
    anim.flash.Rotation=elapsed*31
    for i,pair in ipairs(anim.items) do
        local t=elapsed-(i-1)*.145
        if t<.85 then
            pair[2]:PivotTo(CFrame.new(0,.14*math.abs(math.sin(11*t)),0)*CFrame.Angles(0,.28*math.sin(8*t),math.sin(33*t)*.31*math.max(t,0)))
        elseif not pair[3] then
            pair[2]:Destroy()
            local pet=S.Art["Buddy"..anim.id]:Clone() pet.Parent=pair[1] pet:PivotTo(CFrame.new())
            pair[2]=pet pair[3]=true
            K.burst(pair[1])
            anim.title.Text=a[1].."   •   Level "..d.pets[anim.id].."   •   Equipped"
            anim.gain.Text="Pet bonus   +"..anim.old.."%  →  +"..anim.boost.."%"
        elseif not K.reduced then
            pair[2]:PivotTo(CFrame.Angles(0,.28*math.sin(t*3),.07*math.sin(t*5)))
        end
    end
end
local function smith()
    for i,v in ipairs(R.Charms) do
        local lv=d[v[2]]
        local cost,need=R.charmCost(d,i)
        local ready=lv<3 and d.total>=need
        local stat=v[3].."  +"..lv*v[4]..(lv<3 and " → +"..(lv+1)*v[4] or "").." "..v[5]
        row(i,v[7],v[1].."   "..lv.."/3",d.total<need and "Bank "..(need-d.total).." more sparks" or stat,lv==3 and "Max" or ready and cost.." gems" or "Locked",ready and act("forge",i) or nil,({"aqua","violet","amber"})[i])
    end
    row(4,"Gem",fmt(d.gems).." gems","Runes stay after rebirth. Find pink gems on the islands.","Progress",go("Progress"),"pink")
end
local function progress()
    local goal=R.goalSparks(d.claims)
    local L=d.total>=goal
    local nextR=d.r<1 and 1 or 2*(1+math.floor(d.r/2))
    row(1,"Rewards","Bank "..goal.." sparks",fmt(d.total).." banked  •  "..R.prize(d.claims).." gems",L and "Claim" or "In progress",L and act("claim",d.claims) or nil,"lime")
    row(2,"Gem",fmt(d.gems).." gems","Pink gems respawn. Every 12 sparks banked adds one gem.","Forge",go("Forge"),"aqua")
    row(3,"Pets",d.pet>0 and R.Eggs[d.pet][1].."   Lv "..d.pets[d.pet] or "Pet eggs","Pet +"..R.petBonus(d).."%  •  Runes +"..10*d.crest.."% bank pay","Pets",go("Pets"),"violet")
    row(4,"Rebirth","Rebirth "..d.r.."  •  "..string.format("%.2fx",R.mult(d)).." pay","Next free AFK pad at rebirth "..nextR..".","Training",go("Training"),"amber")
end
local function portPage()
    row(1,"Skyport",d.port and "Return to the islands" or "Visit Skyport",d.port and R.names[d.world] or "Explore three shops and the training court.",d.port and "Return" or "Travel",visit,"aqua")
    row(2,"Pets","Hatchery","Six pets. Each egg shows exactly who will hatch.","Eggs",go("Pets"),"pink")
    row(3,"Training","Training blocks","Stand on an unlocked pad. Earn coins every 6 seconds.","Pads",go("Training"),"violet")
    row(4,"Passes","Pass counter","Triple Hatch and advanced training pads.","Passes",offersAtPasses,"amber")
end
local function training()
    local best=0
    for i=1,7 do local _,_,reward,ok=R.tier(d,i) if ok then best=reward end end
    row(1,"Training","Rebirth "..d.r,best==0 and "Rebirth once to start training." or "Best free pad  •  +"..best.." coins every 6s",d.port and "Return" or "Travel",visit,"blue")
    row(2,"Star","Free blocks","1, 2, 4, 6, 8, 10, then every 2 rebirths on Infinite.","Atlas",go("Atlas"),"lime")
    row(3,"Crown","Pass blocks","Admin 4x at R3  •  Hacker 7x at R5  •  Titan 12x at R9.","Passes",offersAtPasses,"pink")
    row(4,"Gem","Next training gem","Stay on a pad for "..(10-d.sessions%10).." more payouts. Training stops when you leave.","Progress",go("Progress"),"amber")
end


-- The UIverse console is a visual template. All actions route to an allow-list in Keeper.
local function console()
    book=S.ConsoleArt.Panel:Clone()
    book.Name="Owner" book.Visible=true book.ZIndex=11 book.Parent=gui
    body=book.Main
    width=770 height=518 rowsize=124
    local function redraw(tab)
        selectionTab=tab confirmKey=nil open("Owner",true)
    end
    for _,item in ipairs({"Home","Commands","Players","Moderation"}) do
        local id=item
        local tile=book.Sidebar[id]
        K.color(tile,selectionTab==id and "lime" or "blue")
        add(K.bind(tile,function() redraw(id) end))
    end
    local function invoke(cmd,target)
        return function() E:FireServer("owner",cmd,target) end
    end
    local function command(i,pic,title,detail,text,commandKey,theme)
        row(i,pic,title,detail,text,invoke(commandKey),theme)
    end
    if selectionTab=="Home" then
        command(1,"Journal","Summon the sky manta","Double all deposits here for 40 seconds.","Wake","manta","aqua")
        command(2,"Gem","Gem festival","Double all pink pickups for 5 minutes.","Start","rush","pink")
        command(3,"Time","End bonus events","Stop this server's manta and gem boost.","Stop","stop","rose")
        row(4,"Crew","Player tools","Send a gift or rescue a player.","Players",function() redraw("Players") end,"blue")
    elseif selectionTab=="Commands" then
        grid({{"Star","Dawn","amber",invoke("dawn")},{"Time","Noon","blue",invoke("noon")},{"Fire","Sunset","rose",invoke("sunset")},{"Owl","Night","violet",invoke("night")}},2,10,369)
        action("Cycle","Resume the 12 minute cycle",24,399,width-48,93,"lime",invoke("cycle"))
    elseif selectionTab=="Players" then
        local list=Players:GetPlayers()
        table.sort(list,function(a,b) return a.UserId<b.UserId end)
        local sel=1
        for i,p in ipairs(list) do if p.UserId==selectedUser then sel=i end end
        local current=list[sel]
        if current then
            local id=current.UserId
            if selectedUser~=id then confirmKey=nil selectedUser=id end
            local function change(step)
                return function()
                    selectedUser=list[(sel-1+step)%#list+1].UserId
                    redraw("Players")
                end
            end
            action("Previous","Prev",16,13,122,74,"blue",change(-1))
            action("Next","Next",width-138,13,122,74,"blue",change(1))
            write(body,"Person",146,10,width-292,43,"@"..current.Name,30,white,mid)
            write(body,"Id",146,51,width-292,34,"User "..id.."   •   "..sel.." / "..#list,20,gold,mid)
            local function confirm(k)
                return function() confirmKey=k open("Owner",true) end
            end
            if confirmKey then
                local what=({coins="Give 100 coins",gems="Give 10 gems",remove="Remove from server",rescue="Return to vault"})[confirmKey]
                write(body,"Check",15,132,width-30,92,what.."\n@"..current.Name.."?",33,gold,mid)
                local request=invoke(confirmKey,id)
                action("No","Cancel",19,295,356,98,"blue",function() redraw("Players") end)
                action("Yes","Confirm",395,295,356,98,"rose",function() request() redraw("Players") end)
            else
                grid({{"Coin","+100 coins","amber",confirm("coins")},{"Gem","+10 gems","pink",confirm("gems")},{"Atlas","Rescue","aqua",confirm("rescue")},{"Close",current==P and "Refresh" or "Remove","rose",current==P and function() redraw("Players") end or confirm("remove")}},2,111,381)
            end
        end
    else
        row(1,"Crew","Live server  •  "..#Players:GetPlayers().." players","Player tools apply to this server only.","Refresh",function()redraw("Moderation")end,"blue")
        command(2,"Skyport","Plaza meetup","Invite this server to meet at Skyport.","Announce","festival","lime")
        command(3,"Trials","Race call","Invite this server to start a trial.","Announce","race","violet")
        row(4,"Crown","Owner only","Training passes never grant these controls.",nil,nil,"amber")
    end
    local x=book.Header.CloseButton
    add(K.bind(x,close))
    for i,b in ipairs(focus) do
        b.NextSelectionRight=focus[i%#focus+1] b.NextSelectionDown=b.NextSelectionRight
        b.NextSelectionUp=focus[(i-2)%#focus+1] b.NextSelectionLeft=b.NextSelectionUp
    end
    fitBook()
    glints=K.glints(book)
    first(focus[1])
end


local function show(name)
    if name=="Menu" then
        local ready=d.total>=R.goalSparks(d.claims)
        local entries={{"Gear","Gear","amber"},{"Pets","Pets","pink"},{"Atlas","Atlas","aqua"},{"Skyport","Skyport","violet"},
            {"Progress",ready and "Claim!" or "Progress","lime"},{"Forge","Forge","blue"},{"Training","Training","rose"},{"Shop","Shop","amber"},
            {"Trials","Trials","violet"},{"Journal","Manta","blue"},{"Freebies","Rewards","lime"},{"Settings","Settings","stone"}}
        if d.owner then
            local tool=S.ConsoleArt.AdminButton:Clone()
            tool.Visible=true tool.Parent=book.Header tool.Position=U(1,-138,.5,0)
            tool.Size=U(0,62,0,62) tool.Icon.Size=U(0,47,0,44) tool.ZIndex=17
            book.Header.Title.Size=U(1,-277,.62,0) book.Header.TitleShadow.Size=book.Header.Title.Size
            add(K.bind(tool,go("Owner")))
        end
        grid(entries,portrait and 3 or 4,18,height-111)
        action("Guide","How to play",19,height-74,width*.53,59,"lime",go("Guide"))
        action("Crew","Crew  ("..#Players:GetPlayers()..")",width*.53+32,height-74,width*.47-51,59,"blue",go("Crew"))
    elseif name=="Pets" then petGrid()
    elseif name=="Hatch" then hatchMenu()
    elseif name=="Reveal" then hatchReveal()
    elseif name=="Progress" then progress()
    elseif name=="Skyport" then portPage()
    elseif name=="Forge" then smith()
    elseif name=="Training" then training()
    elseif name=="Freebies" then
        grid({{"Rewards","Bank bonus","lime"},{"Daily","Daily","rose"},{"Time","Time","pink"},{"Wheel","Wheel","rainbow"},{"Codes","Codes","blue"},{"Shop","Shop","amber"}},portrait and 2 or 3,18,height-37)
    elseif name=="Gear" then
        for i,key in ipairs({"pack","speed"}) do
            local level=d[key]
            local cost=R.cost(level)
            local detail=key=="pack" and R.cap(d).." slots" or R.speed(d).." studs/s"
            if level<5 then detail=detail.."  >  "..(key=="pack" and (R.cap(d)+3).." slots" or (R.speed(d)+2).." studs/s") end
            local card=row(i,i==1 and "Gear" or "Speed",(i==1 and "Bag" or "Speed").."  "..level.."/5",detail,level==5 and "Max" or fmt(cost).." coins",level<5 and act(key) or nil,d.coins>=cost and "lime" or "amber")
            if level>0 then
                card.Icon.Visible=false
                local view,m=viewport(card,i==1 and "FieldPack" or "AnkleWing",5,(rowsize-84)*.5,70,70,i==1 and 3.6 or 2.85)
                if i==1 then
                    m.Flap.Color=C(({"FF9A3F","7DFFAC","52D6FF","DDA4FF","FFE74C"})[level])
                    m:PivotTo(CFrame.new(0,.2,0)*CFrame.Angles(0,.48,.15))
                else
                    m.Core.Color=C(({"40F9CA","7ABDFF","CA7BFF","FF82DA","FFDB43"})[level])
                    m:PivotTo(CFrame.new(0,.12,0)*CFrame.Angles(0,1.39,.22))
                end
                K.burst(view)
            end
        end
        row(3,"Daily","Daily coins",d.day<d.utc and "Use them to buy upgrades." or "Returns at midnight UTC.",d.day<d.utc and "+35" or "Claimed",d.day<d.utc and act("daily") or nil,"rose")
        row(4,"Skills","Skill tree",fmt(d.coins).." coins available","View",go("Skills"),"violet")
    elseif name=="Atlas" then
        for i,n in ipairs(R.names) do
            local here=i==d.world and not d.port
            local allowed=not here and i<=d.unlocked+1
            local price=here and "Here" or i<=d.unlocked and "Travel" or allowed and R.prices[i].." coins" or "Locked"
            row(i,worldName(i),n,R.rates[i].." coins / spark  •  "..R.period(i).."s rings",price,allowed and act("travel",i,true) or nil,({"aqua","amber","violet"})[i])
        end
        row(4,"Rebirth","Rebirth "..(d.r+1),"Aurora Crown + "..fmt(R.goal(d)).." coins","Review",go("Rebirth"),"lime")
    elseif name=="Rebirth" or name=="Confirm" then
        local final=name=="Confirm"
        local can=d.bag==0 and d.coins>=R.goal(d) and d.unlocked==3
        row(1,"Rebirth",final and "Start over?" or "Restart at Tidegarden","All coins, gear upgrades and island access reset.",nil,nil,"rose")
        row(2,"Star","You keep","Gems, pets, runes, trails, records and manta growth.",nil,nil,"aqua")
        row(3,"Coin","Permanent earnings",string.format("%gx  >  %gx base pay",1+.5*d.r,1.5+.5*d.r),final and "Cancel" or nil,final and go("Atlas") or nil,"blue")
        row(4,"Check",final and "Cannot be undone" or fmt(R.goal(d)).." coins",d.bag>0 and "Bank your sparks first." or d.unlocked<3 and "Unlock Aurora Crown first." or "All remaining coins reset.",final and "Rebirth" or can and "Continue" or "Back",final and act("rebirth",d.r,true) or can and act("arm") or back,final and "rose" or "amber")
    elseif name=="Trials" then
        local w=d.world
        local record=d["best"..w]
        local today=record and record.day==(d.trial and d.trial.day or d.utc)
        row(1,"Trials",R.courses[w],R.hints[w],nil,nil,"violet")
        row(2,"Time",today and string.format("Best  %.2f seconds",record.splits[8]/1000) or "Beat the clock","Pass 8 gold gates in 75 seconds. The route changes daily.",nil,nil,"blue")
        row(3,"Trails",R.trails[w].." trail",record and "Earned! Equip it in Trails." or "Finish once to earn a trail.",record and "Trails" or nil,record and go("Trails") or nil,"pink")
        row(4,"Trophy",d.trial and "Leave trial" or "Ready to race?",d.trial and "Return to your vault." or "Bank first. Move to start the timer.",d.trial and "Leave" or "Start",d.trial and act("cancel",nil,true) or act("trial",w,true),"lime")
    elseif name=="Trails" then
        for i,n in ipairs(R.trails) do
            local earned=d["best"..i]
            row(i,worldName(i),n,earned and "Permanent companion trail." or "Finish "..R.courses[i],earned and (d.trail==i and "Remove" or "Equip") or "Locked",earned and act("trail",d.trail==i and 0 or i),({"aqua","amber","violet"})[i])
        end
        if d.prism then
            row(4,"Trails","Prism trail","Free wheel reward",d.trail==4 and "Remove" or "Equip",act("trail",d.trail==4 and 0 or 4),"pink")
        else row(4,"Wheel","Prism trail","Find this trail on the free wheel.","Spin",go("Wheel"),"violet") end
    elseif name=="Journal" then journal()
    elseif name=="Crew" then
        write(body,"Head",26,8,width*.42,31,"Keeper",21)
        write(body,"Coins",width*.46,8,width*.25,31,"Coins",20,gold,right)
        write(body,"Rebirths",width*.72,8,width*.235,31,"Rebirths",19,green,right)
        local h=(height-61)/8
        for i=1,8 do
            local a=K.plate(body,"Member"..i,16,44+(i-1)*h,width-32,h-6,i%2==1 and "stone" or "slate")
            roster[i]={base=a,who=write(a,"Keeper",10,0,width*.42,h-10,"",20),money=write(a,"Coins",width*.46-16,0,width*.25,h-10,"",20,gold,right),r=write(a,"Rebirths",width*.72-16,0,width*.235,h-10,"",20,green,right)}
        end
        crew()
    elseif name=="Skills" then
        for j,key in ipairs({"pack","speed"}) do
            local lv=d[key]
            local y=10+(j-1)*height*.396
            local gap=(width-50)/5
            local z=math.min(102,gap-9,height*.254)
            write(body,"Track"..j,23,y,width-46,40,(j==1 and "Bag" or "Speed").."    "..lv.."/5    •    "..(lv==5 and "Max level" or fmt(R.cost(lv)).." coins"),24,j==1 and gold or green)
            new(body,"Frame",{Position=U(0,25+gap*.5,0,y+46+z*.5),Size=U(0,gap*4,0,7),BorderSizePixel=0,BackgroundColor3=white})
            for i=1,5 do
                local a=group(body,key..i,25+gap*(i-1)+(gap-z)*.5,y+46,z,z,4)
                local ready=i==lv+1
                for ix,id in ipairs({"100236140403901","117026475691862"}) do
                    new(a,"ImageLabel",{Image="rbxassetid://"..id,BackgroundTransparency=1,Size=U(1,0,1,0),ZIndex=ix,ImageColor3=ix==2 and white or i<=lv and green or ready and C("23AAFF") or C("595474")})
                end
                icon(a,i<=lv and "Check" or ready and (j==1 and "Gear" or "Speed") or "Lock",z*.24,z*.09,z*.52)
                write(a,"Number",0,z*.54,z,z*.35,ready and "Buy" or tostring(i),20,white,mid)
                if ready then add(K.bind(a,act(key))) end
            end
        end
        write(body,"Hint",24,height*.804,width-48,height*.17,"Tap a blue node to upgrade. Rebirth resets both paths.",21,white,mid)
    elseif name=="Guide" then
        row(1,"Spark","Collect crystals","Walk through a blue crystal for 1 spark or a gold one for 2.",nil,nil,"aqua")
        row(2,"Cash","Bank your sparks","Return to the center. Bank 40 together for 40s of double coins.",nil,nil,"lime")
        row(3,"Pulse","Jump the red ring","Clear it for +2. A hit halves your sparks. The vault is safe.",nil,nil,"rose")
        row(4,"Guide","Learn by playing","Try a practice ring without losing sparks.","Tutorial",tutorial,"blue")
    elseif name=="Lesson" then
        row(1,"Check","You did it!","Pick up crystals and bring them back to the center.",nil,nil,"lime")
        row(2,"Pulse","Jump for +2 sparks","A hit halves your bag. Stay in the vault to avoid the ring.",nil,nil,"rose")
        row(3,"Pets","Hatch your first pet","Collect 4 pink gems or bank 5 sparks and claim them in Progress.",nil,nil,"violet")
        local half=(width-48)/2
        action("Play","Play",16,height-rowsize+16,half,rowsize-27,"lime",act("lesson","finish"))
        action("Gear","See upgrades",half+32,height-rowsize+16,half,rowsize-27,"amber",act("lesson","gear"))
    end
end
local titles={Pets="Hatchery",Hatch="Pet egg",Forge="Gem forge",Progress="Progress",Training="Training",Reveal="New level!",Menu="Stormkeepers",Gear="Gear",Freebies="Rewards",Atlas="Atlas",Trials="Trials",Journal="My manta",Guide="How to play",Lesson="Ready to fly!",Skills="Skill tree",Trails="Trails",Rebirth="Rebirth",Confirm="Rebirth",Crew="Crew"}
local themes={Menu="blue",Gear="amber",Freebies="lime",Atlas="aqua",Trials="violet",Journal="blue",Guide="ice",Lesson="lime",Skills="pink",Trails="violet",Rebirth="amber",Confirm="rose",Crew="blue"}
open=function(name,refresh,popping)
    if not d or d.lesson and name~="Lesson" or name=="Owner" and not d.owner then return end
    if name=="Owner" and not refresh then confirmKey=nil end
    if not refresh and not popping and page and page~=name then
        if #nav>10 then table.remove(nav,1) end
        table.insert(nav,page)
    end
    if not refresh and not page then nav={} end
    local sel=1
    if refresh then for i,b in ipairs(focus) do if b==Gui.SelectedObject then sel=i end end end
    clear() page=name
    hideAt=0 tipBox.Visible=false
    shade.Visible=true
    resize()
    local external=Kit.show(name)
    if external then
        focus=external
        first(focus[1])
        return
    end
    if name=="Owner" then console() return end
    width=portrait and 468 or 686
    height=portrait and 516 or 413
    if name=="Menu" then height=portrait and 620 or 482 end
    if name=="Pets" then height=portrait and 612 or 469 end
    rowsize=(height-15)/4
    local leave=name=="Lesson" and act("lesson","finish") or close
    book,body=K.window(gui,name,titles[name] or name,width,height+82,themes[name],leave)
    book.ZIndex=10
    show(name)
    if #nav>0 and name~="Lesson" and name~="Menu" then
        local header=book.Header
        header.Title.Size=U(1,-316,.58,0) header.TitleShadow.Size=header.Title.Size
        local b=K.action(header,"Back","Back",width-197,15,102,56,"blue",back)
        b.ZIndex=15 add(b.HitTarget)
    end
    if (name=="Gear" or name=="Atlas" or name=="Skills") and not portrait then
        local gap=#nav>0 and 207 or 93
        book.Header.Title.Size=U(1,-gap-265,.58,0)
        book.Header.TitleShadow.Size=book.Header.Title.Size
        local wallet=K.plate(book.Header,"Wallet",width-gap-158,17,151,50,"lime")
        wallet.ZIndex=15
        icon(wallet,"Coin",3,2,40)
        write(wallet,"Balance",45,1,99,42,fmt(d.coins),21,white,mid)
    end
    add(book.Close)
    local columns=(name=="Pets" and (portrait and 2 or 3)) or (name=="Menu" and (portrait and 3 or 4)) or (name=="Freebies" and (portrait and 2 or 3)) or 1
    for i,b in ipairs(focus) do
        b.NextSelectionLeft=focus[(i-2)%#focus+1] b.NextSelectionRight=focus[i%#focus+1]
        b.NextSelectionDown=focus[(i+columns-1)%#focus+1]
        b.NextSelectionUp=focus[(i-1-columns)%#focus+1]
    end
    fitBook()
    glints=K.glints(book)
    if not refresh and not K.reduced then
        local z=book.PopScale.Scale
        book.PopScale.Scale=z*.83 K.tw(book.PopScale,.29,{Scale=z},true)
    end
    first(focus[math.min(#focus,sel)])
end
local keys={[Enum.KeyCode.F4]="Owner",[Enum.KeyCode.P]="Pets",[Enum.KeyCode.M]="Menu",[Enum.KeyCode.Tab]="Crew",[Enum.KeyCode.ButtonY]="Menu",[Enum.KeyCode.G]="Gear",[Enum.KeyCode.H]="Guide",[Enum.KeyCode.T]="Trials",[Enum.KeyCode.J]="Journal"}
Input.InputBegan:Connect(function(input,used)
    if not d or Input:GetFocusedTextBox() then return end
    local key=input.KeyCode
    if d.lesson then
        if key==Enum.KeyCode.ButtonB or key==Enum.KeyCode.K then send("lesson",d.lesson==4 and "finish" or "skip") end
        return
    end
    if page and (key==Enum.KeyCode.ButtonB or key==Enum.KeyCode.Backspace) then back() return end
    if used and key~=Enum.KeyCode.ButtonY then return end
    if keys[key] then
        if page and (keys[key]=="Menu" or page==keys[key]) then close()
        else open(d.trial and keys[key]=="Menu" and "Trials" or keys[key]) end
    end
end)
Input.LastInputTypeChanged:Connect(function() if page and not Gui.SelectedObject then first(focus[1]) end end)
Kit.init(open,close)
function UI.station(key)
    if not page and d and not d.lesson and not d.trial then
        if key=="SkyportGate" then visit()
        elseif key=="Passes" then offersAtPasses()
        else open(key) end
    end
end
function UI.busy() return page~=nil end
local previousAlert=false
local function teach()
    local i=d.lesson
    if not i or i==4 then return end
    local touch=Input.TouchEnabled and not Input.KeyboardEnabled
    stepLabel.Text="LEARN TO PLAY     "..i.." / 3"
    skip.Label.Text=pad() and "B  Skip" or "Skip"
    K.picture(mentor,({"Spark","Cash","Pulse"})[i])
    K.color(plate,({"blue","mint","rose"})[i])
    if i==1 then
        instruction.Text="Walk through a crystal"
        foot.Text=pad() and "Move with the left stick." or touch and "Drag the left side of the screen to move." or "Use W A S D to follow the arrows."
    elseif i==2 then
        instruction.Text="Return to the vault"
        foot.Text="Turn around and enter the center circle for coins."
    end
    for k,v in ipairs(ticks) do v.BackgroundColor3=k<=i and gold or C("413F69") end
    K.burst(plate)
end
function UI.update(data,q,finish,kind,msg,n)
    local old=d
    d,charge,ending=data,q,finish
    K.reduced=d.reduced
    Kit.data(d,kind,msg,n)
    if not old or old.lesson~=d.lesson or kind=="warp" then
        pending=nil bankUntil=0
        if d.lesson==4 then open("Lesson")
        else close() teach() end
    elseif kind=="hatched" then
        won=n chosen=n[1] open("Reveal")
    elseif kind=="confirm" then open("Confirm")
    elseif kind=="expired" then open("Atlas")
    elseif page and book and page~="Reveal" and page~="Owner" and not d.lesson and (kind=="ownership" or kind=="equip" or kind=="upgrade" or kind=="milestone" or old.gems~=d.gems or (kind~="train" and old.coins~=d.coins) or old.bag~=d.bag or old.satchel~=d.satchel or old.prism~=d.prism or old.vip~=d.vip or kind=="date" or kind=="setting" or kind=="vip") then open(page,true) end
    if kind=="lessonGear" then open("Gear") end
    if not old or old.bag~=d.bag or old.pack~=d.pack or old.pocket~=d.pocket or old.satchel~=d.satchel then
        count.Text=d.bag.." / "..R.cap(d).." sparks"
        fill.BackgroundColor3=d.bag==R.cap(d) and gold or green
        K.tw(fill,.24,{Size=U(math.min(1,d.bag/R.cap(d)),0,1,0)})
        K.burst(bag)
    end
    money.Text=fmt(d.coins)
    pocketGems.Text=fmt(d.gems)
    if kind=="hit" or kind=="guard" or kind=="jump" then marked[d.world]=n end
    visibility()
    if d.lesson then
        if kind=="bank" then stepLabel.Text="3 / 3     +"..n.." COINS BANKED!" end
        if previousAlert and (kind=="lessonMiss" or kind=="warp" or not d.practiceAt) then
            if d.lesson==3 then K.color(plate,"rose") end
            previousAlert=false
        end
    elseif kind=="gem" or kind=="milestone" then tip(msg,C("FF91F9"),1.35,"Gem")
    elseif kind=="gear" or kind=="upgrade" then tip(msg,green,2.2,"Skills")
    elseif kind=="node" then
        if not page then tip("+"..n[1]..(n[1]==1 and " spark" or " sparks"),gold,.72,"Spark") end
    elseif kind=="manta" and clock<bankUntil then pending=msg
    elseif type(msg)=="string" and kind~="spin" and kind~="lessonJump" then
        if kind=="bank" then bankUntil=clock+1.28 end
        tip(msg,(kind=="hit" or kind=="expired") and pink or gold,1.9,kind=="bank" and "Cash" or kind=="gift" and "Rewards" or "Star")
    end
    refreshAt=0
end
local function objective(key,text,theme)
    if goal.Text~=text or banner:GetAttribute("Tint")~=theme then
        goal.Text=text K.picture(emblem,key) K.color(banner,theme)
        banner:SetAttribute("Tint",theme)
        K.burst(banner)
    end
end
function UI.frame(t,dt,target)
    if not d then return end
    clock=clock+dt
    Kit.step(dt,tip)
    animateReward()
    if pending and clock>=bankUntil then tip(pending,gold) pending=nil end
    if tipBox.Visible and clock>=hideAt then tipBox.Visible=false end
    local avatar=root()
    local cam=workspace.CurrentCamera
    local seeking=not page and (d.lesson==1 or d.lesson==2 or (d.lesson==3 and not d.practiceAt) or
        (not d.lesson and (d.trial or (d.bag>0 and not d.hideGuide))))
    route.Visible=false
    if avatar and cam and target and seeking then
        local delta=target-avatar.Position
        local look=cam.CFrame.LookVector
        local yaw=math.atan2(look.X*delta.Z-look.Z*delta.X,look.X*delta.X+look.Z*delta.Z)
        local size=gui.AbsoluteSize
        local radius=math.min(size.X*.24,size.Y*.225,147)+(d.reduced and 0 or 4*math.sin(clock*5))
        local z=math.clamp(size.Y/660,.62,1.12)
        local x=size.X*.5+math.sin(yaw)*radius
        local y=math.clamp(size.Y*.53-math.cos(yaw)*radius,math.min(size.Y*.49,compact and 150 or 168),math.max(size.Y*.5,size.Y-(compact and 76 or 124)))
        route.AnchorPoint=V(.5,.5)
        route.Position=U(0,x,0,y) route.Fit.Scale=z
        pointer.Rotation=math.deg(yaw)+180
        route.Visible=delta.Magnitude>5 and (d.lesson~=nil or math.abs(yaw)>1.1)
    end
    if preview and (not d.reduced or refreshAt==0) then ray(d.reduced and 0 or t) end
    if clock>=spinAt then
        spinAt=clock+.035
        K.rotate(book and glints or d.lesson and lessonRings or hudRings,clock)
        if not K.reduced and hud.Visible then menu.ButtonBackground.BackgroundGradient.Rotation=clock*27%360 end
    end
    if clock<refreshAt then return end
    refreshAt=clock+.066
    if page=="Crew" then crew() end
    if page then return end
    local h=root()
    local dist=h and V(h.Position.X-(d.world-1)*500,h.Position.Z).Magnitude or 0
    if d.lesson then
        if d.lesson==3 then
            local button=pad() and "Press A" or (Input.TouchEnabled and not Input.KeyboardEnabled) and "Tap jump" or "Press Space"
            if not d.practiceAt then
                instruction.Text="Step outside the vault"
                foot.Text="Follow the arrows to practice a jump."
            else
                local sec=(dist-R.practice(d,t))/12
                local jump=sec<=.48
                instruction.Text=jump and "Jump now!" or "Stop and watch the red ring"
                foot.Text=jump and button.." to jump!" or (d.misses>0 and "Try again!  " or "")..button.." in "..math.max(1,math.ceil(sec)).."s"
                if jump~=previousAlert then K.color(plate,jump and "lime" or "rose") K.burst(plate) end
                previousAlert=jump
            end
        end
        return
    end
    local hour=R.time(d,t)
    local stamp=string.format("%02d:%02d",math.floor(hour),math.floor((hour%1)*60))
    if d.port then
        pulse.Text="Skyport"
        manta.Text=stamp.."  •  R"..d.r
        if pulseBox:GetAttribute("Tint")~="blue" then K.color(pulseBox,"blue") pulseBox:SetAttribute("Tint","blue") end
        local pad=d.pad
        if pad then
            local rank,multi,rate,ok,paid=R.tier(d,pad)
            if ok then
                objective("Training",R.Tracks[pad][1].."   •   +"..rate.." coins / 6s","lime")
                pulse.Text=string.format("Training %gx",multi)
                manta.Text="Payout in "..math.max(0,math.ceil((d.nextTick or t)-t)).."s"
            else
                objective("Lock",d.r<rank and ("Requires rebirth "..rank) or (R.Tracks[pad][1].." pass required"),"rose")
            end
        else objective("Skyport","Shops ahead  •  Stand on a pad","aqua") end
        return
    end
    local w=d.world
    local r=R.radius(t,w)
    local passed=marked[w]==math.floor(t/R.period(w))
    local active=ending>t
    manta.Text=active and "2x coins   "..math.ceil(ending-t).."s" or "Manta   "..charge.." / "..R.Charge
    if not d.trial then
        local delta=math.max(0,math.floor(t-d.snapshot))
        local lines={manta.Text,stamp.."   •   R"..d.r}
        if d.rushUntil>t then table.insert(lines,"2x gems  "..math.ceil(d.rushUntil-t).."s") end
        if d.guard>0 then table.insert(lines,"Guard  x"..d.guard) end
        if d.boost>delta then table.insert(lines,"2x pay  "..(d.boost-delta).."s") end
        if d.magnet>delta then table.insert(lines,"Magnet  "..(d.magnet-delta).."s") end
        manta.Text=lines[1+math.floor(clock/2.5)%#lines]
    end
    local approaching=not passed and not d.trial and dist>R.Vault and r>=0 and dist>=r-1
    local warning=not d.trial and not passed and r>=-36 and r<0
    pulse.Text=d.trial and "Time trial" or passed and "Ring passed" or r<0 and "Ring in "..math.ceil(-r/12).."s" or dist<=R.Vault and "Safe!" or approaching and "Ring coming" or "Ring passed"
    if warning or approaching then
        if pulseBox:GetAttribute("Tint")~="rose" then K.color(pulseBox,"rose") K.burst(pulseBox) pulseBox:SetAttribute("Tint","rose") end
    elseif pulseBox:GetAttribute("Tint")~="violet" then K.color(pulseBox,"violet") pulseBox:SetAttribute("Tint","violet") end
    if d.trial then
        local tr=d.trial
        local sec=tr.start==0 and "Move to start" or math.max(0,math.ceil(R.TrialLimit-t+tr.start)).."s left"
        objective("Trials","Gate "..(tr.next-1).."/8    •    "..sec,"violet")
    elseif approaching and dist-r<=6.5 then objective("Pulse","Jump now!","rose")
    elseif d.bag>0 then
        objective("Cash",(d.bag==R.cap(d) and "Full! " or "").."Bank at center  +"..fmt(R.bank(d,active)),"mint")
    elseif d.unlocked<3 and d.coins>=R.prices[d.unlocked+1] then objective("Atlas","Atlas  •  Unlock "..R.names[d.unlocked+1],"amber")
    elseif d.unlocked==3 and d.coins>=R.goal(d) then objective("Rebirth","Atlas  •  Rebirth ready","violet")
    elseif d.total>=R.goalSparks(d.claims) then objective("Rewards","Menu  •  Claim milestone gems","pink")
    elseif d.pet==0 and d.gems>=4 and d.pets[1]==0 then objective("Pets","Menu  •  Hatch your first pet","violet")
    else objective("Spark",d.total<6 and "Collect more crystals" or "Gold gives 2 sparks","blue") end
end
return UI
