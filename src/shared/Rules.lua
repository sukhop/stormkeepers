-- Stormkeepers | shared economy, clock, island and course definitions
local R = {
    timeGoals={300,600,900,1200,1800,2700,3600}, timeCoins={2,3,4,5,6,8,10},
    -- Equal 45-degree sectors, clockwise from the top. Only free spins are awarded.
    wheel={
        {"Coin","30 coins","coins",30}, {"Magnet","90s pull","magnet",90},
        {"Cash","8 coins","coins",8}, {"Star","Guard","guard",1},
        {"Wheel","2 spins","spins",2}, {"Potion","2x / 60s","boost",60},
        {"Cash","18 coins","coins",18}, {"Trails","Prism","prism",1},
    }, spinDelay=300,
    -- Set these IDs using the same published experience. Zero disables checkout.
    PassId = 0, -- Sunwing, permanent 1.5x bank value
    SatchelPassId = 0, -- Cloud Bag, six permanent slots
    PocketProductId = 0, -- repeatable 100 coins
    VaultProductId = 0, -- repeatable 500 coins
    TripleHatchPassId=0, AdminPadPassId=0, HackerPadPassId=0, TitanPadPassId=0,
    offers={
        {key="PassId",owned="vip",title="Sunwing",desc="1.5x bank value",icon="Crown"},
        {key="SatchelPassId",owned="satchel",title="Cloud Bag",desc="+6 bag slots",icon="Gear"},
        {key="PocketProductId",amount=100,title="Coin pouch",desc="100 coins",icon="Coin"},
        {key="VaultProductId",amount=500,title="Coin vault",desc="500 coins",icon="Crate"},
        {key="TripleHatchPassId",owned="triple",title="Triple Hatch",desc="Hatch 3 at once",icon="Egg"},
        {key="AdminPadPassId",owned="admPad",title="Admin pad",desc="R3 • 4x training",icon="Crown"},
        {key="HackerPadPassId",owned="hackPad",title="Hacker pad",desc="R5 • 7x training",icon="Key"},
        {key="TitanPadPassId",owned="titanPad",title="Titan pad",desc="R9 • 12x training",icon="Fire"},
    },
    Analytics = true, -- published servers only
    names = {"Tidegarden","Ember Spires","Aurora Crown"},
    prices = {0,120,540}, rates = {3,7,15}, periods = {18,15,12},
    colors = {"55F3CD","FF9950","BBA0FF","FF69BD"},
    courses = {"Slipstream","Cinder Steps","Frost Drift"},
    trails = {"Seafoam","Afterglow","Polar light"},
    hints = {"Ride the wind through each arch.","Jump between the basalt steps.","Follow the drifting lights on ice."},
    stages = {"Hatchling","Glider","Sky guardian"},
    RouteCount = 9, TrialLimit = 75, Vault = 10, Cooldown = 9,
    Charge = 40, Duration = 40, Radius = 58
}
-- Skyport. Every egg has a fixed, visible species. Extra copies add one level each.
R.PortZ=236
R.Cycle=720
R.PetMax=10
R.GemDelay=42
R.Eggs={
    {"Pip","Sun chick",4,0,1,0,10,"FFF257","Egg"},
    {"Mochi","Mint hare",10,25,1,0,17,"63FFD5","Hare"},
    {"Cinder","Ember fox",20,50,2,0,25,"FF963A","Fox"},
    {"Flurry","Polar cub",34,100,3,0,35,"8AE6FF","Cub"},
    {"Luna","Dusk owl",55,140,3,1,50,"DFA7FF","Owl"},
    {"Nova","Star dragon",90,250,3,4,75,"FF80C7","Dragon"}
}
R.Charms={
    {"Pocket rune","pocket","Bag",2,"slots",8,"Gear"},
    {"Lodestone","pull","Reach",1,"studs",10,"Magnet"},
    {"Solar crest","crest","Bank",10,"%",14,"Crown"}
}
R.Tracks={
    {"Breeze",1,1,0},{"Cloud",2,1.5,0},{"Gale",4,2,0},{"Storm",6,2.5,0},{"Eclipse",8,3,0},
    {"Aurora",10,4,0},{"Infinite",12,4.5,0},{"Admin",3,4,6},{"Hacker",5,7,7},{"Titan",9,12,8}
}
function R.gem(i)
    local a=({-3.1,-2.01,-1.14,-.08,.47,1.405,2.72})[i]
    return math.cos(a)*34,math.sin(a)*34
end
function R.track(i)
    return (i-1)%5*16-32,R.PortZ+(i<=5 and -10 or 5)
end
function R.atTrack(pos)
    for i=1,#R.Tracks do
        local x,z=R.track(i)
        if math.abs(pos.X-x)<=5.3 and math.abs(pos.Z-z)<=4.7 then return i end
    end
