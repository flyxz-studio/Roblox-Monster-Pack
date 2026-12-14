-- Studio showcase only. Fixed anchors, no movement AI. Idle clip samples every 4 Blender frames.
local RunService=game:GetService("RunService")
local HttpService=game:GetService("HttpService")
local folder=script.Parent
local player=game.Players.LocalPlayer
local impact=function() end
local moves={
    Slime={"Springback","hop",1.22,1},
    MushroomSlime={"Cap Bounce","hop",1.48,.8},
    Bunny={"Double Bound","hop",1.05,1.3},
    LeafPixie={"Leaf Spiral","fly",1.15,1},
    Turtle={"Shell Spin","spin",1.65,1},
    BloomSprite={"Bloom Dive","fly",1.36,-1},
    RockSprout={"Pebble Pound","slam",1.35,.65},
    GrassSnake={"Coil Snap","coil",1.18,1},
    ForestWolf={"Wild Pounce","rush",1.12,1},
    Fawn={"Spring Kick","rush",1.24,.7},
    Deerling={"Antler Rush","rush",1.48,.9},
    FlowerGolem={"Petal Sweep","sweep",1.65,1},
    MossGolem={"Moss Crush","slam",1.94,.86},
    PetalGolem={"Rosette Spin","sweep",1.48,-1},
    WoodGolem={"Timber Drop","slam",2.04,.94},
    TreeSpirit={"Branch Wave","sweep",2.14,1},
    ForestGuardian={"Canopy Charge","rush",1.78,.82},
    NatureGolem={"Fault Line","slam",2.2,1},
    LeafDragon={"Gale Dive","dragon",2.16,1},
    AncientEnt={"Rootquake","slam",2.56,1},
    VerdantKing={"Verdant Rupture","slam",2.85,1},
}
-- Rotate through the full set in a different order each round.
local options={
    Slime={moves.Slime,{"Jelly Roll","roll",1.55,1},{"Meadow Ripple","pulse",1.7,1}},
    MushroomSlime={moves.MushroomSlime,{"Cap Tumble","roll",1.78,1},{"Spore Burst","pulse",1.95,1}},
    Bunny={moves.Bunny,{"Burrow Spin","roll",1.38,1},{"Hind Kick","kick",1.48,1}},
    LeafPixie={moves.LeafPixie,{"Breeze Dash","charge",1.38,1},{"Pollen Flare","pulse",1.64,1}},
    Turtle={moves.Turtle,{"Boulder Roll","roll",2.12,1},{"Shell Drop","hop",1.9,1}},
    BloomSprite={moves.BloomSprite,{"Petal Rush","charge",1.42,1},{"Flower Burst","pulse",1.82,1}},
    RockSprout={moves.RockSprout,{"Pebble Sweep","sweep",1.52,1},{"Stone Jab","punch",1.46,1}},
    GrassSnake={moves.GrassSnake,{"Tail Fan","tail",1.6,1},{"Grass Ripple","pulse",1.64,1}},
    ForestWolf={moves.ForestWolf,{"Briar Rush","charge",1.56,1},{"Pack Howl","pulse",1.86,1}},
    Fawn={moves.Fawn,{"Meadow Dash","charge",1.58,1},{"Hoof Kick","kick",1.46,1}},
    Deerling={moves.Deerling,{"Bramble Charge","charge",1.95,1},{"Back Kick","kick",1.67,1}},
    FlowerGolem={moves.FlowerGolem,{"Bloom Hammer","slam",2.03,1},{"Thorn Fist","punch",1.58,1}},
    MossGolem={moves.MossGolem,{"Moss Arc","sweep",1.88,1},{"Granite Fist","punch",1.72,1}},
    PetalGolem={moves.PetalGolem,{"Petal Fall","slam",1.98,1},{"Bud Punch","punch",1.63,1}},
    WoodGolem={moves.WoodGolem,{"Bark Sweep","sweep",2.14,1},{"Trunk Fist","punch",1.78,1}},
    TreeSpirit={moves.TreeSpirit,{"Branch Jab","punch",1.93,1},{"Grove Pulse","pulse",2.32,1}},
    ForestGuardian={moves.ForestGuardian,{"Crown Rush","charge",2.08,1},{"Grove Call","pulse",2.35,1}},
    NatureGolem={moves.NatureGolem,{"Vine Sweep","sweep",2.12,1},{"Stone Fist","punch",1.88,1}},
    LeafDragon={moves.LeafDragon,{"Canopy Tail","tail",2.1,1},{"Gale Roar","pulse",2.32,1}},
    AncientEnt={moves.AncientEnt,{"Ancient Arc","sweep",2.28,1},{"Root Reach","punch",2.12,1}},
    VerdantKing={moves.VerdantKing,{"Royal Sweep","sweep",2.58,1},{"Kings Fist","punch",2.35,1}},
}
local random=Random.new()
local function nextMove(row)
    if #row.bag==0 then
        local first=random:NextInteger(1,3)
        if first==row.previous then first=first%3+1 end
        local second=(first-1+random:NextInteger(1,2))%3+1
        row.bag={6-first-second,second,first}
    end
    row.previous=table.remove(row.bag)
    return options[row.id][row.previous]
