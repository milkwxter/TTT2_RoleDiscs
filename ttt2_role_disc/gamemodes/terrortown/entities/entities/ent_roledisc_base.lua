if SERVER then
    AddCSLuaFile()
end

DEFINE_BASECLASS("ttt_base_placeable")

ENT.Type = "anim"
ENT.PrintName = "Role Disc"
ENT.Base = "ttt_base_placeable"
ENT.Author = "milkwater"
ENT.Model = "models/role_disc/role_disc.mdl"

-- convars
local cvar_discsEnabled = CreateConVar("ttt2_roledisc_enabled", 1, {FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED}, "Should role discs spawn in a round?", 0, 1)
local cvar_maxDiscs = CreateConVar("ttt2_roledisc_max", 3, {FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED}, "What is the maximum amount of role discs that can spawn in a round.", 0, 10)
local cvar_discsAlertOnRoundStart = CreateConVar("ttt2_roledisc_alert_on_round_start", 1, {FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED}, "Alert players of number of discs on round start?", 0, 1)
local cvar_discsAlertOnUse = CreateConVar("ttt2_roledisc_alert_on_use", 1, {FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED}, "Will the disc alert all players upon use?", 0, 1)

-- my vars
local storedRole
local soundPickup = Sound("disc_used.wav")

function ENT:SetupDataTables()
    BaseClass.SetupDataTables(self)

    self:NetworkVar("Int", 0, "StoredRoleIndex")
end

function ENT:Initialize()
	self:SetModel(self.Model)

    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)

    local b = 8

    self:SetCollisionBounds(Vector(-b, -b, -b), Vector(b, b, b))
	
	-- no player collision
	self:SetCollisionGroup(COLLISION_GROUP_DEBRIS_TRIGGER)

    if SERVER then
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:SetMass(10)
			phys:Wake()
        end

        self:SetUseType(SIMPLE_USE)
		
		-- find table of roles
		local allRoles = roles.GetList()
		local validRoles = {}
		
		-- filter out roles that are disabled
		for _, role in pairs(allRoles) do
			if role:IsSelectable(false) then
				table.insert(validRoles, role)
			end
		end
		
		-- pick one from it
		storedRole = validRoles[math.random(#validRoles)]
		storedRoleIndex = storedRole.index
		self:SetStoredRoleIndex(storedRoleIndex)
		
		-- CVAR: optional debug
		print("Disc has generated a role: " .. storedRole.name)
		
		-- update color
		self:SetColor(storedRole.color)
    end
end

if SERVER then
    function ENT:Use(ply)
        -- make sure the guy using the item exists
        if not IsValid(ply) or not ply:IsPlayer() or not ply:IsActive() then return end
		
        -- make sound for feedback
        self:EmitSound(soundPickup)
		
		-- do something for the player who used it
		ply:SetRole(self:GetStoredRoleIndex(), storedRole.team, true, false)
		SendFullStateUpdate()
		
		-- CVAR: optionally alert players
		if GetConVar("ttt2_roledisc_alert_on_use"):GetBool() then
			LANG.MsgAll("ttt2_roledisc_alert_use", nil, MSG_MSTACK_WARN)
		end
		
        -- delete item so he cant use it again
        self:Remove()
    end
end

if CLIENT then
	local TryT = LANG.TryTranslation
    local ParT = LANG.GetParamTranslation

    local key_params = {
        usekey = Key("+use", "USE"),
        walkkey = Key("+walk", "WALK"),
    }

    ---
    -- Hook that is called if a player uses their use key while focusing on the entity.
    -- Early check if client can use the item
    -- @return bool True to prevent pickup
    -- @realm client
    function ENT:ClientUse()
        local client = LocalPlayer()

        if not IsValid(client) or not client:IsPlayer() or not client:IsActive() then
            return true
        end
    end

    -- handle looking at item
    hook.Add("TTTRenderEntityInfo", "HUDDrawTargetIDRoleDisc", function(tData)
        local client = LocalPlayer()
        local ent = tData:GetEntity()

        if
            not IsValid(client)
            or not client:IsTerror()
            or not client:Alive()
            or not IsValid(ent)
            or tData:GetEntityDistance() > 100
            or ent:GetClass() ~= "ent_roledisc_base"
        then
            return
        end
		
		-- find what role the disc will give
		local roleIndex = ent:GetStoredRoleIndex()
		local role = roles.GetByIndex(roleIndex, {})

        -- enable targetID rendering
        tData:EnableText()
        tData:EnableOutline()
        tData:SetOutlineColor(client:GetRoleColor())

        tData:SetTitle(TryT("ttt2_roledisc_name"))
        tData:SetSubtitle(TryT("ttt2_roledisc_directions"))

        tData:AddDescriptionLine(TryT("ttt2_roledisc_explanation"))
		tData:AddDescriptionLine(ParT("ttt2_roledisc_stored_role", {
                    storedRole = role.name,
                }), role.color)
    end)
end