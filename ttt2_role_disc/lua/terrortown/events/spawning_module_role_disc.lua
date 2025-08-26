if SERVER then
	-- custom function to spawn items around map
	local function spawnItemsAroundMap(itemToSpawn)
		-- limit by defined max and found items
		local spawns = ents.FindByClass("item_*")
		local maxDiscs = GetConVar("ttt2_roledisc_max"):GetInt()
		local numDiscs = math.random(0, maxDiscs)
		
		local amount
		if(#spawns < numDiscs) then
			amount = #spawns
		else
			amount = numDiscs
		end
		
		-- iteration time
		for i = 1, amount do
			local index = math.random(#spawns)
			local spwn = spawns[index]
			local spwn_name = spwn:GetClass()
			local ent = ents.Create(itemToSpawn)

			ent:SetPos(spwn:GetPos())
			
			local ang = ent:GetAngles()
			ang:RotateAroundAxis(ang:Up(), 90)
			ent:SetAngles(ang)
			
			ent:Spawn()
			ent:PhysicsInit(SOLID_VPHYSICS)
			spwn:Remove()
			table.remove(spawns, index)
			local newSpwn = ents.Create(spwn_name)

			newSpwn:SetPos(ent:GetPos() + Vector(0, 200, 0))
			newSpwn:Spawn()
		end
		
		if GetConVar("ttt2_roledisc_alert_on_round_start"):GetBool() and amount > 0 then
			LANG.MsgAll("ttt2_roledisc_alert_round_start", {amountOfDiscs = amount}, MSG_MSTACK_WARN)
		end
	end
	
	-- when round starts, spawn my stuff
	hook.Add("TTTBeginRound", "BeginRoundSpawnRoleDiscs", function()
		if GetConVar("ttt2_roledisc_enabled"):GetBool() == true then
			spawnItemsAroundMap("ent_roledisc_base")
		end
	end)
end