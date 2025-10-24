SkinManager = {}
SkinManager.__index = SkinManager

--- LoadSkin - Loads a skin, including model switching
--- ApplySkin - Applies the appearance without changing the model
--- LoadClothes - Applies clothes
--- GetCurrentSkin - Returns the currently applied skin table
--- SaveSkin - Sends the current skin data to the framework to save
--- SetModel - Handles male/female model loading
--- InitDefaultSkin - Creates a new character skin based on defaults

--- Generate new Instance of SkinManager
function SkinManager:New()
    local self = setmetatable({}, SkinManager)
    self.skin = {}
    self.lastSkin = {}
    return self
end

local components = {
    ["sex"] =                           { label = Translate('sex')                                                                                                                                              },
    -- https://docs.fivem.net/natives/?_0x9414E18B9434C2FE
    ['mom'] =                           { label = Translate('mom'),                         type = "genetic",                                                                                                   },
    ['dad'] =                           { label = Translate('dad'),                         type = "genetic",                                                                                                   },
    ['skin_mix'] =                      { label = Translate('skin_mix'),                    type = "genetic",                       min = 0.0,  max = 1.0                                                       },
    ['shape_mix'] =                     { label = Translate('shape_mix'),                   type = "genetic",                       min = 0.0,  max = 1.0                                                       },
                                                                                
    -- https://docs.fivem.net/natives/?_0x71A5C1DBA060049E                                                                              
    ['nose_width'] =                    { label = Translate('nose_width'),                  type = "face",          index = 0,      min = -1.0, max = 1.0                                                       },
    ['nose_peak'] =                     { label = Translate('nose_peak'),                   type = "face",          index = 1,      min = -1.0, max = 1.0                                                       },
    ['nose_length'] =                   { label = Translate('nose_length'),                 type = "face",          index = 2,      min = -1.0, max = 1.0                                                       },
    ['nose_bone_curveness'] =           { label = Translate('nose_bone_curveness'),         type = "face",          index = 3,      min = -1.0, max = 1.0                                                       },
    ['nose_tip'] =                      { label = Translate('nose_tip'),                    type = "face",          index = 4,      min = -1.0, max = 1.0                                                       },
    ['nose_bone_twist'] =               { label = Translate('nose_bone_twist'),             type = "face",          index = 5,      min = -1.0, max = 1.0                                                       },
    ['eyebrow_1'] =                     { label = Translate('eyebrow_1'),                   type = "face",          index = 6,      min = -1.0, max = 1.0                                                       },
    ['eyebrow_2'] =                     { label = Translate('eyebrow_2'),                   type = "face",          index = 7,      min = -1.0, max = 1.0                                                       },
    ['cheek_bones'] =                   { label = Translate('cheek_bones'),                 type = "face",          index = 8,      min = -1.0, max = 1.0                                                       },
    ['cheek_sideways_bone_size'] =      { label = Translate('cheek_sideways_bone_size'),    type = "face",          index = 9,      min = -1.0, max = 1.0                                                       },
    ['cheek_bones_width'] =             { label = Translate('cheek_bones_width'),           type = "face",          index = 10,     min = -1.0, max = 1.0                                                       },
    ['eye_opening'] =                   { label = Translate('eye_opening'),                 type = "face",          index = 11,     min = -1.0, max = 1.0                                                       },
    ['lip_thickness'] =                 { label = Translate('lip_thickness'),               type = "face",          index = 12,     min = -1.0, max = 1.0                                                       },
    ['jaw_bone_width'] =                { label = Translate('jaw_bone_width'),              type = "face",          index = 13,     min = -1.0, max = 1.0                                                       },
    ['jaw_bone_shape'] =                { label = Translate('jaw_bone_shape'),              type = "face",          index = 14,     min = -1.0, max = 1.0                                                       },
    ['chin_bone'] =                     { label = Translate('chin_bone'),                   type = "face",          index = 15,     min = -1.0, max = 1.0                                                       },
    ['chin_bone_length'] =              { label = Translate('chin_bone_length'),            type = "face",          index = 16,     min = -1.0, max = 1.0                                                       },
    ['chin_bone_shape'] =               { label = Translate('chin_bone_shape'),             type = "face",          index = 17,     min = -1.0, max = 1.0                                                       },
    ['chin_hole'] =                     { label = Translate('chin_hole'),                   type = "face",          index = 18,     min = -1.0, max = 1.0                                                       },
    ['neck_thickness'] =                { label = Translate('neck_thickness'),              type = "face",          index = 19,     min = -1.0, max = 1.0                                                       },

    -- https://docs.fivem.net/natives/?_0x48F44967FA05CC1E    
    ['blemishes'] =                     { label = Translate('blemishes'),                   type = "overlay",       index = 0,      min = -1,   max = GetPedHeadOverlayNum(0)-1                                 },
    ['blemishes_opacity'] =             { label = Translate('blemishes_opacity'),           type = "overlay",       index = 0,      min = 0.0,  max = 1.0                                                       },
    ['blemishes_color_1'] =             { label = Translate('blemishes_color_1'),           type = "overlay",       index = 0,      min = 0,    max = GetNumHairColors()-1,         colorType = 0               },
    ['blemishes_color_2'] =             { label = Translate('blemishes_color_2'),           type = "overlay",       index = 0,      min = 0,    max = GetNumHairColors()-1,         colorType = 0               },
    ['facial_hair'] =                   { label = Translate('facial_hair'),                 type = "overlay",       index = 1,      min = -1,   max = GetPedHeadOverlayNum(1)-1                                 },
    ['facial_hair_opacity'] =           { label = Translate('facial_hair_opacity'),         type = "overlay",       index = 1,      min = 0.0,  max = 1.0                                                       },
    ['facial_hair_color_1'] =           { label = Translate('facial_hair_color_1'),         type = "overlay",       index = 1,      min = 0,    max = GetNumHairColors()-1,         colorType = 1               },
    ['facial_hair_color_2'] =           { label = Translate('facial_hair_color_2'),         type = "overlay",       index = 1,      min = 0,    max = GetNumHairColors()-1,         colorType = 1               },
    ['eyebrow_3'] =                     { label = Translate('eyebrow_3'),                   type = "overlay",       index = 2,      min = -1,   max = GetPedHeadOverlayNum(2)-1                                 },
    ['eyebrow_3_opacity'] =             { label = Translate('eyebrow_3_opacity'),           type = "overlay",       index = 2,      min = 0.0,  max = 1.0                                                       },
    ['eyebrow_3_color_1'] =             { label = Translate('eyebrow_3_color_1'),           type = "overlay",       index = 2,      min = 0,    max = GetNumHairColors()-1,         colorType = 1               },
    ['eyebrow_3_color_2'] =             { label = Translate('eyebrow_3_color_2'),           type = "overlay",       index = 2,      min = 0,    max = GetNumHairColors()-1,         colorType = 1               },
    ['ageing'] =                        { label = Translate('ageing'),                      type = "overlay",       index = 3,      min = -1,   max = GetPedHeadOverlayNum(3)-1                                 },
    ['ageing_opacity'] =                { label = Translate('ageing_opacity'),              type = "overlay",       index = 3,      min = 0.0,  max = 1.0                                                       },
    ['ageing_color_1'] =                { label = Translate('ageing_color_1'),              type = "overlay",       index = 3,      min = 0,    max = GetNumHairColors()-1,         colorType = 0               },
    ['ageing_color_2'] =                { label = Translate('ageing_color_2'),              type = "overlay",       index = 3,      min = 0,    max = GetNumHairColors()-1,         colorType = 0               },
    ['makeup'] =                        { label = Translate('makeup'),                      type = "overlay",       index = 4,      min = -1,   max = GetPedHeadOverlayNum(4)-1                                 },
    ['makeup_opacity'] =                { label = Translate('makeup_opacity'),              type = "overlay",       index = 4,      min = 0.0,  max = 1.0                                                       },
    ['makeup_color_1'] =                { label = Translate('makeup_color_1'),              type = "overlay",       index = 4,      min = 0,    max = GetNumMakeupColors()-1,       colorType = 1               },
    ['makeup_color_2'] =                { label = Translate('makeup_color_2'),              type = "overlay",       index = 4,      min = 0,    max = GetNumMakeupColors()-1,       colorType = 1               },
    ['blush'] =                         { label = Translate('blush'),                       type = "overlay",       index = 5,      min = -1,   max = GetPedHeadOverlayNum(5)-1                                 },
    ['blush_opacity'] =                 { label = Translate('blush_opacity'),               type = "overlay",       index = 5,      min = 0.0,  max = 1.0                                                       },
    ['blush_color_1'] =                 { label = Translate('blush_color_1'),               type = "overlay",       index = 5,      min = 0,    max = GetNumHairColors()-1,         colorType = 2               },
    ['blush_color_2'] =                 { label = Translate('blush_color_2'),               type = "overlay",       index = 5,      min = 0,    max = GetNumHairColors()-1,         colorType = 2               },
    ['complexion'] =                    { label = Translate('complexion'),                  type = "overlay",       index = 6,      min = -1,   max = GetPedHeadOverlayNum(6)-1                                 },
    ['complexion_opacity'] =            { label = Translate('complexion_opacity'),          type = "overlay",       index = 6,      min = 0.0,  max = 1.0                                                       },
    ['complexion_color_1'] =            { label = Translate('complexion_color_1'),          type = "overlay",       index = 6,      min = 0,    max = GetNumHairColors()-1,         colorType = 0               },
    ['complexion_color_2'] =            { label = Translate('complexion_color_2'),          type = "overlay",       index = 6,      min = 0,    max = GetNumHairColors()-1,         colorType = 0               },
    ['sun_damage'] =                    { label = Translate('sun_damage'),                  type = "overlay",       index = 7,      min = -1,   max = GetPedHeadOverlayNum(7)-1                                 },
    ['sun_damage_opacity'] =            { label = Translate('sun_damage_opacity'),          type = "overlay",       index = 7,      min = 0.0,  max = 1.0                                                       },
    ['sun_damage_color_1'] =            { label = Translate('sun_damage_color_1'),          type = "overlay",       index = 7,      min = 0,    max = GetNumHairColors()-1,         colorType = 0               },
    ['sun_damage_color_2'] =            { label = Translate('sun_damage_color_2'),          type = "overlay",       index = 7,      min = 0,    max = GetNumHairColors()-1,         colorType = 0               },
    ['lipstick'] =                      { label = Translate('lipstick'),                    type = "overlay",       index = 8,      min = -1,   max = GetPedHeadOverlayNum(8)-1                                 },
    ['lipstick_opacity'] =              { label = Translate('lipstick_opacity'),            type = "overlay",       index = 8,      min = 0.0,  max = 1.0                                                       },
    ['lipstick_color_1'] =              { label = Translate('lipstick_color_1'),            type = "overlay",       index = 8,      min = 0,    max = GetNumHairColors()-1,         colorType = 2               },
    ['lipstick_color_2'] =              { label = Translate('lipstick_color_2'),            type = "overlay",       index = 8,      min = 0,    max = GetNumHairColors()-1,         colorType = 2               },
    ['moles_freckles'] =                { label = Translate('moles_freckles'),              type = "overlay",       index = 9,      min = -1,   max = GetPedHeadOverlayNum(9)-1                                 },
    ['moles_freckles_opacity'] =        { label = Translate('moles_freckles_opacity'),      type = "overlay",       index = 9,      min = 0.0,  max = 1.0                                                       },
    ['moles_freckles_color_1'] =        { label = Translate('moles_freckles_color_1'),      type = "overlay",       index = 9,      min = 0,    max = GetNumHairColors()-1,         colorType = 0               },
    ['moles_freckles_color_2'] =        { label = Translate('moles_freckles_color_2'),      type = "overlay",       index = 9,      min = 0,    max = GetNumHairColors()-1,         colorType = 0               },
    ['chest_hair'] =                    { label = Translate('chest_hair'),                  type = "overlay",       index = 10,     min = -1,   max = GetPedHeadOverlayNum(10)-1                                },
    ['chest_hair_opacity'] =            { label = Translate('chest_hair_opacity'),          type = "overlay",       index = 10,     min = 0.0,  max = 1.0                                                       },
    ['chest_hair_color_1'] =            { label = Translate('chest_hair_color_1'),          type = "overlay",       index = 10,     min = 0,    max = GetNumHairColors()-1,         colorType = 1               },
    ['chest_hair_color_2'] =            { label = Translate('chest_hair_color_2'),          type = "overlay",       index = 10,     min = 0,    max = GetNumHairColors()-1,         colorType = 1               },
    ['body_blemishes'] =                { label = Translate('body_blemishes'),              type = "overlay",       index = 11,     min = -1,   max = GetPedHeadOverlayNum(11)-1                                },
    ['body_blemishes_opacity'] =        { label = Translate('body_blemishes_opacity'),      type = "overlay",       index = 11,     min = 0.0,  max = 1.0                                                       },
    ['body_blemishes_color_1'] =        { label = Translate('body_blemishes_color_1'),      type = "overlay",       index = 11,     min = 0,    max = GetNumHairColors()-1,         colorType = 0               },
    ['body_blemishes_color_2'] =        { label = Translate('body_blemishes_color_2'),      type = "overlay",       index = 11,     min = 0,    max = GetNumHairColors()-1,         colorType = 0               },
    ['add_body_blemishes'] =            { label = Translate('add_body_blemishes'),          type = "overlay",       index = 12,     min = -1,   max = GetPedHeadOverlayNum(12)-1                                },
    ['add_body_blemishes_opacity'] =    { label = Translate('add_body_blemishes_opacity'),  type = "overlay",       index = 12,     min = 0.0,  max = 1.0                                                       },
    ['add_body_blemishes_color_1'] =    { label = Translate('add_body_blemishes_color_1'),  type = "overlay",       index = 12,     min = 0,    max = GetNumHairColors()-1,         colorType = 0               },
    ['add_body_blemishes_color_2'] =    { label = Translate('add_body_blemishes_color_2'),  type = "overlay",       index = 12,     min = 0,    max = GetNumHairColors()-1,         colorType = 0               },
 
    -- https://docs.fivem.net/natives/?_0x262B14F48D29DE80    
    ['mask_1'] =                        { label = Translate('mask_1'),                      type = "component",     index = 1,      min = 0,    max = 0,    texture = "mask_2"                                  },
    ['mask_2'] =                        { label = Translate('mask_2'),                      type = "component",     index = 1,      min = 0,    max = 0                                                         },
    ['hair_1'] =                        { label = Translate('hair_1'),                      type = "component",     index = 2,      min = 0,    max = 0,    texture = "hair_2"                                  },
    ['hair_2'] =                        { label = Translate('hair_2'),                      type = "component",     index = 2,      min = 0,    max = 0                                                         },
    ['hair_3'] =                        { label = Translate('hair_3'),                      type = "component",     index = 2,      min = 0,    max = GetNumHairColors()-1                                      },
    ['hair_4'] =                        { label = Translate('hair_4'),                      type = "component",     index = 2,      min = 0,    max = GetNumHairColors()-1                                      },
    ['arms_1'] =                        { label = Translate('arms_1'),                      type = "component",     index = 3,      min = 0,    max = 0,    texture = "arms_2"                                  },
    ['arms_2'] =                        { label = Translate('arms_2'),                      type = "component",     index = 3,      min = 0,    max = 0                                                         },
    ['leg_1'] =                         { label = Translate('leg_1'),                       type = "component",     index = 4,      min = 0,    max = 0,    texture = "legs_2"                                  },
    ['leg_2'] =                         { label = Translate('leg_2'),                       type = "component",     index = 4,      min = 0,    max = 0                                                         },
    ['bag_1'] =                         { label = Translate('bag_1'),                       type = "component",     index = 5,      min = 0,    max = 0,    texture = "bag_2"                                   },
    ['bag_2'] =                         { label = Translate('bag_2'),                       type = "component",     index = 5,      min = 0,    max = 0                                                         },
    ['feet_1'] =                        { label = Translate('feet_1'),                      type = "component",     index = 6,      min = 0,    max = 0,    texture = "feet_2"                                  },
    ['feet_2'] =                        { label = Translate('feet_2'),                      type = "component",     index = 6,      min = 0,    max = 0                                                         },
    ['accessory_1'] =                   { label = Translate('accessory_1'),                 type = "component",     index = 7,      min = 0,    max = 0,    texture = "accessory_2"                             },
    ['accessory_2'] =                   { label = Translate('accessory_2'),                 type = "component",     index = 7,      min = 0,    max = 0                                                         },
    ['undershirt_1'] =                  { label = Translate('undershirt_1'),                type = "component",     index = 8,      min = 0,    max = 0,    texture = "undershirt_2"                            },
    ['undershirt_2'] =                  { label = Translate('undershirt_2'),                type = "component",     index = 8,      min = 0,    max = 0                                                         },
    ['kevlar_1'] =                      { label = Translate('kevlar_1'),                    type = "component",     index = 9,      min = 0,    max = 0,    texture = "kevlar_2"                                },
    ['kevlar_2'] =                      { label = Translate('kevlar_2'),                    type = "component",     index = 9,      min = 0,    max = 0                                                         },
    ['decals_1'] =                      { label = Translate('decals_1'),                    type = "component",     index = 10,     min = 0,    max = 0,    texture = "decals_2"                                },
    ['decals_2'] =                      { label = Translate('decals_2'),                    type = "component",     index = 10,     min = 0,    max = 0                                                         },
    ['torso_1'] =                       { label = Translate('torso_1'),                     type = "component",     index = 11,     min = 0,    max = 0,    texture = "torso_2"                                 },
    ['torso_2'] =                       { label = Translate('torso_2'),                     type = "component",     index = 11,     min = 0,    max = 0                                                         },

    -- https://docs.fivem.net/natives/?_0x93376B65A266EB5F    
    ['hat_1'] =                         { label = Translate('hat_1'),                       type = "prop",          index = 0,      min = -1,   max = 0,    texture = "hat_2"                                  },
    ['hat_2'] =                         { label = Translate('hat_2'),                       type = "prop",          index = 0,      min = 0,    max = 0                                                         },
    ['glasses_1'] =                     { label = Translate('glasses_1'),                   type = "prop",          index = 1,      min = -1,   max = 0,    texture = "glasses_2"                               },
    ['glasses_2'] =                     { label = Translate('glasses_2'),                   type = "prop",          index = 1,      min = 0,    max = 0                                                         },
    ['ears_1'] =                        { label = Translate('ears_1'),                      type = "prop",          index = 2,      min = -1,   max = 0,    texture = "ears_2"                                  },
    ['ears_2'] =                        { label = Translate('ears_2'),                      type = "prop",          index = 2,      min = 0,    max = 0                                                         },
    ['watches_1'] =                     { label = Translate('watches_1'),                   type = "prop",          index = 6,      min = -1,   max = 0,    texture = "watches_2"                               },
    ['watches_2'] =                     { label = Translate('watches_2'),                   type = "prop",          index = 6,      min = 0,    max = 0                                                         },
    ['bracelets_1'] =                   { label = Translate('bracelets_1'),                 type = "prop",          index = 7,      min = -1,   max = 0,    texture = "bracelets_2"                             },
    ['bracelets_2'] =                   { label = Translate('bracelets_2'),                 type = "prop",          index = 7,      min = 0,    max = 0                                                         },

    ['eye_color'] =                     { label = Translate('eye_color'),                   type = "eye",                           min = 0,    max = 31                                                        }
}

