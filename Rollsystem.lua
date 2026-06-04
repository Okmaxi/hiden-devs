-- HECHO POR okmaxi /MADE BY okmaxi

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AuraConfig = require(ReplicatedStorage:WaitForChild("AuraConfig"))
local RNGFolder  = ReplicatedStorage:WaitForChild("RNG")
local Remotes    = ReplicatedStorage:WaitForChild("Remotes")

local RollRequestEvent = Remotes:FindFirstChild("RollRequest")
if not RollRequestEvent then
	RollRequestEvent = Instance.new("RemoteEvent")
	RollRequestEvent.Name = "RollRequest"
	RollRequestEvent.Parent = Remotes
end

local RollResultEvent = Remotes:FindFirstChild("RollResult")
if not RollResultEvent then
	RollResultEvent = Instance.new("RemoteEvent")
	RollResultEvent.Name = "RollResult"
	RollResultEvent.Parent = Remotes
end

local Cooldowns = {}
local PlayerRNG = {}
local obitoSpawnThreads = {}
local determinationSpawnThreads = {}
_G.PlayerRNG = PlayerRNG

if not _G.SkillCooldowns then _G.SkillCooldowns = {} end

local COOLDOWN_TIME = 3

local function PickAura(luckMultiplier)
	local totalWeight = 0
	local weights = {}

	for _, aura in ipairs(AuraConfig) do
		local adjusted = aura.Chance * luckMultiplier
		table.insert(weights, { aura = aura, weight = adjusted })
		totalWeight = totalWeight + adjusted
	end

	local roll = math.random() * totalWeight
	local cumulative = 0

	for _, entry in ipairs(weights) do
		cumulative = cumulative + entry.weight
		if roll <= cumulative then
			return entry.aura
		end
	end

	return weights[#weights].aura
end

local function EquipAura(player, auraName)
	local character = player.Character
	if not character then return end

	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return end

	local bodyParts = {"Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg", "HumanoidRootPart"}

	if obitoSpawnThreads[player.UserId] then
		task.cancel(obitoSpawnThreads[player.UserId])
		obitoSpawnThreads[player.UserId] = nil
	end
	if determinationSpawnThreads[player.UserId] then
		task.cancel(determinationSpawnThreads[player.UserId])
		determinationSpawnThreads[player.UserId] = nil
	end

	for _, partName in ipairs(bodyParts) do
		local part = character:FindFirstChild(partName)
		if part then
			for _, child in ipairs(part:GetChildren()) do
				if child:IsA("Attachment") and child:GetAttribute("IsAura") then
					child:Destroy()
				end
			end
		end
	end

	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Accessory") and child:GetAttribute("IsObitoAccessory") then
			child:Destroy()
		end
	end

	if auraName == "BlackFlash" then return end

	if auraName == "Obito" then
		local obitoFolder = RNGFolder:FindFirstChild("Obito")
		if not obitoFolder then return end

		local auraAttachment = obitoFolder:FindFirstChild("Attachment")
		if not auraAttachment then return end

		local thread = task.spawn(function()
			local allParts = {"Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg", "HumanoidRootPart"}

			for _, partName in ipairs(allParts) do
				local part = character:WaitForChild(partName, 5)
				if not part then continue end

				for _, child in ipairs(part:GetChildren()) do
					if child:IsA("Attachment") and child:GetAttribute("IsAura") then
						child:Destroy()
					end
				end

				local clone = auraAttachment:Clone()
				clone.Name = "ObitoAura"
				clone:SetAttribute("IsAura", true)
				clone.Parent = part

				local trail = clone:FindFirstChildWhichIsA("Trail", true)
				local windEnd = clone:FindFirstChild("rightlegwindend")
				local windStart = clone:FindFirstChild("rightlegwindstart")
				if trail then
					if windEnd and windStart then
						trail.Attachment0 = windEnd
						trail.Attachment1 = windStart
					else
						trail.Enabled = false
					end
				end

				for _, desc in ipairs(clone:GetDescendants()) do
					if desc:IsA("ParticleEmitter") then
						desc.Enabled = true
					end
				end
			end

			obitoSpawnThreads[player.UserId] = nil

			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				local InsertService = game:GetService("InsertService")
				local success, result = pcall(function()
					return InsertService:LoadAsset(132375430855836)
				end)
				if success and result then
					local accessory = result:FindFirstChildOfClass("Accessory")
					if accessory then
						accessory:SetAttribute("IsObitoAccessory", true)
						humanoid:AddAccessory(accessory)
					end
					result:Destroy()
				end
			end
		end)

		obitoSpawnThreads[player.UserId] = thread
		return
	end

	if auraName == "Determination" then
		local determinationFolder = RNGFolder:FindFirstChild("Determination")
		if not determinationFolder then return end

		local auraAttachment = determinationFolder:FindFirstChild("Attachment")
		if not auraAttachment then return end

		local thread = task.spawn(function()
			local allParts = {"Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg", "HumanoidRootPart"}

			for _, partName in ipairs(allParts) do
				local part = character:WaitForChild(partName, 5)
				if not part then continue end

				for _, child in ipairs(part:GetChildren()) do
					if child:IsA("Attachment") and child:GetAttribute("IsAura") then
						child:Destroy()
					end
				end

				local clone = auraAttachment:Clone()
				clone.Name = "DeterminationAura"
				clone:SetAttribute("IsAura", true)
				clone.Parent = part

				for _, desc in ipairs(clone:GetDescendants()) do
					if desc:IsA("ParticleEmitter") then
						desc.Enabled = true
					end
				end
			end

			determinationSpawnThreads[player.UserId] = nil
		end)

		determinationSpawnThreads[player.UserId] = thread
		return
	end

	if auraName == "Chaos" then
		local chaosFolder = RNGFolder:FindFirstChild("Chaos")
		if not chaosFolder then return end

		local auraAttachment = chaosFolder:FindFirstChild("Attachment")
		if not auraAttachment then return end

		local legParts = {"Left Leg", "Right Leg"}
		for _, partName in ipairs(legParts) do
			local part = character:WaitForChild(partName, 5)
			if not part then continue end

			for _, child in ipairs(part:GetChildren()) do
				if child:IsA("Attachment") and child:GetAttribute("IsAura") then
					child:Destroy()
				end
			end

			local clone = auraAttachment:Clone()
			clone.Name = "ChaosAura"
			clone:SetAttribute("IsAura", true)
			clone.Parent = part

			for _, desc in ipairs(clone:GetDescendants()) do
				if desc:IsA("ParticleEmitter") then
					desc.Enabled = true
				end
			end
		end
		return
	end

	local auraFolder = RNGFolder:FindFirstChild(auraName)
	if not auraFolder then
		warn("[RollService] No se encontro la carpeta: " .. auraName)
		return
	end

	for _, attachment in ipairs(auraFolder:GetChildren()) do
		if attachment:IsA("Attachment") then
			local clone = attachment:Clone()
			clone:SetAttribute("IsAura", true)
			clone.Parent = humanoidRootPart
		end
	end
end

RollRequestEvent.OnServerEvent:Connect(function(player)
	local userId = player.UserId
	if Cooldowns[userId] then return end

	-- Bloquear Roll si esta en el spawn
	if _G.PlayersInSpawn and _G.PlayersInSpawn[userId] then return end

	if _G.SkillCooldowns[userId] then
		_G.SkillCooldowns[userId] = {}
	end

	local luck = 1.00
	if _G.PlayerData and _G.PlayerData[userId] then
		luck = _G.PlayerData[userId].Luck or 1.00
	else
		warn("[RollService] PlayerData no encontrado para userId: " .. userId)
	end
	print("[RollService] Luck usada: " .. luck)
	local chosenAura = PickAura(luck)
	PlayerRNG[userId] = chosenAura.Name
	EquipAura(player, chosenAura.Name)
	RollResultEvent:FireClient(player, chosenAura.Name, chosenAura.Color, chosenAura.Rarity)
	-- Anunciar si es un RNG raro
	local announceList = {"Sharingan", "Omega", "Obito", "Chaos"}
	for _, rareName in ipairs(announceList) do
		if chosenAura.Name == rareName then
			local bindable = ReplicatedStorage:FindFirstChild("RareRollAnnounce")
			if bindable then
				bindable:Fire(player.Name, chosenAura.Name)
			end
			break
		end
	end

	for _, tool in ipairs(player.Backpack:GetChildren()) do
		if tool:GetAttribute("IsSkill") then tool:Destroy() end
	end
	local char = player.Character
	if char then
		for _, tool in ipairs(char:GetChildren()) do
			if tool:IsA("Tool") and tool:GetAttribute("IsSkill") then
				tool:Destroy()
			end
		end
	end

	local EquipSkillsEvent = Remotes:FindFirstChild("EquipSkills")
	if not EquipSkillsEvent then
		EquipSkillsEvent = Instance.new("RemoteEvent")
		EquipSkillsEvent.Name = "EquipSkills"
		EquipSkillsEvent.Parent = Remotes
	end

	local rngWithSkills = {
		"Fire", "Sharingan", "Electro", "Cuts", "Omega",
		"Water", "Obito", "Determination", "Chaos"
	}

	local hasSkills = false
	for _, name in ipairs(rngWithSkills) do
		if name == chosenAura.Name then
			hasSkills = true
			break
		end
	end

	if hasSkills then
		EquipSkillsEvent:FireClient(player, chosenAura.Name)
	else
		EquipSkillsEvent:FireClient(player, "NONE")
	end

	Cooldowns[userId] = true
	task.delay(COOLDOWN_TIME, function()
		Cooldowns[userId] = nil
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	Cooldowns[player.UserId] = nil
	PlayerRNG[player.UserId] = nil
	obitoSpawnThreads[player.UserId] = nil
	determinationSpawnThreads[player.UserId] = nil
	if _G.SkillCooldowns then
		_G.SkillCooldowns[player.UserId] = nil
	end
end)

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		local EquipSkillsEvent = Remotes:FindFirstChild("EquipSkills")
		if EquipSkillsEvent then
			EquipSkillsEvent:FireClient(player, "NONE")
		end

		PlayerRNG[player.UserId] = nil

		local bodyParts = {"Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg", "HumanoidRootPart"}
		for _, partName in ipairs(bodyParts) do
			local part = character:FindFirstChild(partName)
			if part then
				for _, child in ipairs(part:GetChildren()) do
					if child:IsA("Attachment") and child:GetAttribute("IsAura") then
						child:Destroy()
					end
				end
			end
		end

		for _, child in ipairs(character:GetChildren()) do
			if child:IsA("Accessory") and child:GetAttribute("IsObitoAccessory") then
				child:Destroy()
			end
		end

		local hum = character:WaitForChild("Humanoid", 5)
		if hum then hum.WalkSpeed = 16 end
	end)
end)
