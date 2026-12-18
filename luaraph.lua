do
	local Previous = _G.JUXHUB_PLUS_AimBridge
	if type(Previous) == "table" then
		Previous.Resolve = nil;
		Previous.Snapshot = nil
	end
end
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local Player = Players.LocalPlayer
assert(Player, "JUXHUB PLUS: espera a entrar al juego.")
local GameName = "Lugar " .. tostring(game.PlaceId)
local InfoOK, Info = pcall(function ()
	return MarketplaceService:GetProductInfo(game.PlaceId)
end)
if InfoOK and type(Info) == "table" and type(Info.Name) == "string" then
	GameName = Info.Name
end
local ExecutorName = "No identificado"
local Probe = type(identifyexecutor) == "function" and identifyexecutor or getexecutorname
if type(Probe) == "function" then
	local OK, Name = pcall(Probe)
	if OK and type(Name) == "string" and Name ~= "" then
		ExecutorName = Name
	end
end
local function plain(Value)
	return tostring(Value):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
end
local DownloadOK, Source = pcall(function ()
	return game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua")
end)
assert(DownloadOK and type(Source) == "string", "JUXHUB PLUS: no se pudo descargar WindUI.")
Source = Source:gsub("([%w_]+%.ToggleFrame%.Hitbox)%.MouseButton1Click", "%1.Activated")
Source = Source:gsub("([%w_]+%.ButtonFrame%.UIElements%.Main)%.MouseButton1Click", "%1.Activated")
Source = Source:gsub("([%w_]+)%.Tween%(([%w_]+),0%.02,{", function (creator, target)
	return creator .. ".Tween(" .. target .. "," .. target .. ":GetAttribute(\"JUXSmoothDrag\") and 0.12 or 0.02,{"
end)
local Loader, CompileError = loadstring(Source, "JUXHUB PLUS / WindUI")
assert(Loader, CompileError)
local WindUI = Loader()
local Previous = _G.JUXHUB_PLUS_Window
if Previous then
	pcall(function ()
		Previous:Destroy()
	end)
	_G.JUXHUB_PLUS_Window = nil
end
local BlackTheme = table.clone(WindUI:GetThemes().Dark)
BlackTheme.Name = "JUXBlackGold"
for _, Key in ipairs({ "Accent", "Background", "Dialog", "Button", "PanelBackground", "ElementBackground", "LabelBackground", "Outline"}) do
	BlackTheme[Key] = Color3.fromRGB(18, 18, 21)
end
BlackTheme.Background = Color3.fromRGB(10, 10, 12)
BlackTheme.ElementBackground = Color3.fromRGB(21, 21, 24)
BlackTheme.SectionBoxBackground = Color3.fromRGB(14, 14, 17)
BlackTheme.Button = Color3.fromRGB(29, 27, 21)
BlackTheme.Outline = Color3.fromRGB(116, 92, 39)
BlackTheme.Text = Color3.fromRGB(255, 255, 255)
BlackTheme.Icon = Color3.fromRGB(235, 190, 60)
BlackTheme.PanelBackgroundTransparency = 0.8
BlackTheme.SectionBoxBackgroundTransparency = 0.25
BlackTheme.ElementBackgroundTransparency = 0.18
BlackTheme.LabelBackgroundTransparency = 0.2
local Gold = Color3.fromRGB(235, 190, 60)
BlackTheme.Primary = Gold
BlackTheme.Toggle = Gold
BlackTheme.Checkbox = Gold
BlackTheme.Slider = Gold
BlackTheme.SliderIcon = Gold
BlackTheme.WindowTopbarTitle = Color3.fromRGB(255, 255, 255)
BlackTheme.TabIcon = Gold
BlackTheme.TabBorder = Color3.fromRGB(116, 92, 39)
BlackTheme.Hover = Gold
WindUI:AddTheme(BlackTheme)
local Window = WindUI:CreateWindow({ Title = "juxhub", Author = "nacho ð¨ð·", Folder = "JUXHUB_PLUS", Size = UDim2.fromOffset(620, 440), MinSize = Vector2.new(480, 350), Theme = "JUXBlackGold", Transparent = false, Background = "rbxthumb://type=Asset&id=126263857826679&w=420&h=420", BackgroundImageTransparency = 0.2, Resizable = true, SideBarWidth = 170, HideSearchBar = true, ScrollBarEnabled = true, OpenButton = { Title = "JUXHUB", Icon = "crown", Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(235, 190, 60)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(12, 12, 12)), ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 190, 60)),}), StrokeThickness = 2, Enabled = true, OnlyMobile = false, Draggable = true,}, User = { Enabled = true, Anonymous = false},}) do
	local Main = Window.UIElements.Main:FindFirstChild("Main")
	local Topbar = Main and Main:FindFirstChild("Topbar")
	local Left = Topbar and Topbar:FindFirstChild("Left")
	local TitleFrame = Left and Left:FindFirstChild("Title")
	local Heading = TitleFrame and TitleFrame:FindFirstChild("Title")
	if Heading and Heading:IsA("TextLabel") then
		Heading.FontFace = Font.fromEnum(Enum.Font.RobotoCondensed)
		Heading.TextSize = 22
		Heading.TextColor3 = Color3.fromRGB(255, 255, 255)
	end
	if Main then
		local Border = Instance.new("UIStroke")
		Border.Name = "JUXPanelBorder"
		Border.Color = Gold
		Border.Thickness = 1
		Border.Transparency = 0.65
		Border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		Border.LineJoinMode = Enum.LineJoinMode.Round
		Border.Parent = Main
	end