end
function R.tier(d,i)
    local a=R.Tracks[i]
    local rank=a[2]
    if i==7 then rank=math.max(12,2*math.floor(d.r/2)) end
    local mult=a[3]+(rank-a[2])*.25
    local rate=math.floor((2+2*math.floor(d.r/6))*mult)
    local paid=a[4]>0 and not d[R.offers[a[4]].owned]
    return rank,mult,rate,d.r>=rank and not paid,paid
end
function R.goalSparks(n)
    return n==0 and 5 or n==1 and 20 or n==2 and 50 or 100+(n-3)*75
end
function R.prize(n) return math.min(20,4+2*n) end
function R.petGain(i,level)
    if i==0 or level<1 then return 0 end
    return R.Eggs[i][7]+(level-1)*3
end
function R.petBonus(d)
    local id=d.pet or 0
    return id==0 and 0 or R.petGain(id,d.pets[id])
end
function R.eggLock(d,i)
    local a=R.Eggs[i]
    if d.discovered<a[5] then return "Visit "..R.names[a[5]] end
    if d.r<a[6] then return "Rebirth "..a[6].." required" end
    if d.total<a[4] then return "Bank "..(a[4]-d.total).." more sparks" end
end
function R.charmCost(d,i)
    local def=R.Charms[i]
    local lv=d[def[2]]
    return def[6]*(lv+1),({0,50,150})[lv+1] or 0
end
function R.reach(d)
    return ((d.magnet or 0)>0 and 8 or 4)+(d.pull or 0)
end
function R.time(d,t)
    if d.fixedHour~=nil then return d.fixedHour end
    return ((t-(d.sunrise or 0))/R.Cycle*24+9.5)%24
end


function R.cap(d) return 6+3*d.pack+2*(d.pocket or 0)+(d.satchel and 6 or 0) end
function R.speed(d) return 18+2*d.speed end
function R.cost(l) return 30*(l+1)^2 end
function R.goal(d) return 1200+300*d.r end
function R.mult(d) return (1+d.r*.5)*(1+(R.petBonus(d)+10*(d.crest or 0))/100)*(d.vip and 1.5 or 1)*((d.boost or 0)>0 and 2 or 1) end
function R.stage(total) return total>=100 and 3 or total>=25 and 2 or 1 end
function R.node(i)
    local a=math.pi*2*((i-1)%12)/12+(i>12 and math.pi/12 or 0)
    local radius=i>12 and 43 or 25
    return math.cos(a)*radius, math.sin(a)*radius
end
function R.period(world) return R.periods[world] end
function R.radius(t,world)
    local period=R.period(world)
    return (t%period-period+5)*12
end
function R.bank(d,storm)
    return math.floor(d.bag*R.rates[d.world]*R.mult(d)*(storm and 2 or 1))
end
function R.buy(d,key)
    if key=="rebirth" then
        if d.bag>0 or d.unlocked<3 or d.coins<R.goal(d) then return false end
        d.r=d.r+1
        d.coins,d.bag,d.pack,d.speed,d.world,d.unlocked=0,0,0,0,1,1
    elseif key=="world" then
        local price=R.prices[d.unlocked+1]
        if d.bag>0 or not price or d.coins<price then return false end
        d.coins=d.coins-price
        d.unlocked=d.unlocked+1
        d.world=d.unlocked
        d.discovered=math.max(d.discovered,d.unlocked)
    elseif key=="speed" or key=="pack" then
        local price=R.cost(d[key])
        if d[key]>=5 or d.coins<price then return false end
        d.coins=d.coins-price
        d[key]=d[key]+1
    else return false end
    return true
end
-- Logical course order can reverse each UTC day. The mesh sockets stay put.
function R.pad(w,j)
    local a=(j-5)*.15
    local r=({51,61,68,70,70,70,68,61,51})[j]
    local y=w==2 and ({0,1.3,2.6,1.2,2.8,1.2,2.6,1.3,0})[j] or 0
    return math.cos(a)*r,y,math.sin(a)*r
end
function R.gate(w,j,day,t)
    local slot=(day+w)%2==0 and j or 10-j
    local x,y,z=R.pad(w,slot)
    local off=0
    if j>1 and j<9 then
        local seed=(day*11939+j*11497+w*227+day*j*47)%1009
        off=math.sin(seed*.19)*(w==3 and .75 or 1.55)
        if w==3 then off=off+2.45*math.sin(t*1.45+seed) end
    end
    return x+off*math.cos((slot-5)*.15),y,z+off*math.sin((slot-5)*.15)
end
function R.today() return math.floor(os.time()/86400) end
function R.hasTime(d,i)
    return math.floor(d.timeMask/2^(i-1))%2==1
end
-- Personal practice waves use the same speed as the shared pulse.
function R.practice(d,t)
    if not d.practiceAt then return -100 end
    return (t-d.practiceAt)*12
end
function R.offerId(i)
    local def=R.offers[i]
    if not def then return 0 end
    local n=R[def.key]
    if type(n)~="number" or not (n>0 and n<9007199254740992) or n~=math.floor(n) then return 0 end
    for j,other in ipairs(R.offers) do
        if i~=j and n==R[other.key] then return 0 end
    end
    return n
end
return R