--- This function checks whether a component exists.
--- @param componentName string
--- @return boolean 
local function DoesComponentExist(componentName)
    assert(type(componentName) == 'string', "componentName must be a string!")
    return components[componentName] ~= nil 
end

--- This function returns data from a component.
--- @param componentName string
--- @param isCollection? boolean
--- @return table
function SkinManager:GetComponentData(componentName, isCollection)
    print("GETCOP", componentName)
    assert(type(componentName) == 'string', "componentName must be a string!")
    assert(DoesComponentExist(componentName), "This component is invalid!")
    if isCollection then assert(type(isCollection) == 'boolean', "isCollection must be a boolean!") end 

    local ped <const> = PlayerPedId()
    if not DoesEntityExist(ped) then return {} end

    local component = components[componentName]

    if type(component) == 'table' and next(component) then
        if component.type == 'component' then
            local drawableId <const> = GetPedDrawableVariation(ped, component.index)

            if string.find(componentName, "_1") then
                component.max = isCollection and GetNumberOfPedCollectionDrawableVariations(ped, component.index, GetPedCollectionNameFromDrawable(ped, component.index, drawableId)) or GetNumberOfPedDrawableVariations(ped, component.index)
            elseif string.find(componentName, "_2") then
                component.max = isCollection and GetNumberOfPedCollectionTextureVariations(ped, component.index, GetPedCollectionNameFromDrawable(ped, component.index, drawableId), drawableId) or GetNumberOfPedTextureVariations(ped, component.index, drawableId)
            end
        elseif component.type == 'prop' then
            local propId <const> = GetPedPropIndex(ped, component.index)

            if propId ~= -1 then
                if string.find(componentName, "_1") then
                    component.max = isCollection and GetNumberOfPedCollectionPropDrawableVariations(ped, component.index, GetPedCollectionNameFromProp(ped, component.index, propId)) or GetNumberOfPedPropDrawableVariations(ped, component.index)
                elseif string.find(componentName, "_2") then
                    component.max = isCollection and GetNumberOfPedCollectionPropTextureVariations(ped, component.index, GetPedCollectionNameFromProp(ped, component.index, propId), GetPedPropCollectionLocalIndex(ped, component.index)) or GetNumberOfPedPropTextureVariations(ped, component.index, propId)
                end
            end
        end
    end

    return component
