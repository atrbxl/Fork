--!nonstrict
--!optimize 2

--[[
    Server Scanner
    Luau roblox server scanner which can recreate the server hierarchy of a roblox game accurately
    
    This script is NOT intended to be modified.
    To view the source code, see the 'Src' folder on the official GitHub repository!

    Authors: Saji
    Contributors: Me, Myself & I
    GitHub: https://github.com/sajicooltoday/server-scanner
--]]

-- ++++++++ WAX BUNDLED DATA BELOW ++++++++ --

-- Will be used later for getting flattened globals
local ImportGlobals

-- Holds direct closure data (defining this before the DOM tree for line debugging etc)
local ClosureBindings = {
    function()local wax,script,require=ImportGlobals(1)local ImportGlobals return (function(...)local utils = script.Utils
local ui = script.UI

-- this is for if your turning it into a infinite yield plugin

_G.servplugin = {
	["PluginName"] = "ServerScanner",
	["PluginDescription"] = "The scanning command",
	["Commands"] = {
		["serverscan"] = {
			["ListName"] = "serverscan / sscan",
			["Description"] = "Scans for server sided objects and reconstructs them for any explorer to view.",
			["Aliases"] = { "sscan" },
			["Function"] = function(args, speaker)
				require(ui.Init)
			end,
		},
	},
}

local infyiff = false -- change this to true before building to compile it into a infinite yield plugin for a .IY file
-- keep this as false if your gonna make a new release on the github or if ur gonna commit

-- utility

require(utils.Services)
require(utils.Polyfill)

-- user interface

require(ui.Create)

if not infyiff then
	require(ui.Init)
end

wax.shared.setthreadidentidy(8) -- better to be at highest thread for this typa stuff

-- reference the server services so explorers like dex or onyx can pick them up

wax.shared.cloneref(game:GetService("ServerScriptService"))
wax.shared.cloneref(game:GetService("ServerStorage"))

end)() end,
    [3] = function()local wax,script,require=ImportGlobals(3)local ImportGlobals return (function(...)local moduleScan = {
	found = false,
	results = {},
}

local skip = {
	"CorePackages",
	"RobloxReplicatedStorage",
	"Players",
	"CoreGui",
}

-- simple (not really, making the patterns and fixing the bugs took forever) modulescan implementation using pattern matching and decompilation
-- might be missing some patterns or some might be useless or there might be optimization bugs (pull request if u find any)

local function findServerLinks(script: LocalScript | ModuleScript): { string }
	local source = decompile(script)

	if not source:find("ServerStorage", 1, true) and not source:find("ServerScriptService", 1, true) then
		return {}
	end

	local seen = {}
	local results = {}
	local aliases = {}

	local function push(svc, chain)
		local path = "game." .. svc .. "." .. chain

		if not seen[path] then
			seen[path] = true
			table.insert(results, path)
		end
	end

	local services = { "ServerStorage", "ServerScriptService" }

	for _, svc in ipairs(services) do
		if not source:find(svc, 1, true) then
			continue
		end

		for chain in source:gmatch("game%." .. svc .. "%.([%w_%.]+)") do
			push(svc, chain)
		end

		for chain in source:gmatch('game%["' .. svc .. '"%]%.([%w_%.]+)') do
			push(svc, chain)
		end

		for chain in source:gmatch("game%['" .. svc .. "'%]%.([%w_%.]+)") do
			push(svc, chain)
		end

		for chain in source:gmatch('game:GetService%("' .. svc .. '"%)' .. "%.([%w_%.]+)") do
			push(svc, chain)
		end

		for chain in source:gmatch("game:GetService%('" .. svc .. "'%)%.([%w_%.]+)") do
			push(svc, chain)
		end

		for chain in source:gmatch('game:FindService%("' .. svc .. '"%)' .. "%.([%w_%.]+)") do
			push(svc, chain)
		end

		for chain in source:gmatch("game:FindService%('" .. svc .. "'%)%.([%w_%.]+)") do
			push(svc, chain)
		end

		for chain in source:gmatch('game:WaitForChild%("' .. svc .. '"%)' .. "%.([%w_%.]+)") do
			push(svc, chain)
		end

		for chain in source:gmatch("game:WaitForChild%('" .. svc .. "'%)%.([%w_%.]+)") do
			push(svc, chain)
		end

		for chain in source:gmatch('game:FindFirstChild%("' .. svc .. '"%)' .. "%.([%w_%.]+)") do
			push(svc, chain)
		end

		for chain in source:gmatch("game:FindFirstChild%('" .. svc .. "'%)%.([%w_%.]+)") do
			push(svc, chain)
		end

		for chain in source:gmatch('game:FindFirstChildOfClass%("' .. svc .. '"%)' .. "%.([%w_%.]+)") do
			push(svc, chain)
		end

		for chain in source:gmatch("game:FindFirstChildOfClass%('" .. svc .. "'%)%.([%w_%.]+)") do
			push(svc, chain)
		end

		for chain in source:gmatch('game:FindFirstChildWhichIsA%("' .. svc .. '"%)' .. "%.([%w_%.]+)") do
			push(svc, chain)
		end

		for chain in source:gmatch("game:FindFirstChildWhichIsA%('" .. svc .. "'%)%.([%w_%.]+)") do
			push(svc, chain)
		end

		for chain in source:gmatch(svc .. "%.([%w_%.]+)") do
			push(svc, chain)
		end

		for var in source:gmatch("local%s+([%w_]+)%s*=%s*game%." .. svc) do
			aliases[var] = svc
		end

		for var in source:gmatch('local%s+([%w_]+)%s*=%s*game%["' .. svc .. '"%]') do
			aliases[var] = svc
		end

		for var in source:gmatch("local%s+([%w_]+)%s*=%s*game%['" .. svc .. "'%]") do
			aliases[var] = svc
		end

		for var in source:gmatch('local%s+([%w_]+)%s*=%s*game:GetService%("' .. svc .. '"%)') do
			aliases[var] = svc
		end

		for var in source:gmatch("local%s+([%w_]+)%s*=%s*game:GetService%('" .. svc .. "'%)") do
			aliases[var] = svc
		end

		for var in source:gmatch('local%s+([%w_]+)%s*=%s*game:FindService%("' .. svc .. '"%)') do
			aliases[var] = svc
		end

		for var in source:gmatch("local%s+([%w_]+)%s*=%s*game:FindService%('" .. svc .. "'%)") do
			aliases[var] = svc
		end

		for var in source:gmatch('local%s+([%w_]+)%s*=%s*game:WaitForChild%("' .. svc .. '"%)') do
			aliases[var] = svc
		end

		for var in source:gmatch("local%s+([%w_]+)%s*=%s*game:WaitForChild%('" .. svc .. "'%)") do
			aliases[var] = svc
		end

		for var in source:gmatch('local%s+([%w_]+)%s*=%s*game:FindFirstChild%("' .. svc .. '"%)') do
			aliases[var] = svc
		end

		for var in source:gmatch("local%s+([%w_]+)%s*=%s*game:FindFirstChild%('" .. svc .. "'%)") do
			aliases[var] = svc
		end

		for var in source:gmatch("([%w_]+)%s*=%s*game%." .. svc .. "[^%w_]") do
			aliases[var] = svc
		end
	end

	for var, svc in pairs(aliases) do
		for chain in source:gmatch(var .. "%.([%w_%.]+)") do
			push(svc, chain)
		end
	end

	return results
end

local function reconstruct(paths: { string })
	local isPrefix = {}

	for _, path in ipairs(paths) do
		local parts = path:split(".")

		for i = 2, #parts - 1 do
			isPrefix[table.concat(parts, ".", 1, i)] = true
		end
	end

	local function endsWithS(name)
		return name:sub(-1):lower() == "s"
	end

	local function isAllCaps(name)
		return name == name:upper() and name:find("%a")
	end

	local function guessLeaf(name, rootService)
		local lower = name:lower()

		if isAllCaps(name) or lower:find("module") or lower:find("service") then
			return "ModuleScript"
		end

		if rootService == "ServerStorage" then
			return "ModuleScript"
		end

		return "Script"
	end

	local done = {}

	for _, path in ipairs(paths) do
		if done[path] then
			continue
		end

		done[path] = true

		local parts = path:split(".")
		local rootService = parts[2]
		local current = game

		for i = 2, #parts do
			local name = parts[i]
			local existing = current:FindFirstChild(name)

			if existing then
				current = existing
			else
				local subPath = table.concat(parts, ".", 1, i)
				local kind

				if i < #parts or isPrefix[subPath] or endsWithS(name) then
					kind = "Folder"
				else
					kind = guessLeaf(name, rootService)
				end

				local inst = Instance.new(kind)
				inst.Name = name
				inst.Parent = current

				current = inst
			end
		end
	end
end

local found = {}

for i, v in pairs(game:GetChildren()) do
	if table.find(skip, v.Name) then
		continue
	end

	local descendants = v:GetDescendants()

	for i, v in pairs(descendants) do
		if v:IsA("LuaSourceContainer") then -- i know its called modulescan but every script that we can access the bytecode on the client is better
			if v.ClassName == "Script" then
				if v.RunContext ~= Enum.RunContext.Client then
					continue
				end
			end

			local paths = findServerLinks(v)

			for i, path in paths do
				table.insert(found, path)
			end

			reconstruct(paths)
		end
	end
end

if found[1] ~= nil then
	moduleScan.found = true
	moduleScan.results = found
end

return moduleScan

end)() end,
    [4] = function()local wax,script,require=ImportGlobals(4)local ImportGlobals return (function(...)local remoteFuzzer = {
	found = false,
	results = {},
}

-- simple remote func arg fuzz error extraction method

local skip = { "RobloxReplicatedStorage", "DefaultChatSystemChatEvents" }

local function findServerPath(err)
	if type(err) ~= "string" then
		return nil
	end

	local path = err:match("(game%.ServerScriptService[%w_%.]*)")
		or err:match("(game%.ServerStorage[%w_%.]*)")
		or err:match("(ServerScriptService[%w_%.]*)")
		or err:match("(ServerStorage[%w_%.]*)")

	if not path then
		return nil
	end

	path = path:gsub("%.+$", "")

	if path:sub(1, 5) ~= "game." then
		path = "game." .. path
	end

	remoteFuzzer.found = true
	table.insert(remoteFuzzer.results, path)

	return path
end

local null = {}

local fuzzArgs = {
	math.huge,
	-math.huge,
	0 / 0,
	2 ^ 53 - 2 ^ 53,
	null,
	"",
	{},
	(function()
		local t = {}
		local current = t
		for i = 1, 100 do
			current.child = {}
			current = current.child
		end
		return t
	end)(),
	true,
	false,
	print,
	Vector3.new(math.huge, math.huge, math.huge),
	CFrame.new(math.huge, math.huge, math.huge),
}

local function fuzzRemoteFunc(func: RemoteFunction)
	local function invokeWithTimeout(arg, hasArg)
		local result = nil
		local done = false

		task.spawn(function()
			local success, extractedPath = xpcall(function()
				if hasArg then
					func:InvokeServer(arg)
				else
					func:InvokeServer()
				end
			end, findServerPath)

			result = { success = success, extractedPath = extractedPath }
			done = true
		end)

		local elapsed = 0
		while not done and elapsed < 1 do -- if a remote func takes longer than 1 sec to return smth, we skip it
			task.wait(0.1)
			elapsed += 0.1
		end

		return result
	end

	local result = invokeWithTimeout(nil, false)
	if result == nil or (not result.success and result.extractedPath ~= nil) then
		return
	end

	for i, v in pairs(fuzzArgs) do
		local arg = if v == null then nil else v
		result = invokeWithTimeout(arg, true)
		if result == nil or (not result.success and result.extractedPath ~= nil) then
			return
		end
	end
end

local remotes = {}

for i, v in pairs(game:GetDescendants()) do
	if v.ClassName ~= "RemoteFunction" then
		continue
	end

	if v.Parent ~= nil and table.find(skip, v.Parent.Name) then
		continue
	end

	table.insert(remotes, v)
end

local threads = {}

for i, v in pairs(remotes) do
	table.insert(
		threads,
		task.spawn(function()
			fuzzRemoteFunc(v)
		end)
	)
end

for _, thread in ipairs(threads) do
	while coroutine.status(thread) ~= "dead" do
		task.wait()
	end
end

if remoteFuzzer.found ~= false then
	local isPrefix = {}

	for _, path in ipairs(remoteFuzzer.results) do
		local parts = path:split(".")

		for i = 2, #parts - 1 do
			isPrefix[table.concat(parts, ".", 1, i)] = true
		end
	end

	local function endsWithS(name)
		return name:sub(-1):lower() == "s"
	end

	local function isAllCaps(name)
		return name == name:upper() and name:find("%a")
	end

	local function guessLeaf(name, rootService)
		local lower = name:lower()

		if isAllCaps(name) or lower:find("module") or lower:find("service") then
			return "ModuleScript"
		end

		if rootService == "ServerStorage" then
			return "ModuleScript"
		end

		return "Script"
	end

	local done = {}

	for _, path in ipairs(remoteFuzzer.results) do
		if done[path] then
			continue
		end

		done[path] = true

		local parts = path:split(".")
		local rootService = parts[2]
		local current = game

		for i = 2, #parts do
			local name = parts[i]
			local existing = current:FindFirstChild(name)

			if existing then
				current = existing
			else
				local subPath = table.concat(parts, ".", 1, i)
				local kind

				if i < #parts or isPrefix[subPath] or endsWithS(name) then
					kind = "Folder"
				else
					kind = guessLeaf(name, rootService)
				end

				local inst = Instance.new(kind)
				inst.Name = name
				inst.Parent = current

				current = inst
			end
		end
	end
end

return remoteFuzzer

end)() end,
    [5] = function()local wax,script,require=ImportGlobals(5)local ImportGlobals return (function(...)local ui = {}

wax.shared.defaultFont = 12187365364
wax.shared.defaultTween = TweenInfo.new(0.25, Enum.EasingStyle.Exponential)

wax.shared.gui = nil

wax.shared.getFont = function(weight: Enum.FontWeight)
	return Font.fromId(wax.shared.defaultFont, weight, Enum.FontStyle.Normal)
end

local function dragify(frame: Frame)
	local dragToggle = nil
	local dragSpeed = 0.25
	local dragStart = nil
	local startPos = nil

	local function updateInput(input)
		local delta = input.Position - dragStart
		local position =
			UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		wax.shared.tweenService:Create(frame, TweenInfo.new(dragSpeed), { Position = position }):Play()
	end

	frame.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragToggle = true
			dragStart = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragToggle = false
				end
			end)
		end
	end)

	wax.shared.userInputService.InputChanged:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		then
			if dragToggle then
				updateInput(input)
			end
		end
	end)