end
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local function warnZone(row,pos)
    local k=row.move[2]
    local duration=row.move[3]*.55
    local normal=row.facing
    local cf=CFrame.lookAt(pos+Vector3.yAxis*.105,pos+Vector3.yAxis*.105+normal)
    local radius=row.radius
    local function mark(frame,w,l,color)
        local p=Instance.new("Part")
        p.Name="MeadowTell"
        p.Anchored=true
        p.CanCollide=false
        p.CanTouch=false
        p.CanQuery=false
        p.CastShadow=false
        p.Material=Enum.Material.Neon
        p.Color=color
        p.Size=Vector3.new(w,.055,l)
        p.CFrame=frame
        p.Transparency=.58
        p.Parent=workspace
        Debris:AddItem(p,duration)
        Tween:Create(p,TweenInfo.new(duration),{Transparency=.04}):Play()
    end
    local amber=Color3.fromRGB(255,168,53)
    local coral=Color3.fromRGB(255,89,87)
    local function arc(center,r,span,color)
        local count=math.ceil(16*span/(2*math.pi))
        for i=1,count do
            local angle=((i-.5)/count-.5)*span
            mark(center*CFrame.Angles(0,angle,0)*CFrame.new(0,0,-r),r*span/count*.84,.145,color)
        end
    end
    if k=="roll" or k=="charge" or k=="punch" or k=="kick" then
        local length=math.max(1.5,row.target.Magnitude)
        local track=cf+(row.target-normal*length)
        for _,sign in {-1,1} do
            mark(track*CFrame.new(sign*radius*.48,0,-length*.5),.13,length,amber)
            mark(track*CFrame.new(sign*.44,0,-length+.42)*CFrame.Angles(0,-sign*.77,0),.16,1.3,amber)
        end
    elseif k=="tail" or k=="sweep" then
        arc(cf,radius,math.pi*1.35,coral)
    elseif k=="slam" then
        for _,s in {-1,1} do
            arc(cf*CFrame.new(s*row.h*.33,0,-row.h*.13),radius*.63,2*math.pi,coral)
        end
    else
        arc(cf+row.target,radius,2*math.pi,k=="pulse" and Color3.fromRGB(211,124,255) or amber)
    end
end
-- Is the player inside this attack's warning zone (the same shapes warnZone draws)? Flat distances; +1.2 = body.
local hurt={FireServer=function() end}
local function flat(v) return Vector3.new(v.X,0,v.Z) end
local function inZone(row,pos,at)
    local k=row.move[2]
    local p=flat(at)
    local o=flat(pos)
    if k=="roll" or k=="charge" or k=="punch" or k=="kick" then
        local a,b=o,o+flat(row.target)
        local ab=b-a
        local t=ab.Magnitude>0.01 and math.clamp((p-a):Dot(ab)/ab:Dot(ab),0,1) or 0
        return (p-(a+ab*t)).Magnitude<=row.radius*.55+1.2
    elseif k=="slam" then
        local cf=CFrame.lookAt(o,o+row.facing)
        for _,s in {-1,1} do
            if (p-(cf*CFrame.new(s*row.h*.33,0,-row.h*.13)).Position).Magnitude<=row.radius*.63+1.2 then return true end
        end
        return false
    elseif k=="tail" or k=="sweep" then
        return (p-o).Magnitude<=row.radius+1.2
    end
    return (p-(o+flat(row.target))).Magnitude<=row.radius+1.2
end

