local TextNodeSkillNameWithPic = class("TextNodeSkillNameWithPic", BattleCls.CTextNode)

function TextNodeSkillNameWithPic:Init()
    BattleCls.CTextNode.Init(self, "battle_text_skill_name_with_pic")
end

function TextNodeSkillNameWithPic:Show(pos, skillName, skillPicType, skillPic, params, layerLevel, owner, callback)
    local lbl = wolf.UnitUIMgr:GetUINode(self.node, "label")    
    lbl:SetTextStr(skillName)

    local container = wolf.UnitUIMgr:GetUINode(self.node, "containerIcon")
    
    if "treasure" == skillPicType or "chariot" == skillPicType then
        lbl:SetTextTemplate("new_zhandou_3")

        container:SetIndex(0)
        local img = wolf.UnitUIMgr:GetUINode(container:GetCurControl(), "clip/pic")
        local bg = wolf.UnitUIMgr:GetUINode(container:GetCurControl(), "clip/bg")

        if "treasure" == skillPicType then
            img:SetImageFileInfo("Data/Art/UI_new/icon_treasure.plist")
            img:SetImageInfo(skillPic)
            img:SetImageScale(0.35)
            bg:Show()
        
        elseif "chariot" == skillPicType then
            img:SetImageFileInfo("Data/Art/UI_new/icon_skill.plist")
            img:SetImageInfo(skillPic)
            img:SetImageScale(0.95)
            bg:Hide()
        end
    
    elseif "suit" == skillPicType then
        local color = Utils.GetColorByAptitude(params["lv"])
        
        lbl:SetTextTemplate("new_" .. color)

        container:SetIndex(1)

        local img = wolf.UnitUIMgr:GetUINode(container:GetCurControl(), "pic")
        local bg2 = wolf.UnitUIMgr:GetUINode(container:GetCurControl(), "bg2")
        local bg3 = wolf.UnitUIMgr:GetUINode(container:GetCurControl(), "bg3")
        local bg4 = wolf.UnitUIMgr:GetUINode(container:GetCurControl(), "bg4")
        local bg5 = wolf.UnitUIMgr:GetUINode(container:GetCurControl(), "bg5")

        img:SetImageInfo(skillPic .. "_" .. color)
        bg2:SetImageInfo("deco_jiagu_bg_hw2_" .. color)
        bg3:SetImageInfo("deco_jiagu_bg_hw1_" .. color)
        bg4:SetImageInfo("deco_jiagu_bg_" .. color)
        bg5:SetImageInfo("deco_jiagu_bg2_" .. color)
    end

    BattleCls.CTextNode.Show(self, pos, layerLevel, owner, callback)
end

return TextNodeSkillNameWithPic