end

wax.shared.gui = wax.shared.create("ScreenGui", {
	Name = wax.shared.httpService:GenerateGUID(false),
	DisplayOrder = 100000,
	IgnoreGuiInset = true,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Global,
	Parent = wax.shared.gethui(),

	[1] = {
		className = "Frame",
		Name = "main",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(30, 31, 34),
		Size = UDim2.fromOffset(200, 80),
		ZIndex = 0,

		[1] = {
			className = "UICorner",
			Name = "corner",
			CornerRadius = UDim.new(0, 12),
		},

		[2] = {
			className = "UIStroke",
			Name = "stroke",
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(49, 50, 53),
			Thickness = 1,
		},

		[3] = {
			className = "Frame",
			Name = "container",
			Size = UDim2.fromScale(0.85, 0.85),
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 2,

			[1] = {
				className = "TextLabel",
				Name = "title",
				FontFace = wax.shared.getFont(Enum.FontWeight.SemiBold),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 35),
				TextColor3 = Color3.fromRGB(223, 225, 229),
				TextSize = 23,
				Text = "Server Scanner",
				ZIndex = 2,
			},

			[2] = {
				className = "Frame",
				Name = "continue",
				BorderSizePixel = 0,
				BackgroundColor3 = Color3.fromRGB(43, 45, 48),
				Size = UDim2.new(0, 90, 0, 25),
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 1, -30),
				ZIndex = 2,

				[1] = {
					className = "UICorner",
					Name = "corner",
					CornerRadius = UDim.new(0, 12),
				},

				[2] = {
					className = "UIStroke",
					Name = "stroke",
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = Color3.fromRGB(55, 57, 62),
					Thickness = 1,
				},

				[3] = {
					className = "Frame",
					Name = "container",
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 2,

					[1] = {
						className = "UIPadding",
						Name = "padding",
						PaddingRight = UDim.new(0, 8),
					},

					[2] = {
						className = "TextLabel",
						Name = "text",
						BorderSizePixel = 0,
						BackgroundTransparency = 1,
						FontFace = wax.shared.getFont(Enum.FontWeight.Medium),
						Text = "Continue",
						TextColor3 = Color3.fromRGB(142, 144, 147),
						TextSize = 10,
						TextXAlignment = Enum.TextXAlignment.Right,
						TextYAlignment = Enum.TextYAlignment.Center,
						Size = UDim2.fromScale(1, 1),
						ZIndex = 2,
					},
				},

				[4] = {
					className = "Frame",
					Name = "shadow",
					BackgroundColor3 = Color3.fromRGB(26, 27, 30),
					BorderSizePixel = 0,
					Size = UDim2.new(0, 90, 0, 25),
					Position = UDim2.new(0.5, 0, 0.7, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					ZIndex = 1,

					[1] = {
						className = "UICorner",
						Name = "corner",
						CornerRadius = UDim.new(0, 12),
					},
				},

				[5] = {
					className = "ImageLabel",
					Name = "circle",
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					Size = UDim2.new(0, 20, 0.85, 0),
					Position = UDim2.new(0, 5, 0.5, 0),
					AnchorPoint = Vector2.new(0, 0.5),
					Image = "rbxassetid://109000112978694",
					ZIndex = 2,
				},

				[6] = {
					className = "ImageButton",
					Name = "click",
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					ImageTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 2,

					Events = {
						MouseEnter = function(self)
							local tween = wax.shared.tweenService:Create(
								self.Parent,
								wax.shared.defaultTween,
								{ BackgroundColor3 = Color3.fromRGB(53, 55, 58) }
							)
							tween:Play()
						end,

						MouseLeave = function(self)
							local tween = wax.shared.tweenService:Create(
								self.Parent,
								wax.shared.defaultTween,
								{ BackgroundColor3 = Color3.fromRGB(43, 45, 48) }
							)
							tween:Play()
						end,

						MouseButton1Click = function()
							require(script.Parent.Menu)
						end,
					},
				},
			},
		},
	},
})