end

--- This function can be used to modify the player skin on a specific component.
--- @param componentName string
--- @param componentValue number
--- @param isCollection? boolean
--- @return nil
function SkinManager:SetComponent(componentName, componentValue, isCollection)
    assert(type(componentName) == 'string', "componentName must be a string!")
    assert(type(componentValue) == 'number', "componentValue must be a number!")
    if isCollection then assert(type(isCollection) == 'boolean', "isCollection must be a boolean!") end 
    assert(DoesComponentExist(componentName), "This component is invalid!")

    local componentData <const> = self:GetComponentData(componentName)
    if type(componentData) ~= 'table' or not next(componentData) then return end

    local ped <const> = PlayerPedId()
    assert(DoesEntityExist(ped), "ped is invalid!")

    print('Setting Component', componentName, componentValue)

    self.skin[componentName] = componentValue

    if componentData.type == 'genetic' then
        local headBlendData <const> = self:GetPedHeadBlendData(ped)
        SetPedHeadBlendData(ped, self.skin['mom'] or headBlendData.shapeFirst, self.skin['dad'] or headBlendData.shapeSecond, nil, self.skin['mom'] or headBlendData.skinFirst, self.skin['dad'] or headBlendData.skinSecond, nil, (self.skin['shape_mix'] and self.skin['shape_mix'] + 0.0) or (headBlendData.shapeMix + 0.0), (self.skin['skin_mix'] and self.skin['skin_mix'] + 0.0) or (headBlendData.skinMix + 0.0), nil, true)
    elseif componentData.type == 'face' then
        SetPedFaceFeature(ped, componentData.index, componentValue)
    elseif componentData.type == 'overlay' then
        local success, overlayValue, _, firstColor, secondColor, opacity <const> = GetPedHeadOverlayData(ped, componentData.index)
        if not success then return end

        if string.find(componentName, 'opacity') then
            SetPedHeadOverlay(ped, componentData.index, overlayValue, componentValue + 0.0)
        elseif string.find(componentName, 'color_1') then
            SetPedHeadOverlayColor(ped, componentData.index, componentData.colorType, componentValue, secondColor)
        elseif string.find(componentName, 'color_2') then
            SetPedHeadOverlayColor(ped, componentData.index, componentData.colorType, firstColor, componentValue)
        else
            SetPedHeadOverlay(ped, componentData.index, componentValue == -1 and 255 or componentValue, opacity + 0.0)
        end 
    elseif componentData.type == 'component' then
        local currentTexture <const> = GetPedTextureVariation(ped, componentData.index)
        
        if string.find(componentName, "_1") then
            local isValid <const> = isCollection and IsPedCollectionComponentVariationValid(ped, componentData.index, GetPedCollectionNameFromDrawable(ped, componentData.index, componentValue), componentValue, currentTexture) or IsPedComponentVariationValid(ped, componentData.index, componentValue, currentTexture) 
            if isCollection then
                SetPedCollectionComponentVariation(ped, componentData.index, GetPedCollectionNameFromDrawable(ped, componentData.index, componentValue, isValid and currentTexture or 0, 0)) 
            else 
                SetPedComponentVariation(ped, componentData.index, componentValue, isValid and currentTexture or 0, 0)
            end
        elseif string.find(componentName, "_2") then 
            local currentDrawable <const> = isCollection and GetPedDrawableVariationCollectionLocalIndex(ped, componentData.index) or GetPedDrawableVariation(ped, componentData.index)
            local isValid <const> = isCollection and IsPedCollectionComponentVariationValid(ped, componentData.index, GetPedCollectionNameFromDrawable(ped, componentData.index, currentDrawable), currentDrawable, componentValue) or IsPedComponentVariationValid(ped, componentData.index, currentDrawable, componentValue) 
            if isCollection then 
                SetPedCollectionComponentVariation(ped, componentData.index, GetPedCollectionNameFromDrawable(ped, componentData.index, currentDrawable), currentDrawable, isValid and componentValue or currentTexture, 0)
            else 
                SetPedComponentVariation(ped, componentData.index, currentDrawable, isValid and componentValue or currentTexture, 0)
            end
        elseif string.find(componentName, "_3") then
            local highlightColor = GetPedHairHighlightColor(ped)    
            SetPedHairTint(ped, componentValue, highlightColor)
        elseif string.find(componentName, "_4") then 
            local primaryColor = GetPedHairColor(ped)
            SetPedHairTint(ped, primaryColor, componentValue)
        end
    elseif componentData.type == 'prop' then
        local currentTextureValue <const> = GetPedPropTextureIndex(ped, componentData.index)
        
        if string.find(componentName, "_1") then 
            if componentValue == -1 then ClearPedProp(ped, componentData.index) return end
            local isTextureValid <const> = isCollection and SetPedCollectionPreloadPropData(ped, componentData.index, componentValue, currentTextureValue) or IsPedPropValid(ped, componentData.index, componentValue, currentTextureValue)
            if isCollection then 
                SetPedCollectionPropIndex(ped, componentData.index, componentValue, isTextureValid and currentTextureValue or 0, true)
            else
                SetPedPropIndex(ped, componentData.index, componentValue, isTextureValid and currentTextureValue or 0, true)
            end
        elseif string.find(componentName, "_2") then
            local currentPropValue <const> = isCollection and GetPedPropCollectionLocalIndex(ped, componentData.index) or GetPedPropIndex(ped, componentData.index)
            local isTextureValid <const> = isCollection and SetPedCollectionPreloadPropData(ped, componentData.index, currentPropValue, componentValue) or IsPedPropValid(ped, componentData.index, currentPropValue, componentValue)
            if isCollection then 
                SetPedCollectionPropIndex(ped, componentData.index, currentPropValue, isTextureValid and componentValue or currentTextureValue, true)
            else
                SetPedPropIndex(ped, componentData.index, currentPropValue, isTextureValid and componentValue or currentTextureValue, true)
            end
        end
    elseif componentData.type == "eye" then
        SetPedEyeColor(ped, componentValue)
    end
