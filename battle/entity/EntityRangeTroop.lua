local EntityRangeTroop = class("EntityRangeTroop", BattleCls.CEntityTroop)

function EntityRangeTroop:Init(troop, troopDisplayClass)
    BattleCls.CEntityTroop.Init(self, troop, troopDisplayClass or BattleCls.CDispRangeTroop)
end

function EntityRangeTroop:RangeAttack(targetLoc, onShootingFunc, onShootFinishedFunc, onHittingFunc)
    self.display:Shoot(targetLoc, onShootingFunc, onShootFinishedFunc, onHittingFunc)
end

return EntityRangeTroop