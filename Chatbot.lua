local HttpService = game:GetService("HttpService")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local PathfindingService = game:GetService("PathfindingService")
local Workspace = game:GetService("Workspace")

repeat task.wait() until game:IsLoaded()

local HttpRequest = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or (solara and solara.request) or request
if not HttpRequest then
	game:GetService("StarterGui"):SetCore("SendNotification", {
		Title = "Missing Executor",
		Text = "Your executor does not support http_request.",
		Duration = 5
	})
	return
end

local LP = Players.LocalPlayer
local Character = LP.Character or LP.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")

local KEY_FILE_NAME = "Gemini_Key.txt"
local MEMORY_FILE_NAME = "Gemini_Memory.json"
local SETTINGS_FILE_NAME = "Gemini_Settings.json"
local API_KEY = "" 

local MODEL_URL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash-exp:generateContent"

local MAX_MEMORY_LENGTH = 6 
local API_TIMEOUT_SECONDS = 30

local PLAYER_COOLDOWN = 3.0 
local DEFAULT_API_COOLDOWN = 12.0

local SPAM_THRESHOLD = 10
local SPAM_TIME_WINDOW = 4
local SPAM_PAUSE_DURATION = 10
local GlobalMsgCount = 0
local LastSpamCheck = tick()

local Languages = {
	en = {
		title = "AI CONTROLLER",
		masterSwitch = "Master Switch",
		aiWalk = "AI Walk",
		autoTalk = "Auto Talk (AI)",
		aiRange = "AI Range:",
		chill = "Chill",
		toxic = "Toxic",
		helper = "Helper",
		noob = "Noob",
		customInstruction = "Custom Instruction...",
		extra = "EXTRA",
		goBack = "GO BACK",
		checkConnection = "Check Connection",
		forceReset = "Force Reset Status",
		copyApiWebsite = "Copy API Website",
		deleteKey = "Delete API Key",
		totalUsage = "Total Usage: ",
		pasteKey = "Paste API Key...",
		getKey = "Get Key (Copy Link)",
		initialize = "INITIALIZE",
		copiedLink = "Copied Link!",
		copied = "Copied!",
		statusReset = "Status Reset!",
		systemOnline = "System Online",
		connectionFailed = "Connection Failed",
		pingingAi = "Pinging AI...",
		logInit = "LOG: Initializing...",
		sysWaiting = "SYS: Waiting",
		systemReady = "System Ready",
		online = "Online",
		invalidKey = "Invalid API Key!",
		respawnDetected = "Respawn Detected",
		reconnected = "Reconnected",
		thinking = "Thinking...",
		active = "Active",
		idle = "Idle",
		apiCooldown = "API Cooldown (s):",
		language = "Language:",
		keyDeleted = "Key Deleted!"
	},
	ru = {
		title = "ИИ КОНТРОЛЛЕР",
		masterSwitch = "Главный переключатель",
		aiWalk = "ИИ ходьба",
		autoTalk = "Авто разговор (ИИ)",
		aiRange = "Радиус ИИ:",
		chill = "Спокойный",
		toxic = "Токсичный",
		helper = "Помощник",
		noob = "Новичок",
		customInstruction = "Своя инструкция...",
		extra = "ДОПОЛНИТЕЛЬНО",
		goBack = "НАЗАД",
		checkConnection = "Проверить связь",
		forceReset = "Принудительный сброс",
		copyApiWebsite = "Копировать сайт API",
		deleteKey = "Удалить API ключ",
		totalUsage = "Всего использовано: ",
		pasteKey = "Вставьте API ключ...",
		getKey = "Получить ключ (Копировать)",
		initialize = "ИНИЦИАЛИЗАЦИЯ",
		copiedLink = "Ссылка скопирована!",
		copied = "Скопировано!",
		statusReset = "Статус сброшен!",
		systemOnline = "Система онлайн",
		connectionFailed = "Ошибка подключения",
		pingingAi = "Проверка ИИ...",
		logInit = "ЛОГ: Инициализация...",
		sysWaiting = "СИС: Ожидание",
		systemReady = "Система готова",
		online = "Онлайн",
		invalidKey = "Неверный API ключ!",
		respawnDetected = "Обнаружено возрождение",
		reconnected = "Переподключено",
		thinking = "Думаю...",
		active = "Активно",
		idle = "Ожидание",
		apiCooldown = "Задержка API (сек):",
		language = "Язык:",
		keyDeleted = "Ключ удален!"
	},
	pt = {
		title = "CONTROLADOR IA",
		masterSwitch = "Interruptor Principal",
		aiWalk = "IA Andar",
		autoTalk = "Falar Auto (IA)",
		aiRange = "Alcance IA:",
		chill = "Relaxado",
		toxic = "Tóxico",
		helper = "Ajudante",
		noob = "Novato",
		customInstruction = "Instrução personalizada...",
		extra = "EXTRA",
		goBack = "VOLTAR",
		checkConnection = "Verificar Conexão",
		forceReset = "Redefinição forçada",
		copyApiWebsite = "Copiar site API",
		deleteKey = "Excluir chave API",
		totalUsage = "Uso total: ",
		pasteKey = "Cole a chave API...",
		getKey = "Obter chave (Copiar link)",
		initialize = "INICIALIZAR",
		copiedLink = "Link copiado!",
		copied = "Copiado!",
		statusReset = "Status redefinido!",
		systemOnline = "Sistema online",
		connectionFailed = "Falha na conexão",
		pingingAi = "Pingando IA...",
		logInit = "LOG: Initializing...",
		sysWaiting = "SIS: Aguardando",
		systemReady = "Sistema pronto",
		online = "Online",
		invalidKey = "Chave API inválida",
		respawnDetected = "Respawn detectado",
		reconnected = "Reconectado",
		thinking = "Pensando...",
		active = "Ativo",
		idle = "Ocioso",
		apiCooldown = "Cooldown API (s):",
		language = "Idioma:",
		keyDeleted = "Chave excluída!"
	},
	es = {
		title = "CONTROLADOR IA",
		masterSwitch = "Interruptor principal",
		aiWalk = "IA Caminar",
		autoTalk = "Hablar Auto (IA)",
		aiRange = "Rango IA:",
		chill = "Relajado",
		toxic = "Tóxico",
		helper = "Ayudante",
		noob = "Novato",
		customInstruction = "Instrucción personalizada...",
		extra = "EXTRA",
		goBack = "VOLVER",
		checkConnection = "Verificar conexión",
		forceReset = "Restablecer forzado",
		copyApiWebsite = "Copiar sitio API",
		deleteKey = "Eliminar clave API",
		totalUsage = "Uso total: ",
		pasteKey = "Pegar clave API...",
		getKey = "Obtener clave (Copiar enlace)",
		initialize = "INICIALIZAR",
		copiedLink = "¡Enlace copiado!",
		copied = "¡Copiado!",
		statusReset = "¡Estado restablecido!",
		systemOnline = "Sistema en línea",
		connectionFailed = "Conexión fallida",
		pingingAi = "Pinging IA...",
		logInit = "LOG: Initializing...",
		sysWaiting = "SIS: Esperando",
		systemReady = "Sistema listo",
		online = "En línea",
		invalidKey = "Clave API inválida",
		serversBusy = "Servidores ocupados (Espere)",
		respawnDetected = "Respawn detectado",
		reconnected = "Reconectado",
		thinking = "Pensando...",
		active = "Ativo",
		idle = "Inactivo",
		apiCooldown = "Cooldown API (s):",
		language = "Idioma:",
		keyDeleted = "¡Clave eliminada!"
	}
}

