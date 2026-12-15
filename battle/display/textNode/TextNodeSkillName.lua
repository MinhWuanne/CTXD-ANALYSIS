local TextNodeSkillName = class("TextNodeSkillName", BattleCls.CTextNode)

function TextNodeSkillName:Init()
    BattleCls.CTextNode.Init(self, "battle_text_skill_name")
end

function TextNodeSkillName:Show(pos, skillName, layerLevel, owner, callback)
    local lbl = wolf.UnitUIMgr:GetUINode(self.node, "label")
    lbl:SetTextStr(skillName)

    BattleCls.CTextNode.Show(self, pos, layerLevel, owner, callback)
end

return TextNodeSkillName