dragify(wax.shared.gui.main)

return ui

end)() end,
    [6] = function()local wax,script,require=ImportGlobals(6)local ImportGlobals return (function(...)wax.shared.create = function(className: string, props: { [any]: any })
	local obj = Instance.new(className)

	for key, value in pairs(props or {}) do
		if typeof(value) == "table" and (typeof(key) == "number" or value.className or value.class) then
			local childClass = value.className or value.class

			local subObj = wax.shared.create(childClass, value)
			subObj.Parent = obj
		elseif key == "Events" and typeof(value) == "table" then
			for eventName, callback in pairs(value) do
				local event = obj[eventName]
				if event and typeof(event) == "RBXScriptSignal" then
					event:Connect(function(...)
						callback(obj, ...)
					end)
				end
			end
		elseif typeof(key) == "string" and key ~= "className" and key ~= "class" and key ~= "Events" then
			obj[key] = value
		end
	end

	return obj
end

return {}

end)() end,
    [7] = function()local wax,script,require=ImportGlobals(7)local ImportGlobals return (function(...)local ui = {}

wax.shared.defaultFont = 12187365364
wax.shared.defaultTween = TweenInfo.new(0.25, Enum.EasingStyle.Exponential)

wax.shared.gui = nil

wax.shared.getFont = function(weight: Enum.FontWeight)
	return Font.fromId(wax.shared.defaultFont, weight, Enum.FontStyle.Normal)
end

local function dragify(frame: Frame)
	local dragToggle = nil
	local dragSpeed = 0.25
	local dragStart = nil
	local startPos = nil

	local function updateInput(input)
		local delta = input.Position - dragStart
		local position =
			UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		wax.shared.tweenService:Create(frame, TweenInfo.new(dragSpeed), { Position = position }):Play()
	end

	frame.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragToggle = true
			dragStart = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragToggle = false
				end
			end)
		end
	end)

	wax.shared.userInputService.InputChanged:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		then
			if dragToggle then
				updateInput(input)
			end
		end
	end)
end

