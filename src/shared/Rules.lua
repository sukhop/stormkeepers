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
    DewProductId = 0, -- 15 minutes of double gem pickups
    SolarProductId = 0, -- 15 minutes of double deposits and magnet
    MeadowProductId = 0, -- Pip + Mochi + 15 gems
    FrostfireProductId = 0, -- Cinder + Flurry + 50 gems
    CoinCrateProductId=0, CoinCartProductId=0, CoinFleetProductId=0, CoinCrownProductId=0,
    Egg1ProductId=0, Egg3ProductId=0, Egg5ProductId=0, Egg10ProductId=0, Egg25ProductId=0, Egg50ProductId=0,
    TripleHatchPassId=0, AdminPadPassId=0, HackerPadPassId=0, TitanPadPassId=0,
    offers={
        {key="PassId",owned="vip",title="Sunwing",desc="1.5x bank value",icon="Crown"},
        {key="SatchelPassId",owned="satchel",title="Cloud Bag",desc="+6 bag slots",icon="Gear"},
        {key="PocketProductId",grant={coins=100},title="Coin pouch",desc="100 coins",icon="Coin"},
        {key="VaultProductId",grant={coins=500},title="Coin vault",desc="500 coins",icon="Crate"},
        {key="TripleHatchPassId",owned="triple",title="Triple Hatch",desc="Hatch 3 at once",icon="Egg"},
        {key="AdminPadPassId",owned="admPad",title="Admin pad",desc="4x • instant access",icon="Crown"},
        {key="HackerPadPassId",owned="hackPad",title="Hacker pad",desc="7x • instant access",icon="Key"},
        {key="TitanPadPassId",owned="titanPad",title="Titan pad",desc="12x • instant access",icon="Fire"},
        {key="MeadowProductId",title="Meadow duo",desc="Pip + Mochi",pets={1,2},grant={gems=15},theme="mint"},
        {key="FrostfireProductId",title="Frostfire duo",desc="Cinder + Flurry",pets={3,4},grant={gems=50},theme="violet"},
        {key="DewProductId",title="Lucky dew",desc="2x gem pickups",grant={dew=900},theme="pink"},
        {key="SolarProductId",title="Solar elixir",desc="2x bank pay + magnet",grant={boost=900,magnet=900},theme="amber"},
        {key="CoinCrateProductId",title="Treasure crate",grant={coins=1250},preview=75},
        {key="CoinCartProductId",title="Gold cart",grant={coins=3000},preview=149},
        {key="CoinFleetProductId",title="Sky fleet",grant={coins=8000},preview=349},
        {key="CoinCrownProductId",title="Royal treasury",grant={coins=20000},preview=749},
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
-- Suggested Robux amounts for unpublished Studio previews only. Roblox sets live prices.
for i,price in ipairs({199,99,9,35,149,79,149,299,49,99,19,29}) do R.offers[i].preview=price end
R.coinOffers={3,4,13,14,15,16}
R.eggOffers={}
for i,qty in ipairs({1,3,5,10,25,50}) do
    local offer={key="Egg"..qty.."ProductId",title=qty.." Prism Egg"..(qty==1 and "" or "s"),
        grant={eggs=qty},preview=({19,49,75,139,299,549})[i]}
    table.insert(R.offers,offer)
    table.insert(R.eggOffers,#R.offers)
end
R.tipOffers={}
R.Tip5ProductId=0
R.Tip15ProductId=0
R.Tip50ProductId=0
R.Tip100ProductId=0
R.Tip250ProductId=0
R.Tip1000ProductId=0
for i,amount in ipairs({5,15,50,100,250,1000}) do
    local key="Tip"..amount.."ProductId"
    table.insert(R.offers,{key=key,title=({"Spark","Bloom","Flare","Comet","Aurora","Supernova"})[i],icon="gift",desc="Voluntary tip",tip=true,preview=amount,grant={}})
    table.insert(R.tipOffers,#R.offers)
end
R.PathfinderPassId=0
R.DoubleBoostPassId=0
table.insert(R.offers,{key="PathfinderPassId",owned="pathfinder",title="Pathfinder",desc="Obby guide + 60 seconds",icon="Atlas",preview=49})
table.insert(R.offers,{key="DoubleBoostPassId",owned="longBoost",title="Double Boost",desc="2x obby boost time",icon="Time",preview=79})
R.passOffers={#R.offers-1,#R.offers,1,2,5,6,7,8}
R.AutoCollectPassId=0
R.NectarPassId=0
for _,offer in ipairs({
    {key="AutoCollectPassId",owned="autoCollect",title="Auto sell",desc="Sell nectar every 12s",icon="Time",preview=99},
    {key="NectarPassId",owned="doubleNectar",title="2x nectar",desc="Double garden sale value",icon="Coin",preview=149},
}) do
    table.insert(R.offers,offer)
    table.insert(R.passOffers,#R.offers)
end
R.coats={
    {"Tidal tech","42F5FF","1968AE"},{"Star dusk","B697FF","572AAB"},{"Magma","FF8839","B62B38"},
    {"Frostbite","C0FFFF","279CC8"},{"Night bloom","FF5CAE","702578"},
}
R.coatPrice=180
function R.coatToday(day) return 1+day%#R.coats end
function R.hasCoat(d,id) return bit32.btest(d.coats,2^(id-1)) end
R.plotZ=15
R.growTime=12
function R.fusion(lv) return math.floor(lv/3) end
function R.nectarRate(d)
    local rate=0
    for i,lv in ipairs(d.pets) do
        if lv>0 then rate+=i*(1+R.fusion(lv)) end
    end
    return rate
end
function R.nectarValue(d)
    return math.floor(d.nectar*(d.doubleNectar and 2 or 1)*(1+.5*d.r))
end
function R.hatchPrice(d,source,count)
    if source~="coins" then return (source=="gems" and 4 or 1)*count end
    local price=0
    for i=1,count do
        local n=d.coinHatches+i
        price+=n==1 and 10 or n==2 and 15 or 60
    end
    return price
end
-- All egg sources use the same independent species and mutation rolls.
R.PortZ=236
R.Cycle=720
R.PetMax=10
R.GemDelay=42
R.TrainingPeriod=6
-- Only these inventory fields can be selected by the owner. Buff amounts are minutes.
R.AdminItems={
    {key="coins",name="Coins"},{key="gems",name="Gems"},{key="spins",name="Free spins"},
    {key="guard",name="Guards"},{key="r",name="Rebirths",cap=10000},
    {key="boost",name="2x bank",minutes=true},{key="magnet",name="Magnet",minutes=true},
    {key="dew",name="2x gems",minutes=true},
    {key="pack",name="Bag levels",cap=5},{key="speed",name="Speed levels",cap=5},
    {key="pocket",name="Pocket rune",cap=3},{key="pull",name="Lodestone",cap=3},{key="crest",name="Solar crest",cap=3},
}
R.Eggs={
    {"Pip","Sun chick",4,0,1,0,10,"FFF257","Egg"},
    {"Mochi","Mint hare",10,25,1,0,17,"63FFD5","Hare"},
    {"Cinder","Ember fox",20,50,2,0,25,"FF963A","Fox"},
    {"Flurry","Polar cub",34,100,3,0,35,"8AE6FF","Cub"},
    {"Luna","Dusk owl",55,140,3,1,50,"DFA7FF","Owl"},
    {"Nova","Star dragon",90,250,3,4,75,"FF80C7","Dragon"}
}
for i,egg in ipairs(R.Eggs) do
    table.insert(R.AdminItems,{pet=i,name=egg[1].." levels",cap=R.PetMax})
end
table.insert(R.AdminItems,{key="eggs",name="Prism Eggs"})
table.insert(R.AdminItems,{key="wild",name="Wild Eggs"})
table.insert(R.AdminItems,{key="xp",name="Mastery XP"})
-- Weights are counts per 200. The same data drives rolls and the odds tables.
R.rarity={"Common","Uncommon","Rare","Epic","Legendary","Mythic"}
R.weights={100,50,25,20,4,1}
R.forms={
    {"Classic",169,0,"EEEAFF"},{"Solar",20,15,"FFCA35"},
    {"Tempest",10,35,"56ECFF"},{"Eclipse",1,80,"CB79FF"}
}
function R.draw(n,pool)
    for i,value in ipairs(pool) do
        n-=type(value)=="table" and value[2] or value
        if n<=0 then return i end
    end
end
function R.bestForm(d,i)
    local mask=d.forms[i] or 0
    for j=#R.forms,2,-1 do if bit32.btest(mask,2^(j-1)) then return j end end
    return 1
end
function R.awardPet(d,i,form)
    d.forms[i]=bit32.bor(d.forms[i],2^(form-1))
    local full=d.pets[i]>=R.PetMax
    if full then d.gems+=1 else d.pets[i]+=1 end
    if d.pet==0 then d.pet=i end
    return {id=i,form=form,level=d.pets[i],full=full}
end
R.gear={
    {"dynamo","Dynamo","CoinStack",60,"coin / 6s",1},
    {"lens","Sun lens","GoldTouch",85,"% bank pay",4},
    {"bracer","Bracers","Fire",105,"% training",10},
    {"focus","Spirit core","Pulse",125,"% shorter cooldown",2}
}
R.gearMax=25
for _,upgrade in ipairs(R.gear) do
    table.insert(R.AdminItems,{key=upgrade[1],name=upgrade[2],cap=R.gearMax})
end
function R.rank(d) return math.min(100,1+math.floor(math.sqrt(d.xp/10))) end
function R.gearCost(d,i)
    local g=R.gear[i]
    local lv=d[g[1]]
    if lv>=R.gearMax then return nil,"Max level" end
    local rank=math.max(1,4*lv-3)
    if R.rank(d)<rank then return nil,"Rank "..rank end
    return g[4]*(lv+1)^2
end
R.arts={
    {"Wind Slash",1,12,"Aqua","67F9FF","Cut the air to gain 3 sparks + 1 per 10 ranks."},
    {"Phoenix",4,24,"Fire","FF9348","Bank your bag instantly at double value."},
    {"Eclipse",10,45,"Star","C784FF","Triple bank pay and block pulse hits for 12s."}
}
R.routes={
    {"Breeze",8,8,10,120,25,"5CFFD1","Easy"},
    {"Ember",11,6,10.7,300,55,"FF9754","Medium"},
    {"Thunder",14,4.8,11.2,600,100,"C792FF","Hard"},
    {"Egg Heist",1,32,65,0,40,"FFD95C","Steal"},
    {"Sky Fair",0,0,0,0,0,"94FAFF","Plaza"},
    {"Pulse Arena",5,0,0,180,65,"FC648E","Survive"}
}
R.fairGames={1,2,3,4,6,0}
function R.fairPad(k)
    return Vector3.new(k<=3 and -77.35 or 77.35,1,555.75+((k-1)%3)*78)
end
function R.platform(i,k)
    if i==5 then return Vector3.new(0,0,650) end
    if i==6 then return Vector3.new(720,10,-350) end
    local def=R.routes[i]
    local x=(i-1)*160
    if i<4 and k>0 then x+=math.sin(k*1.64)*(i==1 and 1.5 or i==2 and 2.5 or 3.25) end
    local y=10+(i==4 and 0 or math.floor((k+1)/2)*(i==1 and .45 or .9))
    return Vector3.new(x,y,-350-k*def[4])
end
function R.arenaWave(elapsed)
    local wave=math.floor(elapsed/5)
    return wave,(elapsed%5-1.7)*(12+wave)
end
function R.sentry(index,t)
    return R.platform(4,0)+Vector3.new(12*math.sin(t*(1.1+index*.14)+index*2),0,-index*16)
end
-- Parent skills unlock both children at level two. All nine paths reset on rebirth.
R.Skills={
    {key="pack",name="Bag",icon="Gear",effect="+3 bag slots",cost=30},
    {key="banking",name="Banking",icon="CoinStack",effect="+5% bank pay",cost=45},
    {key="speed",name="Speed",icon="Speed",effect="+2 studs per second",cost=30},
    {key="reach",name="Attraction",icon="Magnet",effect="+0.5 pickup range",cost=60,parent=1},
    {key="storage",name="Deep pockets",icon="ExtraSlots",effect="+2 bag slots",cost=75,parent=1},
    {key="drill",name="Training",icon="Training",effect="+20% training coins",cost=80,parent=2},
    {key="prospect",name="Prospecting",icon="GoldTouch",effect="+1 gem per 60 banked",cost=95,parent=2},
    {key="refresh",name="Regrowth",icon="QuickHands",effect="Sparks return 0.6s faster",cost=60,parent=3},
    {key="jumpGain",name="Air step",icon="Pulse",effect="+1 spark on clean jumps",cost=75,parent=3},
}
for _,skill in ipairs(R.Skills) do
    if skill.key~="pack" and skill.key~="speed" then
        table.insert(R.AdminItems,{key=skill.key,name=skill.name,cap=5,skill=true})
    end
end
function R.skillCost(d,id)
    local skill=R.Skills[id]
    local lv=d[skill.key]
    if lv>=5 then return nil,"Max level" end
    local parent=R.Skills[skill.parent]
    if parent and d[parent.key]<2 then return nil,parent.name.." Lv 2 required" end
    return skill.cost*(lv+1)^2
end
R.Charms={
    {"Pocket rune","pocket","Bag",2,"slots",8,"Gear"},
    {"Lodestone","pull","Reach",1,"studs",10,"Magnet"},
    {"Solar crest","crest","Bank",10,"%",14,"Crown"}
}
R.Tracks={
    {"Breeze",1,1,0},{"Cloud",2,1.5,0},{"Gale",4,2,0},{"Storm",6,2.5,0},{"Eclipse",8,3,0},
    {"Aurora",10,4,0},{"Infinite",12,4.5,0},{"Admin",0,4,6},{"Hacker",0,7,7},{"Titan",0,12,8}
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
    rate=math.ceil(rate*(5+(d.drill or 0))/5)*(d.trainingRush and 2 or 1)
    rate=math.ceil(rate*(1+d.bracer*.1))
    local paid=a[4]>0 and not d[R.offers[a[4]].owned]
    return rank,mult,rate,d.r>=rank and not paid,paid
end
function R.goalSparks(n)
    return n==0 and 5 or n==1 and 20 or n==2 and 50 or 100+(n-3)*75
end
function R.prize(n) return math.min(20,4+2*n) end
function R.petGain(i,level)
    if i==0 or level<1 then return 0 end
    return R.Eggs[i][7]+(level-1)*3+5*R.fusion(level)
end
function R.petBonus(d)
    local id=d.pet or 0
    return id==0 and 0 or R.petGain(id,d.pets[id])+R.forms[R.bestForm(d,id)][3]
end
function R.charmCost(d,i)
    local def=R.Charms[i]
    local lv=d[def[2]]
    return def[6]*(lv+1),({0,50,150})[lv+1] or 0
end
function R.reach(d)
    return ((d.magnet or 0)>0 and 8 or 4)+(d.pull or 0)+.5*(d.reach or 0)
end
function R.time(d,t)
    if d.fixedHour~=nil then return d.fixedHour end
    return ((t-(d.sunrise or 0))/R.Cycle*24+9.5)%24
end


function R.cap(d) return 6+3*d.pack+2*(d.pocket or 0)+2*(d.storage or 0)+(d.satchel and 6 or 0) end
function R.speed(d) return 18+2*d.speed end
function R.cost(l) return 30*(l+1)^2 end
function R.goal(d) return 1500+700*d.r+260*d.r^2 end
function R.mult(d)
    return (1+d.r*.5)*(1+(R.petBonus(d)+10*d.crest+5*d.banking+4*d.lens+R.rank(d)-1)/100)
        *(d.vip and 1.5 or 1)*(d.boost>0 and 2 or 1)*(d.eclipse and 3 or 1)
end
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
function R.bank(d,storm,amount)
    return math.floor((amount or d.bag)*R.rates[d.world]*R.mult(d)*(storm and 2 or 1))
end
function R.buy(d,key)
    if key=="rebirth" then
        if d.bag>0 or d.unlocked<3 or d.coins<R.goal(d) then return false end
        d.r=d.r+1
        d.coins,d.bag,d.pack,d.speed,d.world,d.unlocked=0,0,0,0,1,1
        for _,skill in ipairs(R.Skills) do d[skill.key]=0 end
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
-- The island activity and the classic spark route share the same progression.
R.activities={"Koi fishing","Magma titan","Sky chimes"}
R.fish={
    {"Sun koi","FFA243",2,1.65,.16,9},
    {"Jade koi","67FFB8",3,1.48,.15,12},
    {"Moon koi","C7A7FF",3,1.32,.13,15},
}
R.notes={"4DE7FF","F593FF","FFE257","60FFAC"}
R.beat=.78
function R.island(d)
    return not (d.run or d.port or d.lesson or d.trial)
end
function R.feature(d)
    return R.island(d) and not d.sparkRun
end
function R.reel(a,t)
    local position=1-math.abs((math.max(0,t-a.start)/R.fish[a.fish][4])%2-1)
    return position,math.abs(position-a.target)<=R.fish[a.fish][5]
end
function R.safeLane(a,x,z)
    return math.abs(x-a.lane*10)<=4.8 and math.abs(z-4)<=6
end
function R.chime(a,t)
    local beat=(t-a.show)/R.beat
    if beat>=#a.notes then return nil,true end
    if beat>=0 and beat%1<.73 then return a.notes[1+math.floor(beat)],false end
    return nil,false
end
return R
