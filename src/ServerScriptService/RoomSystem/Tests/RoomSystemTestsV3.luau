--!strict
local SSS=game:GetService("ServerScriptService")
local Http=game:GetService("HttpService")
local Original=SSS.RoomSystem
local Tests={}
function Tests.Run()
 local Temp=Instance.new("Folder"); Temp.Name="_RoomTest_"..Http:GenerateGUID(false); Temp.Parent=SSS
 for _,Name in ipairs({"RoomRegistry","RouteManager","ObjectManager","OccupancyManager","DoorManager","RoomManager"}) do Original[Name]:Clone().Parent=Temp end
 local C=Instance.new("Folder"); C.Name="Controllers"; C.Parent=Temp
 Original.Controllers.BasicRoom:Clone().Parent=C
 local Registry=require(Temp.RoomRegistry); local Route=require(Temp.RouteManager)
 local Obj=require(Temp.ObjectManager); local Occ=require(Temp.OccupancyManager)
 local Basic=require(C.BasicRoom); local Manager=require(Temp.RoomManager); local Door=require(Temp.DoorManager)
 local Results={}; local Made={}; local A="A"..Http:GenerateGUID(false); local B="B"..Http:GenerateGUID(false)
 local function Check(Name,Fn) local Ok,Value=pcall(Fn); table.insert(Results,{Name=Name,Pass=Ok,Detail=tostring(Value)}) end
 local function Make(X) local R,E=Manager.Generate("Office_01",CFrame.new(X,0,1200)); assert(R,E); table.insert(Made,R); return R end
 Check("Registry",function() local N,E=Registry.Refresh(); assert(N==7); assert(next(E)==nil); return "7 valid" end)
 Check("Lifecycle",function() local R=Make(0); assert(Basic.GetState(R)=="Ready"); assert(Manager.SetActive(R)); assert(Manager.SetInactive(R)); return "Ready/Active/Inactive" end)
 Check("Door link and alignment",function() local R=Make(40); local T,E=Door.GenerateFromDoor(R,"Door_01","Office_01"); assert(T,E); table.insert(Made,T); assert(Door.GetConnectedRoom(R,"Door_01")==T); local X=Door.GetExitPoint(R,"Door_01"); local I=T.Points.EntryPoint; assert((X.Position-I.Position).Magnitude<.01); assert(X.CFrame.LookVector:Dot(I.CFrame.LookVector)<-.99); return "linked and aligned" end)
 Check("Route isolation",function() local R1=Make(100); local R2=Make(140); assert(Route.CreateRoute(A,"TA")); assert(Route.CreateRoute(B,"TB")); assert(Route.AddRoom(A,R1)); assert(Route.AddRoom(B,R2)); local T,E=Door.GenerateFromRoute(A,R1,"Door_01","Office_01"); assert(T,E); table.insert(Made,T); assert(Route.GetRoomRoute(T)==A); assert(not Route.AddRoom(B,R1)); return "isolated" end)
 Check("Object state",function() local R=Make(200); local F=Instance.new("Folder"); F.Name="Interactions"; F.Parent=R; local P=Instance.new("Part"); P.Parent=F; assert(Obj.Register(R,"P",P,"Idle")); assert(Obj.SetState(R,"P","Used")); assert(Obj.GetState(R,"P")=="Used"); assert(not Obj.Register(R,"P",P)); return "registered" end)
 Check("Unload cleanup",function() local R=Make(240); local F=Instance.new("Folder"); F.Name="Interactions"; F.Parent=R; local P=Instance.new("Part"); P.Parent=F; assert(Obj.Register(R,"Q",P)); assert(Route.AddRoom(B,R)); assert(Manager.Unload(R)); assert(Basic.GetState(R)==nil); assert(Obj.Get(R,"Q")==nil); assert(Route.GetRoomRoute(R)==nil); return "cleared" end)
 Route.RemoveRoute(A); Route.RemoveRoute(B); for _,R in ipairs(Made) do if R.Parent then Manager.Unload(R) end end; Temp:Destroy()
 local Passed=0; for _,R in ipairs(Results) do if R.Pass then Passed+=1 end end
 return {Passed=Passed,Failed=#Results-Passed,Total=#Results,Results=Results}
end
return Tests