wax.shared.gui = wax.shared.create("ScreenGui", {
	Name = wax.shared.httpService:GenerateGUID(false),
	DisplayOrder = 100000,
	IgnoreGuiInset = true,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Global,
	Parent = wax.shared.gethui(),

	[1] = {
		className = "Frame",
		Name = "main",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(30, 31, 34),
		Size = UDim2.fromOffset(200, 80),
		ZIndex = 0,

		[1] = {
			className = "UICorner",
			Name = "corner",
			CornerRadius = UDim.new(0, 12),
		},

		[2] = {
			className = "UIStroke",
			Name = "stroke",
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(49, 50, 53),
			Thickness = 1,
		},

		[3] = {
			className = "Frame",
			Name = "container",
			Size = UDim2.fromScale(0.85, 0.85),
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 2,

			[1] = {
				className = "TextLabel",
				Name = "title",
				FontFace = wax.shared.getFont(Enum.FontWeight.SemiBold),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 35),
				TextColor3 = Color3.fromRGB(223, 225, 229),
				TextSize = 23,
				Text = "Server Scanner",
				ZIndex = 2,
			},

			[2] = {
				className = "Frame",
				Name = "continue",
				BorderSizePixel = 0,
				BackgroundColor3 = Color3.fromRGB(43, 45, 48),
				Size = UDim2.new(0, 90, 0, 25),
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 1, -30),
				ZIndex = 2,

				[1] = {
					className = "UICorner",
					Name = "corner",
					CornerRadius = UDim.new(0, 12),
				},

				[2] = {
					className = "UIStroke",
					Name = "stroke",
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = Color3.fromRGB(55, 57, 62),
					Thickness = 1,
				},

				[3] = {
					className = "Frame",
					Name = "container",
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 2,

					[1] = {
						className = "UIPadding",
						Name = "padding",
						PaddingRight = UDim.new(0, 8),
					},

					[2] = {
						className = "TextLabel",
						Name = "text",
						BorderSizePixel = 0,
						BackgroundTransparency = 1,
						FontFace = wax.shared.getFont(Enum.FontWeight.Medium),
						Text = "Continue",
						TextColor3 = Color3.fromRGB(142, 144, 147),
						TextSize = 10,
						TextXAlignment = Enum.TextXAlignment.Right,
						TextYAlignment = Enum.TextYAlignment.Center,
						Size = UDim2.fromScale(1, 1),
						ZIndex = 2,
					},
				},

				[4] = {
					className = "Frame",
					Name = "shadow",
					BackgroundColor3 = Color3.fromRGB(26, 27, 30),
					BorderSizePixel = 0,
					Size = UDim2.new(0, 90, 0, 25),
					Position = UDim2.new(0.5, 0, 0.7, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					ZIndex = 1,

					[1] = {
						className = "UICorner",
						Name = "corner",
						CornerRadius = UDim.new(0, 12),
					},
				},

				[5] = {
					className = "ImageLabel",
					Name = "circle",
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					Size = UDim2.new(0, 20, 0.85, 0),
					Position = UDim2.new(0, 5, 0.5, 0),
					AnchorPoint = Vector2.new(0, 0.5),
					Image = "rbxassetid://109000112978694",
					ZIndex = 2,
				},

				[6] = {
					className = "ImageButton",
					Name = "click",
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					ImageTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 2,

					Events = {
						MouseEnter = function(self)
							local tween = wax.shared.tweenService:Create(
								self.Parent,
								wax.shared.defaultTween,
								{ BackgroundColor3 = Color3.fromRGB(53, 55, 58) }
							)
							tween:Play()
						end,

						MouseLeave = function(self)
							local tween = wax.shared.tweenService:Create(
								self.Parent,
								wax.shared.defaultTween,
								{ BackgroundColor3 = Color3.fromRGB(43, 45, 48) }
							)
							tween:Play()
						end,

						MouseButton1Click = function()
							require(script.Parent.Menu)
						end,
					},
				},
			},
		},
	},
})

dragify(wax.shared.gui.main)

return ui

end)() end,
    [8] = function()local wax,script,require=ImportGlobals(8)local ImportGlobals return (function(...)wax.shared.gui.main.container:Destroy()

local modules = script.Parent.Parent.Methods

local methods = {
	["Module Scan"] = modules.moduleScan,
	["Remote Func Fuzz"] = modules.remoteFunctionFuzz,
}

wax.shared.create("Frame", {
	Name = "container",
	Size = UDim2.fromScale(0.95, 0.95),
	BorderSizePixel = 0,
	BackgroundTransparency = 1,
	Position = UDim2.fromScale(0.5, 0.5),
	AnchorPoint = Vector2.new(0.5, 0.5),
	ZIndex = 2,
	Parent = wax.shared.gui.main,

	[1] = {
		className = "TextLabel",
		Name = "title",
		FontFace = wax.shared.getFont(Enum.FontWeight.SemiBold),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 35),
		TextColor3 = Color3.fromRGB(223, 225, 229),
		TextSize = 19,
		Text = "Options",
		ZIndex = 2,
	},

	[2] = {
		className = "Frame",
		Name = "container",
		Size = UDim2.new(1, 0, 1, -70),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 0, 1, -35),
		ZIndex = 2,

		[1] = {
			className = "ScrollingFrame",
			Name = "scroll",
			Size = UDim2.fromScale(0.95, 0.95),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.fromRGB(35, 36, 39),
			ScrollBarThickness = 0,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			ZIndex = 2,

			[1] = {
				className = "UICorner",
				Name = "corner",
				CornerRadius = UDim.new(0, 12),
			},

			[2] = {
				className = "Frame",
				Name = "container",
				Size = UDim2.fromScale(0.95, 0.95),
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				ZIndex = 2,

				[2] = {
					className = "UIListLayout",
					Padding = UDim.new(0, 10),
					FillDirection = Enum.FillDirection.Vertical,
				},
			},
		},
	},

	[3] = {
		className = "Frame",
		Name = "topbarstuffcontainer",
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 35),
		ZIndex = 2,

		[1] = {
			className = "ImageButton",
			Name = "close",
			AnchorPoint = Vector2.new(0, 0.5),
			Image = "rbxassetid://11293981586",
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(18, 18),
			Position = UDim2.new(1, -23, 0.5, 0),
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 2,

			Events = {
				MouseEnter = function(self)
					local tween = wax.shared.tweenService:Create(
						self,
						wax.shared.defaultTween,
						{ ImageColor3 = Color3.fromRGB(200, 200, 200) }
					)

					tween:Play()
				end,

				MouseLeave = function(self)
					local tween = wax.shared.tweenService:Create(
						self,
						wax.shared.defaultTween,
						{ ImageColor3 = Color3.fromRGB(255, 255, 255) }
					)

					tween:Play()
				end,

				MouseButton1Click = function(self)
					local tween = wax.shared.tweenService:Create(
						self.Parent.Parent.Parent,
						wax.shared.defaultTween,
						{ Size = UDim2.fromOffset(250, 150) }
					)

					local colortween = wax.shared.tweenService:Create(
						self.Parent.Parent.Parent,
						wax.shared.defaultTween,
						{ BackgroundColor3 = Color3.fromRGB(20, 21, 24) }
					)

					tween:Play()
					colortween:Play()

					local function hasProp(v, name)
						local success, _ = pcall(function()
							v[name] = v[name]
						end)

						return success
					end

					for i, v in pairs(self.Parent.Parent.Parent.Parent:GetDescendants()) do
						if hasProp(v, "BackgroundTransparency") then
							local transparencytween = wax.shared.tweenService:Create(
								v,
								wax.shared.defaultTween,
								{ BackgroundTransparency = 1 }
							)

							transparencytween:Play()
						end

						if hasProp(v, "ImageTransparency") then
							local transparencytween =
								wax.shared.tweenService:Create(v, wax.shared.defaultTween, { ImageTransparency = 1 })

							transparencytween:Play()
						end

						if hasProp(v, "TextTransparency") then
							local transparencytween =
								wax.shared.tweenService:Create(v, wax.shared.defaultTween, { TextTransparency = 1 })

							transparencytween:Play()
						end

						if hasProp(v, "Transparency") then
							local transparencytween =
								wax.shared.tweenService:Create(v, wax.shared.defaultTween, { Transparency = 1 })

							transparencytween:Play()
						end
					end

					task.wait(0.25)

					self.Parent.Parent.Parent.Parent:Destroy()
				end,
			},
		},
	},
})

local tween = wax.shared.tweenService:Create(
	wax.shared.gui.main,
	TweenInfo.new(0.5, Enum.EasingStyle.Exponential),
	{ Size = UDim2.fromOffset(300, 200) }
)

tween:Play()

local selected = {}