local CurrentLanguage = "en"
local T = Languages[CurrentLanguage]

local Config = {
	MaxDistance = 25,
	ApiCooldown = DEFAULT_API_COOLDOWN
}

local Settings = {
	Chat_Enabled = false,
	Auto_Walk = false,
	Auto_Talk = false
}

local BasePersona = "Role:Roblox Player.Brief."
local CurrentPersona = BasePersona
local PlayerCooldowns = {}
local ChatHistory = {} 
local PersonaButtons = {}
local TotalTokens = 0
local IsThinking = false 
local ThinkingStartTime = 0
local NextReqTime = 0

local ScreenGui, ConsoleLine1, ConsoleLine2, MainFrame, NormalContainer, ExtraContainer, TokenLabel, AuthFrame, KeyInput
local CooldownInput, LanguageDropdown, DeleteKeyBtn
local MasterToggle, WalkToggle, TalkToggle
local CheckStatusBtn, ForceResetBtn, CopyLinkExtraBtn, GetKeyBtn, ConnectBtn

local function SaveSettings()
	if not writefile then return end
	local data = {
		language = CurrentLanguage,
		cooldown = Config.ApiCooldown,
		maxDistance = Config.MaxDistance
	}
	pcall(function()
		writefile(SETTINGS_FILE_NAME, HttpService:JSONEncode(data))
	end)
