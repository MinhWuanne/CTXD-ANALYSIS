local DispAvatarNoActionProxy = class("DispAvatarNoActionProxy", BattleCls.CAvatarProxy)

function DispAvatarNoActionProxy:Init(statesWithNoAction)
    self.statesWithNoAction = statesWithNoAction
end

function DispAvatarNoActionProxy:PlayIdle()
    if false ~= table.indexof(self.statesWithNoAction, BattleConstants.ChangeStateTelegram.IDLE) then
        BattleMgr.IStateIdle:Skip(self.avatar)
        return true
    else
        return false
    end
end

function DispAvatarNoActionProxy:PlayMove(targetPos, duration, ease, easeParams, playMoveAction, skillingMove, onArrivedFunc, ...)
    if false ~= table.indexof(self.statesWithNoAction, BattleConstants.ChangeStateTelegram.MOVE) then
        BattleMgr.IStateMove:Skip(self.avatar, targetPos, duration, ease, easeParams, playMoveAction, skillingMove, onArrivedFunc, ...)
        return true
    else
        return false
    end
end

function DispAvatarNoActionProxy:PlayCloseAttack(onAttackingFunc, onAttackFinishedFunc)
    if false ~= table.indexof(self.statesWithNoAction, BattleConstants.ChangeStateTelegram.CLOSE_ATT) then
        BattleMgr.IStateCloseAttack.Skip(self.avatar, onAttackingFunc, onAttackFinishedFunc)
        return true
    else
        return false
    end
end

function DispAvatarNoActionProxy:PlayShoot(shotType, shotParams, targetWorldPosSandbox, targetHeight, fromHeight, onShootingFunc, onShootFinishedFunc, onHittingFunc)
    if false ~= table.indexof(self.statesWithNoAction, BattleConstants.ChangeStateTelegram.SHOOT) then
        BattleMgr.IStateShoot:Skip(self.avatar, shotType, shotParams, targetWorldPosSandbox, targetHeight, fromHeight, onShootingFunc, onShootFinishedFunc, onHittingFunc)
        return true
    else
        return false
    end
end

function DispAvatarNoActionProxy:PlayDie(attackerPos, dieAnimation, dieAnimationParams, onDiedFunc, ...)
    if false ~= table.indexof(self.statesWithNoAction, BattleConstants.ChangeStateTelegram.DIE) then
        BattleMgr.IStateDie:Skip(self.avatar, attackerPos, dieAnimation, dieAnimationParams, onDiedFunc, ...)
        return true
    else
        return false
    end
end

function DispAvatarNoActionProxy:PlayRevive(onRevivedFunc, ...)
    if false ~= table.indexof(self.statesWithNoAction, BattleConstants.ChangeStateTelegram.REVIVE) then
        BattleMgr.IStateRevive:Skip(self.avatar, onRevivedFunc, ...)
        return true
    else
        return false
    end
end

function DispAvatarNoActionProxy:PlayHitted(attackerPos, freezeDuration, hittedAnimation, hittedAnimationParams, onHitFinishedFunc, ...)
    if false ~= table.indexof(self.statesWithNoAction, BattleConstants.ChangeStateTelegram.HITTED) then
        BattleMgr.IStateHitted:Skip(self.avatar, attackerPos, freezeDuration, hittedAnimation, hittedAnimationParams, onHitFinishedFunc, ...)
        return true
    else
        return false
    end
end

function DispAvatarNoActionProxy:PlaySkill(onReleasingFunc, onReleaseFinishedFunc)
    if false ~= table.indexof(self.statesWithNoAction, BattleConstants.ChangeStateTelegram.SKILL) then
        BattleMgr.IStateSkill:Skip(self.avatar, onReleasingFunc, onReleaseFinishedFunc)
        return true
    else
        return false
    end
end

function DispAvatarNoActionProxy:PlaySkillPrepare(onPrepareFinishedFunc)
    if false ~= table.indexof(self.statesWithNoAction, BattleConstants.ChangeStateTelegram.SKILL_PREPARE) then
        BattleMgr.IStateSkillPrepare:Skip(self.avatar, onPrepareFinishedFunc)
        return true
    else
        return false
    end
end

return DispAvatarNoActionProxy