for k, method in pairs(methods) do
	task.spawn(function()
		local toggle = false

		wax.shared.create("Frame", {
			Name = "method",
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 30),
			ZIndex = 2,
			Parent = wax.shared.gui.main.container.container.scroll.container,

			[1] = {
				className = "ImageButton",
				BorderSizePixel = 0,
				Name = "button",
				ImageTransparency = 1,
				BackgroundColor3 = Color3.fromRGB(50, 50, 50),
				Size = UDim2.new(0, 20, 0, 20),
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				AutoButtonColor = false,
				ZIndex = 2,

				Events = {
					MouseEnter = function(self)
						if toggle then
							return
						end

						local tween = wax.shared.tweenService:Create(
							self,
							wax.shared.defaultTween,
							{ BackgroundColor3 = Color3.fromRGB(55, 55, 55) }
						)

						tween:Play()
					end,

					MouseLeave = function(self)
						if toggle then
							return
						end

						local tween = wax.shared.tweenService:Create(
							self,
							wax.shared.defaultTween,
							{ BackgroundColor3 = Color3.fromRGB(50, 50, 50) }
						)

						tween:Play()
					end,

					MouseButton1Click = function(self)
						toggle = not toggle
						local btncolor = if toggle then Color3.fromRGB(70, 70, 70) else Color3.fromRGB(50, 50, 50)

						if toggle then
							table.insert(selected, method)
						end

						if not toggle then
							for i, v in pairs(selected) do
								if v == method then
									table.remove(selected, i)
									break
								end
							end
						end

						local tween = wax.shared.tweenService:Create(
							self,
							wax.shared.defaultTween,
							{ BackgroundColor3 = btncolor }
						)

						tween:Play()
					end,
				},

				[1] = {
					className = "UICorner",
					Name = "corner",
					CornerRadius = UDim.new(0, 8),
				},
			},

			[2] = {
				className = "TextLabel",
				Name = "title",
				Text = k,
				FontFace = wax.shared.getFont(Enum.FontWeight.Regular),
				Size = UDim2.fromScale(1, 1),
				AnchorPoint = Vector2.new(0.5, 0.5),
				TextSize = 15,
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				Position = UDim2.fromScale(0.5, 0.5),
				TextYAlignment = Enum.TextYAlignment.Center,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 2,

				[1] = {
					className = "UIPadding",
					Name = "padding",
					PaddingLeft = UDim.new(0, 25),
				},
			},
		})
	end)
end

wax.shared.create("Frame", {
	Name = "start",
	BorderSizePixel = 0,
	BackgroundColor3 = Color3.fromRGB(43, 45, 48),
	Size = UDim2.new(0, 90, 0, 25),
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 1, -30),
	Parent = wax.shared.gui.main.container,
	ZIndex = 2,

	[1] = {
		className = "UICorner",
		Name = "corner",
		CornerRadius = UDim.new(0, 12),
	},

	[2] = {
		className = "UIStroke",
		Name = "stroke",
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = Color3.fromRGB(55, 57, 62),
		Thickness = 1,
	},

	[3] = {
		className = "Frame",
		Name = "container",
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,

		[1] = {
			className = "UIPadding",
			Name = "padding",
			PaddingRight = UDim.new(0, 8),
		},

		[2] = {
			className = "TextLabel",
			Name = "text",
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			FontFace = wax.shared.getFont(Enum.FontWeight.Medium),
			Text = "Start Scan",
			TextColor3 = Color3.fromRGB(142, 144, 147),
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Center,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2,
		},
	},

	[4] = {
		className = "Frame",
		Name = "shadow",
		BackgroundColor3 = Color3.fromRGB(26, 27, 30),
		BorderSizePixel = 0,
		Size = UDim2.new(0, 90, 0, 25),
		Position = UDim2.new(0.5, 0, 0.7, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ZIndex = 1,

		[1] = {
			className = "UICorner",
			Name = "corner",
			CornerRadius = UDim.new(0, 12),
		},
	},

	[5] = {
		className = "ImageLabel",
		Name = "circle",
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 20, 0.85, 0),
		Position = UDim2.new(0, 5, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		Image = "rbxassetid://115638502740483",
		ZIndex = 2,
	},

	[6] = {
		className = "ImageButton",
		Name = "click",
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		ImageTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,

		Events = {
			MouseEnter = function(self)
				local tween = wax.shared.tweenService:Create(
					self.Parent,
					wax.shared.defaultTween,
					{ BackgroundColor3 = Color3.fromRGB(53, 55, 58) }
				)
				tween:Play()
			end,

			MouseLeave = function(self)
				local tween = wax.shared.tweenService:Create(
					self.Parent,
					wax.shared.defaultTween,
					{ BackgroundColor3 = Color3.fromRGB(43, 45, 48) }
				)
				tween:Play()
			end,

			MouseButton1Click = function(self)
				if selected[1] == nil then
					return
				end

				require(script.Parent.Scanner).start(selected)
			end,
		},
	},
})

return {}

end)() end,
    [9] = function()local wax,script,require=ImportGlobals(9)local ImportGlobals return (function(...)local scanner = {}

local root = script.Parent.Parent
local methods = require(root.Utils.Methods)

local function hasProp(v, name)
	local success, _ = pcall(function()
		v[name] = v[name]
	end)

	return success
end

for i, v in pairs(wax.shared.gui.main.container:GetDescendants()) do
	if hasProp(v, "BackgroundTransparency") then
		local transparencytween =
			wax.shared.tweenService:Create(v, wax.shared.defaultTween, { BackgroundTransparency = 1 })

		transparencytween:Play()
	end

	if hasProp(v, "ImageTransparency") then
		local transparencytween = wax.shared.tweenService:Create(v, wax.shared.defaultTween, { ImageTransparency = 1 })

		transparencytween:Play()
	end

	if hasProp(v, "TextTransparency") then
		local transparencytween = wax.shared.tweenService:Create(v, wax.shared.defaultTween, { TextTransparency = 1 })

		transparencytween:Play()
	end

	if hasProp(v, "Transparency") then
		local transparencytween = wax.shared.tweenService:Create(v, wax.shared.defaultTween, { Transparency = 1 })

		transparencytween:Play()
	end
end

task.wait(0.2)

wax.shared.gui.main.container:Destroy()

local logcount = 0
local firstlog = true

wax.shared.log = function(text: string)
	local logscontainer = wax.shared.gui.main.container.container.logs
	local offset = logcount * 15

	logcount += 1

	if firstlog then
		offset = 0
	end

	if firstlog then
		firstlog = false
	end

	wax.shared.create("TextLabel", {
		Name = "log",
		Parent = logscontainer,
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		FontFace = wax.shared.getFont(Enum.FontWeight.Medium),
		Text = text,
		TextSize = 10,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Size = UDim2.new(1, 0, 0, 10),
		Position = UDim2.fromOffset(0, offset),
		TextYAlignment = Enum.TextYAlignment.Center,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 2,

		[1] = {
			className = "UIPadding",
			Name = "padding",
			PaddingLeft = UDim.new(0, 10),
			PaddingTop = UDim.new(0, 10),
		},
	})

	logscontainer.CanvasSize = UDim2.new(1, 0, 0, wax.shared.gui.main.container.container.logs.CanvasSize.Y.Offset + 15)
	logscontainer.CanvasPosition = Vector2.new(logscontainer.CanvasPosition.X, logscontainer.AbsoluteCanvasSize.Y)
end

wax.shared.create("Frame", {
	Name = "container",
	Size = UDim2.fromScale(0.95, 0.95),
	BorderSizePixel = 0,
	BackgroundTransparency = 1,
	Position = UDim2.fromScale(0.5, 0.5),
	AnchorPoint = Vector2.new(0.5, 0.5),
	ZIndex = 2,
	Parent = wax.shared.gui.main,

	[1] = {
		className = "TextLabel",
		Name = "title",
		FontFace = wax.shared.getFont(Enum.FontWeight.SemiBold),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 35),
		TextColor3 = Color3.fromRGB(223, 225, 229),
		TextSize = 19,
		Text = "Scanning",
		ZIndex = 2,
	},

	[2] = {
		className = "Frame",
		Name = "container",
		Size = UDim2.new(1, 0, 1, -35),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		ZIndex = 2,

		[1] = {
			className = "ScrollingFrame",
			Name = "logs",
			Size = UDim2.fromScale(0.99, 0.99),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.fromRGB(35, 36, 39),
			ScrollBarThickness = 0,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			ZIndex = 2,

			[1] = {
				className = "UICorner",
				Name = "corner",
				CornerRadius = UDim.new(0, 12),
			},
		},
	},

	[3] = {
		className = "Frame",
		Name = "topbarstuffcontainer",
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 35),
		ZIndex = 2,

		[1] = {
			className = "ImageButton",
			Name = "close",
			AnchorPoint = Vector2.new(0, 0.5),
			Image = "rbxassetid://11293981586",
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(18, 18),
			Position = UDim2.new(1, -23, 0.5, 0),
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 2,

			Events = {
				MouseEnter = function(self)
					local tween = wax.shared.tweenService:Create(
						self,
						wax.shared.defaultTween,
						{ ImageColor3 = Color3.fromRGB(200, 200, 200) }
					)

					tween:Play()
				end,

				MouseLeave = function(self)
					local tween = wax.shared.tweenService:Create(
						self,
						wax.shared.defaultTween,
						{ ImageColor3 = Color3.fromRGB(255, 255, 255) }
					)

					tween:Play()
				end,

				MouseButton1Click = function(self)
					local tween = wax.shared.tweenService:Create(
						self.Parent.Parent.Parent,
						wax.shared.defaultTween,
						{ Size = UDim2.fromOffset(450, 200) }
					)

					local colortween = wax.shared.tweenService:Create(
						self.Parent.Parent.Parent,
						wax.shared.defaultTween,
						{ BackgroundColor3 = Color3.fromRGB(20, 21, 24) }
					)

					tween:Play()
					colortween:Play()

					for i, v in pairs(self.Parent.Parent.Parent.Parent:GetDescendants()) do
						if hasProp(v, "BackgroundTransparency") then
							local transparencytween = wax.shared.tweenService:Create(
								v,
								wax.shared.defaultTween,
								{ BackgroundTransparency = 1 }
							)

							transparencytween:Play()
						end

						if hasProp(v, "ImageTransparency") then
							local transparencytween =
								wax.shared.tweenService:Create(v, wax.shared.defaultTween, { ImageTransparency = 1 })

							transparencytween:Play()
						end

						if hasProp(v, "TextTransparency") then
							local transparencytween =
								wax.shared.tweenService:Create(v, wax.shared.defaultTween, { TextTransparency = 1 })

							transparencytween:Play()
						end

						if hasProp(v, "Transparency") then
							local transparencytween =
								wax.shared.tweenService:Create(v, wax.shared.defaultTween, { Transparency = 1 })

							transparencytween:Play()
						end
					end

					task.wait(0.25)

					self.Parent.Parent.Parent.Parent:Destroy()
				end,
			},
		},
	},

	[4] = {
		className = "Frame",
		Name = "hide",
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(30, 31, 34),
		ZIndex = 2,
	},
})