end

local function LoadSettings()
	if not isfile or not isfile(SETTINGS_FILE_NAME) then return end
	pcall(function()
		local content = readfile(SETTINGS_FILE_NAME)
		local data = HttpService:JSONDecode(content)
		if data.language and Languages[data.language] then 
			CurrentLanguage = data.language
			T = Languages[CurrentLanguage]
		end
		if data.cooldown then Config.ApiCooldown = data.cooldown end
		if data.maxDistance then Config.MaxDistance = data.maxDistance end
	end)
end

local function UpdateConsole(text, status)
	if not ScreenGui or not ScreenGui.Parent then return end
	if text then 
		if #text > 35 then text = text:sub(1, 32) .. "..." end
		ConsoleLine1.Text = text 
	end
	if status then ConsoleLine2.Text = "SYS: " .. status end
end

local function SaveMemory()
	if not writefile then return end
	local data = {
		history = ChatHistory,
		persona = CurrentPersona
	}
	pcall(function()
		writefile(MEMORY_FILE_NAME, HttpService:JSONEncode(data))
	end)
end

local function LoadMemory()
	if not isfile or not isfile(MEMORY_FILE_NAME) then return end
	pcall(function()
		local content = readfile(MEMORY_FILE_NAME)
		local data = HttpService:JSONDecode(content)
		if data.history then ChatHistory = data.history end
		if data.persona then CurrentPersona = data.persona end
	end)
end

local function SendChatMessage(text)
	if not text or text:gsub("%s+", "") == "" then return end
	local messageSent = false
	if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
		local channels = TextChatService:FindFirstChild("TextChannels")
		if channels then
			local targetChannel = channels:FindFirstChild("RBXGeneral") or channels:FindFirstChild("General")
			if targetChannel then
				pcall(function() targetChannel:SendAsync(text) messageSent = true end)
			end
		end
	end
	if not messageSent then
		local events = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
		if events then
			local sayRequest = events:FindFirstChild("SayMessageRequest")
			if sayRequest then
				pcall(function() sayRequest:FireServer(text, "All") messageSent = true end)
			end
		end
	end
	if not messageSent then
		pcall(function() game:GetService("Players"):Chat(text) end)
	end
end

local function WipeKeyData()
	if isfile and isfile(KEY_FILE_NAME) then delfile(KEY_FILE_NAME) end
	API_KEY = ""
end

local function DestroySystem()
	SaveMemory()
	SaveSettings()
	Settings.Chat_Enabled = false
	Settings.Auto_Walk = false
	Settings.Auto_Talk = false
	if ScreenGui then ScreenGui:Destroy() end
end

LP.CharacterAdded:Connect(function(newChar)
	Character = newChar
	Humanoid = newChar:WaitForChild("Humanoid", 10)
	RootPart = newChar:WaitForChild("HumanoidRootPart", 10)
	UpdateConsole(T.respawnDetected, T.reconnected)
end)

ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GeminiSystem_Clean"
ScreenGui.ResetOnSpawn = false
if game.CoreGui:FindFirstChild("GeminiSystem_Clean") then game.CoreGui.GeminiSystem_Clean:Destroy() end
ScreenGui.Parent = game:GetService("CoreGui")

local function MakeDraggable(frame)
	local dragging, dragInput, dragStart, startPos
	local function update(input)
		local delta = input.Position - dragStart
		frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
	frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	frame.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then update(input) end
	end)
end

ConsoleFrame = Instance.new("Frame")
ConsoleFrame.Size = UDim2.new(0, 280, 0, 65)
ConsoleFrame.Position = UDim2.new(0.02, 0, 0.02, 0)
ConsoleFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
ConsoleFrame.BackgroundTransparency = 0.1
ConsoleFrame.Parent = ScreenGui
Instance.new("UICorner", ConsoleFrame).CornerRadius = UDim.new(0, 8)
MakeDraggable(ConsoleFrame)

