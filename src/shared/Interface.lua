-- Stormkeepers | Sunrise. MainHUD is the single source for button, type and window artwork.
local Players=game:GetService("Players")
local P=Players.LocalPlayer
local S=game:GetService("ReplicatedStorage")
local R=require(S:WaitForChild("Rules"))
local K=require(S:WaitForChild("Skin"))
local Kit=require(S:WaitForChild("SkyHUD"))
local SkillTree=require(S:WaitForChild("SkillTree"))
local E=S:WaitForChild("Storm")
local Input=game:GetService("UserInputService")
local Gui=game:GetService("GuiService")

local U,V,C=UDim2.new,Vector2.new,Color3.fromHex
local mid,right=Enum.TextXAlignment.Center,Enum.TextXAlignment.Right
local white,gold,green,pink=C("FFFFFF"),C("FFED65"),C("9BFF71"),C("FF7183")
local new,write,icon,group=K.new,K.write,K.icon,K.group
local UI={}
local d,charge,ending,page,book,body,preview,compact,portrait
local open,close,resize,returnTo,visit
local focus,roster,glints={},{},{}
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
-- The dimmer fills the physical screen while controls stay within the device safe area.
local dimmer=new(P.PlayerGui,"ScreenGui",{Name="MenuShade",ResetOnSpawn=false,DisplayOrder=4,
    ScreenInsets=Enum.ScreenInsets.None,ClipToDeviceSafeArea=false})
local shade=new(dimmer,"TextButton",{Name="Dim",Size=U(1,0,1,0),Visible=false,AutoButtonColor=false,Text="",
    BackgroundColor3=C("070521"),BackgroundTransparency=.36,BorderSizePixel=0,Selectable=false})
local function box(parent,name,w,h)
    local a=group(parent,name,0,0,w,h,3)
    new(a,"UIScale",{Name="Fit",Scale=1})
    return a
end
local function place(a,ax,ay,x,y,s)
    a.AnchorPoint=V(ax,ay) a.Position=U(ax,x,ay,y) a.Fit.Scale=s
end
local function pill(parent,name,w,h)
    local frame=new(parent,"Frame",{Name=name,Size=U(0,w,0,h),BackgroundColor3=C("11182D"),BackgroundTransparency=.13,BorderSizePixel=0})
    new(frame,"UICorner",{CornerRadius=UDim.new(0,h/2)})
    new(frame,"UIStroke",{Thickness=1.4,Color=C("BACFFF"),Transparency=.62})
    return frame
end
local front=box(hud,"Satchel",165,43)
local bag=pill(front,"Bag",165,43)
icon(bag,"Gear",6,3,35)
local count=write(bag,"Count",43,2,110,25,"",17,white,mid)
local fill=K.meter(bag,48,29,99,5,green)
local pulseRoot=box(hud,"Pulse",173,45)
local pulseBox=pill(pulseRoot,"Timer",173,45)
icon(pulseBox,"Pulse",7,6,32)
local pulse=write(pulseBox,"Countdown",40,2,122,22,"",17,white,mid)
local manta=write(pulseBox,"Manta",38,23,125,17,"",14,gold,mid)
local goalRoot=box(hud,"Next",284,37)
local banner=pill(goalRoot,"Target",284,37)
local emblem=icon(banner,"Spark",7,4,29)
local goal=write(banner,"Objective",40,3,232,30,"",17,white,mid)
-- Keep a directional cue on screen even when the next target is behind the player.
local route=box(gui,"Bearing",56,56)
route.ZIndex=3 route.Visible=false
local pointer=new(route,"ImageLabel",{Name="Pointer",Size=U(1,0,1,0),BackgroundTransparency=1,
    Image="rbxassetid://138607415074650",ScaleType=Enum.ScaleType.Fit,AnchorPoint=V(.5,.5),Position=U(.5,0,.5,0)})
local function hint(tile,key)
    local flag=K.surface(tile,"Key",tile.Size.X.Offset-18,-5,21,21,"FCFAFF","C2B9E4","332949",6,10)
    write(flag,"Shortcut",0,0,21,21,key,14,C("30274A"),mid).TextOutline.Enabled=false
end
local function tab(parent,name,title,x,y,w,h,key,fn)
    local tile=K.surface(parent,name.."Button",x,y,w,h,"323359","17192F","756FA6",14,4)
    tile.AnchorPoint=V(.5,.5) tile.Position=U(0,x+w/2,0,y+h/2)
    local pic=icon(tile,name,(w-h*.63)*.5,2,h*.63)
    new(pic,"UIAspectRatioConstraint",{AspectRatio=1})
    write(tile,"Label",2,h*.61,w-4,h*.35,title,15,white,mid)
    if key then hint(tile,key) end
    K.bind(tile,fn)
    return tile
end
local menuRoot=box(hud,"GameMenu",490,72)
local dock=K.surface(menuRoot,"Dock",0,0,490,72,"232448","100E22","878AC3",21)
dock.BackgroundTransparency=.12
local tabs={}
for i,v in ipairs({{"Shop","Shop"},{"Gear","Gear"},{"Progress","Quests"},{"Pets","Pets"},{"Skills","Skills"}}) do
    tabs[i]=tab(dock,v[1],v[2],7+(i-1)*96,5,91,62,tostring(i),go(v[1]))
end
local ready=K.surface(tabs[3],"Ready",0,-2,17,17,"FF9081","F03155","3D163F",9,12)
write(ready,"Bang",0,0,17,17,"!",14,white,mid)
local menu=K.action(menuRoot,"Leave","Leave",162,10,166,51,"rose",act("cancel"))
local quick=box(hud,"Shortcuts",83,297)
tab(quick,"Menu","More",0,0,82,66,"M",go("Menu"))
local travel=tab(quick,"Skyport","Skyport",0,76,82,66,"V",function() visit() end)
tab(quick,"Courses","Play",0,152,82,66,"U",go("Courses"))
local fair=tab(quick,"Heist","Sky Fair",0,228,82,66,nil,act("course",5))
local swap=tab(quick,"Spark","Sparks",0,228,82,66,"Y",act("switch"))
local side=box(hud,"Travel",88,297)
local ascend=tab(side,"Rebirth","Rebirth",0,0,86,66,"R",go("Rebirth"))
tab(side,"Atlas","Atlas",0,76,86,66,"N",go("Atlas"))
tab(side,"Arts","Powers",0,152,86,66,"L",go("Arts"))
local power=tab(side,"Cast","Cast",0,228,86,66,"Z",function()
    if d.port then open("Training")
    elseif (d.cooldown or 0)>workspace:GetServerTimeNow() then K.shake(side.CastButton)
    else send("cast") end
end)
local utilities=box(hud,"Utilities",120,56)
local crown=tab(utilities,"Crown","Admin",0,0,55,55,nil,go("Owner"))
tab(utilities,"Settings","Options",65,0,55,55,nil,go("Settings"))
local mini=box(hud,"Coins",166,92)
local function wallet(key,y,fn)
    local bar=pill(mini,key,166,41)
    bar.Position=U(0,0,0,y)
    icon(bar,key,4,3,34)
    local value=write(bar,"Amount",40,1,84,39,"0",20,white,mid)
    K.action(bar,"More","+",126,3,36,36,"lime",fn)
    return value