end

--- @param data table
--- @param isCollection? boolean
--- @return nil
function SkinManager:SetComponents(data, isCollection)
    assert(type(data) == 'table', "data must be a table!")
    if not next(data) then return end
    if isCollection then assert(type(isCollection) == 'boolean', "isCollection must be a boolean!") end

    for componentName, componentValue in pairs(data) do
        if DoesComponentExist(componentName, componentValue) then
            self:SetComponent(componentName, componentValue, isCollection)
        end
    end
end

--- Return the current component Data on the Player Ped
--- @param componentName string
--- @param isCollection? boolean
--- @return number
function SkinManager:GetComponent(componentName, isCollection)
    assert(type(componentName) == "string", "GetComponent - componentName must be a string")
    if isCollection then assert(type(isCollection) == "boolean", "GetComponent - isCollection must be a boolean") end

    local ped <const> = PlayerPedId()
    assert(DoesEntityExist(ped), "GetComponent - Ped is invalid!")
    
    local componentData <const> = self:GetComponentData(componentName)
    assert(next(componentData), string.format("GetComponent - %s is empty", componentName))

    return isCollection and GetPedDrawableVariationCollectionLocalIndex(ped, componentData.index) or GetPedDrawableVariation(ped, componentData.index)
end

--- Return the current components on the Player Ped
--- @param isCollection? boolean
--- @return table
function SkinManager:GetComponents(isCollection)
    if isCollection then assert(type(isCollection) == "boolean", "GetComponents - isCollection must be a boolean") end

    local data = {}

    for componentName, componentData in pairs(components) do 
        data[componentName] = self:GetComponent(componentName, isCollection)
    end
    
    return data
