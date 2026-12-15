local PlayerHuoLongChuShui = class("PlayerHuoLongChuShui", BattleCls.CPlayerCommonSkill)

function PlayerHuoLongChuShui:DoRun_()
    self.autoRunHitEnemiesBySkillInfo = false

    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayerHuoLongChuShui:OnInfoEvent_(eventName, params, callback)
    if "HIT" == eventName then
        self:RunHits_(callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerHuoLongChuShui:RunHits_(callback)
    local function RunHitOnce(callback)
        local loc, actGroup = self:RunNextHitActGroup_()
        local actGroupIdx = table.indexof(self.actGroupsOfHit, actGroup)

        local isLastHit = true
        local combo = 0

        for i = actGroupIdx + 1, #self.actGroupsOfHit do
            if self.actGroupsOfHit[i].actBatches[1].srcTroop == actGroup.actBatches[1].srcTroop then
                isLastHit = false
            end
        end
        if isLastHit then
            for i = 1, actGroupIdx do
                if self.actGroupsOfHit[i].actBatches[1].srcTroop == actGroup.actBatches[1].srcTroop then
                    combo = combo + 1
                end
            end
        end

        if isLastHit then
            DelayCallMgr.DelayCall(function()
                local textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.COMBO)
                textNode:Show(BattleMgrCur.troopMgr:GetTroopEntityByLoc(loc):GetDisplay():GetShowTextPos(), combo, 1, nil, nil)
            end, self.skillInfo.hitActDelaySinceEffect or 0)
        end

        if nil ~= callback then
            DelayCallMgr.DelayCall(callback, 0.25)
        end
    end

    local funcChain = FuncChainMgr.GetFuncChain()
    for _, actGroup in pairs(self.actGroupsOfHit) do
        funcChain:PushFunc(RunHitOnce)
    end
    funcChain:Run(callback)
end

return PlayerHuoLongChuShui