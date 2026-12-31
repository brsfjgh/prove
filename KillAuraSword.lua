local p=game.Players.LocalPlayer
local rs=game:GetService("RunService")
local uis=game:GetService("UserInputService")
local g=Instance.new("ScreenGui",game:GetService("CoreGui"))
g.ResetOnSpawn=false

local BASE_H = 190    -- altura sin sugerencias
local SUGGEST_H = 110 -- altura extra cuando hay sugerencias

local function makeDraggable(frame, dragArea, onClick)
	dragArea = dragArea or frame
	local dragging = false
	local dragInput, dragStart, startPos
	local moved = false

	dragArea.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragStart = input.Position
			startPos = frame.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					if dragging and not moved and onClick then
						onClick()
					end
					dragging = false
				end
			end)
		end
	end)

	dragArea.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	uis.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			if math.abs(delta.X) > 3 or math.abs(delta.Y) > 3 then
				moved = true
			end
			frame.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- Main window (altura base, se expande cuando hay sugerencias)
local f=Instance.new("Frame",g)
f.Size=UDim2.new(0,220,0,BASE_H)
f.Position=UDim2.new(0.5,-110,0.5,-BASE_H/2)
f.BackgroundColor3=Color3.fromRGB(30,30,30)
f.Active=true
f.ClipsDescendants=false

-- Title
local t=Instance.new("TextLabel",f)
t.Size=UDim2.new(1,0,0,25)
t.BackgroundColor3=Color3.fromRGB(20,20,20)
t.Text="Kill Aura"
t.TextColor3=Color3.new(1,1,1)
t.TextScaled=true
t.Font=Enum.Font.GothamBold
t.Active=true
makeDraggable(f, t)

-- Tab bar
local tabBar=Instance.new("Frame",f)
tabBar.Size=UDim2.new(1,0,0,25)
tabBar.Position=UDim2.new(0,0,0,25)
tabBar.BackgroundColor3=Color3.fromRGB(35,35,35)
tabBar.BorderSizePixel=0

local mainTabBtn=Instance.new("TextButton",tabBar)
mainTabBtn.Size=UDim2.new(0.5,-2,1,0)
mainTabBtn.Position=UDim2.new(0,2,0,0)
mainTabBtn.BackgroundColor3=Color3.fromRGB(60,60,60)
mainTabBtn.Text="Main"
mainTabBtn.TextColor3=Color3.new(1,1,1)
mainTabBtn.Font=Enum.Font.GothamBold
mainTabBtn.TextScaled=true

local targetsTabBtn=Instance.new("TextButton",tabBar)
targetsTabBtn.Size=UDim2.new(0.5,-2,1,0)
targetsTabBtn.Position=UDim2.new(0.5,0,0,0)
targetsTabBtn.BackgroundColor3=Color3.fromRGB(40,40,40)
targetsTabBtn.Text="Targets (0)"
targetsTabBtn.TextColor3=Color3.new(1,1,1)
targetsTabBtn.Font=Enum.Font.GothamBold
targetsTabBtn.TextScaled=true

-- Main content
local mainContent=Instance.new("Frame",f)
mainContent.Size=UDim2.new(1,0,1,-50)
mainContent.Position=UDim2.new(0,0,0,50)
mainContent.BackgroundTransparency=1
mainContent.Visible=true

-- Targets content
local targetsContent=Instance.new("Frame",f)
targetsContent.Size=UDim2.new(1,0,1,-50)
targetsContent.Position=UDim2.new(0,0,0,50)
targetsContent.BackgroundTransparency=1
targetsContent.Visible=false

-- Helper para mostrar/ocultar sugerencias y ajustar altura
local function setSuggestionsVisible(v)
	sf.Visible = v
	if v then
		f.Size = UDim2.new(0, 220, 0, BASE_H + SUGGEST_H)
	else
		f.Size = UDim2.new(0, 220, 0, BASE_H)
	end
end

local function switchTab(tab)
	if tab == "main" then
		mainContent.Visible = true
		targetsContent.Visible = false
		mainTabBtn.BackgroundColor3 = Color3.fromRGB(60,60,60)
		targetsTabBtn.BackgroundColor3 = Color3.fromRGB(40,40,40)
	else
		setSuggestionsVisible(false) -- reset al cambiar a Targets
		mainContent.Visible = false
		targetsContent.Visible = true
		mainTabBtn.BackgroundColor3 = Color3.fromRGB(40,40,40)
		targetsTabBtn.BackgroundColor3 = Color3.fromRGB(60,60,60)
	end
end
mainTabBtn.MouseButton1Click:Connect(function() switchTab("main") end)
targetsTabBtn.MouseButton1Click:Connect(function() switchTab("targets") end)

-- ON/OFF
local b=Instance.new("TextButton",mainContent)
b.Size=UDim2.new(1,0,0,30)
b.Position=UDim2.new(0,0,0,0)
b.BackgroundColor3=Color3.fromRGB(50,50,50)
b.Text="OFF"
b.TextColor3=Color3.new(1,0,0)
b.Font=Enum.Font.GothamBold
b.TextScaled=true

