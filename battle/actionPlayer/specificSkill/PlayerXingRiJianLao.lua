local PlayerXingRiJianLao = class("PlayerXingRiJianLao", BattleCls.CPlayerCommonSkill)

function PlayerXingRiJianLao:GenEnemyLocs_()
    self.enemyLocs = {}
    for loc, _ in pairs(self.actGroupsOfEnemies) do
        local actType = _.actBatches[1].type
        if false == table.indexof(self.enemyLocs, loc) and actType == BattleConstants.ActType.HURT then
            table.insert(self.enemyLocs, loc)
        end
    end

    if #self.enemyLocs == 0 and BattleConstants.TROOP_LOC_NONE ~= self.act.destTroop then
    	table.insert(self.enemyLocs,self.act.destTroop)
    end

    return self.enemyLocs
end

return PlayerXingRiJianLao