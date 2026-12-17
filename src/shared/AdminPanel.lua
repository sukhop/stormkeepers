-- Owner-only view. Keeper validates the caller, target, item and amount on every request.
local Players=game:GetService("Players")
local Storage=game:GetService("ReplicatedStorage")
local K=require(Storage:WaitForChild("Skin"))
local R=require(Storage:WaitForChild("Rules"))
local remote=Storage:WaitForChild("OwnerActions")
local me=Players.LocalPlayer
local Panel={}
local tab,selected,item,amount,minutes="Home",me.UserId,1,"10",5
local pending,picking
local gold,white=Color3.fromHex("FFE870"),Color3.new(1,1,1)
local mid=Enum.TextXAlignment.Center

function Panel.show(gui,focus,close,refresh,fresh,d,ending)
    if fresh then pending=nil picking=false end
    local book=Storage.ConsoleArt.Panel:Clone()
    book.Name="Owner" book.Visible=true book.ZIndex=11 book.Parent=gui
    local body=book.Main
    local function redraw(name)
        tab=name pending=nil picking=false refresh()
    end
    local function action(key,text,x,y,w,h,theme,fn)
        local a=K.action(body,key,text,x,y,w,h,theme,fn)
        if fn then table.insert(focus,a.HitTarget) end
        return a
    end
    local function label(key,text,x,y,w,h,sz,color)
        return K.write(body,key,x,y,w,h,text,sz,color or white,mid)
    end
    local function send(cmd)
        return function() remote:FireServer(cmd,nil,nil,minutes) end
    end
    local function row(i,pic,title,detail,caption,cmd,theme)
        local card=K.strip(body,pic,title,detail,caption,theme,738,101,16,8+(i-1)*116,false,cmd and send(cmd))
        if cmd then table.insert(focus,card) end
    end
    for _,name in ipairs({"Home","Commands","Players","Moderation"}) do
        local tile=book.Sidebar[name]
        K.color(tile,tab==name and "lime" or "blue")
        table.insert(focus,K.bind(tile,function() redraw(name) end))
    end
    K.write(book.Sidebar,"Scope",0,331,232,53,"THIS SERVER",23,gold,mid)
    K.write(book.Sidebar,"Count",0,380,232,46,#Players:GetPlayers().." online",24,white,mid)
    if tab=="Home" then
        label("Duration","Event length",11,2,219,65,24,gold)
        for i,n in ipairs({1,5,15,30}) do
            action("Duration"..n,n.." min",238+(i-1)*131,5,120,59,minutes==n and "lime" or "blue",function()
                minutes=n refresh()
            end)
        end
        local now=workspace:GetServerTimeNow()
        local events={
            {"manta","Journal","Sky manta","2x coins on deposits",ending,"aqua"},
            {"rush","Gem","Gem festival","2x gems on island pickups",d.rushUntil,"pink"},
            {"drills","Training","Power training","2x coins on every pad",d.trainingUntil,"violet"},
        }
        for i,event in ipairs(events) do
            local active=event[5]>now
            local card=K.strip(body,event[2],event[3],event[4],active and "Restart" or "Start",event[6],
                738,99,16,80+(i-1)*115,false,send(event[1]))
            table.insert(focus,card)
        end
        action("End","End all bonus events",16,430,738,69,"rose",send("stop"))
    elseif tab=="Commands" then
        for i,opt in ipairs({{"dawn","Dawn","amber"},{"noon","Noon","blue"},{"sunset","Sunset","rose"},{"night","Night","violet"}}) do
            action(opt[1],opt[2],16+(i-1)%2*377,13+math.floor((i-1)/2)*169,361,151,opt[3],send(opt[1]))
        end
        action("Cycle","Resume the 12 minute sky cycle",16,369,738,119,"lime",send("cycle"))
    elseif tab=="Players" then
        local list=Players:GetPlayers()
        table.sort(list,function(a,b) return a.UserId<b.UserId end)
        local sel=1
        for i,p in ipairs(list) do if p.UserId==selected then sel=i end end
        local current=list[sel]
        if not current then return book end
        if selected~=current.UserId then pending=nil selected=current.UserId end
        local function change(step)
            return function()
                selected=list[(sel-1+step)%#list+1].UserId
                redraw("Players")
            end
        end
        action("Previous","Prev",16,9,122,66,"blue",change(-1))
        action("Next","Next",632,9,122,66,"blue",change(1))
        label("Person","@"..current.Name,146,6,478,39,30)
        label("Id","User "..selected.."   •   "..sel.." / "..#list,146,46,478,30,19,gold)
        if pending then
            local request=pending
            label("Review",request.text,14,118,742,82,32,gold)
            label("Target","@"..current.Name.."   •   "..request.id,15,211,740,52,27)
            action("Cancel","Cancel",16,312,362,92,"blue",function() redraw(tab) end)
            action("Confirm","Confirm",392,312,362,92,"rose",function()
                if pending~=request or current.Parent~=Players or selected~=request.id then redraw(tab) return end
                pending=nil
                remote:FireServer(request.cmd,request.id,request.item,request.n)
                redraw(tab)
            end)
        elseif picking then
            local step=math.floor(412/math.ceil(#R.AdminItems/4))
            for i,def in ipairs(R.AdminItems) do
                local theme=def.pet and "violet" or def.minutes and "pink" or def.skill and "aqua" or "blue"
                action("Item"..i,def.name,15+(i-1)%4*187,89+math.floor((i-1)/4)*step,176,step-9,
                    i==item and "lime" or theme,function()
                        item=i amount=tostring(def.cap and 1 or def.minutes and 5 or 10) redraw(tab)
                    end)
            end
        else
            local def=R.AdminItems[item]
            label("Item","ITEM OR BUFF",16,97,444,34,19,gold)
            label("Amount",def.minutes and "MINUTES" or "AMOUNT",476,97,278,34,19,gold)
            action("SelectItem",def.name.."  •  Change",16,140,444,82,"violet",function() picking=true refresh() end)
            local box=K.new(body,"TextBox",{Name="Quantity",Position=UDim2.fromOffset(478,140),Size=UDim2.fromOffset(274,78),
                BackgroundColor3=Color3.fromHex("182349"),TextColor3=white,Font=Enum.Font.GothamBold,TextSize=32,
                ClearTextOnFocus=true,PlaceholderText="1 – 1000000",Text=amount,ZIndex=6})
            K.stroke(box,3)
            K.new(box,"UICorner",{CornerRadius=UDim.new(0,10)})
            table.insert(focus,box)
            local hint=def.minutes and "Active island time" or def.cap and ("Maximum level  "..def.cap) or "Whole numbers only"
            local help=label("Hint",hint,16,226,738,45,19)
            local watch=remote.OnClientEvent:Connect(function(id,index,value)
                if id~=current.UserId or index~=item or not book.Parent then return end
                local readable=def.minutes and string.format("%dm %02ds",math.floor(value/60),value%60) or tostring(value)
                help.Text="Current  "..readable.."   •   "..hint
            end)
            book.Destroying:Once(function() watch:Disconnect() end)
            remote:FireServer("inspect",selected,item)
            local function review(cmd)
                return function()
                    local n=tonumber(box.Text)
                    local text
                    if cmd=="give" or cmd=="take" then
                        if not box.Text:match("^%d+$") or not n or n<1 or n>1000000 then
                            help.Text="Enter a whole number from 1 to 1,000,000" help.TextColor3=gold return
                        end
                        amount=tostring(n)
                        text=(cmd=="give" and "Give " or "Take ")..amount..(def.minutes and " min of " or " ")..def.name
                    else
                        text=cmd=="rescue" and "Return to the island vault?" or "Remove from this server?"
                    end
                    pending={cmd=cmd,id=current.UserId,item=item,n=n,text=text}
                    refresh()
                end
            end
            action("Give","Give",16,275,361,90,"lime",review("give"))
            action("Take","Take",392,275,362,90,"rose",review("take"))
            action("Rescue","Rescue",16,399,361,81,"aqua",review("rescue"))
            if current==me then action("Refresh","Refresh players",392,399,362,81,"blue",function() redraw(tab) end)
            else action("Kick","Remove player",392,399,362,81,"rose",review("remove")) end
        end
    else
        row(1,"Skyport","Plaza meetup","Invite everyone here to Skyport.","Announce","festival","lime")
        row(2,"Trials","Race call","Invite everyone here to start a trial.","Announce","race","violet")
        row(3,"Crew","Player tools","Select Players to give or take items and buffs.",nil,nil,"blue")
        row(4,"Crown","Owner only","Training passes never grant these controls.",nil,nil,"amber")
    end
    table.insert(focus,K.bind(book.Header.CloseButton,close))
    for i,b in ipairs(focus) do
        b.NextSelectionRight=focus[i%#focus+1] b.NextSelectionDown=b.NextSelectionRight
        b.NextSelectionUp=focus[(i-2)%#focus+1] b.NextSelectionLeft=b.NextSelectionUp
    end
    return book
end
return Panel
