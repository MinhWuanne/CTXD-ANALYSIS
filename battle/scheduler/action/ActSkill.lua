local ActSkill = class("ActSkill", BattleCls.CActBase)

function ActSkill:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.SKILL

    self.skillType = data["skillType"]
    self.skillId = data["skillId"]
    if self.skillId >= 1000000 then         -- for npc
        self.skillId = math.floor(self.skillId / 1000)
    end
    if BattleConstants.SkillType.ULTIMATE == self.skillType then
        self.skillId = BattleHelper.ConvertSkill(self.skillId)
    end
    if BattleConstants.SkillType.CHARIOT == self.skillType then
        if 0 ~= math.mod(self.skillId, 10) then
            self.skillId = math.floor(self.skillId / 10) * 10
        end
    end

    if nil ~= self.parentAct and BattleConstants.SkillType.BUFF == self.skillType then
        self:TryConvertBuffTrigger_()
    end

    self.skillName = data["name"]
    self.skillPic = data["pic"]

    self.targetTroop = BattleConfig.ConverMiniLoc2Loc(data["destId"])
    
    self.targetSelectType = BattleConstants.SkillTargetType.ALL
    self.selectMinHPAsTarget = false

    if data["target"] then
        if string.find(data["target"], "random,1") or string.find(data["target"], "pick") or
            string.find(data["target"], "front,1") or string.find(data["target"], "back,1") then
            self.targetSelectType = BattleConstants.SkillTargetType.SINGLE
        
        elseif string.find(data["target"], "front") or string.find(data["target"], "back") then
            self.targetSelectType = BattleConstants.SkillTargetType.ROW
        
        elseif string.find(data["target"], "all") then
            self.targetSelectType = BattleConstants.SkillTargetType.ALL

        elseif string.find(data["target"], "random") then
            self.targetSelectType = BattleConstants.SkillTargetType.RANDOM

        elseif string.find(data["target"], "self") then
            self.targetSelectType = BattleConstants.SkillTargetType.SELF

        else
            local targetNumStr = string.split(data["target"], ",")[4]
            assert(targetNumStr, data["skillId"] .. ": " .. data["target"])
            if 1 == tonumber(targetNumStr) then
                self.targetSelectType = BattleConstants.SkillTargetType.SINGLE

                if "hp,1,1,1" == data["target"] then
                    self.selectMinHPAsTarget = true
                end
            end
        end
    end
end

function ActSkill:TryConvertBuffTrigger_()
    if  BattleConstants.BuffId.LEI_DONG_TIAN_DI_SELF == self.skillId or
        BattleConstants.BuffId.LEI_DONG_TIAN_DI_SELF_AWAKE == self.skillId
    then
        self.skillType = BattleConstants.SkillType.TRIGGER
        self.skillId = BattleConstants.BuffCmdStatusType.SHIELDER_PHOENIX_PLUMAGE
        return true
    end

    return false
end

return ActSkill