end

--- Applies the appearance without changing the model
--- @param skin table
--- @param saveSkin? boolean
--- @return boolean
function SkinManager:ApplySkin(skin, saveSkin)
    assert(type(skin) == "table", "ApplySkin - skin must be a table!")
    assert(next(skin), "ApplySkin - skin is empty!")
    if saveSkin then assert(type(saveSkin) == "boolean", "ApplySkin - saveSkin must be a boolean!") end
    if saveSkin then 
        self.SaveSkin(skin)
    end
    self:SetComponents(skin)
end

--- This function is used to apply a ped to a player.
--- @param model string | integer
--- @return integer
function SkinManager:SetModel(model)
    assert(type(model) == 'string' or math.type(model) == 'integer', "[SetModel] model must be a string or integer!")

    local modelHash <const> = type(model) == 'string' and joaat(model) or model
    assert(IsModelValid(modelHash), "SetModel - The model of ped is invalid!")
    assert(IsModelAPed(modelHash), "SetModel - This model is not a ped!")

    if not HasModelLoaded(modelHash) then
        RequestModel(modelHash)

        local modelLoaded <const> = WaitFor(function()
            return HasModelLoaded(modelHash)
        end)
        
        assert(modelLoaded, "SetModel - The model cannot be loaded because this function has timeout")
    end

    SetPlayerModel(PlayerId(), modelHash)
    local ped = PlayerPedId()
    SetPedDefaultComponentVariation(ped)
    SetModelAsNoLongerNeeded(modelHash)

    return ped