local transparencytween =
	wax.shared.tweenService:Create(wax.shared.gui.main.container.hide, wax.shared.defaultTween, { Transparency = 1 })

transparencytween:Play()

local tween = wax.shared.tweenService:Create(
	wax.shared.gui.main,
	TweenInfo.new(0.5, Enum.EasingStyle.Exponential),
	{ Size = UDim2.fromOffset(500, 250) }
)

tween:Play()

function scanner.start(selected: { LuaSourceContainer })
	local start = tick()
	wax.shared.log("-------------------------------------------------------")
	wax.shared.log("Starting Scan (may lag)...")
	wax.shared.log("Server Scanner by Saji (discord.gg/5SszD6fWC8)")
	wax.shared.log("Repo: github.com/sajicooltoday/server-scanner")
	wax.shared.log("Open any explorer to see found instances")
	wax.shared.log("-------------------------------------------------------")
	wax.shared.log("")

	task.wait(2.5)

	for i, v in pairs(selected) do
		methods.runMethod(v)
	end

	local endtime = tick()
	wax.shared.log("")
	wax.shared.log("-------------------------------------------------------")
	wax.shared.log("Scan has been finished! (discord.gg/5SszD6fWC8)")
	wax.shared.log("Total scan time: " .. endtime - start)
	wax.shared.log("-------------------------------------------------------")
end

return scanner

end)() end,
    [11] = function()local wax,script,require=ImportGlobals(11)local ImportGlobals return (function(...)local Methods = {}

local firstrun = true

Methods.runMethod = function(method: LuaSourceContainer)
	if not firstrun then
		firstrun = false
		wax.shared.log("")
	end

	firstrun = false

	wax.shared.log([[Starting method: "]] .. method.Name .. [["]])
	wax.shared.log("")
	local run = require(method)

	if run.found == nil or run.found ~= true then
		wax.shared.log("")
		wax.shared.log("Method (" .. method.Name .. ") found nothing")

		return
	end

	for i, v in pairs(run.results) do
		wax.shared.log([[Result has been found ("]] .. v .. [[")]])
	end
end

return Methods

end)() end,
    [12] = function()local wax,script,require=ImportGlobals(12)local ImportGlobals return (function(...)wax.shared.gethui = function()
	if typeof(gethui) == "function" then
		return gethui()
	end

	return wax.shared.coreGui.RobloxGui or wax.shared.players.LocalPlayer.PlayerGui
end

wax.shared.setthreadidentidy = function(identidy: number)
	if typeof(setthreadidentity) == "function" then
		return setthreadcontext(identidy)
	end

	return nil
end

return {}

end)() end,
    [13] = function()local wax,script,require=ImportGlobals(13)local ImportGlobals return (function(...)wax.shared.cloneref = cloneref or function(i): Instance
	return i
end

wax.shared.httpService = wax.shared.cloneref(game:GetService("HttpService"))
wax.shared.tweenService = wax.shared.cloneref(game:GetService("TweenService"))
wax.shared.userInputService = wax.shared.cloneref(game:GetService("UserInputService"))
wax.shared.coreGui = wax.shared.cloneref(game:GetService("CoreGui"))
wax.shared.players = wax.shared.cloneref(game:GetService("Players"))

return {}

end)() end
} -- [RefId] = Closure

-- Holds the actual DOM data
local ObjectTree = {
    {
        1,
        4,
        {
            "server-scanner"
        },
        {
            {
                5,
                2,
                {
                    "UI"
                },
                {
                    {
                        9,
                        2,
                        {
                            "Scanner"
                        }
                    },
                    {
                        8,
                        2,
                        {
                            "Menu"
                        }
                    },
                    {
                        7,
                        2,
                        {
                            "Init"
                        }
                    },
                    {
                        6,
                        2,
                        {
                            "Create"
                        }
                    }
                }
            },
            {
                2,
                1,
                {
                    "Methods"
                },
                {
                    {
                        3,
                        2,
                        {
                            "moduleScan"
                        }
                    },
                    {
                        4,
                        2,
                        {
                            "remoteFunctionFuzz"
                        }
                    }
                }
            },
            {
                10,
                1,
                {
                    "Utils"
                },
                {
                    {
                        12,
                        2,
                        {
                            "Polyfill"
                        }
                    },
                    {
                        11,
                        2,
                        {
                            "Methods"
                        }
                    },
                    {
                        13,
                        2,
                        {
                            "Services"
                        }
                    }
                }
            }
        }
    }
}