local active={}
local function register(model)
    if not model:IsA("Model") or not model:GetAttribute("MonsterId") then return end
    local move=moves[model:GetAttribute("MonsterId")]
    if not move or active[model] then return end
    local row={joints={},stretch={},fx={},arcs={},bag={},move=move,h=model:GetAttribute("HeightStuds"),last=0,ready=0}
    row.id=model:GetAttribute("MonsterId")
    row.seed=(tonumber(model.Name:match("^%d+")) or 1)*2.39996
    row.speed=math.clamp(1.22-row.h*.017,.72,1.22)
    row.look=0
    row.slime=row.id:find("Slime")~=nil
    row.details={}
    row.byName={}
    model:SetAttribute("PreviewMove",move[1])
    for _,o in model:GetDescendants() do
        if o:IsA("Motor6D") and o.Name~="Squash" then
            local role=o:GetAttribute("Detail")
            if role then
                table.insert(row.details,{o,role,o.Part1.Size,o.C0.Position,Vector3.one})
                continue
            end
            local frames={}
            local squash=false
            for i,k in (o:FindFirstChild("Idle") and HttpService:JSONDecode(o.Idle.Value) or {}) do
                frames[i]={CFrame.new(k[1],k[2],k[3],k[4],k[5],k[6],k[7]),k[8]}
                if k[8]~=1 then squash=true end
            end
            local n=o.Name:gsub(" Joint$","")
            local side=(n:find("%-1") or n:find("%.R")) and -1 or 1
            local num=tonumber(n:match("[._](%d+)$")) or 0
            table.insert(row.joints,{o,frames,n,side,num})
            row.byName[n]=o
            if n=="Shin1" then row.legA=o.C0.Position end
            if n=="Foot1" then row.legB=o.C0.Position end
            if squash then
                -- Slime's squash is non-rigid. Only its axis-aligned blocks need animated sizes.
                row.squash=frames
                for _,mo in model:GetDescendants() do -- already converted earlier (registered again after a rescale)
                    if mo:IsA("Motor6D") and mo.Name=="Squash" then table.insert(row.stretch,{mo,mo.C0,mo.Part1.Size}) end
                end
                for _,p in model:GetDescendants() do
                    if p:IsA("BasePart") and p.Transparency<1 then
                        local rigid=p:FindFirstChildOfClass("WeldConstraint")
                        if rigid and rigid.Enabled then
                            local motor=Instance.new("Motor6D")
                            motor.Name="Squash"
                            motor.Part0=rigid.Part0
                            motor.Part1=p
                            motor.C0=rigid.Part0.CFrame:ToObjectSpace(p.CFrame)
                            rigid.Enabled=false
                            motor.Parent=p
                            table.insert(row.stretch,{motor,motor.C0,p.Size})
                        end
                    end
                end
            end
        elseif o:IsA("Beam") or o:IsA("ParticleEmitter") then
            table.insert(row.fx,o)
            if o:IsA("Beam") then row.color=o.Color.Keypoints[1].Value end
        elseif o:IsA("Attachment") and o.Name:match("^Ring ") then
            table.insert(row.arcs,{o,o.Position})
        end
    end
    local j=row.byName
    if j.Pelvis and j.Chest then
        row.legs={}
        for _,id in {"Fore.L","Fore.R","Rear.L","Rear.R"} do
            local hip,knee,foot=j[id],j[id..".Shin"],j[id..".Foot"]
            local front=id:sub(1,4)=="Fore"
            if hip and knee and foot then
                local point=j.Pelvis.C0.Position+hip.C0.Position+knee.C0.Position+foot.C0.Position
                if front then point+=j.Chest.C0.Position end
                table.insert(row.legs,{hip,knee,foot,front,point})
            end
        end
    end
    active[model]=row
end
folder.ChildAdded:Connect(register)
folder.ChildRemoved:Connect(function(model) active[model]=nil end)
for _,model in folder:GetChildren() do register(model) end

-- Growth (attribute Grow, set by the server when someone locks on): every animated part back to rest, scale the
-- model, register it again so the idle clip uses the new sizes. duration > 0 animates the growth (the encounter).
local function rescale(model,target,duration)
    local row=active[model]
    if row then
        for _,d in row.details do d[1].Transform=CFrame.identity d[1].Part1.Size=d[3] end
        for _,p in row.stretch do p[1].Transform=CFrame.identity p[1].Part1.Size=p[3] end
        for _,j in row.joints do j[1].Transform=CFrame.identity end
        active[model]=nil
    end
    local base=model:GetAttribute("BaseHeight") or model:GetAttribute("HeightStuds") or 4
    model:SetAttribute("BaseHeight",base)
    local s0=model:GetScale()
    if duration and duration>0 then
        local t0=os.clock()
        while os.clock()-t0<duration and model.Parent do
            local u=(os.clock()-t0)/duration
            model:ScaleTo(math.max(.05,s0+(target-s0)*Tween:GetValue(u,Enum.EasingStyle.Back,Enum.EasingDirection.Out)))
            RunService.RenderStepped:Wait()
        end
    end
    if not model.Parent then return end
    model:ScaleTo(target)
    model:SetAttribute("HeightStuds",base*target)
    register(model)
end
local grow=Instance.new("BindableFunction") -- the encounter animates its own monster's growth through this
grow.Name="Rescale"
grow.OnInvoke=function(model,target,duration) rescale(model,target,duration) return true end
grow.Parent=folder
local watched={}
local function watchGrow(model)
    if not model:IsA("Model") or watched[model] then return end
    watched[model]=true
    model:GetAttributeChangedSignal("Grow"):Connect(function()
        if model:GetAttribute("GrowLocal") then return end -- the encounter is animating it
        task.spawn(rescale,model,model:GetAttribute("Grow") or 1,0)
    end)
    local g=model:GetAttribute("Grow")
    if g and g~=model:GetScale() then task.spawn(rescale,model,g,0) end -- joined late: catch up