end

--- Return the current skin data
--- @param last? boolean
--- @return table
function SkinManager:GetSkin(last)
    if last then assert(type(last) == 'boolean', "last must be a boolean!") end 
    return last and (self.lastSkin or {}) or (self.skin or {})
end


--- Sends the current skin data to the framework to save
--- @param skin table
function SkinManager:SaveSkin(skin)
    assert(type(skin) == "table", "SaveSkin - skin must be a table!")
    assert(next(skin), "SaveSkin - skin is empty!")

    local tempSkin = skin
    
    for compName, compValues in pairs(components) do 
        if not tempSkin[compName] then 
            if compValues.min then 
                tempSkin[compName] = compValues.min
            end
        end
    end

    self.lastSkin = tempSkin
    TriggerServerEvent("smzi_skinmanager:server:saveSkin", tempSkin)
end

--- Initialize default Ped Skin
function SkinManager:InitDefaultSkin(sex)
    if sex then assert(type(sex) == "string" or type(sex) == "number"  , "Init Default Skin - sex must be a string") end
    local _sex = sex or "m"
    local model = (_sex == "m" or _sex == 0) and `mp_m_freemode_01` or `mp_f_freemode_01`
    
    local ped = self:SetModel(model)
    local headBlendData <const> = self:GetPedHeadBlendData(ped)
    SetPedHeadBlendData(ped, self.skin['mom'] or headBlendData.shapeFirst, self.skin['dad'] or headBlendData.shapeSecond, nil, self.skin['mom'] or headBlendData.skinFirst, self.skin['dad'] or headBlendData.skinSecond, nil, self.skin['shape_mix'] or 0.5, self.skin['skin_mix'] or 0.5, nil, true)
    
    return ped
