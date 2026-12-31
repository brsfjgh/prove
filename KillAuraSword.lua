local p=game.Players.LocalPlayer
local rs=game:GetService("RunService")
local uis=game:GetService("UserInputService")
local g=Instance.new("ScreenGui",game:GetService("CoreGui"))
g.ResetOnSpawn=false

-- Custom drag handler: works with mouse AND touch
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

-- Main window
local f=Instance.new("Frame",g)
f.Size=UDim2.new(0,220,0,250)
f.Position=UDim2.new(0.5,-110,0.5,-125)
f.BackgroundColor3=Color3.fromRGB(30,30,30)
f.Active=true

-- Title (drag area for main window)
local t=Instance.new("TextLabel",f)
t.Size=UDim2.new(1,0,0,25)
t.BackgroundColor3=Color3.fromRGB(20,20,20)
t.Text="Kill Aura"
t.TextColor3=Color3.new(1,1,1)
t.TextScaled=true
t.Font=Enum.Font.GothamBold
t.Active=true
makeDraggable(f, t)

-- Floating toggle button (left side, vertically centered)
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

-- ON/OFF Button
local b=Instance.new("TextButton",f)
b.Size=UDim2.new(1,0,0,30)
b.Position=UDim2.new(0,0,0,25)
b.BackgroundColor3=Color3.fromRGB(50,50,50)
b.Text="OFF"
b.TextColor3=Color3.new(1,0,0)
b.Font=Enum.Font.GothamBold
b.TextScaled=true

-- Range Input
local s=Instance.new("TextBox",f)
s.Size=UDim2.new(1,0,0,30)
s.Position=UDim2.new(0,0,0,55)
s.BackgroundColor3=Color3.fromRGB(40,40,40)
s.TextColor3=Color3.new(1,1,1)
s.Font=Enum.Font.GothamBold
s.TextScaled=true
s.Text="15"
s.ClearTextOnFocus=false

-- Range Label
local i=Instance.new("TextLabel",f)
i.Size=UDim2.new(1,0,0,25)
i.Position=UDim2.new(0,0,0,85)
i.BackgroundColor3=Color3.fromRGB(20,20,20)
i.TextColor3=Color3.new(1,1,1)
i.Font=Enum.Font.Gotham
i.TextScaled=true
i.Text="Range: 15"
i.TextXAlignment=Enum.TextXAlignment.Center

-- Target Input
local ti=Instance.new("TextBox",f)
ti.Size=UDim2.new(1,0,0,30)
ti.Position=UDim2.new(0,0,0,110)
ti.BackgroundColor3=Color3.fromRGB(40,40,40)
ti.TextColor3=Color3.new(1,1,1)
ti.Font=Enum.Font.GothamBold
ti.TextScaled=true
ti.PlaceholderText="Target (min 3 letters)"
ti.PlaceholderColor3=Color3.fromRGB(150,150,150)
ti.Text=""
ti.ClearTextOnFocus=false

-- Target Status
local ts=Instance.new("TextLabel",f)
ts.Size=UDim2.new(1,0,0,25)
ts.Position=UDim2.new(0,0,0,140)
ts.BackgroundColor3=Color3.fromRGB(20,20,20)
ts.TextColor3=Color3.new(1,1,1)
ts.Font=Enum.Font.Gotham
ts.TextScaled=true
ts.Text="Target: None"
ts.TextXAlignment=Enum.TextXAlignment.Center

-- Suggestions Frame
local sf=Instance.new("ScrollingFrame",f)
sf.Size=UDim2.new(1,0,0,85)
sf.Position=UDim2.new(0,0,0,165)
sf.BackgroundColor3=Color3.fromRGB(25,25,25)
sf.BorderSizePixel=0
sf.ScrollBarThickness=4
sf.CanvasSize=UDim2.new(0,0,0,0)
sf.AutomaticCanvasSize=Enum.AutomaticSize.Y
sf.Visible=false

local uil=Instance.new("UIListLayout",sf)
uil.Padding=UDim.new(0,2)
uil.SortOrder=Enum.SortOrder.LayoutOrder

local a=false
local r=15
local targetPlayer=nil

local function updateSuggestions()
	for _,child in ipairs(sf:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	local search = ti.Text
	if #search < 3 then
		sf.Visible = false
		targetPlayer = nil
		ts.Text = "Target: None"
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
		sf.Visible = false
		targetPlayer = nil
		ts.Text = "Target: Not found"
		return
	end

	if #matches == 1 then
		targetPlayer = matches[1]
		ts.Text = "Target: "..targetPlayer.Name
		sf.Visible = false
		return
	end

	sf.Visible = true
	ts.Text = "Select a target:"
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
			targetPlayer = plr
			ts.Text = "Target: "..plr.Name
			sf.Visible = false
		end)
	end
end

ti:GetPropertyChangedSignal("Text"):Connect(updateSuggestions)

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

	if targetPlayer and not targetPlayer.Parent then
		targetPlayer = nil
		ts.Text = "Target: None"
	end

	local ps
	if targetPlayer and targetPlayer.Character then
		ps = {targetPlayer}
	else
		ps = game.Players:GetPlayers()
	end

	for _,plr in ipairs(ps) do
		if plr == p then continue end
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