end
folder.ChildAdded:Connect(watchGrow)
for _,model in folder:GetChildren() do watchGrow(model) end
local function smooth(v)
    v=math.clamp(v,0,1)
    return v*v*(3-2*v)
end
local function pose(row,u)
    local kind,k=row.move[2],row.move[4]
    local h=row.h
    local a=smooth(u/.31)
    local hit=smooth((u-.31)/.24)
    local back=smooth((u-.62)/.38)
    local wind=a-hit
    local strike=hit-back
    local rise=math.sin(math.pi*hit)
    local rebound=math.sin(math.pi*back)
    local jump=rise+rebound*.57
    local pitch,yaw,lift,push=0,0,0,strike
    local squash=1
    if kind=="roll" then
        local r=h*.49
        local angle=2*math.pi*(hit-back)
        local pos=row.delta*strike+Vector3.yAxis*(r+.18*h*(rise+rebound))
        local turn=CFrame.Angles(0,row.turn*(wind+strike),0)
        local ball=CFrame.new(pos)*turn*CFrame.Angles(angle,0,0)*CFrame.new(0,-r,0)
        return ball,1-.28*wind+.06*rise,wind,strike,rise
    elseif kind=="charge" then
        pitch=.1*wind-.09*rise
        lift=h*.065*(math.abs(math.sin(3*math.pi*hit))+rebound)
        push-=.095*wind
    elseif kind=="pulse" then
        pitch=.11*wind-.14*strike
        lift=h*(.12*rise+.045*strike)
        squash=1-.32*wind+.38*rise-.16*strike
        push=0
    elseif kind=="kick" then
        yaw=math.pi*(wind+strike)
        pitch=.28*strike-.075*wind
        lift=h*(.17*strike+.07*rise)
        push*=.55
    elseif kind=="punch" then
        push=0
    elseif kind=="tail" then
        yaw=-.84*wind+2*math.pi*hit
        lift=.06*h*rise
        push=0
    elseif kind=="hop" then
        lift=h*jump*k
        squash=1-.26*wind+.18*rise-.28*strike*(1-rebound)+.12*rebound
        if row.move[1]=="Double Bound" then lift+=.95*math.sin(math.pi*a) end
    elseif kind=="slam" then
        pitch=0
        push=0
    elseif kind=="sweep" then
        yaw=0
        push=0
    elseif kind=="fly" or kind=="spin" then
        yaw=2*math.pi*k*hit
        lift=h*(kind=="fly" and (.56*wind+.3*jump) or .18*jump)
        pitch=.24*rise
    elseif kind=="coil" then
        yaw=.56*wind
    else
        pitch=.23*rise-.095*wind
        lift=h*(kind=="dragon" and .35 or .22)*jump*k
    end
    local offset=row.delta*push
    local cf=CFrame.new(offset.X,lift,offset.Z)*CFrame.Angles(pitch,yaw+row.turn*(wind+strike),0)
    return cf,squash,wind,strike,rise