end

local skinManager = SkinManager:New()

--- Utils

---@param ped integer
---@return table
function SkinManager:GetPedHeadBlendData(ped)
    assert(math.type(ped) == 'integer', "ped must be a integer!")
    assert(DoesEntityExist(ped), "ped is not valid!")

    local data <const> = {Citizen.InvokeNative(0x2746BD9D88C5C5D0, ped, Citizen.PointerValueIntInitialized(0), Citizen.PointerValueIntInitialized(0), Citizen.PointerValueIntInitialized(0), Citizen.PointerValueIntInitialized(0), Citizen.PointerValueIntInitialized(0), Citizen.PointerValueIntInitialized(0), Citizen.PointerValueFloatInitialized(0), Citizen.PointerValueFloatInitialized(0), Citizen.PointerValueFloatInitialized(0))}
    return {
        shapeFirst = data[1],
        shapeSecond = data[2],
        shapeThird = data[3],
        skinFirst = data[4],
        skinSecond = data[5],
        skinThird = data[6],
        shapeMix = data[7],
        skinMix = data[8],
        thirdMix = data[9]
    }
end

--- EXPORTS

exports("GetSkin", function(last)
    return skinManager:GetSkin(last)
end)

exports("ApplySkin", function(skin, saveSkin)
    return skinManager:ApplySkin(skin, saveSkin)
end)

