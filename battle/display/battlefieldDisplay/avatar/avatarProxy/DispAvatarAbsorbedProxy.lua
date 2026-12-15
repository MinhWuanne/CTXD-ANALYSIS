local DispAvatarAbsorbedProxy = class("DispAvatarAbsorbedProxy", BattleCls.CAvatarProxy)

function DispAvatarAbsorbedProxy:Init(absorptiveBall, finishCallback, absorbilityVal, explosionVal, gravityVal)
    self.absorptiveBall = absorptiveBall
    self.finishCallback = finishCallback

    self.absorbilityVal = absorbilityVal
    self.explosionVal = explosionVal
    self.gravityVal = gravityVal

    self.avatarAbsorbed = false

    self.hitCallbacks = {}
    self.hitCallbackParams = {}
end

function DispAvatarAbsorbedProxy:PlayDie(attackerPos, dieAnimation, dieAnimationParams, onDiedFunc, ...)
    if nil ~= onDiedFunc then
        table.insert(self.hitCallbacks, onDiedFunc)
        table.insert(self.hitCallbackParams, {...})
    end

    if nil ~= self.avatar.owner then
        if BattleConstants.AvatarType.HERO == self.avatar.avatarType then
            self.avatar.owner.owner:Dispatch(BattleConstants.EventType.HERO_DIED, self.avatar)
        elseif BattleConstants.AvatarType.SOLDIER == self.avatar.avatarType then
            self.avatar.owner.owner:Dispatch(BattleConstants.EventType.SOLDIER_DIED, self.avatar)
        end
    end

    if not self.avatarAbsorbed then
        self:Absorb_()
        self.avatarAbsorbed = true
    end

    return true
end

function DispAvatarAbsorbedProxy:PlayHitted(attackerPos, freezeDuration, hittedAnimation, hittedAnimationParams, onHitFinishedFunc, ...)
    if nil ~= onHitFinishedFunc then
        table.insert(self.hitCallbacks, onHitFinishedFunc)
        table.insert(self.hitCallbackParams, {...})
    end

    if not self.avatarAbsorbed then
        self:Absorb_()
        self.avatarAbsorbed = true
    end

    return true
end

function DispAvatarAbsorbedProxy:Absorb_()
    self.avatar.stateMachine:ChangeState(nil)
    self.avatar:PlayAction_(BattleConstants.AvatarActionType.HITTED)

    self.avatar.owner:AvatarOutOfFormation(self.avatar, true)
    BattleStage.RemoveNodeFromUnitLayer(self.avatar, false)
    BattleStage.AddNodeToSky(self.avatar, true)

--    self.avatar:SetVehicleEnabled(true)
--    self.avatar:GetVehicle():RemoveAllSteerings()

--    self.steeringSeek = BattleCls.CSteeringSeek.new()
--    self.steeringSeek:SetParams(self.vortex:GetOneCore():GetVehicle(), self.seekVal)
--    self.avatar:GetVehicle():AddSteering(self.steeringSeek)

--    self.steeringGravity = BattleCls.CSteeringGravity.new()
--    self.steeringGravity:SetParams(self.gravityVal)
--    self.avatar:GetVehicle():AddSteering(self.steeringGravity)

--    local action = wolf.DoRotateBy:Create(1.5, 360)
--    self.rotateAvatarAction = wolf.DoRepeatForever:Create(action)
--    self.avatar:GetAvatarNode():GetNodeBattlefield():RunAction(self.rotateAvatarAction)

    self.avatarAbsorbed = true
end

function DispAvatarAbsorbedProxy:Finish(byTroopDisposed)
    local function RestoreLayerAndStopRotate()
        BattleStage.RemoveNodeFromSky(self.avatar, false)
        self.avatar.owner:AvatarInFormation(self.avatar)
--        self.avatar:GetAvatarNode():GetNodeBattlefield():RemoveAction(self.rotateAvatarAction)
--        self.avatar:GetAvatarNode():GetNodeBattlefield():SetLocalRotate(0)
--        self.rotateAvatarAction = nil
    end

    if true == byTroopDisposed then
        RestoreLayerAndStopRotate()

        if nil ~= self.finishCallback then self.finishCallback() end
            local function Callback()
                if nil ~= self.finishCallback then self.finishCallback() end

                for i = 1, #self.hitCallbacks do
                    self.hitCallbacks[i](unpack(self.hitCallbackParams[i]))
                end
            end

        if self.avatar.dead then

        else

        end
    else
    end
end

return DispAvatarAbsorbedProxy