end
local function limb(n,kind,k,wind,strike,rise)
    local s=n:find("%-1") and -1 or 1
    local x,y,z=0,0,0
    if kind=="punch" then
        if n=="Torso" then x=.19*strike-.11*wind y=.61*wind-.79*strike
        elseif n:match("^Arm") then
            x=s>0 and (-.58*wind-1.6*strike) or (-1.1*wind+.31*strike)
            z=s*.33*wind
        elseif n:match("^Elbow") then x=s>0 and -1.26*wind or -.72*(wind+strike)
        elseif n:match("^Hand") then y=-s*.5*strike
        elseif n=="Head" then y=-.44*wind+.56*strike end
        return CFrame.Angles(x,y,z)
    elseif kind=="roll" then
        if n=="Head" then return CFrame.new(0,0,-.38*(wind+strike))*CFrame.Angles(.45*wind,0,0) end
        if n:match("^Ear") or n=="Cap" then x=-.94*(wind+strike)
        elseif n:match("^Foot") then x=.8*(wind+strike) end
    elseif kind=="charge" then
        local side=n:find("%.L") and 1 or -1
        if n=="Head" or n:match("^Neck") then x=.37*wind-.19*strike
        elseif n:match("^Fore%.[RL]$") then x=side*(.56*rise-.68*wind)
        elseif n:match("^Rear%.[RL]$") then x=-side*.71*rise
        elseif n:match("^Wing") then z=s*(.87*wind-.82*rise)
        elseif n:match("^Arm") then x=.85*(wind+strike)
        elseif n:match("^Tail") then x=.59*wind end
    elseif kind=="kick" then
        if n:match("^Rear%.[RL]$") or n:find(", 1%)") then x=-.7*wind+1.23*strike
        elseif n:match("^Rear.*Shin$") then x=.89*wind-.45*strike
        elseif n:match("^Ear") then x=.88*wind
        elseif n=="Head" then x=.39*strike end
    elseif kind=="pulse" then
        if n=="Head" or n=="Cap" then x=.35*wind-.64*strike
        elseif n:match("^Wing") or n:match("^Arm") then z=s*(1.16*strike-.43*wind)
        elseif n=="Jaw" then x=-.77*strike
        elseif n:match("^Segment") then x=.045*wind-.055*strike
        elseif n:match("^Neck") then x=.18*wind-.22*strike end
    elseif kind=="tail" then
        if n:match("^Tail") or n:match("^Segment") then y=.13*wind-.15*rise
        elseif n=="Head" then y=.61*wind-.42*strike
        elseif n:match("^Wing") then z=s*.52*wind end
    elseif n:match("^Arm") then
        if kind=="slam" then
            local extra=n:match("_1") and .45*rise or 0
            x=-2.4*k*wind-.21*strike-extra
            z=s*.16*wind
        else
            x=-1.24*(wind+strike)
            z=s*(.57*wind+.22*rise)
        end
    elseif n:match("^Elbow") then x=-.38*wind
    elseif n=="Torso" then x=.27*strike-.19*wind
        if kind=="sweep" then y=k*(.75*wind-1.08*strike) end
    elseif n:match("^Wing") then z=s*(.67*wind-.56*strike+.36*rise)
    elseif n:match("^Fore%.[RL]$") then x=-.85*rise+.22*strike
    elseif n:match("^Rear%.[RL]$") then x=.55*rise
    elseif n:match("^Neck") then x=(kind=="dragon" and .14 or .36)*(strike-wind)
    elseif n:match("^Segment") then x=.04*(strike-wind) y=.032*wind
    elseif n=="Jaw" then x=-.56*(rise+strike*.5)
    elseif n=="Head" or n=="Cap" then x=.25*strike-.18*wind
    elseif n:match("^Ear") then x=-.7*rise+.43*strike
    else return CFrame.identity end
    return CFrame.Angles(x,y,z)
end
local sin,cos,pi=math.sin,math.cos,math.pi
local rot,shift=CFrame.Angles,CFrame.new
local function details(row,scale,blink,look,flick,breath,load,hit,flap)
    for _,d in row.details do
        local motor,role,size,p=d[1],d[2],d[3],d[4]
        local side=p.X<0 and -1 or 1
        local offset=p*(scale-Vector3.one)
        local cf=CFrame.identity
        local v=scale
        if role=="Eye" or role=="Gleam" then
            local open=1-.91*blink-.28*load
            v=scale*Vector3.new(1,math.max(.08,open),1)
            local gaze=role=="Gleam" and .38 or .052
            local down=role=="Gleam" and .48 or .05
            local slide=look*size.X*gaze
            offset+=Vector3.new(slide,-size.Y*(1-open)*down,0)
        elseif role=="Brow" then
            cf=rot(0,0,side*(.14*look+.23*load-.09*breath))
            offset+=Vector3.yAxis*size.Y*(.05*breath-.1*load+.06*hit)
        elseif role=="Swivel" then
            cf=rot(.14*breath-.65*load,.32*look+side*.4*flick,side*(.22*flick+.13*hit))
        elseif role=="Bobtail" then
            offset+=Vector3.yAxis*size.Y*(.16*breath+.24*flick+.33*hit)
        elseif role=="WingTip" then
            cf=rot(.12*flap,side*(.22*flap-.29*load),side*(.16*flap+.17*hit))
        elseif role=="Mouth" then
            v*=Vector3.new(1,1+.32*breath+1.1*load+.55*hit,1)
        elseif role=="Smile" then
            cf=rot(0,0,side*(.35*breath+.5*hit))
        end
        motor.Transform=shift(offset)*cf
        if v~=d[5] then motor.Part1.Size=size*v d[5]=v end
    end
end
-- Hip, knee and ankle bends share a planted foot. Cancel the accumulated
-- translation at the foot so different leg proportions keep their own stance.
local function bendLeg(row,angle)
    local upper,lower=rot(-angle,0,0),rot(angle*2,0,0)
    local a,b=row.legA,row.legB
    local lost=a+b-upper*a-upper*lower*b
    return upper,lower,shift(upper*Vector3.new(0,0,lost.Z))*upper,lost.Y
