--[[ ============ ACASOXY00 CHAOS ============
	 Feito pra rodar no Delta (mobile) via loadstring.
	 Tecla/botão flutuante abre o painel.
========================================= ]]

local CONFIG = {
	USER_ID   = 2882929746,          -- sua conta
	USUARIO   = "acasoxy00",
	DECAL_ID  = "",                  -- opcional: ID de decal seu (deixa partículas/sky mais nítidos)
	SOUND_ID  = "",                  -- opcional: ID de som seu
}

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local Lighting     = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")

local plr = Players.LocalPlayer

local IMG = (CONFIG.DECAL_ID ~= "" and ("rbxassetid://" .. CONFIG.DECAL_ID))
	or ("rbxthumb://type=Avatar&id=" .. CONFIG.USER_ID .. "&w=420&h=420")

local SOM_CUSTOM = CONFIG.SOUND_ID ~= "" and ("rbxassetid://" .. CONFIG.SOUND_ID) or nil

local SONS = {
	"rbxasset://sounds/uuhhh.mp3",
	"rbxasset://sounds/electronicpingshort.wav",
	"rbxasset://sounds/bass.wav",
	"rbxasset://sounds/action_falling.mp3",
	"rbxasset://sounds/snap.mp3",
	"rbxasset://sounds/impact_water.mp3",
	"rbxasset://sounds/switch3.wav",
}

local estado = { sky = false, particulas = false, sons = false, caos = false }
local limpeza = { ceu = {}, emissores = {}, conexoes = {}, luz = {}, decais = {} }

--------------------------------------------------------------------
-- util
--------------------------------------------------------------------
local function novoInst(classe, props, pai)
	local i = Instance.new(classe)
	for k, v in pairs(props or {}) do i[k] = v end
	if pai then i.Parent = pai end
	return i
end

local function aviso(txt)
	local l = novoInst("TextLabel", {
		Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold, TextSize = 12,
		TextColor3 = Color3.fromRGB(255, 120, 120), Text = txt,
	}, nil)
	return l
end

--------------------------------------------------------------------
-- painel
--------------------------------------------------------------------
local gui = novoInst("ScreenGui", { Name = "acasoxy00", ResetOnSpawn = false, DisplayOrder = 999 }, plr:WaitForChild("PlayerGui"))

local abrir = novoInst("TextButton", {
	Size = UDim2.fromOffset(64, 64), Position = UDim2.new(1, -80, 0.5, 0),
	BackgroundColor3 = Color3.fromRGB(190, 20, 20), BorderSizePixel = 0,
	Text = "", Parent = gui,
})
novoInst("UICorner", { CornerRadius = UDim.new(1, 0) }, abrir)
novoInst("ImageLabel", {
	Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
	Image = IMG, Parent = abrir,
	ScaleType = Enum.ScaleType.Crop,
}):FindFirstChildOfClass("UICorner")

local painel = novoInst("Frame", {
	Size = UDim2.fromOffset(240, 360), Position = UDim2.new(0.05, 0, 0.15, 0),
	BackgroundColor3 = Color3.fromRGB(16, 16, 16), BorderSizePixel = 0,
	Active = true, Draggable = true, Visible = false, Parent = gui,
})
novoInst("UICorner", { CornerRadius = UDim.new(0, 10) }, painel)

local topo = novoInst("Frame", { Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = Color3.fromRGB(170, 15, 15), BorderSizePixel = 0 }, painel)
novoInst("UICorner", { CornerRadius = UDim.new(0, 10) }, topo)