end
_G.JUXHUB_PLUS_Window = Window
local CleanupTasks = {}
local MovementPriority = { TPCharacter = nil}
Window.UIElements.Main:SetAttribute("JUXSmoothDrag", true)
local Preferences = { Entries = {}, Values = {}, Ready = false, Loading = false, Closed = false, Revision = 0} do
	local Http = game:GetService("HttpService")
	Preferences.Path = "JUXHUB_PLUS_" .. tostring(game.GameId) .. "_" .. tostring(Player.UserId) .. ".json"
	Preferences.Available = type(readfile) == "function" and type(writefile) == "function"
	local function finite(value)
		return type(value) == "number" and value == value and math.abs(value) < math.huge
	end
	function Preferences:notice()
		if self.Warned then
			return
		end
		self.Warned = true
		WindUI:Notify({ Title = "Configuracion", Content = "No se pudo guardar la configuracion en este ejecutor.", Duration = 5})
	end
	if Preferences.Available then
		for _, path in ipairs({ Preferences.Path, Preferences.Path .. ".bak"}) do
			local ok, data = pcall(function ()
				local raw = readfile(path)
				assert(#raw <= 262144)
				local decoded = Http:JSONDecode(raw)
				assert(type(decoded) == "table" and decoded.Schema == 1 and type(decoded.Values) == "table")
				return decoded
			end)
			if ok then
				Preferences.Values = data.Values;
				break
			end
		end
	end
	function Preferences:flush()
		if not self.Ready or self.Closed then
			return
		end
		if not self.Available then
			self:notice();
			return
		end
		local ok = pcall(function ()
			local raw = Http:JSONEncode({ Schema = 1, Values = self.Values})
			writefile(self.Path .. ".bak", raw)
			writefile(self.Path, raw)
		end)
		if not ok then
			self:notice()
		end
	end
	function Preferences:changed()
		if not self.Ready or self.Loading or self.Closed then
			return
		end
		self.Revision += 1
		local revision = self.Revision
		task.delay(0.35, function ()
			if not self.Closed and self.Revision == revision then
				self:flush()
			end
		end)
	end
	function Preferences:pack(kind, value, alpha)
		if kind == "Toggle" and type(value) == "boolean" then
			return { Type = kind, Value = value}
		end
		if kind == "Slider" and finite(value) then
			return { Type = kind, Value = value}
		end
		if kind == "Dropdown" and type(value) == "string" and #value <= 512 then
			return { Type = kind, Value = value}
		end
		if kind == "Colorpicker" and typeof(value) == "Color3" then
			return { Type = kind, Value = { value.R, value.G, value.B}, Alpha = finite(alpha) and math.clamp(alpha, 0, 1) or 0}
		end
		return nil
	end
	function Preferences:unpack(entry, data)
		if type(data) ~= "table" or data.Type ~= entry.Kind then
			return nil, false
		end
		local value = data.Value
		if entry.Kind == "Toggle" then
			return value, type(value) == "boolean"
		end
		if entry.Kind == "Slider" and finite(value) then
			return math.clamp(value, entry.Options.Value.Min, entry.Options.Value.Max), true
		end
		if entry.Kind == "Dropdown" and type(value) == "string" and #value <= 512 then
			return value, true
		end
		if entry.Kind == "Colorpicker" and type(value) == "table" and finite(value[1]) and finite(value[2]) and finite(value[3]) then
			return Color3.new(math.clamp(value[1], 0, 1), math.clamp(value[2], 0, 1), math.clamp(value[3], 0, 1)), true
		end
		return nil, false
	end
	function Preferences:waiting(section)
		for _, entry in ipairs(self.Entries) do
			if entry.Section == section and entry.Kind == "Dropdown" and entry.Pending then
				return true
			end
		end
		return false
	end
	function Preferences:apply(entry, data)
		local value, valid = self:unpack(entry, data)
		if not valid then
			return false
		end
		if entry.Kind == "Dropdown" and not table.find(entry.Options.Values, value) then
			entry.Pending = data;
			entry.Widget.JUXPendingConfig = true;
			return false
		end
		if entry.Kind == "Toggle" and value and self:waiting(entry.Section) then
			entry.Pending = data;
			return false
		end
		entry.Pending = nil
		entry.Widget.JUXPendingConfig = nil
		local calls = entry.Calls
		if entry.Kind == "Dropdown" then
			entry.Widget:Select(value)
		elseif entry.Kind == "Colorpicker" then
			local alpha = finite(data.Alpha) and math.clamp(data.Alpha, 0, 1) or 0
			entry.Widget:Update(value, alpha)
			entry.Callback(value, alpha)
			return true
		else
			entry.Widget:Set(value)
		end
		if entry.Calls == calls then
			entry.Callback(value)
		end
		return true
	end
	function Preferences:resume(section)
		if self.Loading or self.Closed then
			return
		end
		self.Loading = true
		for _, entry in ipairs(self.Entries) do
			if entry.Section == section and entry.Kind == "Toggle" and entry.Pending then
				self:apply(entry, entry.Pending)
			end
		end
		self.Loading = false
		self:changed()
	end
	function Preferences:wrap(parent, path)
		for _, kind in ipairs({ "Toggle", "Slider", "Dropdown", "Colorpicker"}) do
			local create = parent[kind]
			if type(create) == "function" then
				parent[kind] = function (owner, options)
					local settings = table.clone(options)
					local entry:{ [string]:any} = { Kind = kind, Key = path .. "/" .. kind .. "/" .. tostring(settings.Title), Section = path, Options = settings, Calls = 0, Refreshing = false}
					local callback = settings.Callback
					entry.Callback = function (value, alpha)
						entry.Calls += 1
						if entry.Pending and entry.Refreshing then
							return
						end
						local calls = entry.Calls
						if callback then
							callback(value, alpha)
						end
						if self.Ready and not self.Closed and entry.Calls == calls then
							local packed = self:pack(kind, value, alpha)
							if packed then
								self.Values[entry.Key] = packed
							end
							if not self.Loading then
								entry.Pending = nil
								entry.Widget.JUXPendingConfig = nil
								self:changed()
								if kind == "Dropdown" then
									self:resume(entry.Section)
								end
							end
						end
					end
					settings.Callback = entry.Callback
					entry.Widget = create(owner, settings)
					self.Entries[#self.Entries + 1] = entry
					if kind == "Dropdown" then
						local refresh = entry.Widget.Refresh
						if type(refresh) == "function" then
							entry.Widget.Refresh = function (widget, values, ...)
								settings.Values = values
								entry.Refreshing = true
								local result = refresh(widget, values, ...)
								entry.Refreshing = false
								if entry.Pending and self.Ready and not self.Closed then
									self:apply(entry, entry.Pending)
									self:resume(entry.Section)
								end
								return result
							end
						end
					end
					return entry.Widget
				end
			end
		end
	end
	function Preferences:restore()
		if self.Closed then
			return
		end
		self.Loading = true;
		self.Ready = true
		for _, kind in ipairs({ "Slider", "Colorpicker", "Dropdown", "Toggle"}) do
			for _, entry in ipairs(self.Entries) do
				if entry.Kind == kind then
					local data = self.Values[entry.Key]
					if data then
						local ok, problem = pcall(self.apply, self, entry, data)
						if not ok then
							warn("JUXHUB configuracion: " .. entry.Key .. ": " .. tostring(problem))
						end
					end
				end
			end
		end
		self.Loading = false
		self:flush()
	end
	local teleport = Player.OnTeleport:Connect(function ()
		Preferences:flush()
	end)
	local leaving = Players.PlayerRemoving:Connect(function (person)
		if person == Player then
			Preferences:flush()
		end
	end)
	CleanupTasks[#CleanupTasks + 1] = function ()
		Preferences:flush();
		Preferences.Closed = true
		teleport:Disconnect();
		leaving:Disconnect()
	end
end do
	local createTab = Window.Tab
	Window.Tab = function (window, options)
		local tab = createTab(window, options)
		Preferences:wrap(tab, tostring(options.Title))
		local createSection = tab.Section
		tab.Section = function (parent, settings)
			local section = createSection(parent, settings)
			Preferences:wrap(section, tostring(options.Title) .. "/" .. tostring(settings.Title))
			if settings.Box then
				section.Opened = true
				section.Close = function (self)
					self.Opened = true;
					self:Open(true)
				end
				local frame = section.ElementFrame
				local outline = frame and frame:FindFirstChild("Outline")
				local header = outline and outline:FindFirstChild("Top")
				if header then
					header.Interactable = false
					for _, child in ipairs(header:GetChildren()) do
						if child:IsA("Frame") and child:FindFirstChildWhichIsA("ImageLabel") and not child:FindFirstChildWhichIsA("TextLabel", true) then
							child.Visible = false
							local connection = child:GetPropertyChangedSignal("Visible"):Connect(function ()
								if child.Visible then
									child.Visible = false
								end
							end)
							CleanupTasks[#CleanupTasks + 1] = function ()
								connection:Disconnect()
							end
						end
					end
				end
				task.defer(function ()
					if not Window.Destroyed then
						section:Open(true)
					end
				end)
			end
			return section
		end
		return tab
	end
end do
	local Main = Window.UIElements.Main:FindFirstChild("Main")
	local Topbar = Main and Main:FindFirstChild("Topbar")
	local Right = Topbar and Topbar:FindFirstChild("Right")
	if Right then
		local function badge(Name, Width, Order, Background, BorderColor)
			local Frame = Instance.new("Frame")
			Frame.Name = Name;
			Frame.Size = UDim2.fromOffset(Width, 26);
			Frame.LayoutOrder = Order
			Frame.BackgroundColor3 = Background;
			Frame.BackgroundTransparency = 0.1;
			Frame.BorderSizePixel = 0
			local Corner = Instance.new("UICorner");
			Corner.CornerRadius = UDim.new(0, 6);
			Corner.Parent = Frame
			local Border = Instance.new("UIStroke");
			Border.Color = BorderColor;
			Border.Thickness = 1;
			Border.Transparency = 0.25;
			Border.Parent = Frame
			Frame.Parent = Right
			return Frame
		end
		local Status = badge("JUXOnlineStatus", 86, 995, Color3.fromRGB(15, 65, 35), Color3.fromRGB(75, 220, 125))
		local Dot = Instance.new("Frame")
		Dot.Size = UDim2.fromOffset(8, 8);
		Dot.Position = UDim2.new(0, 8, 0.5, 0)
		Dot.AnchorPoint = Vector2.new(0, 0.5);
		Dot.BorderSizePixel = 0
		Dot.BackgroundColor3 = Color3.fromRGB(85, 225, 135);
		Dot.Parent = Status
		local Corner = Instance.new("UICorner");
		Corner.CornerRadius = UDim.new(1, 0);
		Corner.Parent = Dot
		local Label = Instance.new("TextLabel")
		Label.Name = "Online";
		Label.BackgroundTransparency = 1;
		Label.Text = "online"
		Label.Font = Enum.Font.GothamBold;
		Label.TextSize = 17
		Label.TextColor3 = Color3.fromRGB(180, 255, 205);
		Label.TextXAlignment = Enum.TextXAlignment.Left
		Label.Position = UDim2.fromOffset(22, 0);
		Label.Size = UDim2.new(1, -26, 1, 0);
		Label.Parent = Status
		local PingBox = badge("JUXPingStatus", 88, 996, Color3.fromRGB(75, 22, 27), Color3.fromRGB(235, 85, 95))
		local PingLabel = Instance.new("TextLabel")
		PingLabel.Name = "Ping";
		PingLabel.BackgroundTransparency = 1;
		PingLabel.Text = "ping -- ms"
		PingLabel.Font = Enum.Font.GothamBold;
		PingLabel.TextSize = 12
		PingLabel.TextColor3 = Color3.fromRGB(255, 210, 215)
		PingLabel.Size = UDim2.fromScale(1, 1);
		PingLabel.Parent = PingBox
		local Stats = game:GetService("Stats")
		local function refreshPing()
			local OK, Value = pcall(function ()
				local Item = Stats.Network.ServerStatsItem:FindFirstChild("Data Ping")
				return Item and Item:GetValue()
			end)
			if OK and type(Value) == "number" and Value == Value and Value >= 0 and Value < math.huge then
				PingLabel.Text = "ping " .. tostring(math.floor(Value + 0.5)) .. " ms"
			else
				PingLabel.Text = "ping -- ms"
			end
		end
		refreshPing()
		local Elapsed = 0
		local PingUpdate = game:GetService("RunService").Heartbeat:Connect(function (Delta)
			if Window.Destroyed then
				return
			end
			Elapsed = Elapsed + Delta;
			if Elapsed < 0.5 then
				return
			end;
			Elapsed = 0
			refreshPing()
		end)
		local Tween = game:GetService("TweenService")
		local Pulse = Tween:Create(Dot, TweenInfo.new(1.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = 0.7})
		local TextPulse = Tween:Create(Label, TweenInfo.new(1.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { TextTransparency = 0.25})
		Pulse:Play();
		TextPulse:Play()
		CleanupTasks[#CleanupTasks + 1] = function ()
			PingUpdate:Disconnect();
			Pulse:Cancel();
			TextPulse:Cancel();
			Status:Destroy();
			PingBox:Destroy()
		end
	end
end
local IsEnemyForESP
local IsAllyForHitbox
local function discordBannerImage()
	if type(writefile) ~= "function" or type(getcustomasset) ~= "function" then
		return nil
	end
	local path = "JUXHUB_PLUS_discord_navidad_v1.jpg"
	local ok, image = pcall(function ()
		if type(isfile) ~= "function" or not isfile(path) then
			local encoded = "
--siguente 
			local lookup = {}
			for index = 1, #alphabet do
				lookup[alphabet:byte(index)] = index - 1
			end
			local bytes = {}
			for index = 1, #encoded, 4 do
				local a = lookup[encoded:byte(index)] or 0
				local b = lookup[encoded:byte(index + 1)] or 0
				local c = lookup[encoded:byte(index + 2)] or 0
				local d = lookup[encoded:byte(index + 3)] or 0
				local word = ((a * 64 + b) * 64 + c) * 64 + d
				local chunk = string.char(math.floor(word / 65536) % 256)
				if encoded:sub(index + 2, index + 2) ~= "=" then
					chunk ..= string.char(math.floor(word / 256) % 256)
				end
				if encoded:sub(index + 3, index + 3) ~= "=" then
					chunk ..= string.char(word % 256)
				end
				bytes[#bytes + 1] = chunk
			end
			writefile(path, table.concat(bytes))
		end
		return getcustomasset(path)
	end)
	if not ok then
		warn("JUXHUB banner: " .. tostring(image));
		return nil
	end
	return image
end
local Home = Window:Tab({ Title = "Home", Icon = "house",})
Home.Gap = 8 do
	local container = Home.UIElements.ContainerFrame
	local layout = container and container:FindFirstChildOfClass("UIListLayout")
	if layout then
		layout.Padding = UDim.new(0, 8)
	end
end
local DiscordBanner = discordBannerImage()
local DiscordCard = Home:Paragraph({ Title = "Discord official de JUXHUB", Desc = "Entra, socializa y encuentra scripts.", Thumbnail = DiscordBanner, ThumbnailSize = 190, Buttons = { { Title = "Copiar enlace", Icon = "copy", Variant = "Primary", Callback = function ()
	local copy = setclipboard or toclipboard
	local ok = type(copy) == "function" and pcall(copy, "https://discord.gg/TGBEVgy5pn")
	WindUI:Notify({ Title = "Discord de JUXHUB", Content = ok and "Enlace copiado." or "No se pudo copiar: discord.gg/TGBEVgy5pn", Duration = 4})
end}},})
if DiscordBanner then
	local container = DiscordCard.ParagraphFrame.UIElements.Container
	for _, image in ipairs(container:GetDescendants()) do
		if image:IsA("ImageLabel") and image.Image == DiscordBanner then
			image.ScaleType = Enum.ScaleType.Fit
		end
	end
end
Home:Space({ Columns = 1})
Home:Paragraph({ Title = "Perfil", Desc = plain(Player.DisplayName) .. " (@" .. plain(Player.Name) .. ")\nUser ID: " .. tostring(Player.UserId), Image = "rbxthumb://type=AvatarHeadShot&id=" .. Player.UserId .. "&w=150&h=150", ImageSize = 64,})
local function gameDetails()
	local Ping = "--"
	pcall(function ()
		local Stats = game:GetService("Stats")
		local Item = Stats.Network.ServerStatsItem:FindFirstChild("Data Ping")
		if Item then
			Ping = tostring(math.floor(Item:GetValue() + 0.5))
		end
	end)
	return plain(GameName) .. "\nPlace ID: " .. tostring(game.PlaceId) .. "\nPlayers: " .. tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers) .. "\nPing: " .. Ping .. " ms"
end
Home:Space({ Columns = 1})
Home:Paragraph({ Title = "Ejecutor", Desc = plain(ExecutorName), Image = "terminal", ImageSize = 28,})
Home:Space({ Columns = 1})
local GameCard = Home:Paragraph({ Title = "Juego", Desc = gameDetails(), Image = "rbxthumb://type=GameIcon&id=" .. game.GameId .. "&w=150&h=150", ImageSize = 64,}) do
	local Input = game:GetService("UserInputService")
	local GuiService = game:GetService("GuiService")
	local PlayerGui = Player:WaitForChild("PlayerGui")
	local App = {}
	local MatchState do
		local Client = game:GetService("ReplicatedStorage"):FindFirstChild("Client")
		local Modules = Client and Client:FindFirstChild("Modules")
		local Module = Modules and Modules:FindFirstChild("MatchState")
		if Module then
			local OK, Value = pcall(require, Module)
			if OK then
				MatchState = Value
			end
		end
	end
	local CustomTeamKeys = { "Team", "TeamName", "TeamId", "Faction", "FactionName", "Side", "Squad", "SquadId"}
	local function SameValue(A, B)
		if A == nil or B == nil then
			return false
		end
		if typeof(A) == "Instance" or typeof(B) == "Instance" then
			return A == B
		end
		local SA = string.lower(tostring(A))
		local SB = string.lower(tostring(B))
		return SA ~= "" and SB ~= "" and SA == SB
	end
	local function CompareAttributes(A, B)
		if not A or not B then
			return false
		end
		for _, Key in ipairs(CustomTeamKeys) do
			local VA = A:GetAttribute(Key)
			local VB = B:GetAttribute(Key)
			if VA ~= nil and VB ~= nil and SameValue(VA, VB) then
				return true
			end
		end
		return false
	end
	local function CompareValues(A, B)
		if not A or not B then
			return false
		end
		for _, Key in ipairs(CustomTeamKeys) do
			local VA = A:FindFirstChild(Key)
			local VB = B:FindFirstChild(Key)
			if VA and VB and VA:IsA("ValueBase") and VB:IsA("ValueBase") and SameValue(VA.Value, VB.Value) then
				return true
			end
		end
		return false
	end
	local function SonAliados(A, B)
		if not A or not B then
			return false
		end
		if A == B then
			return true
		end
		if A.Team and B.Team and A.Team == B.Team then
			return true
		end
		if A.Neutral == false and B.Neutral == false and A.TeamColor == B.TeamColor then
			return true
		end
		if CompareAttributes(A, B) then
			return true
		end
		if CompareAttributes(A.Character, B.Character) then
			return true
		end
		if CompareValues(A, B) then
			return true
		end
		if CompareValues(A:FindFirstChild("leaderstats"), B:FindFirstChild("leaderstats")) then
			return true
		end
		if CompareValues(A.Character, B.Character) then
			return true
		end
		return false
	end
	local function hasTeammateMarker(Other)
		local Character = Other and Other.Character
		local Root = Character and Character:FindFirstChild("HumanoidRootPart")
		local Marker = Root and Root:FindFirstChild("TeammateIconPart")
		if not Marker then
			return false
		end
		local Attachment = Marker:FindFirstChild("Attachment")
		local Billboard = Attachment and Attachment:FindFirstChild("BillboardGui")
		if not Billboard or not Billboard:IsA("BillboardGui") or not Billboard.Enabled then
			return false
		end
		local Icon = Billboard:FindFirstChild("Vector", true)
		if not Icon or not (Icon:IsA("ImageLabel") or Icon:IsA("ImageButton")) or not Icon.Visible then
			return false
		end
		local Parent = Icon.Parent
		while Parent and Parent ~= Billboard do
			if Parent:IsA("GuiObject") and not Parent.Visible then
				return false
			end
			Parent = Parent.Parent
		end
		local Color = Icon.ImageColor3
		return Color.G > 0.8 and Color.R < 0.2 and Color.B < 0.2
	end
	local function allied(Other)
		return hasTeammateMarker(Other) or SonAliados(Player, Other)
	end
	local function matchGuiVisible(Object)
		if not Object then
			return false
		end
		local Node = Object
		while Node and Node ~= PlayerGui do
			if Node:IsA("GuiObject") and not Node.Visible then
				return false
			end
			if Node:IsA("ScreenGui") and not Node.Enabled then
				return false
			end
			Node = Node.Parent
		end
		return Node == PlayerGui
	end
	local function inMatch()
		local Main = PlayerGui:FindFirstChild("Main")
		if not Main then
			return false
		end
		local GameFrame = Main:FindFirstChild("MainGameFrame")
		if not matchGuiVisible(GameFrame) or matchGuiVisible(Main:FindFirstChild("MapVoting")) or matchGuiVisible(Main:FindFirstChild("Spectate")) then
			return false
		end
		return matchGuiVisible(GameFrame:FindFirstChild("IngameScore"))
	end
	App.MatchActive = inMatch()
	App.XenoCompatibility = false do
		local Probe = type(identifyexecutor) == "function" and identifyexecutor or getexecutorname
		if type(Probe) == "function" then
			local OK, Name = pcall(Probe);
			App.XenoCompatibility = OK and string.find(string.lower(tostring(Name)), "xeno", 1, true) ~= nil
		end
	end
	local function playerAttached(Other)
		if not Other then
			return false
		end
		if not App.XenoCompatibility then
			return Other.Parent == Players
		end
		local Parent = Other.Parent
		return Other:IsA("Player") and Parent ~= nil and Parent:IsA("Players") and Players:GetPlayerByUserId(Other.UserId) ~= nil
	end
	local function valid(Other)
		if not inMatch() then
			return nil
		end
		if not playerAttached(Other) or (App.XenoCompatibility and Other.UserId == Player.UserId) or allied(Other) then
			return nil
		end
		if MatchState then
			local OK, Allowed = pcall(function ()
				local A, B = MatchState.getTeamId(Player), MatchState.getTeamId(Other)
				if A ~= nil and A == B then
					return false
				end
				local Mine, Theirs = MatchState.getGameId(Player), MatchState.getGameId(Other)
				return Mine == nil or Theirs == nil or Mine == Theirs
			end)
			if not OK or not Allowed then
				return nil
			end
		end
		for _, Key in ipairs({ "MatchId", "DuelId", "RoomId", "ArenaId"}) do
			local A, B = Player:GetAttribute(Key), Other:GetAttribute(Key)
			if A ~= nil and B ~= nil and A ~= B then
				return nil
			end
		end
		local Character = Other.Character
		local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
		local Part = Character and (Character:FindFirstChild("UpperTorso") or Character:FindFirstChild("Torso") or Character:FindFirstChild("HumanoidRootPart"))
		if not Humanoid or Humanoid.Health <= 0 or not Part or Character:FindFirstChildOfClass("ForceField") then
			return nil
		end
		return Part
	end
	local function visible(Part, Origin)
		local Params = RaycastParams.new()
		Params.FilterType = Enum.RaycastFilterType.Exclude
		Params.FilterDescendantsInstances = Player.Character and { Player.Character} or {}
		local Hit = workspace:Raycast(Origin, Part.Position - Origin, Params)
		return not Hit or Hit.Instance:IsDescendantOf(Part.Parent)
	end
	IsAllyForHitbox = function (Other)
		if Other == Player then
			return true
		end
		if MatchState and type(MatchState.sameTeam) == "function" then
			local OK, Same = pcall(MatchState.sameTeam, Other, Player)
			if OK then
				return Same == true
			end
		end
		return allied(Other)
	end
	IsEnemyForESP = function (Other)
		if Other == Player or not playerAttached(Other) then
			return false
		end
		if MatchState then
			local OK, Enemy = pcall(function ()
				local Mine, Theirs = MatchState.getGameId(Player), MatchState.getGameId(Other)
				if Mine == nil or Theirs == nil or Mine ~= Theirs then
					return false
				end
				if type(MatchState.sameTeam) == "function" then
					return not MatchState.sameTeam(Other, Player)
				end
				local A, B = MatchState.getTeamId(Player), MatchState.getTeamId(Other)
				return A == nil or B == nil or A ~= B
			end)
			if not OK or not Enemy then
				return false
			end
		elseif allied(Other) then
			return false
		end
		local Character = Other.Character
		local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
		return Character ~= nil and Character.Parent ~= nil and Humanoid ~= nil and Humanoid.Health > 0
	end
	local AimTab = Window:Tab({ Title = "Aimbot", Icon = "crosshair"})
	local Enabled, PartMode, Target = false, "Cabeza", nil
	local Connections = {}
	local Focused = true
	local Owner = {}
	local Mouse = Player:GetMouse()
	local Client = game:GetService("ReplicatedStorage"):FindFirstChild("Client")
	local Modules = Client and Client:FindFirstChild("Modules")
	local MouseCast = Modules and Modules:FindFirstChild("MouseCast")
	local Torso = { Torso = true, UpperTorso = true, LowerTorso = true}
	local Body = { Head = true, Torso = true, UpperTorso = true, LowerTorso = true, ["Left Arm"] = true, ["Right Arm"] = true, ["Left Leg"] = true, ["Right Leg"] = true, LeftUpperArm = true, LeftLowerArm = true, LeftHand = true, RightUpperArm = true, RightLowerArm = true, RightHand = true, LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true, RightUpperLeg = true, RightLowerLeg = true, RightFoot = true,}
	local PreviousBridge = _G.JUXHUB_PLUS_AimBridge
	local Bridge
	if type(PreviousBridge) == "table" and PreviousBridge.Schema == 2 and PreviousBridge.Game == game then
		Bridge = PreviousBridge
	else
		local Legacy = type(PreviousBridge) == "table" and PreviousBridge.Schema ~= 2 and (PreviousBridge.IndexInstalled or PreviousBridge.NamecallInstalled)
		if type(PreviousBridge) == "table" then
			PreviousBridge.Resolve = nil;
			PreviousBridge.Snapshot = nil
		end
		Bridge = { Schema = 2, Game = game, NeedsFreshSession = Legacy == true}
		_G.JUXHUB_PLUS_AimBridge = Bridge
	end
	local function deactivate()
		Enabled = false;
		Target = nil
		if Bridge.Owner == Owner then
			Bridge.Snapshot = nil;
			Bridge.Owner = nil
		end
	end
	local function install()
		assert(not Bridge.NeedsFreshSession, "Vuelve a entrar al juego para limpiar los hooks de la version anterior.")
		assert(type(hookmetamethod) == "function" and type(newcclosure) == "function" and type(checkcaller) == "function" and type(getcallingscript) == "function" and type(getnamecallmethod) == "function", "El ejecutor no admite Silent Aim.")
		if not Bridge.IndexInstalled then
			local OriginalIndex
			OriginalIndex = hookmetamethod(game, "__index", newcclosure(function (Object, Key)
				local Snapshot = Bridge.Snapshot
				if Snapshot and Object == Snapshot.Mouse and (Key == "Hit" or Key == "Target" or Key == "UnitRay") and not checkcaller() and Snapshot.Callers[getcallingscript()] then
					if Key == "Hit" then
						return Snapshot.CFrame
					end
					if Key == "Target" then
						return Snapshot.Part
					end
					return Snapshot.UnitRay
				end
				return OriginalIndex(Object, Key)
			end))
			Bridge.OriginalIndex = OriginalIndex;
			Bridge.IndexInstalled = true
		end
		if not Bridge.NamecallInstalled then
			local OriginalNamecall
			OriginalNamecall = hookmetamethod(game, "__namecall", newcclosure(function (Object, ...)
				local Snapshot = Bridge.Snapshot
				local Method = getnamecallmethod()
				if Snapshot and Object == Snapshot.Camera and (Method == "ViewportPointToRay" or Method == "ScreenPointToRay") and not checkcaller() and Snapshot.Callers[getcallingscript()] then
					local OriginalRay = OriginalNamecall(Object, ...)
					local Offset = Snapshot.Point - OriginalRay.Origin
					if Offset.Magnitude > 0.001 then
						return Ray.new(OriginalRay.Origin, Offset.Unit)
					end
					return OriginalRay
				end
				return OriginalNamecall(Object, ...)
			end))
			Bridge.OriginalNamecall = OriginalNamecall;
			Bridge.NamecallInstalled = true
		end
		Bridge.Owner = Owner;
		Bridge.Snapshot = nil
	end
	local function updateSnapshot()
		if Bridge.Owner ~= Owner then
			return
		end
		Bridge.Snapshot = nil
		if not Enabled or Window.Destroyed or not Target or not Target.Parent or not Focused or GuiService.MenuIsOpen or Input:GetFocusedTextBox() then
			return
		end
		local Character = Player.Character
		local Tool = Character and Character:FindFirstChildOfClass("Tool")
		local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
		local Camera = workspace.CurrentCamera
		if not Tool or not Tool.Enabled or not Camera or not Humanoid or Humanoid.Health <= 0 then
			return
		end
		local Enemy = Players:GetPlayerFromCharacter(Target.Parent)
		if not Enemy or not valid(Enemy) then
			return
		end
		local Point = Target.Position
		local Origin = Camera.CFrame.Position
		local Offset = Point - Origin
		if Offset.Magnitude <= 0.001 then
			return
		end
		local Callers = {}
		if MouseCast then
			Callers[MouseCast] = true
		end
		for _, Object in ipairs(Tool:GetDescendants()) do
			if Object:IsA("LocalScript") or Object:IsA("ModuleScript") then
				Callers[Object] = true
			end
		end
		Bridge.Snapshot = { Mouse = Mouse, Camera = Camera, Part = Target, Point = Point, CFrame = Target.CFrame, UnitRay = Ray.new(Origin, Offset.Unit), Callers = Callers}
	end
	local function eligible(Part, Selection)
		local Mode = Selection or PartMode
		if Mode == "Cabeza" then
			return Part.Name == "Head"
		end
		if Mode == "Torso" then
			return Torso[Part.Name] == true
		end
		return Body[Part.Name] == true
	end
	local MapCache = { Map = nil, Parts = {}, At = 0}
	local function shotParams(Character, TargetCharacter)
		local Params = RaycastParams.new()
		Params.FilterType = Enum.RaycastFilterType.Exclude
		local Excluded = { Character}
		if TargetCharacter then
			Excluded[#Excluded + 1] = TargetCharacter
		end
		local ActiveMaps = workspace:FindFirstChild("ActiveMaps")
		local Map
		if ActiveMaps and MatchState and type(MatchState.getMatchId) == "function" then
			local OK, Id = pcall(MatchState.getMatchId, Player)
			if OK and Id then
				Map = ActiveMaps:FindFirstChild(tostring(Id))
			end
		end
		if MapCache.Map ~= Map or os.clock() - MapCache.At > 0.5 then
			MapCache.Map = Map;
			MapCache.At = os.clock();
			table.clear(MapCache.Parts)
			if Map then
				for _, Part in ipairs(Map:GetDescendants()) do
					if Part:IsA("BasePart") and Part.Transparency == 1 then
						MapCache.Parts[#MapCache.Parts + 1] = Part
					end
				end
			end
		end
		for _, Part in ipairs(MapCache.Parts) do
			if Part.Parent and Part.Transparency == 1 then
				Excluded[#Excluded + 1] = Part
			end
		end
		for _, Other in ipairs(Players:GetPlayers()) do
			if Other ~= Player and Other.Character then
				local SameTeam = allied(Other)
				if MatchState and type(MatchState.sameTeam) == "function" then
					local OK, Value = pcall(MatchState.sameTeam, Other, Player)
					SameTeam = SameTeam or OK and Value == true
				end
				if SameTeam then
					Excluded[#Excluded + 1] = Other.Character
				end
			end
		end
		Params.FilterDescendantsInstances = Excluded
		return Params
	end
	local function findTarget(Weapon, Selection, ShotOnly)
		local Camera = workspace.CurrentCamera
		local Character = Player.Character
		local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
		local Root = Character and Character:FindFirstChild("HumanoidRootPart")
		local Tool = Weapon or (Character and Character:FindFirstChildOfClass("Tool"))
		if not Camera or not Tool or not Root or not Humanoid or Humanoid.Health <= 0 or not inMatch() or GuiService.MenuIsOpen or Input:GetFocusedTextBox() then
			return nil
		end
		local Cursor = Input:GetMouseLocation() - GuiService:GetGuiInset()
		if Input.MouseBehavior == Enum.MouseBehavior.LockCenter then
			Cursor = Camera.ViewportSize / 2
		end
		local Handle = Tool:FindFirstChild("Handle")
		local Origin = Tool.Parent == Character and Handle and Handle:IsA("BasePart") and Handle.Position or Root.Position
		local Best, BestPoint, BestScore = nil, nil, math.huge
		for _, Other in ipairs(Players:GetPlayers()) do
			if Other ~= Player and valid(Other) then
				local Params = ShotOnly and shotParams(Character, Other.Character) or nil
				for _, Part in ipairs(Other.Character:GetChildren()) do
					if Part:IsA("BasePart") and eligible(Part, Selection) then
						local Points = { Part.Position}
						if ShotOnly then
							local Up = Part.CFrame.UpVector * Part.Size.Y * 0.35
							local Right = Part.CFrame.RightVector * Part.Size.X * 0.35
							Points[#Points + 1] = Part.Position + Up;
							Points[#Points + 1] = Part.Position - Up
							Points[#Points + 1] = Part.Position + Right;
							Points[#Points + 1] = Part.Position - Right
						end
						for _, AimPoint in ipairs(Points) do
							local Point, OnScreen = Camera:WorldToViewportPoint(AimPoint)
							if OnScreen and Point.Z > 0 then
								local Score = (Vector2.new(Point.X, Point.Y) - Cursor).Magnitude
								local Clear
								if Score < BestScore then
									if ShotOnly then
										Clear = not workspace:Raycast(Root.Position, AimPoint - Root.Position, Params)
									else
										Clear = visible(Part, Origin) and visible(Part, Camera.CFrame.Position) and visible(Part, Root.Position)
									end
									if Clear then
										Best, BestPoint, BestScore = Part, AimPoint, Score
									end
								end
							end
						end
					end
				end
			end
		end
		return Best, BestPoint
	end
	local AimBox = AimTab:Section({ Title = "Silent Aim", Box = true, Opened = true,})
	local Toggle
	Toggle = AimBox:Toggle({ Title = "Silent Aim", Desc = "Estado beta", Value = false, Callback = function (Value)
		if not Value then
			deactivate();
			return
		end
		local OK, Problem = pcall(install)
		if not OK then
			deactivate()
			WindUI:Notify({ Title = "Silent Aim", Content = tostring(Problem), Duration = 5})
			task.defer(function ()
				if Toggle and not Window.Destroyed then
					Toggle:Set(false)
				end
			end)
			return
		end
		Enabled = true;
		Target = findTarget();
		updateSnapshot()
	end,})
	AimBox:Dropdown({ Title = "Parte del cuerpo", Values = { "Cabeza", "Torso", "Cuerpo completo"}, Value = "Cabeza", Multi = false, AllowNone = false, Callback = function (Value)
		if Value == "Cabeza" or Value == "Torso" or Value == "Cuerpo completo" then
			PartMode = Value;
			Target = nil
		end
	end,})
	local Auto:{ [string]:any} = { Mode = nil, Equip = false, Part = "Cuerpo completo", NextShot = 0, ReadyAt = 0, NextScan = 0, NoticeAt = 0}
	local Macro = { Enabled = false, Directed = false, DirectedPart = "Cabeza", Busy = false, Token = 0}
	local GetValues = getupvalues or (debug and debug.getupvalues)
	local SetValue = setupvalue or (debug and debug.setupvalue)
	local function restoreShot()
		local Prepared = Auto.Prepared;
		Auto.Prepared = nil
		if Prepared then
			pcall(function ()
				if GetValues(Prepared.Function)[5] == Prepared.Point then
					SetValue(Prepared.Function, 5, Prepared.Previous)
				end
			end)
		end
		local Held = Auto.Held;
		Auto.Held = nil
		if Held then
			pcall(function ()
				Held:Deactivate()
			end)
		end
	end
	local function holsterCycle()
		local Tool, Character = Auto.CycleTool, Auto.CycleCharacter
		Auto.CycleTool = nil;
		Auto.CycleCharacter = nil
		if Tool and Character and Tool.Parent == Character and Character:FindFirstChildOfClass("Tool") == Tool then
			local Humanoid = Character:FindFirstChildOfClass("Humanoid")
			if Humanoid then
				pcall(function ()
					Tool:Deactivate();
					Humanoid:UnequipTools()
				end)
			end
		end
	end
	local function weaponCooling(Tool)
		if Auto.CachedTool ~= Tool or not Auto.Activation or not Auto.Shoot then
			return false
		end
		local Values = GetValues(Auto.Activation)
		return Values[4] == Auto.Shoot and Values[3] == true
	end
	local function resetAuto()
		Macro.Token = Macro.Token + 1;
		Macro.Busy = false;
		Auto.MacroBusy = false
		restoreShot();
		holsterCycle()
		Auto.Target = nil;
		Auto.SeenAt = 0;
		Auto.ReadyAt = 0;
		Auto.NextShot = 0;
		Auto.NextScan = 0
	end
	local function firearm(Container)
		if not Container then
			return nil
		end
		for _, Tool in ipairs(Container:GetChildren()) do
			if Tool:IsA("Tool") and not Tool:FindFirstChild("ActivateThrowing") and not Tool:FindFirstChild("Slash") and not Tool:FindFirstChild("SlashStart") then
				local Fire, Beam = Tool:FindFirstChild("fire"), Tool:FindFirstChild("showBeam")
				if Fire and Fire:IsA("RemoteEvent") or Beam and Beam:IsA("RemoteEvent") then
					return Tool
				end
			end
		end
		return nil
	end
	local function prepareShot(Tool, Point)
		if type(getconnections) ~= "function" or type(GetValues) ~= "function" or type(SetValue) ~= "function" then
			return false
		end
		local function matches(F)
			local U = GetValues(F)
			return U[7] == Tool and type(U[6]) == "function" and (U[5] == nil or typeof(U[5]) == "Vector3") and typeof(U[1]) == "Instance" and U[1]:IsA("Mouse"), U
		end
		if Auto.CachedTool ~= Tool then
			Auto.CachedTool = Tool;
			Auto.Shoot = nil;
			Auto.Activation = nil
		end
		if not Auto.Shoot then
			for _, Connection in ipairs(getconnections(Tool.Activated)) do
				if type(Connection.Function) == "function" then
					for _, F in pairs(GetValues(Connection.Function)) do
						if type(F) == "function" and matches(F) then
							Auto.Shoot = F;
							Auto.Activation = Connection.Function;
							break
						end
					end
				end
				if Auto.Shoot then
					break
				end
			end
		end
		if not Auto.Shoot then
			return false
		end
		local Valid, Values = matches(Auto.Shoot)
		if not Valid then
			Auto.Shoot = nil;
			return false
		end
		local Activation = GetValues(Auto.Activation)
		if Activation[4] == Auto.Shoot and Activation[3] == true then
			return false, "cooldown"
		end
		local Previous = Values[5] Auto.Prepared = { Function = Auto.Shoot, Previous = Previous, Point = Point}
		SetValue(Auto.Shoot, 5, Point)
		return true
	end
	local function clearShot(Part, Tool, Character, AimPoint)
		if not Part or not Part.Parent or Tool.Parent ~= Character then
			return false
		end
		local Enemy = Players:GetPlayerFromCharacter(Part.Parent)
		if not Enemy or not valid(Enemy) then
			return false
		end
		local Root = Character:FindFirstChild("HumanoidRootPart")
		if not Root then
			return false
		end
		local Handle = Tool:FindFirstChild("Handle")
		if Tool.RequiresHandle and (not Handle or not Handle:IsA("BasePart")) then
			return false
		end
		return not workspace:Raycast(Root.Position, (AimPoint or Part.Position) - Root.Position, shotParams(Character, Part.Parent))
	end
	Connections[#Connections + 1] = Input.WindowFocused:Connect(function ()
		Focused = true
	end)
	Connections[#Connections + 1] = Input.WindowFocusReleased:Connect(function ()
		Focused = false;
		resetAuto();
		if Bridge.Owner == Owner then
			Bridge.Snapshot = nil
		end
	end)
	local function autoStep()
		local Now = os.clock()
		if Auto.Held then
			if Now >= (Auto.ReleaseAt or 0) then
				restoreShot();
				holsterCycle()
			end
			return
		end
		if Auto.MacroBusy then
			return
		end
		if not Auto.Mode or Window.Destroyed or not Focused or not inMatch() or GuiService.MenuIsOpen or Input:GetFocusedTextBox() or not Window.Closed then
			resetAuto();
			return
		end
		if Auto.Held or Now < Auto.NextShot or Now < Auto.NextScan then
			return
		end
		local Aggressive = Auto.Mode == "aggressive"
		Auto.NextScan = Now + (Aggressive and 0.03 or 0.10)
		local Character = Player.Character
		local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
		if not Humanoid or Humanoid.Health <= 0 then
			resetAuto();
			return
		end
		local Tool = firearm(Character)
		if not Tool and Auto.Equip then
			Tool = firearm(Player:FindFirstChildOfClass("Backpack"))
		end
		if not Tool then
			Auto.Target = nil;
			holsterCycle();
			return
		end
		if weaponCooling(Tool) then
			holsterCycle();
			return
		end
		local Part, AimPoint = findTarget(Tool, Auto.Part, true)
		if not Part then
			Auto.Target = nil;
			Auto.SeenAt = 0;
			holsterCycle();
			return
		end
		local Enemy = Players:GetPlayerFromCharacter(Part.Parent)
		if Auto.Target ~= Enemy then
			Auto.Target = Enemy;
			Auto.SeenAt = Now
		end
		if Tool.Parent ~= Character then
			if not Auto.Equip then
				return
			end
			Auto.CycleTool = Tool;
			Auto.CycleCharacter = Character
			Humanoid:EquipTool(Tool)
			if Tool.Parent == Character then
				Auto.ReadyAt = Now + (Aggressive and 0.08 or 0.18)
			end
			return
		end
		if Now < Auto.ReadyAt or not Tool.Enabled or not Aggressive and Now - (Auto.SeenAt or Now) < 0.18 then
			return
		end
		if Auto.Equip then
			Auto.CycleTool = Tool;
			Auto.CycleCharacter = Character
		end
		if not clearShot(Part, Tool, Character, AimPoint) then
			holsterCycle();
			return
		end
		local Ready, Reason = prepareShot(Tool, AimPoint)
		if not Ready then
			holsterCycle()
			if Reason ~= "cooldown" and Now >= Auto.NoticeAt then
				Auto.NoticeAt = Now + 15
				WindUI:Notify({ Title = "Auto Shot", Content = "No se pudo preparar el arma en este ejecutor.", Duration = 4})
			end
			return
		end
		if not clearShot(Part, Tool, Character, AimPoint) then
			restoreShot();
			holsterCycle();
			return
		end
		Auto.Held = Tool;
		Auto.ReleaseAt = Now + 0.10
		Auto.NextShot = Now + (Aggressive and 0.18 or 0.65)
		Tool:Deactivate();
		Tool:Activate()
	end
	local AutoBox = AimTab:Section({ Title = "Auto Shot", Box = true, Opened = true})
	local NormalToggle, AggressiveToggle
	local Updating = false
	local function selectMode(Mode, Value)
		if Updating then
			return
		end
		resetAuto()
		if Value then
			Auto.Mode = Mode;
			Updating = true
			if Mode == "normal" and AggressiveToggle then
				AggressiveToggle:Set(false)
			end
			if Mode == "aggressive" and NormalToggle then
				NormalToggle:Set(false)
			end
			Updating = false
		elseif Auto.Mode == Mode then
			Auto.Mode = nil
		end
	end
	NormalToggle = AutoBox:Toggle({ Title = "Auto Shot normal", Desc = "Le dispara a los enemigos.", Value = false, Callback = function (Value)
		selectMode("normal", Value)
	end,})
	AggressiveToggle = AutoBox:Toggle({ Title = "Auto Shot agresivo", Desc = "Le dispara a los enemigos mas rapido.", Value = false, Callback = function (Value)
		selectMode("aggressive", Value)
	end,})
	AutoBox:Toggle({ Title = "Auto Fire", Desc = "Usalo para el Auto Shot.", Value = false, Callback = function (Value)
		Auto.Equip = Value;
		resetAuto()
	end,})
	AutoBox:Dropdown({ Title = "Parte del disparo", Values = { "Cabeza", "Torso", "Cuerpo completo"}, Value = "Cuerpo completo", Multi = false, AllowNone = false, Callback = function (Value)
		if Value == "Cabeza" or Value == "Torso" or Value == "Cuerpo completo" then
			Auto.Part = Value;
			resetAuto()
		end
	end,})
	Connections[#Connections + 1] = game:GetService("RunService").Heartbeat:Connect(function ()
		local OK, Problem = pcall(autoStep)
		if not OK then
			resetAuto();
			Auto.NextScan = os.clock() + 1
			warn("JUXHUB PLUS Auto Shot: " .. tostring(Problem))
		end
	end)
	local MacroToggle, DirectedToggle
	local SwitchingMacro = false
	local function setMacroMode(Directed, Value)
		if SwitchingMacro then
			return
		end
		resetAuto()
		if Directed then
			Macro.Directed = Value
		else
			Macro.Enabled = Value
		end
		if Value then
			SwitchingMacro = true
			if Directed then
				Macro.Enabled = false
				if MacroToggle then
					MacroToggle:Set(false)
				end
			else
				Macro.Directed = false
				if DirectedToggle then
					DirectedToggle:Set(false)
				end
			end
			SwitchingMacro = false
		end
	end
	local MacroBox = AimTab:Section({ Title = "Macro", Box = true, Opened = true})
	MacroToggle = MacroBox:Toggle({ Title = "Macro", Desc = "Clic o toque para disparar.", Value = false, Callback = function (Value)
		setMacroMode(false, Value)
	end,})
	local DirectedBox = AimTab:Section({ Title = "Macro dirigida", Box = true, Opened = true})
	DirectedToggle = DirectedBox:Toggle({ Title = "Macro dirigida", Desc = "Clic o toque para disparar al enemigo.", Value = false, Callback = function (Value)
		setMacroMode(true, Value)
	end,})
	DirectedBox:Dropdown({ Title = "Parte del cuerpo", Values = { "Cabeza", "Torso", "Cuerpo completo"}, Value = "Cabeza", Multi = false, AllowNone = false, Callback = function (Value)
		if Value == "Cabeza" or Value == "Torso" or Value == "Cuerpo completo" then
			Macro.DirectedPart = Value;
			resetAuto()
		end
	end,})
	local function macroEnabled(Directed)
		return Directed and Macro.Directed or not Directed and Macro.Enabled
	end
	local function macroShot(ScreenPoint, Directed)
		if not macroEnabled(Directed) or Macro.Busy or Auto.Held or Window.Destroyed or not Window.Closed or not Focused or not inMatch() or GuiService.MenuIsOpen or Input:GetFocusedTextBox() then
			return
		end
		Macro.Token = Macro.Token + 1
		local Token = Macro.Token
		Macro.Busy = true;
		Auto.MacroBusy = true
		task.spawn(function ()
			local OK, Problem = pcall(function ()
				local Character = Player.Character
				local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
				local Camera = workspace.CurrentCamera
				if not Humanoid or Humanoid.Health <= 0 or not Camera then
					return
				end
				local Tool = firearm(Character) or firearm(Player:FindFirstChildOfClass("Backpack"))
				if not Tool or not Tool.Enabled or weaponCooling(Tool) then
					return
				end
				local Part, AimPoint
				if Directed then
					Part, AimPoint = findTarget(Tool, Macro.DirectedPart, true)
				end
				Auto.CycleTool = Tool;
				Auto.CycleCharacter = Character
				if Tool.Parent ~= Character then
					Humanoid:EquipTool(Tool)
				end
				local Deadline = os.clock() + 0.15
				while Tool.Parent ~= Character and os.clock() < Deadline do
					if Token ~= Macro.Token or Window.Destroyed or not macroEnabled(Directed) then
						return
					end
					game:GetService("RunService").Heartbeat:Wait()
				end
				if Token ~= Macro.Token or Window.Destroyed or not macroEnabled(Directed) or Tool.Parent ~= Character or Player.Character ~= Character or Humanoid.Health <= 0 or not Focused or not inMatch() or GuiService.MenuIsOpen or Input:GetFocusedTextBox() or not Window.Closed then
					return
				end
				if Directed then
					Part, AimPoint = findTarget(Tool, Macro.DirectedPart, true)
				elseif Enabled then
					Part, AimPoint = findTarget(Tool, PartMode, true)
				end
				if Part then
					if not clearShot(Part, Tool, Character, AimPoint) then
						return
					end
				else
					local Ray = Camera:ScreenPointToRay(ScreenPoint.X, ScreenPoint.Y)
					local Hit = workspace:Raycast(Ray.Origin, Ray.Direction * 10000, shotParams(Character))
					AimPoint = Hit and Hit.Position or Ray.Origin + Ray.Direction * 10000
				end
				local Ready = prepareShot(Tool, AimPoint)
				if not Ready then
					return
				end
				if Part and not clearShot(Part, Tool, Character, AimPoint) then
					return
				end
				Auto.Held = Tool;
				Auto.ReleaseAt = os.clock() + 0.10
				Auto.NextShot = os.clock() + 0.10
				Tool:Deactivate();
				Tool:Activate()
			end)
			if Token == Macro.Token then
				Macro.Busy = false;
				Auto.MacroBusy = false
				if not Auto.Held then
					restoreShot();
					holsterCycle()
				end
			end
			if not OK then
				warn("JUXHUB PLUS Macro: " .. tostring(Problem))
			end
		end)
	end
	Connections[#Connections + 1] = Input.InputBegan:Connect(function (Event, Processed)
		if not Processed and Event.UserInputType == Enum.UserInputType.MouseButton1 then
			macroShot(Vector2.new(Event.Position.X, Event.Position.Y), Macro.Directed)
		end
	end)
	Connections[#Connections + 1] = Input.TouchTapInWorld:Connect(function (Position, Processed)
		if not Processed then
			macroShot(Position, Macro.Directed)
		end
	end)
	local Elapsed = 0
	Connections[#Connections + 1] = game:GetService("RunService").Heartbeat:Connect(function (Delta)
		if not Enabled or Window.Destroyed then
			return
		end
		Elapsed = Elapsed + Delta
		if Elapsed < 0.05 then
			return
		end
		Elapsed = 0;
		Target = findTarget();
		updateSnapshot()
	end)
	Connections[#Connections + 1] = Player.CharacterRemoving:Connect(function ()
		Target = nil;
		if Bridge.Owner == Owner then
			Bridge.Snapshot = nil
		end;
		resetAuto();
		Auto.CachedTool = nil;
		Auto.Shoot = nil;
		Auto.Activation = nil
	end)
	CleanupTasks[#CleanupTasks + 1] = function ()
		Auto.Mode = nil;
		resetAuto()
		deactivate()
		for _, Connection in ipairs(Connections) do
			Connection:Disconnect()
		end
		table.clear(Connections)
		if _G.JUXHUB_PLUS_Window == Window then
			_G.JUXHUB_PLUS_Window = nil
		end
	end
end do
	local ESP = { Enabled = false, Names = false, Color = Color3.fromRGB(255, 75, 75)}
	local Records = {}
	local Folder = Instance.new("Folder")
	Folder.Name = "JUXHUB_PLUS_ESP";
	Folder.Parent = workspace
	local ESPTab = Window:Tab({ Title = "ESP", Icon = "eye"})
	local ESPBox = ESPTab:Section({ Title = "ESP", Box = true, Opened = true})
	local function removeRecord(Other)
		local Record = Records[Other]
		if not Record then
			return
		end
		Record.Aura:Destroy();
		Record.NameTag:Destroy()
		Records[Other] = nil
	end
	local function clearESP()
		for Other in pairs(Records) do
			removeRecord(Other)
		end
	end
	local function createRecord(Other, Character)
		local Aura = Instance.new("Highlight")
		Aura.Name = "JUXAura";
		Aura.Adornee = Character
		Aura.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		Aura.FillTransparency = 0.15;
		Aura.OutlineTransparency = 0
		Aura.Enabled = false;
		Aura.Parent = Folder
		local NameTag = Instance.new("BillboardGui")
		NameTag.Name = "JUXName";
		NameTag.AlwaysOnTop = true
		NameTag.Size = UDim2.fromOffset(240, 25)
		NameTag.StudsOffsetWorldSpace = Vector3.new(0, 1.7, 0)
		NameTag.Enabled = false;
		NameTag.Parent = Folder
		local Label = Instance.new("TextLabel")
		Label.Size = UDim2.fromScale(1, 1);
		Label.BackgroundTransparency = 1
		Label.Font = Enum.Font.GothamBold;
		Label.TextSize = 15
		Label.TextStrokeColor3 = Color3.new(0, 0, 0);
		Label.TextStrokeTransparency = 0.25
		Label.Text = Other.Name;
		Label.Parent = NameTag
		local Record = { Character = Character, Aura = Aura, NameTag = NameTag, Label = Label}
		Records[Other] = Record
		return Record
	end
	local function stepESP()
		if not ESP.Enabled or Window.Destroyed then
			return
		end
		if not Folder or Folder.Parent ~= workspace then
			clearESP()
			if Folder then
				Folder:Destroy()
			end
			Folder = Instance.new("Folder")
			Folder.Name = "JUXHUB_PLUS_ESP";
			Folder.Parent = workspace
		end
		for Other, Record in pairs(Records) do
			if Other.Parent ~= Players or Other.Character ~= Record.Character or not IsEnemyForESP(Other) or Record.Aura.Parent ~= Folder or Record.NameTag.Parent ~= Folder or Record.Label.Parent ~= Record.NameTag then
				removeRecord(Other)
			end
		end
		for _, Other in ipairs(Players:GetPlayers()) do
			if Other ~= Player and IsEnemyForESP(Other) then
				local Character = Other.Character
				local Head = Character and (Character:FindFirstChild("Head") or Character:FindFirstChild("HumanoidRootPart"))
				if Head then
					local Record = Records[Other] or createRecord(Other, Character)
					Record.Aura.FillColor = ESP.Color;
					Record.Aura.OutlineColor = ESP.Color:Lerp(Color3.new(1, 1, 1), 0.6);
					Record.Aura.Enabled = true
					Record.NameTag.Adornee = Head;
					Record.NameTag.Enabled = ESP.Names
					Record.Label.Text = Other.Name;
					Record.Label.TextColor3 = ESP.Color
				end
			end
		end
	end
	local ESPToggle
	ESPToggle = ESPBox:Toggle({ Title = "ESP", Value = false, Callback = function (Value)
		ESP.Enabled = Value;
		if not Value then
			clearESP()
		end
	end,})
	ESPBox:Toggle({ Title = "Nombre", Value = false, Callback = function (Value)
		ESP.Names = Value
	end})
	ESPBox:Colorpicker({ Title = "Paleta de colores", Default = ESP.Color, Callback = function (Color)
		if typeof(Color) == "Color3" then
			ESP.Color = Color
		end
	end,}) do
		local Hitbox = { Enabled = false, Size = 25, Color = Color3.fromRGB(255, 75, 75)}
		local Boxes = {}
		local Corners = { Vector3.new(-0.5, -0.5, -0.5), Vector3.new(0.5, -0.5, -0.5), Vector3.new(0.5, 0.5, -0.5), Vector3.new(-0.5, 0.5, -0.5), Vector3.new(-0.5, -0.5, 0.5), Vector3.new(0.5, -0.5, 0.5), Vector3.new(0.5, 0.5, 0.5), Vector3.new(-0.5, 0.5, 0.5),}
		local EdgePairs = { { 1, 2}, { 2, 3}, { 3, 4}, { 4, 1}, { 5, 6}, { 6, 7}, { 7, 8}, { 8, 5}, { 1, 5}, { 2, 6}, { 3, 7}, { 4, 8}}
		local function removeHitbox(Other)
			local Record = Boxes[Other]
			if Record then
				Record.Box:Destroy();
				Boxes[Other] = nil
			end
		end
		local function clearHitboxes()
			for Other in pairs(Boxes) do
				removeHitbox(Other)
			end
		end
		local function applyHitbox(Record)
			local Scale = 1 + (math.clamp(Hitbox.Size, 0, 400) / 100) * 4
			local Size = 2.5 * Scale
			Record.Box.Size = Vector3.new(Size, Size, Size)
			Record.Box.Color = Hitbox.Color
			Record.Box.Transparency = 1
			Record.Fill.Color3 = Hitbox.Color
			Record.Fill.Size = Record.Box.Size
			Record.Edges.Scale = Record.Box.Size
			if Record.EdgeColor ~= Hitbox.Color then
				Record.Edges:Clear()
				Record.Edges.Color3 = Hitbox.Color
				for _, Pair in ipairs(EdgePairs) do
					Record.Edges:AddLine(Corners[Pair[1]], Corners[Pair[2]])
				end
				Record.EdgeColor = Hitbox.Color
			end
		end
		local function createHitbox(Other, Character, Root)
			local Box = Instance.new("Part")
			Box.Name = "PatataHitbox";
			Box.CFrame = Root.CFrame
			Box.Transparency = 1;
			Box.Material = Enum.Material.ForceField
			Box.CanCollide = false;
			Box.CanTouch = false;
			Box.CanQuery = true
			Box.Massless = true;
			Box.Anchored = false
			local Fill = Instance.new("BoxHandleAdornment")
			Fill.Name = "JUXHitboxFill";
			Fill.Adornee = Box
			Fill.AlwaysOnTop = true;
			Fill.ZIndex = 1;
			Fill.Transparency = 0.75
			Fill.Parent = Box
			local Edges = Instance.new("WireframeHandleAdornment")
			Edges.Name = "JUXHitboxEdges";
			Edges.Adornee = Box
			Edges.AlwaysOnTop = true;
			Edges.ZIndex = 2;
			Edges.Thickness = 2;
			Edges.Transparency = 0
			Edges.Parent = Box
			local Weld = Instance.new("WeldConstraint")
			Weld.Part0 = Root;
			Weld.Part1 = Box;
			Weld.Parent = Box
			local Record = { Player = Other, Character = Character, Root = Root, Box = Box, Fill = Fill, Edges = Edges, Weld = Weld}
			applyHitbox(Record)
			Box.Parent = Character
			Boxes[Other] = Record
			return Record
		end
		local function syncHitboxes()
			if not Hitbox.Enabled or Hitbox.Size <= 0 or Window.Destroyed then
				clearHitboxes();
				return
			end
			for Other, Record in pairs(Boxes) do
				local Humanoid = Record.Character:FindFirstChildOfClass("Humanoid")
				if Other.Parent ~= Players or Other.Character ~= Record.Character or IsAllyForHitbox(Other) or not Humanoid or Humanoid.Health <= 0 or Record.Character.Parent == nil or Record.Root.Parent ~= Record.Character or Record.Box.Parent ~= Record.Character or Record.Fill.Parent ~= Record.Box or Record.Edges.Parent ~= Record.Box or Record.Weld.Parent ~= Record.Box then
					removeHitbox(Other)
				end
			end
			for _, Other in ipairs(Players:GetPlayers()) do
				if Other ~= Player and not IsAllyForHitbox(Other) then
					local Character = Other.Character
					local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
					local Root = Character and Character:FindFirstChild("HumanoidRootPart")
					if Character and Character.Parent and Humanoid and Humanoid.Health > 0 and Root and Root:IsA("BasePart") then
						local Record = Boxes[Other] or createHitbox(Other, Character, Root)
						applyHitbox(Record)
					end
				end
			end
		end
		local HitboxBox = ESPTab:Section({ Title = "Hitbox Expand", Box = true, Opened = true})
		HitboxBox:Toggle({ Title = "Hitbox Expand", Value = false, Callback = function (Value)
			Hitbox.Enabled = Value;
			if Value then
				syncHitboxes()
			else
				clearHitboxes()
			end
		end,})
		HitboxBox:Slider({ Title = "TamaÃ±o", Value = { Min = 0, Max = 400, Default = 25}, Step = 1, Callback = function (Value)
			Hitbox.Size = math.clamp(Value, 0, 400);
			syncHitboxes()
		end,})
		HitboxBox:Colorpicker({ Title = "Paleta de colores", Default = Hitbox.Color, Callback = function (Color)
			if typeof(Color) == "Color3" then
				Hitbox.Color = Color;
				for _, Record in pairs(Boxes) do
					applyHitbox(Record)
				end
			end
		end,})
		local Elapsed, LastError = 0, -5
		local Update = game:GetService("RunService").Heartbeat:Connect(function (Delta)
			if not Hitbox.Enabled then
				return
			end
			Elapsed = Elapsed + Delta;
			if Elapsed < 0.15 then
				return
			end;
			Elapsed = 0
			local OK, Problem = pcall(syncHitboxes)
			if not OK then
				clearHitboxes()
				if os.clock() - LastError >= 5 then
					LastError = os.clock();
					warn("JUXHUB PLUS Hitbox: " .. tostring(Problem))
				end
			end
		end)
		local Leave = Players.PlayerRemoving:Connect(removeHitbox)
		CleanupTasks[#CleanupTasks + 1] = function ()
			Hitbox.Enabled = false;
			Update:Disconnect();
			Leave:Disconnect();
			clearHitboxes()
		end
	end
	ESPTab:Paragraph({ Title = "nota:", Desc = "la hitbox expand si la pones hasta el maximo puede ser que no funcione.",})
	local Elapsed = 0
	local LastErrorAt = -5
	local UpdateConnection = game:GetService("RunService").Heartbeat:Connect(function (Delta)
		if not ESP.Enabled then
			return
		end
		Elapsed = Elapsed + Delta;
		if Elapsed < 0.1 then
			return
		end;
		Elapsed = 0
		local OK, Problem = pcall(stepESP)
		if not OK then
			clearESP()
			if os.clock() - LastErrorAt >= 5 then
				LastErrorAt = os.clock()
				warn("JUXHUB PLUS ESP: " .. tostring(Problem))
			end
		end
	end)
	local LeaveConnection = Players.PlayerRemoving:Connect(removeRecord)
	local RespawnConnection = Player.CharacterAdded:Connect(clearESP)
	CleanupTasks[#CleanupTasks + 1] = function ()
		ESP.Enabled = false;
		UpdateConnection:Disconnect();
		LeaveConnection:Disconnect();
		RespawnConnection:Disconnect()
		clearESP();
		Folder:Destroy()
	end
end do
	local Lighting = game:GetService("Lighting")
	local Run = game:GetService("RunService")
	local ContentProvider = game:GetService("ContentProvider")
	local Settings = { SkyEnabled = false, SkyName = "hamsters", Mode = "Off"}
	local Skies = { ["hamsters"] = "138450950444147", ["dejame dormir"] = "83006716272341", ["gta6"] = "89744550275162", ["ricky"] = "124256916533793", ["fuck"] = "93322358224563", ["paz"] = "105331673511191", ["agujero blanco"] = "94192790324690",}
	local Choices = { "hamsters", "dejame dormir", "gta6", "ricky", "fuck", "paz", "agujero blanco"}
	local Faces = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp"}
	local GrayPNG = "PNG\r\n\026\n\000\000\000\rIHDR\000\000\000\002\000\000\000\002\008\002\000\000\000ýÔs\000\000\000\014IDATxcX\n\006\012\016\n\00062\007½¸Ì\000\000\000\000IEND®B`"
	local GrayImage
	local Active = false
	local Generation = 0
	local Created
	local SavedSky = {}
	local function grayAsset()
		if GrayImage then
			return GrayImage
		end
		local Import = type(getcustomasset) == "function" and getcustomasset or getsynasset
		if type(writefile) ~= "function" or type(Import) ~= "function" then
			return nil
		end
		local OK, Result = pcall(function ()
			local Path = "JUXHUB_PLUS/gray.png"
			if type(makefolder) == "function" then
				pcall(makefolder, "JUXHUB_PLUS")
			end
			writefile(Path, GrayPNG)
			return Import(Path)
		end)
		if OK then
			GrayImage = Result
		end
		return GrayImage
	end
	local function keepOriginal(Object)
		if Object ~= Created and (Object:IsA("Sky") or Object:IsA("Atmosphere")) then
			if not SavedSky[Object] then
				SavedSky[Object] = Object.Parent
			end
			Object.Parent = nil
		end
	end
	local function restoreSky()
		Active = false;
		Generation = Generation + 1
		local Old = Created;
		Created = nil
		if Old then
			Old:Destroy()
		end
		for Object, Parent in pairs(SavedSky) do
			if Object.Parent == nil then
				pcall(function ()
					Object.Parent = Parent
				end)
			end
		end
		table.clear(SavedSky)
	end
	local function refreshSky()
		if Window.Destroyed then
			return
		end
		local Image
		if Settings.Mode == "Performance" then
			Image = grayAsset()
			if not Image then
				restoreSky()
				WindUI:Notify({ Title = "Rendimiento", Content = "No se pudo crear el cielo gris.", Duration = 4})
				return
			end
		elseif Settings.SkyEnabled then
			Image = "rbxthumb://type=Asset&id=" .. Skies[Settings.SkyName] .. "&w=420&h=420"
		else
			restoreSky();
			return
		end
		Generation = Generation + 1
		local Ticket = Generation
		Active = true
		for _, Object in ipairs(Lighting:GetChildren()) do
			keepOriginal(Object)
		end
		if not Created or Created.Parent ~= Lighting then
			Created = Instance.new("Sky")
			Created.Name = "JUXHUB_PLUS_Sky";
			Created.CelestialBodiesShown = false;
			Created.StarCount = 0
			Created.SunAngularSize = 0;
			Created.MoonAngularSize = 0;
			Created.Parent = Lighting
		end
		local Sky = Created
		for _, Face in ipairs(Faces) do
			Sky[Face] = Image
		end
		task.spawn(function ()
			local OK = pcall(function ()
				ContentProvider:PreloadAsync({ Sky})
			end)
			if not Active or Window.Destroyed or Ticket ~= Generation or Created ~= Sky then
				return
			end
			local Checked, Status = pcall(function ()
				return ContentProvider:GetAssetFetchStatus(Image)
			end)
			if not OK or Checked and (Status == Enum.AssetFetchStatus.Failure or Status == Enum.AssetFetchStatus.TimedOut) then
				restoreSky()
				WindUI:Notify({ Title = "Cielos", Content = "No se pudo cargar ese cielo.", Duration = 4})
			end
		end)
	end
	local SavedProperties = setmetatable({}, { __mode = "k"})
	local Stashed = {}
	local Queue = { Items = {}, Head = 1, Tail = 0}
	local function enqueue(Object)
		if Settings.Mode == "Off" then
			return
		end
		Queue.Tail = Queue.Tail + 1;
		Queue.Items[Queue.Tail] = Object
	end
	local function change(Object, Key, Value)
		local OK, Original = pcall(function ()
			return Object[Key]
		end)
		if not OK or Original == Value then
			return
		end
		local Properties = SavedProperties[Object]
		if not Properties then
			Properties = {};
			SavedProperties[Object] = Properties
		end
		if Properties[Key] == nil then
			Properties[Key] = Original
		end
		pcall(function ()
			Object[Key] = Value
		end)
	end
	local function restoreGraphics()
		Queue = { Items = {}, Head = 1, Tail = 0}
		for Object, Properties in pairs(SavedProperties) do
			for Key, Value in pairs(Properties) do
				pcall(function ()
					Object[Key] = Value
				end)
			end
		end
		table.clear(SavedProperties)
		for Object, Parent in pairs(Stashed) do
			if Object.Parent == nil then
				pcall(function ()
					Object.Parent = Parent
				end)
			end
		end
		table.clear(Stashed)
	end
	local function protectedObject(Object)
		local Node = Object
		while Node and Node ~= workspace and Node ~= Lighting and Node ~= game do
			if Node.Name == "JUXHUB_PLUS_ESP" then
				return true
			end
			if Node:IsA("Model") and Node:FindFirstChildOfClass("Humanoid") then
				return true
			end
			Node = Node.Parent
		end
		return false
	end
	local function applyGraphics(Object)
		if Settings.Mode == "Off" or not Object.Parent or protectedObject(Object) then
			return
		end
		if Object:IsA("Decal") or Object:IsA("Texture") then
			change(Object, "Transparency", 1)
		elseif Object:IsA("SurfaceAppearance") then
			if not Stashed[Object] then
				Stashed[Object] = Object.Parent
			end
			Object.Parent = nil
		elseif Object:IsA("MeshPart") then
			change(Object, "TextureID", "")
		elseif Object:IsA("SpecialMesh") then
			change(Object, "TextureId", "")
		end
		if Object:IsA("BasePart") and not Object:IsA("Terrain") then
			change(Object, "Material", Enum.Material.SmoothPlastic)
			change(Object, "MaterialVariant", "")
		end
		if Settings.Mode ~= "Performance" then
			return
		end
		if Object:IsA("Terrain") then
			change(Object, "Decoration", false);
			change(Object, "WaterWaveSize", 0)
			change(Object, "WaterWaveSpeed", 0);
			change(Object, "WaterReflectance", 0)
		elseif Object:IsA("BasePart") then
			change(Object, "Reflectance", 0)
			change(Object, "CastShadow", false)
		elseif Object:IsA("ParticleEmitter") or Object:IsA("Trail") or Object:IsA("Beam") or Object:IsA("Fire") or Object:IsA("Smoke") or Object:IsA("Sparkles") or Object:IsA("Light") or Object:IsA("PostEffect") then
			change(Object, "Enabled", false)
		end
	end
	local function applyMode()
		restoreGraphics()
		if Settings.Mode ~= "Off" then
			if Settings.Mode == "Performance" then
				change(Lighting, "GlobalShadows", false)
				change(Lighting, "EnvironmentDiffuseScale", 0)
				change(Lighting, "EnvironmentSpecularScale", 0)
			end
			for _, Object in ipairs(workspace:GetDescendants()) do
				enqueue(Object)
			end
			for _, Object in ipairs(Lighting:GetDescendants()) do
				enqueue(Object)
			end
		end
		refreshSky()
	end
	local ShaderTab = Window:Tab({ Title = "Shaders", Icon = "sun"})
	local SkyBox = ShaderTab:Section({ Title = "Cielos", Box = true, Opened = true})
	SkyBox:Toggle({ Title = "Cielos", Value = false, Callback = function (Value)
		Settings.SkyEnabled = Value;
		refreshSky()
	end,})
	SkyBox:Dropdown({ Title = "Elegir cielo", Values = Choices, Value = "hamsters", Multi = false, AllowNone = false, Callback = function (Value)
		if Skies[Value] then
			Settings.SkyName = Value;
			if Settings.SkyEnabled then
				refreshSky()
			end
		end
	end,})
	local GraphicsBox = ShaderTab:Section({ Title = "Rendimiento", Box = true, Opened = true})
	local BoostToggle, PerformanceToggle
	local Updating = false
	local function setMode(Mode, Value)
		if Updating then
			return
		end
		if Value then
			Settings.Mode = Mode;
			Updating = true
			if Mode == "Boost" and PerformanceToggle then
				PerformanceToggle:Set(false)
			end
			if Mode == "Performance" and BoostToggle then
				BoostToggle:Set(false)
			end
			Updating = false
		elseif Settings.Mode == Mode then
			Settings.Mode = "Off"
		else
			return
		end
		applyMode()
	end
	BoostToggle = GraphicsBox:Toggle({ Title = "FPS Booster", Desc = "Quita las texturas del mapa.", Value = false, Callback = function (Value)
		setMode("Boost", Value)
	end,})
	PerformanceToggle = GraphicsBox:Toggle({ Title = "Rendimiento", Desc = "Mas limpieza visual y cielo gris.", Value = false, Callback = function (Value)
		setMode("Performance", Value)
	end,})
	local WorldAdded = workspace.DescendantAdded:Connect(enqueue)
	local LightAdded = Lighting.DescendantAdded:Connect(enqueue)
	local Update = Run.Heartbeat:Connect(function ()
		if Settings.Mode == "Off" or Window.Destroyed then
			return
		end
		local Budget = 200
		while Budget > 0 and Queue.Head <= Queue.Tail do
			local Object = Queue.Items[Queue.Head] Queue.Items[Queue.Head] = nil;
			Queue.Head = Queue.Head + 1;
			Budget = Budget - 1
			if Object then
				pcall(applyGraphics, Object)
			end
		end
		if Queue.Head > Queue.Tail then
			Queue = { Items = {}, Head = 1, Tail = 0}
		end
	end)
	local Added = Lighting.ChildAdded:Connect(function (Object)
		if Active and Object ~= Created and (Object:IsA("Sky") or Object:IsA("Atmosphere")) then
			keepOriginal(Object)
		end
	end)
	local Removed = Lighting.ChildRemoved:Connect(function (Object)
		if Active and Object == Created then
			Created = nil
			task.defer(function ()
				if Active and not Window.Destroyed then
					refreshSky()
				end
			end)
		end
	end)
	CleanupTasks[#CleanupTasks + 1] = function ()
		WorldAdded:Disconnect();
		LightAdded:Disconnect();
		Update:Disconnect();
		Added:Disconnect();
		Removed:Disconnect()
		Settings.Mode = "Off";
		Settings.SkyEnabled = false;
		restoreGraphics();
		restoreSky()
	end
end do
	local Input = game:GetService("UserInputService")
	local Run = game:GetService("RunService")
	local ButtonsTab = Window:Tab({ Title = "Botones", Icon = "hand"})
	local general = ButtonsTab:Section({ Title = "Controles", Box = true, Opened = true})
	local box = ButtonsTab:Section({ Title = "Botones flotantes", Box = true, Opened = true})
	local dead, anchored, buttonsEnabled = false, false, false
	local oldAnchor = Preferences.Values["Botones/Botones flotantes/Toggle/Anclar botones"]
	if Preferences.Values["Botones/Controles/Toggle/Anclar botones"] == nil and oldAnchor then
		Preferences.Values["Botones/Controles/Toggle/Anclar botones"] = oldAnchor
	end
	local connections, records = {}, {}
	local pointer = nil
	local lastAutoMode = "normal"
	local function bind(signal, callback)
		local connection = signal:Connect(callback)
		connections[#connections + 1] = connection
	end
	local function findControl(key)
		for _, entry in ipairs(Preferences.Entries) do
			if entry.Key == key then
				return entry.Widget
			end
		end
		return nil
	end
	local targets = { { Id = "SilentAim", Title = "Silent Aim", Control = findControl("Aimbot/Silent Aim/Toggle/Silent Aim")}, { Id = "AutoShot", Title = "Auto Shot", Normal = findControl("Aimbot/Auto Shot/Toggle/Auto Shot normal"), Aggressive = findControl("Aimbot/Auto Shot/Toggle/Auto Shot agresivo")}, { Id = "Macro", Title = "Macro", Control = findControl("Aimbot/Macro/Toggle/Macro")}, { Id = "DirectedMacro", Title = "Macro dirigida", Control = findControl("Aimbot/Macro dirigida/Toggle/Macro dirigida")}, { Id = "Hitbox", Title = "Hitbox Expand", Control = findControl("ESP/Hitbox Expand/Toggle/Hitbox Expand")}, { Id = "Fly", Title = "Fly", ControlKey = "Juego/Movimiento/Toggle/Fly"}, { Id = "Speed", Title = "Speed", ControlKey = "Juego/Movimiento/Toggle/Speed"}, { Id = "Invisible", Title = "Invisibilidad", ControlKey = "Juego/Movimiento/Toggle/Invisibilidad"}, { Id = "Noclip", Title = "Noclip", ControlKey = "Juego/Movimiento/Toggle/Noclip"}, { Id = "KillTP", Title = "Kill TP", ControlKey = "Kill TP/Kill TP/Toggle/Kill all"},}
	local function active(target)
		if not target.Control and target.ControlKey then
			target.Control = findControl(target.ControlKey)
		end
		if target.Id == "AutoShot" then
			if target.Aggressive and target.Aggressive.Value then
				lastAutoMode = "aggressive";
				return true
			end
			if target.Normal and target.Normal.Value then
				lastAutoMode = "normal";
				return true
			end
			return false
		end
		return target.Control and target.Control.Value == true
	end
	local function flip(target)
		if dead then
			return
		end
		if target.Id == "AutoShot" then
			if active(target) then
				if target.Normal then
					target.Normal:Set(false)
				end
				if target.Aggressive then
					target.Aggressive:Set(false)
				end
			else
				local control = lastAutoMode == "aggressive" and target.Aggressive or target.Normal
				if control then
					control:Set(true)
				end
			end
		else
			local on = active(target)
			if target.Control then
				target.Control:Set(not on)
			end
		end
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "JUXHUBFloatingButtons";
	gui.ResetOnSpawn = false;
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 23000;
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = Player:WaitForChild("PlayerGui")
	local root = Instance.new("Frame")
	root.Name = "Buttons";
	root.Size = UDim2.fromScale(1, 1);
	root.BackgroundTransparency = 1
	root.Active = false;
	root.Visible = false;
	root.Parent = gui
	local function bounds(record)
		local size = root.AbsoluteSize
		if size.X <= 0 or size.Y <= 0 then
			local camera = workspace.CurrentCamera
			size = camera and camera.ViewportSize or Vector2.new(1280, 720)
		end
		return math.max(0, size.X - record.Button.Size.X.Offset), math.max(0, size.Y - record.Button.Size.Y.Offset)
	end
	local function place(record)
		local width, height = bounds(record)
		if not record.Custom then
			local screenHeight = height + 38
			local rows = math.max(1, math.floor((screenHeight - 8) / 46))
			local column = math.floor((record.Index - 1) / rows)
			local row = (record.Index - 1) % rows
			local used = math.min(#targets, rows)
			local stackHeight = used * 38 + (used - 1) * 8
			local top = math.clamp(screenHeight * 0.24, 8, math.max(8, screenHeight - stackHeight - 8))
			record.X = width > 0 and math.clamp((10 + column * 140) / width, 0, 1) or 0
			record.Y = height > 0 and math.clamp((top + row * 46) / height, 0, 1) or 0
		end
		record.Button.Position = UDim2.fromOffset(record.X * width, record.Y * height)
	end
	local function savePosition(record)
		if not Preferences.Ready or Preferences.Closed then
			return
		end
		Preferences.Values["Botones/Posiciones/" .. record.Id] = { Type = "FloatingPosition", X = record.X, Y = record.Y}
		Preferences:changed()
	end
	local function finishDrag()
		if not pointer then
			return
		end
		local current = pointer;
		pointer = nil
		if current.Moved then
			current.Record.SuppressUntil = os.clock() + 0.2
			savePosition(current.Record)
		end
	end
	local function paint(record)
		local on = active(record.Target)
		if record.On == on then
			return
		end
		record.On = on
		record.Border.Color = on and Gold or Color3.fromRGB(95, 78, 37)
		record.Border.Transparency = on and 0.05 or 0.4
		record.Label.TextColor3 = on and Color3.new(1, 1, 1) or Color3.fromRGB(180, 180, 185)
		record.Dot.BackgroundColor3 = on and Color3.fromRGB(80, 220, 125) or Color3.fromRGB(85, 85, 90)
		record.Button.BackgroundColor3 = on and Color3.fromRGB(35, 30, 16) or Color3.fromRGB(15, 15, 18)
	end
	general:Toggle({ Title = "Activar botones", Value = false, Callback = function (value)
		if dead then
			return
		end
		if not value then
			finishDrag()
		end
		buttonsEnabled = value == true
		root.Visible = buttonsEnabled
	end})
	general:Toggle({ Title = "Anclar botones", Value = false, Callback = function (value)
		if dead then
			return
		end
		if value then
			finishDrag()
		end
		anchored = value == true
	end})
	for index, target in ipairs(targets) do
		local button = Instance.new("TextButton")
		button.Name = target.Id;
		button.Size = UDim2.fromOffset(132, 38)
		button.Text = "";
		button.Active = true;
		button.AutoButtonColor = false;
		button.Visible = false
		button.BackgroundColor3 = Color3.fromRGB(15, 15, 18);
		button.BorderSizePixel = 0;
		button.Parent = root
		local corner = Instance.new("UICorner");
		corner.CornerRadius = UDim.new(0, 11);
		corner.Parent = button
		local border = Instance.new("UIStroke");
		border.Thickness = 1.5;
		border.Parent = button
		local label = Instance.new("TextLabel")
		label.Name = "Title";
		label.BackgroundTransparency = 1;
		label.Text = target.Title
		label.Font = Enum.Font.GothamBold;
		label.TextSize = 12;
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Position = UDim2.fromOffset(11, 0);
		label.Size = UDim2.new(1, -35, 1, 0);
		label.Parent = button
		local dot = Instance.new("Frame");
		dot.Name = "State";
		dot.Size = UDim2.fromOffset(8, 8)
		dot.AnchorPoint = Vector2.new(1, 0.5);
		dot.Position = UDim2.new(1, -11, 0.5, 0);
		dot.BorderSizePixel = 0;
		dot.Parent = button
		local round = Instance.new("UICorner");
		round.CornerRadius = UDim.new(1, 0);
		round.Parent = dot
		local record = { Id = target.Id, Target = target, Button = button, Label = label, Border = border, Dot = dot, X = 0.025, Y = 0.24 + (index - 1) * 0.085, SuppressUntil = 0, Index = index, Custom = false}
		local position = Preferences.Values["Botones/Posiciones/" .. target.Id]
		if type(position) == "table" and position.Type == "FloatingPosition" and type(position.X) == "number" and position.X == position.X and math.abs(position.X) < math.huge and type(position.Y) == "number" and position.Y == position.Y and math.abs(position.Y) < math.huge then
			record.X = math.clamp(position.X, 0, 1);
			record.Y = math.clamp(position.Y, 0, 1);
			record.Custom = true
		end
		records[#records + 1] = record
		place(record);
		paint(record)
		bind(button.InputBegan, function (event)
			if dead or not buttonsEnabled or anchored or pointer or not button.Visible then
				return
			end
			if event.UserInputType ~= Enum.UserInputType.MouseButton1 and event.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			pointer = { Record = record, Input = event, Start = Vector2.new(event.Position.X, event.Position.Y), Origin = Vector2.new(button.Position.X.Offset, button.Position.Y.Offset), Moved = false}
		end)
		bind(button.Activated, function ()
			if dead or not buttonsEnabled or (pointer and pointer.Record == record and pointer.Moved) or os.clock() < record.SuppressUntil then
				return
			end
			flip(target)
			for _, other in ipairs(records) do
				paint(other)
			end
		end)
		box:Toggle({ Title = target.Title, Value = false, Callback = function (value)
			if dead then
				return
			end
			if pointer and pointer.Record == record and not value then
				finishDrag()
			end
			button.Visible = value == true
			if value then
				place(record);
				paint(record)
			end
		end})
	end
	bind(Input.InputChanged, function (event)
		local current = pointer
		if not current or anchored or dead then
			return
		end
		local touch = current.Input.UserInputType == Enum.UserInputType.Touch
		if (touch and event ~= current.Input) or (not touch and event.UserInputType ~= Enum.UserInputType.MouseMovement) then
			return
		end
		local delta = Vector2.new(event.Position.X, event.Position.Y) - current.Start
		if not current.Moved and delta.Magnitude < 8 then
			return
		end
		current.Moved = true
		current.Record.Custom = true
		local width, height = bounds(current.Record)
		local x = math.clamp(current.Origin.X + delta.X, 0, width)
		local y = math.clamp(current.Origin.Y + delta.Y, 0, height)
		current.Record.X = width > 0 and x / width or 0;
		current.Record.Y = height > 0 and y / height or 0
		place(current.Record)
		savePosition(current.Record)
	end)
	bind(Input.InputEnded, function (event)
		if not pointer then
			return
		end
		if event == pointer.Input or (pointer.Input.UserInputType == Enum.UserInputType.MouseButton1 and event.UserInputType == Enum.UserInputType.MouseButton1) then
			finishDrag()
		end
	end)
	bind(Input.WindowFocusReleased, finishDrag)
	bind(root:GetPropertyChangedSignal("AbsoluteSize"), function ()
		finishDrag()
		for _, record in ipairs(records) do
			place(record)
		end
	end)
	local elapsed = 0
	bind(Run.Heartbeat, function (dt)
		if dead then
			return
		end
		elapsed += dt;
		if elapsed < 0.08 then
			return
		end;
		elapsed = 0
		for _, record in ipairs(records) do
			paint(record)
		end
	end)
	CleanupTasks[#CleanupTasks + 1] = function ()
		finishDrag();
		dead = true
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		gui:Destroy()
	end
end do
	local Run = game:GetService("RunService")
	local Replicated = game:GetService("ReplicatedStorage")
	local me = Player
	local Match
	local app = { Dead = false, CheaterDetector = false}
	local function prepareDetector()
		if game.GameId ~= 7219654364 then
			return false, "Este detector es para Asesinos VS PolicÃ­as."
		end
		local Client = Replicated:FindFirstChild("Client")
		local Modules = Client and Client:FindFirstChild("Modules")
		local Module = Modules and Modules:FindFirstChild("MatchState")
		if not Module then
			return false, "Todavia no cargo el juego."
		end
		local OK, Value = pcall(require, Module)
		if not OK then
			return false, "No se pudo cargar el detector."
		end
		Match = Value
		return true
	end
	local function alive(player)
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then
			return nil
		end
		local participant = Match.getParticipant(player)
		if not participant or participant.Alive == false then
			return nil
		end
		return char
	end
	local function enemy(player)
		if player == me or not Match.sameGame(player, me) then
			return nil
		end
		local ourTeam, theirTeam = Match.getTeamId(me), Match.getTeamId(player)
		if ourTeam == nil or theirTeam == nil or ourTeam == theirTeam or Match.sameTeam(player, me) then
			return nil
		end
		return alive(player)
	end
	local cheatSamples, cheatMarks = {}, {}
	local function resetCheaterDetector()
		cheatSamples = {};
		cheatMarks = {}
	end
	local function updateCheaterDetector()
		if app.Dead or not app.CheaterDetector then
			resetCheaterDetector();
			return
		end
		local round = Match.getGame(me)
		if not round or round.Phase ~= "InGame" or round.RoundStarted ~= false or round.CurrentRoundEnded ~= false then
			resetCheaterDetector();
			return
		end
		local now = os.clock()
		local ignored = {}
		for _, player in ipairs(Players:GetPlayers()) do
			if player.Character then
				ignored[#ignored + 1] = player.Character
			end
		end
		local params = RaycastParams.new();
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = ignored;
		params.RespectCanCollide = true;
		params.IgnoreWater = true
		local active = {}
		for _, player in ipairs(Players:GetPlayers()) do
			local char = enemy(player)
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if root and hum then
				active[player] = true
				local sample = cheatSamples[player]
				if not sample or sample.char ~= char then
					sample = { char = char, position = root.Position, at = now, ready = now + 1.5, spawnReady = now + 1.5, warps = 0, lastWarp = 0, speed = 0, jump = 0, noclip = 0, hover = 0, unsupported = 0, airControl = 0, reversals = 0, reverseAt = 0, vertical = 0, base = root.Position.Y, peak = 0}
					cheatSamples[player] = sample;
					cheatMarks[player] = nil
				end
				local dt = now - sample.at
				local delta = root.Position - sample.position
				local velocity = root.AssemblyLinearVelocity
				local observedVertical = dt >= 0.08 and delta.Y / dt or 0
				local gap = dt > 0.7 or char:FindFirstChildOfClass("ForceField")
				local gravityFall = dt >= 0.08 and observedVertical < -80 and velocity.Y < -80 and math.abs(observedVertical - velocity.Y) < math.max(35, workspace.Gravity * dt * 1.5) and math.abs(observedVertical - sample.vertical + workspace.Gravity * dt) < math.max(12, workspace.Gravity * dt * 0.4) and Vector3.new(delta.X, 0, delta.Z).Magnitude < math.max(16, math.abs(delta.Y) * 0.35)
				local warp = dt >= 0.08 and delta.Magnitude > math.max(90, 400 * dt) and not gravityFall
				if gap or warp then
					if gap then
						sample.spawnReady = now + 1.5;
						sample.warps = 0
					elseif now >= sample.spawnReady then
						sample.warps = now - sample.lastWarp <= 6 and sample.warps + 1 or 1
						sample.lastWarp = now
						if sample.warps >= 3 then
							cheatMarks[player] = { char = char, untilAt = now + 30, reason = "TP"}
						end
					end
					sample.ready = now + 1.5;
					sample.speed = 0;
					sample.jump = 0;
					sample.noclip = 0;
					sample.hover = 0
					sample.unsupported = 0;
					sample.airControl = 0;
					sample.reversals = 0;
					sample.reverseAt = 0
					sample.base = root.Position.Y;
					sample.peak = 0
				elseif dt >= 0.08 and now >= sample.ready then
					local horizontal = Vector3.new(delta.X, 0, delta.Z).Magnitude / dt
					local physical = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
					local speedLimit = math.max(35, math.min(tonumber(hum.WalkSpeed) or 16, 32) * 1.6)
					if horizontal > speedLimit then
						sample.speed = sample.speed + dt
					else
						sample.speed = math.max(0, sample.speed - dt * 2)
					end
					local ground = workspace:Raycast(root.Position, Vector3.new(0, -14, 0), params)
					local clearance = hum.HipHeight + root.Size.Y / 2 + 2
					local airborne = not ground or (ground.Position - root.Position).Magnitude > clearance
					sample.unsupported = airborne and sample.unsupported + dt or 0
					if not airborne then
						sample.base = root.Position.Y;
						sample.peak = 0;
						sample.jump = 0
						sample.airControl = 0;
						sample.reversals = 0;
						sample.reverseAt = 0
					else
						sample.peak = math.max(sample.peak, velocity.Y, observedVertical)
						if root.Position.Y - sample.base > 28 and sample.peak > 90 then
							sample.jump = sample.jump + dt
						end
					end
					local steadyVertical = math.abs(observedVertical - sample.vertical) < math.max(6, workspace.Gravity * dt * 0.45)
					local floating = math.abs(observedVertical) < 8
					local controlledVertical = observedVertical > -90 and observedVertical < 160 and steadyVertical
					if airborne and (floating or controlledVertical) then
						sample.hover = sample.hover + dt
					else
						sample.hover = math.max(0, sample.hover - dt * 2)
					end
					local controlledAcceleration = observedVertical - sample.vertical > -workspace.Gravity * dt * 0.35
					if airborne and sample.unsupported > 0.3 and observedVertical > -90 and observedVertical < 160 and controlledAcceleration then
						sample.airControl = sample.airControl + dt
					else
						sample.airControl = math.max(0, sample.airControl - dt * 0.5)
					end
					if airborne and sample.unsupported > 0.3 and sample.vertical < -8 and observedVertical > 8 then
						sample.reversals = now - sample.reverseAt <= 4 and sample.reversals + 1 or 1
						sample.reverseAt = now
					end
					sample.noclip = math.max(0, sample.noclip - dt * 0.1)
					if delta.Magnitude > 0.4 and math.abs(delta.Y) < 3 and horizontal > 2 then
						local hit = workspace:Raycast(sample.position, delta, params)
						if hit and hit.Instance:IsA("BasePart") and hit.Instance.CanCollide then
							local part = hit.Instance
							local cf, size = part.CFrame, part.Size
							local halfY = (math.abs(cf.RightVector.Y) * size.X + math.abs(cf.UpVector.Y) * size.Y + math.abs(cf.LookVector.Y) * size.Z) / 2
							local feet = root.Position.Y - hum.HipHeight - root.Size.Y / 2
							if part.Position.Y + halfY > feet + 0.6 and (hit.Position - sample.position).Magnitude > 0.15 and (root.Position - hit.Position).Magnitude > 0.15 then
								local reverse = workspace:Raycast(root.Position, delta * -1, params)
								if reverse and reverse.Instance == part then
									sample.noclip = sample.noclip + 1
								end
							end
						end
					end
					local speedTime = physical > 60 and horizontal > 75 and 0.9 or 1.5
					local reason = sample.speed >= speedTime and "velocidad" or sample.jump >= 0.25 and "salto" or sample.noclip >= 1.8 and "noclip" or (sample.unsupported >= 1.2 and sample.hover >= 1.2) and "vuelo" or (sample.unsupported >= 2 and (sample.airControl >= 1.5 or sample.reversals >= 2 and now - sample.reverseAt <= 4)) and "vuelo"
					if reason then
						cheatMarks[player] = { char = char, untilAt = now + 30, reason = reason}
					end
				end
				sample.position = root.Position;
				sample.at = now;
				sample.vertical = observedVertical
				local mark = cheatMarks[player]
				if mark and mark.untilAt < now then
					cheatMarks[player] = nil
				end
			end
		end
		for player in pairs(cheatSamples) do
			if not active[player] then
				cheatSamples[player] = nil;
				cheatMarks[player] = nil
			end
		end
	end
	local visuals = Instance.new("Folder");
	visuals.Name = "JUXHUB_PLUS_ModDetector";
	visuals.Parent = workspace
	local records = {}
	local function destroyRecord(player)
		local record = records[player]
		if record then
			record.highlight:Destroy();
			record.tag:Destroy();
			records[player] = nil
		end
	end
	local function updateMarks()
		if visuals.Parent ~= workspace then
			for player in pairs(records) do
				destroyRecord(player)
			end
			visuals = Instance.new("Folder");
			visuals.Name = "JUXHUB_PLUS_ModDetector";
			visuals.Parent = workspace
		end
		local active = {}
		for player, mark in pairs(cheatMarks) do
			local char = enemy(player)
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and mark.char == char and mark.untilAt >= os.clock() then
				active[player] = true
				local record = records[player]
				if record and (record.char ~= char or not record.highlight.Parent or not record.tag.Parent) then
					destroyRecord(player);
					record = nil
				end
				if not record then
					local highlight = Instance.new("Highlight");
					highlight.Name = "SuspectedMovement"
					highlight.Adornee = char;
					highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					highlight.FillColor = Color3.fromRGB(255, 65, 85);
					highlight.OutlineColor = highlight.FillColor
					highlight.FillTransparency = 0.58;
					highlight.OutlineTransparency = 0;
					highlight.Parent = visuals
					local tag = Instance.new("BillboardGui");
					tag.Name = "MovementDetectorTag"
					tag.Size = UDim2.fromOffset(160, 26);
					tag.StudsOffsetWorldSpace = Vector3.new(0, -3.5, 0)
					tag.AlwaysOnTop = true;
					tag.MaxDistance = math.huge;
					tag.Adornee = root;
					tag.Parent = visuals
					local text = Instance.new("TextLabel");
					text.BackgroundColor3 = Color3.new(1, 1, 1)
					text.BackgroundTransparency = 0.84;
					text.BorderSizePixel = 0
					text.AnchorPoint = Vector2.new(0.5, 0);
					text.Position = UDim2.fromScale(0.5, 0)
					text.Size = UDim2.fromOffset(0, 22);
					text.AutomaticSize = Enum.AutomaticSize.X
					text.Font = Enum.Font.GothamBold;
					text.TextSize = 16;
					text.Text = "(hacker)"
					text.TextColor3 = Color3.new(1, 1, 1);
					text.TextStrokeTransparency = 1;
					text.Parent = tag
					local corner = Instance.new("UICorner");
					corner.CornerRadius = UDim.new(0, 5);
					corner.Parent = text
					local padding = Instance.new("UIPadding");
					padding.PaddingLeft = UDim.new(0, 5);
					padding.PaddingRight = UDim.new(0, 5);
					padding.Parent = text
					record = { char = char, highlight = highlight, tag = tag};
					records[player] = record
				end
				record.tag.Adornee = root
			end
		end
		for player in pairs(records) do
			if not active[player] then
				destroyRecord(player)
			end
		end
	end
	local ModTab = Window:Tab({ Title = "Mod", Icon = "shield"}) do
		local Input = game:GetService("UserInputService")
		local RS = game:GetService("ReplicatedStorage")
		local Run = game:GetService("RunService")
		local enabled, closed = false, false
		local removed = {}
		local folder
		local outline
		local color = Color3.fromRGB(255, 205, 65)
		local pointer
		local previewElapsed = 0
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.IgnoreWater = true
		local filteredCharacter
		local function clearOutline()
			if outline then
				outline.Adornee = nil;
				outline.Enabled = false
			end
		end
		local function restoreRemoved()
			for part, parent in pairs(removed) do
				if part.Parent == folder then
					if parent == workspace or parent:IsDescendantOf(workspace) then
						pcall(function ()
							part.Parent = parent
						end)
					else
						part:Destroy()
					end
				end
			end
			table.clear(removed)
			if folder then
				folder:Destroy();
				folder = nil
			end
		end
		local function removable(part)
			if not part or not part:IsA("BasePart") or part:IsA("Terrain") or not part:IsDescendantOf(workspace) or part.Name == "HumanoidRootPart" or part:FindFirstAncestor("SpawnablesClient") then
				return false
			end
			for _, person in ipairs(Players:GetPlayers()) do
				if person.Character and part:IsDescendantOf(person.Character) then
					return false
				end
			end
			local ancestor = part.Parent
			while ancestor and ancestor ~= workspace do
				if ancestor:IsA("Model") and ancestor:FindFirstChildOfClass("Humanoid") then
					return false
				end
				ancestor = ancestor.Parent
			end
			return part.Size.X * part.Size.Y * part.Size.Z >= 0.01
		end
		local function targetAt(position)
			if closed or not enabled or not position or Input:GetFocusedTextBox() then
				return nil
			end
			local camera = workspace.CurrentCamera
			if not camera then
				return nil
			end
			local ray = camera:ScreenPointToRay(position.X, position.Y)
			if filteredCharacter ~= Player.Character then
				filteredCharacter = Player.Character
				params.FilterDescendantsInstances = filteredCharacter and { filteredCharacter} or {}
			end
			local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
			local part = hit and hit.Instance
			return removable(part) and part or nil
		end
		local function removeAt(position)
			local part = targetAt(position)
			if not part then
				return
			end
			if not folder then
				folder = Instance.new("Folder");
				folder.Name = "JUXRemovedStructures";
				folder.Parent = RS
			end
			local parent = part.Parent
			local ok = pcall(function ()
				part.Parent = folder
			end)
			if ok then
				removed[part] = parent
			end
			clearOutline()
		end
		local box = ModTab:Section({ Title = "Destruir", Box = true, Opened = true})
		box:Toggle({ Title = "Destruir con click", Desc = "destruye todo con darle click (local)", Value = false, Callback = function (value)
			enabled = value
			pointer = nil;
			previewElapsed = 0;
			clearOutline()
			if not enabled then
				restoreRemoved()
			end
		end,})
		box:Colorpicker({ Title = "Color", Default = color, Callback = function (value)
			if typeof(value) == "Color3" then
				color = value;
				if outline then
					outline.OutlineColor = value
				end
			end
		end})
		local click = Input.InputBegan:Connect(function (event, processed)
			if event.UserInputType == Enum.UserInputType.Touch then
				pointer = not processed and event.Position or nil
			end
			if not processed and event.UserInputType == Enum.UserInputType.MouseButton1 then
				removeAt(event.Position)
			end
		end)
		local touch = Input.TouchTapInWorld:Connect(function (position, processed)
			if not processed then
				removeAt(position)
			end
			pointer = nil;
			clearOutline()
		end)
		local changed = Input.InputChanged:Connect(function (event, processed)
			if event.UserInputType == Enum.UserInputType.MouseMovement or event.UserInputType == Enum.UserInputType.Touch then
				pointer = not processed and event.Position or nil
				if not pointer then
					clearOutline()
				end
			end
		end)
		local focus = Input.WindowFocusReleased:Connect(function ()
			pointer = nil;
			clearOutline()
		end)
		local ended = Input.InputEnded:Connect(function (event)
			if event.UserInputType == Enum.UserInputType.Touch then
				pointer = nil;
				clearOutline()
			end
		end)
		local preview = Run.Heartbeat:Connect(function (dt)
			if closed or not enabled then
				return
			end
			previewElapsed += dt
			if previewElapsed < 0.04 then
				return
			end
			previewElapsed = 0
			local part = targetAt(pointer)
			if not part then
				clearOutline();
				return
			end
			if not outline then
				outline = Instance.new("Highlight");
				outline.Name = "JUXDeleteOutline"
				outline.FillTransparency = 1;
				outline.OutlineTransparency = 0
				outline.DepthMode = Enum.HighlightDepthMode.Occluded
				outline.OutlineColor = color;
				outline.Parent = workspace
			end
			outline.Adornee = part;
			outline.Enabled = true
		end)
		CleanupTasks[#CleanupTasks + 1] = function ()
			closed = true;
			enabled = false;
			click:Disconnect();
			touch:Disconnect();
			changed:Disconnect();
			focus:Disconnect();
			ended:Disconnect();
			preview:Disconnect()
			if outline then
				outline:Destroy();
				outline = nil
			end
			restoreRemoved()
		end
	end
	local ModBox = ModTab:Section({ Title = "Detector", Box = true, Opened = true})
	local DetectorToggle
	DetectorToggle = ModBox:Toggle({ Title = "Detector de hackers", Desc = "Marca movimientos sospechosos.", Value = false, Callback = function (Value)
		if Value then
			local OK, Problem = prepareDetector()
			if not OK then
				app.CheaterDetector = false
				WindUI:Notify({ Title = "Detector", Content = Problem, Duration = 4})
				task.defer(function ()
					if DetectorToggle and not Window.Destroyed then
						DetectorToggle:Set(false)
					end
				end)
				return
			end
		end
		app.CheaterDetector = Value
		resetCheaterDetector()
		for player in pairs(records) do
			destroyRecord(player)
		end
	end,}) do
		local Players = game:GetService("Players")
		local Http = game:GetService("HttpService")
		local me = Players.LocalPlayer
		local app:{ [string]:any} = { Dead = false, AntiMod = false, Connections = {}, Generation = 0, HubBusy = false, HubTeleporting = false}
		local modConnections = {}
		local function connect(signal, callback, registry)
			local connection = signal:Connect(function (...)
				if app.Dead then
					return
				end
				local ok, err = pcall(callback, ...)
				if not ok then
					warn("JUXHUB admins: " .. tostring(err))
				end
			end)
			local list = registry or app.Connections
			list[#list + 1] = connection
			return connection
		end
		local function hubNotice(message)
			if app.Dead then
				return
			end
			warn("JUXHUB admins: " .. tostring(message))
			pcall(function ()
				game:GetService("StarterGui"):SetCore("SendNotification", { Title = "JUXHUB AVISO", Text = tostring(message), Duration = 8})
			end)
		end
		local function fetchPublicServers()
			local servers, seen, cursor = {}, {}, nil
			for _ = 1, 3 do
				if app.Dead then
					return {}
				end
				local url = "https://games.roblox.com/v1/games/135856908115931/servers/Public?sortOrder=Asc&limit=100"
				if cursor then
					url = url .. "&cursor=" .. Http:UrlEncode(cursor)
				end
				local fetch = request or http_request
				local body
				if type(fetch) == "function" then
					local response = fetch({ Url = url, Method = "GET"})
					local status = type(response) == "table" and tonumber(response.StatusCode) or nil
					if status and status ~= 200 then
						error(status == 429 and "Roblox limitÃ³ las consultas. Intenta en unos segundos." or "No se pudo cargar la lista de servidores.")
					end
					body = type(response) == "string" and response or type(response) == "table" and response.Body or nil
				else
					body = game:HttpGet(url)
				end
				if type(body) ~= "string" then
					error("La lista de servidores no respondiÃ³.")
				end
				local data = Http:JSONDecode(body)
				if type(data) ~= "table" or type(data.data) ~= "table" then
					error("La lista de servidores no es vÃ¡lida.")
				end
				for _, server in ipairs(data.data) do
					if type(server) == "table" and type(server.id) == "string" and server.id ~= "" and server.id ~= game.JobId and not seen[server.id] and type(server.playing) == "number" and type(server.maxPlayers) == "number" and server.playing < server.maxPlayers then
						seen[server.id] = true;
						servers[#servers + 1] = server
					end
				end
				local nextCursor = data.nextPageCursor
				if type(nextCursor) ~= "string" or nextCursor == "" or nextCursor == cursor then
					break
				end
				cursor = nextCursor
			end
			return servers
		end
		local function jumpToServer(server)
			if app.Dead then
				return
			end
			if not server or server.id == game.JobId then
				error("Elige otro servidor.")
			end
			app.HubTeleporting = true
			local ok, err = pcall(function ()
				game:GetService("TeleportService"):TeleportToPlaceInstance(135856908115931, server.id, me)
			end)
			if not ok then
				app.HubTeleporting = false;
				error(err)
			end
		end
		local function runServerHub(action)
			if app.Dead then
				return
			end
			if app.HubBusy then
				hubNotice("Ya hay una bÃºsqueda o un cambio de servidor en curso.");
				return
			end
			app.HubBusy = true
			task.spawn(function ()
				local ok, err = pcall(action)
				if not app.HubTeleporting then
					app.HubBusy = false
				end
				if not ok then
					hubNotice(tostring(err))
				end
			end)
		end
		local modWarningQueue, modWarningUI = {}, nil
		local showNextModWarning
		local function dismissModWarning(nextWarning)
			local record = modWarningUI;
			modWarningUI = nil
			if record then
				record.closed = true
				for _, connection in ipairs(record.connections) do
					connection:Disconnect()
				end
				record.gui:Destroy()
			end
			if nextWarning and showNextModWarning then
				showNextModWarning()
			end
		end
		local function clearModWarnings()
			modWarningQueue = {};
			dismissModWarning(false)
		end
		showNextModWarning = function ()
			if app.Dead or not app.AntiMod or modWarningUI then
				return
			end
			local item
			while #modWarningQueue > 0 do
				local candidate = table.remove(modWarningQueue, 1)
				if candidate.player.Parent == Players then
					item = candidate;
					break
				end
			end
			if not item then
				return
			end
			local player = item.player
			local gui = Instance.new("ScreenGui");
			gui.Name = "JUXHUBModWarning"
			gui.IgnoreGuiInset = true;
			gui.ResetOnSpawn = false;
			gui.DisplayOrder = 18000
			gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling;
			gui.Parent = me:WaitForChild("PlayerGui")
			local record = { gui = gui, connections = {}, closed = false, busy = false};
			modWarningUI = record
			local function bind(signal, callback)
				record.connections[#record.connections + 1] = signal:Connect(callback)
			end
			local shade = Instance.new("Frame");
			shade.Name = "Shade";
			shade.Size = UDim2.fromScale(1, 1)
			shade.BackgroundColor3 = Color3.fromRGB(0, 0, 0);
			shade.BackgroundTransparency = 0.5;
			shade.BorderSizePixel = 0;
			shade.Parent = gui
			local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
			local width = math.min(460, viewport.X * 0.92)
			local card = Instance.new("Frame");
			card.Name = "ModeratorCard";
			card.AnchorPoint = Vector2.new(0.5, 0.5)
			card.Position = UDim2.fromScale(0.5, 0.5);
			card.Size = UDim2.fromOffset(width, 258)
			card.BackgroundColor3 = Color3.fromRGB(15, 17, 23);
			card.BorderSizePixel = 0;
			card.Parent = shade
			local fit = Instance.new("UIScale");
			fit.Scale = math.min(1, viewport.Y * 0.9 / 258);
			fit.Parent = card
			local corner = Instance.new("UICorner");
			corner.CornerRadius = UDim.new(0, 14);
			corner.Parent = card
			local border = Instance.new("UIStroke");
			border.Color = Color3.fromRGB(100, 181, 255);
			border.Thickness = 1.2;
			border.Transparency = 0.25;
			border.Parent = card
			local function label(name, text, size, position, dimensions, color)
				local node = Instance.new("TextLabel");
				node.Name = name;
				node.Text = text;
				node.TextSize = size
				node.BackgroundTransparency = 1;
				node.Font = Enum.Font.GothamBold
				node.TextColor3 = color or Color3.fromRGB(245, 247, 255)
				node.Position = position;
				node.Size = dimensions;
				node.TextWrapped = true;
				node.Parent = card
				return node
			end
			label("Title", "JUXHUB AVISO", 21, UDim2.fromOffset(16, 15), UDim2.new(1, -32, 0, 30))
			local avatar = Instance.new("ImageLabel");
			avatar.Name = "ModeratorAvatar";
			avatar.Size = UDim2.fromOffset(70, 70)
			avatar.Position = UDim2.fromOffset(20, 61);
			avatar.BackgroundColor3 = Color3.fromRGB(28, 33, 43);
			avatar.BorderSizePixel = 0
			avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150";
			avatar.Parent = card
			local avatarCorner = Instance.new("UICorner");
			avatarCorner.CornerRadius = UDim.new(1, 0);
			avatarCorner.Parent = avatar
			local name = label("ModeratorName", player.DisplayName or player.Name, 19, UDim2.fromOffset(104, 64), UDim2.new(1, -122, 0, 28))
			name.TextXAlignment = Enum.TextXAlignment.Left;
			name.TextTruncate = Enum.TextTruncate.AtEnd
			local identity = label("ModeratorIdentity", "@" .. player.Name .. " Â· " .. item.role, 14, UDim2.fromOffset(104, 94), UDim2.new(1, -122, 0, 36), Color3.fromRGB(142, 196, 255))
			identity.TextXAlignment = Enum.TextXAlignment.Left
			local message = label("Message", "Hay un admin en el servidor.\nTe recomendamos cambiar de server.", 15, UDim2.fromOffset(20, 141), UDim2.new(1, -40, 0, 49), Color3.fromRGB(205, 211, 224))
			local function button(name, text, position, size, color)
				local node = Instance.new("TextButton");
				node.Name = name;
				node.Text = text;
				node.Font = Enum.Font.GothamBold
				node.TextSize = 14;
				node.TextColor3 = Color3.fromRGB(255, 255, 255);
				node.BackgroundColor3 = color
				node.BorderSizePixel = 0;
				node.Position = position;
				node.Size = size;
				node.Parent = card
				local rounded = Instance.new("UICorner");
				rounded.CornerRadius = UDim.new(0, 8);
				rounded.Parent = node
				return node
			end
			local change = button("ChangeServer", "Cambiar de server", UDim2.fromOffset(20, 205), UDim2.new(0.62, -24, 0, 36), Color3.fromRGB(30, 99, 181))
			local close = button("Close", "Cerrar", UDim2.new(0.62, 4, 0, 205), UDim2.new(0.38, -24, 0, 36), Color3.fromRGB(43, 47, 57))
			bind(close.Activated, function ()
				dismissModWarning(true)
			end)
			bind(change.Activated, function ()
				if record.closed or record.busy or app.Dead then
					return
				end
				if app.HubBusy then
					message.Text = "Ya hay una bÃºsqueda de servidor en curso.";
					return
				end
				record.busy = true;
				change.Text = "Buscando...";
				change.AutoButtonColor = false
				runServerHub(function ()
					local ok, err = pcall(function ()
						local servers = fetchPublicServers()
						if record.closed or app.Dead or not app.AntiMod or modWarningUI ~= record then
							return
						end
						if #servers == 0 then
							error("No hay otros servidores disponibles.")
						end
						jumpToServer(servers[math.random(1, #servers)])
					end)
					if not record.closed and not app.Dead and modWarningUI == record then
						if not ok then
							message.Text = tostring(err)
						end
						if not app.HubTeleporting then
							record.busy = false;
							change.Text = "Cambiar de server";
							change.AutoButtonColor = true
						end
					end
				end)
			end)
			task.spawn(function ()
				local ok, image = pcall(function ()
					return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
				end)
				if ok and type(image) == "string" and image ~= "" and not record.closed and avatar.Parent then
					avatar.Image = image
				end
			end)
		end
		local modWatchers, modChecked, modBusy, modAlerted = {}, {}, {}, {}
		local staffRanks = { [201] = "Mod", [210] = "Community Manager", [235] = "Dev", [254] = "Owner", [255] = "Holder"}
		local function notifyModerator(player)
			if app.Dead or not app.AntiMod or player == me or player.Parent ~= Players or modAlerted[player] then
				return
			end
			local role = player:GetAttribute("Admin") == true and "Admin" or modChecked[player]
			if not role then
				return
			end
			local ok, err = pcall(function ()
				modWarningQueue[#modWarningQueue + 1] = { player = player, role = role}
				showNextModWarning()
			end)
			if ok then
				modAlerted[player] = true
			else
				app.AntiModError = tostring(err);
				clearModWarnings()
			end
		end
		local function checkModerator(player)
			if app.Dead or not app.AntiMod or player == me or player.Parent ~= Players then
				return
			end
			notifyModerator(player)
			if modChecked[player] ~= nil or modBusy[player] then
				return
			end
			local generation = app.Generation
			modBusy[player] = generation
			task.spawn(function ()
				local ok, rank = pcall(function ()
					return player:GetRankInGroup(35551875)
				end)
				if modBusy[player] == generation then
					modBusy[player] = nil
				end
				if app.Dead or not app.AntiMod or app.Generation ~= generation or player.Parent ~= Players then
					return
				end
				if ok then
					modChecked[player] = staffRanks[rank] or false
				else
					app.AntiModError = tostring(rank)
				end
				notifyModerator(player)
			end)
		end
		local function scanModerators()
			if app.Dead or not app.AntiMod then
				return
			end
			for _, player in ipairs(Players:GetPlayers()) do
				checkModerator(player)
			end
		end
		local function stopAntiMod()
			app.Generation += 1
			for _, connection in ipairs(modConnections) do
				connection:Disconnect()
			end
			table.clear(modConnections)
			clearModWarnings()
			for _, connection in pairs(modWatchers) do
				connection:Disconnect()
			end
			modWatchers = {};
			modChecked = {};
			modBusy = {};
			modAlerted = {}
		end
		local function startAntiMod()
			if #modConnections > 0 then
				return
			end
			local function watch(player)
				if player == me or modWatchers[player] then
					return
				end
				modWatchers[player] = player:GetAttributeChangedSignal("Admin"):Connect(function ()
					checkModerator(player)
				end)
				checkModerator(player)
			end
			connect(Players.PlayerAdded, watch, modConnections)
			connect(Players.PlayerRemoving, function (player)
				if modWatchers[player] then
					modWatchers[player]:Disconnect();
					modWatchers[player] = nil
				end
				modChecked[player] = nil;
				modBusy[player] = nil;
				modAlerted[player] = nil
			end, modConnections)
			for _, player in ipairs(Players:GetPlayers()) do
				watch(player)
			end
		end
		local function stop()
			if app.Dead then
				return
			end
			app.Dead = true;
			app.AntiMod = false
			stopAntiMod()
			for _, connection in ipairs(app.Connections) do
				connection:Disconnect()
			end
			app.Connections = {}
		end
		connect(game:GetService("TeleportService").TeleportInitFailed, function (player)
			if player ~= me then
				return
			end
			app.HubTeleporting = false;
			app.HubBusy = false
			if modWarningUI and not modWarningUI.closed then
				modWarningUI.busy = false
				local button = modWarningUI.gui:FindFirstChild("ChangeServer", true)
				if button then
					button.Text = "Cambiar de server";
					button.AutoButtonColor = true
				end
			end
		end)
		local AdminToggle
		AdminToggle = ModBox:Toggle({ Title = "Detectar admins", Value = false, Callback = function (value)
			if app.Dead then
				return
			end
			if value and game.GameId ~= 7219654364 then
				hubNotice("Este detector es para Asesinos VS Policias.")
				task.defer(function ()
					if not Window.Destroyed then
						AdminToggle:Set(false)
					end
				end)
				return
			end
			app.AntiMod = value == true
			stopAntiMod()
			if app.AntiMod then
				startAntiMod()
			end
		end,})
		CleanupTasks[#CleanupTasks + 1] = stop
	end
	local nextAt, lastError = 0, -5
	local Update = Run.Heartbeat:Connect(function ()
		if app.Dead or not app.CheaterDetector or os.clock() < nextAt then
			return
		end
		nextAt = os.clock() + 0.12
		local OK, Problem = pcall(function ()
			updateCheaterDetector();
			updateMarks()
		end)
		if not OK and os.clock() - lastError > 5 then
			lastError = os.clock();
			warn("JUXHUB PLUS Detector: " .. tostring(Problem))
		end
	end)
	local Leave = Players.PlayerRemoving:Connect(function (player)
		cheatSamples[player] = nil;
		cheatMarks[player] = nil;
		destroyRecord(player)
	end)
	CleanupTasks[#CleanupTasks + 1] = function ()
		if app.Dead then
			return
		end
		app.Dead = true;
		app.CheaterDetector = false
		Update:Disconnect();
		Leave:Disconnect()
		for player in pairs(records) do
			destroyRecord(player)
		end
		visuals:Destroy();
		resetCheaterDetector()
	end
end do
	local Replicated = game:GetService("ReplicatedStorage")
	local me = Player
	local app:{ [string]:any} = { Dead = false, Connections = {}, LocalDeathEnabled = false, LocalExclusiveDeathEnabled = false, LocalDeathChoice = "Ghosted", LocalExclusiveDeathChoice = "Frostbite", LocalDeathVolume = 100}
	local function loadEffectModule(...)
		local Node:any = Replicated
		for _, Name in ipairs({ ...}) do
			Node = Node:FindFirstChild(Name)
			assert(Node, "No cargo el modulo de efectos: " .. Name)
		end
		return require(Node)
	end
	local function save()
	end
	local function connect(Signal, Callback)
		local Connection = Signal:Connect(function (...)
			if app.Dead then
				return
			end
			local OK, Problem = pcall(Callback, ...)
			if not OK then
				warn("juxhub efectos: " .. tostring(Problem))
			end
		end)
		app.Connections[#app.Connections + 1] = Connection
		return Connection
	end do
		local fx = { active = {}, seen = setmetatable({}, { __mode = "k"}), labels = {}, choices = {}, assets = {}}
		app.LocalDeathFX = fx
		function fx:catalogue()
			local definitions = {}
			pcall(function ()
				definitions = loadEffectModule("Shared", "Item", "Effects")
			end)
			local choices, labels, used = {}, {}, {}
			local skins = Replicated:FindFirstChild("ReplicatedSkins")
			if skins then
				for _, name in ipairs({ "Effects", "PreviewEffects"}) do
					local folder = skins:FindFirstChild(name)
					if folder then
						for _, asset in ipairs(folder:GetChildren()) do
							local item = definitions[asset.Name]
							if type(item) == "table" and not used[asset.Name] and asset.Name ~= "DefaultEffect" then
								if #asset:GetDescendants() > 0 and (not self.assets[asset.Name] or #asset:GetDescendants() > #self.assets[asset.Name]:GetDescendants()) then
									local ok, copy = pcall(function ()
										return asset:Clone()
									end)
									if ok and copy then
										if self.assets[asset.Name] then
											self.assets[asset.Name]:Destroy()
										end
										self.assets[asset.Name] = copy
									end
								end
								if #asset:GetDescendants() > 0 then
									local label = item.ItemName or asset.Name
									if labels[label] then
										label = label .. " (" .. asset.Name .. ")"
									end
									labels[label] = asset.Name;
									choices[#choices + 1] = label;
									used[asset.Name] = true
								end
							end
						end
					end
				end
			end
			for id, asset in pairs(self.assets) do
				local item = definitions[id]
				if item and not used[id] and #asset:GetDescendants() > 0 then
					local label = item.ItemName or id
					if labels[label] then
						label = label .. " (" .. id .. ")"
					end
					labels[label] = id;
					choices[#choices + 1] = label;
					used[id] = true
				end
			end
			table.sort(choices)
			if #choices == 0 then
				choices = { "Sin efectos cargados"}
			end
			self.labels = labels;
			self.choices = choices
			return choices
		end
		function fx:asset(id)
			local cached = self.assets[id]
			local skins = Replicated:FindFirstChild("ReplicatedSkins")
			if not skins then
				return cached
			end
			for _, name in ipairs({ "PreviewEffects", "Effects"}) do
				local folder = skins:FindFirstChild(name)
				local asset = folder and folder:FindFirstChild(id)
				if asset and #asset:GetDescendants() > 0 then
					return asset
				end
			end
			return cached
		end
		function fx:notice(message)
			app.DeathEffectsError = message
			WindUI:Notify({ Title = "Efectos", Content = message, Duration = 5})
		end
		function fx:clear()
			self.generation = (self.generation or 0) + 1
			local active = self.active;
			self.active = {}
			for _, record in ipairs(active) do
				record.cleanup()
			end
		end
		function fx:renderIce(clone, id, container)
			local root = clone:FindFirstChild("HumanoidRootPart") or clone.PrimaryPart
			if not root then
				return
			end
			local frost = id == "Frostbite"
			local tween = game:GetService("TweenService")
			local bodyColor = frost and Color3.fromRGB(99, 174, 188) or Color3.fromRGB(146, 218, 239)
			local descendants = clone:GetDescendants()
			for _, object in ipairs(descendants) do
				if object:IsA("Shirt") or object:IsA("Pants") or object:IsA("ShirtGraphic") or object:IsA("SurfaceAppearance") then
					object:Destroy()
				elseif object:IsA("BasePart") then
					object.Anchored = true;
					object.Material = Enum.Material.Ice;
					object.Reflectance = 0.12
					if object:IsA("MeshPart") then
						object.TextureID = ""
					end
					tween:Create(object, TweenInfo.new(frost and 0.65 or 0.35), { Color = bodyColor}):Play()
				elseif object:IsA("SpecialMesh") then
					object.TextureId = ""
				elseif object:IsA("Decal") or object:IsA("Texture") then
					tween:Create(object, TweenInfo.new(0.35), { Transparency = 1}):Play()
				end
			end
			local forward = root.CFrame.LookVector
			forward = Vector3.new(forward.X, 0, forward.Z)
			if forward.Magnitude < 0.01 then
				forward = Vector3.new(0, 0, -1)
			else
				forward = forward.Unit
			end
			local pose = CFrame.lookAt(root.Position, root.Position + forward)
			local function anchor(name, cf)
				local part = Instance.new("Part");
				part.Name = name;
				part.Size = Vector3.new(0.1, 0.1, 0.1)
				part.Anchored = true;
				part.Transparency = 1;
				part.CanCollide = false;
				part.CanTouch = false;
				part.CanQuery = false
				part.CFrame = cf;
				part.Parent = container;
				return part
			end
			local fogBase = anchor("LocalIceClouds", pose * CFrame.new(0, -2, 0))
			local attachment = Instance.new("Attachment");
			attachment.Parent = fogBase
			local clouds = Instance.new("ParticleEmitter");
			clouds.Name = "ColdClouds"
			clouds.Texture = "rbxasset://textures/particles/smoke_main.dds"
			clouds.Color = ColorSequence.new(Color3.fromRGB(225, 250, 255), Color3.new(1, 1, 1))
			clouds.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, frost and 1.3 or 0.8), NumberSequenceKeypoint.new(0.35, frost and 4 or 2.3), NumberSequenceKeypoint.new(1, frost and 4.8 or 5)})
			clouds.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, frost and 0.08 or 0.18), NumberSequenceKeypoint.new(0.55, frost and 0.2 or 0.35), NumberSequenceKeypoint.new(1, 1)})
			clouds.Lifetime = frost and NumberRange.new(2.6, 3.8) or NumberRange.new(1.6, 2.8);
			clouds.Speed = frost and NumberRange.new(0.8, 1.6) or NumberRange.new(0.7, 2.6)
			clouds.SpreadAngle = frost and Vector2.new(150, 150) or Vector2.new(100, 100);
			clouds.Acceleration = Vector3.new(0, 0.7, 0)
			clouds.Rotation = NumberRange.new(0, 360);
			clouds.RotSpeed = NumberRange.new(-12, 12)
			clouds.LightEmission = 0.65;
			clouds.Rate = 0;
			clouds.Parent = attachment
			if frost then
				clouds.LightInfluence = 0;
				clouds.Drag = 1.5
			end
			if not frost then
				clouds:Emit(14)
			end
			if frost then
				for _, Offset in ipairs({ Vector3.new(-4.2, 0, 0), Vector3.new(4.2, 0, 0), Vector3.new(0, 0, 3.9)}) do
					local CloudPoint = Instance.new("Attachment");
					CloudPoint.Position = Offset;
					CloudPoint.Parent = fogBase
					local Cloud = clouds:Clone();
					Cloud.Parent = CloudPoint;
					Cloud:Emit(16)
					task.delay(0.45, function ()
						if Cloud.Parent then
							Cloud:Emit(10)
						end
					end)
				end
				local haloBase = anchor("LocalColdHalo", pose * CFrame.new(0, 0.3, 1.8))
				local haloAttachment = Instance.new("Attachment");
				haloAttachment.Parent = haloBase
				local halo = Instance.new("ParticleEmitter");
				halo.Name = "CyanHalo"
				halo.Texture = clouds.Texture;
				halo.Color = ColorSequence.new(Color3.fromRGB(30, 230, 255))
				halo.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(0.4, 9), NumberSequenceKeypoint.new(1, 11)})
				halo.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.6, 0.55), NumberSequenceKeypoint.new(1, 1)})
				halo.Lifetime = NumberRange.new(2.8, 3.4);
				halo.Speed = NumberRange.new(0);
				halo.Rate = 0
				halo.Rotation = NumberRange.new(0, 360);
				halo.LightEmission = 1;
				halo.Parent = haloAttachment;
				halo:Emit(5)
				local rainbow = anchor("LocalFrostRainbow", pose * CFrame.new(0, -2, 1.9))
				local colors = { Color3.fromRGB(255, 55, 80), Color3.fromRGB(255, 145, 35), Color3.fromRGB(255, 235, 45), Color3.fromRGB(65, 255, 115), Color3.fromRGB(45, 225, 255), Color3.fromRGB(75, 115, 255), Color3.fromRGB(195, 65, 255)}
				for i, color in ipairs(colors) do
					local radius = 6.4 - (i - 1) * 0.43
					local left = Instance.new("Attachment");
					left.CFrame = CFrame.new(-radius, 0, 0) * CFrame.Angles(0, 0, math.pi / 2);
					left.Parent = rainbow
					local right = Instance.new("Attachment");
					right.CFrame = CFrame.new(radius, 0, 0) * CFrame.Angles(0, 0, -math.pi / 2);
					right.Parent = rainbow
					local beam = Instance.new("Beam");
					beam.Name = "SoftRainbowArc";
					beam.Attachment0 = left;
					beam.Attachment1 = right
					beam.Color = ColorSequence.new(color);
					beam.Transparency = NumberSequence.new(0.08)
					beam.Width0 = 0.46;
					beam.Width1 = 0.46;
					beam.FaceCamera = true;
					beam.Segments = 40;
					beam.LightEmission = 1
					beam.LightInfluence = 0;
					beam.Brightness = 2
					beam.CurveSize0 = 0;
					beam.CurveSize1 = 0;
					beam.Parent = rainbow
					tween:Create(beam, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CurveSize0 = radius * 4 / 3, CurveSize1 = radius * 4 / 3}):Play()
				end
			end
			local function snowflake(cf, size, lifetime)
				local part = anchor("LocalSnowflake", cf)
				local gui = Instance.new("BillboardGui");
				gui.Adornee = part;
				gui.Size = UDim2.fromScale(size, size)
				gui.LightInfluence = 0;
				gui.MaxDistance = 250;
				gui.Parent = part
				local function line(x1, y1, x2, y2, width)
					local dx, dy = x2 - x1, y2 - y1
					local bar = Instance.new("Frame");
					bar.AnchorPoint = Vector2.new(0.5, 0.5)
					bar.Position = UDim2.fromScale((x1 + x2) / 2, (y1 + y2) / 2)
					bar.Size = UDim2.fromScale(math.sqrt(dx * dx + dy * dy), width)
					bar.Rotation = math.deg(math.atan2(dy, dx));
					bar.BorderSizePixel = 0
					bar.BackgroundColor3 = Color3.fromRGB(235, 255, 255);
					bar.Parent = gui
					tween:Create(bar, TweenInfo.new(lifetime), { BackgroundTransparency = 1}):Play()
				end
				for i = 0, 2 do
					local a = i * math.pi / 3
					line(0.5 - math.cos(a) * 0.43, 0.5 - math.sin(a) * 0.43, 0.5 + math.cos(a) * 0.43, 0.5 + math.sin(a) * 0.43, 0.025)
				end
				for i = 0, 5 do
					local angle = i * math.pi / 3
					local x, y = 0.5 + math.cos(angle) * 0.24, 0.5 + math.sin(angle) * 0.24
					for _, side in ipairs({ -1, 1}) do
						local branch = angle + side * math.pi / 4
						line(x, y, x + math.cos(branch) * 0.16, y + math.sin(branch) * 0.16, 0.02)
					end
				end
				tween:Create(part, TweenInfo.new(lifetime), { CFrame = cf + Vector3.new(0, 1.2, 0)}):Play()
			end
			if frost then
				snowflake(pose * CFrame.new(0, 0.45, -1.2), 2.6, 3.1)
			end
			for i = 1, (frost and 8 or 4) do
				local angle = i * math.pi * 2 / (frost and 8 or 4)
				snowflake(pose * CFrame.new(math.cos(angle) * 2.1, -0.8 + math.random() * 4, math.sin(angle) * 1.4), 0.35 + math.random() * 0.2, 2.2 + math.random() * 0.6)
			end
			local highlight = Instance.new("Highlight");
			highlight.Adornee = clone
			highlight.FillColor = Color3.fromRGB(135, 230, 255);
			highlight.FillTransparency = 0.85
			highlight.OutlineColor = Color3.fromRGB(220, 250, 255);
			highlight.OutlineTransparency = 0.3;
			highlight.Parent = clone
			tween:Create(highlight, TweenInfo.new(3), { FillTransparency = 1, OutlineTransparency = 1}):Play()
			local sound = Instance.new("Sound");
			sound.Name = "IceCrack";
			sound.SoundId = "rbxassetid://41763367"
			sound.Volume = 0.8;
			sound.PlaybackSpeed = frost and 0.85 or 1.05;
			sound.RollOffMaxDistance = 120;
			sound.Parent = root;
			sound:Play()
			task.delay(3.2, function ()
				if not clone.Parent then
					return
				end
				for _, object in ipairs(clone:GetDescendants()) do
					if object:IsA("BasePart") or object:IsA("Decal") or object:IsA("Texture") then
						tween:Create(object, TweenInfo.new(0.8), { Transparency = 1}):Play()
					end
				end
			end)
		end
		function fx:renderAsset(clone, asset, container, trove)
			local root = clone:FindFirstChild("HumanoidRootPart") or clone.PrimaryPart
			if not root then
				return false
			end
			local visual = asset:Clone()
			if not visual then
				return false
			end
			trove:Add(visual)
			local objects = { visual}
			for _, object in ipairs(visual:GetDescendants()) do
				objects[#objects + 1] = object
			end
			for _, object in ipairs(objects) do
				if object:IsA("LuaSourceContainer") or object:IsA("JointInstance") or object:IsA("Constraint") or object:IsA("BodyMover") or object:IsA("RemoteEvent") or object:IsA("RemoteFunction") then
					object:Destroy()
				elseif object:IsA("BasePart") then
					object.Anchored = true;
					object.CanCollide = false;
					object.CanTouch = false;
					object.CanQuery = false
					object.LocalTransparencyModifier = 0
				end
			end
			local function place(object)
				if object:IsA("Model") then
					object:PivotTo(root.CFrame * object:GetPivot().Rotation)
				elseif object:IsA("BasePart") then
					local frame = root.CFrame
					if string.find(string.lower(object.Name), "ground", 1, true) then
						local params = RaycastParams.new();
						params.FilterType = Enum.RaycastFilterType.Exclude
						params.FilterDescendantsInstances = { clone, me.Character, container}
						local hit = workspace:Raycast(root.Position, Vector3.new(0, -15, 0), params)
						frame = CFrame.new(hit and hit.Position or root.Position - Vector3.new(0, 3, 0)) * root.CFrame.Rotation
					end
					object.CFrame = frame * object.CFrame.Rotation
				elseif object:IsA("Attachment") or object:IsA("ParticleEmitter") or object:IsA("Sound") then
					object.Parent = root
				else
					for _, child in ipairs(object:GetChildren()) do
						place(child)
					end
				end
			end
			visual.Parent = container
			place(visual)
			local rendered = false
			for _, object in ipairs(objects) do
				if object.Parent then
					if object:IsA("BasePart") and object.Transparency < 1 then
						rendered = true
					elseif object:IsA("ParticleEmitter") and object.Texture ~= "" then
						rendered = true
						local count = object:GetAttribute("EmitCount") or object:GetAttribute("emitCount") or 12
						count = type(count) == "number" and math.clamp(math.floor(count), 1, 80) or 12
						local delay = object:GetAttribute("EmitDelay")
						if type(delay) == "number" and delay > 0 then
							trove:Add(task.delay(math.min(delay, 3), function ()
								if object.Parent then
									object:Emit(count)
								end
							end))
						else
							object:Emit(count)
						end
					elseif object:IsA("Sound") and object.SoundId ~= "" then
						object:Play()
					elseif (object:IsA("Beam") or object:IsA("Trail")) and object.Enabled then
						rendered = true
					end
				end
			end
			return rendered
		end
		function fx:renderNormal(clone, id, container, trove)
			local asset = self:asset(id)
			if not asset then
				return false, 0
			end
			if not self.nativeRenderOnce and type(debug.getupvalues) == "function" and type(debug.info) == "function" then
				for _, value in pairs(debug.getupvalues(self.renderer.play)) do
					if type(value) == "function" then
						local name = debug.info(value, "n")
						if name == "getConfig" then
							self.nativeGetConfig = value
						elseif name == "renderOnce" then
							self.nativeRenderOnce = value
						end
					end
				end
			end
			if self.nativeRenderOnce and self.nativeGetConfig then
				local cycle = trove:Extend()
				local ok, success, duration = pcall(function ()
					local config = self.nativeGetConfig(id, asset)
					return self.nativeRenderOnce(clone, asset, id, config, cycle), math.clamp(config.Duration or 3, 2, 10)
				end)
				if ok and success then
					return true, duration
				end
				trove:Remove(cycle)
			end
			return self:renderAsset(clone, asset, container, trove), 4
		end
		function fx:play(body, id, preview)
			if app.Dead or not body or not body.Parent then
				return false
			end
			local customIce = id == "Frostbite" or id == "Freeze"
			if not customIce and not self:asset(id) then
				self:notice("El efecto original " .. id .. " no estÃ¡ disponible en este cliente.")
				return false
			end
			if not self.Trove then
				self.Trove = loadEffectModule("Packages", "Trove")
			end
			if not customIce and not self.renderer then
				self.renderer = loadEffectModule("Client", "Controllers", "UI", "BundlePreviewUI", "DeathEffectPreview")
			end
			if not self.folder or not self.folder.Parent then
				self.folder = Instance.new("Folder");
				self.folder.Name = "JuxhubLocalDeathEffects";
				self.folder.Parent = workspace
			end
			local archivable = body.Archivable
			body.Archivable = true
			local cloned, clone = pcall(function ()
				return body:Clone()
			end)
			body.Archivable = archivable
			if not cloned or not clone then
				error("No se pudo crear la copia local del personaje")
			end
			local root = clone:FindFirstChild("HumanoidRootPart") or clone.PrimaryPart
			if not root then
				clone:Destroy();
				return false
			end
			local rigParts = { HumanoidRootPart = true, Head = true, UpperTorso = true, LowerTorso = true, Torso = true, LeftUpperArm = true, LeftLowerArm = true, LeftHand = true, RightUpperArm = true, RightLowerArm = true, RightHand = true, LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true, RightUpperLeg = true, RightLowerLeg = true, RightFoot = true, ["Left Arm"] = true, ["Right Arm"] = true, ["Left Leg"] = true, ["Right Leg"] = true}
			for _, child in ipairs(clone:GetChildren()) do
				if child:IsA("Model") or (child:IsA("BasePart") and not rigParts[child.Name]) then
					child:Destroy()
				end
			end
			for _, object in ipairs(clone:GetDescendants()) do
				if object:IsA("Script") or object:IsA("LocalScript") or object:IsA("Tool") or object.Name == "__JUXLocalWeapon" or object.Name == "GunPartsFolder" or object.Name == "GunPartsFolder2" or object.Name == "KnifePartsFolder" or object:IsA("Sound") or object:IsA("ParticleEmitter") or object:IsA("Trail") or object:IsA("Beam") or object:IsA("Highlight") or object:IsA("BodyMover") or object.Name == "PatataHitbox" or object:IsA("BillboardGui") or object:IsA("HandleAdornment") or object:IsA("SelectionBox") or object:IsA("VectorForce") or object:IsA("LinearVelocity") or object:IsA("AngularVelocity") or object:IsA("AlignPosition") or object:IsA("AlignOrientation") then
					object:Destroy()
				elseif object:IsA("BasePart") then
					object.LocalTransparencyModifier = 0;
					object.CanCollide = false;
					object.CanTouch = false;
					object.CanQuery = false
					object.Anchored = object == root;
					object.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					object.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
				end
			end
			local humanoid = clone:FindFirstChildOfClass("Humanoid")
			if humanoid then
				humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
				humanoid.BreakJointsOnDeath = false;
				humanoid.RequiresNeck = false
			end
			clone.Name = "JuxhubLocalDeath_" .. id
			local container = Instance.new("Folder");
			container.Name = id;
			container.Parent = self.folder
			if preview then
				clone:PivotTo(body:GetPivot() * CFrame.new(4, 0, -6))
			end
			clone.Parent = container
			local trove = self.Trove.new()
			trove:Add(container)
			local record = { trove = trove, sounds = setmetatable({}, { __mode = "k"}), hidden = {}}
			local closed = false
			function record.cleanup()
				if closed then
					return
				end
				closed = true
				for part, original in pairs(record.hidden) do
					pcall(function ()
						if part.Parent and part.LocalTransparencyModifier == 1 then
							part.LocalTransparencyModifier = original
						end
					end)
				end
				for index, value in ipairs(fx.active) do
					if value == record then
						table.remove(fx.active, index);
						break
					end
				end
				trove:Destroy()
			end
			local function soundAdded(sound)
				if not sound:IsA("Sound") then
					return
				end
				if record.sounds[sound] ~= nil then
					return
				end
				local original = sound.Volume
				record.sounds[sound] = original
				sound.Volume = original * app.LocalDeathVolume / 100
			end
			trove:Add(container.DescendantAdded:Connect(soundAdded))
			if not preview then
				for _, part in ipairs(body:GetDescendants()) do
					if part:IsA("BasePart") then
						record.hidden[part] = part.LocalTransparencyModifier;
						part.LocalTransparencyModifier = 1
					end
				end
			end
			self.active[#self.active + 1] = record
			while #self.active > 4 do
				self.active[1].cleanup()
			end
			if customIce then
				local ok, err = pcall(self.renderIce, self, clone, id, container)
				if not ok then
					record.cleanup();
					error(err)
				end
				task.delay(4.4, record.cleanup)
				app.DeathEffectsError = nil
				return true
			end
			local ok, rendered, duration = pcall(self.renderNormal, self, clone, id, container, trove)
			if closed then
				return false
			end
			if not ok then
				record.cleanup();
				error(rendered)
			end
			if not rendered then
				record.cleanup();
				self:notice("Ese efecto no tiene recursos visuales cargados.");
				return false
			end
			task.delay(duration, record.cleanup)
			app.DeathEffectsError = nil
			return true
		end
		function fx:updateSounds()
			for _, record in ipairs(self.active) do
				for sound, original in pairs(record.sounds) do
					if sound.Parent then
						sound.Volume = original * app.LocalDeathVolume / 100
					end
				end
			end
		end
		function fx:handleDeath(victim, body, killer)
			if app.Dead or killer ~= me or victim == me or not body or self.seen[body] then
				return
			end
			local id
			if app.LocalExclusiveDeathEnabled then
				id = app.LocalExclusiveDeathChoice
			elseif app.LocalDeathEnabled then
				id = app.LocalDeathChoice
			end
			if not id then
				return
			end
			self.seen[body] = true
			local generation = self.generation
			task.spawn(function ()
				local untilAt = os.clock() + 1
				while not body.Parent and not app.Dead and os.clock() < untilAt do
					task.wait()
				end
				if app.Dead or not body.Parent or self.generation ~= generation or (not app.LocalDeathEnabled and not app.LocalExclusiveDeathEnabled) then
					return
				end
				local ok, err = pcall(self.play, self, body, id, false)
				if not ok then
					self:notice(tostring(err))
				end
			end)
		end
		function fx:installNativeGate(remotes)
			if type(getconnections) ~= "function" or type(hookfunction) ~= "function" or type(debug.getupvalues) ~= "function" or type(debug.info) ~= "function" then
				self:notice("Tu ejecutor no permite bloquear el efecto original del juego.")
				return
			end
			local gate = _G.JUXHUB_PLUS_NativeDeathGate
			if type(gate) ~= "table" or gate.player ~= me then
				gate = { player = me, blocked = setmetatable({}, { __mode = "k"}), scopes = setmetatable({}, { __mode = "k"}), hooked = setmetatable({}, { __mode = "k"})}
				_G.JUXHUB_PLUS_NativeDeathGate = gate
			end
			gate.owner = self;
			self.nativeGate = gate
			local function helper(target, name)
				if gate.hooked[target] then
					return
				end
				local original
				if name == "getDeathEffectSetting" then
					original = hookfunction(target, function (...)
						if gate.owner and gate.scopes[coroutine.running()] then
							return "Disabled"
						end
						return original(...)
					end)
				else
					original = hookfunction(target, function (body, ...)
						if gate.owner and gate.blocked[body] then
							return
						end
						return original(body, ...)
					end)
				end
				gate.hooked[target] = true
			end
			for _, eventName in ipairs({ "DestroyBody", "ApplyDeathEffect", "PlayFinisher"}) do
				local remote = remotes[eventName]
				if remote then
					for _, connection in ipairs(getconnections(remote.OnClientEvent)) do
						local callback = connection.Function
						if type(callback) == "function" and not gate.hooked[callback] and string.find(debug.info(callback, "s"), "LegacyClientScripts.DestroyBody", 1, true) then
							for _, value in pairs(debug.getupvalues(callback)) do
								if type(value) == "function" then
									local name = debug.info(value, "n")
									if name == "getDeathEffectSetting" or name == "emitMarkedDeathEffectParticles" or name == "spawnJellyCosmetic" or name == "playFinisherVisual" then
										helper(value, name)
									end
								end
							end
							if eventName == "DestroyBody" then
								local original
								original = hookfunction(callback, function (victim, body, killer, ...)
									local owner = gate.owner
									if not owner or killer ~= gate.player or victim == gate.player or not body then
										return original(victim, body, killer, ...)
									end
									gate.blocked[body] = true
									local good, problem = pcall(owner.handleDeath, owner, victim, body, killer)
									if not good then
										owner:notice(tostring(problem))
									end
									if body:GetAttribute("JellyHeld") then
										body:SetAttribute("JellyHeld", false)
									end
									local thread = coroutine.running()
									local previous = gate.scopes[thread] gate.scopes[thread] = true
									local result = table.pack(pcall(original, victim, body, killer, ...))
									gate.scopes[thread] = previous
									if not result[1] then
										error(result[2], 0)
									end
									return table.unpack(result, 2, result.n)
								end)
								gate.hooked[callback] = true
							end
						end
					end
				end
			end
		end
		function fx:start()
			if self.connection then
				return
			end
			local ok, remotes = pcall(function ()
				return loadEffectModule("Shared", "Remotes")
			end)
			if not ok or not remotes.DestroyBody then
				self:notice("No cargÃ³ el evento de muerte del juego.");
				return
			end
			local ready, problem = pcall(function ()
				self.Trove = self.Trove or loadEffectModule("Packages", "Trove")
				self.renderer = self.renderer or loadEffectModule("Client", "Controllers", "UI", "BundlePreviewUI", "DeathEffectPreview")
				self:installNativeGate(remotes)
			end)
			if not ready then
				self:notice(tostring(problem))
			end
			self.connection = connect(remotes.DestroyBody.OnClientEvent, function (victim, body, killer)
				self:handleDeath(victim, body, killer)
			end)
			local skins = Replicated:FindFirstChild("ReplicatedSkins")
			if skins then
				self.assetsConnection = connect(skins.DescendantAdded, function (asset)
					if self.refreshPending then
						return
					end
					self.refreshPending = true
					task.delay(0.25, function ()
						self.refreshPending = false
						if not app.Dead and self.dropdown then
							self.dropdown:Refresh(self:catalogue())
						end
					end)
				end)
			end
		end
		function fx:stop()
			if self.nativeGate and self.nativeGate.owner == self then
				self.nativeGate.owner = nil
			end
			if self.connection then
				self.connection:Disconnect();
				self.connection = nil
			end
			if self.assetsConnection then
				self.assetsConnection:Disconnect();
				self.assetsConnection = nil
			end
			self:clear()
			if self.folder then
				self.folder:Destroy();
				self.folder = nil
			end
			for _, asset in pairs(self.assets) do
				asset:Destroy()
			end
			table.clear(self.assets)
		end
		function fx:setEnabled(exclusive, value)
			if app.Dead then
				return
			end
			local field = exclusive and "LocalExclusiveDeathEnabled" or "LocalDeathEnabled"
			local view = exclusive and self.ExclusiveToggle or self.NormalToggle
			if value and game.GameId ~= 7219654364 then
				app[field] = false
				self:notice("Estos efectos son para Asesinos VS Policias.")
				task.defer(function ()
					if view and not Window.Destroyed then
						view:Set(false)
					end
				end)
				return
			end
			app[field] = value == true
			if value then
				local other = exclusive and "LocalDeathEnabled" or "LocalExclusiveDeathEnabled"
				app[other] = false
				local toggle = exclusive and self.NormalToggle or self.ExclusiveToggle
				if toggle then
					toggle:Set(false)
				end
				self:start()
				if not self.connection then
					app[field] = false
					task.defer(function ()
						if view and not Window.Destroyed then
							view:Set(false)
						end
					end)
				end
			end
			self:clear()
			save()
		end
		function fx:test(exclusive)
			local id = exclusive and app.LocalExclusiveDeathChoice or app.LocalDeathChoice
			local ok, err = pcall(self.play, self, me.Character, id, true)
			if not ok then
				self:notice(tostring(err))
			end
		end
		function fx:addUI(tab)
			local choices = self:catalogue()
			local selected
			for label, id in pairs(self.labels) do
				if id == app.LocalDeathChoice then
					selected = label;
					break
				end
			end
			selected = selected or choices[1]
			if self.labels[selected] then
				app.LocalDeathChoice = self.labels[selected]
			end
			local box = tab:Section({ Title = "Efectos de muerte", Box = true, Opened = true})
			self.NormalToggle = box:Toggle({ Title = "Efectos de muerte", Value = false, Callback = function (value)
				self:setEnabled(false, value)
			end,})
			self.dropdown = box:Dropdown({ Title = "Efecto", Values = choices, Value = selected, Multi = false, AllowNone = false, Callback = function (value)
				if not app.Dead and self.labels[value] then
					app.LocalDeathChoice = self.labels[value];
					self:clear()
				end
			end,})
			box:Slider({ Title = "Volumen", Value = { Min = 0, Max = 100, Default = 100}, Step = 1, Callback = function (value)
				if not app.Dead and type(value) == "number" and value == value then
					app.LocalDeathVolume = math.clamp(value, 0, 100);
					self:updateSounds()
				end
			end,})
			box:Button({ Title = "Probar efecto", Callback = function ()
				self:test(false)
			end})
			local exclusive = tab:Section({ Title = "Exclusivos", Box = true, Opened = true})
			self.ExclusiveToggle = exclusive:Toggle({ Title = "Efectos exclusivos", Value = false, Callback = function (value)
				self:setEnabled(true, value)
			end,})
			exclusive:Dropdown({ Title = "Efecto exclusivo", Values = { "Hipotermia (Frostbite)", "Freeze"}, Value = "Hipotermia (Frostbite)", Multi = false, AllowNone = false, Callback = function (value)
				if not app.Dead then
					app.LocalExclusiveDeathChoice = value == "Freeze" and "Freeze" or "Frostbite";
					self:clear()
				end
			end,})
			exclusive:Button({ Title = "Probar exclusivo", Callback = function ()
				self:test(true)
			end})
		end
	end
	local EffectsTab = Window:Tab({ Title = "Efectos", Icon = "sparkles"})
	app.LocalDeathFX:addUI(EffectsTab)
	app.LocalDeathFX:start()
	CleanupTasks[#CleanupTasks + 1] = function ()
		if app.Dead then
			return
		end
		app.Dead = true
		app.LocalDeathFX:stop()
		for _, Connection in ipairs(app.Connections) do
			Connection:Disconnect()
		end
		table.clear(app.Connections)
	end
end do
	local RS = game:GetService("ReplicatedStorage")
	local Run = game:GetService("RunService")
	local tab = Window:Tab({ Title = "Armas", Icon = "swords"})
	local dead = false
	local catalog = { Gun = {}, Knife = {}}
	local cache = { Gun = {}, Knife = {}}
	local cacheRevision = 0
	local selected = { Gun = "Original", Knife = "Original"}
	local enabled = { Gun = false, Knife = false}
	local displays = {}
	local iconOriginals = {}
	local timer = 0
	local function notice(message)
		WindUI:Notify({ Title = "Armas locales", Content = message, Duration = 5})
	end
	local item = RS:FindFirstChild("Shared")
	item = item and item:FindFirstChild("Item")
	for kind, moduleName in pairs({ Gun = "Guns", Knife = "Knives"}) do
		local module = item and item:FindFirstChild(moduleName)
		if module then
			local ok, data = pcall(require, module)
			if ok and type(data) == "table" then
				for id, entry in pairs(data) do
					if type(id) == "string" and type(entry) == "table" and entry.ItemType == kind then
						catalog[kind][id] = entry
					end
				end
			end
		end
	end
	local function knifeBindOffsets(source, handle)
		local links = {}
		local function link(a, b, offset)
			local list = links[a] or {};
			links[a] = list
			list[#list + 1] = { part = b, offset = offset}
		end
		for _, joint in ipairs(source:GetDescendants()) do
			if joint:IsA("JointInstance") then
				local a, b = joint.Part0, joint.Part1
				if a and b and a:IsDescendantOf(source) and b:IsDescendantOf(source) then
					local offset = joint.C0 * joint.C1:Inverse()
					link(a, b, offset);
					link(b, a, offset:Inverse())
				end
			end
		end
		local offsets = { [handle] = CFrame.identity}
		local queue = { handle}
		local index = 1
		while index <= #queue do
			local part = queue[index];
			index += 1
			for _, edge in ipairs(links[part] or {}) do
				if not offsets[edge.part] then
					offsets[edge.part] = offsets[part] * edge.offset
					queue[#queue + 1] = edge.part
				end
			end
		end
		return offsets
	end
	local function snapshot(source, kind)
		local handle = source:FindFirstChild("Handle")
		if not handle or not handle:IsA("BasePart") then
			return nil
		end
		local bindOffsets = kind == "Knife" and knifeBindOffsets(source, handle)
		local template = Instance.new("Model")
		template.Name = "JUXLocalWeaponTemplate"
		local offsets = {}
		for _, part in ipairs(source:GetDescendants()) do
			if part:IsA("BasePart") then
				local ok, copy = pcall(function ()
					return part:Clone()
				end)
				if ok and copy then
					for _, child in ipairs(copy:GetDescendants()) do
						if child:IsA("LuaSourceContainer") or child:IsA("BasePart") or child:IsA("JointInstance") or child:IsA("Constraint") or child:IsA("BodyMover") or child:IsA("Sound") or child:IsA("Beam") or child:IsA("Trail") or child:IsA("RemoteEvent") or child:IsA("RemoteFunction") or child:IsA("BindableEvent") or child:IsA("BindableFunction") then
							child:Destroy()
						end
					end
					copy.Anchored = true;
					copy.CanCollide = false;
					copy.CanTouch = false
					copy.CanQuery = false;
					copy.Massless = true;
					copy.LocalTransparencyModifier = 0
					copy:SetAttribute("JUXPartIndex", #offsets + 1)
					copy.Parent = template
					offsets[#offsets + 1] = { part = copy, offset = bindOffsets and bindOffsets[part] or handle.CFrame:ToObjectSpace(part.CFrame)}
				end
			end
		end
		if #offsets == 0 then
			template:Destroy();
			return nil
		end
		local low, high
		for _, entry in ipairs(offsets) do
			if entry.part.Transparency < 1 then
				local half = entry.part.Size * 0.5
				for _, x in ipairs({ -1, 1}) do
					for _, y in ipairs({ -1, 1}) do
						for _, z in ipairs({ -1, 1}) do
							local point = entry.offset:PointToWorldSpace(Vector3.new(half.X * x, half.Y * y, half.Z * z))
							low = low and low:Min(point) or point
							high = high and high:Max(point) or point
						end
					end
				end
			end
		end
		return { model = template, parts = offsets, grip = source.Grip, center = low and (low + high) * 0.5 or Vector3.zero}
	end
	local function collect(source)
		if not source:IsA("Tool") then
			return
		end
		for _, kind in ipairs({ "Gun", "Knife"}) do
			if catalog[kind][source.Name] and not cache[kind][source.Name] then
				local ok, result = pcall(snapshot, source, kind)
				if ok and result then
					cache[kind][source.Name] = result
					cacheRevision += 1
				end
			end
		end
	end
	local function scan()
		local replicated = RS:FindFirstChild("ReplicatedSkins")
		local weapons = replicated and replicated:FindFirstChild("Weapons")
		if weapons then
			for _, source in ipairs(weapons:GetChildren()) do
				collect(source)
			end
		end
		for _, person in ipairs(Players:GetPlayers()) do
			for _, root in pairs({ person.Character, person:FindFirstChildOfClass("Backpack")}) do
				for _, source in ipairs(root:GetChildren()) do
					collect(source)
				end
			end
		end
	end
	local function restore(record)
		for object, properties in pairs(record.hidden) do
			pcall(function ()
				for property, value in pairs(properties) do
					object[property] = value
				end
			end)
		end
		record.model:Destroy()
	end
	local function clear(kind)
		for target, record in pairs(displays) do
			if not kind or record.kind == kind then
				restore(record);
				displays[target] = nil
			end
		end
	end
	local function hide(record)
		for _, object in ipairs(record.target:GetDescendants()) do
			if not record.hidden[object] then
				if object:IsA("BasePart") then
					record.hidden[object] = { LocalTransparencyModifier = object.LocalTransparencyModifier, Transparency = object.Transparency}
				elseif object:IsA("ParticleEmitter") or object:IsA("Beam") or object:IsA("Trail") or object:IsA("Light") then
					record.hidden[object] = { Enabled = object.Enabled};
					object.Enabled = false
				elseif object:IsA("Decal") or object:IsA("Texture") then
					record.hidden[object] = { Transparency = object.Transparency};
					object.Transparency = 1
				end
			end
			if object:IsA("BasePart") then
				object.LocalTransparencyModifier = 1;
				object.Transparency = 1
			elseif object:IsA("ParticleEmitter") or object:IsA("Beam") or object:IsA("Trail") or object:IsA("Light") then
				object.Enabled = false
			elseif object:IsA("Decal") or object:IsA("Texture") then
				object.Transparency = 1
			end
		end
	end
	local function toolKind(tool)
		for _, kind in ipairs({ "Gun", "Knife"}) do
			if catalog[kind][tool.Name] then
				return kind
			end
		end
		return nil
	end
	local function placement(entry, kind)
		if typeof(entry.Placement) == "CFrame" then
			return entry.Placement
		end
		local rotation
		if entry.Orientation then
			local a = entry.Orientation;
			rotation = CFrame.fromOrientation(a.X, a.Y, a.Z)
		elseif entry.Angles then
			local a = entry.Angles;
			rotation = CFrame.Angles(a.X, a.Y, a.Z)
		end
		if entry.Offset and rotation then
			local p = entry.Offset;
			return CFrame.new(p.X, p.Y, p.Z) * rotation
		end
		return kind == "Gun" and CFrame.new(1.26, -1.5, 0.2) * CFrame.Angles(math.rad(150), 0, 0) or CFrame.new(-1.2, -1.3, 0.2) * CFrame.Angles(math.rad(-65), 0, -math.pi)
	end
	local function findMount(character, handle, target, joints)
		for _, object in ipairs(joints or character:GetDescendants()) do
			if object:IsA("JointInstance") and object.Part1 == handle and object.Part0 and object.Part0:IsDescendantOf(character) and not object.Part0:IsDescendantOf(target) then
				return object
			end
		end
		return nil
	end
	local function syncIcons()
		local present = {}
		for _, root in pairs({ Player.Character, Player:FindFirstChildOfClass("Backpack")}) do
			for _, tool in ipairs(root:GetChildren()) do
				if tool:IsA("Tool") then
					local kind = toolKind(tool)
					local entry = kind and enabled[kind] and cache[kind][selected[kind]] and catalog[kind][selected[kind]]
					if entry and type(entry.Image) == "string" then
						present[tool] = true
						if iconOriginals[tool] == nil then
							iconOriginals[tool] = tool.TextureId
						end
						if tool.TextureId ~= entry.Image then
							tool.TextureId = entry.Image
						end
					end
				end
			end
		end
		for tool, texture in pairs(iconOriginals) do
			if not present[tool] then
				pcall(function ()
					tool.TextureId = texture
				end)
				iconOriginals[tool] = nil
			end
		end
	end
	local function weaponFrame(record)
		local mount = record.mount
		if not mount or not mount.Parent or not mount.Part0 then
			return nil
		end
		if record.isTool then
			local transform = mount:IsA("Motor6D") and mount.Transform or CFrame.identity
			return mount.Part0.CFrame * mount.C0 * transform * record.grip:Inverse()
		end
		return mount.Part0.CFrame * record.placement
	end
	local function getTargets()
		local result = {}
		local character = Player.Character
		if not character then
			return result
		end
		local joints = character:GetDescendants()
		local equipped = {}
		for _, child in ipairs(character:GetChildren()) do
			if child:IsA("Tool") then
				local kind = toolKind(child)
				if kind then
					equipped[kind] = true
				end
			end
		end
		for _, child in ipairs(character:GetChildren()) do
			local kind
			local handle
			if child:IsA("Tool") then
				kind = toolKind(child);
				handle = child:FindFirstChild("Handle")
			elseif child.Name == "GunPartsFolder" or child.Name == "GunPartsFolder2" then
				kind = "Gun";
				handle = child:FindFirstChild(child.Name == "GunPartsFolder2" and "GunDisplay2" or "GunDisplay")
			elseif child.Name == "KnifePartsFolder" then
				kind = "Knife";
				handle = child:FindFirstChild("KnifeDisplay")
			end
			if kind and handle and handle:IsA("BasePart") then
				local mount = findMount(character, handle, child, joints)
				result[child] = { kind = kind, handle = handle, mount = mount, isTool = child:IsA("Tool"), show = mount ~= nil and (child:IsA("Tool") or not equipped[kind]), mirror = child.Name == "GunPartsFolder2"}
			end
		end
		return result
	end
	local function reconcile()
		syncIcons()
		local targets = getTargets()
		for target, record in pairs(displays) do
			local info = targets[target]
			if not info or not enabled[record.kind] or selected[record.kind] ~= record.id or info.handle ~= record.handle or info.show ~= record.show or info.mount ~= record.mount then
				restore(record);
				displays[target] = nil
			end
		end
		for target, info in pairs(targets) do
			local id = selected[info.kind]
			local template = enabled[info.kind] and cache[info.kind][id]
			if template and not displays[target] then
				local model = info.show and template.model:Clone() or Instance.new("Model")
				local parts = {}
				for _, part in ipairs(model:GetChildren()) do
					local index = part:GetAttribute("JUXPartIndex")
					parts[#parts + 1] = { part = part, offset = template.parts[index].offset}
				end
				model.Name = "__JUXLocalWeapon"
				local entry = catalog[info.kind][id]
				local holster = placement(entry, info.kind)
				if info.mirror then
					local p = holster.Position
					holster = holster.Rotation + Vector3.new(-p.X, p.Y, p.Z)
				end
				if entry.CenterPivot then
					holster = holster * CFrame.new(-template.center)
				end
				local record = { kind = info.kind, id = id, target = target, handle = info.handle, model = model, show = info.show, parts = parts, hidden = {}, mount = info.mount, isTool = info.isTool, grip = template.grip, placement = holster}
				local frame = weaponFrame(record)
				for _, partInfo in ipairs(parts) do
					partInfo.part.CFrame = frame * partInfo.offset
				end
				model.Parent = Player.Character
				displays[target] = record
				hide(record)
			end
		end
	end
	local boxes = {}
	local function choices(kind)
		local values = { "Original"}
		local map = { Original = "Original"}
		for id in pairs(cache[kind]) do
			local entry = catalog[kind][id]
			local label = tostring(entry.ItemName or id) .. " [" .. id .. "]"
			map[label] = id;
			values[#values + 1] = label
		end
		table.sort(values, function (a, b)
			if a == "Original" then
				return b ~= "Original"
			end
			if b == "Original" then
				return false
			end
			return string.lower(a) < string.lower(b)
		end)
		return values, map
	end
	local ok, problem = pcall(scan)
	if not ok then
		warn("JUXHUB Armas: " .. tostring(problem))
	end
	if type(getnilinstances) == "function" then
		pcall(function ()
			for _, source in ipairs(getnilinstances()) do
				collect(source)
			end
		end)
	end
	for _, kind in ipairs({ "Gun", "Knife"}) do
		local box = tab:Section({ Title = kind == "Gun" and "Pistolas (locales)" or "Cuchillos (locales)", Box = true, Opened = true})
		local values, map = choices(kind)
		local state = { map = map}
		boxes[kind] = state
		box:Toggle({ Title = kind == "Gun" and "Pistolas (locales)" or "Cuchillos (locales)", Value = false, Callback = function (value)
			if dead then
				return
			end
			enabled[kind] = value == true
			clear(kind)
			reconcile()
		end,})
		state.dropdown = box:Dropdown({ Title = kind == "Gun" and "Pistola" or "Cuchillo", Values = values, Value = "Original", Multi = false, AllowNone = false, Callback = function (value)
			if dead then
				return
			end
			local id = state.map[value]
			if not id then
				return
			end
			if id ~= "Original" and not cache[kind][id] then
				notice("Ese modelo no esta disponible en tu cliente. Conservas tu apariencia actual.")
				return
			end
			selected[kind] = id
			clear(kind)
			reconcile()
		end,})
	end
	tab:Paragraph({ Title = "Nota", Desc = "Solo tu ves el cambio. La lista muestra los modelos cargados en tu cliente y agrega otros cuando aparecen. No cambia tu inventario.",})
	local listedRevision = cacheRevision
	local function refreshLists()
		if dead then
			return
		end
		for kind, state in pairs(boxes) do
			local values, map = choices(kind);
			state.map = map
			state.dropdown:Refresh(values)
			if not state.dropdown.JUXPendingConfig then
				for label, id in pairs(map) do
					if id == selected[kind] then
						state.dropdown:Select(label);
						break
					end
				end
			end
		end
		listedRevision = cacheRevision
	end
	tab:Button({ Title = "Actualizar lista", Callback = function ()
		if dead then
			return
		end
		scan();
		refreshLists()
	end})
	local renderName = "JUXLocalWeapons_" .. tostring(os.clock())
	Run:BindToRenderStep(renderName, Enum.RenderPriority.Last.Value + 1, function (dt)
		if dead then
			return
		end
		timer += dt
		if timer >= 0.35 then
			timer = 0
			local good, err = pcall(function ()
				scan()
				if listedRevision ~= cacheRevision then
					refreshLists()
				end
			end)
			if not good then
				warn("JUXHUB Armas: " .. tostring(err))
			end
		end
		local hasGun = enabled.Gun and cache.Gun[selected.Gun]
		local hasKnife = enabled.Knife and cache.Knife[selected.Knife]
		if not hasGun and not hasKnife and next(displays) == nil and next(iconOriginals) == nil then
			return
		end
		reconcile()
		for _, record in pairs(displays) do
			if record.handle.Parent and record.model.Parent then
				hide(record)
				local frame = weaponFrame(record)
				if frame then
					for _, entry in ipairs(record.parts) do
						entry.part.CFrame = frame * entry.offset
					end
				end
			end
		end
	end)
	CleanupTasks[#CleanupTasks + 1] = function ()
		if dead then
			return
		end
		dead = true;
		Run:UnbindFromRenderStep(renderName);
		clear()
		for tool, texture in pairs(iconOriginals) do
			pcall(function ()
				tool.TextureId = texture
			end)
		end
		table.clear(iconOriginals)
		for _, items in pairs(cache) do
			for _, template in pairs(items) do
				template.model:Destroy()
			end
		end
	end
end do
	local tab = Window:Tab({ Title = "Sonidos kill", Icon = "volume-2"})
	local box = tab:Section({ Title = "Sonidos kill", Box = true, Opened = true})
	local RS = game:GetService("ReplicatedStorage")
	local SoundService = game:GetService("SoundService")
	local ids = { timido = "138546243932567", hello = "80688790348674", ["Ana Ana"] = "103982854252057", ["tu no pegas nada"] = "104085637475590", mamarre = "4595856604", loserr = "118487129650020", enriquee = "110825621740365", ["te humillastes"] = "87782026657231"}
	local names = { "timido", "hello", "Ana Ana", "tu no pegas nada", "mamarre", "loserr", "enriquee", "te humillastes"}
	local state = { Enabled = false, Closed = false}
	local selected = "timido"
	local volume = 70
	local sound = Instance.new("Sound")
	sound.Name = "JUXKillSound";
	sound.SoundId = "rbxassetid://" .. ids[selected] sound.Volume = volume / 100;
	sound.Parent = SoundService
	local remotes, match
	local connection
	local toggle
	local gate
	local seen = setmetatable({}, { __mode = "k"})
	local function play()
		if state.Closed then
			return
		end
		sound:Stop();
		sound.SoundId = "rbxassetid://" .. ids[selected] sound.Volume = volume / 100;
		sound.TimePosition = 0;
		sound:Play()
	end
	local function ownKill(killer, victim)
		if state.Closed or not state.Enabled or killer ~= Player or victim == Player or typeof(victim) ~= "Instance" or not victim:IsA("Player") then
			return
		end
		if match and type(match.sameTeam) == "function" then
			local ok, same = pcall(match.sameTeam, victim, Player)
			if ok and same then
				return
			end
		end
		local previous = seen[victim]
		local now = os.clock()
		if previous and previous.Character == victim.Character and now - previous.At < 0.5 then
			return
		end
		seen[victim] = { Character = victim.Character, At = now}
		play()
	end
	local function prepare()
		assert(type(getconnections) == "function" and type(hookfunction) == "function" and type(debug.info) == "function", "El ejecutor no permite reemplazar el sonido original.")
		remotes = remotes or require(RS.Shared.Remotes)
		assert(remotes.Killed and remotes.PlayKillSound, "No cargaron los sonidos de baja.")
		if not match then
			pcall(function ()
				match = require(RS.Client.Modules.MatchState)
			end)
		end
		gate = _G.JUXHUB_PLUS_KillSoundGate
		if type(gate) ~= "table" or gate.Game ~= game then
			gate = { Game = game, Hooked = setmetatable({}, { __mode = "k"})}
			_G.JUXHUB_PLUS_KillSoundGate = gate
		end
		local found = false
		for _, listener in ipairs(getconnections(remotes.PlayKillSound.OnClientEvent)) do
			local callback = listener.Function
			if type(callback) == "function" then
				local source = debug.info(callback, "s")
				if gate.Hooked[callback] or type(source) == "string" and source:find("LegacyClientScripts.KillSoundHandler", 1, true) then
					if not gate.Hooked[callback] then
						local original
						original = hookfunction(callback, function (...)
							local owner = gate.Owner
							if owner and owner.Enabled and not owner.Closed then
								return
							end
							return original(...)
						end)
						gate.Hooked[callback] = true
					end
					found = true
				end
			end
		end
		assert(found, "No se encontrÃ³ el sonido original de baja.")
		gate.Owner = state
		if not connection then
			connection = remotes.Killed.OnClientEvent:Connect(ownKill)
		end
	end
	toggle = box:Toggle({ Title = "Sonidos kill", Value = false, Callback = function (value)
		state.Enabled = false;
		sound:Stop();
		table.clear(seen)
		if value then
			local ok, problem = pcall(prepare)
			if ok then
				state.Enabled = true
			else
				warn("JUXHUB Sonidos kill: " .. tostring(problem))
				WindUI:Notify({ Title = "Sonidos kill", Content = "No se pudo reemplazar el sonido original.", Duration = 4})
				task.defer(function ()
					if not state.Closed and toggle then
						toggle:Set(false)
					end
				end)
			end
		end
	end})
	box:Dropdown({ Title = "Sonido", Values = names, Value = "timido", Multi = false, AllowNone = false, Callback = function (value)
		if ids[value] then
			selected = value;
			sound:Stop();
			sound.SoundId = "rbxassetid://" .. ids[value]
		end
	end,})
	box:Slider({ Title = "Volumen", Step = 1, Value = { Min = 0, Max = 100, Default = 70}, Callback = function (value)
		volume = math.clamp(value, 0, 100);
		sound.Volume = volume / 100
	end,})
	box:Button({ Title = "Escuchar audio", Callback = play})
	task.spawn(function ()
		local assets = {}
		for _, id in pairs(ids) do
			assets[#assets + 1] = "rbxassetid://" .. id
		end
		pcall(function ()
			game:GetService("ContentProvider"):PreloadAsync(assets)
		end)
	end) do
		local musicBox = tab:Section({ Title = "MÃºsica", Box = true, Opened = true})
		local songs = { triste = "83707813531588", amorr = "87482032870974", aparantemente = "99570200535378", ["de noche y dia"] = "93886524603751", ["estoy pa ti"] = "129266767571681", honey = "88885809277156", ["pasa la manguera"] = "133446349438611", closer = "105805359959447"}
		local choices = { "triste", "amorr", "aparantemente", "de noche y dia", "estoy pa ti", "honey", "pasa la manguera", "closer"}
		local playing, closed = false, false
		local current = 1
		local songSelector
		local track = Instance.new("Sound")
		track.Name = "JUXMusic";
		track.Looped = false;
		track.Volume = 0.5
		track.SoundId = "rbxassetid://" .. songs.triste;
		track.Parent = SoundService
		musicBox:Toggle({ Title = "MÃºsica", Value = false, Callback = function (value)
			if closed then
				return
			end
			playing = value == true
			if playing then
				track:Play()
			else
				track:Stop()
			end
		end})
		songSelector = musicBox:Dropdown({ Title = "CanciÃ³n", Values = choices, Value = "triste", Multi = false, AllowNone = false, Callback = function (value)
			if closed or not songs[value] then
				return
			end
			current = table.find(choices, value) or current
			track:Stop();
			track.SoundId = "rbxassetid://" .. songs[value];
			track.TimePosition = 0
			if playing then
				track:Play()
			end
		end,})
		musicBox:Slider({ Title = "Volumen", Step = 1, Value = { Min = 0, Max = 100, Default = 50}, Callback = function (value)
			if not closed then
				track.Volume = math.clamp(value, 0, 100) / 100
			end
		end,})
		local ended = track.Ended:Connect(function ()
			if not closed and playing then
				songSelector:Select(choices[current % #choices + 1])
			end
		end)
		CleanupTasks[#CleanupTasks + 1] = function ()
			closed = true;
			playing = false;
			ended:Disconnect();
			track:Destroy()
		end
	end
	CleanupTasks[#CleanupTasks + 1] = function ()
		state.Closed = true;
		state.Enabled = false
		if connection then
			connection:Disconnect()
		end
		if gate and gate.Owner == state then
			gate.Owner = nil
		end
		sound:Destroy();
		table.clear(seen)
	end
end do
	local tab = Window:Tab({ Title = "Kill TP", Icon = "crosshair"})
	local box = tab:Section({ Title = "Kill TP", Box = true, Opened = true})
	local runningStop
	local tpSpeed = 50
	local refreshTPSpeed
	local function tpInterval()
		return 0.075 * (50 / tpSpeed)
	end
	local closed = false
	local function suspendAimbot()
		for _, entry in ipairs(Preferences.Entries) do
			if entry.Kind == "Toggle" and entry.Key:sub(1, 7) == "Aimbot/" and entry.Widget and entry.Widget.Value == true then
				entry.Widget:Set(false)
			end
		end
	end
	local function startKillTP()
		local env = getgenv()
		local Players = game:GetService("Players")
		local Run = game:GetService("RunService")
		local Input = game:GetService("UserInputService")
		local Replicated = game:GetService("ReplicatedStorage")
		local me = Players.LocalPlayer
		assert(game.GameId == 7219654364, "Este ragebot es para Asesinos VS PolicÃ­as.")
		assert(type(hookmetamethod) == "function" and type(getcallingscript) == "function" and type(getnamecallmethod) == "function" and type(newcclosure) == "function", "Faltan funciones del ejecutor")
		local client = assert(Replicated:FindFirstChild("Client"), "No cargÃ³ Client")
		local modules = assert(client:FindFirstChild("Modules"), "No cargaron los mÃ³dulos")
		local Match = require(assert(modules:FindFirstChild("MatchState"), "No cargÃ³ MatchState"))
		local app = { Dead = false, Ragebot = true, RageMode = "cheaters", RageCheaters = true, RageNormal = false, GodEnabled = false, GodRadius = 20, Silent = false, AutoShot = false, AutoFire = true, AutoPart = "Cabeza", Mode = "Cabeza", NextAutoShot = 0}
		local nextAutoScan = 0
		local function alive(player)
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not hum or hum.Health <= 0 then
				return nil
			end
			local participant = Match.getParticipant(player)
			if not participant or participant.Alive == false then
				return nil
			end
			return char
		end
		local function enemy(player)
			if player == me or not Match.sameGame(player, me) then
				return nil
			end
			local ourTeam, theirTeam = Match.getTeamId(me), Match.getTeamId(player)
			if ourTeam == nil or theirTeam == nil or ourTeam == theirTeam or Match.sameTeam(player, me) then
				return nil
			end
			return alive(player)
		end
		local function countdownRound()
			local round = Match.getGame(me)
			local participant = Match.getParticipant(me)
			if round and participant and participant.Alive ~= false and round.Phase == "InGame" and round.RoundStarted == true and round.CurrentRoundEnded ~= true and type(round.RoundStartCounter) == "number" and round.RoundStartCounter >= 0 then
				return round
			end
		end
		local rageTargetRoot
		local updateRageStrike, stopRageStrike
		local godState
		local function stopGodMode()
			if stopRageStrike then
				stopRageStrike()
			end
			godState = nil
			app.RageNormalPhase = nil;
			app.RageNormalReadyAt = nil
		end
		local function updateGodTerrain(state, root, hum, now)
			local maps = workspace:FindFirstChild("ActiveMaps")
			local id = Match.getMatchId(me)
			local map = maps and id and maps:FindFirstChild(tostring(id))
			if not map then
				app.GodModeError = "Esperando el mapa de la ronda.";
				return false
			end
			if state.map ~= map or now >= (state.mapScanAt or 0) then
				if state.map ~= map then
					state.sectorVisits = {};
					state.zoneVisits = {}
				end
				state.map = map;
				state.mapScanAt = now + 3;
				state.zones = {}
				local folder = map:FindFirstChild("ItemSpawnZones") or map:FindFirstChild("ItemSpawnZonesTest")
				if folder then
					for _, part in ipairs(folder:GetDescendants()) do
						if part:IsA("BasePart") then
							state.zones[#state.zones + 1] = part
						end
					end
				end
				if #state.zones == 0 then
					for _, part in ipairs(map:GetDescendants()) do
						if part:IsA("BasePart") and part.CanCollide and part.Transparency < 1 and part.Size.X >= 4 and part.Size.Z >= 4 and part.Size.Y < math.min(part.Size.X, part.Size.Z) and math.abs(part.CFrame.UpVector.Y) > 0.8 then
							state.zones[#state.zones + 1] = part
						end
					end
				end
				local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
				for _, zone in ipairs(state.zones) do
					minX = math.min(minX, zone.Position.X);
					maxX = math.max(maxX, zone.Position.X)
					minZ = math.min(minZ, zone.Position.Z);
					maxZ = math.max(maxZ, zone.Position.Z)
				end
				state.mapCenterX = (minX + maxX) / 2;
				state.mapCenterZ = (minZ + maxZ) / 2
				local ray = RaycastParams.new();
				ray.FilterType = Enum.RaycastFilterType.Include
				ray.FilterDescendantsInstances = { map};
				ray.RespectCanCollide = true;
				ray.IgnoreWater = true;
				state.groundRay = ray
			end
			if #state.zones == 0 then
				app.GodModeError = "No se encontraron zonas de suelo del mapa.";
				return false
			end
			root.AssemblyLinearVelocity = Vector3.new(0, 0, 0);
			root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
			if now < state.nextAt then
				return true
			end
			state.nextAt = now + 0.06
			local limit = app.GodRadius
			local choices, total = {}, 0
			for _, zone in ipairs(state.zones) do
				if zone.Parent and zone:IsDescendantOf(map) then
					local delta = zone.Position - root.Position
					local horizontal = math.sqrt(delta.X * delta.X + delta.Z * delta.Z)
					local reach = math.sqrt(zone.Size.X * zone.Size.X + zone.Size.Z * zone.Size.Z) / 2
					if horizontal <= limit + reach then
						local area = zone.Size.X * zone.Size.Z
						total = total + area;
						choices[#choices + 1] = { zone = zone, weight = total}
					end
				end
			end
			if #choices == 0 then
				app.GodModeError = "No hay terreno dentro del lÃ­mite de salto elegido.";
				return true
			end
			local bestPosition, bestZone, bestSector, bestScore
			for _ = 1, 32 do
				local pick = math.random() * total
				local zone = choices[#choices].zone
				for _, choice in ipairs(choices) do
					if pick <= choice.weight then
						zone = choice.zone;
						break
					end
				end
				local sample = zone.CFrame:PointToWorldSpace(Vector3.new((math.random() * 2 - 1) * math.max(0, zone.Size.X / 2 - 1.5), zone.Size.Y / 2 + 4, (math.random() * 2 - 1) * math.max(0, zone.Size.Z / 2 - 1.5)))
				local ground = workspace:Raycast(sample, Vector3.new(0, -48, 0), state.groundRay)
				if ground and ground.Normal.Y >= 0.6 then
					local height = math.max(180, hum.HipHeight + root.Size.Y / 2) + math.random() * 40
					local position = ground.Position + Vector3.new(0, height, 0)
					local delta = position - root.Position
					local horizontal = math.sqrt(delta.X * delta.X + delta.Z * delta.Z)
					if horizontal >= math.min(40, limit * 0.65) and horizontal <= limit and position.Y > workspace.FallenPartsDestroyHeight + 12 then
						local blocked = false
						local size = Vector3.new(math.max(root.Size.X, 2) + 0.6, 5, math.max(root.Size.Z, 1) + 0.6)
						for _, part in ipairs(workspace:GetPartBoundsInBox(CFrame.new(position), size, state.params)) do
							if part.CanCollide then
								blocked = true;
								break
							end
						end
						if not blocked then
							local sector = (position.X >= state.mapCenterX and 1 or 0) + (position.Z >= state.mapCenterZ and 2 or 0) + 1
							local score = (state.sectorVisits[sector] or 0) * 100 + (state.zoneVisits[zone] or 0) - horizontal / math.max(limit, 1) * 0.5
							if not bestScore or score < bestScore then
								bestPosition = position;
								bestZone = zone;
								bestSector = sector;
								bestScore = score
							end
						end
					end
				end
			end
			if bestPosition then
				root.CFrame = CFrame.new(bestPosition) * root.CFrame.Rotation
				state.sectorVisits[bestSector] = (state.sectorVisits[bestSector] or 0) + 1
				state.zoneVisits[bestZone] = (state.zoneVisits[bestZone] or 0) + 1
				app.GodModeError = nil
			end
			return true
		end
		local function updateGodMode(root, hum)
			if not app.Ragebot then
				app.RageOriginPosition = nil;
				app.RageOriginCharacter = nil;
				app.RageStrikeNext = nil
			end
			if (not app.GodEnabled and not app.Ragebot) or app.Dead then
				stopGodMode();
				app.RageTarget = nil;
				return false
			end
			local round = Match.getGame(me)
			local participant = Match.getParticipant(me)
			local early = app.GodEnabled and countdownRound() ~= nil
			local useRage = app.Ragebot and not early
			if not round or (not early and (round.RoundStarted ~= false or round.CurrentRoundEnded ~= false)) or not participant or participant.Alive == false or root.Anchored then
				stopGodMode();
				app.RageTarget = nil;
				return false
			end
			local target
			if useRage then
				if not app.RageOriginPosition or app.RageOriginCharacter ~= me.Character then
					app.RageOriginPosition = root.Position;
					app.RageOriginCharacter = me.Character
				end
				target = rageTargetRoot and rageTargetRoot(root)
				if not target then
					stopGodMode();
					app.RageTarget = nil;
					return false
				end
			end
			local char = me.Character
			if updateRageStrike and updateRageStrike(root, hum, target, os.clock()) then
				return true
			end
			local state = godState
			if not state or state.char ~= char or state.game ~= round.Id or state.round ~= round.CurrentRound or state.rage ~= useRage then
				stopGodMode()
				local params = OverlapParams.new();
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { char};
				params.RespectCanCollide = true
				state = { char = char, root = root, center = target and target.Position or nil, game = round.Id, round = round.CurrentRound, nextAt = 0, params = params, rage = useRage};
				godState = state
			end
			if not target then
				return updateGodTerrain(state, root, hum, os.clock())
			end
			if target then
				state.center = target.Position
			end
			root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
			local now = os.clock()
			local approaching = false
			if target and app.RageMode == "normal" then
				if state.normalTarget ~= target then
					state.normalTarget = target;
					state.normalPhase = "move";
					state.nextApproach = now + (app.RageMode == "normal" and 0.35 or 0.65)
				end
				if state.normalPhase == "shoot" then
					local shot = app.LastShot
					local fired = shot and shot.At > state.approachedAt and shot.Player == app.RageTarget
					if fired and now >= shot.At + 0.16 then
						state.normalPhase = "move";
						state.nextApproach = math.max(now + 0.3, shot.At + 2.43);
						state.nextAt = 0
					elseif now >= state.shootDeadline then
						state.normalPhase = "move";
						state.nextApproach = now + 0.3;
						state.nextAt = 0
					end
				end
				approaching = state.normalPhase == "shoot" or (now >= state.nextApproach and now >= (app.NextAutoShot or 0) - 0.1)
				if state.normalPhase ~= "shoot" then
					app.RageNormalPhase = "move";
					app.RageNormalReadyAt = nil
				end
			end
			if now < state.nextAt then
				return true
			end
			local fastRage = target and app.RageMode ~= "normal"
			state.nextAt = now + (target and (fastRage and tpInterval() or 0.12) or 0.16)
			local radius = target and (approaching and 18 or fastRage and 36 or 30) or app.GodRadius
			local minimum = target and radius - 0.001 or 0
			for attempt = 1, (target and (fastRage and 36 or 48) or 24) do
				local offset = Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1) * radius
				if fastRage then
					local angle = math.random() * math.pi * 2
					local height = (math.random() * 2 - 1) * 6
					local horizontal = math.sqrt(radius * radius - height * height)
					offset = Vector3.new(math.cos(angle) * horizontal, height, math.sin(angle) * horizontal)
				end
				if not fastRage then
					local height = (math.random() * 2 - 1) * 2
					if approaching then
						local band = (attempt - 1) % 3
						height = band == 0 and 0 or (band == 1 and 1 or -1) * (2 + math.random() * 4)
					end
					offset = Vector3.new(offset.X, height, offset.Z)
				end
				local chosenRadius = not fastRage and attempt > 24 and radius * (0.65 + math.random() * 0.35) or radius
				if target and offset.Magnitude > 0.001 then
					offset = offset.Unit * chosenRadius
				end
				if offset.Magnitude <= radius + 0.001 and offset.Magnitude >= (not fastRage and attempt > 24 and radius * 0.65 or minimum) then
					local position = state.center + offset
					if position.Y > workspace.FallenPartsDestroyHeight + 12 then
						local size = Vector3.new(math.max(root.Size.X, 2) + 0.6, 5, math.max(root.Size.Z, 1) + 0.6)
						local blocked = false
						for _, part in ipairs(workspace:GetPartBoundsInBox(CFrame.new(position), size, state.params)) do
							if part.CanCollide then
								blocked = true;
								break
							end
						end
						if target and app.RageOriginPosition and (position - app.RageOriginPosition).Magnitude < (fastRage and 8 or 20) then
							blocked = true
						end
						if target and (position - root.Position).Magnitude < (approaching and (fastRage and 6 or 3) or fastRage and 22 or 12) then
							blocked = true
						end
						if not blocked and target and not fastRage then
							if not state.ray then
								state.ray = RaycastParams.new();
								state.ray.FilterType = Enum.RaycastFilterType.Exclude
								state.ray.FilterDescendantsInstances = { char}
							end
							local aim = target.Parent:FindFirstChild("Head") or target
							local hit = workspace:Raycast(position, aim.Position - position, state.ray)
							if hit and not hit.Instance:IsDescendantOf(target.Parent) then
								blocked = true
							end
						end
						if not blocked then
							root.CFrame = CFrame.new(position) * root.CFrame.Rotation
							if approaching and state.normalPhase ~= "shoot" then
								state.normalPhase = "shoot";
								state.approachedAt = now;
								state.shootDeadline = now + 1.65
								app.RageNormalPhase = "shoot";
								app.RageNormalReadyAt = now + (fastRage and 1 or 0.35)
							end
							return true
						end
					end
				end
			end
			if not fastRage then
				if not state.ray then
					state.ray = RaycastParams.new();
					state.ray.FilterType = Enum.RaycastFilterType.Exclude
					state.ray.FilterDescendantsInstances = { char}
				end
				local phase = math.random() * math.pi * 2
				for attempt = 1, 24 do
					local angle = phase + attempt * math.pi / 12
					local distance = 4 + math.random() * 4
					local offset = Vector3.new(math.cos(angle) * distance, math.random() * 2, math.sin(angle) * distance)
					local position = root.Position + offset
					local blocked = position.Y <= workspace.FallenPartsDestroyHeight + 12 or (app.RageOriginPosition and (position - app.RageOriginPosition).Magnitude < 20)
					if not blocked then
						for _, part in ipairs(workspace:GetPartBoundsInBox(CFrame.new(position), Vector3.new(math.max(root.Size.X, 2) + 0.6, 5, math.max(root.Size.Z, 1) + 0.6), state.params)) do
							if part.CanCollide then
								blocked = true;
								break
							end
						end
					end
					if not blocked and not workspace:Raycast(root.Position, offset, state.ray) then
						root.CFrame = CFrame.new(position) * root.CFrame.Rotation
						state.normalPhase = "move";
						state.nextApproach = now + 0.12
						app.RageNormalPhase = "move";
						app.RageNormalReadyAt = nil
						return true
					end
				end
			end
			return true
		end
		local fullBody = { Head = true, UpperTorso = true, LowerTorso = true, Torso = true, LeftUpperArm = true, LeftLowerArm = true, LeftHand = true, RightUpperArm = true, RightLowerArm = true, RightHand = true, LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true, RightUpperLeg = true, RightLowerLeg = true, RightFoot = true, ["Left Arm"] = true, ["Right Arm"] = true, ["Left Leg"] = true, ["Right Leg"] = true}
		local torsoParts = { Torso = true, UpperTorso = true, LowerTorso = true}
		local function allowedPart(part, mode)
			mode = mode or app.Mode
			if not part:IsA("BasePart") then
				return false
			end
			if mode == "Cabeza" then
				return part.Name == "Head"
			end
			if mode == "Torso" then
				return torsoParts[part.Name] == true
			end
			return fullBody[part.Name] == true
		end
		local function selectPart(origin, params, length, mode, onlyPlayer, strictImpact, ignoreWalls)
			if not alive(me) then
				return nil
			end
			local best, bestScore, bestPoint, bestImpact
			for _, player in ipairs(Players:GetPlayers()) do
				local char = (not onlyPlayer or player == onlyPlayer) and enemy(player)
				if char then
					for _, part in ipairs(char:GetChildren()) do
						if allowedPart(part, mode) then
							local delta = part.Position - origin
							if delta.Magnitude > 0.01 and (delta.Magnitude <= length or app.Ragebot and onlyPlayer == app.RageTarget and player == onlyPlayer) then
								local score = delta.Magnitude
								if not bestScore or score < bestScore then
									local points = { part.Position}
									if strictImpact and part.Size and part.CFrame then
										for _, offset in ipairs({ Vector3.new(part.Size.X * 0.25, 0, 0), Vector3.new(-part.Size.X * 0.25, 0, 0), Vector3.new(0, part.Size.Y * 0.25, 0), Vector3.new(0, -part.Size.Y * 0.25, 0)}) do
											points[#points + 1] = part.CFrame:PointToWorldSpace(offset)
										end
									end
									local accepted, occluded = false, false
									for _, point in ipairs(points) do
										local hit = workspace:Raycast(origin, point - origin, params)
										if hit and hit.Instance:IsDescendantOf(char) then
											local parent = hit.Instance.Parent
											if not strictImpact or parent == char or (parent and parent.Parent == char) then
												best, bestScore, bestPoint, bestImpact = part, score, point, hit.Instance
												accepted = true break
											end
										else
											occluded = true
										end
									end
									if not accepted and ignoreWalls and occluded then
										best, bestScore, bestPoint, bestImpact = part, score, part.Position, nil
									end
								end
							end
						end
					end
				end
			end
			return best, bestPoint, bestImpact
		end
		function app:Redirect(caller, origin, direction, params)
			if self.Dead or (not self.Silent and not self.AutoShot and not self.GodEnabled and not self.TeleKill and not self.Ragebot and not self.MacroPending) then
				return nil
			end
			if typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" or typeof(params) ~= "RaycastParams" then
				return nil
			end
			local length = direction.Magnitude
			if length < 9990 or length > 10010 then
				return nil
			end
			local char = alive(me)
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local tool = char and char:FindFirstChildOfClass("Tool")
			if not root or not tool or not caller or not caller:IsDescendantOf(tool) then
				return nil
			end
			if not tool:FindFirstChild("fire") or not tool:FindFirstChild("showBeam") then
				return nil
			end
			if Input:GetFocusedTextBox() then
				return nil
			end
			if (origin - root.Position).Magnitude > 3 then
				return nil
			end
			local round = Match.getGame(me)
			if not round or round.RoundStarted ~= false or round.CurrentRoundEnded ~= false then
				return nil
			end
			local now = os.clock()
			self.NextAutoShot = now + ((self.Ragebot or self.GodEnabled) and 2.65 or 2.51)
			local macro = self.MacroPending
			local macroShot = macro and macro.phase == "fire" and macro.tool == tool and macro.char == char and now <= macro.expires
			if macroShot then
				macro.firedAt = now
			end
			local directed = macroShot and macro.directed
			local pending = self.AutoPending
			local driver = self.Ragebot or (self.TeleKill and not self.GodEnabled)
			local target = self.Ragebot and self.RageTarget or self.TeleKill and not self.GodEnabled and self.TeleTarget or nil
			local automatic = (self.AutoShot or self.GodEnabled or driver) and pending and pending.phase == "fire" and pending.tool == tool and pending.char == char and now <= pending.expires
			if automatic then
				pending.firedAt = now
			end
			if not automatic and not directed and (driver or not self.Silent) then
				return nil
			end
			local strictImpact = automatic and self.Ragebot and self.RageMode ~= "normal"
			local part, point, impact = selectPart(origin, params, length, directed and macro.partMode or self.RageStrike and "Cabeza" or self.Ragebot and self.AutoPart or self.TeleKill and not self.GodEnabled and "Cabeza" or (automatic and self.AutoPart or self.Mode), automatic and target or nil, strictImpact, strictImpact)
			if not part then
				return nil
			end
			local delta = (point or part.Position) - origin
			self.LastShot = { Player = Players:GetPlayerFromCharacter(part.Parent), Part = part.Name, At = os.clock(), ImpactPart = impact and impact.Name, NativeHitSupported = strictImpact and impact ~= nil or nil}
			return delta.Unit * length
		end
		local function gun(tool)
			return tool and tool:IsA("Tool") and tool:FindFirstChild("fire") and tool:FindFirstChild("showBeam") and tool:FindFirstChild("Handle")
		end
		rageTargetRoot = function (root)
			local matchId = Match.getMatchId and Match.getMatchId(me)
			local function valid(player)
				if not player then
					return nil
				end
				if matchId and Match.getMatchId(player) ~= matchId then
					return nil
				end
				local target = player and enemy(player)
				if not target or target:FindFirstChildOfClass("ForceField") then
					return nil
				end
				return target:FindFirstChild("HumanoidRootPart")
			end
			local target = valid(app.RageTarget)
			if target then
				return target
			end
			app.RageTarget = nil
			local nearest = math.huge
			for _, player in ipairs(Players:GetPlayers()) do
				local candidate = valid(player)
				if candidate then
					local distance = (candidate.Position - root.Position).Magnitude
					if distance < nearest then
						nearest = distance;
						target = candidate;
						app.RageTarget = player
					end
				end
			end
			return target
		end
		local function cancelAutoShot()
			local pending = app.AutoPending;
			app.AutoPending = nil
			if not pending then
				return
			end
			pcall(function ()
				pending.tool:Deactivate()
				if pending.tool.Parent == pending.char and pending.char == me.Character then
					local hum = pending.char:FindFirstChildOfClass("Humanoid")
					if hum then
						hum:UnequipTools()
					end
				end
			end)
		end
		local function autoParams(char)
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			local ignored = { char}
			local maps = workspace:FindFirstChild("ActiveMaps")
			local id = Match.getMatchId(me)
			local map = maps and id and maps:FindFirstChild(tostring(id))
			if map then
				for _, part in ipairs(map:GetDescendants()) do
					if part:IsA("BasePart") and part.Transparency == 1 then
						ignored[#ignored + 1] = part
					end
				end
			end
			for _, player in ipairs(Players:GetPlayers()) do
				if player ~= me and player.Character and (Match.sameTeam(player, me) or (not Match.sameGame(player, me) and Match.getMapName(player) == Match.getMapName(me))) then
					ignored[#ignored + 1] = player.Character
				end
			end
			params.FilterDescendantsInstances = ignored
			return params
		end
		stopRageStrike = function ()
			local pose = app.RageStrike;
			app.RageStrike = nil
			if not pose then
				return
			end
			cancelAutoShot()
			pcall(function ()
				if pose.root.Parent then
					pose.root.CFrame = CFrame.lookAt(pose.root.Position, pose.root.Position + pose.heading)
					pose.root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
				end
				if pose.hum.Parent and pose.hum.AutoRotate == false then
					pose.hum.AutoRotate = pose.autoRotate
				end
			end)
			app.RageNormalPhase = "move";
			app.RageNormalReadyAt = nil
		end
		updateRageStrike = function (root, hum, target, now)
			if not app.Ragebot or app.RageMode == "normal" or not target then
				stopRageStrike();
				return false
			end
			local char = me.Character
			local function strikePosition()
				local params = OverlapParams.new();
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { char, target.Parent};
				params.RespectCanCollide = true
				local size = Vector3.new(math.max(root.Size.X, 2) + 0.6, 3, math.max(root.Size.Z, 1) + 0.6)
				for _, offset in ipairs({ Vector3.new(0, 7, 0), Vector3.new(0, -7, 0), Vector3.new(7, 0, 0), Vector3.new(-7, 0, 0), Vector3.new(0, 0, 7), Vector3.new(0, 0, -7)}) do
					local position = target.Position + offset
					local blocked = position.Y <= workspace.FallenPartsDestroyHeight + 12
					if not blocked then
						for _, part in ipairs(workspace:GetPartBoundsInBox(CFrame.new(position), size, params)) do
							if part.CanCollide then
								blocked = true;
								break
							end
						end
					end
					if not blocked then
						return position
					end
				end
			end
			local destination = strikePosition()
			if not destination then
				stopRageStrike();
				return false
			end
			local pose = app.RageStrike
			local shot = pose and app.LastShot
			local finished = pose and shot and shot.Player == pose.player and shot.At >= pose.startedAt and now >= shot.At + 0.16
			if pose and (pose.char ~= char or pose.target ~= target or now >= pose.finishAt or finished or enemy(app.RageTarget) ~= target.Parent) then
				stopRageStrike();
				app.RageStrikeNext = math.max(now + 1.5, (app.NextAutoShot or 0) - 0.15);
				return false
			end
			if not pose then
				app.RageStrikeNext = app.RageStrikeNext or now + 1.8
				if now < app.RageStrikeNext or now < (app.NextAutoShot or 0) - 0.15 or app.AutoPending or app.MacroPending or app.KnifeBusy then
					return false
				end
				app.RageStrikeNext = now + 1.8
				local tool = char:FindFirstChildOfClass("Tool")
				if not gun(tool) then
					tool = nil
					local backpack = me:FindFirstChildOfClass("Backpack")
					if backpack then
						for _, item in ipairs(backpack:GetChildren()) do
							if gun(item) then
								tool = item;
								break
							end
						end
					end
				end
				if not tool or enemy(app.RageTarget) ~= target.Parent or target.Parent:FindFirstChildOfClass("ForceField") then
					return false
				end
				local above = destination
				if app.RageOriginPosition and (above - app.RageOriginPosition).Magnitude < 8 then
					return false
				end
				local forward = root.CFrame.LookVector
				local heading = Vector3.new(forward.X, 0, forward.Z)
				if heading.Magnitude < 0.01 then
					heading = Vector3.new(0, 0, -1)
				else
					heading = heading.Unit
				end
				pose = { char = char, root = root, hum = hum, target = target, player = app.RageTarget, heading = heading, autoRotate = hum.AutoRotate, startedAt = now, finishAt = now + 0.9}
				app.RageStrike = pose
				app.RageNormalPhase = "shoot";
				app.RageNormalReadyAt = now + 0.12
			end
			local above = destination
			if app.RageOriginPosition and (above - app.RageOriginPosition).Magnitude < 8 then
				stopRageStrike();
				app.RageStrikeNext = now + 1.5;
				return false
			end
			hum.AutoRotate = false
			root.CFrame = CFrame.lookAt(above, target.Position, pose.heading)
			root.AssemblyLinearVelocity = Vector3.new(0, 0, 0);
			root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
			return true
		end
		local function updateAutoShot()
			if app.Ragebot and app.RageMode ~= "normal" and not app.RageStrike then
				cancelAutoShot();
				return
			end
			if app.KnifeBusy or app.MacroPending then
				return
			end
			local now = os.clock()
			local powered = app.GodEnabled or app.Ragebot
			local scanDelay = powered and 0.025 or 0.08
			local strictImpact = app.Ragebot and app.RageMode ~= "normal"
			local driver = app.Ragebot or (app.TeleKill and not app.GodEnabled)
			local target = app.Ragebot and app.RageTarget or app.TeleKill and not app.GodEnabled and app.TeleTarget or nil
			local shotMode = app.RageStrike and "Cabeza" or app.Ragebot and app.AutoPart or app.TeleKill and not app.GodEnabled and "Cabeza" or app.AutoPart
			local char = not app.Dead and ((not driver and (app.AutoShot or app.GodEnabled)) or (driver and target)) and alive(me)
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local round = char and Match.getGame(me)
			if not root or not hum or not round or round.RoundStarted ~= false or round.CurrentRoundEnded ~= false or Input:GetFocusedTextBox() then
				cancelAutoShot();
				return
			end
			if app.Ragebot and (app.RageNormalPhase ~= "shoot" or now < (app.RageNormalReadyAt or math.huge)) then
				local waiting = app.AutoPending
				if waiting and (not waiting.firedAt or now - waiting.firedAt >= 0.12) then
					cancelAutoShot()
				end
				return
			end
			local pending = app.AutoPending
			if pending then
				if pending.char ~= char or pending.tool.Parent ~= char or now > pending.expires then
					cancelAutoShot();
					return
				end
				if pending.firedAt then
					if now - pending.firedAt >= (powered and 0.12 or 0.05) then
						cancelAutoShot()
					end
					return
				end
				if pending.phase == "equip" and now >= pending.readyAt then
					local handle = pending.tool:FindFirstChild("Handle")
					if powered and typeof(handle) == "Instance" and handle:IsA("BasePart") and (handle.Position - root.Position).Magnitude > 6 then
						pending.readyAt = now + 0.01;
						return
					end
					if not selectPart(root.Position, autoParams(char), 10000, shotMode, target, strictImpact, strictImpact) then
						cancelAutoShot();
						nextAutoScan = now + scanDelay;
						return
					end
					pending.phase = "fire";
					pending.expires = now + (powered and 0.25 or 0.4)
					app.NextAutoShot = now + (powered and 2.65 or 2.51)
					pending.tool:Activate()
					pending.tool:Deactivate()
				end
				return
			end
			local cooldown = app.NextAutoShot or 0
			local prepareAt = powered and cooldown - 0.06 or cooldown
			if now < prepareAt or now < nextAutoScan then
				return
			end
			nextAutoScan = now + scanDelay
			local tool = char:FindFirstChildOfClass("Tool")
			if not gun(tool) then
				tool = nil
				local backpack = (app.AutoFire or app.GodEnabled or driver) and me:FindFirstChildOfClass("Backpack")
				if backpack then
					for _, item in ipairs(backpack:GetChildren()) do
						if gun(item) then
							tool = item;
							break
						end
					end
				end
			end
			if not tool or not selectPart(root.Position, autoParams(char), 10000, shotMode, target, strictImpact, strictImpact) then
				return
			end
			local needsEquip = tool.Parent ~= char
			local readyAt = now + (powered and 0.1 or needsEquip and 0.04 or 0)
			if powered then
				readyAt = math.max(readyAt, cooldown)
			end
			app.AutoPending = { tool = tool, char = char, phase = "equip", readyAt = readyAt, expires = now + 0.75}
			if needsEquip then
				hum:EquipTool(tool)
			end
		end
		local function installRedirect()
			local bridge = env.JUXKillTPBridge
			if bridge and bridge.installed and bridge.version == 10 then
				bridge.app = app;
				return
			end
			if bridge then
				bridge.app = nil
			end
			bridge = { app = app, installed = false, version = 10, busy = setmetatable({}, { __mode = "k"})}
			local build, compileError = loadstring("return function(bridge,workspace,getMethod,getCaller,isCaller,aimBridge)\n    -- Calling the saved method directly preserves Raycast even after nested Roblox method calls.\n    local nativeRaycast=workspace.Raycast\n    local packArgs,unpackArgs=table.pack,table.unpack\n    local function forward(object,method,...)\n        -- Dispatch through indexed methods, never through an inherited executor hook.\n        -- Prior wrapped hooks may require a VM context unavailable to game callbacks.\n        local fn=method and object[method]\n        if type(fn)=='function' then return fn(object,...) end\n        error('No se pudo resolver el mÃ©todo '..tostring(method),2)\n    end\n    return function(object,...)\n        local current=bridge.app\n        local method=getMethod()\n        local snapshot=aimBridge and aimBridge.Snapshot\n        if snapshot and object==snapshot.Camera and (method=='ViewportPointToRay' or method=='ScreenPointToRay')\n            and (type(isCaller)~='function' or not isCaller()) and snapshot.Callers[getCaller()] then\n            local ray=forward(object,method,...)\n            local offset=snapshot.Point-ray.Origin\n            if offset.Magnitude>0.001 then return Ray.new(ray.Origin,offset.Unit) end\n            return ray\n        end\n        if object~=workspace or method~='Raycast' then return forward(object,method,...) end\n        if not current or current.Dead or (not current.Silent and not current.AutoShot and not current.GodEnabled and not current.TeleKill and not current.Ragebot and not current.MacroPending) then return nativeRaycast(object,...) end\n        local thread=coroutine.running()\n        if (thread and bridge.busy[thread]) or (type(isCaller)=='function' and isCaller()) then return nativeRaycast(object,...) end\n        local callerOK,caller=pcall(getCaller)\n        if not callerOK then return nativeRaycast(object,...) end\n        local args=packArgs(...)\n        if thread then bridge.busy[thread]=true end\n        local ok,result=pcall(current.Redirect,current,caller,args[1],args[2],args[3])\n        if thread then bridge.busy[thread]=nil end\n        if ok and result then args[2]=result elseif not ok then current.SilentError=tostring(result) end\n        return nativeRaycast(object,unpackArgs(args,1,args.n))\n    end\nend\n", "JUXKillTPNativeBridge")
			assert(build, compileError)
			local callback = build()(bridge, workspace, getnamecallmethod, getcallingscript, checkcaller, _G.JUXHUB_PLUS_AimBridge)
			hookmetamethod(game, "__namecall", newcclosure(callback))
			bridge.installed = true;
			env.JUXKillTPBridge = bridge
		end
		local connections = {}
		local function reset()
			MovementPriority.TPCharacter = nil
			cancelAutoShot();
			stopGodMode();
			app.RageTarget = nil
			app.RageOriginPosition = nil;
			app.RageOriginCharacter = nil;
			app.RageStrikeNext = nil
		end
		local function stop()
			if app.Dead then
				return
			end
			app.Dead = true;
			app.Ragebot = false
			reset()
			for _, connection in ipairs(connections) do
				connection:Disconnect()
			end
			connections = {}
			if env.JUXKillTPBridge and env.JUXKillTPBridge.app == app then
				env.JUXKillTPBridge.app = nil
			end
			if env.JUXKillTPStop == stop then
				env.JUXKillTPStop = nil
			end
		end
		env.JUXKillTPStop = stop
		local ok, err = pcall(installRedirect)
		if not ok then
			stop();
			error(err)
		end
		connections[#connections + 1] = me.CharacterRemoving:Connect(reset)
		connections[#connections + 1] = me.CharacterAdded:Connect(reset)
		connections[#connections + 1] = Run.Heartbeat:Connect(function ()
			if app.Dead then
				return
			end
			local success, message = pcall(function ()
				suspendAimbot()
				local char = me.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if not root or not hum or hum.Health <= 0 then
					reset();
					return
				end
				local positioning = updateGodMode(root, hum)
				MovementPriority.TPCharacter = positioning and char or nil
				updateAutoShot()
			end)
			if not success then
				stop();
				warn("JUXHUB Kill TP: " .. tostring(message))
			end
		end)
		refreshTPSpeed = function ()
			if godState then
				godState.nextAt = 0
			end
		end
		return stop
	end
	local function stopKillTP()
		local previous = runningStop;
		runningStop = nil
		MovementPriority.TPCharacter = nil
		refreshTPSpeed = nil
		if previous then
			previous()
		end
	end
	box:Toggle({ Title = "Kill all", Desc = "(tp con arma)", Value = false, Callback = function (value)
		stopKillTP()
		if value and not closed then
			local ok, result = pcall(startKillTP)
			if ok then
				runningStop = result;
				suspendAimbot()
			else
				warn("JUXHUB Kill TP: " .. tostring(result))
				WindUI:Notify({ Title = "Kill TP", Content = "No se pudo activar Kill all.", Duration = 4})
			end
		end
	end,})
	box:Slider({ Title = "tp spreed", Step = 1, Value = { Min = 1, Max = 100, Default = 50}, Callback = function (value)
		tpSpeed = math.clamp(value, 1, 100)
		if refreshTPSpeed then
			refreshTPSpeed()
		end
	end,})
	CleanupTasks[#CleanupTasks + 1] = function ()
		closed = true;
		stopKillTP()
	end
end do
	local tab = Window:Tab({ Title = "Animaciones", Icon = "person-standing"})
	local box = tab:Section({ Title = "Animaciones", Box = true, Opened = true})
	local packs = { Mage = { 707742142, 707855907, 707897309, 707861613, 707853694, 707829716, 707826056, 707876443, 707894699}, Zombie = { 616158929, 616160636, 616168032, 616163682, 616161997, 616157476, 616156119, 616165109, 616166655}, Ninja = { 656117400, 656118341, 656121766, 656118852, 656117878, 656115606, 656114359, 656119721, 656121397}, Astronaut = { 891621366, 891633237, 891636393, 891636393, 891627522, 891617961, 891609353, 891639666, 891663592}, Bubbly = { 910004836, 910009958, 910034870, 910025107, 910016857, 910001910, 909997997, 910028158, 910030921}, Cartoony = { 742637544, 742638445, 742640026, 742638842, 742637942, 742637151, 742636889, 742639220, 742639812}, Elder = { 845397899, 845400520, 845403856, 845386501, 845398858, 845396048, 845392038, 845401742, 845403127}, Knight = { 657595757, 657568135, 657552124, 657564596, 658409194, 657600338, 658360781, 657560551, 657557095}, Levitation = { 616006778, 616008087, 616013216, 616010382, 616008936, 616005863, 616003713, 616011509, 616012453}, Pirate = { 750781874, 750782770, 750785693, 750783738, 750782230, 750780242, 750779899, 750784579, 750785176}, Robot = { 616088211, 616089559, 616095330, 616091570, 616090535, 616087089, 616086039, 616092998, 616094091}, Rthro = { 2510197257, 2510196951, 2510202577, 2510198475, 2510197830, 2510195892, 2510192778, 2510199791, 2510201162}, Stylish = { 616136790, 616138447, 616146177, 616140816, 616139451, 616134815, 616133594, 616143378, 616144772}, Superhero = { 616111295, 616113536, 616122287, 616117076, 616115533, 616108001, 616104706, 616119360, 616120861}, Toy = { 782841498, 782845736, 782843345, 782842708, 782847020, 782846423, 782843869, 782844582, 782845186}, Vampire = { 1083445855, 1083450166, 1083473930, 1083462077, 1083455352, 1083443587, 1083439238, 1083464683, 1083467779}, Werewolf = { 1083195517, 1083214717, 1083178339, 1083216690, 1083218792, 1083189019, 1083182000, 1083222527, 1083225406}, Patrol = { 1149612882, 1150842221, 1151231493, 1150967949, 1150944216, 1148863382, 1148811837, 1151204998, 1151221899}, Sneaky = { 1132473842, 1132477671, 1132510133, 1132494274, 1132489853, 1132469004, 1132461372, 1132500520, 1132506407}, Princess = { 941003647, 941013098, 941028902, 941015281, 941008832, 941000007, 940996062, 941018893, 941025398},}
	local choices = { "Mage", "Zombie", "Ninja", "Astronaut", "Bubbly", "Cartoony", "Elder", "Knight", "Levitation", "Pirate", "Robot", "Rthro", "Stylish", "Superhero", "Toy", "Vampire", "Werewolf", "Patrol", "Sneaky", "Princess"}
	local slots = { idle = 1, walk = 3, run = 4, jump = 5, fall = 6, climb = 7, swim = 8, swimidle = 9}
	local enabled, dead = false, false
	local selected = "Mage"
	local originals = {}
	local descendantConnection
	local queued = false
	local function refresh()
		if dead then
			return
		end
		local char = Player.Character
		local animate = char and char:FindFirstChild("Animate")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not animate or not hum then
			return
		end
		local changed = false
		local replaced = {}
		if enabled and hum.RigType == Enum.HumanoidRigType.R15 then
			local pack = packs[selected]
			for _, animation in ipairs(animate:GetDescendants()) do
				if animation:IsA("Animation") then
					local slot = slots[animation.Parent.Name]
					if slot then
						if animation.Parent.Name == "idle" and animation.Name ~= "Animation1" then
							slot = 2
						end
						local value = "rbxassetid://" .. pack[slot]
						if animation.AnimationId ~= value then
							local record = originals[animation]
							if not record then
								record = { Original = animation.AnimationId};
								originals[animation] = record
							elseif animation.AnimationId ~= record.Applied then
								record.Original = animation.AnimationId
							end
							replaced[animation.AnimationId:match("%d+") or ""] = true
							replaced[tostring(pack[slot])] = true
							record.Applied = value;
							animation.AnimationId = value;
							changed = true
						end
					end
				end
			end
		else
			for animation, record in pairs(originals) do
				if animation.Parent and animation.AnimationId == record.Applied then
					replaced[animation.AnimationId:match("%d+") or ""] = true
					replaced[record.Original:match("%d+") or ""] = true
					animation.AnimationId = record.Original;
					changed = true
				end
			end
			table.clear(originals)
		end
		if changed then
			local animator = hum:FindFirstChildOfClass("Animator")
			if animator then
				for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
					local animation = track.Animation
					if animation and replaced[animation.AnimationId:match("%d+") or ""] then
						track:Stop(0.1)
					end
				end
			end
			if not animate.Disabled then
				animate.Disabled = true;
				animate.Disabled = false
			end
		end
	end
	local function schedule()
		if queued or dead then
			return
		end
		queued = true
		task.defer(function ()
			queued = false;
			refresh()
		end)
	end
	local function attach(char)
		if descendantConnection then
			descendantConnection:Disconnect();
			descendantConnection = nil
		end
		table.clear(originals)
		if char then
			descendantConnection = char.DescendantAdded:Connect(function (value)
				if value.Name == "Animate" or value:IsA("Animation") or value:IsA("Humanoid") then
					schedule()
				end
			end)
		end
		schedule()
	end
	box:Toggle({ Title = "Animaciones", Value = false, Callback = function (value)
		enabled = value;
		refresh()
	end})
	box:Dropdown({ Title = "Estilo", Values = choices, Value = "Mage", Multi = false, AllowNone = false, Callback = function (value)
		if packs[value] then
			selected = value;
			refresh()
		end
	end,})
	local added = Player.CharacterAdded:Connect(attach)
	local removing = Player.CharacterRemoving:Connect(function ()
		attach(nil)
	end)
	local appearance = Player.CharacterAppearanceLoaded:Connect(function (char)
		if char == Player.Character then
			schedule()
		end
	end)
	attach(Player.Character) do
		local danceBox = tab:Section({ Title = "Bailes", Box = true, Opened = true})
		local names = { "Assumptions", "Caramell Dansen", "Celebration Spin", "Clown Dance", "Criss Cross", "Die Lit", "Griddy", "Groove", "Hula Dance", "Hype", "Invader", "Jackpot", "Kneel", "Low Cortisol", "Out West", "Salute", "Scuba", "Skeleton Dance", "Slow Clap", "Smooth Moves", "Smug Dance", "Spirit Step", "Star Power", "Suspenser", "Swimming", "Take the L", "Turkey Dance", "Victory Walk", "Waiting", "Zombie Walk"}
		local allowed = {}
		for _, name in ipairs(names) do
			allowed[name] = true
		end
		local on, closed = false, false
		local choice = "Griddy"
		local session
		local catalog
		local function stopDance()
			local old = session;
			session = nil
			if not old then
				return
			end
			old.Cancelled = true
			for _, connection in ipairs(old.Connections) do
				connection:Disconnect()
			end
			if old.Track then
				old.Track:Stop(0.1);
				old.Track:Destroy()
			end
			for _, object in ipairs(old.Objects) do
				object:Destroy()
			end
		end
		local function startDance()
			stopDance()
			if closed or not on then
				return
			end
			local char = Player.Character
			if not char then
				return
			end
			local current = { Objects = {}, Connections = {}, Cancelled = false}
			session = current
			local function valid()
				return not closed and on and session == current and not current.Cancelled and Player.Character == char
			end
			task.spawn(function ()
				local ok, problem = pcall(function ()
					local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
					local root = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 5)
					if not valid() or not hum or not root or hum.Health <= 0 then
						return
					end
					if hum.RigType ~= Enum.HumanoidRigType.R15 then
						error("Este baile necesita R15.")
					end
					local animator = hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 5)
					if not valid() or not animator then
						return
					end
					if not catalog then
						catalog = require(game:GetService("ReplicatedStorage").Shared.Emotes)
					end
					if not valid() then
						return
					end
					local data = catalog[choice]
					local pose = data and data.Timeline and data.Timeline[data.PreviewTimeline or 1]
					local audio = data and data.Timeline and data.Timeline[data.PreviewSounds or 1]
					if not pose or not pose.AnimationId or not audio or not audio.Sounds or #audio.Sounds == 0 then
						error("El baile o su audio no estÃ¡n disponibles.")
					end
					local animation = Instance.new("Animation")
					animation.AnimationId = pose.AnimationId
					current.Objects[#current.Objects + 1] = animation
					local sounds = {}
					for _, definition in ipairs(audio.Sounds) do
						local sound = Instance.new("Sound")
						current.Objects[#current.Objects + 1] = sound
						sound.Name = "JUXHUB_Baile";
						sound.SoundId = definition.Id
						for property, value in pairs(definition.Properties or {}) do
							pcall(function ()
								sound[property] = value
							end)
						end
						sound.Parent = root
						sounds[#sounds + 1] = { Sound = sound, Delay = definition.WaitBeforePlay or 0, Offset = (definition.Properties or {}).TimePosition or 0}
					end
					game:GetService("ContentProvider"):PreloadAsync(current.Objects)
					if not valid() or hum.Health <= 0 then
						return
					end
					local track = animator:LoadAnimation(animation)
					current.Track = track
					track.Priority = Enum.AnimationPriority.Action
					track.Looped = true
					local function playSound(record)
						local function play()
							if valid() and record.Sound.Parent then
								record.Sound.TimePosition = record.Offset
								record.Sound:Play()
							end
						end
						if record.Delay > 0 then
							task.delay(record.Delay, play)
						else
							play()
						end
					end
					current.Connections[#current.Connections + 1] = track.DidLoop:Connect(function ()
						for _, record in ipairs(sounds) do
							if not record.Sound.Looped then
								playSound(record)
							end
						end
					end)
					current.Connections[#current.Connections + 1] = hum.Died:Connect(stopDance)
					track:Play(0.1)
					for _, record in ipairs(sounds) do
						playSound(record)
					end
				end)
				if not ok and valid() then
					stopDance();
					warn("JUXHUB Bailes: " .. tostring(problem))
					WindUI:Notify({ Title = "Bailes", Content = "No se pudo cargar el baile o su audio.", Duration = 4})
				elseif valid() and not current.Track then
					stopDance()
				end
			end)
		end
		danceBox:Toggle({ Title = "Bailes", Value = false, Callback = function (value)
			on = value;
			startDance()
		end})
		danceBox:Dropdown({ Title = "Elegir baile", Values = names, Value = "Griddy", Multi = false, AllowNone = false, Callback = function (value)
			if allowed[value] then
				choice = value;
				if on then
					startDance()
				end
			end
		end,})
		local respawn = Player.CharacterAdded:Connect(startDance)
		local removing = Player.CharacterRemoving:Connect(stopDance)
		CleanupTasks[#CleanupTasks + 1] = function ()
			closed = true;
			on = false;
			stopDance();
			respawn:Disconnect();
			removing:Disconnect()
		end
	end
	CleanupTasks[#CleanupTasks + 1] = function ()
		enabled = false;
		refresh();
		dead = true
		added:Disconnect();
		removing:Disconnect();
		appearance:Disconnect()
		if descendantConnection then
			descendantConnection:Disconnect()
		end
		table.clear(originals)
	end
end do
	local tab = Window:Tab({ Title = "Auto Coins", Icon = "coins"})
	local box = tab:Section({ Title = "Auto Coins", Box = true, Opened = true})
	local tags = game:GetService("CollectionService")
	local run = game:GetService("RunService")
	local enabled, dead = false, false
	local elapsed = 0
	local attempts = setmetatable({}, { __mode = "k"})
	local function collect(item)
		if dead or not enabled or not item:IsA("Model") or not item:IsDescendantOf(workspace) then
			return
		end
		local folder = workspace:FindFirstChild("SpawnablesClient")
		if not folder or not item:IsDescendantOf(folder) then
			return
		end
		local char = Player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local touch = item.PrimaryPart
		if not root or not hum or hum.Health <= 0 or not touch or not touch:IsA("BasePart") then
			return
		end
		local now = os.clock()
		if attempts[item] and now - attempts[item] < 0.5 then
			return
		end
		attempts[item] = now
		local ok, err = pcall(function ()
			firetouchinterest(root, touch, 0)
			firetouchinterest(root, touch, 1)
		end)
		if not ok then
			warn("JUXHUB Auto Coins: " .. tostring(err))
		end
	end
	local function sweep()
		for _, item in ipairs(tags:GetTagged("Snowflake")) do
			collect(item)
		end
	end
	box:Toggle({ Title = "Auto Coins", Desc = "(auto farm evento diciembre)", Value = false, Callback = function (value)
		enabled = value;
		elapsed = 0;
		attempts = setmetatable({}, { __mode = "k"})
		if enabled then
			sweep()
		end
	end,})
	local added = tags:GetInstanceAddedSignal("Snowflake"):Connect(function (item)
		task.defer(function ()
			collect(item)
		end)
	end)
	local heartbeat = run.Heartbeat:Connect(function (dt)
		if dead or not enabled then
			return
		end
		elapsed += dt
		if elapsed >= 0.25 then
			elapsed = 0;
			sweep()
		end
	end)
	CleanupTasks[#CleanupTasks + 1] = function ()
		dead = true;
		enabled = false;
		added:Disconnect();
		heartbeat:Disconnect();
		table.clear(attempts)
	end
end do
	local Run = game:GetService("RunService")
	local Input = game:GetService("UserInputService")
	local tab = Window:Tab({ Title = "Juego", Icon = "gamepad-2"})
	for oldKey, newKey in pairs({ ["Juego/Speed/Toggle/Speed"] = "Juego/Movimiento/Toggle/Speed", ["Juego/Speed/Slider/Velocidad"] = "Juego/Movimiento/Slider/Velocidad", ["Juego/Fly/Toggle/Fly"] = "Juego/Movimiento/Toggle/Fly", ["Juego/Fly/Slider/Velocidad de vuelo"] = "Juego/Movimiento/Slider/Velocidad de vuelo",}) do
		if Preferences.Values[newKey] == nil then
			Preferences.Values[newKey] = Preferences.Values[oldKey]
		end
	end
	local readVisiblePose, writeVisiblePose
	local function movementPose(root)
		return readVisiblePose and readVisiblePose(root) or root.CFrame
	end
	local function movePose(root, pose)
		if writeVisiblePose then
			writeVisiblePose(root, pose)
		else
			root.CFrame = pose
		end
	end
	local dead, focused = false, true
	local speed:{ [string]:any} = { Enabled = false, Value = 26, Original = setmetatable({}, { __mode = "k"})}
	local fly:{ [string]:any} = { Enabled = false, Speed = 50, Parts = {}, Held = {}, Character = nil, Humanoid = nil, Root = nil, PlatformStand = nil}
	local connections, panels, holds = {}, {}, {}
	local drag = nil
	local function bind(signal, callback)
		local connection = signal:Connect(callback)
		connections[#connections + 1] = connection
	end
	local function releaseControls()
		for _, release in ipairs(holds) do
			release()
		end
		table.clear(fly.Held)
	end
	local function restoreSpeed()
		for humanoid, walk in pairs(speed.Original) do
			pcall(function ()
				if humanoid.Parent then
					humanoid.WalkSpeed = walk
				end
			end)
		end
		table.clear(speed.Original)
	end
	local function detachFly()
		releaseControls()
		for _, key in ipairs({ "Velocity", "Orientation", "Attachment"}) do
			if fly[key] then
				fly[key]:Destroy();
				fly[key] = nil
			end
		end
		for part, collision in pairs(fly.Parts) do
			pcall(function ()
				if part.Parent then
					part.CanCollide = collision
				end
			end)
		end
		table.clear(fly.Parts)
		if fly.Humanoid then
			pcall(function ()
				if fly.Humanoid.Parent then
					fly.Humanoid.PlatformStand = fly.PlatformStand
					if fly.AutoRotate ~= nil then
						fly.Humanoid.AutoRotate = fly.AutoRotate
					end
				end
			end)
		end
		if fly.Root and fly.Root.Parent then
			fly.Root.AssemblyLinearVelocity = Vector3.zero
			fly.Root.AssemblyAngularVelocity = Vector3.zero
		end
		fly.Character = nil;
		fly.Humanoid = nil;
		fly.Root = nil;
		fly.PlatformStand = nil
		fly.AutoRotate = nil
		for _, panel in ipairs(panels) do
			panel.Visible = false
		end
	end
	local function attachFly()
		local character = Player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not humanoid or not root or humanoid.Health <= 0 then
			return false
		end
		fly.Character = character;
		fly.Humanoid = humanoid;
		fly.Root = root
		fly.PlatformStand = humanoid.PlatformStand
		fly.AutoRotate = humanoid.AutoRotate
		humanoid.PlatformStand = true
		humanoid.AutoRotate = false
		local attachment = Instance.new("Attachment")
		attachment.Name = "JUXFlyAttachment";
		attachment.Parent = root;
		fly.Attachment = attachment
		local velocity = Instance.new("LinearVelocity")
		velocity.Name = "JUXFlyVelocity";
		velocity.Attachment0 = attachment
		velocity.RelativeTo = Enum.ActuatorRelativeTo.World
		velocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
		velocity.ForceLimitsEnabled = false;
		velocity.VectorVelocity = Vector3.zero
		velocity.Parent = root;
		fly.Velocity = velocity
		local orientation = Instance.new("AlignOrientation")
		orientation.Name = "JUXFlyOrientation";
		orientation.Attachment0 = attachment
		orientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
		orientation.MaxTorque = math.huge;
		orientation.Responsiveness = 30
		orientation.CFrame = root.CFrame.Rotation;
		orientation.Parent = root;
		fly.Orientation = orientation
		root.AssemblyLinearVelocity = Vector3.zero;
		root.AssemblyAngularVelocity = Vector3.zero
		for _, panel in ipairs(panels) do
			panel.Visible = true
		end
		return true
	end
	local function flyCollisions()
		if not fly.Enabled or not fly.Character then
			return
		end
		for _, part in ipairs(fly.Character:GetDescendants()) do
			if part:IsA("BasePart") then
				if fly.Parts[part] == nil then
					fly.Parts[part] = part.CanCollide
				end
				part.CanCollide = false
			end
		end
	end
	local function direction(camera, humanoid)
		if not focused or Input:GetFocusedTextBox() then
			return Vector3.zero
		end
		local forward, side = 0, 0
		if fly.Held.f or Input:IsKeyDown(Enum.KeyCode.W) then
			forward += 1
		end
		if fly.Held.b or Input:IsKeyDown(Enum.KeyCode.S) then
			forward -= 1
		end
		if fly.Held.r or Input:IsKeyDown(Enum.KeyCode.D) then
			side += 1
		end
		if fly.Held.l or Input:IsKeyDown(Enum.KeyCode.A) then
			side -= 1
		end
		if forward == 0 and side == 0 and not (fly.Held.f or fly.Held.b or fly.Held.r or fly.Held.l) then
			local stick = humanoid.MoveDirection
			if stick.Magnitude > 0.05 then
				local look = camera.CFrame.LookVector
				local right = camera.CFrame.RightVector
				local flatRight = Vector3.new(right.X, 0, right.Z)
				if flatRight.Magnitude > 0.001 then
					flatRight = flatRight.Unit
				else
					flatRight = Vector3.new(1, 0, 0)
				end
				local flatForward = Vector3.new(look.X, 0, look.Z)
				if flatForward.Magnitude > 0.001 then
					flatForward = flatForward.Unit
				else
					flatForward = Vector3.new(flatRight.Z, 0, -flatRight.X)
				end
				forward = stick:Dot(flatForward);
				side = stick:Dot(flatRight)
			end
		end
		local vertical = (fly.Held.u and 1 or 0) - (fly.Held.d and 1 or 0)
		return camera.CFrame.LookVector * forward + camera.CFrame.RightVector * side + Vector3.new(0, vertical, 0)
	end
	local function flyStep()
		if dead or not fly.Enabled then
			return
		end
		if fly.Character ~= Player.Character or not fly.Root or not fly.Root.Parent or not fly.Humanoid or fly.Humanoid.Health <= 0 or not fly.Velocity or not fly.Velocity.Parent or not fly.Orientation or not fly.Orientation.Parent then
			detachFly()
			if not attachFly() then
				return
			end
		end
		local positioning = MovementPriority.TPCharacter == fly.Character
		fly.Velocity.Enabled = not positioning;
		fly.Orientation.Enabled = not positioning
		fly.Velocity.VectorVelocity = Vector3.zero
		if positioning then
			return
		end
		local camera = workspace.CurrentCamera
		if camera then
			local move = direction(camera, fly.Humanoid)
			if move.Magnitude > 0.05 then
				local multiplier = Input:IsKeyDown(Enum.KeyCode.LeftAlt) and 2 or 1
				fly.Velocity.VectorVelocity = move.Unit * fly.Speed * multiplier
			end
			fly.Orientation.CFrame = camera.CFrame.Rotation
		end
		fly.Humanoid.PlatformStand = true
		fly.Humanoid.AutoRotate = false
		flyCollisions()
	end
	local function speedStep()
		if dead or not speed.Enabled or fly.Enabled then
			if next(speed.Original) then
				restoreSpeed()
			end
			return
		end
		local character = Player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not humanoid or not root or humanoid.Health <= 0 or humanoid.PlatformStand then
			if next(speed.Original) then
				restoreSpeed()
			end
			return
		end
		if speed.Original[humanoid] == nil then
			speed.Original[humanoid] = humanoid.WalkSpeed
		end
		local value = MovementPriority.TPCharacter == character and 0 or speed.Value
		if humanoid.WalkSpeed ~= value then
			humanoid.WalkSpeed = value
		end
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "JUXHUBFlyControls";
	gui.ResetOnSpawn = false;
	gui.IgnoreGuiInset = true;
	gui.DisplayOrder = 22990
	gui.Parent = Player:WaitForChild("PlayerGui")
	local function panel(width, x)
		local frame = Instance.new("Frame")
		frame.Name = "FlyPanel";
		frame.Size = UDim2.fromOffset(width, 238);
		frame.Position = UDim2.new(0, x, 0.5, -119)
		frame.BackgroundColor3 = Color3.fromRGB(17, 17, 20);
		frame.BackgroundTransparency = 0.15
		frame.BorderSizePixel = 0;
		frame.Visible = false;
		frame.Parent = gui
		local corner = Instance.new("UICorner");
		corner.CornerRadius = UDim.new(0, 14);
		corner.Parent = frame
		local border = Instance.new("UIStroke");
		border.Color = Gold;
		border.Thickness = 1.2;
		border.Transparency = 0.25;
		border.Parent = frame
		local handle = Instance.new("TextButton")
		handle.Name = "DragBar";
		handle.Size = UDim2.new(1, -12, 0, 30)
		handle.Position = UDim2.fromOffset(6, 4);
		handle.Text = "FLY  Â·  MOVER";
		handle.TextColor3 = Gold
		handle.BackgroundTransparency = 1;
		handle.Font = Enum.Font.GothamBold;
		handle.TextSize = 13;
		handle.Active = true;
		handle.Parent = frame
		bind(handle.InputBegan, function (event)
			if event.UserInputType == Enum.UserInputType.Touch or event.UserInputType == Enum.UserInputType.MouseButton1 then
				drag = { Input = event, Frame = frame, Start = Vector2.new(event.Position.X, event.Position.Y), Origin = frame.AbsolutePosition}
			end
		end)
		panels[#panels + 1] = frame
		return frame
	end
	local function hold(parent, key, text, anchor, position)
		local button = Instance.new("TextButton")
		button.Name = "Fly_" .. key;
		button.Active = true
		button.Size = UDim2.fromOffset(46, 46);
		button.AnchorPoint = anchor;
		button.Position = position
		button.BackgroundColor3 = Color3.fromRGB(60, 49, 22);
		button.TextColor3 = Color3.new(1, 1, 1)
		button.Text = text;
		button.Font = Enum.Font.GothamBold;
		button.TextSize = 20
		button.BorderSizePixel = 0;
		button.AutoButtonColor = false;
		button.Parent = parent
		local corner = Instance.new("UICorner");
		corner.CornerRadius = UDim.new(0, 10);
		corner.Parent = button
		local heldInput = nil
		local function release()
			heldInput = nil;
			fly.Held[key] = false;
			button.BackgroundColor3 = Color3.fromRGB(60, 49, 22)
		end
		holds[#holds + 1] = release
		bind(button.InputBegan, function (event)
			if not fly.Enabled or heldInput then
				return
			end
			if event.UserInputType == Enum.UserInputType.Touch or event.UserInputType == Enum.UserInputType.MouseButton1 then
				heldInput = event;
				fly.Held[key] = true;
				button.BackgroundColor3 = Gold
			end
		end)
		bind(Input.InputEnded, function (event)
			if heldInput and (event == heldInput or (heldInput.UserInputType == Enum.UserInputType.MouseButton1 and event.UserInputType == Enum.UserInputType.MouseButton1)) then
				release()
			end
		end)
	end
	local movement = panel(176, 16)
	hold(movement, "f", "â", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 38))
	hold(movement, "l", "â", Vector2.new(0, 0), UDim2.fromOffset(12, 90))
	hold(movement, "r", "â", Vector2.new(1, 0), UDim2.new(1, -12, 0, 90))
	hold(movement, "b", "â", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 142))
	hold(movement, "u", "â +", Vector2.new(0, 0), UDim2.fromOffset(34, 188))
	hold(movement, "d", "â -", Vector2.new(1, 0), UDim2.new(1, -34, 0, 188))
	bind(Input.InputChanged, function (event)
		if not drag then
			return
		end
		local touch = drag.Input.UserInputType == Enum.UserInputType.Touch
		if (touch and event ~= drag.Input) or (not touch and event.UserInputType ~= Enum.UserInputType.MouseMovement) then
			return
		end
		local delta = Vector2.new(event.Position.X, event.Position.Y) - drag.Start
		local x, y = drag.Origin.X + delta.X, drag.Origin.Y + delta.Y
		local camera = workspace.CurrentCamera
		if camera then
			x = math.clamp(x, 0, math.max(0, camera.ViewportSize.X - drag.Frame.AbsoluteSize.X))
			y = math.clamp(y, 0, math.max(0, camera.ViewportSize.Y - drag.Frame.AbsoluteSize.Y))
		end
		drag.Frame.Position = UDim2.fromOffset(x, y)
	end)
	bind(Input.InputEnded, function (event)
		if drag and (event == drag.Input or (drag.Input.UserInputType == Enum.UserInputType.MouseButton1 and event.UserInputType == Enum.UserInputType.MouseButton1)) then
			drag = nil
		end
	end)
	bind(Input.WindowFocusReleased, function ()
		focused = false;
		drag = nil;
		releaseControls()
	end)
	bind(Input.WindowFocused, function ()
		focused = true
	end)
	bind(Player.CharacterRemoving, function ()
		detachFly();
		restoreSpeed();
		drag = nil
	end)
	bind(Run.PreSimulation, flyStep)
	bind(Run.Heartbeat, speedStep)
	local speedBox = tab:Section({ Title = "Movimiento", Box = true, Opened = true}) do
		local active = false
		local held = {}
		local jumpElapsed = 0
		local function release()
			table.clear(held);
			jumpElapsed = 0
		end
		local function jumpButtonAt(position)
			local gui = Player:FindFirstChildOfClass("PlayerGui")
			local touch = gui and gui:FindFirstChild("TouchGui")
			local controls = touch and touch:FindFirstChild("TouchControlFrame")
			local button = controls and controls:FindFirstChild("JumpButton")
			if not button or not button.Visible or not touch.Enabled then
				return false
			end
			local p, s = button.AbsolutePosition, button.AbsoluteSize
			return position.X >= p.X and position.Y >= p.Y and position.X <= p.X + s.X and position.Y <= p.Y + s.Y
		end
		speedBox:Toggle({ Title = "Salto infinito", Value = false, Callback = function (value)
			active = value;
			release()
			if active and Input:IsKeyDown(Enum.KeyCode.Space) and not Input:GetFocusedTextBox() then
				held.Space = true
			end
		end,})
		bind(Input.InputBegan, function (event)
			if not active or Input:GetFocusedTextBox() then
				return
			end
			if event.KeyCode == Enum.KeyCode.Space then
				held.Space = true
			elseif event.KeyCode == Enum.KeyCode.ButtonA then
				held.Gamepad = true
			elseif event.UserInputType == Enum.UserInputType.Touch and jumpButtonAt(event.Position) then
				held[event] = true
			end
		end)
		bind(Input.InputEnded, function (event)
			if event.KeyCode == Enum.KeyCode.Space then
				held.Space = nil
			elseif event.KeyCode == Enum.KeyCode.ButtonA then
				held.Gamepad = nil
			else
				held[event] = nil
			end
		end)
		bind(Input.WindowFocusReleased, release)
		bind(Input.TextBoxFocused, release)
		bind(Player.CharacterRemoving, release)
		bind(Run.PreSimulation, function (dt)
			if not active or not next(held) or fly.Enabled or Input:GetFocusedTextBox() then
				return
			end
			local char = Player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if not hum or not root or hum.Health <= 0 or hum.Sit or hum.PlatformStand then
				return
			end
			jumpElapsed += dt
			if jumpElapsed >= 0.15 then
				jumpElapsed = 0;
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
			end
			local velocity = root.AssemblyLinearVelocity
			root.AssemblyLinearVelocity = Vector3.new(velocity.X, math.max(85, velocity.Y), velocity.Z)
		end)
		CleanupTasks[#CleanupTasks + 1] = function ()
			active = false;
			release()
		end
	end
	speedBox:Toggle({ Title = "Speed", Value = false, Callback = function (value)
		speed.Enabled = value == true
		if not speed.Enabled then
			restoreSpeed()
		end
	end})
	speedBox:Slider({ Title = "Velocidad", Step = 1, Value = { Min = 16, Max = 50, Default = 26}, Callback = function (value)
		speed.Value = math.clamp(value, 16, 50)
	end})
	local flyBox = speedBox
	flyBox:Toggle({ Title = "Fly", Value = false, Callback = function (value)
		fly.Enabled = value == true
		detachFly()
		if fly.Enabled then
			attachFly();
			flyCollisions()
		end
	end})
	flyBox:Slider({ Title = "Velocidad de vuelo", Step = 1, Value = { Min = 10, Max = 50, Default = 50}, Callback = function (value)
		fly.Speed = math.clamp(value, 10, 50)
	end}) do
		local app = { Dead = false, Noclip = false}
		local movement:{ [string]:any} = { Pairs = {}, Elapsed = 0}
		local toggle
		local function clearNoclip()
			if movement.Folder then
				movement.Folder:Destroy()
			end
			movement.Folder = nil;
			movement.Character = nil;
			movement.Pairs = {};
			movement.Elapsed = 0
		end
		local function updateNoclip(dt, char, root, hum, visiblePose)
			if not app.Noclip then
				if movement.Folder then
					clearNoclip()
				end
				return
			end
			movement.Elapsed += dt
			if movement.Elapsed < 0.12 then
				return
			end
			movement.Elapsed = 0
			if movement.Character ~= char or (movement.Folder and not movement.Folder.Parent) then
				clearNoclip();
				movement.Character = char
			end
			if not movement.Folder then
				local folder = Instance.new("Folder");
				folder.Name = "JUXNoclipPairs";
				folder.Parent = char
				movement.Folder = folder
			end
			local params = movement.Overlap
			if not params then
				params = OverlapParams.new();
				params.FilterType = Enum.RaycastFilterType.Exclude;
				movement.Overlap = params
			end
			params.FilterDescendantsInstances = { char}
			local pose = visiblePose or root.CFrame
			local nearby = workspace:GetPartBoundsInBox(pose, Vector3.new(10, 10, 10), params)
			local feet = pose.Position.Y - hum.HipHeight - root.Size.Y / 2
			local candidates = {}
			for _, part in ipairs(nearby) do
				local model = part:FindFirstAncestorOfClass("Model")
				local isCharacter = model and model:FindFirstChildOfClass("Humanoid")
				if part.CanCollide and not isCharacter then
					local cf, size = part.CFrame, part.Size
					local halfY = (math.abs(cf.RightVector.Y) * size.X + math.abs(cf.UpVector.Y) * size.Y + math.abs(cf.LookVector.Y) * size.Z) / 2
					if part.Position.Y + halfY > feet + 0.6 then
						candidates[#candidates + 1] = part
					end
				end
			end
			table.sort(candidates, function (a, b)
				return (a.Position - pose.Position).Magnitude < (b.Position - pose.Position).Magnitude
			end)
			local keep = {}
			for i = 1, math.min(24, #candidates) do
				keep[candidates[i]] = true
			end
			for obstacle, links in pairs(movement.Pairs) do
				if not keep[obstacle] or not obstacle.Parent then
					for _, link in pairs(links) do
						link:Destroy()
					end
					movement.Pairs[obstacle] = nil
				end
			end
			local body = {}
			for _, part in ipairs(char:GetChildren()) do
				if part:IsA("BasePart") then
					body[part] = true
				end
			end
			for obstacle in pairs(keep) do
				local links = movement.Pairs[obstacle] or {};
				movement.Pairs[obstacle] = links
				for part, link in pairs(links) do
					if not body[part] or not link.Parent then
						link:Destroy();
						links[part] = nil
					end
				end
				for part in pairs(body) do
					if not links[part] then
						local link = Instance.new("NoCollisionConstraint")
						link.Part0 = part;
						link.Part1 = obstacle;
						link.Parent = movement.Folder;
						links[part] = link
					end
				end
			end
		end
		toggle = speedBox:Toggle({ Title = "Noclip", Value = false, Callback = function (value)
			app.Noclip = value == true
			if not app.Noclip then
				clearNoclip()
			end
		end})
		bind(Player.CharacterRemoving, clearNoclip)
		bind(Player.CharacterAdded, clearNoclip)
		bind(Run.Heartbeat, function (dt)
			if app.Dead or not app.Noclip then
				return
			end
			local char = Player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not root or not hum or hum.Health <= 0 then
				clearNoclip();
				return
			end
			local ok, problem = pcall(updateNoclip, dt, char, root, hum, movementPose(root))
			if not ok then
				app.Noclip = false;
				clearNoclip()
				warn("JUXHUB noclip: " .. tostring(problem))
				task.defer(function ()
					if not Window.Destroyed then
						toggle:Set(false)
					end
				end)
			end
		end)
		CleanupTasks[#CleanupTasks + 1] = function ()
			app.Dead = true;
			app.Noclip = false;
			clearNoclip()
		end
	end do
		local enabled, stopped = false, false
		local busy = false
		local pending = nil
		local character = nil
		local originals = {}
		local added = nil
		local toggle
		local history = {}
		local historyRoot, lastVisible, lastDrop
		local invisibleStats = { restores = 0, recoveries = 0}
		local function rememberPose(state, position)
			local now = os.clock()
			local record = { at = now, hidden = state.Hidden.Position, visible = state.Visible.Position, drop = state.Visible.Position - state.Hidden.Position}
			local last = history[#history]
			if last and now - last.at < 0.02 then
				record.at = last.at;
				history[#history] = record
			else
				history[#history + 1] = record
			end
			while #history > 128 or (#history > 0 and now - history[1].at > 2) do
				table.remove(history, 1)
			end
			historyRoot = state.Root;
			lastVisible = position;
			lastDrop = record.drop
		end
		local function recoverDelayedPose()
			local root = historyRoot
			if not enabled or not root or not root.Parent or character ~= Player.Character or not lastVisible or not lastDrop then
				return
			end
			if lastDrop.Y <= 0 or lastVisible.Y - root.Position.Y <= lastDrop.Y * 0.6 then
				return
			end
			local current = root.Position
			local jump = lastVisible.Y - current.Y
			local now = os.clock()
			local best, bestDistance
			for _, record in ipairs(history) do
				if now - record.at <= 2 and jump > record.drop.Y * 0.6 then
					local delta = current - record.hidden
					local horizontal = math.sqrt(delta.X * delta.X + delta.Z * delta.Z)
					if math.abs(delta.Y) <= 6 and horizontal <= 64 then
						local distance = horizontal + math.abs(delta.Y) * 4
						if not bestDistance or distance < bestDistance then
							best = record;
							bestDistance = distance
						end
					end
				end
			end
			if best then
				local position = best.visible + (current - best.hidden)
				root.CFrame = CFrame.new(position) * root.CFrame.Rotation
				lastVisible = position
				invisibleStats.recoveries += 1
			end
		end
		local function restorePose()
			local state = pending
			if not state then
				recoverDelayedPose();
				return
			end
			pending = nil
			if state.Root.Parent then
				local current = state.Root.Position
				local hidden = state.Hidden.Position
				local visible = state.Visible.Position
				if state.CameraVisible then
					rememberPose(state, current)
				elseif math.abs(current.Y - hidden.Y) < math.abs(current.Y - visible.Y) then
					local position = visible + (current - hidden)
					state.Root.CFrame = CFrame.new(position) * state.Root.CFrame.Rotation
					rememberPose(state, state.Root.Position)
					invisibleStats.restores += 1
				else
					lastVisible = current;
					history = {}
				end
			end
			if state.Humanoid.Parent and (state.Humanoid.CameraOffset - state.AppliedOffset).Magnitude < 0.001 then
				state.Humanoid.CameraOffset = state.CameraOffset
			end
		end
		local function clear()
			restorePose()
			if added then
				added:Disconnect();
				added = nil
			end
			for part, value in pairs(originals) do
				pcall(function ()
					if part.Parent and math.abs(part.Transparency - 0.5) < 0.00001 then
						part.Transparency = value
					end
				end)
			end
			table.clear(originals);
			character = nil
			history = {};
			historyRoot = nil;
			lastVisible = nil;
			lastDrop = nil
		end
		local function apply(part)
			if not enabled or stopped then
				return
			end
			if part:IsA("BasePart") and part.Transparency == 0 then
				if originals[part] == nil then
					originals[part] = part.Transparency
				end
				part.Transparency = 0.5
			end
		end
		local function track(char)
			if character == char then
				return
			end
			clear();
			character = char
			if not char then
				return
			end
			for _, part in ipairs(char:GetDescendants()) do
				apply(part)
			end
			added = char.DescendantAdded:Connect(apply)
		end
		local function update()
			restorePose()
			if stopped or not enabled then
				return
			end
			local char = Player.Character
			track(char)
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not root or not hum or hum.Health <= 0 then
				return
			end
			local visible = root.CFrame
			local offset = hum.CameraOffset
			local hidden = visible * CFrame.new(0, -40, 0)
			local applied = offset + hidden:ToObjectSpace(CFrame.new(visible.Position)).Position
			local state = { Root = root, Humanoid = hum, Visible = visible, Hidden = hidden, CameraOffset = offset, AppliedOffset = applied}
			pending = state
			root.CFrame = hidden
			hum.CameraOffset = applied
			Run.RenderStepped:Wait()
			if pending == state then
				restorePose()
			end
		end
		readVisiblePose = function (root)
			if pending and pending.Root == root then
				return CFrame.new(pending.Visible.Position) * root.CFrame.Rotation
			end
			return root.CFrame
		end
		writeVisiblePose = function (root, pose)
			if pending and pending.Root == root then
				pending.Visible = pose
				pending.Hidden = pose * CFrame.new(0, -40, 0)
				pending.AppliedOffset = pending.CameraOffset + pending.Hidden:ToObjectSpace(CFrame.new(pose.Position)).Position
				if pending.CameraVisible then
					root.CFrame = pose
					pending.Humanoid.CameraOffset = pending.CameraOffset
				else
					root.CFrame = pending.Hidden
					pending.Humanoid.CameraOffset = pending.AppliedOffset
				end
			else
				root.CFrame = pose
			end
		end
		local function beforeCamera()
			local state = pending
			local camera = workspace.CurrentCamera
			if stopped or not enabled or not state or not camera then
				return
			end
			if Input.MouseBehavior ~= Enum.MouseBehavior.LockCenter or camera.CameraSubject ~= state.Humanoid then
				return
			end
			if not state.Root.Parent or not state.Humanoid.Parent then
				return
			end
			state.CameraVisible = true
			state.Visible = CFrame.new(state.Visible.Position) * state.Root.CFrame.Rotation
			state.Root.CFrame = state.Visible
			state.Humanoid.CameraOffset = state.CameraOffset
		end
		local function afterCamera()
			local state = pending
			if not state or not state.CameraVisible then
				return
			end
			state.CameraVisible = nil
			if not state.Root.Parent or not state.Humanoid.Parent then
				return
			end
			state.Visible = state.Root.CFrame
			state.Hidden = state.Visible * CFrame.new(0, -40, 0)
			state.AppliedOffset = state.CameraOffset + state.Hidden:ToObjectSpace(CFrame.new(state.Visible.Position)).Position
			state.Root.CFrame = state.Hidden
			state.Humanoid.CameraOffset = state.AppliedOffset
		end
		toggle = speedBox:Toggle({ Title = "Invisibilidad", Value = false, Callback = function (value)
			if stopped then
				return
			end
			enabled = value == true
			clear()
			if enabled then
				track(Player.Character)
			end
		end})
		bind(Player.CharacterRemoving, clear)
		bind(Player.CharacterAdded, function (char)
			clear()
			if enabled then
				track(char)
			end
		end)
		local cameraBinding = "JUXInvisCamera_" .. Player.UserId .. "_" .. tostring(os.clock())
		Run:BindToRenderStep(cameraBinding .. "Before", Enum.RenderPriority.Camera.Value - 1, beforeCamera)
		Run:BindToRenderStep(cameraBinding .. "After", Enum.RenderPriority.Camera.Value + 1, afterCamera)
		bind(Run.Heartbeat, function ()
			if stopped or not enabled or busy then
				return
			end
			busy = true
			local ok, problem = pcall(update)
			busy = false
			if not ok then
				enabled = false;
				pcall(clear)
				warn("JUXHUB invisibilidad: " .. tostring(problem))
				task.defer(function ()
					if not Window.Destroyed then
						toggle:Set(false)
					end
				end)
			end
		end)
		CleanupTasks[#CleanupTasks + 1] = function ()
			stopped = true;
			enabled = false
			Run:UnbindFromRenderStep(cameraBinding .. "Before")
			Run:UnbindFromRenderStep(cameraBinding .. "After")
			clear();
			readVisiblePose = nil;
			writeVisiblePose = nil
		end
	end
	flyBox:Paragraph({ Title = "Controles", Desc = "MuÃ©vete con WASD, joystick o flechas. â + sube y â - baja. Arrastra la barra FLY para mover el panel."})
	CleanupTasks[#CleanupTasks + 1] = function ()
		dead = true;
		fly.Enabled = false;
		speed.Enabled = false
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		detachFly();
		restoreSpeed();
		gui:Destroy()
	end
end
Window:OnDestroy(function ()
	for _, Cleanup in ipairs(CleanupTasks) do
		local OK, Problem = pcall(Cleanup)
		if not OK then
			warn("JUXHUB PLUS: " .. tostring(Problem))
		end
	end
	table.clear(CleanupTasks)
end)
Preferences:restore()
pcall(function ()
	Home:Select()
end)
task.spawn(function ()
	while not Window.Destroyed do
		task.wait(2)
		if Window.Destroyed then
			break
		end
		GameCard.ParagraphFrame:SetDesc(gameDetails())
	end
end)