end
-- Solve each four-legged stance in Base space. The feet release for the leap.
local function plant(row,weight,step)
    if weight<=0 then return end
    local j=row.byName
    local pelvis=j.Pelvis.C0*j.Pelvis.Transform
    local chest=pelvis*j.Chest.C0*j.Chest.Transform
    for _,leg in row.legs do
        local hip,knee,foot,front=leg[1],leg[2],leg[3],leg[4]
        local parent=front and chest or pelvis
        local a,b=knee.C0.Position,foot.C0.Position
        local target=leg[5]
        if front and hip==j["Fore.L"] then
            target+=Vector3.new(0,.82,1)*step*row.h*.037
        end
        local aim=parent:PointToObjectSpace(target)-hip.C0.Position
        local l1,l2=a.Magnitude,b.Magnitude
        local length=math.clamp(aim.Magnitude,math.abs(l1-l2)+.001,l1+l2-.001)
        local axis=aim.Unit
        local across=Vector3.xAxis:Cross(axis).Unit*(front and 1 or -1)
        local along=(l1*l1-l2*l2+length*length)/(2*length)
        local mid=axis*along+across*math.sqrt(math.max(0,l1*l1-along*along))
        local upper=CFrame.fromRotationBetweenVectors(a.Unit,mid.Unit)
        local lower=CFrame.fromRotationBetweenVectors(b.Unit,(axis*length-mid).Unit)
        hip.Transform=hip.Transform:Lerp(upper,weight)
        knee.Transform=knee.Transform:Lerp(upper:Inverse()*lower,weight)
        foot.Transform=foot.Transform:Lerp((parent.Rotation*lower):Inverse(),weight)
    end