novoInst("ImageLabel", {
	Size = UDim2.fromOffset(38, 38), Position = UDim2.fromOffset(8, 8),
	BackgroundColor3 = Color3.fromRGB(40, 40, 40), Image = IMG,
	ScaleType = Enum.ScaleType.Crop, Parent = topo,
}, nil)
novoInst("UICorner", { CornerRadius = UDim.new(1, 0) }, topo:GetChildren()[#topo:GetChildren()])

novoInst("TextLabel", {
	Size = UDim2.new(1, -60, 0, 18), Position = UDim2.fromOffset(54, 10),
	BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.new(1, 1, 1),
	Text = CONFIG.USUARIO, Parent = topo,
})
novoInst("TextLabel", {
	Size = UDim2.new(1, -60, 0, 14), Position = UDim2.fromOffset(54, 30),
	BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(255, 200, 200),
	Text = "modo caos", Parent = topo,
})

local lista = novoInst("Frame", { Size = UDim2.new(1, 0, 1, -58), Position = UDim2.fromOffset(0, 58), BackgroundTransparency = 1 }, painel)
novoInst("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, lista)
novoInst("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 6) }, lista)

local function botao(texto, cor)
	local b = novoInst("TextButton", {
		Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = cor or Color3.fromRGB(42, 42, 42),
		BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 13,
		TextColor3 = Color3.new(1, 1, 1), Text = texto,
	}, lista)
	novoInst("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
	return b
end

abrir.MouseButton1Click:Connect(function() painel.Visible = not painel.Visible end)
UIS.InputBegan:Connect(function(i, p)
	if not p and i.KeyCode == Enum.KeyCode.RightShift then painel.Visible = not painel.Visible end
end)

--------------------------------------------------------------------
-- SKYBOX
--------------------------------------------------------------------
local function criarSky()
	if estado.sky then return end
	estado.sky = true

	local DIRS = {
		Vector3.new(0, 0, -1), Vector3.new(0, 0, 1),
		Vector3.new(-1, 0, 0), Vector3.new(1, 0, 0),
		Vector3.new(0, 1, 0),  Vector3.new(0, -1, 0),
	}

	for _, d in ipairs(DIRS) do
		local parte = novoInst("Part", {
			Size = Vector3.new(4000, 4000, 4000), Anchored = true, CanCollide = false,
			CanQuery = false, CastShadow = false, Color = Color3.fromRGB(255, 255, 255),
			Material = Enum.Material.Neon, Parent = workspace,
		})
		for _, face in ipairs(Enum.NormalId:GetEnumItems()) do
			local dec = novoInst("Decal", { Texture = IMG, Face = face, Parent = parte })
			table.insert(limpeza.decais, dec)
		end
		parte.Name = "acaso_ceu"
		table.insert(limpeza.ceu, parte)
	end

	local cam = workspace.CurrentCamera
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local c = workspace.CurrentCamera
		if not c or #limpeza.ceu < 6 then return end
		for i, parte in ipairs(limpeza.ceu) do
			local d = DIRS[i]
			parte.CFrame = CFrame.lookAt(c.CFrame.Position + d * 2200, c.CFrame.Position, Vector3.yAxis)
		end
	end)
	table.insert(limpeza.conexoes, conn)
end

local function removerSky()
	estado.sky = false
	for _, p in ipairs(limpeza.ceu) do p:Destroy() end
	limpeza.ceu = {}
end

--------------------------------------------------------------------
-- PARTÍCULAS
--------------------------------------------------------------------
local function emitterNo(parte)
	local e = novoInst("ParticleEmitter", {
		Texture = IMG, Rate = 45, Lifetime = NumberRange.new(0.8, 1.6),
		Speed = NumberRange.new(4, 12), SpreadAngle = Vector3.new(180, 180, 0),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.6), NumberSequenceKeypoint.new(1, 0) }),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) }),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-120, 120),
		LightEmission = 1, Parent = parte,
	})
	table.insert(limpeza.emissores, e)
end

local function ligarParticulas()
	if estado.particulas then return end
	estado.particulas = true

	local function aplicar(char)
		local hrp = char:WaitForChild("HumanoidRootPart", 5)
		if hrp then emitterNo(hrp) end
	end

	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then aplicar(p.Character) end
	end
	table.insert(limpeza.conexoes, Players.PlayerAdded:Connect(function(p)
		p.CharacterAdded:Connect(function(c) if estado.particulas then aplicar(c) end end)
	end))
	table.insert(limpeza.conexoes, plr.CharacterAdded:Connect(function(c)
		if estado.particulas then aplicar(c) end
	end))
end

local function desligarParticulas()
	estado.particulas = false
	for _, e in ipairs(limpeza.emissores) do pcall(function() e:Destroy() end) end
	limpeza.emissores = {}
end