-- Range input
local s=Instance.new("TextBox",mainContent)
s.Size=UDim2.new(1,0,0,30)
s.Position=UDim2.new(0,0,0,30)
s.BackgroundColor3=Color3.fromRGB(40,40,40)
s.TextColor3=Color3.new(1,1,1)
s.Font=Enum.Font.GothamBold
s.TextScaled=true
s.Text="15"
s.ClearTextOnFocus=false

-- Range label
local i=Instance.new("TextLabel",mainContent)
i.Size=UDim2.new(1,0,0,25)
i.Position=UDim2.new(0,0,0,60)
i.BackgroundColor3=Color3.fromRGB(20,20,20)
i.TextColor3=Color3.new(1,1,1)
i.Font=Enum.Font.Gotham
i.TextScaled=true
i.Text="Range: 15"
i.TextXAlignment=Enum.TextXAlignment.Center

-- Target search
local ti=Instance.new("TextBox",mainContent)
ti.Size=UDim2.new(1,0,0,30)
ti.Position=UDim2.new(0,0,0,85)
ti.BackgroundColor3=Color3.fromRGB(40,40,40)
ti.TextColor3=Color3.new(1,1,1)
ti.Font=Enum.Font.GothamBold
ti.TextScaled=true
ti.PlaceholderText="Add target (min 3 letters)"
ti.PlaceholderColor3=Color3.fromRGB(150,150,150)
ti.Text=""
ti.ClearTextOnFocus=false

-- Status
local ts=Instance.new("TextLabel",mainContent)
ts.Size=UDim2.new(1,0,0,25)
ts.Position=UDim2.new(0,0,0,115)
ts.BackgroundColor3=Color3.fromRGB(20,20,20)
ts.TextColor3=Color3.new(1,1,1)
ts.Font=Enum.Font.Gotham
ts.TextScaled=true
ts.Text="Targets: none (attack all)"
ts.TextXAlignment=Enum.TextXAlignment.Center

-- Suggestions
local sf=Instance.new("ScrollingFrame",mainContent)
sf.Size=UDim2.new(1,0,0,SUGGEST_H)
sf.Position=UDim2.new(0,0,0,140)
sf.BackgroundColor3=Color3.fromRGB(25,25,25)
sf.BorderSizePixel=0
sf.ScrollBarThickness=4
sf.CanvasSize=UDim2.new(0,0,0,0)
sf.AutomaticCanvasSize=Enum.AutomaticSize.Y
sf.Visible=false

local uil=Instance.new("UIListLayout",sf)
uil.Padding=UDim.new(0,2)
uil.SortOrder=Enum.SortOrder.LayoutOrder

-- Targets list
local targetsList=Instance.new("ScrollingFrame",targetsContent)
targetsList.Size=UDim2.new(1,0,1,0)
targetsList.Position=UDim2.new(0,0,0,0)
targetsList.BackgroundColor3=Color3.fromRGB(25,25,25)
targetsList.BorderSizePixel=0
targetsList.ScrollBarThickness=4
targetsList.CanvasSize=UDim2.new(0,0,0,0)
targetsList.AutomaticCanvasSize=Enum.AutomaticSize.Y

local uil2=Instance.new("UIListLayout",targetsList)
uil2.Padding=UDim.new(0,3)
uil2.SortOrder=Enum.SortOrder.LayoutOrder

local emptyLabel=Instance.new("TextLabel",targetsContent)
emptyLabel.Size=UDim2.new(1,0,0,60)
emptyLabel.Position=UDim2.new(0,0,0.5,-30)
emptyLabel.BackgroundTransparency=1
emptyLabel.Text="No targets.\nAdd some from the Main tab."
emptyLabel.TextColor3=Color3.fromRGB(150,150,150)
emptyLabel.Font=Enum.Font.Gotham
emptyLabel.TextScaled=true
emptyLabel.TextWrapped=true
emptyLabel.ZIndex=2

local a=false
local r=15
local targets={}