-- Line offsets for debugging (only included when minifyTables is false)
local LineOffsets = {
    8,
    [3] = 52,
    [4] = 324,
    [5] = 532,
    [6] = 765,
    [7] = 794,
    [8] = 1027,
    [9] = 1462,
    [11] = 1752,
    [12] = 1783,
    [13] = 1802
}

-- Misc AOT variable imports
local WaxVersion = "0.4.1"
local EnvName = "server scanner"

-- ++++++++ RUNTIME IMPL BELOW ++++++++ --

-- Localizing certain libraries and built-ins for runtime efficiency
local string, task, setmetatable, error, next, table, unpack, coroutine, script, type, require, pcall, tostring, tonumber, _VERSION =
      string, task, setmetatable, error, next, table, unpack, coroutine, script, type, require, pcall, tostring, tonumber, _VERSION

local table_insert = table.insert
local table_remove = table.remove
local table_freeze = table.freeze or function(t) return t end -- lol

local coroutine_wrap = coroutine.wrap

local string_sub = string.sub
local string_match = string.match
local string_gmatch = string.gmatch

-- The Lune runtime has its own `task` impl, but it must be imported by its builtin
-- module path, "@lune/task"
if _VERSION and string_sub(_VERSION, 1, 4) == "Lune" then
    local RequireSuccess, LuneTaskLib = pcall(require, "@lune/task")
    if RequireSuccess and LuneTaskLib then
        task = LuneTaskLib
    end
end

local task_defer = task and task.defer

-- If we're not running on the Roblox engine, we won't have a `task` global
local Defer = task_defer or function(f, ...)
    coroutine_wrap(f)(...)
end

-- ClassName "IDs"
local ClassNameIdBindings = {
    [1] = "Folder",
    [2] = "ModuleScript",
    [3] = "Script",
    [4] = "LocalScript",
    [5] = "StringValue",
}

local RefBindings = {} -- [RefId] = RealObject

local ScriptClosures = {}
local ScriptClosureRefIds = {} -- [ScriptClosure] = RefId
local StoredModuleValues = {}
local ScriptsToRun = {}

-- wax.shared __index/__newindex
local SharedEnvironment = {}

-- We're creating 'fake' instance refs soley for traversal of the DOM for require() compatibility
-- It's meant to be as lazy as possible
local RefChildren = {} -- [Ref] = {ChildrenRef, ...}

-- Implemented instance methods
local InstanceMethods = {
    GetFullName = { {}, function(self)
        local Path = self.Name
        local ObjectPointer = self.Parent

        while ObjectPointer do
            Path = ObjectPointer.Name .. "." .. Path

            -- Move up the DOM (parent will be nil at the end, and this while loop will stop)
            ObjectPointer = ObjectPointer.Parent
        end

        return Path
    end},

    GetChildren = { {}, function(self)
        local ReturnArray = {}

        for Child in next, RefChildren[self] do
            table_insert(ReturnArray, Child)
        end

        return ReturnArray
    end},

    GetDescendants = { {}, function(self)
        local ReturnArray = {}

        for Child in next, RefChildren[self] do
            table_insert(ReturnArray, Child)

            for _, Descendant in next, Child:GetDescendants() do
                table_insert(ReturnArray, Descendant)
            end
        end

        return ReturnArray
    end},

    FindFirstChild = { {"string", "boolean?"}, function(self, name, recursive)
        local Children = RefChildren[self]

        for Child in next, Children do
            if Child.Name == name then
                return Child
            end
        end

        if recursive then
            for Child in next, Children do
                -- Yeah, Roblox follows this behavior- instead of searching the entire base of a
                -- ref first, the engine uses a direct recursive call
                return Child:FindFirstChild(name, true)
            end
        end
    end},

    FindFirstAncestor = { {"string"}, function(self, name)
        local RefPointer = self.Parent
        while RefPointer do
            if RefPointer.Name == name then
                return RefPointer
            end

            RefPointer = RefPointer.Parent
        end
    end},

    -- Just to implement for traversal usage
    WaitForChild = { {"string", "number?"}, function(self, name)
        return self:FindFirstChild(name)
    end},
}

-- "Proxies" to instance methods, with err checks etc
local InstanceMethodProxies = {}
for MethodName, MethodObject in next, InstanceMethods do
    local Types = MethodObject[1]
    local Method = MethodObject[2]

    local EvaluatedTypeInfo = {}
    for ArgIndex, TypeInfo in next, Types do
        local ExpectedType, IsOptional = string_match(TypeInfo, "^([^%?]+)(%??)")
        EvaluatedTypeInfo[ArgIndex] = {ExpectedType, IsOptional}
    end

    InstanceMethodProxies[MethodName] = function(self, ...)
        if not RefChildren[self] then
            error("Expected ':' not '.' calling member function " .. MethodName, 2)
        end

        local Args = {...}
        for ArgIndex, TypeInfo in next, EvaluatedTypeInfo do
            local RealArg = Args[ArgIndex]
            local RealArgType = type(RealArg)
            local ExpectedType, IsOptional = TypeInfo[1], TypeInfo[2]

            if RealArg == nil and not IsOptional then
                error("Argument " .. RealArg .. " missing or nil", 3)
            end

            if ExpectedType ~= "any" and RealArgType ~= ExpectedType and not (RealArgType == "nil" and IsOptional) then
                error("Argument " .. ArgIndex .. " expects type \"" .. ExpectedType .. "\", got \"" .. RealArgType .. "\"", 2)
            end
        end

        return Method(self, ...)
    end
end

local function CreateRef(className, name, parent)
    -- `name` and `parent` can also be set later by the init script if they're absent

    -- Extras
    local StringValue_Value

    -- Will be set to RefChildren later aswell
    local Children = setmetatable({}, {__mode = "k"})

    -- Err funcs
    local function InvalidMember(member)
        error(member .. " is not a valid (virtual) member of " .. className .. " \"" .. name .. "\"", 3)
    end
    local function ReadOnlyProperty(property)
        error("Unable to assign (virtual) property " .. property .. ". Property is read only", 3)
    end

    local Ref = {}
    local RefMetatable = {}

    RefMetatable.__metatable = false

    RefMetatable.__index = function(_, index)
        if index == "ClassName" then -- First check "properties"
            return className
        elseif index == "Name" then
            return name
        elseif index == "Parent" then
            return parent
        elseif className == "StringValue" and index == "Value" then
            -- Supporting StringValue.Value for Rojo .txt file conv
            return StringValue_Value
        else -- Lastly, check "methods"
            local InstanceMethod = InstanceMethodProxies[index]

            if InstanceMethod then
                return InstanceMethod
            end
        end

        -- Next we'll look thru child refs
        for Child in next, Children do
            if Child.Name == index then
                return Child
            end
        end

        -- At this point, no member was found; this is the same err format as Roblox
        InvalidMember(index)
    end

    RefMetatable.__newindex = function(_, index, value)
        -- __newindex is only for props fyi
        if index == "ClassName" then
            ReadOnlyProperty(index)
        elseif index == "Name" then
            name = value
        elseif index == "Parent" then
            -- We'll just ignore the process if it's trying to set itself
            if value == Ref then
                return
            end

            if parent ~= nil then
                -- Remove this ref from the CURRENT parent
                RefChildren[parent][Ref] = nil
            end

            parent = value

            if value ~= nil then
                -- And NOW we're setting the new parent
                RefChildren[value][Ref] = true
            end
        elseif className == "StringValue" and index == "Value" then
            -- Supporting StringValue.Value for Rojo .txt file conv
            StringValue_Value = value
        else
            -- Same err as __index when no member is found
            InvalidMember(index)
        end
    end

    RefMetatable.__tostring = function()
        return name
    end

    setmetatable(Ref, RefMetatable)

    RefChildren[Ref] = Children

    if parent ~= nil then
        RefChildren[parent][Ref] = true
    end

    return Ref
