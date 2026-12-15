local BCLanternBerserkPlayer = class("BCLanternBerserkPlayer", BattleCls.CBLanternPlayer)

function BCLanternBerserkPlayer:Play_(showText)
    assert(not self.played)
    BattleCls.CBLanternPlayer.Play_(self, showText,1)
end

function BCLanternBerserkPlayer:OnBuffStackChanged()
    if not self.played then return end
    print("BCLanternBerserkPlayer:OnBuffStackChanged")
    
    local curNum = self.troopEntity.buffStatus[BattleConstants.BuffCmdStatusType.YANXIQIGU]
    if curNum > self.lanternNum then
        self:AddLanternEffect()
    else
        self:RemoveLanternEffect()
    end
end

return BCLanternBerserkPlayer