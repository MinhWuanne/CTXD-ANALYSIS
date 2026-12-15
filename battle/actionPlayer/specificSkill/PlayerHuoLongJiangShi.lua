local PlayerHuoLongJiangShi = class("PlayerHuoLongJiangShi", BattleCls.CPlayerCommonSkill)

function PlayerHuoLongJiangShi:DoRun_()
    self.autoRunHitEnemiesBySkillInfo = false

    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayerHuoLongJiangShi:OnInfoEvent_(eventName, params, callback)
    if "HIT" == eventName then
        self:RunHits_(callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerHuoLongJiangShi:RunHits_(callback)
    local function RunHitOnce(combo, callback)
        local loc = self:RunNextHitActGroup_()

        DelayCallMgr.DelayCall(function()
            local textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.COMBO)
            textNode:Show(BattleMgrCur.troopMgr:GetTroopEntityByLoc(loc):GetDisplay():GetShowTextPos(), combo, 1, nil, nil)
        end, self.skillInfo.hitActDelaySinceEffect or 0)

        if nil ~= callback then
            DelayCallMgr.DelayCall(callback, 0.7)
        end
    end

    local funcChain = FuncChainMgr.GetFuncChain()
    local actGroup
    for i = 1, #self.actGroupsOfHit do
        funcChain:PushFunc(RunHitOnce, i)
    end
    funcChain:Run(callback)
end

return PlayerHuoLongJiangShi