end

-- Create real ref DOM from object tree
local function CreateRefFromObject(object, parent)
    local RefId = object[1]
    local ClassNameId = object[2]
    local Properties = object[3] -- Optional
    local Children = object[4] -- Optional

    local ClassName = ClassNameIdBindings[ClassNameId]

    local Name = Properties and table_remove(Properties, 1) or ClassName

    local Ref = CreateRef(ClassName, Name, parent) -- 3rd arg may be nil if this is from root
    RefBindings[RefId] = Ref

    if Properties then
        for PropertyName, PropertyValue in next, Properties do
            Ref[PropertyName] = PropertyValue
        end
    end

    if Children then
        for _, ChildObject in next, Children do
            CreateRefFromObject(ChildObject, Ref)
        end
    end

    return Ref
end

local RealObjectRoot = CreateRef("Folder", "[" .. EnvName .. "]")
for _, Object in next, ObjectTree do
    CreateRefFromObject(Object, RealObjectRoot)
end

-- Now we'll set script closure refs and check if they should be ran as a BaseScript
for RefId, Closure in next, ClosureBindings do
    local Ref = RefBindings[RefId]

    ScriptClosures[Ref] = Closure
    ScriptClosureRefIds[Ref] = RefId

    local ClassName = Ref.ClassName
    if ClassName == "LocalScript" or ClassName == "Script" then
        table_insert(ScriptsToRun, Ref)
    end
end

local function LoadScript(scriptRef)
    local ScriptClassName = scriptRef.ClassName

    -- First we'll check for a cached module value (packed into a tbl)
    local StoredModuleValue = StoredModuleValues[scriptRef]
    if StoredModuleValue and ScriptClassName == "ModuleScript" then
        return unpack(StoredModuleValue)
    end

    local Closure = ScriptClosures[scriptRef]

    local function FormatError(originalErrorMessage)
        originalErrorMessage = tostring(originalErrorMessage)

        local VirtualFullName = scriptRef:GetFullName()

        -- Check for vanilla/Roblox format
        local OriginalErrorLine, BaseErrorMessage = string_match(originalErrorMessage, "[^:]+:(%d+): (.+)")

        if not OriginalErrorLine or not LineOffsets then
            return VirtualFullName .. ":*: " .. (BaseErrorMessage or originalErrorMessage)
        end

        OriginalErrorLine = tonumber(OriginalErrorLine)

        local RefId = ScriptClosureRefIds[scriptRef]
        local LineOffset = LineOffsets[RefId]

        local RealErrorLine = OriginalErrorLine - LineOffset + 1
        if RealErrorLine < 0 then
            RealErrorLine = "?"
        end

        return VirtualFullName .. ":" .. RealErrorLine .. ": " .. BaseErrorMessage
    end

    -- If it's a BaseScript, we'll just run it directly!
    if ScriptClassName == "LocalScript" or ScriptClassName == "Script" then
        local RunSuccess, ErrorMessage = xpcall(Closure, function(msg)
            return debug.traceback(msg, 2)
        end)
        if not RunSuccess then
            error(FormatError(ErrorMessage), 0)
        end
    else
        local PCallReturn = {xpcall(Closure, function(msg)
            return debug.traceback(msg, 2)
        end)}

        local RunSuccess = table_remove(PCallReturn, 1)
        if not RunSuccess then
            local ErrorMessage = table_remove(PCallReturn, 1)
            error(FormatError(ErrorMessage), 0)
        end

        StoredModuleValues[scriptRef] = PCallReturn
        return unpack(PCallReturn)
    end
end

-- We'll assign the actual func from the top of this output for flattening user globals at runtime
-- Returns (in a tuple order): wax, script, require
function ImportGlobals(refId)
    local ScriptRef = RefBindings[refId]

    local function RealCall(f, ...)
        local PCallReturn = {xpcall(f, function(msg)
            return debug.traceback(msg, 2)
        end, ...)}

        local CallSuccess = table_remove(PCallReturn, 1)
        if not CallSuccess then
            error(PCallReturn[1], 3)
        end

        return unpack(PCallReturn)
    end

    -- `wax.shared` index
    local WaxShared = table_freeze(setmetatable({}, {
        __index = SharedEnvironment,
        __newindex = function(_, index, value)
            SharedEnvironment[index] = value
        end,
        __len = function()
            return #SharedEnvironment
        end,
        __iter = function()
            return next, SharedEnvironment
        end,
    }))

    local Global_wax = table_freeze({
        -- From AOT variable imports
        version = WaxVersion,
        envname = EnvName,

        shared = WaxShared,

        -- "Real" globals instead of the env set ones
        script = script,
        require = require,
    })

    local Global_script = ScriptRef

    local function Global_require(module, ...)
        local ModuleArgType = type(module)

        local ErrorNonModuleScript = "Attempted to call require with a non-ModuleScript"
        local ErrorSelfRequire = "Attempted to call require with self"

        if ModuleArgType == "table" and RefChildren[module]  then
            if module.ClassName ~= "ModuleScript" then
                error(ErrorNonModuleScript, 2)
            elseif module == ScriptRef then
                error(ErrorSelfRequire, 2)
            end

            return LoadScript(module)
        elseif ModuleArgType == "string" and string_sub(module, 1, 1) ~= "@" then
            -- The control flow on this SUCKS

            if #module == 0 then
                error("Attempted to call require with empty string", 2)
            end

            local CurrentRefPointer = ScriptRef

            if string_sub(module, 1, 1) == "/" then
                CurrentRefPointer = RealObjectRoot
            elseif string_sub(module, 1, 2) == "./" then
                module = string_sub(module, 3)
            end

            local PreviousPathMatch
            for PathMatch in string_gmatch(module, "([^/]*)/?") do
                local RealIndex = PathMatch
                if PathMatch == ".." then
                    RealIndex = "Parent"
                end

                -- Don't advance dir if it's just another "/" either
                if RealIndex ~= "" then
                    local ResultRef = CurrentRefPointer:FindFirstChild(RealIndex)
                    if not ResultRef then
                        local CurrentRefParent = CurrentRefPointer.Parent
                        if CurrentRefParent then
                            ResultRef = CurrentRefParent:FindFirstChild(RealIndex)
                        end
                    end

                    if ResultRef then
                        CurrentRefPointer = ResultRef
                    elseif PathMatch ~= PreviousPathMatch and PathMatch ~= "init" and PathMatch ~= "init.server" and PathMatch ~= "init.client" then
                        error("Virtual script path \"" .. module .. "\" not found", 2)
                    end
                end

                -- For possible checks next cycle
                PreviousPathMatch = PathMatch
            end

            if CurrentRefPointer.ClassName ~= "ModuleScript" then
                error(ErrorNonModuleScript, 2)
            elseif CurrentRefPointer == ScriptRef then
                error(ErrorSelfRequire, 2)
            end

            return LoadScript(CurrentRefPointer)
        end

        return RealCall(require, module, ...)
    end

    -- Now, return flattened globals ready for direct runtime exec
    return Global_wax, Global_script, Global_require
end

for _, ScriptRef in next, ScriptsToRun do
    Defer(LoadScript, ScriptRef)
end

return _G.servplugin
