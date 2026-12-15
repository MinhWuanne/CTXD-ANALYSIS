local PlayerBattleEnd = class("PlayerBattleEnd", BattleCls.CPlayerBase)

function PlayerBattleEnd:Run(act)
    assert(iskindof(act, "ActBattleEnd"))

    BattleCls.CPlayerBase.Run(self, act)
end

function PlayerBattleEnd:DoRun_()
    if BattleScheduler.finishingImmediately then
        for _, troopEntity in pairs(BattleMgrCur.GetTroopMgr():GetAllTroopEntities()) do
            if troopEntity:GetSide() ~= self.act.winner and not troopEntity:GetData().dead then
                troopEntity:Die(-troopEntity:GetData().hp, false, 0, nil, nil, {
                    {animation = BattleConstants.DieAnimation.ESCAPE, proportion = 0.5},
                    {animation = BattleConstants.DieAnimation.CHAOS, proportion = 1}}, true)
            end
        end
    else
        for _, troopEntity in pairs(BattleMgrCur.GetTroopMgr():GetAllTroopEntities()) do
            if troopEntity:GetSide() ~= self.act.winner and troopEntity:GetData().isChariot and not troopEntity:GetData().dead then
                troopEntity:Die(0, false, 0, nil, nil, {}, true)
            end
        end
    end

    for _, troopEntity in pairs(BattleMgrCur.GetTroopMgr():GetAllTroopEntities()) do
        troopEntity:FreeSkillRes()
    end

    if BattleScheduler.battle:HasSection() then
        BattleScheduler.battle.attScore = self.act.attScore
        BattleScheduler.battle.defScore = self.act.defScore
    end

    if BattleScheduler.battle:ControlBattleQueue() then
        BattleScheduler.ShiftBattleQueueForReplay(1 - self.act.winner)
    end

    if BattleUI.UltSkillUI:IsStarted() then
        BattleUI.UltSkillUI:Over()
    end

    --------------------------------------------------------

    local function ShowResult()
        if  BattleConstants.BattleType.PreWar == BattleScheduler.battle.type or
            BattleConstants.BattleType.PreWarMacro == BattleScheduler.battle.type
        then
            self:FinishAct_()
            BattleMgr.Quit()

        elseif  BattleConstants.BattleType.World == BattleScheduler.battle.type or
                BattleConstants.BattleType.WorldMacro == BattleScheduler.battle.type 
        then
            BattleUI.ShowWorldBattleResult(self.act.resultData, BattleMgr.Quit)
            self:FinishAct_()

        elseif  BattleConstants.BattleType.CrossWorld == BattleScheduler.battle.type or
                BattleConstants.BattleType.CrossWorldMacro == BattleScheduler.battle.type or
                BattleConstants.BattleType.CrossExpeditionWorld == BattleScheduler.battle.type or
                BattleConstants.BattleType.CrossExpeditionWorldMacro == BattleScheduler.battle.type
        then
            self:FinishAct_()
            BattleMgr.Quit()

        elseif  BattleConstants.BattleType.Arena == BattleScheduler.battle.type or
                BattleConstants.BattleType.CrossArena == BattleScheduler.battle.type
        then
            BattleUI.ShowPvEBattleResult(self.act.resultData)
            self:FinishAct_()
        
        elseif  BattleConstants.BattleType.WorldDuel == BattleScheduler.battle.type or
                BattleConstants.BattleType.PreWarDuel == BattleScheduler.battle.type or
                BattleConstants.BattleType.CrossWorldDuel == BattleScheduler.battle.type or
                BattleConstants.BattleType.CrossExpeditionWorldDuel == BattleScheduler.battle.type
        then
            BattleUI.ShowWorldDuelBattleResult(self.act.resultData)
            self:FinishAct_()

        elseif BattleScheduler.battle:IsPvE() then
            if  BattleConstants.Side.ATT == self.act.winner and nil ~= self.act.dialogueId and
                "BattleMgr" == PCore.GetCurMgrName() and nil == PageMgr.GetCurViewName()
            then
                BattleScheduler.storyShowing = true
                StoryMgr.Show(self.act.dialogueId, function()
                    BattleScheduler.storyShowing = false
                    if BattleConstants.BattleType.Story ~= BattleScheduler.battle.type then
                        BattleUI.ShowPvEBattleResult(self.act.resultData)
                        self:FinishAct_()
                    else
                        self:FinishAct_()
                        BattleMgr.Quit()
                    end
                end)
            else
                if BattleConstants.BattleType.Story ~= BattleScheduler.battle.type then
                    BattleUI.ShowPvEBattleResult(self.act.resultData)
                    self:FinishAct_()
                else
                    self:FinishAct_()
                    BattleMgr.Quit()
                end
            end

        else
            self:FinishAct_()
            BattleMgr.Quit()
        end
    end

    local funcChain = FuncChainMgr.GetFuncChain()

    if BattleScheduler.battle:HasSection() then
        funcChain:PushFunc(BattleUI.PlaySectionFinalScore)
    end
    funcChain:PushDelay(0.5)

    funcChain:Run(ShowResult)
end

return PlayerBattleEnd