local PlayerLongHuangTianJiang = class("PlayerLongHuangTianJiang", BattleCls.CPlayerCommonSkill)

function PlayerLongHuangTianJiang:SetSkillInfo_()
    BattleCls.CPlayerCommonSkill.SetSkillInfo_(self)

    if BattleConstants.SkillTargetType.SINGLE == self.act.targetSelectType then
        self.skillInfo = self.skillInfo.singleTargetVersion
    else
        self.skillInfo = self.skillInfo.multiTargetVersion
    end

    self.skillInfo.skillName = self.act.skillName
    self.skillInfo.skillPic = self.act.skillPic
    self.skillInfo.skillId = self.act.skillId
end

return PlayerLongHuangTianJiang