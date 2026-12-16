-- Stormkeepers | persistent LocalScript, also handles late joins and character resets
if not game:IsLoaded() then game.Loaded:Wait() end
local S=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local E=S:WaitForChild("Storm")
local UI=require(S:WaitForChild("Interface"))
local Scene=require(S:WaitForChild("Presentation"))
Scene.station=UI.station
local data,ending=nil,0
E.OnClientEvent:Connect(function(d,q,finish,kind,msg,n,list)
    data,ending=d,finish
    local t=workspace:GetServerTimeNow()
    Scene.update(d,kind,msg,n,list,t)
    UI.update(d,q,finish,kind,msg,n)
end)
Run.RenderStepped:Connect(function(dt)
    if not data then return end
    local t=workspace:GetServerTimeNow()
    Scene.frame(data,t,dt,ending,UI.busy())
    UI.frame(t,dt,Scene.target)
end)
task.spawn(function()
    repeat E:FireServer("sync") task.wait(1.5) until data
end)
