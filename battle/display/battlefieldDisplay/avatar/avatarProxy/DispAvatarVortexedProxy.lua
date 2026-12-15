local DispAvatarVortexedProxy = class("DispAvatarVortexedProxy", BattleCls.CAvatarProxy)

function DispAvatarVortexedProxy:Init(vortex, finishCallback, seekVal, gravityVal)
    self.vortex = vortex
    self.finishCallback = finishCallback

    self.seekVal = seekVal
    self.gravityVal = gravityVal

    self.avatarInVortex = false

    self.hitCallbacks = {}
    self.hitCallbackParams = {}
end

function DispAvatarVortexedProxy:PlayDie(attackerPos, dieAnimation, dieAnimationParams, onDiedFunc, ...)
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

    if not self.avatarInVortex then
        self:RotateInVortex_()
    end

    return true
end

function DispAvatarVortexedProxy:PlayHitted(attackerPos, freezeDuration, hittedAnimation, hittedAnimationParams, onHitFinishedFunc, ...)
    if nil ~= onHitFinishedFunc then
        table.insert(self.hitCallbacks, onHitFinishedFunc)
        table.insert(self.hitCallbackParams, {...})
    end

    if not self.avatarInVortex then
        self:RotateInVortex_()
    end

    return true
end

function DispAvatarVortexedProxy:RotateInVortex_()
    self.avatar.stateMachine:ChangeState(nil)
    self.avatar:PlayAction_(BattleConstants.AvatarActionType.HITTED)

    self.avatar.owner:AvatarOutOfFormation(self.avatar, true)
    BattleStage.RemoveNodeFromUnitLayer(self.avatar, false)
    BattleStage.AddNodeToSky(self.avatar, true)

    self.avatar:SetVehicleEnabled(true)
    self.avatar:GetVehicle():RemoveAllSteerings()

    self.steeringSeek = BattleCls.CSteeringSeek.new()
    self.steeringSeek:SetParams(self.vortex:GetOneCore():GetVehicle(), self.seekVal)
    self.avatar:GetVehicle():AddSteering(self.steeringSeek)

    self.steeringGravity = BattleCls.CSteeringGravity.new()
    self.steeringGravity:SetParams(self.gravityVal)
    self.avatar:GetVehicle():AddSteering(self.steeringGravity)

    local action = wolf.DoRotateBy:Create(1.5, 360 * (math.random() > 0.5 and 1 or -1))
    self.rotateAvatarAction = wolf.DoRepeatForever:Create(action)
    self.avatar:GetAvatarNode():GetNodeBattlefield():RunAction(self.rotateAvatarAction)

    self.avatarInVortex = true
end

function DispAvatarVortexedProxy:Finish()
    local function RestoreLayerAndStopRotate()
        BattleStage.RemoveNodeFromSky(self.avatar, false)
        self.avatar.owner:AvatarInFormation(self.avatar)
        self.avatar:GetAvatarNode():GetNodeBattlefield():RemoveAction(self.rotateAvatarAction)
        self.avatar:GetAvatarNode():GetNodeBattlefield():SetLocalRotate(0)
        self.rotateAvatarAction = nil
    end

    local function Callback()
        if nil ~= self.finishCallback then self.finishCallback() end

        for i = 1, #self.hitCallbacks do
            self.hitCallbacks[i](unpack(self.hitCallbackParams[i]))
        end
    end

    if self.avatar.dead then
        self.avatar:FadeOut(0.5, function()
            self.avatar:GetVehicle():RemoveAllSteerings()
            self.steeringSeek = nil
            self.steeringGravity = nil
            
            RestoreLayerAndStopRotate()
            self.avatar:SetVehicleEnabled(false)

            self.avatar:ChangeStateIdle_()
            
            Callback()
        end)
    
    else
        self.avatar:GetVehicle():RemoveSteering(self.steeringSeek)
        self.steeringSeek = nil

        cc.vec3ClampMagnitude(self.avatar:GetVehicle().velocity, 400)

        local function OnTouchGround()
            self.avatar:GetVehicle():RemoveSteering(self.steeringGravity)
            self.steeringGravity = nil

            self.avatar:SetHeight(0)
            self.avatar:GetVehicle():ResetVelocity()

            RestoreLayerAndStopRotate()
            self.avatar:SetVehicleEnabled(false)

            self.avatar:ChangeStateIdle_()

            if BattleConstants.AvatarType.HERO == self.avatar.avatarType then
                BattleStage.ShakeScreen(BattleConstants.ShakeScreenAmplitude.STRONG)
            end

            Callback()
        end

        if self.avatar:GetHeight() <= 0 then
            OnTouchGround()
        else
            self.steeringGravity:AddEventListener(self.steeringGravity.TOUCH_GROUND, OnTouchGround)
        end
    end
end

return DispAvatarVortexedProxy