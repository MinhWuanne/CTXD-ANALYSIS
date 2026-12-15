local ActBattleEnd = class("ActBattleEnd", BattleCls.CActBase)

function ActBattleEnd:InitSelf_(data)
    BattleCls.CActBase.InitSelf_(self, data)

    self.type = BattleConstants.ActType.BATTLE_END

    self.resultData = data
    self.resultData["battleType"] = BattleScheduler.battle.type

    self.winner = self.resultData["battleResult"] - 1
    self.dialogueId = self.resultData["dialogueId"]
    
    if BattleScheduler.battle:HasSection() then
        self.attScore = self.resultData["attWin"]
        self.defScore = self.resultData["defWin"]
    end
end

function ActBattleEnd:InitChildren_(data)
    self.childrenFinished = true
end

return ActBattleEnd