--------------------------------------------------------------------
-- SONS
--------------------------------------------------------------------
local somConn
local function ligarSons()
	if estado.sons then return end
	estado.sons = true
	local pasta = novoInst("Folder", { Name = "acaso_sons" }, SoundService)

	somConn = task.spawn(function()
		while estado.sons do
			local s = novoInst("Sound", {
				SoundId = SOM_CUSTOM or SONS[math.random(#SONS)],
				Volume = 1.2, PlaybackSpeed = math.random(80, 160) / 100,
				Parent = pasta,
			})
			s:Play()
			task.delay(6, function() if s then s:Destroy() end end)
			task.wait(0.45)
		end
		pasta:Destroy()
	end)
end

local function desligarSons()
	estado.sons = false
	local p = SoundService:FindFirstChild("acaso_sons")
	if p then p:Destroy() end
end

--------------------------------------------------------------------
-- VANDALIZAR / LUZ
--------------------------------------------------------------------
local function vandalizar()
	local alvos = {}
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("BasePart") and d.Name ~= "acaso_ceu" and #alvos < 140 then
			table.insert(alvos, d)
		end
	end
	for _, parte in ipairs(alvos) do
		pcall(function()
			local dec = novoInst("Decal", {
				Texture = IMG, Face = Enum.NormalId.Front,
				Transparency = math.random(0, 60) / 100, Parent = parte,
			})
			table.insert(limpeza.decais, dec)
		end)
	end
end

local function enlouquecerLuz()
	limpeza.luz.cc = novoInst("ColorCorrectionEffect", {
		Saturation = 2.5, Contrast = 0.6, Brightness = 0.15,
		TintColor = Color3.fromRGB(255, 220, 220), Parent = Lighting,
	})
	limpeza.luz.bloom = novoInst("BloomEffect", { Intensity = 1.6, Size = 40, Threshold = 0.6, Parent = Lighting })
	limpeza.luz.amb = Lighting.Ambient
	Lighting.Ambient = Color3.fromRGB(120, 90, 90)
	Lighting.OutdoorAmbient = Color3.fromRGB(140, 110, 110)
end

local function restaurarLuz()
	for _, v in pairs(limpeza.luz) do
		if typeof(v) == "Instance" then pcall(function() v:Destroy() end)
		else Lighting.Ambient = v; Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128) end
	end
	limpeza.luz = {}
end

--------------------------------------------------------------------
-- MATAR GERAL
--------------------------------------------------------------------
local function matarGeral()
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			local h = p.Character:FindFirstChildOfClass("Humanoid")
			if h and h.Health > 0 then
				pcall(function()
					h.Health = 0
					h:ChangeState(Enum.HumanoidStateType.Dead)
				end)
			end
		end
	end
end

--------------------------------------------------------------------
-- BOTÕES
--------------------------------------------------------------------
botao("Skybox do acasoxy", Color3.fromRGB(120, 15, 15)).MouseButton1Click:Connect(function()
	if estado.sky then removerSky() else criarSky() end
end)

botao("Partículas do acasoxy").MouseButton1Click:Connect(function()
	if estado.particulas then desligarParticulas() else ligarParticulas() end
end)

botao("Sons aleatórios").MouseButton1Click:Connect(function()
	if estado.sons then desligarSons() else ligarSons() end
end)

botao("Vandalizar o mapa").MouseButton1Click:Connect(vandalizar)

botao("FUDER O JOGO TODO", Color3.fromRGB(200, 30, 30)).MouseButton1Click:Connect(function()
	if not estado.caos then
		estado.caos = true
		criarSky(); ligarParticulas(); ligarSons(); vandalizar(); enlouquecerLuz()
	else
		estado.caos = false
		removerSky(); desligarParticulas(); desligarSons(); restaurarLuz()
	end
end)

botao("MATAR TODO MUNDO", Color3.fromRGB(240, 180, 0)).MouseButton1Click:Connect(matarGeral)

botao("Restaurar tudo", Color3.fromRGB(70, 70, 70)).MouseButton1Click:Connect(function()
	estado.caos = false
	removerSky(); desligarParticulas(); desligarSons(); restaurarLuz()
	for _, d in ipairs(limpeza.decais) do pcall(function() d:Destroy() end) end
	for _, c in ipairs(limpeza.conexoes) do pcall(function() c:Disconnect() end) end
	limpeza.decais, limpeza.conexoes = {}, {}
end)
