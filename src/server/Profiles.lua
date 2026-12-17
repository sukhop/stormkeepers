-- Existing keys remain in StormKeepers_v1. Version 2 adds cosmetics and course records.
local Profiles={}
local studio=game:GetService("RunService"):IsStudio()
local db
if not studio then db=game:GetService("DataStoreService"):GetDataStore("StormKeepers_v1") end
local function integer(n,lo,hi)
    return type(n)=="number" and n==n and n>=lo and n<=hi and math.floor(n)==n
end
local function sanitize(src)
    if src==nil then
        src={coins=25,r=0,pack=0,speed=0,unlocked=1,total=0,day=0,pet=1,pets={1,0,0,0,0,0}}
    end
    if type(src)~="table" or (src.version~=nil and src.version~=1 and src.version~=2) then return end
    local a={version=2}
    for _,k in ipairs({"coins","r","pack","speed","unlocked","total","day"}) do
        if not integer(src[k],0,9007199254740991) then return end
        a[k]=src[k]
    end
    if a.pack>5 or a.speed>5 or a.unlocked<1 or a.unlocked>3 then return end
    a.discovered=math.max(a.unlocked,a.r>0 and 3 or 1,src.discovered or 1)
    if not integer(a.discovered,1,3) then return end
    a.trail=src.trail or 0
    if not integer(a.trail,0,4) then return end
    if src.wins~=nil and type(src.wins)~="table" then return end
    a.wins={}
    for i=1,3 do
        local wins=src.wins and src.wins[i] or 0
        if not integer(wins,0,9007199254740991) then return end
        a.wins[i]=wins
        local b=src["best"..i]
        if b then
            if type(b)~="table" or not integer(b.day,0,10000000) or type(b.splits)~="table" or #b.splits~=8 then return end
            local cp={day=b.day,splits={}}
            local prev=0
            for j=1,8 do
                local ms=b.splits[j]
                if not integer(ms,prev+1,76000) then return end
                cp.splits[j]=ms prev=ms
            end
            a["best"..i]=cp
        end
    end
    for _,k in ipairs({"banking","reach","storage","drill","prospect","refresh","jumpGain"}) do
        local n=src[k] or 0
        if not integer(n,0,5) then return end
        a[k]=n
    end
    for _,k in ipairs({"gems","eggs","claims","sessions","pocket","pull","crest","pet"}) do
        local n=src[k] or 0
        local hi=(k=="pet" and 6 or (k=="pocket" or k=="pull" or k=="crest") and 3 or 9007199254740991)
        if not integer(n,0,hi) then return end
        a[k]=n
    end
    if src.pets~=nil and type(src.pets)~="table" then return end
    a.pets={}
    for i=1,6 do
        local n=src.pets and src.pets[i] or 0
        if not integer(n,0,10) then return end
        a.pets[i]=n
    end
    -- Collection levels include each species' merged copies. No parallel inventory to migrate.
    a.nectar=src.nectar or 0 a.coinHatches=src.coinHatches or 0
    a.coats=src.coats or 0 a.coat=src.coat or 0
    if not integer(a.nectar,0,9007199254740991) or not integer(a.coinHatches,0,9007199254740991)
        or not integer(a.coats,0,31) or not integer(a.coat,0,5) then return end
    if a.coat>0 and not bit32.btest(a.coats,2^(a.coat-1)) then return end
    -- Migrate old companions as Classic. Existing balances and levels are unchanged.
    if src.forms~=nil and type(src.forms)~="table" then return end
    a.forms={}
    for i=1,6 do
        local bits=src.forms and src.forms[i] or (a.pets[i]>0 and 1 or 0)
        if not integer(bits,0,15) then return end
        a.forms[i]=bits
    end
    for _,key in ipairs({"dynamo","lens","bracer","focus","xp","wild","art","clears","heists","tips"}) do
        local default=key=="xp" and (a.total+2*a.sessions) or key=="wild" and 3 or key=="art" and 1 or 0
        local high=(key=="dynamo" or key=="lens" or key=="bracer" or key=="focus") and 25 or key=="art" and 3 or 9007199254740991
        local n=src[key] or default
        if not integer(n,key=="art" and 1 or 0,high) then return end
        a[key]=n
    end
    if a.pet>0 and a.pets[a.pet]==0 then a.pet=0 end
    a.prism=src.prism==true
    if not (a.trail==4 and a.prism) and not a["best"..a.trail] then a.trail=0 end
    for _,k in ipairs({"reduced","hidePets","hideGuide","found","summoned"}) do a[k]=src[k]==true end
    for _,k in ipairs({"guard","boost","magnet","dew","spins","playDay","seconds","timeMask","bonusDay","todayBank","spinClock","dailyMask","giftWeek"}) do
        local n=src[k] or 0
        if not integer(n,0,9007199254740991) then return end
        a[k]=n
    end
    -- Receipt keys are kept server-side, written atomically with all pack rewards.
    if src.receipts~=nil and type(src.receipts)~="table" then return end
    a.receipts={}
    for receipt,paid in pairs(src.receipts or {}) do
        if type(receipt)~="string" or paid~=true then return end
        a.receipts[receipt]=true
    end
    a.learned=src.learned==true
    a.simple=src.simple~=false
    a.welcome=src.welcome==true
    a.noTags=src.noTags==true
    return a
end
function Profiles.load(p)
    local token=game:GetService("HttpService"):GenerateGUID(false)
    if not db then return sanitize(nil),token end
    for attempt=1,4 do
        local ok,value=pcall(function()
            return db:UpdateAsync(tostring(p.UserId),function(old)
                local rec=sanitize(old)
                if not rec then return nil end
                if old and old.owner and old.owner~=token and os.time()-(old.time or 0)<150 then return nil end
                rec.owner=token rec.time=os.time()
                return rec
            end)
        end)
        if ok and value and value.owner==token then
            value.owner=nil value.time=nil
            return value,token
        end
        if attempt<4 then task.wait(1+attempt) end
    end
    warn("Stormkeepers | load refused",p.UserId)
end
function Profiles.save(p,u,release)
    if release then u.exit=true end
    while u.busy do task.wait(.08) end
    if u.closed or (u.exit and not release) then return end
    if not db then u.closed=release return end
    u.busy=true
    local done=false
    for attempt=1,3 do
        local ok,value=pcall(function()
            local snap=sanitize(u.d)
            if not snap then error("Invalid profile") end
            for receipt in pairs(u.receipts or {}) do snap.receipts[receipt]=true end
            if not release then snap.owner=u.token snap.time=os.time() end
            return db:UpdateAsync(tostring(p.UserId),function(old)
                if not old or old.owner~=u.token or old.version~=2 then return nil end
                return snap
            end)
        end)
        if ok then done=value~=nil break end
        if attempt<3 then task.wait(attempt*1.5) end
    end
    u.closed=release
    u.busy=false
    if not done then
        warn("Stormkeepers | save refused",p.UserId)
        if not u.exit then
            u.exit=true
            p:Kick("We lost the connection to your save. Please rejoin in a few minutes.")
        end
    end
    return done
end
return Profiles
