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
			local encoded = table.concat({
				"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"
			})
			local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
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
