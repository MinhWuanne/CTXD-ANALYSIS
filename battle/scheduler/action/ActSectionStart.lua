local ActSectionStart = class("ActSectionStart", BattleCls.CActBase)

function ActSectionStart:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.SECTION_START

    if nil ~= data["battleInfo"] then
        self.battle = BattleCls.CBattle.new()
        self.battle:Init(data["battleInfo"], BattleScheduler.battle.type)
    end

    self.showTroopsEnter = data.runTroopsEnter
end

return ActSectionStart