local PlayerXuChuSkill = class("PlayerXuChuSkill", BattleCls.CPlayerCommonSkill)

function PlayerXuChuSkill:SetSkillInfo_()
    self.skillInfo = self.troopEntity:GetSkillInfo_(self.act.skillType, self.act.skillId)
    
    self.skillInfo.skillName = self.act.skillName
    self.skillInfo.skillPic = self.act.skillPic
    self.skillInfo.skillId = self.act.skillId
end

return PlayerXuChuSkill
