SkinManager = {}
SkinManager.__index = SkinManager

--- LoadSkin - Loads a skin, including model switching
--- ApplySkin - Applies the appearance without changing the model
--- LoadClothes - Applies clothes
--- GetCurrentSkin - Returns the currently applied skin table
--- SaveSkin - Sends the current skin data to the framework to save
--- SetPedModel - Handles male/female model loading
--- InitDefaultSkin - Creates a new character skin based on defaults

| Layer                              | Responsibility                                       | Example Function                          |
| ---------------------------------- | ---------------------------------------------------- | ----------------------------------------- |
| **Ped Layer (low-level)**          | Controls the actual GTA model, appearance, and props | `SetPedModel`, `ApplySkin`, `LoadClothes` |
| **Logic Layer (mid-level)**        | Decides *when and how* to apply changes              | `LoadSkin`, `InitDefaultSkin`             |
| **Persistence Layer (high-level)** | Handles saving/loading from DB or file               | `SaveSkin`, `GetCurrentSkin`              |

function SkinManager:new()
    local self = setmetatable({}, SkinManager)
    self.ped = PlayerPedId()
    self.skin = {}
    self.lastSkin = {}
    self.lastSex = -1
    return self
end

--- Applies the appearance without changing the model
--- @param skin table
--- @param saveSkin? boolean
--- @return boolean
function SkinManager:ApplySkin(skin, saveSkin)
    assert(type(skin) == "table", "ApplySkin - skin must be a table!")
    assert(next(skin), "ApplySkin - skin is empty!")
    if saveSkin then assert(type(saveSkin) == "boolean", "ApplySkin - saveSkin must be a boolean!")
end

---@param model string | integer
---@return integer
function SkinManager:SetModel(model)
    assert(type(model) == 'string' or math.type(model) == 'integer', "[SetModel] model must be a string or integer!")

    local modelHash = type(model) == 'string' and joaat(model) or model
    assert(IsModelValid(modelHash), "SetPedModel - The model of ped is invalid!")
    assert(IsModelAPed(modelHash), "SetPedModel - This model is not a ped!")

    if not HasModelLoaded(modelHash) then
        RequestModel(modelHash)
        while not HasModelLoaded(modelHash) do Wait(250) end
    end

    SetPlayerModel(PlayerId(), modelHash)
    local ped = PlayerPedId()
    SetPedDefaultComponentVariation(ped)

    SetModelAsNoLongerNeeded(modelHash)
    return ped
end

function SkinManager:LoadClothes()
end

function SkinManager:LoadSkin(skin)
    local sex = skin["sex"]
end

function SkinManager:InitDefaultSkin()
end

function SkinManager:GetCurrentSkin()
    return self.skin
end

--- Sends the current skin data to the framework to save
---@param skin table
function SkinManager:SaveSkin(skin)
    assert(type(skin) == "table", "SaveSkin - skin must be a table!")
    assert(next(skin), "SaveSkin - skin is empty!")
end


local skinManager = SkinManager:new()

export("GetCurrentSkin", function()
    return skinManager:GetCurrentSkin()
end)

export("ApplySkin", function())
