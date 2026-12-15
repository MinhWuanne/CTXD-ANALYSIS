local DispZhuGeLiangTroop = class("DispZhuGeLiangTroop", BattleCls.CDispCloseTroop, BattleCls.CDispEvolvableTroopExtend)

function DispZhuGeLiangTroop:Init(owner, heroActionPath, soldierActionPath)
    BattleCls.CDispCloseTroop.Init(self, owner, heroActionPath, soldierActionPath)
    BattleCls.CDispEvolvableTroopExtend.Init(self)
end

function DispZhuGeLiangTroop:Dispose()
    BattleCls.CDispEvolvableTroopExtend.Dispose(self)
    BattleCls.CDispCloseTroop.Dispose(self)
end

return DispZhuGeLiangTroop