end
local nearest,manual
local scan,auto,expires=0,0,0
player:GetAttributeChangedSignal("PreviewRequest"):Connect(function()
    -- Recheck range on the next physics step and buffer one late press during recovery.
    scan=0
    manual=true
    expires=os.clock()+.4
end)
RunService.PreSimulation:Connect(function()
    local now=os.clock()
    local char=player.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    if now>=scan then
        scan=now+.2
        nearest=nil
        local best=math.huge
        for model,row in active do
            -- only your angry monster (the encounter, after its intro) attacks; the rest stay calm
            if root and model.PrimaryPart and model:GetAttribute("Angry") and not model:GetAttribute("Dead") then
                local d=(root.Position-model.PrimaryPart.Position).Magnitude
                if d<math.max(14,row.h*.95) and d<best then nearest=model best=d end
            end
        end
        player:SetAttribute("NearbyMonster",nearest and nearest:GetAttribute("MonsterId"))
    end
    if manual==true then manual=nearest end
    if manual~=nearest or now>expires then manual=nil end
    local time=workspace:GetServerTimeNow()
    for model,row in active do
        if not model.PrimaryPart or (model:GetAttribute("Dead") and not row.start) then continue end
        local pos=model.PrimaryPart.Position
        local dist=(workspace.CurrentCamera.CFrame.Position-pos).Magnitude
        local fx=model:GetAttribute("VFXEnabled") and player:GetAttribute("MeadowFX")~=false and dist<115
        if row.visible~=fx then
            row.visible=fx
            for _,o in row.fx do o.Enabled=fx end
        end
        if nearest==model and root and not row.start and (manual==model or (player:GetAttribute("AutoPreview")~=false and now>=auto and now>=row.ready)) then
            local d=(root.Position-pos)*Vector3.new(1,0,1)
            local length=math.min(math.max(0,d.Magnitude-.8),math.clamp(row.h*.54,7,10))
            row.delta=d.Magnitude>.01 and d.Unit*length or Vector3.zero
            row.move=nextMove(row)
            local attack=row.move[2]
            local locked=attack=="slam" or attack=="pulse"
            row.turn=(locked or d.Magnitude<.01) and 0 or math.atan2(d.X,d.Z)
            row.facing=Vector3.new(math.sin(row.turn),0,math.cos(row.turn))
            row.target=row.delta
            row.radius=math.clamp(row.h*.33,1.7,6)
            if attack=="pulse" or attack=="tail" or attack=="sweep" then
                row.target=Vector3.zero
                row.radius=math.clamp(row.h*(attack=="tail" and .72 or .49),3.7,12)
            elseif attack=="punch" then
                row.target=row.facing*row.h*.46
            elseif attack=="kick" then
                row.target=row.delta*.55+row.facing*row.h*.54
            end
            if fx then warnZone(row,pos) end
            model:SetAttribute("PreviewMove",row.move[1])
            model:SetAttribute("AttackType",attack)
            manual=nil
            row.start=now
            row.hit=false
            row.ready=now+row.move[3]+3.6
            auto=now+row.move[3]+1.2
            model:SetAttribute("PreviewActive",true)
        end
        if not row.start and (dist>135 or now-row.last<(dist>65 and .1 or 1/35)) then continue end
        local dt=math.min(now-row.last,.2)
        row.last=now
        local t=((time+row.seed)%4)/4
        local i=math.floor(t*24)+1
        local alpha=t*24%1
        if fx then
            local r=1+.035*math.sin(2*math.pi*t)
            for _,a in row.arcs do a[1].Position=a[2]*r end
        end
        local idle=model:GetAttribute("IdleEnabled")
        if not idle and not row.playing and not row.start then continue end
        row.playing=idle
        local u=row.start and math.min(1,(now-row.start)/row.move[3]) or 0
        local base,q,wind,strike,rise=CFrame.identity,1,0,0,0
        if row.start then base,q,wind,strike,rise=pose(row,u) end
        local kind=moves[row.id][2]
        local clock=now*row.speed+row.seed
        local beat=clock*2.7
        local life=idle and 1 or 0
        local breath=sin(beat)*life
        local slow=sin(clock*1.6)*life
        local pulse=(clock%5.8)
        local flick=sin(pi*math.clamp((pulse-.4)/.54,0,1))*life
        local accent=sin(pi*math.clamp((pulse-2.2)/1.35,0,1))*life
        local focus=0
        if root and nearest==model and idle then
            local to=root.Position-pos
            focus=math.clamp(math.atan2(to.X,math.max(1,to.Z)),-.8,.8)
        end
        row.look+=(focus-row.look)*math.min(1,dt*6)
        local look=(.42*slow+.49*accent+row.look)*(1-strike)*life
        local blink=math.max(0,1-math.abs((clock%3.6)-.42)/.125)*life*(1-wind)*(1-strike)
        local flap=sin(clock*(kind=="dragon" and 3.8 or 12)-.78)*life
        local impactPulse=sin(pi*math.clamp((u-.54)/.17,0,1))
        local recovery=sin(pi*math.clamp((u-.68)/.32,0,1))
        -- Settle the idle layer before contact so the strike is independent of breathing phase.
        local contact=row.move[2]=="slam" and (smooth((u-.35)/.18)-smooth((u-.62)/.22)) or 0
        local body,thigh,knee,ankle=CFrame.identity
        if row.legA then
            local depth=(.16+.085*breath+.18*accent)*life+.38*wind+.22*impactPulse
            depth+=(.42-depth)*contact
            local lift
            thigh,knee,ankle,lift=bendLeg(row,depth)
            body=shift(0,lift,0)
        elseif kind=="fly" then
            body=shift(.058*row.h*slow,row.h*(.055*breath+.12*accent),0)*rot(-.1*breath,.2*look,.14*slow)
        elseif row.slime then
            local bounce=math.max(0,sin(math.pi*math.clamp((pulse-2.48)/.7,0,1)))*life*(1-wind-strike)
            local prep=sin(pi*math.clamp((pulse-2.25)/.23,0,1))*life
            q*=1-.14*prep+.12*bounce-.07*impactPulse
            body=shift(0,row.h*.26*bounce,0)*rot(.08*breath-.25*rise,.25*look,.13*slow)
        elseif row.id=="Bunny" then
            body=shift(0,.09*accent+.04*breath,0)*rot(-.09*accent-.24*rise,.14*look,.045*slow)
        elseif kind=="spin" then
            body=shift(0,.065*breath,0)*rot(.038*breath,.08*slow,.075*slow)
        end
        local wing=sin(clock*(kind=="dragon" and 3.8 or 12))*life
        for _,joint in row.joints do
            local frames,n,side,num=joint[2],joint[3],joint[4],joint[5]
            local rest=idle and frames[i] and frames[i][1]:Lerp(frames[i+1][1],alpha) or CFrame.identity
            local layer=CFrame.identity
            if n=="Base" then layer=body
            elseif n=="Head" then
                local tilt=.12*breath-.19*accent+.1*flick
                if kind=="spin" then layer=shift(0,0,.24*breath-.62*wind) end
                if kind=="rush" then tilt+=row.id=="ForestWolf" and -.34*accent or .38*accent end
                layer*=rot(tilt+.11*recovery,.39*look,.11*slow)
            elseif n=="Cap" then layer=rot(.16*slow-.17*rise,.16*look,.14*breath+.19*recovery)
            elseif n=="Torso" then
                layer=rot(.064*breath+.14*accent+.09*impactPulse,.25*look-.16*wind,.05*slow)
            elseif n:match("^Thigh") then layer=thigh
            elseif n:match("^Shin") then layer=knee
            elseif n:match("^Foot[%-1]") then layer=ankle
            elseif n:match("^Arm") then
                local swing=sin(beat+side*.55+(num==1 and 1.8 or 0))*life
                layer=rot(.21*swing-.39*accent,.1*slow,side*(.095*breath+.15*accent+.13*recovery))
            elseif n:match("^Elbow") then
                layer=rot(-.19*life+.15*slow-.52*accent+.23*impactPulse,0,side*.075*breath)
            elseif n:match("^Hand") then
                layer=rot(.16*breath+.33*recovery,side*(.24*slow+.29*wind),side*.16*accent)
            elseif n:match("^Wing") then
                local amp=kind=="dragon" and .29 or .51
                layer=rot(.1*flap,side*.16*flap,side*(amp*wing+.26*accent))
            elseif n:match("^Leg") then layer=rot(side*.42*slow+.49*rise,0,.14*side*breath)
            elseif n:match("^Ear") then
                layer=rot(.25*breath+(side<0 and .62 or -.41)*flick+.46*recovery,0,side*.16*slow)
            elseif n:match("^Foot%(") then
                local front=n:find(", %-") and 1 or -1
                layer=rot(front*(.49*rise-.28*wind)+side*.08*breath,0,side*.08*slow)
            elseif n=="Pelvis" then
                layer=shift(0,-row.h*(.012*life+.009*breath+.012*accent),0)*rot(-.018*breath-.033*accent,.038*slow,0)
            elseif n=="Chest" then
                layer=rot(.04*breath-.04*accent,.09*look,.027*slow)
            elseif n:match("^Neck") then
                local bend=kind=="dragon" and .08 or .16
                layer=rot(bend*(slow-accent),bend*look,.04*breath)
            elseif n:match("^Fore") or n:match("^Rear") then
                local front=n:match("^Fore") and 1 or -1
                local paw=math.max(0,accent*front*side)
                local curl=.13*breath*front+.46*paw+.78*rise+.29*recovery
                if n:match("Shin$") then layer=rot(front*curl,0,0)
                elseif n:match("Foot$") then layer=rot(-front*.52*curl,0,.08*slow)
                else layer=rot(-front*.47*curl,0,side*.032*slow) end
            elseif n:match("^Tail") then
                local amp=kind=="dragon" and .095 or .58
                layer=rot(amp*(.3*breath+.48*strike),amp*(sin(beat*1.37-num*.65)*life+.65*rise),0)
            elseif n:match("^Segment") then
                local wave=sin(beat-num*.48)*life
                layer=rot(num>6 and (.067*wave-.12*wind+.09*strike) or 0,.048*wave,.034*wave)
            elseif n=="Jaw" then layer=rot(-.09*life-.085*breath-.49*accent,0,0) end
            if contact>0 and (n=="Torso" or n:match("^Arm") or n:match("^Elbow") or n:match("^Hand")) then
                rest=rest:Lerp(CFrame.identity,contact)
                layer=layer:Lerp(CFrame.identity,contact)
                if n=="Torso" then
                    -- Small waist offsets fitted to the knuckle heights of the four body shapes.
                    local bias=row.id=="VerdantKing" and .023 or row.id=="AncientEnt" and .014 or row.id=="RockSprout" and -.05 or -.028
                    layer*=shift(0,bias*row.h*contact,0)
                end
            end
            if row.start then
                if row.move[2]=="charge" and n=="Fore.L" then
                    layer*=rot(.34*wind*sin(u*49),0,0)
                end
                rest=(n=="Base" and base or limb(n,row.move[2],row.move[4],wind,strike,rise))*rest
            end
            joint[1].Transform=rest*layer
        end
        if row.legs and idle then
            plant(row,1-smooth(u/.28)+smooth((u-.75)/.25),accent)
        end
        local scale=Vector3.one
        if row.squash then
            local f=row.squash
            if idle then q*=f[i][2]+(f[i+1][2]-f[i][2])*alpha end
            local v=Vector3.new(q^-.5,q,q^-.5)
            scale=v
            for _,p in row.stretch do
                p[1].Transform=CFrame.new(p[2].Position*(v-Vector3.one))
                p[1].Part1.Size=p[3]*v
            end
        end
        details(row,scale,blink,look,flick,breath,wind,strike,flap)
        if u>=.55 and not row.hit then
            row.hit=true
            -- the strike lands: still standing in the zone = hit (the server checks and deals the damage)
            if root and model:GetAttribute("Angry") and inZone(row,pos,root.Position) then hurt:FireServer(model) end
            if fx then
                local r=row.radius
                if row.move[2]=="slam" then
                    for _,j in row.joints do
                        if j[3]:match(row.id=="AncientEnt" and "^Hand.*_1" or "^Hand.*_0") then
                            local point=j[1].Part1.Position
                            impact(Vector3.new(point.X,pos.Y,point.Z),row.color,r,true)
                        end
                    end
                else impact(pos+row.target,row.color,r,false) end
            end
        end
        if u==1 then row.start=nil model:SetAttribute("PreviewActive",false) end
    end
end)
