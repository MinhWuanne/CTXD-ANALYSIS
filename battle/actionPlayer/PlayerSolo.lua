local PlayerSolo = class("PlayerSolo", BattleCls.CPlayerBase)

function PlayerSolo:Run(act, srcAct)
    assert(iskindof(act, "ActSolo"))

    BattleCls.CPlayerBase.Run(self, act)
end

function PlayerSolo:DoRun_()
    local soloTroop = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)
    local soloedTroop = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.targetTroop)

    BattleScheduler.GenerateTroopSoloPoses()

    local function DoSoloFormation(callback)
        local funcChain = FuncChainMgr.GetFuncChain()

        local funcs = {}
        for _, troop in pairs(BattleMgrCur.GetTroopMgr():GetAllTroopEntities()) do
            table.insert(funcs, {BattleCls.CEntityTroop.WatchSolo, troop})
        end

        table.insert(funcs, {BattleCls.CEntityTroop.HeroGoToSoloPos, soloTroop})
        table.insert(funcs, {BattleCls.CEntityTroop.HeroGoToSoloedPos, soloedTroop})

        funcChain:PushFuncsCallbackLast(unpack(funcs))
        funcChain:Run(callback)
    end

    local function PerformSoloSkill(callback)
        local function IsSoloSkill(act)
            return BattleConstants.ActType.SKILL == act.type and BattleConstants.SkillType.SOLO == act.skillType
                and false == act.started
        end

        local acts = self.act:SearchActChildren(IsSoloSkill)
        assert(1 == #acts, tostring("solowin child act num: " .. #acts))

        self:ControlRoundWithAct_()

        local function OnSoloSkillFinished()
            BattleHelper.Trace("Solo Skill Finished")
            acts[1]:RemoveEventListener(BattleConstants.EventType.ACT_WITH_CHILD_ACTS_FINISHED, OnSoloSkillFinished)
            if nil ~= callback then callback() end
        end

        acts[1]:AddEventListener(BattleConstants.EventType.ACT_WITH_CHILD_ACTS_FINISHED, OnSoloSkillFinished)
        self:PlayChildAct_(acts[1])
    end

    local function RestoreFormation(callback)
        local numWatchSoloFinished = 0
        local function OnWatchSoloFinished()
            numWatchSoloFinished = numWatchSoloFinished + 1
            if numWatchSoloFinished == BattleMgrCur.GetTroopMgr().troopNum then
                if nil ~= callback then callback() end
            end
        end

        local soloTroop = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.srcTroop)
        if soloTroop:GetData().hp > 0 then
            soloTroop:HeroGoBackToTroop()
        end
        local soloedTroop = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(self.act.targetTroop)
        if soloedTroop:GetData().hp > 0 then
            soloedTroop:HeroGoBackToTroop()
        end

        for _, troop in pairs(BattleMgrCur.GetTroopMgr():GetAllTroopEntities()) do
            troop:FinishWatchSolo(OnWatchSoloFinished)
        end
    end

    local funcChain = FuncChainMgr.GetFuncChain()
    funcChain:PushFuncsCallbackFixed({AudioMgr.PlaySound, "begin1V1", false, true}, {BattleCls.CEntityTroop.HeroDialog, soloTroop, self.act.dialogs[1]})
    funcChain:PushFunc(BattleCls.CEntityTroop.HeroDialog, soloedTroop, self.act.dialogs[2])
--    funcChain:PushFunc(BattleUI.PlaySolo, self.act)
    funcChain:PushFunc(DoSoloFormation)
    funcChain:PushDelay(0.1)
    funcChain:PushFunc(BattleCls.CEntityTroop.Solo, soloTroop, soloedTroop)
    if true == self.act.soloWin then
        funcChain:PushFunc(BattleCls.CEntityTroop.SoloWin, soloTroop, soloedTroop)
    else
        funcChain:PushDelay(0.3)
        funcChain:PushFunc(BattleCls.CEntityTroop.SoloedWin, soloedTroop, soloTroop)
        funcChain:PushDelay(0.5)
    end
--    funcChain:PushFunc(BattleCls.CEntityTroop.ShowSoloResult, soloTroop, self.act.soloWin)
    if true == self.act.soloWin then
        funcChain:PushFunc(PerformSoloSkill)
        funcChain:PushDelay(0.3)
    end
    funcChain:PushFunc(RestoreFormation)
    funcChain:Run(BattleCls.CPlayerBase.FinishAct_, self)
end

return PlayerSolo