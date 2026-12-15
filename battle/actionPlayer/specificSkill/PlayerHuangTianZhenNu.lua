local PlayerHuangTianZhenNu = class("PlayerHuangTianZhenNu", BattleCls.CPlayerCommonSkill)

function PlayerHuangTianZhenNu:DoRun_()
    self.autoRunBuffFriendsBySkillInfo = false

    BattleCls.CPlayerCommonSkill.DoRun_(self)
end

function PlayerHuangTianZhenNu:OnInfoEvent_(eventName, params, callback)
    if "TRANSFER_ATT" == eventName then
        self:TransferAtt_(callback)
    elseif "ATTACK" == eventName then
        self:Attack_(callback)
    else
        BattleCls.CPlayerCommonSkill.OnInfoEvent_(self, eventName, params, callback)
    end
end

function PlayerHuangTianZhenNu:TransferAtt_(callback)
    local function IsIncreaseMyAttAct(act)
        if act.srcTroop == self.act.srcTroop and BattleConstants.ActType.ADD_BUFF == act.type and not act.started then
            for _, buffCmd in pairs(act.buff.buffCmds) do
                if BattleConstants.BuffCmdType.ATTR == buffCmd.type and BattleConstants.BuffCmdAttrType.ATT_INCREASE == buffCmd.attr then
                    return true
                end
            end
        end

        return false
    end

    local function IsDecreaseFriendsAttAct(act, loc)
        if act.srcTroop == loc and BattleConstants.ActType.ADD_BUFF == act.type and not act.started then
            for _, buffCmd in pairs(act.buff.buffCmds) do
                if BattleConstants.BuffCmdType.ATTR == buffCmd.type and BattleConstants.BuffCmdAttrType.ATT_DECREASE == buffCmd.attr then
                    return true
                end
            end
        end

        return false
    end

    local function PlayTransfer(callback)
        local funcs = {}

        for _, troopEntity in pairs(BattleMgrCur.troopMgr:GetAllTroopEntities()) do
            if troopEntity:GetSide() == self.side and troopEntity ~= self.troopEntity then
                table.insert(funcs, {function(callback)
                    troopEntity:GetDisplay():PlayEffectsForPartsByConfig(self.skillInfo.attTransferedEffects, BattleConstants.TROOP_LOC_NONE, BattleConstants.FUNCTION_NIL)

                    self:PlayChildActs_(self.act:SearchActChildren(function(act)
                        return IsDecreaseFriendsAttAct(act, troopEntity:GetLoc())
                    end))

                    local link = BattleCls.CEffLaser.new()
                    link:Init(cc.c3b(255, 132, 9))

                    DelayCallMgr.DelayCall(function()
                        link:Start(self.troopEntity:GetDisplay():GetHero(), BattleConfig.Troop.TROOP_HEIGHT,
                                        troopEntity:GetDisplay(), BattleConfig.Troop.TROOP_HEIGHT / 2, 0.5, function()
                                            link:Over(0.5, false, true, callback)
                                        end)
                    end, 0)
                end})
            end
        end

        local funcChain = FuncChainMgr.GetFuncChain()
        funcChain:PushFuncsCallbackLast(unpack(funcs))
        funcChain:Run(callback)
    end

    local function IncreaseMyBuff(callback)
        self:PlayChildActs_(self.act:SearchActChildren(IsIncreaseMyAttAct), callback)
    end

    local funcChain = FuncChainMgr:GetFuncChain()

    funcChain:PushFunc(PlayTransfer)
    funcChain:PushFunc(IncreaseMyBuff)

    funcChain:Run(function()
        self:RunBuffFriendsBySkillInfo_()
        if nil ~= callback then callback() end
    end)
end

function PlayerHuangTianZhenNu:Attack_(callback)
    local multiHitTotal, multiHitDelays
    if #self.enemyLocs <= 1 then
        multiHitTotal = self.skillInfo.multiHitInfo[1].multiHitTotal
        multiHitDelays = self.skillInfo.multiHitInfo[1].multiHitDelays
    elseif 2 == #self.enemyLocs then
        multiHitTotal = self.skillInfo.multiHitInfo[2].multiHitTotal
        multiHitDelays = self.skillInfo.multiHitInfo[2].multiHitDelays
    elseif #self.enemyLocs >= 3 then
        multiHitTotal = self.skillInfo.multiHitInfo[3].multiHitTotal
        multiHitDelays = self.skillInfo.multiHitInfo[3].multiHitDelays
    end

    local hitNum = 0
    local function OnHitted()
        hitNum = hitNum + 1
        if hitNum == multiHitTotal * #self.enemyLocs then
            if nil ~= callback then callback() end
        end
    end
    for loc, players in pairs(self.hitPlayers) do
        local player = players[1]
        player:SetMultiHit(multiHitTotal, nil)
        for _, delay in pairs(multiHitDelays) do
            DelayCallMgr.DelayCall(function()
                self:PlayHittedEffectsForTroop_(loc, self.skillInfo.multiHitEffects)
                player:HitOnce(OnHitted)
            end, BattleHelper.GetDelayForTroop(loc, self.skillInfo.hitDelay, self.skillInfo.hitSequence) + delay)
        end
    end
end

return PlayerHuangTianZhenNu