ConsoleLine1 = Instance.new("TextLabel")
ConsoleLine1.Size = UDim2.new(0.95, 0, 0.45, 0)
ConsoleLine1.Position = UDim2.new(0.025, 0, 0.1, 0)
ConsoleLine1.BackgroundTransparency = 1
ConsoleLine1.Text = T.logInit
ConsoleLine1.TextColor3 = Color3.fromRGB(46, 204, 113)
ConsoleLine1.TextXAlignment = Enum.TextXAlignment.Left
ConsoleLine1.Font = Enum.Font.Code
ConsoleLine1.TextSize = 13
ConsoleLine1.Parent = ConsoleFrame

ConsoleLine2 = Instance.new("TextLabel")
ConsoleLine2.Size = UDim2.new(0.95, 0, 0.45, 0)
ConsoleLine2.Position = UDim2.new(0.025, 0, 0.5, 0)
ConsoleLine2.BackgroundTransparency = 1
ConsoleLine2.Text = T.sysWaiting
ConsoleLine2.TextColor3 = Color3.fromRGB(200, 200, 200)
ConsoleLine2.TextXAlignment = Enum.TextXAlignment.Left
ConsoleLine2.Font = Enum.Font.Code
ConsoleLine2.TextSize = 12
ConsoleLine2.Parent = ConsoleFrame

AuthFrame = Instance.new("Frame")
AuthFrame.Size = UDim2.new(0, 300, 0, 180)
AuthFrame.Position = UDim2.new(0.5, -150, 0.5, -90)
AuthFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
AuthFrame.Parent = ScreenGui
AuthFrame.Visible = false
Instance.new("UICorner", AuthFrame).CornerRadius = UDim.new(0, 10)
MakeDraggable(AuthFrame)

local CloseAuth = Instance.new("TextButton")
CloseAuth.Size = UDim2.new(0, 25, 0, 25)
CloseAuth.Position = UDim2.new(1, -30, 0, 5)
CloseAuth.BackgroundColor3 = Color3.fromRGB(192, 57, 43)
CloseAuth.Text = "X"
CloseAuth.TextColor3 = Color3.fromRGB(255,255,255)
CloseAuth.Font = Enum.Font.GothamBold
CloseAuth.Parent = AuthFrame
Instance.new("UICorner", CloseAuth).CornerRadius = UDim.new(0,4)
CloseAuth.MouseButton1Click:Connect(DestroySystem)

KeyInput = Instance.new("TextBox")
KeyInput.Size = UDim2.new(0.9, 0, 0, 40)
KeyInput.Position = UDim2.new(0.05, 0, 0.20, 0)
KeyInput.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
KeyInput.PlaceholderText = T.pasteKey
KeyInput.Text = ""
KeyInput.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyInput.Parent = AuthFrame
Instance.new("UICorner", KeyInput).CornerRadius = UDim.new(0, 6)

GetKeyBtn = Instance.new("TextButton")
GetKeyBtn.Size = UDim2.new(0.9, 0, 0, 25)
GetKeyBtn.Position = UDim2.new(0.05, 0, 0.45, 0)
GetKeyBtn.BackgroundColor3 = Color3.fromRGB(52, 152, 219)
GetKeyBtn.Text = T.getKey
GetKeyBtn.Font = Enum.Font.Gotham
GetKeyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
GetKeyBtn.TextSize = 12
GetKeyBtn.Parent = AuthFrame
Instance.new("UICorner", GetKeyBtn).CornerRadius = UDim.new(0, 6)

GetKeyBtn.MouseButton1Click:Connect(function()
	if setclipboard then
		setclipboard("https://aistudio.google.com/app/api-keys")
		GetKeyBtn.Text = T.copiedLink
		task.wait(1)
		GetKeyBtn.Text = T.getKey
	end
end)

ConnectBtn = Instance.new("TextButton")
ConnectBtn.Size = UDim2.new(0.9, 0, 0, 35)
ConnectBtn.Position = UDim2.new(0.05, 0, 0.70, 0)
ConnectBtn.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
ConnectBtn.Text = T.initialize
ConnectBtn.Font = Enum.Font.GothamBold
ConnectBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ConnectBtn.Parent = AuthFrame
Instance.new("UICorner", ConnectBtn).CornerRadius = UDim.new(0, 6)

MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 260, 0, 510)
MainFrame.Position = UDim2.new(0.1, 0, 0.3, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.Visible = false
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)
MakeDraggable(MainFrame)

local MainTitle = Instance.new("TextLabel")
MainTitle.Text = T.title
MainTitle.Size = UDim2.new(1, 0, 0, 30)
MainTitle.BackgroundTransparency = 1
MainTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
MainTitle.Font = Enum.Font.GothamBold
MainTitle.Parent = MainFrame

local CloseMain = Instance.new("TextButton")
CloseMain.Size = UDim2.new(0, 25, 0, 25)
CloseMain.Position = UDim2.new(1, -30, 0, 5)
CloseMain.BackgroundColor3 = Color3.fromRGB(192, 57, 43)
CloseMain.Text = "X"
CloseMain.TextColor3 = Color3.fromRGB(255,255,255)
CloseMain.Font = Enum.Font.GothamBold
CloseMain.Parent = MainFrame
Instance.new("UICorner", CloseMain).CornerRadius = UDim.new(0,4)
CloseMain.MouseButton1Click:Connect(DestroySystem)

NormalContainer = Instance.new("Frame")
NormalContainer.Size = UDim2.new(1, 0, 0.88, 0)
NormalContainer.Position = UDim2.new(0, 0, 0.07, 0)
NormalContainer.BackgroundTransparency = 1
NormalContainer.Parent = MainFrame

local ToggleContainer = Instance.new("Frame")
ToggleContainer.Size = UDim2.new(0.9, 0, 0, 160)
ToggleContainer.Position = UDim2.new(0.05, 0, 0.02, 0)
ToggleContainer.BackgroundTransparency = 1
ToggleContainer.Parent = NormalContainer

function CreateToggle(text, key, yPos)
	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(1, 0, 0, 25)
	Btn.Position = UDim2.new(0, 0, 0, yPos)
	Btn.BackgroundColor3 = Settings[key] and Color3.fromRGB(46, 204, 113) or Color3.fromRGB(231, 76, 60)
	Btn.Text = text .. ": " .. (Settings[key] and "ON" or "OFF")
	Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	Btn.Font = Enum.Font.GothamSemibold
	Btn.TextSize = 12
	Btn.Parent = ToggleContainer
	Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 6)
	Btn.MouseButton1Click:Connect(function()
		Settings[key] = not Settings[key]
		Btn.Text = text .. ": " .. (Settings[key] and "ON" or "OFF")
		Btn.BackgroundColor3 = Settings[key] and Color3.fromRGB(46, 204, 113) or Color3.fromRGB(231, 76, 60)
	end)
	return Btn
end

MasterToggle = CreateToggle(T.masterSwitch, "Chat_Enabled", 0)
WalkToggle = CreateToggle(T.aiWalk, "Auto_Walk", 30)
TalkToggle = CreateToggle(T.autoTalk, "Auto_Talk", 60)

local RangeLabel = Instance.new("TextLabel")
RangeLabel.Text = T.aiRange
RangeLabel.Size = UDim2.new(0.4, 0, 0, 25)
RangeLabel.Position = UDim2.new(0, 0, 0, 95)
RangeLabel.BackgroundTransparency = 1
RangeLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
RangeLabel.Font = Enum.Font.Gotham
RangeLabel.TextXAlignment = Enum.TextXAlignment.Left
RangeLabel.Parent = ToggleContainer

local RangeInput = Instance.new("TextBox")
RangeInput.Size = UDim2.new(0.5, 0, 0, 25)
RangeInput.Position = UDim2.new(0.5, 0, 0, 95)
RangeInput.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
RangeInput.Text = tostring(Config.MaxDistance)
RangeInput.TextColor3 = Color3.fromRGB(255, 255, 255)
RangeInput.Parent = ToggleContainer
Instance.new("UICorner", RangeInput).CornerRadius = UDim.new(0, 6)

RangeInput.FocusLost:Connect(function()
	local num = tonumber(RangeInput.Text)
	if num then
		Config.MaxDistance = num
		SaveSettings()
		RangeInput.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
		task.wait(0.5)
		RangeInput.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	else
		RangeInput.Text = tostring(Config.MaxDistance)
	end
end)

local PersonaContainer = Instance.new("Frame")
PersonaContainer.Size = UDim2.new(0.9, 0, 0, 100)
PersonaContainer.Position = UDim2.new(0
