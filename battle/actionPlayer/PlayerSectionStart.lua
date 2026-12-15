local PlayerSectionStart = class("PlayerSectionStart", BattleCls.CPlayerBattleStart)

function PlayerSectionStart:Run(act)
    assert(iskindof(act, "ActSectionStart"))

    BattleCls.CPlayerBase.Run(self, act)
end

function PlayerSectionStart:SetBattleQueue_()
    BattleUI.DisableBattleQueueBtn()
end

function PlayerSectionStart:RunSectionBye_(side, callback)
    local funcChain = FuncChainMgr.GetFuncChain()

    local chiefTroopLoc = BattleScheduler.battle.sidesInfo[side].troops[1].loc
    local chiefTroopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(chiefTroopLoc)

    funcChain:PushFunc(function(callback) 
        if not BattleScheduler.finishingImmediately then
            chiefTroopEntity:DialogWhenSectionBye(callback)
        else
            if nil ~= callback then callback() end
        end
    end)

    local moveForwardDelay = nil
    local moveForwardFuncs = {}
    for _, troop in pairs(BattleScheduler.battle.sidesInfo[side].troops) do
        local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(troop.loc)
        table.insert(moveForwardFuncs, {function(callback)
            if not BattleScheduler.finishingImmediately then
                if troopEntity == chiefTroopEntity then
                    moveForwardDelay = 0
                else
                    moveForwardDelay = 0.5
                end
                DelayCallMgr.DelayCall(function()
                    troopEntity:MoveForwardWhenSectionBye(callback)
                end, moveForwardDelay)
            else
                if nil ~= callback then callback() end
            end
        end})
    end
    funcChain:PushFuncsCallbackLast(unpack(moveForwardFuncs))

    funcChain:Run(callback)
end

function PlayerSectionStart:DoRun_(callback)
    self:CheckCreateBattle_()
    BattleScheduler.battle.sectionIdx = BattleScheduler.battle.sectionIdx + 1

    self:SetBattleQueue_()

    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFunc(function(callback)
        self:CreateTroopAndSetUI_(callback)
    end)

    if self.act.showTroopsEnter then
        funcChain:PushFunc(function(callback)
            self:EnterTroopsWithDialogs_(callback)
        end)

        funcChain:PushFunc(BattleUI.PlaySectionStart)
    
    else
        funcChain:PushFunc(function(callback)
            BattleUI.ShowPlayersInfo()
            if nil ~= callback then callback() end
        end)
    end

    funcChain:PushFunc(function(callback)
        if nil == next(BattleScheduler.battle.sidesInfo[BattleConstants.Side.DEF].troops) then
            self:RunSectionBye_(BattleConstants.Side.ATT, callback)
        elseif nil == next(BattleScheduler.battle.sidesInfo[BattleConstants.Side.ATT].troops) then
            self:RunSectionBye_(BattleConstants.Side.DEF, callback)
        elseif nil ~= callback then
            DelayCallMgr.DelayCall(callback, 0.3)
        end
    end)

    funcChain:Run(function()
        self:Finish_()
        if nil ~= callback then callback() end
    end)
end

function PlayerSectionStart:Finish_()
    if  #BattleScheduler.battle.sidesInfo[BattleConstants.Side.DEF].troops > 0 and
        #BattleScheduler.battle.sidesInfo[BattleConstants.Side.ATT].troops > 0
    then
        local enable, side = BattleScheduler.battle:ControlUltimateSkill()
        if enable then
            BattleUI.UltSkillUI:Start(side)
        end
    end

    if BattleScheduler.battle:NeedResumeWhenStart() then
        BattleMgr.ResumeServerBattle()
    end

    self:FinishAct_()
end

return PlayerSectionStart