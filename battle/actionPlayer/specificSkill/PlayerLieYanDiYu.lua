local PlayerLieYanDiYu = class("PlayerLieYanDiYu", BattleCls.CPlayerChariotSeparatingSkill)

function PlayerLieYanDiYu:OperateSeparation_(separation, loc, callback)
    local sperationConfig = self.skillInfo.separationAttack
    local chariot = separation:GetHero()

    chariot:GetNodeBattlefield().topWhenSorted = true

    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFunc(function(callback)
        chariot:FadeIn(0.2, callback)
    end)

    local skillConfigRunOver = false
    local movedAway = false
    local disappeared = false

    local SPEED = 700

    funcChain:PushFuncsCallbackFixed(
        {function()
            separation:RunSkillConfig_(sperationConfig, {}, {loc}, loc,
                function(eventName, params, callback)
                    if nil == params then params = {} end
                    params.separation = separation
                    params.separationLoc = loc
                    self:OnInfoEvent_(eventName, params, callback)
                end,
                function()
                    skillConfigRunOver = true
                    if movedAway and disappeared then
                         self.troopEntity:DisposeSeparation(separation)
                    end
                end)
        end},

        {function(callback)
            local targetPos = BattleConfig.GetTroopPos(loc)
            local duration = cc.pGetDistance(chariot:GetPosSandbox(), targetPos) / SPEED
            chariot:MoveInSandbox(targetPos, duration, nil, nil, callback)
        end})

    local moveAwayPos = BattleHelper.GetPosByConfig(sperationConfig.disappearPoint, self.side, loc)
    local moveAwayDuration = cc.pGetDistance(BattleConfig.GetTroopPos(loc), moveAwayPos) / SPEED

    funcChain:PushFuncsCallbackFixed(
        {function()
            if false ~= table.indexof(self.enemyLocs, loc) then
                self:PlayHittedEffectsForTroop_(loc)
                DelayCallMgr.DelayCall(function()
                    self:RunChildActsOfTroop_(loc)
                end, self.skillInfo.hitActDelaySinceEffect or 0)
            end
        end},

        {function()
            local FADE_OUT_DURATION = 0.2
            local fadeOutDelay = moveAwayDuration - FADE_OUT_DURATION
            if fadeOutDelay < 0 then fadeOutDelay = 0 end
            DelayCallMgr.DelayCall(function()
                chariot:FadeOut(FADE_OUT_DURATION, function()
                    disappeared = true
                    if skillConfigRunOver and movedAway then
                        self.troopEntity:DisposeSeparation(separation)
                    end
                end)
            end, fadeOutDelay)
        end},

        {function(callback)
            chariot:MoveInSandbox(moveAwayPos, moveAwayDuration, nil, nil, function()
                movedAway = true
                if skillConfigRunOver and disappeared then
                    self.troopEntity:DisposeSeparation(separation)
                end

                if nil ~= callback then callback() end
            end)
        end})

    funcChain:Run(callback)
end

return PlayerLieYanDiYu
