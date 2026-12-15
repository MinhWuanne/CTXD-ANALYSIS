local ActBattleStart = class("ActBattleStart", BattleCls.CActBase)

function ActBattleStart:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)
    
    self.type = BattleConstants.ActType.BATTLE_START

    if nil ~= data["battleInfo"] then
        self.battle = BattleCls.CBattle.new()
        self.battle:Init(data["battleInfo"], BattleScheduler.battle.type)
    end

    self.showTroopsEnter = data.runTroopsEnter
end

return ActBattleStart