end
local money=wallet("Coin",0,function() open("Shop") Kit.section(2) end)
local pocketGems=wallet("Gem",48,go("Progress"))
local stats=box(hud,"Mastery",217,60)
local ring=K.surface(stats,"Ring",0,0,55,55,"844DF2","382177","B2A4FF",28)
new(ring,"UIAspectRatioConstraint",{AspectRatio=1})
local level=write(ring,"Level",1,1,53,53,"1",22,white,mid)
local xpText=write(stats,"XP",65,1,155,26,"",16,white)
local xpBar=K.meter(stats,65,31,149,8,C("A88DFF"))
local health=K.meter(stats,65,47,149,5,green)
local energy=K.meter(stats,65,57,149,4,C("57CCFF"))
local function short(n)
    if n>=1000 and n<1e6 then return string.format("%.1fK",n/1000) end
    return fmt(n)
end
local announcements=new(P.PlayerGui,"ScreenGui",{Name="StormAnnouncements",ResetOnSpawn=false,DisplayOrder=30,
    ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local tipBox=box(announcements,"Feedback",302,38)
tipBox.ZIndex=15 tipBox.Visible=false
local toast=pill(tipBox,"Toast",302,38)
local tipIcon=icon(toast,"Star",7,4,30)
local tipText=write(toast,"Message",41,2,249,34,"",17,gold,mid)
local function tip(text,color,seconds,key)
    K.picture(tipIcon,key or "Star")
    tipText.Text=text tipText.TextColor3=color or gold
    hideAt=clock+(seconds or 1.8) tipBox.Visible=true goalRoot.Visible=false
    K.burst(toast)
end
-- Server messages float above play and menus without obscuring the character.
local notice=box(announcements,"Announcement",860,106)
notice.AnchorPoint=V(.5,.5) notice.Position=U(.5,0,.34,0) notice.Visible=false
local panel=group(notice,"Message",430,53,860,106,3)
panel.AnchorPoint=V(.5,.5)
local halo=new(panel,"ImageLabel",{Name="Glow",Size=U(1.25,0,1.8,0),Position=U(.5,0,.58,0),AnchorPoint=V(.5,.5),
    BackgroundTransparency=1,Image="rbxassetid://102527559853138",ImageTransparency=.28,ImageColor3=C("8B4AFF"),ZIndex=1})
local badge=group(panel,"Sender",328,0,204,30,3)
icon(badge,"Crown",12,0,31)
local sender=write(badge,"Name",47,0,148,30,"FROM ADMIN",19,gold,mid)
local shadow=write(panel,"Shadow",0,35,860,71,"",37,C("281338"),mid,4)
local headline=write(panel,"Headline",0,30,860,71,"",37,white,mid,5)
shadow.TextOutline.Thickness=5 headline.TextOutline.Thickness=3.6
new(headline,"UIGradient",{Rotation=90,Color=ColorSequence.new(white,C("EAB3FF"))})
local announceUntil=0
local function announce(text)
    announceUntil=clock+5.5
    headline.Text=string.upper(text):gsub("! ","!\n",1)
    shadow.Text=headline.Text
    notice.Visible=true panel.Position=U(.5,0,.5,K.reduced and 0 or 14)
    K.tw(panel,.36,{Position=U(.5,0,.5,0)},true) K.burst(panel)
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
-- One direct action on each island. The encounter temporarily takes over the dock.
local islandUI={}
do
    local lobby=box(hud,"Island",282,76)
    local garden=box(hud,"PetGarden",218,43)
    local sell=K.action(garden,"Visit","",0,0,218,43,"violet",act("garden"))
    local launch=K.action(lobby,"Start","",0,0,282,49,"aqua",act("island","start"))
    local summary=write(lobby,"Summary",-14,49,310,26,"",17,white,mid)
    local top=box(hud,"Challenge",400,76)
    local plaque=K.surface(top,"Status",0,0,400,70,"292443","121830","A89BEC",18)
    local title=write(plaque,"Title",10,4,380,26,"",22,gold,mid)
    local hintText=write(plaque,"Hint",10,31,380,24,"",17,white,mid)
    local bar=K.meter(plaque,18,56,364,6,green)
    local exit=box(hud,"Exit",108,43)
    K.action(exit,"Leave","Leave",0,0,108,43,"rose",act("cancel"))
    local controls=box(hud,"Controls",462,67)
    local track=K.surface(controls,"Water",0,11,270,45,"166089","10233A","8DE2FF",16)
    local zone=K.surface(track,"Catch",0,5,48,35,"9DFF7F","15BB73","BCFFAD",10)
    local needle=K.surface(track,"Needle",0,-4,8,53,"FFFFFF","FFF8A6","122443",4,12)
    local function play()
        local action=d.encounter and ({"reel","strike","replay"})[d.world] or "start"
        send("island",action)
    end
    local action=K.action(controls,"Play","",286,3,176,61,"lime",play)
    local notes={}
    for i,theme in ipairs({"aqua","pink","amber","mint"}) do
        notes[i]=K.action(controls,"Note"..i,tostring(i),(i-1)*71,3,64,61,theme,act("island",i))
    end
    local buttonNames={"DPadLeft","DPadUp","DPadDown","DPadRight"}
    local keyNames={"One","Two","Three","Four"}
    local function color(key)
        if action:GetAttribute("Tint")~=key then
            action:SetAttribute("Tint",key) K.color(action,key)
        end
    end
    function islandUI.key(key,used)
        if page or not R.island(d) then return false end
        if d.encounter then
            if key==Enum.KeyCode.M or key==Enum.KeyCode.ButtonB or key==Enum.KeyCode.X then send("cancel")
            elseif d.world==3 then
                for i,name in ipairs(keyNames) do
                    if key.Name==name or key.Name==buttonNames[i] then send("island",i) return true end
                end
            end
        elseif key==Enum.KeyCode.C or key==Enum.KeyCode.ButtonR3 then
            send("garden") return true
        elseif key==Enum.KeyCode.Y or key==Enum.KeyCode.ButtonL3 then
            send("switch") return true
        end
        if R.feature(d) and ((key==Enum.KeyCode.F and not used) or key==Enum.KeyCode.ButtonX) then
            play() return true
        end
        return d.encounter~=nil
    end
    function islandUI.layout(w,h,margin,gs)
        place(lobby,.5,0,0,margin,gs)
        local scale=math.min(1,w/830,h/596)
        place(garden,0,0,margin,margin+67*scale,.92*scale)
        if compact and not portrait then
            place(top,0,0,margin,margin,math.min(.84,w/940,h/432))
        else
            place(top,.5,0,0,margin,math.min(1,(w-24)/630,h/432))
        end
        place(exit,1,0,-margin,margin,math.min(1,w/675,h/385))
        place(controls,.5,1,0,-margin,math.min(1.15,(w-28)/462,h/402,portrait and 1 or w/755))
    end
    function islandUI.show()
        local active=d and d.encounter~=nil or false
        local featured=d and R.feature(d) or false
        lobby.Visible=featured and not active
        garden.Visible=lobby.Visible
        if garden.Visible then
            local control=pad() and "R3  " or Input.KeyboardEnabled and "C  " or ""
            sell.Label.Text=control.."Garden  •  "..(d.autoCollect and "Auto" or d.nectar>0 and ("Sell "..short(R.nectarValue(d))) or "+"..R.nectarRate(d).."/12s")
        end
        top.Visible=active exit.Visible=active controls.Visible=active
        pulseRoot.Visible=not featured
        goalRoot.Visible=not featured and not tipBox.Visible
        if not d then return end
        fair.Visible=not R.island(d) swap.Visible=R.island(d)
        if swap.Visible then
            swap.Label.Text=featured and "Sparks" or ({"Fishing","Titan","Chimes"})[d.world]
            K.picture(swap.Icon,featured and "Spark" or ({"Tidegarden","Fire","Trails"})[d.world])
        end
        if lobby.Visible then
            K.color(launch,({"mint","amber","violet"})[d.world])
        end
        if active then
            track.Visible=d.world==1
            for _,b in ipairs(notes) do b.Visible=d.world==3 end
            action.Position=U(0,d.world==2 and 231 or 374,0,33.5)
        end
    end
    function islandUI.frame(t)
        local w,a=d.world,d.encounter
        local shortcut=pad() and "X  •  " or Input.KeyboardEnabled and "F  •  " or ""
        if not a then
            launch.Label.Text=shortcut..({"Cast a line","Fight the titan","Play sky chimes"})[w]
            local nextIsland=d.unlocked<3 and d.coins>=R.prices[d.unlocked+1]
            local avatar=root()
            local inGarden=w==1 and avatar and (avatar.Position-Vector3.new(0,3,R.plotZ)).Magnitude<8
            summary.Visible=not inGarden
            summary.Text=nextIsland and ("Atlas  •  Visit "..R.names[d.unlocked+1])
                or R.names[w].."  •  Wins  "..d.wins[w]
            return
        end
        if w==1 then
            local def=R.fish[a.fish]
            local pos,hit=R.reel(a,t)
            local missed=t<(a.miss or 0)+.45
            title.Text=def[1].."   •   "..a.step.." / "..def[3]
            hintText.Text=missed and "Missed! Wait for green" or "Reel when the line crosses green"
            zone.Position=U(0,10+250*(a.target-def[5]),0,5)
            zone.Size=U(0,500*def[5],0,35)
            needle.Position=U(0,6+250*pos,0,-4)
            bar.Size=U(a.step/def[3],0,1,0) bar.BackgroundColor3=C("77FFBF")
            color(hit and "lime" or missed and "rose" or "blue")
            action.Label.Text=shortcut..(hit and "Reel!" or "Reel")
        elseif w==2 then
            local left=math.max(0,a.slam-t)
            local player=root()
            local safe=player and R.safeLane(a,player.Position.X-500,player.Position.Z)
            local where=({"LEFT","CENTER","RIGHT"})[a.lane+2]
            title.Text="Magma titan   "..(a.hp-a.step).." HP    •    Lives  "..a.lives
            hintText.Text=(safe and (a.shot and "Hold your lane" or "Fire from the mint lane!") or "Move to "..where)
                ..string.format("   •   Slam in %.1fs",left)
            bar.Size=U(math.min(1,left/a.period),0,1,0) bar.BackgroundColor3=safe and green or pink
            action.Label.Text=a.shot and "Charging" or shortcut.."Strike"
            color(a.shot and "stone" or safe and "lime" or "amber")
        else
            local note,canPlay=R.chime(a,t)
            title.Text="Sky chimes   •   "..a.step.." / "..#a.notes
            hintText.Text=canPlay and "Repeat the melody in order" or note and ("Listen   •   "..note)
                or (a.mistake and t<a.show and "Try again  •  Watch the lights" or "Watch the lights")
            bar.Size=U(a.step/#a.notes,0,1,0) bar.BackgroundColor3=C("DDB2FF")
            for i,b in ipairs(notes) do
                b.Label.Text=pad() and ({"←","↑","↓","→"})[i] or tostring(i)
                local lit=canPlay or note==i
                if b:GetAttribute("Lit")~=lit then
                    b:SetAttribute("Lit",lit)
                    b.ButtonBackground.BackgroundColor3=(canPlay or note==i) and white or C("735189")
                    if note==i then K.burst(b.Label) end
                end
            end
            action.Label.Text=canPlay and shortcut.."Replay" or "Listen"
            color(canPlay and "violet" or "stone")
        end
    end
end
local function visibility()
    local teaching=d and d.lesson~=nil
    if page or not d then route.Visible=false end
    lesson.Visible=not page and skippable() and true or false
    hud.Visible=d~=nil and not page and not teaching
    islandUI.show()
    local live=d and not d.trial and not d.run and not d.encounter
    crown.Visible=live and d.owner or false
    utilities.Visible=live and not compact or false
    side.Visible=live or false quick.Visible=live or false
    dock.Visible=live or false menu.Visible=not live and not (d and d.encounter)
    mini.Visible=live or false
    stats.Visible=live or false front.Visible=live and not R.feature(d) or false
    for _,root in ipairs({dock,quick,side}) do
        for _,b in ipairs(root:GetChildren()) do
            local k=b:FindFirstChild("Key")
            if k then k.Visible=not compact and Input.KeyboardEnabled end
        end
    end
    if d then
        travel.Label.Text=d.port and "Return" or "Skyport"
        ready.Visible=d.total>=R.goalSparks(d.claims)
        local lv=R.rank(d)
        level.Text=tostring(lv)
        xpText.Text=lv==100 and "MAX MASTERY" or short(d.xp).." / "..short(10*lv^2).." XP"
        K.tw(xpBar,.24,{Size=U(lv==100 and 1 or (d.xp-10*(lv-1)^2)/(10*(2*lv-1)),0,1,0)})
        K.afford(ascend,ascend.Icon,ascend.Label,d.coins>=R.goal(d) and d.unlocked==3)
    end
end
local function fitBook()
    if not book or page=="Skills" then return end
    local size=gui.AbsoluteSize
    book.PopScale.Scale=math.min(1.27,(size.X-28)/book.Size.X.Offset,(size.Y-28)/book.Size.Y.Offset)
end
resize=function()
    local size=gui.AbsoluteSize
    local w,h=size.X,size.Y
    if w<2 or h<2 then return end
    local prior,oldCompact=portrait,compact
    compact=w<800 or h<478
    portrait=w<572 and h>w
    Kit.resize(size,compact)
    local margin=compact and 9 or 16
    local f=math.min(1,w/830,h/596)
    place(stats,0,0,margin,margin,f)
    place(front,0,0,margin,margin+67*f,f*.89)
    place(mini,1,0,-margin,margin,f)
    local gs=math.min(1,w/940,h/570)
    local gy=margin
    place(goalRoot,.5,0,0,gy,gs)
    place(pulseRoot,.5,0,0,gy+41*gs,gs*.84)
    islandUI.layout(w,h,margin,gs)
    local tileScale=math.clamp(math.min(w/1110,h/638),.38,.9)
    local inset=compact and -h*.04 or 0
    place(quick,0,.5,margin,inset,tileScale)
    place(side,1,.5,-margin,inset,tileScale)
    place(utilities,1,1,-margin,-margin,math.min(.95,tileScale+.1))
    place(menuRoot,.5,1,0,-margin,math.min(1.08,w*.57/490,h/496))
    local cscale=math.min(1.22,(w-24)/516,h/365)
    place(coach,.5,0,0,margin,cscale)
    if w>885 then
        place(skipRoot,1,0,-16,margin,1)
    else
        place(skipRoot,1,0,-margin,margin+99*cscale+10,math.min(.94,math.max(.78,cscale)))
    end
    notice.Fit.Scale=math.min(1.16,(w-56)/860,h/488)
    place(tipBox,.5,0,0,page and 5 or gy,gs)
    visibility()
    if book and prior~=nil and (prior~=portrait or oldCompact~=compact) then open(page,true) else fitBook() end
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
local prices={}
local function clear()
    table.clear(prices)
    if book then book:Destroy() end
    anim=nil book=nil body=nil preview=nil roster={} focus={} glints={}
    Gui.SelectedObject=nil
end
close=function()
    if d and d.lesson==4 then send("lesson","finish") return end
    clear()
    page=nil shade.Visible=false hideAt=0 tipBox.Visible=false
    Kit.show(nil) resize()
    skip.HitTarget.Selectable=false
end
shade.Activated:Connect(function() if page~="Lesson" then close() end end)
local width,height,rowsize,paired
local function action(key,label,x,y,w,h,theme,fn)
    local a=K.action(body,key,label,x,y,w,h,theme,fn)
    if fn then add(a.HitTarget) end
    return a
end
local function row(j,key,title,sub,caption,fn,theme)
    local h=rowsize-12
    local pair=paired and j<=6
    local y=14+(paired and math.floor((j-1)/2) or j-1)*rowsize
    local w=pair and (width-44)*.5 or width-32
    local x=pair and j%2==0 and w+28 or 16
    local amount,unit=(caption or ""):gsub(",",""):match("^(%d+) (%a+)$")
    local price=(unit=="coins" or unit=="gems") and tonumber(amount)
    local requirement=caption and (caption:match("^Rank ") or caption:match("^Bank ") or caption=="Trial" or caption=="Visit Ember")
    local card
    local function tap()
        if requirement or (price and d[unit]<price) then
            K.shake(card)
            local missing=price and (fmt(price-d[unit]).." more "..unit)
            tip(requirement and (caption=="Trial" and sub or caption:match("^Rank") and "Earn rank XP from courses or banking" or caption)
                or (unit=="coins" and "Bank sparks for " or "Collect pink crystals for ")..missing,pink,2.5)
            return
        end
        if fn then fn() end
    end
    card=K.strip(body,key,title,sub,caption,theme or "blue",w,h,x,y,portrait or pair,(fn or requirement) and tap or nil)
    if fn or requirement then add(card) end
    if price or requirement then
        local function check()
            K.afford(card,card:FindFirstChild("Preview") or card.Icon,card.Value.Label,not requirement and d[unit]>=price)
        end
        table.insert(prices,check) check()
    end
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
local function offersAtPasses()
    open("Shop")
    Kit.toPasses()
end
visit=function()
    if d.bag>0 then tip("Bank your sparks before travelling",gold) return end
    send("port",not d.port)
end
local function viewport(surface,item,x,y,w,h,depth,form)
    local v=new(surface,"ViewportFrame",{Name="Preview",Position=U(0,x,0,y),Size=U(0,w,0,h),BackgroundTransparency=1,Ambient=C("DBDAEC"),LightColor=C("FFF1D3"),LightDirection=Vector3.new(-.4,-1,-1),ZIndex=6})
    local camera=new(v,"Camera",{FieldOfView=36})
    v.CurrentCamera=camera
    camera.CFrame=CFrame.new(Vector3.new(0,.65,depth),Vector3.new(0,.26,0))
    local mesh=form and K.companion(tonumber(item:match("%d+")),form) or S.Art[item]:Clone()
    mesh.Parent=v mesh:PivotTo(CFrame.new())
    return v,mesh
end
local source="wild"
local function petGrid()
    local choices={{"wild","Wild","mint"}}
    if d.paidRandom then
        table.insert(choices,{"coins","Coins","amber"})
        table.insert(choices,{"gems","Gems","pink"})
        table.insert(choices,{"eggs","Prism","violet"})
    end
    if not d.paidRandom then source="wild" end
    local left=portrait and 159 or 218
    local space=width-left-26
    local cw=(space-10)/2
    local ch=(height-91)/3
    local showcase=K.surface(body,"Showcase",13,12,left-9,height-26,"7046B7","201E53","B797FC",18)
    local w=left-9
    local y=height-26
    local kind=({wild="Wild Egg",coins="Coin Egg",eggs="Prism Egg",gems="Gem Egg"})[source]
    local tint=({wild="mint",coins="amber",eggs="violet",gems="pink"})[source]
    write(showcase,"Type",6,6,w-12,35,kind,25,gold,mid)
    local sz=math.min(y-235,w-10)
    local v,m=viewport(showcase,"Egg"..(source=="eggs" and 6 or source=="wild" and 2 or 5),(w-sz)*.5,39,sz,sz,6.2)
    anim={mode="look",mesh=m}
    local details="Garden  +"..R.nectarRate(d).." nectar / 12s\n3 copies auto-fuse"
    write(showcase,"Source",6,sz+39,w-12,42,details,16,white,mid)
    local function rollText(q)
        local cost=R.hatchPrice(d,source,q)
        if source=="coins" or source=="gems" then return cost.." "..source end
        return "Open "..q
    end
    local price=R.hatchPrice(d,source,1)
    local can=d[source]>=price
    local function needEggs()
        K.shake(showcase)
        tip(source=="coins" and "Sell nectar in your garden" or source=="wild" and "Earn Wild Eggs from Play" or source=="eggs" and "Prism Eggs are in Shop" or "Pick up pink gems or claim a quest",pink,2.4)
    end
    local openText=can and rollText(1) or source=="eggs" and "Get Prism Eggs" or source=="wild" and "Win Wild Eggs" or "Need "..rollText(1)
    local launch=can and act("roll",source) or source=="eggs" and function() open("Shop") Kit.section(1) end or source=="wild" and go("Courses") or needEggs
    local single=K.action(showcase,"Hatch",openText,9,y-172,w-18,54,"lime",launch)
    K.afford(single,v,single.Label,can)
    add(single.HitTarget)
    if not d.paidRandom and d.eggs>0 and d.policyReady then
        add(K.action(showcase,"Exchange","1 Prism → 10 gems",9,y-112,w-18,49,"amber",act("redeemEgg")).HitTarget)
    else
        local triple=d.triple and d[source]>=R.hatchPrice(d,source,3)
        local multi=(source=="coins" or source=="gems") and ("3 • "..rollText(3)) or "Open 3"
        local button=K.action(showcase,"Triple",d.triple and multi or "Triple Hatch",9,y-112,w-18,49,tint,
            d.triple and (triple and act("roll3",source) or needEggs) or offersAtPasses)
        K.afford(button,nil,button.Label,triple==true)
        add(button.HitTarget)
    end
    local toggle=K.action(showcase,"Info","View odds",9,y-57,w-18,46,"blue",function()
        local tableView=body:FindFirstChild("OddsTable")
        if tableView then tableView:Destroy() showcase.Info.Label.Text="View odds" body.Collection.Visible=true
        else
            local sheet=K.odds(body,space,height-28)
            sheet.Position=U(0,left+13,0,13)
            showcase.Info.Label.Text="My pets" body.Collection.Visible=false
        end
    end)
    add(toggle.HitTarget)
    local collection=group(body,"Collection",left+13,12,space,height-26,4)
    local step=(space+8)/#choices
    for i,vv in ipairs(choices) do
        local key=vv[1]
        local tile=K.action(collection,key,vv[2].."  "..short(d[key]),step*(i-1),0,step-8,44,key==source and vv[3] or "stone",function()
            source=key open("Pets",true)
        end)
        add(tile.HitTarget)
    end
    for i,a in ipairs(R.Eggs) do
        local id=i
        local lv=d.pets[i]
        local form=R.bestForm(d,i)
        local equipped=d.pet==i
        local panel=K.surface(collection,"Pet"..i,(i-1)%2*(cw+10),54+math.floor((i-1)/2)*(ch+7),cw,ch,
            ({"9B6625","177F7D","AF3F44","196EA0","783ABD","B43387"})[i],"221D42",equipped and "75FF97" or a[8],13)
        local size=math.min(cw*.47,ch-4)
        local view,model=viewport(panel,"Buddy"..id,0,(ch-size)/2,size,size,7.65,form)
        K.afford(panel,view,nil,lv>0)
        local x=size-1
        local room=cw-x-4
        local label=lv>0 and (a[1].." Lv "..lv..(lv>=3 and " • F"..R.fusion(lv) or "")) or a[1]
        write(panel,"Nameplate",x,3,room,ch*.26,label,19,white,mid)
        write(panel,"Rarity",x,ch*.27,room,ch*.23,R.rarity[i].." • 1 in "..(200/R.weights[i]),14,C(a[8]),mid)
        write(panel,"Mutation",x,ch*.51,room,ch*.20,lv>0 and R.forms[form][1].." +"..(R.petGain(id,lv)+R.forms[form][3]).."%" or "Undiscovered",14,white,mid)
        write(panel,"Equip",x,ch*.73,room,ch*.22,equipped and "Equipped" or lv>0 and "Equip" or R.weights[i]/2 .."%",15,equipped and green or gold,mid)
        add(K.bind(panel,lv>0 and act("equip",id) or function()
            K.shake(panel) K.burst(single)
            tip("Open an egg for a 1 in "..(200/R.weights[i]).." chance",gold)
        end))
    end
end
local function hatchReveal()
    local items={}
    local n=#won
    local w=(width-24)/n
    local sz=math.min(w-6,height-183)
    for j,result in ipairs(won) do
        local x=12+(j-.5)*w
        local flash=S.ConsoleArt.WinFX:Clone()
        flash.Visible=true flash.AnchorPoint=V(.5,.5) flash.ImageTransparency=.32
        flash.Size=U(0,sz,0,sz) flash.Position=U(0,x,0,sz*.5+11) flash.ZIndex=2 flash.Parent=body
        local v,m=viewport(body,"Egg"..result.id,x-sz/2,10,sz,sz,7.6)
        local label=write(body,"Result",x-w*.5,sz+8,w,35,"Hatching…",23,gold,mid)
        local gain=write(body,"Odds",x-w*.5,sz+42,w,55,"",17,white,mid)
        items[j]={v=v,m=m,flash=flash,result=result,label=label,gain=gain}
    end
    anim={mode="reveal",start=clock,items=items}
    action("Done","My pets",width*.26,height-73,width*.48,58,"lime",go("Pets"))
end
local function animateReward()
    if not anim then return end
    if anim.mode=="look" then
        if not K.reduced then anim.mesh:PivotTo(CFrame.new(0,.09*math.sin(clock*3),0)*CFrame.Angles(.04,.32*math.sin(clock*1.85),.08)) end
        return
    end
    local elapsed=K.reduced and 3 or clock-anim.start
    for j,item in ipairs(anim.items) do
        local t=math.max(0,elapsed-(j-1)*.15)
        item.flash.Rotation=elapsed*31
        if t<.85 then
            item.m:PivotTo(CFrame.new(0,.17*math.abs(math.sin(t*11)),0)*CFrame.Angles(0,.32*math.sin(t*8),.4*t*math.sin(t*31)))
        elseif not item.shown then
            local r=item.result
            item.shown=true item.m:Destroy()
            item.m=K.companion(r.id,r.form) item.m.Parent=item.v item.m:PivotTo(CFrame.new())
            local f=R.forms[r.form]
            item.flash.ImageColor3=C(f[4])
            item.label.Text=f[1].." "..R.Eggs[r.id][1]
            item.label.TextColor3=C(f[4])
            item.gain.Text=R.rarity[r.id].." • 1 in "..(200/R.weights[r.id]).."\n"..(r.full and "Max level • +1 gem" or (r.level%3==0 and "Fused! +"..r.id.." nectar" or "Level "..r.level)).." • "..f[2]/2 .."% form"
            K.burst(item.v)
        elseif not K.reduced then
            item.m:PivotTo(CFrame.Angles(0,.28*math.sin(t*3),.07*math.sin(t*5)))
        end
    end
end
local function smith()
    for i,v in ipairs(R.Charms) do
        local lv=d[v[2]]
        local cost,need=R.charmCost(d,i)
        local ready=lv<3 and d.total>=need
        local stat=v[3].."  +"..lv*v[4]..(lv<3 and " → +"..(lv+1)*v[4] or "").." "..v[5]
        row(i,v[7],v[1].."   "..lv.."/3",d.total<need and "Bank "..(need-d.total).." more sparks" or stat,lv==3 and "Max" or ready and cost.." gems" or "Bank "..need,ready and act("forge",i) or nil,({"aqua","violet","amber"})[i])
    end
    row(4,"Gem",fmt(d.gems).." gems","Runes stay after rebirth. Find pink gems on the islands.","Progress",go("Progress"),"pink")
end
local function progress()
    local goal=R.goalSparks(d.claims)
    local L=d.total>=goal
    row(1,"Rewards","Bank "..goal.." sparks",fmt(d.total).." banked  •  "..R.prize(d.claims).." gems",L and "Claim" or "In progress",L and act("claim",d.claims) or nil,"lime")
    local rank=R.rank(d)
    row(2,"Arts","Mastery  •  Rank "..rank,rank<100 and fmt(d.xp).." / "..fmt(10*rank^2).." XP   •   +"..(rank-1).."% bank" or "Max rank  •  +99% bank",nil,nil,"aqua")
    row(3,"Courses","Adventure record",d.clears.." clears   •   "..d.heists.." eggs stolen",nil,nil,"violet")
    row(4,"Rebirth","Rebirth "..d.r.."  •  "..string.format("%.2fx",R.mult(d)).." pay","Next rebirth costs "..fmt(R.goal(d)).." coins at Aurora Crown.",nil,nil,"amber")
end
local function portPage()
    row(1,"Skyport",d.port and "Return to the islands" or "Visit Skyport",d.port and R.names[d.world] or "Explore three shops and the training court.",d.port and "Return" or "Travel",visit,"aqua")
    row(2,"Pets","Hatchery","Roll for pets and rare mutations.","Eggs",go("Pets"),"pink")
    row(3,"Training","Training blocks","Stand on an unlocked pad. Earn coins every 6 seconds.","Pads",go("Training"),"violet")
    row(4,"Passes","Pass counter","Triple Hatch and advanced training pads.","Passes",offersAtPasses,"amber")
end
local function training()
    local best=0
    for i=1,#R.Tracks do local _,_,reward,ok=R.tier(d,i) if ok then best=math.max(best,reward) end end
    row(1,"Training","Training court",best==0 and "Free pads start at rebirth 1. Passes work immediately." or "Best pad  •  +"..best.." coins every 6s",d.port and "Return" or "Travel",visit,"blue")
    row(2,"Star","Free pads","1, 2, 4, 6, 8, 10, then every 2 rebirths on Infinite.",nil,nil,"lime")
    row(3,"Crown","Instant access","Admin 4x  •  Hacker 7x  •  Titan 12x","Passes",offersAtPasses,"pink")
    row(4,"Gem","Next training gem","Stay on a pad for "..(10-d.sessions%10).." more payouts. Training stops when you leave.","Progress",go("Progress"),"amber")
end


local function show(name)
    if name=="Menu" then
        local entries={{"Courses","Obby & Heist","mint"},{"Arts","Powers","rose"},{"Trials","Trials","blue"},{"Training","Training","violet"},
            {"Forge","Forge","aqua"},{"Journal","Manta","blue"},{"Trails","Trails","violet"},{"Settings","Settings","stone"},
            {"Daily","Daily","pink"},{"Wheel","Spin","amber"},{"Time","Playtime","blue"},{"Codes","Codes","lime"},
            {"Rewards","Bank bonus","lime"},{"Atlas","Atlas","aqua"},{"Shop","Passes","amber",offersAtPasses},{"gift","Tips","pink",function() open("Shop") Kit.section(7) end}}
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
    elseif name=="Reveal" then hatchReveal()
    elseif name=="Progress" then progress()
    elseif name=="Skyport" then portPage()
    elseif name=="Forge" then smith()
    elseif name=="Training" then training()
    elseif name=="Freebies" then
        local claim=d.total>=R.goalSparks(d.claims)
        grid({{"Progress",claim and "Claim gems!" or "Progress","amber"},{"Daily","Daily","rose"},{"Time","Playtime","pink"},
            {"Wheel","Spin","rainbow"},{"Codes","Codes","blue"},{"Rewards","Bank bonus","lime"}},portrait and 2 or 3,18,height-37)
    elseif name=="Courses" then
        for i,v in ipairs(R.routes) do
            local title=v[1]..(i<4 and "  •  "..v[8] or "")
            local detail
            if i<=3 then
                local mins=v[5]*(d.longBoost and 2 or 1)/60
                detail=v[2].." jumps / "..(d.pathfinder and 240 or 180).."s • "..mins.." min 2x pay • "..i.." egg"..(i>1 and "s" or "").." • "..v[6].." XP"
            elseif i==4 then detail="Dodge guards. Steal from the nest or tag a carrier."
            elseif i==5 then detail="Explore six gates and visit the supporter plaza."
            else detail="Jump 5 waves for 2 eggs and 3 min of 2x pay." end
            row(i,({"Tidegarden","Fire","Pulse","Heist","Atlas","Star"})[i],title,detail,i==4 and "Raid" or i==5 and "Visit" or "Start",act("course",i),({"mint","amber","violet","rose","aqua","pink"})[i])
        end
        row(7,"Crown","Obby passes",(d.pathfinder and "Pathfinder ✓" or "Guide + 60s").."   •   "..(d.longBoost and "Double Boost ✓" or "2x boost duration"),"Passes",offersAtPasses,"blue")
    elseif name=="Arts" then
        local rank=R.rank(d)
        for i,a in ipairs(R.arts) do
            local label=rank<a[2] and "Rank "..a[2] or d.art==i and "Equipped" or "Equip"
            row(i,a[4],a[1].."  •  "..math.ceil(a[3]*(1-.02*d.focus)).."s",a[6],label,rank>=a[2] and d.art~=i and act("art",i) or nil,({"aqua","rose","violet"})[i])
        end
        row(4,"Trophy","Mastery  •  Rank "..rank,rank<100 and (fmt(d.xp).." / "..fmt(10*rank^2).." XP  •  Bank, train or race. Cast with Z.") or "Mastered all powers",nil,nil,"amber")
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
                view.ImageTransparency=card:GetAttribute("Available")==false and .55 or 0
                K.burst(view)
            end
        end
        for i,a in ipairs(R.gear) do
            local cost,reason=R.gearCost(d,i)
            local lv=d[a[1]]
            local line="Permanent  •  +"..(lv*a[6])..(lv<R.gearMax and " → +"..((lv+1)*a[6]) or "").." "..a[5]
            row(i+2,a[3],a[2].."  "..lv.."/"..R.gearMax,line,cost and fmt(cost).." coins" or reason,cost and act("gear",i) or nil,({"amber","pink","violet","aqua"})[i])
        end
    elseif name=="Atlas" then
        for i,n in ipairs(R.names) do
            local here=i==d.world and not d.port
            local allowed=not here and i<=d.unlocked+1
            local price=here and "Here" or i<=d.unlocked and "Travel" or allowed and R.prices[i].." coins" or "Visit Ember"
            row(i,worldName(i),n,R.activities[i].."  •  ".."Wins  "..fmt(d.wins[i]),price,allowed and act("travel",i,true) or nil,({"aqua","amber","violet"})[i])
        end
        row(4,"Egg","Island sets   "..fmt(math.min(table.unpack(d.wins))),"Win once on each island for 2 bonus Wild Eggs.",nil,nil,"lime")
    elseif name=="Rebirth" or name=="Confirm" then
        local final=name=="Confirm"
        local can=d.bag==0 and d.coins>=R.goal(d) and d.unlocked==3
        row(1,"Rebirth",final and "Start over?" or "Restart at Tidegarden","Coins, skills, bag, speed and island access reset.",nil,nil,"rose")
        row(2,"Star","You keep","Mastery, permanent gear, gems, eggs, pets, forms, runes and records.",nil,nil,"aqua")
        row(3,"Coin","Base pay",string.format("%gx  →  %gx after rebirth",1+.5*d.r,1.5+.5*d.r),final and "Cancel" or nil,final and close or nil,"lime")
        row(4,"Check",final and "Cannot be undone" or fmt(R.goal(d)).." coins",d.bag>0 and "Bank your sparks first." or d.unlocked<3 and "Unlock Aurora Crown first." or "All remaining coins reset.",final and "Rebirth" or can and "Continue" or "Close",final and act("rebirth",d.r,true) or can and act("arm") or close,final and "rose" or "amber")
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
            row(i,worldName(i),n,earned and "Permanent companion trail." or "Finish "..R.courses[i],earned and (d.trail==i and "Remove" or "Equip") or "Trial",earned and act("trail",d.trail==i and 0 or i),({"aqua","amber","violet"})[i])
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
    elseif name=="Guide" then
        row(1,"Atlas","Island games","Reel in koi, dodge the titan or repeat the chimes. Travel with Atlas.",nil,nil,"aqua")
        row(2,"Egg","Earn Wild Eggs","Win once on each island for 2 bonus eggs. Repeat for more!",nil,nil,"lime")
        row(3,"Pulse","Sparks mode","Use the Sparks button, gather crystals and jump rings. Bank at the center.",nil,nil,"rose")
        row(4,"Guide","Learn by playing","Try a practice ring without losing sparks.","Tutorial",tutorial,"blue")
    elseif name=="Lesson" then
        row(1,"Check","Island games","Cast a line on Tidegarden. Find the titan and sky chimes in Atlas.",nil,nil,"lime")
        row(2,"Pulse","Want more crystals?","Tap Sparks to collect and bank. Jump the red rings for +2.",nil,nil,"rose")
        row(3,"Pets","Pip makes nectar","Visit Garden to sell it. Open eggs in Pets. Three copies fuse.",nil,nil,"violet")
        local half=(width-48)/2
        action("Play","Play",16,height-rowsize+16,half,rowsize-27,"lime",act("lesson","finish"))
        action("Gear","See upgrades",half+32,height-rowsize+16,half,rowsize-27,"amber",act("lesson","gear"))
    end
end
local titles={Pets="Hatchery",Courses="Obby & Heist",Arts="Spirit arts",Forge="Gem forge",Progress="Progress",Training="Training",Reveal="Hatch result",Menu="Stormkeepers",Gear="Gear",Freebies="Rewards",Atlas="Atlas",Trials="Trials",Journal="My manta",Guide="How to play",Lesson="Ready to fly!",Skills="Skill tree",Trails="Trails",Rebirth="Rebirth",Confirm="Rebirth",Crew="Crew"}
local themes={Menu="blue",Gear="amber",Freebies="lime",Atlas="aqua",Trials="violet",Journal="blue",Guide="ice",Lesson="lime",Skills="pink",Trails="violet",Rebirth="amber",Confirm="rose",Crew="blue"}
open=function(name,refresh)
    if not d or d.encounter or (d.run and not (d.run.id==5 and name=="Shop")) or d.lesson and name~="Lesson" or name=="Owner" and not d.owner then return end
    local sel=1
    if refresh then for i,b in ipairs(focus) do if b==Gui.SelectedObject then sel=i end end end
    clear() page=name
    hideAt=0 tipBox.Visible=false
    shade.Visible=name~="Skills"
    resize()
    local external=Kit.show(name)
    if external then
        focus=external
        first(focus[1])
        return
    end
    if name=="Skills" then
        book=SkillTree.show(gui,d,add,fmt,close)
        first(focus[6])
        return
    end
    if name=="Owner" then
        local panel=require(S:WaitForChild("AdminPanel"))
        book=panel.show(gui,focus,close,function() open("Owner",true) end,not refresh,d,ending)
        fitBook() glints=K.glints(book) first(focus[math.min(sel,#focus)])
        return
    end
    width=portrait and 468 or 686
    height=portrait and 516 or 413
    if name=="Menu" then height=portrait and 695 or 550 end
    if name=="Pets" then width=portrait and 500 or 814 height=portrait and 612 or 502 end
    if name=="Gear" then height=540 end
    if name=="Courses" then height=600 end
    paired=compact and not portrait and (name=="Gear" or name=="Courses")
    if paired then width=1036 height=name=="Gear" and 350 or 450 end
    rowsize=(height-15)/(paired and (name=="Gear" and 3 or 4) or name=="Gear" and 6 or name=="Courses" and 7 or 4)
    local leave=name=="Lesson" and act("lesson","finish") or close
    book,body=K.window(gui,name,titles[name] or name,width,height+82,themes[name],leave)
    book.ZIndex=10
    show(name)
    if (name=="Gear" or name=="Atlas") and not portrait then
        local gap=93
        book.Header.Title.Size=U(1,-gap-265,.58,0)
        book.Header.TitleShadow.Size=book.Header.Title.Size
        local wallet=K.plate(book.Header,"Wallet",width-gap-158,17,151,50,"lime")
        wallet.ZIndex=15
        icon(wallet,"Coin",3,2,40)
        write(wallet,"Balance",45,1,99,42,fmt(d.coins),21,white,mid)
    end
    add(book.Close.HitTarget)
    local columns=paired and 2 or (name=="Pets" and (portrait and 2 or 3)) or (name=="Menu" and (portrait and 3 or 4)) or (name=="Freebies" and (portrait and 2 or 3)) or 1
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
keys[Enum.KeyCode.B]="Skills"
keys[Enum.KeyCode.Q]="Shop"
keys[Enum.KeyCode.N]="Atlas"
keys[Enum.KeyCode.R]="Rebirth"
keys[Enum.KeyCode.U]="Courses"
keys[Enum.KeyCode.L]="Arts"
for i,k in ipairs({"One","Two","Three","Four","Five"}) do keys[Enum.KeyCode[k]]=({"Shop","Gear","Progress","Pets","Skills"})[i] end
Input.InputBegan:Connect(function(input,used)
    if not d or Input:GetFocusedTextBox() then return end
    local key=input.KeyCode
    if d.lesson then
        if key==Enum.KeyCode.ButtonB or key==Enum.KeyCode.K then send("lesson",d.lesson==4 and "finish" or "skip") end
        return
    end
    if islandUI.key(key,used) then return end
    if page and key==Enum.KeyCode.X and page~="Lesson" then close() return end
    if page and (key==Enum.KeyCode.ButtonB or key==Enum.KeyCode.Backspace) then close() return end
    if d.run then
        if key==Enum.KeyCode.M or key==Enum.KeyCode.ButtonB then send("cancel") end
        return
    end
    if not page and not d.trial and input.UserInputType.Name:match("^Gamepad") then
        local shortcuts={[Enum.KeyCode.DPadUp]="Gear",[Enum.KeyCode.DPadLeft]="Pets",[Enum.KeyCode.DPadRight]="Courses",
            [Enum.KeyCode.DPadDown]="Progress",[Enum.KeyCode.ButtonR1]="Skills",[Enum.KeyCode.ButtonL1]="Shop",[Enum.KeyCode.ButtonL2]="Arts"}
        if shortcuts[key] then open(shortcuts[key]) return end
        if key==Enum.KeyCode.ButtonR2 then
            if d.port then open("Training") else send("cast") end
            return
        end
    end
    if not used and key==Enum.KeyCode.Z and not page and not d.port and not d.trial then
        if (d.cooldown or 0)>workspace:GetServerTimeNow() then K.shake(power) else send("cast") end
        return
    end
    if not used and key==Enum.KeyCode.V and not page and not d.trial then visit() return end
    if used and key~=Enum.KeyCode.ButtonY then return end
    if keys[key] then
        if page and (keys[key]=="Menu" or page==keys[key]) then close()
        else open(d.trial and keys[key]=="Menu" and "Trials" or keys[key]) end
    end
end)
Input.LastInputTypeChanged:Connect(function() if page and not Gui.SelectedObject then first(focus[1]) end end)
Kit.init(open,close,tip)
function UI.station(key)
    if not page and d and not d.encounter and not d.lesson and not d.trial then
        if key=="SkyportGate" then visit()
        elseif key=="Support" then open("Shop") Kit.section(7)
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
        won=n open("Reveal")
    elseif kind=="confirm" then open("Confirm")
    elseif page=="Pets" and (kind=="policy" or kind=="ownership" or kind=="gift" or old.eggs~=d.eggs or old.wild~=d.wild) then open(page,true)
    elseif kind=="expired" then open("Rebirth")
    elseif page=="Skills" and book then
        SkillTree.update(d,kind=="skill" and n or nil)
    elseif page=="Owner" and (kind=="drills" or kind=="rush" or kind=="manta" or kind=="rest") and book and book.Main:FindFirstChild("End") then open("Owner",true)
    elseif page and book and page~="Reveal" and page~="Owner" and not d.lesson and (kind=="ownership" or kind=="equip" or kind=="upgrade" or kind=="milestone" or old.gems~=d.gems or (kind~="train" and (kind~="income" or page=="Pets" and source=="coins") and old.coins~=d.coins) or old.bag~=d.bag or old.satchel~=d.satchel or old.prism~=d.prism or old.vip~=d.vip or kind=="date" or kind=="setting" or kind=="vip") then open(page,true) end
    if (page=="Gear" or page=="Atlas") and book and book.Header:FindFirstChild("Wallet") then book.Header.Wallet.Balance.Text=fmt(d.coins) end
    for _,check in ipairs(prices) do check() end
    if kind=="lessonGear" then open("Gear") end
    if not old or old.bag~=d.bag or old.pack~=d.pack or old.storage~=d.storage or old.pocket~=d.pocket or old.satchel~=d.satchel then
        count.Text=d.bag.." / "..R.cap(d).." sparks"
        fill.BackgroundColor3=d.bag==R.cap(d) and gold or green
        K.tw(fill,.24,{Size=U(math.min(1,d.bag/R.cap(d)),0,1,0)})
        K.burst(bag)
    end
    money.Text=short(d.coins)
    pocketGems.Text=short(d.gems)
    if old and old.coins~=d.coins then K.burst(money) end
    if old and old.gems~=d.gems then K.burst(pocketGems) end
    if kind=="hit" or kind=="guard" or kind=="jump" then marked[d.world]=n end
    visibility()
    if d.encounter then tipBox.Visible=false pending=nil end
    if kind=="victory" then
        bankUntil=clock+2.3
        tip(msg,green,2.3,"Trophy")
    elseif kind=="bulletin" or n=="announcement" then
        announce(msg)
    elseif d.lesson then
        if kind=="bank" then stepLabel.Text="3 / 3     +"..n.." COINS BANKED!" end
        if previousAlert and (kind=="lessonMiss" or kind=="warp" or not d.practiceAt) then
            if d.lesson==3 then K.color(plate,"rose") end
            previousAlert=false
        end
    elseif kind=="skill" and page=="Skills" then
        -- The new check mark and balance are already visible on the map.
    elseif kind=="sale" or kind=="coat" then tip(msg,green,2,"Coin")
    elseif kind=="paid" then
        local reward=old and d.eggs>old.eggs and "Egg" or old and d.coins>old.coins and "Coin" or "Rewards"
        tip(msg,green,2.6,reward)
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
        goal.Text=text K.picture(emblem,key)
        goal.TextColor3=theme=="rose" and C("FFA69D") or theme=="lime" and green or white
        banner:SetAttribute("Tint",theme)
        K.burst(banner)
    end
end
function UI.frame(t,dt,target)
    if not d then return end
    clock=clock+dt
    Kit.step(dt)
    animateReward()
    if pending and clock>=bankUntil then tip(pending,gold) pending=nil end
    if tipBox.Visible then
        if clock>=hideAt then tipBox.Visible=false goalRoot.Visible=not R.feature(d)
        else
            local margin=compact and 9 or 16
            tipBox.Position=U(.5,0,0,page and 5 or margin+(R.feature(d) and 79*tipBox.Fit.Scale or 0))
        end
    end
    if not page and R.feature(d) then islandUI.frame(t) end
    if notice.Visible then
        local fade=K.reduced and 0 or math.clamp((clock-announceUntil+.5)*2,0,1)
        for _,l in ipairs({sender,shadow,headline}) do l.TextTransparency=fade l.TextOutline.Transparency=fade end
        badge.Icon.ImageTransparency=fade
        halo.ImageTransparency=math.min(1,.29+fade+(K.reduced and 0 or .065*math.sin(clock*3)))
        if clock>=announceUntil then notice.Visible=false end
    end
    local avatar=root()
    local cam=workspace.CurrentCamera
    local seeking=not page and not d.run and (d.lesson==1 or d.lesson==2 or (d.lesson==3 and not d.practiceAt) or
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
        if page=="Skills" then SkillTree.step(clock) end
        spinAt=clock+.035
        K.rotate(book and glints or d.lesson and lessonRings or hudRings,clock)
        if not K.reduced and hud.Visible and ready.Visible then
            ready.Rotation=5*math.sin(clock*3)
        end
    end
    if clock<refreshAt then return end
    refreshAt=clock+.066
    if page=="Crew" then crew() end
    if page or d.encounter then return end
    if d.run then
        local r=d.run
        local def=R.routes[r.id]
        pulse.Text=def[1] pulse.TextColor3=C(def[7])
        local left=(r.id==6 and 25 or r.id<4 and d.pathfinder and 240 or 180)-(t-r.start)
        manta.Text=r.id==5 and "Walk to a gate" or math.max(0,math.ceil(left)).."s left"
        local msg=r.id==4 and (r.egg and "Return to the gold vault" or "Dodge guards • Steal an egg")
            or r.id==5 and "Sky Fair  •  Six game gates" or r.id==6 and ("Jump the pulses  "..r.step.." / 5")
            or "Jump "..r.step.." / "..def[2].."  •  +"..def[6].." XP"
        if r.id==6 and root() then
            local delta=root().Position-R.platform(6,0)
            local wave,front=R.arenaWave(t-r.start)
            local eta=(V(delta.X,delta.Z).Magnitude-front)/(12+wave)
            if wave==r.step and eta>0 and eta<=.43 then
                objective("Pulse","Jump now!","rose") return
            end
            if wave==r.step and eta>0 then manta.Text=string.format("Jump in %.1fs",eta) end
        end
        objective(r.id==4 and "Egg" or "Trials",msg,"mint")
        return
    end
    local remaining=math.max(0,(d.cooldown or 0)-t)
    power.Label.Text=d.port and "Training" or remaining>0 and (math.ceil(remaining).."s") or compact and ({"Slash","Phoenix","Eclipse"})[d.art] or R.arts[d.art][1]
    K.afford(power,power.Icon,power.Label,remaining<=0 or d.port)
    energy.Parent.Visible=remaining>0 and not d.port
    energy.Size=U(math.clamp(1-remaining/(d.castDuration or 45),0,1),0,1,0)
    local human=P.Character and P.Character:FindFirstChildOfClass("Humanoid")
    health.Parent.Visible=human~=nil and human.Health<human.MaxHealth
    if human then health.Size=U(human.Health/math.max(1,human.MaxHealth),0,1,0) end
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
        pulse.TextColor3=white
        local pad=d.pad
        if pad then
            local rank,multi,rate,ok,paid=R.tier(d,pad)
            if ok then
                objective("Training",R.Tracks[pad][1].."   •   +"..rate.." coins / 6s","lime")
                pulse.Text=string.format("Training %gx",multi*(d.trainingRush and 2 or 1))
                manta.Text="Payout in "..math.max(0,math.ceil((d.nextTick or t)-t)).."s"
            else
                objective("Training",paid and (R.Tracks[pad][1].." pass required") or ("Rebirth "..rank.." to train"),"rose")
            end
        elseif d.trainingUntil>t then objective("Training","2x training  •  Stand on a pad","lime")
        else objective("Skyport","Shops ahead  •  Stand on a pad","aqua") end
        return
    end
    if R.feature(d) then return end
    local w=d.world
    local r=R.radius(t,w)
    local passed=marked[w]==math.floor(t/R.period(w))
    local active=ending>t
    manta.Text=active and "2x coins   "..math.ceil(ending-t).."s" or "Manta   "..charge.." / "..R.Charge
    if not d.trial then
        local delta=math.max(0,math.floor(t-d.snapshot))
        local lines={manta.Text,stamp.."   •   R"..d.r,"Mastery  "..R.rank(d)}
        if d.eclipse then table.insert(lines,"Eclipse  •  "..math.ceil(d.eclipse-t).."s") end
        if d.rushUntil>t then table.insert(lines,"2x gems  "..math.ceil(d.rushUntil-t).."s") end
        if d.trainingUntil>t then table.insert(lines,"2x training  "..math.ceil(d.trainingUntil-t).."s") end
        if d.dew>delta then table.insert(lines,"Lucky dew  "..(d.dew-delta).."s") end
        if d.guard>0 then table.insert(lines,"Guard  x"..d.guard) end
        if d.boost>delta then table.insert(lines,"2x pay  "..(d.boost-delta).."s") end
        if d.magnet>delta then table.insert(lines,"Magnet  "..(d.magnet-delta).."s") end
        manta.Text=lines[1+math.floor(clock/2.5)%#lines]
    end
    local approaching=not passed and not d.trial and dist>R.Vault and r>=0 and dist>=r-1
    local warning=not d.trial and not passed and r>=-36 and r<0
    pulse.Text=d.trial and "Time trial" or passed and "Ring passed" or r<0 and "Ring in "..math.ceil(-r/12).."s" or dist<=R.Vault and "Safe!" or approaching and "Ring coming" or "Ring passed"
    if warning or approaching then
        pulse.TextColor3=C("FF958F")
    else pulse.TextColor3=white end
    if d.trial then
        local tr=d.trial
        local sec=tr.start==0 and "Move to start" or math.max(0,math.ceil(R.TrialLimit-t+tr.start)).."s left"
        objective("Trials","Gate "..(tr.next-1).."/8    •    "..sec,"violet")
    elseif approaching and dist-r<=6.5 then objective("Pulse","Jump now!","rose")
    elseif d.bag>0 then
        objective("Cash",(d.bag==R.cap(d) and "Full! " or "").."Bank at center  +"..fmt(R.bank(d,active)),"mint")
    elseif d.unlocked<3 and d.coins>=R.prices[d.unlocked+1] then objective("Atlas","Atlas  •  Unlock "..R.names[d.unlocked+1],"amber")
    elseif d.unlocked==3 and d.coins>=R.goal(d) then objective("Rebirth","Rebirth ready","violet")
    elseif d.total>=R.goalSparks(d.claims) then objective("Rewards","Progress  •  Gems ready","pink")
    elseif d.pet==0 and d.wild>0 then objective("Pets","Pets  •  Open a Wild Egg","violet")
    else objective("Spark",d.total<6 and "Collect more crystals" or "Gold gives 2 sparks","blue") end
end
return UI