exports("SaveSkin", function(skin)
    return skinManager:SaveSkin(skin)
end)    

exports("SetModel", function(model)
    return skinManager:SetModel(model)
end)

exports("GetComponents", function(isCollection) 
    return skinManager:GetComponents(isCollection)
end)

exports("GetComponentData", function(componentName, isCollection)
    return skinManager:GetComponentData(componentName, isCollection)
end)

exports("SetComponent", function(componentName, componentValue, isCollection)
    return skinManager:SetComponent(componentName, componentValue, isCollection)
end)

exports("InitDefaultSkin", function(sex)
    return skinManager:InitDefaultSkin(sex)
end)

RegisterNetEvent("smzi_skinmanager:client:loadSkin", function(skin, cb)
    if skin then assert(type(skin) == "table", "Event LoadSkin - skin must be a table") end
    local ped = skinManager:InitDefaultSkin(skin.sex)
    local model = (skin.sex == 0 or skin.sex == "m")  and `mp_m_freemode_01` or `mp_f_freemode_01`
    while not DoesEntityExist(ped) or not IsPedModel(ped, model) do
        Wait(100)
        ped = PlayerPedId()
    end

    Wait(500)

    ShutdownLoadingScreen()
    ShutdownLoadingScreenNui()

    Wait(250)
    skinManager:SetComponents(skin or {})
    skinManager.lastSkin = skin or {}

     if cb then
        cb() 
    end
end)