local function refreshTargets()
	for _,c in ipairs(targetsList:GetChildren()) do
		if c:IsA("Frame") then c:Destroy() end
	end
	targetsTabBtn.Text = "Targets ("..#targets..")"

	if #targets == 0 then
		emptyLabel.Visible = true
		ts.Text = "Targets: none (attack all)"
		return
	end

	emptyLabel.Visible = false
	ts.Text = "Targets: "..#targets

	for idx, plr in ipairs(targets) do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1,-8,0,28)
		row.BackgroundColor3 = Color3.fromRGB(45,45,45)
		row.BorderSizePixel = 0
		row.LayoutOrder = idx
		row.Parent = targetsList

		local nameLabel = Instance.new("TextLabel")
		nameLabel.Size = UDim2.new(1,-32,1,0)
		nameLabel.BackgroundTransparency = 1
		nameLabel.Text = plr.Name
		nameLabel.TextColor3 = Color3.new(1,1,1)
		nameLabel.Font = Enum.Font.Gotham
		nameLabel.TextScaled = true
		nameLabel.TextXAlignment = Enum.TextXAlignment.Left
		nameLabel.Parent = row

		local xBtn = Instance.new("TextButton")
		xBtn.Size = UDim2.new(0,28,0,28)
		xBtn.Position = UDim2.new(1,-28,0,0)
		xBtn.BackgroundColor3 = Color3.fromRGB(110,40,40)
		xBtn.Text = "X"
		xBtn.TextColor3 = Color3.new(1,1,1)
		xBtn.Font = Enum.Font.GothamBold
		xBtn.TextScaled = true
		xBtn.Parent = row
		xBtn.MouseButton1Click:Connect(function()
			for i2,t2 in ipairs(targets) do
				if t2 == plr then
					table.remove(targets, i2)
					break
				end
			end
			refreshTargets()
		end)
	end
end

local function addTarget(plr)
	for _,t2 in ipairs(targets) do
		if t2 == plr then return false end
	end
	table.insert(targets, plr)
	refreshTargets()
	return true
end

local function updateSuggestions()
	for _,child in ipairs(sf:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end

	local search = ti.Text
	if #search < 3 then
		setSuggestionsVisible(false)
		return
	end

	local matches = {}
	for _,plr in ipairs(game.Players:GetPlayers()) do
		if plr ~= p and plr.Name:lower():sub(1,#search) == search:lower() then
			table.insert(matches, plr)
		end
	end
	if #matches == 0 then
		for _,plr in ipairs(game.Players:GetPlayers()) do
			if plr ~= p and plr.Name:lower():find(search:lower(),1,true) then
				table.insert(matches, plr)
			end
		end
	end

	if #matches == 0 then
		setSuggestionsVisible(false)
		return
	end

	if #matches == 1 then
		addTarget(matches[1])
		setSuggestionsVisible(false)
		ti.Text = ""
		return
	end

	setSuggestionsVisible(true)
	for idx,plr in ipairs(matches) do
		local btn = Instance.new("TextButton",sf)
		btn.Size = UDim2.new(1,-8,0,25)
		btn.BackgroundColor3 = Color3.fromRGB(50,50,50)
		btn.Text = plr.Name
		btn.TextColor3 = Color3.new(1,1,1)
		btn.Font = Enum.Font.Gotham
		btn.TextScaled = true
		btn.LayoutOrder = idx
		btn.MouseButton1Click:Connect(function()
			addTarget(plr)
			setSuggestionsVisible(false)
			ti.Text = ""
		end)
	end
end

ti:GetPropertyChangedSignal("Text"):Connect(updateSuggestions)
refreshTargets()

-- Floating toggle button
local tb=Instance.new("TextButton",g)
tb.Size=UDim2.new(0,70,0,30)
tb.Position=UDim2.new(0,10,0.5,-15)
tb.BackgroundColor3=Color3.fromRGB(60,60,60)
tb.Text="Hide"
tb.TextColor3=Color3.new(1,1,1)
tb.Font=Enum.Font.GothamBold
tb.TextScaled=true
tb.Active=true
makeDraggable(tb, nil, function()
	f.Visible = not f.Visible
	tb.Text = f.Visible and "Hide" or "Show"
end)

b.MouseButton1Click:Connect(function()
	a=not a
	if a then
		b.Text="ON"
		b.TextColor3=Color3.new(0,1,0)
	else
		b.Text="OFF"
		b.TextColor3=Color3.new(1,0,0)
	end
end)

s.FocusLost:Connect(function(e)
	local n=tonumber(s.Text)
	if n and n>0 and n<=99999999 then
		r=n
		i.Text="Range: "..n
	else
		s.Text=tostring(r)
	end
end)

rs.RenderStepped:Connect(function()
	if not a then return end

	local changed=false
	for i2=#targets,1,-1 do
		if not targets[i2].Parent then
			table.remove(targets,i2)
			changed=true
		end
	end
	if changed then refreshTargets() end

	local ps
	if #targets > 0 then
		ps = targets
	else
		ps = game.Players:GetPlayers()
	end

	for _,plr in ipairs(ps) do
		if plr == p then continue end
		if not plr.Parent then continue end
		local v = plr.Character
		if v and v:FindFirstChild("Humanoid") and v.Humanoid.Health>0
			and v:FindFirstChild("HumanoidRootPart")
			and p:DistanceFromCharacter(v.HumanoidRootPart.Position) <= r then
			local tool = p.Character and p.Character:FindFirstChildOfClass("Tool")
			if tool and tool:FindFirstChild("Handle") then
				for _=1,10 do
					tool:Activate()
					for _,part in next,v:GetChildren() do
						if part:IsA("BasePart") then
							firetouchinterest(tool.Handle,part,0)
							firetouchinterest(tool.Handle,part,1)
						end
					end
				end
			end
		end
	end
end)
